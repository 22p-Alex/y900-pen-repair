#!/usr/bin/env python3
"""Exercise production decisions across independent event invocations.
No copied recovery algorithm, Java implementation, Android command, or ADB.
"""
import concurrent.futures
import hashlib
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
WORKSPACE = ROOT.parents[2]
SNAP = WORKSPACE / 'diagnostics/2026-11-14_y900/pen_reboot_38919/before/pen_controller'
SAMPLE = WORKSPACE / 'diagnostics/2026-11-14_y900/pen_reboot_38919/runtime_for_patch.txt'
SOURCE = (ROOT / 'patched/recover-native-boot.sh').read_text()
DEFS = SOURCE.split('# Production entry point.')[0]
MOD = '/data/adb/modules/pen_controller'
NATIVE = '/data/user/0/com.oplus.ipemanager/files'

ADAPTER = r'''
PATH=/usr/bin:/bin
BB=host_bb
host_bb() {
    case "$1" in
        flock)
            shift
            /usr/bin/python3 -c 'import fcntl,sys; fcntl.flock(int(sys.argv[-1]), fcntl.LOCK_UN if "-u" in sys.argv else fcntl.LOCK_EX|fcntl.LOCK_NB)' "$@" 2>/dev/null ;;
        *) "$@" ;;
    esac
}
nr_fixture() {
    case "$1" in "$fixture"/*) printf '%s\n' "$1" ;; *) printf '%s%s\n' "$fixture" "$1" ;; esac
}
nr_cat() { cat "$(nr_fixture "$1")" 2>/dev/null; }
nr_exists() { [ -e "$(nr_fixture "$1")" ]; }
nr_mark() {
    f=$(nr_fixture "$1")
    [ -f "$f" ] || return 1
    size=$(wc -c <"$f" | tr -d ' ')
    id=1:12
    [ "$1" = "$MODDIR/controller.log" ] && id=1:13
    printf '%s:%s\n' "$id" "$size"
}
nr_tail() { tail -c "$2" "$(nr_fixture "$1")" 2>/dev/null; }
nr_args() { tr '\000' ' ' <"$(nr_fixture "/proc/$1/cmdline")" 2>/dev/null; }
nr_first_arg() { tr '\000' '\n' <"$(nr_fixture "/proc/$1/cmdline")" 2>/dev/null | head -n 1; }
nr_android() {
    case "$1" in
        /system/bin/getprop) nr_cat /test/properties ;;
        /system/bin/cmd) nr_cat /test/bluetooth ;;
        /system/bin/getconf) echo 100 ;;
        /system/bin/pidof) nr_cat /test/pids ;;
        *) echo 'unexpected Android command' >&2; return 1 ;;
    esac
}
nr_now() { echo "$event_time"; }
nr_boot() { nr_cat /test/boot; }
nr_term() { printf 'TERM %s %s\n' "$event_time" "$1" >>"$fixture/actions"; }
nr_retire() { printf 'RETIRE %s\n' "$owner" >>"$fixture/actions"; [ "$retire_fail" != 1 ]; }
nr_run "$@"
'''


def stat_line(pid, ticks, comm='main', group=0):
    fields = ['S'] + ['0'] * 18 + [str(ticks)] + ['0'] * 8
    fields[2] = str(group)  # kernel stat field 5, pgrp
    return f'{pid} ({comm}) ' + ' '.join(fields) + '\n'


def put(root, path, value):
    f = root / path.lstrip('/')
    f.parent.mkdir(parents=True, exist_ok=True)
    f.write_bytes(value if isinstance(value, bytes) else value.encode())


def hashes(root):
    return {str(p.relative_to(root)): hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}


