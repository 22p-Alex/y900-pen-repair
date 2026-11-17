#!/usr/bin/env python3
"""One user-authorized reboot, followed only by bounded read-only observation."""
import concurrent.futures
import datetime
import importlib.util
import json
from pathlib import Path
import re
import subprocess
import sys
import time
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parent
WORKSPACE = ROOT.parents[2]
ADB = str(WORKSPACE / '.tools/platform-tools/adb')
SERIAL = 'HA2Q67G1'
EXPECTED_HELPER = 'f1ad3a091e4d9d3140e62cf68d2972d6250e7693aab7c015b96c4dc0254cf009'
MOD = '/data/adb/modules/pen_controller'
spec = importlib.util.spec_from_file_location('pen_capture',
    WORKSPACE / 'diagnostics/2026-11-16_y900/pen_bluetooth_restart_1426/capture.py')
capture = importlib.util.module_from_spec(spec)
spec.loader.exec_module(capture)
capture.QUERIES['feedback'] = 'tail -c 180000 /data/adb/modules/pen_controller/feedback.log\n'
capture.QUERIES['keyguard'] = 'dumpsys window policy\ndumpsys user\n'
capture.QUERIES['probe'] = """owner=$(cat /data/adb/modules/pen_controller/controller.pid 2>/dev/null)
case "$owner" in ''|*[!0-9]*) ;; *) /data/adb/ksu/bin/busybox sh /data/adb/modules/pen_controller/recover-native-boot.sh --probe "$owner" ;; esac
"""
capture.QUERIES['runtime_tokens'] = """for pid in $(cat /data/adb/modules/pen_controller/controller.pid 2>/dev/null) $(pidof com.oplus.ipemanager:ble); do
printf '\\nPID %s\\n' "$pid"
cat /proc/$pid/stat
od -An -v -tu1 /proc/$pid/cmdline
done
"""


def local_time():
    return datetime.datetime.now(ZoneInfo('Asia/Shanghai')).isoformat()


def adb(args, body=None, timeout=20):
    return subprocess.run([ADB, '-s', SERIAL] + args, input=body,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout)


def root(body, timeout=20):
    return adb(['shell', "su -c 'sh -s'"], body.encode(), timeout)


def snapshot(run, phase, labels):
    directory = run / phase
    directory.mkdir(exist_ok=False)
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        records = list(pool.map(lambda label: capture.capture_one(label, directory), labels))
    (directory / 'manifest.json').write_text(json.dumps(records, ensure_ascii=False, indent=2))
    return records


QUICK = """printf 'BOOT_ID '
cat /proc/sys/kernel/random/boot_id
printf 'UPTIME '
cat /proc/uptime
printf 'BOOT_COMPLETED '
getprop sys.boot_completed
printf 'BLUETOOTH_ON '
settings get global bluetooth_on
printf 'CE_AVAILABLE '
getprop sys.user.0.ce_available
printf 'CONTEXT '
cat /data/adb/modules/pen_controller/native-boot-context 2>/dev/null
printf 'CONTROLLER_PID '
cat /data/adb/modules/pen_controller/controller.pid 2>/dev/null
printf 'NATIVE_PID '
cat /data/user/0/com.oplus.ipemanager/files/penfix-native-state.pid 2>/dev/null
printf 'BLE_PIDS '
pidof com.oplus.ipemanager:ble
owner=$(cat /data/adb/modules/pen_controller/controller.pid 2>/dev/null)
case "$owner" in ''|*[!0-9]*) ;; *) /data/adb/ksu/bin/busybox sh /data/adb/modules/pen_controller/recover-native-boot.sh --probe "$owner" ;; esac
printf '\\nPROCESS_LIST\\n'
ps -A -o USER,PID,PPID,NAME,ARGS | grep -E 'penfix|com.oplus.ipemanager|pen_controller' | grep -v 'grep -E'
printf '\\nRECENT_LAUNCHER\\n'
tail -24 /data/adb/modules/pen_controller/launcher.log
"""