class EventFixture:
    def __init__(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='events_', dir=ROOT / 'tests')
        self.root = Path(self.tmp.name)
        self.native_prefix = '700 READY version=1.0 unified pid=14328 mode=native_state\n800 BOOT_ERROR IllegalStateException Pen identity mismatch\n'
        self.controller_prefix = '700 START version=old mode=active duration_s=0\n800 STATE generation=9 link=5\n'
        self.state = '9500 generation=2 dock=DOCKED awake=true link=5 allowed=true phase=IDLE'
        self.controller = self.controller_prefix + '1010 START version=1.0.10-code34-ordered-factory-lifecycle mode=active duration_s=0\n' + self.state.replace(' generation=', ' STATE generation=', 1) + '\n'
        self.put('/proc/8279/stat', stat_line(8279, 100, 'main with ) parentheses'))
        self.put('/proc/8279/cmdline', b'app_process\0/system/bin\0penfix.ControllerDaemon\0/data/adb/modules/pen_controller\0active\x000\0')
        self.put(MOD + '/controller.pid', '8279\n')
        self.put(MOD + '/controller.log', self.controller)
        self.put(MOD + '/status.txt', self.state + '\n')
        self.put('/test/boot', 'this-boot\n')
        self.put('/test/bluetooth', '1\n')
        self.put('/test/properties', '[ro.product.device]: [TB522FU]\n[ro.product.model]: [OPD2511]\n[ro.board.platform]: [sun]\n[ro.build.version.sdk]: [37]\n')
        for p in [MOD + '/unified-feedback.enabled', MOD + '/retire-legacy-hall.enabled', MOD + '/owns-legacy-disable', '/data/local/tmp/c17fix_pen.disable', NATIVE + '/penfix-native-state.enable']:
            self.put(p, '')
        self.put(MOD + '/native-boot-context', f'this-boot 8279 100 0.90 1:12:{len(self.native_prefix)}:0 1:13:{len(self.controller_prefix)}:0\n')
        self.put(NATIVE + '/penfix-native-state.txt', self.native_prefix)
        # Wrong package process must never be signalled.
        self.put('/proc/9911/stat', stat_line(9911, 200))
        self.put('/proc/9911/cmdline', b'com.oplus.ipemanager\0')
        self.ble(14328, 200, '3000 BOOT_ERROR IllegalStateException Pen identity mismatch\n')
        # Only fixed filesystem outputs are mechanically mapped in the test.
        # Guards, parsers, state validation, atomic writes and decisions are real.
        adapted = DEFS.replace('"$MODDIR/native-boot-recovery', '"$fixture/data/adb/modules/pen_controller/native-boot-recovery')
        self.harness = self.root / 'harness.sh'
        self.harness.write_text(adapted + ADAPTER)

    def put(self, path, value):
        put(self.root, path, value)

    def path(self, path):
        return self.root / path.lstrip('/')

    def ble(self, pid, ticks, event):
        self.put('/test/pids', str(pid) + '\n')
        self.put(f'/proc/{pid}/stat', stat_line(pid, ticks, '.ipemanager:ble'))
        self.put(f'/proc/{pid}/cmdline', b'com.oplus.ipemanager:ble\0')
        self.put(NATIVE + '/penfix-native-state.pid', str(pid) + '\n')
        self.put(NATIVE + '/penfix-native-state.txt', self.native_prefix + event)

    def run(self, time=10000, probe=False, origin=MOD, retire_fail=False):
        args = ['/bin/sh', '-c', '. "$HARNESS"', origin + '/recover-native-boot.sh', '--probe' if probe else '--event', '8279']
        env = dict(os.environ, HARNESS=str(self.harness), fixture=str(self.root), event_time=str(time), retire_fail='1' if retire_fail else '0', PEN_RECOVERY_ROOT='/fake', PEN_PROC_ROOT='/fake')
        before = hashes(self.root) if probe else None
        r = subprocess.run(args, env=env, text=True, capture_output=True, timeout=5)
        if r.returncode != 0 or r.stderr or len(r.stdout.splitlines()) != 1:
            raise AssertionError((r.returncode, r.stdout, r.stderr))
        if probe and hashes(self.root) != before:
            raise AssertionError('probe modified fixture')
        fields = dict(item.split('=', 1) for item in r.stdout.strip().split()[1:])
        assert r.stdout.startswith('NATIVE_BOOT_RESULT '), r.stdout
        return fields

    def actions(self):
        f = self.root / 'actions'
        return f.read_text().splitlines() if f.exists() else []

    def close(self):
        self.tmp.cleanup()