def monitor(run, old_boot):
    began = time.monotonic()
    deadline = began + 300
    checks = run / 'boot_observation'
    checks.mkdir(exist_ok=False)
    index = 0
    current_boot = None
    while time.monotonic() < deadline:
        index += 1
        try:
            result = root(QUICK, timeout=18)
            text = result.stdout.decode(errors='replace')
            (checks / f'{index:03d}.txt').write_bytes(result.stdout)
            (checks / f'{index:03d}.stderr.txt').write_bytes(result.stderr)
            fields = {}
            for line in text.splitlines():
                key, _, value = line.partition(' ')
                if key in ['BOOT_ID', 'UPTIME', 'BOOT_COMPLETED', 'BLUETOOTH_ON', 'CE_AVAILABLE', 'CONTEXT', 'CONTROLLER_PID', 'NATIVE_PID', 'BLE_PIDS']:
                    fields[key] = value.strip()
            current_boot = fields.get('BOOT_ID')
            fresh = bool(current_boot and current_boot != old_boot)
            context = fields.get('CONTEXT', '').split()
            owner = fields.get('CONTROLLER_PID')
            context_ok = len(context) == 6 and context[0] == current_boot and context[1] == owner
            probe = next((line for line in text.splitlines() if line.startswith('NATIVE_BOOT_RESULT ')), '')
            probe_fields = dict(token.split('=', 1) for token in probe.split()[1:] if '=' in token)
            ready = fresh and context_ok and probe_fields.get('state') == 'ready' and probe_fields.get('ready') == '1'
            observer_pattern = r'penfix\.boot\.NativeBootEvents ' + re.escape(MOD) + ' ' + re.escape(str(owner)) + r'(?:\s|$)'
            observer = any(re.search(observer_pattern, line)
                           for line in text.split('\nRECENT_LAUNCHER\n', 1)[0].splitlines())
            record = {'time': local_time(), 'check': index, 'elapsed_seconds': round(time.monotonic() - began, 1),
                      'adb_exit_code': result.returncode, 'fresh_boot': fresh, 'fields': fields,
                      'probe': probe_fields, 'observer_running': observer}
            (checks / f'{index:03d}.json').write_text(json.dumps(record, ensure_ascii=False, indent=2))
            print(json.dumps(record, ensure_ascii=False), flush=True)
            if ready and not observer:
                snapshot(run, 'auto_recovered', ['identity', 'module_logs', 'bluetooth_manager', 'feedback',
                         'app_services', 'module_files', 'keyguard', 'probe', 'runtime_tokens'])
                answer = {'time': local_time(), 'automatic_native_ready': True, 'boot_id': current_boot,
                          'manual_recovery_used': False, 'observation_seconds': round(time.monotonic() - began, 1)}
                (run / 'observation_result.json').write_text(json.dumps(answer, ensure_ascii=False, indent=2))
                print(json.dumps({'event': 'automatic_recovery_observed', 'path': str(run), **answer}, ensure_ascii=False), flush=True)
                return
        except subprocess.TimeoutExpired:
            print(json.dumps({'time': local_time(), 'check': index, 'event': 'adb_or_root_not_ready'}), flush=True)
        time.sleep(12)
    snapshot(run, 'window_end', ['identity', 'module_logs', 'bluetooth_manager', 'feedback', 'app_services', 'keyguard', 'probe'])
    answer = {'time': local_time(), 'automatic_native_ready': False, 'boot_id': current_boot,
              'manual_recovery_used': False, 'observation_seconds': round(time.monotonic() - began, 1)}
    (run / 'observation_result.json').write_text(json.dumps(answer, ensure_ascii=False, indent=2))
    print(json.dumps({'event': 'observation_window_ended', 'path': str(run), **answer}, ensure_ascii=False), flush=True)


if __name__ == '__main__':
    if len(sys.argv) == 2 and sys.argv[1] == 'reboot':
        run = ROOT / datetime.datetime.now(ZoneInfo('Asia/Shanghai')).strftime('%Y%m%d_%H%M%S')
        run.mkdir(exist_ok=False)
        records = snapshot(run, 'before', ['identity', 'module_logs', 'bluetooth_manager', 'feedback', 'module_files', 'keyguard'])
        if any(record['exit_code'] != 0 for record in records):
            raise SystemExit('baseline capture failed; no reboot issued')
        preflight = root(f"""set -e
[ "$(getprop ro.product.device)" = TB522FU ]
[ "$(getprop ro.product.model)" = OPD2511 ]
[ "$(getprop ro.build.version.sdk)" = 37 ]
[ "$(sha256sum {MOD}/recover-native-boot.sh | cut -d ' ' -f 1)" = {EXPECTED_HELPER} ]
[ ! -e {MOD}/disable ]
[ ! -e {MOD}/stop ]
cat /proc/sys/kernel/random/boot_id
""")
        if preflight.returncode:
            raise SystemExit('reboot preflight failed; no reboot issued')
        old_boot = preflight.stdout.decode().strip()
        request = {'time': local_time(), 'serial': SERIAL, 'old_boot_id': old_boot,
                   'authorized_by_user': '你重启检查一下', 'reboot_command': [ADB, '-s', SERIAL, 'reboot'],
                   'boot_observation_only': True}
        (run / 'reboot_request.json').write_text(json.dumps(request, ensure_ascii=False, indent=2))
        print(json.dumps({'event': 'reboot_requested', 'path': str(run), **request}, ensure_ascii=False), flush=True)
        reboot = adb(['reboot'])
        (run / 'reboot.stdout.txt').write_bytes(reboot.stdout)
        (run / 'reboot.stderr.txt').write_bytes(reboot.stderr)
        if reboot.returncode:
            raise SystemExit('adb reboot failed')
        monitor(run, old_boot)
    elif len(sys.argv) >= 4 and sys.argv[1] == 'collect':
        run = ROOT / sys.argv[2]
        if run.parent != ROOT or not run.is_dir():
            raise SystemExit('invalid run')
        records = snapshot(run, sys.argv[3], sys.argv[4:] or ['identity', 'module_logs', 'bluetooth_manager', 'feedback', 'keyguard', 'probe'])
        print(json.dumps({'path': str(run / sys.argv[3]), 'results': [{k: v for k, v in r.items() if k != 'script'} for r in records]}, ensure_ascii=False))
    else:
        raise SystemExit('usage: boot_check.py reboot | collect RUN PHASE [LABEL ...]')