class RecoveryTests(unittest.TestCase):
    def fixture(self):
        f = EventFixture()
        self.addCleanup(f.close)
        return f

    def test_guard_delays_and_exact_term_then_ready(self):
        f = self.fixture()
        r = f.run(10000)
        self.assertEqual((r['state'], r['delay_ms'], r['reason']), ('wait', '36000', 'controller_warmup'))
        self.assertEqual(f.actions(), [])
        self.assertEqual(f.run(45000)['delay_ms'], '1000')
        r = f.run(46000)
        self.assertEqual((r['state'], r['delay_ms']), ('signalled', '1000'))
        self.assertEqual(f.actions(), ['TERM 46000 14328'])
        self.assertEqual(f.run(46001)['reason'], 'awaiting_restart')
        f.ble(6645, 4700, '47100 READY version=1.0 unified pid=6645 mode=native_state\n')
        self.assertEqual(f.run(48000)['state'], 'ready')
        self.assertEqual(f.actions(), ['TERM 46000 14328', 'RETIRE 8279'])

    def test_fifteen_seconds_since_error(self):
        f = self.fixture()
        f.ble(14328, 200, '50000 BOOT_ERROR IllegalStateException Pen identity mismatch\n')
        r = f.run(50000)
        self.assertEqual((r['delay_ms'], r['reason']), ('15000', 'identity_settle'))
        self.assertEqual(f.run(64999)['delay_ms'], '1')
        self.assertEqual(f.run(65000)['state'], 'signalled')
        self.assertEqual(f.actions(), ['TERM 65000 14328'])

    def test_repeated_events_two_attempt_cap_and_cooldown(self):
        f = self.fixture()
        self.assertEqual(f.run(46000)['state'], 'signalled')
        for time in [46001, 47000, 48000]:
            self.assertEqual(f.run(time)['reason'], 'awaiting_restart')
        f.ble(6645, 4700, '48000 BOOT_ERROR IllegalStateException Pen identity mismatch\n')
        r = f.run(63000)
        self.assertEqual((r['delay_ms'], r['reason']), ('3000', 'restart_cooldown'))
        self.assertEqual(f.run(65999)['delay_ms'], '1')
        self.assertEqual(f.run(66000)['state'], 'signalled')
        f.ble(7755, 6700, '68000 BOOT_ERROR IllegalStateException Pen identity mismatch\n')
        for time in [68000, 83000, 90000, 150000]:
            r = f.run(time)
            self.assertEqual((r['state'], r['delay_ms'], r['reason']), ('wait', '0', 'attempt_limit'))
        self.assertEqual(f.actions(), ['TERM 46000 14328', 'TERM 66000 6645'])
        state = f.path(MOD + '/native-boot-recovery.state').read_text()
        self.assertIn('this-boot 8279 100 2 66000 14328:200 6645:4700', state)
        self.assertFalse(list(f.path(MOD).glob('*.tmp.*')))

    def test_ready_immediate_and_bounded_handoff_failure(self):
        for fail in [False, True]:
            f = self.fixture()
            f.ble(14328, 200, '3100 READY version=1.0 unified pid=14328 mode=native_state\n')
            r = f.run(retire_fail=fail)
            self.assertEqual(r['state'], 'stop' if fail else 'ready')
            self.assertEqual(r['reason'], 'handoff_failed' if fail else 'handoff_complete')
            self.assertEqual(f.actions(), ['RETIRE 8279'])

    def test_bt_off_wait_no_files_and_on_event_resumes(self):
        f = self.fixture()
        f.put('/test/bluetooth', '0\n')
        before = hashes(f.root)
        r = f.run(46000)
        self.assertEqual((r['state'], r['delay_ms'], r['reason']), ('wait', '0', 'bluetooth_off'))
        self.assertEqual(hashes(f.root), before)
        f.put('/test/bluetooth', '1\n')
        self.assertEqual(f.run(46000)['state'], 'signalled')

    def test_no_error_or_link_proof_never_schedules_timer(self):
        for kind in ['no_error', 'link', 'status', 'start']:
            f = self.fixture()
            if kind == 'no_error':
                f.put(NATIVE + '/penfix-native-state.txt', f.native_prefix)
            if kind == 'link':
                f.put(MOD + '/status.txt', f.state.replace('link=5', 'link=1') + '\n')
                f.put(MOD + '/controller.log', f.controller.replace('link=5', 'link=1'))
            if kind == 'status':
                f.put(MOD + '/status.txt', '999 generation=9 link=5\n')
            if kind == 'start':
                f.put(MOD + '/controller.log', f.controller_prefix + f.state.replace(' generation=', ' STATE generation=', 1) + '\n')
            r = f.run(46000)
            self.assertEqual((r['state'], r['delay_ms']), ('wait', '0'))
            self.assertEqual(f.actions(), [])

    def test_old_boot_pid_disabled_stop_owner_reuse(self):
        for kind in ['old_boot', 'no_context', 'owner_reused', 'owner_exit', 'disabled', 'stop', 'old_pid', 'old_log', 'wrong_argv', 'multiple_ble']:
            f = self.fixture()
            if kind == 'old_boot': f.put('/test/boot', 'new-boot\n')
            if kind == 'no_context': f.path(MOD + '/native-boot-context').unlink()
            if kind == 'owner_reused': f.put('/proc/8279/stat', stat_line(8279, 110))
            if kind == 'owner_exit': f.path('/proc/8279/stat').unlink()
            if kind in ['disabled', 'stop']: f.put(MOD + ('/disable' if kind == 'disabled' else '/stop'), '')
            if kind in ['old_pid', 'old_log']:
                f.ble(14328, 200, '3100 READY version=1.0 unified pid=14328 mode=native_state\n')
                if kind == 'old_pid': f.put(NATIVE + '/penfix-native-state.pid', '11677\n')
                if kind == 'old_log':
                    size = len(f.path(NATIVE + '/penfix-native-state.txt').read_bytes())
                    f.put(MOD + '/native-boot-context', f'this-boot 8279 100 0.90 1:12:{size}:0 1:13:{len(f.controller_prefix)}:0\n')
            if kind == 'wrong_argv': f.put('/proc/14328/cmdline', b'com.oplus.ipemanager:ble\0extra\0')
            if kind == 'multiple_ble':
                f.put('/test/pids', '14328 6645\n')
                f.put('/proc/6645/cmdline', b'com.oplus.ipemanager:ble\0')
            r = f.run(46000)
            self.assertNotIn(r['state'], ['ready', 'signalled'], (kind, r))
            self.assertEqual(r['delay_ms'], '0', kind)
            self.assertEqual(f.actions(), [])

    def test_probe_read_only_even_no_context_or_existing_budget(self):
        for kind in ['ready', 'failure', 'no_context', 'budget', 'bt_off']:
            f = self.fixture()
            if kind in ['ready', 'no_context']:
                f.ble(14328, 200, '3100 READY version=1.0 unified pid=14328 mode=native_state\n')
            if kind == 'no_context': f.path(MOD + '/native-boot-context').unlink()
            if kind == 'budget': f.run(46000)
            if kind == 'bt_off': f.put('/test/bluetooth', '0\n')
            before = hashes(f.root)
            r = f.run(50000, probe=True)
            self.assertEqual(hashes(f.root), before)
            if kind == 'ready': self.assertEqual(r['state'], 'ready')
            if kind == 'no_context':
                self.assertEqual((r['state'], r['context'], r['ready_candidate']), ('stop', '0', '1'))
            if kind != 'budget': self.assertEqual(f.actions(), [])

    def test_concurrent_events_share_real_nonblocking_flock(self):
        f = self.fixture()
        with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
            results = list(pool.map(lambda _: f.run(46000), range(4)))
        self.assertEqual(sum(r['state'] == 'signalled' for r in results), 1, results)
        self.assertEqual(f.actions(), ['TERM 46000 14328'])

    def test_invalid_state_stops_without_resetting_budget(self):
        f = self.fixture()
        f.put(MOD + '/native-boot-recovery.state', 'v1 this-boot 8279 100 9 46000 14328:200 - 1010\n')
        r = f.run(50000)
        self.assertEqual((r['state'], r['reason']), ('stop', 'state_invalid'))
        self.assertEqual(f.actions(), [])
        # Crash between reservation and final signal-time commit: budget cannot
        # authorize another TERM, but a later proven READY still hands off.
        f.put(MOD + '/native-boot-recovery.state', 'v1 this-boot 8279 100 1 46000 14328:200 - 1010 reserved\n')
        r = f.run(50000)
        self.assertEqual((r['state'], r['reason']), ('stop', 'state_incomplete'))
        self.assertEqual(f.actions(), [])
        f.ble(6645, 4700, '47100 READY version=1.0 unified pid=6645 mode=native_state\n')
        self.assertEqual(f.run(50000)['state'], 'ready')
        self.assertEqual(f.actions(), ['RETIRE 8279'])

    def test_complete_line_checkpoint_excludes_pending_record(self):
        f = self.fixture()
        offset = len(f.native_prefix)
        f.put(MOD + '/native-boot-context', f'this-boot 8279 100 0.90 1:12:{offset}:1 1:13:{len(f.controller_prefix)}:0\n')
        f.put(NATIVE + '/penfix-native-state.txt', f.native_prefix + '3100 READY version=1.0 unified pid=14328 mode=native_state\n')
        self.assertEqual(f.run()['state'], 'wait')
        f.put(NATIVE + '/penfix-native-state.txt', f.native_prefix + '3100 READY version=1.0 unified pid=14328 mode=native_state\n3200 READY version=1.0 unified pid=14328 mode=native_state\n')
        self.assertEqual(f.run()['state'], 'ready')

    def test_retire_command_group_timeout_argument_boundary(self):
        # Capture argv at the actual launch boundary: shell -n alone would not
        # detect accidental interpolation/splitting of the embedded trap body.
        with tempfile.TemporaryDirectory(dir=ROOT / 'tests') as tmp:
            f = Path(tmp)
            code = DEFS + '\nPATH=/usr/bin:/bin\nBB=host_bb\nhost_bb() { printf "%s\\0" "$@" >"$ARGV_CAPTURE"; }\nnr_start() { echo 200; }\nowner=8279\nnr_retire\n'
            r = subprocess.run(['/bin/sh', '-c', code], env=dict(os.environ, ARGV_CAPTURE=str(f / 'argv')), text=True, capture_output=True, timeout=3)
            self.assertEqual(r.returncode, 0, r.stderr)
            args = (f / 'argv').read_bytes().decode().split('\0')[:-1]
            self.assertEqual(args[:11], ['setsid', 'host_bb', 'timeout', '-s', 'TERM', '-k', '1', '3', 'host_bb', 'sh', '-c'])
            self.assertIn(r'trap "kill -KILL \"-$group\"" TERM INT HUP', args[11])
            self.assertEqual(args[12:], ['pen-native-retire', 'host_bb', MOD + '/retire-hall.sh', '8279'])
            r = subprocess.run(['/bin/sh', '-n', '-c', args[11]], text=True, capture_output=True)
            self.assertEqual(r.returncode, 0, r.stderr)

    def test_retire_stop_kill_without_double_dash(self):
        # Exercise the actual helper cancellation function, including its
        # PID/starttime/PGID guard; the kill adapter rejects KSU's bad token.
        code = DEFS + '\nPATH=/usr/bin:/bin\nBB=host_bb\nhost_bb() { "$@"; }\nnr_args() { echo "pen-native-retire"; }\nnr_start() { echo 200; }\nnr_stat() { echo "3333 (runner) S 0 3333"; }\nretire_job=3333\nretire_start=200\nkill() { for arg in "$@"; do [ "$arg" = -- ] && return 2; done; echo "KILL $*"; }\nwait() { :; }\nnr_retire_stop\n'
        r = subprocess.run(['/bin/sh', '-c', code], text=True, capture_output=True, timeout=3)
        self.assertEqual(r.stdout.strip(), 'KILL -KILL -3333', r.stderr)
        self.assertNotIn('kill -TERM --', (ROOT / 'patched/service.sh').read_text())
        self.assertNotIn('kill -KILL --', SOURCE)

    def test_real_stat_parser(self):
        lines = SAMPLE.read_text().splitlines()
        code = DEFS + '\nPATH=/usr/bin:/bin\nBB=host_bb\nhost_bb() { "$@"; }\nhz=100\nnr_stat() { cat "$STAT_SAMPLE"; }\nt=$(nr_start 1)\necho "$t $(nr_start_ms "$t")"\n'
        for raw, expected in [(lines[1], '1884 18840'), (lines[2], '160620 1606200')]:
            with tempfile.TemporaryDirectory(dir=ROOT / 'tests') as tmp:
                p = Path(tmp) / 'stat'
                p.write_text(raw + '\n')
                r = subprocess.run(['/bin/sh', '-c', code], env=dict(os.environ, STAT_SAMPLE=str(p)), text=True, capture_output=True, timeout=3)
                self.assertEqual(r.stdout.strip(), expected, r.stderr)

    def test_service_group_cleanup_and_checkpoint(self):
        service = (ROOT / 'patched/service.sh').read_text()
        functions = service.split('recovery=\n', 1)[1].split('cleanup() {', 1)[0]
        for applet in ['sed', 'awk', 'tr', 'stat', 'dd', 'od']:
            functions = functions.replace('/data/adb/ksu/bin/busybox ' + applet + ' ', 'host_bb ' + applet + ' ')
        functions = functions.replace('"/proc/$1/stat"', '"$fixture/stat"').replace('"/proc/$recovery/cmdline"', '"$fixture/cmdline"')
        for ticks, cmdline, group, expected in [
            (200, f'app_process /system/bin penfix.boot.NativeBootEvents {MOD} 8279 ', 3333, 'KILL -TERM -3333'),
            (200, f'app_process64 /system/bin penfix.boot.NativeBootEvents {MOD} 8279 ', 3333, 'KILL -TERM -3333'),
            (210, f'app_process /system/bin penfix.boot.NativeBootEvents {MOD} 8279 ', 3333, ''),
            (200, 'unrelated process ', 3333, ''),
            (200, '', 3333, ''),
            (200, f'app_process /system/bin penfix.boot.NativeBootEvents {MOD} 8279 ', 1111, ''),
        ]:
            with tempfile.TemporaryDirectory(dir=ROOT / 'tests') as tmp:
                f = Path(tmp)
                (f / 'stat').write_text(stat_line(3333, ticks, group=group))
                (f / 'cmdline').write_bytes(cmdline.replace(' ', '\0').encode())
                code = 'PATH=/usr/bin:/bin\nhost_bb() { "$@"; }\n' + functions + '\nMODDIR=' + MOD + '\nchild=8279\nrecovery=3333\nrecovery_start=200\nkill() { for arg in "$@"; do [ "$arg" = -- ] && return 2; done; echo "KILL $*"; }\nwait() { :; }\nstop_recovery\n'
                r = subprocess.run(['/bin/sh', '-c', code], env=dict(os.environ, fixture=str(f)), text=True, capture_output=True, timeout=3)
                self.assertEqual(r.stdout.strip(), expected, r.stderr)
        # Execute the actual service capture function, with only stat adapted for macOS.
        with tempfile.TemporaryDirectory(dir=ROOT / 'tests') as tmp:
            f = Path(tmp)
            p = f / 'log'
            for value, expected in [('abc\npartial', '1:12:4:1'), ('abc\n', '1:12:4:0'), ('', '1:12:0:0')]:
                p.write_text(value)
                code = 'PATH=/usr/bin:/bin\nhost_bb() { if [ "$1" = stat ]; then echo "1:12:$(wc -c <\"$LOG\" | tr -d \" \")"; else "$@"; fi; }\n' + functions + '\nrecovery_log_mark "$LOG"\n'
                r = subprocess.run(['/bin/sh', '-c', code], env=dict(os.environ, LOG=str(p)), text=True, capture_output=True, timeout=3)
                self.assertEqual(r.stdout.strip(), expected, r.stderr)
        self.assertIn('setsid app_process /system/bin penfix.boot.NativeBootEvents "$MODDIR" "$child" 9>&- &', service)
        self.assertLess(service.index('stop c17fix_pen_haptic'), service.index('setsid app_process'))
        self.assertIn('rc=$?\n    stop_recovery', service)
        self.assertIn('cleanup() {\n    stop_recovery', service)
        self.assertNotIn('nr_pause', SOURCE)
        self.assertNotIn('while ', SOURCE)
        self.assertNotIn('sleep ', SOURCE)
        for script in ROOT.joinpath('patched').glob('*.sh'):
            r = subprocess.run(['/bin/sh', '-n', str(script)], text=True, capture_output=True)
            self.assertEqual(r.returncode, 0, r.stderr)


if __name__ == '__main__':
    unittest.main(verbosity=2)
