#!/usr/bin/env python3
"""Read-only Y900 probes. No --execute + --serial means offline planning only."""
import argparse
import base64
from datetime import datetime, timezone
from pathlib import Path
import shlex
import re
import subprocess
import sys
import time
import uuid

ROOT = Path(__file__).resolve().parent
ADB = Path('/Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb')
NODES = {
    'hall2': '/sys/devices/virtual/hall/och1909/hall2',
    'hall3': '/sys/devices/virtual/hall/och1909/hall3',
    'tx': '/sys/bus/i2c/devices/11-0041/tx_status',
    'backlight': '/sys/class/backlight/panel0-backlight/bl_power',
}
PEN = 'DC:EB:4D:06:AC:79'

PRELUDE = r'''#!/system/bin/sh
# Device state is read only. Only an explicitly staged probe under /data/local/tmp
# may be created/deleted. No service, Bluetooth, setting, module or sysfs writes.
set -u
read_file() {
    printf 'FILE %s\n' "$1"
    if [ -r "$1" ]; then
        cat "$1" || printf 'READ_FAILED %s\n' "$1"
        printf '\n'
    else
        printf 'UNREADABLE_OR_ABSENT %s\n' "$1"
    fi
}
point() {
    printf 'POINT %s\n' "$1"
    read_file /proc/uptime
    read_file /sys/kernel/uevent_seqnum
    read_file /proc/uptime
    read_file /proc/net/netlink
    read_file /proc/sys/net/core/rmem_default
    read_file /proc/sys/net/core/rmem_max
    printf 'PROPERTY init.svc.c17fix_pen_hall='
    getprop init.svc.c17fix_pen_hall
    read_file /sys/devices/virtual/hall/och1909/hall2
    read_file /sys/devices/virtual/hall/och1909/hall3
    read_file /sys/class/backlight/panel0-backlight/bl_power
    read_file /sys/bus/i2c/devices/11-0041/tx_status
}
wake_snapshot() {
    read_file /proc/interrupts
    read_file /sys/devices/virtual/hall/och1909/power/wakeup
    read_file /sys/power/wakeup_count
    read_file /sys/power/suspend_stats/success
    read_file /sys/power/suspend_stats/fail
    read_file /sys/kernel/debug/suspend_stats
    read_file /sys/kernel/wakeup_reasons/last_resume_reason
    read_file /sys/kernel/debug/wakeup_sources
    for pen_wake_dir in /sys/class/wakeup/*; do
        [ -d "$pen_wake_dir" ] || continue
        printf 'WAKEUP_DIR %s\n' "$pen_wake_dir"
        for pen_wake_field in name event_count wakeup_count active_count \
            expire_count active_time_ms total_time_ms max_time_ms last_change_ms; do
            read_file "$pen_wake_dir/$pen_wake_field"
        done
        if [ -e "$pen_wake_dir/device" ]; then
            readlink -f "$pen_wake_dir/device"
            read_file "$pen_wake_dir/device/power/wakeup"
        fi
    done
    printf 'KERNEL_WAKE_MESSAGES_READ_ONLY (compare old/new lines; do not clear ring buffer)\n'
    dmesg | grep -iE 'hall|och1909|PM: suspend|PM: resume|wakeup|resume reason'
    printf 'DUMPSYS_POWER\n'
    dumpsys power
}
bt_snapshot() {
    printf 'DUMPSYS_BLUETOOTH_MANAGER\n'
    dumpsys bluetooth_manager
}
'''


def parser():
    p = argparse.ArgumentParser(description=__doc__, epilog=(
        'Offline example: collect.py --dry-run --serial SERIAL --mode events. '
        'Future device use requires BOTH --execute and --serial. '
        'Manual physical pickup/dock/screen/charging actions only; see README.md.'))
    p.add_argument('--dry-run', action='store_true', help='print commands/stdin; NEVER invoke adb')
    p.add_argument('--execute', action='store_true', help='explicitly permit future device execution')
    p.add_argument('--serial', help='exact adb transport serial; never auto-select a device')
    p.add_argument('--mode', choices=['snapshot', 'hall', 'events', 'suspend', 'property'], default='snapshot')
    p.add_argument('--window', type=int, default=30, help='bounded observation seconds (1..3600)')
    p.add_argument('--label', default='idle', help='e.g. idle, busy-charge-screen, pickup, dock, no-action')
    p.add_argument('--nodes', choices=['hall', 'tx', 'backlight'], default='hall', help='nodes for hall/poll mode')
    p.add_argument('--controller-pid', type=int, help='optional known controller PID; map socket inode/namespace')
    p.add_argument('--probe-dex', type=Path, default=ROOT / 'build/event-probe.dex')
    p.add_argument('--property-bin', type=Path, default=ROOT / 'build/property-wait')
    p.add_argument('--output', type=Path, help='execution log, MUST remain below this probes directory')
    return p


def adb_command(serial):
    # One complete remote argument. Do NOT split su -c or append commands after it.
    return [str(ADB), '-s', serial, 'shell', "su -c 'sh -s'"]


def display_command(command):
    # The final argument is a constant with no expansion characters; this form
    # makes the required remote su quoting directly reviewable in dry-run logs.
    return shlex.join(command[:-1]) + ' "' + command[-1] + '"'


def rate_summary(text):
    pattern = (r'^POINT RATE_(BEFORE|AFTER)\nFILE /proc/uptime\n'
               r'([0-9.]+)[ \t]+[0-9.]+\n\s*FILE /sys/kernel/uevent_seqnum\n'
               r'([0-9]+)\n\s*FILE /proc/uptime\n([0-9.]+)')
    points = {m[0]: (float(m[1]), int(m[2]), float(m[3]))
              for m in re.findall(pattern, text, re.MULTILINE)}
    if set(points) != {'BEFORE', 'AFTER'}:
        return 'UEVENT_RATE_INCONCLUSIVE: two readable RATE samples were not found.'
    t1a, s1, t1b = points['BEFORE']
    t2a, s2, t2b = points['AFTER']
    dt_min, dt_max = t2a - t1b, t2b - t1a
    if s2 < s1 or t1b < t1a or t2b < t2a or dt_min <= 0:
        return 'UEVENT_RATE_INCONCLUSIVE: reset/reboot or invalid/overlapping time intervals.'
    midpoint_dt = (dt_min + dt_max) / 2
    delta = s2 - s1
    return (f'UEVENT_RATE_ESTIMATE delta_seq={delta} midpoint_seconds={midpoint_dt:.6f} '
            f'events_per_second={delta / midpoint_dt:.6f} '
            f'read_bracket_rate=[{delta / dt_max:.6f},{delta / dt_min:.6f}] '
            '(global generation average, NOT per-socket delivery or peak rate)')


def stage(path, remote_name, remote_dir, dry):
    if not dry and not path.is_file():
        raise ValueError(f'Missing artifact: {path}. Build it locally first; no adb was invoked.')
    payload = f'<BASE64 OF {path}; omitted in dry-run>' if dry else base64.b64encode(path.read_bytes()).decode('ascii')
    return f'''
pen_probe_tmp={shlex.quote(remote_dir)}
cleanup() {{
    case "$pen_probe_tmp" in /data/local/tmp/pen_event_v2_*)
        rm -rf -- "$pen_probe_tmp" ;;
    esac
}}
trap cleanup EXIT
trap 'exit 130' INT TERM HUP
mkdir -m 700 "$pen_probe_tmp" || exit 1
base64 -d > "$pen_probe_tmp/{remote_name}" <<'PEN_EVENT_V2_PAYLOAD'
{payload}
PEN_EVENT_V2_PAYLOAD
[ "$?" -eq 0 ] || exit 1
[ -s "$pen_probe_tmp/{remote_name}" ] || exit 1
'''


def controller_snapshot(pid):
    if pid is None:
        return "printf 'CONTROLLER_PID_NOT_GIVEN: match netlink inode to /proc/PID/fd manually\\n'\n"
    return f'''
printf 'CONTROLLER_PID {pid} (netlink Pid is a port ID, NOT necessarily this PID)\\n'
readlink /proc/self/ns/net
readlink /proc/{pid}/ns/net
read_file /proc/{pid}/net/netlink
for pen_fd in /proc/{pid}/fd/*; do
    [ -e "$pen_fd" ] || [ -L "$pen_fd" ] || continue
    printf 'FD %s ' "$pen_fd"
    readlink "$pen_fd"
done
'''


def make_plan(a, dry):
    remote_dir = '/data/local/tmp/pen_event_v2_' + uuid.uuid4().hex
    common = PRELUDE + f"printf 'LABEL %s MODE %s\\n' {shlex.quote(a.label)} {shlex.quote(a.mode)}\n"
    common += 'id\nuname -a\ngetprop ro.product.model\ngetprop ro.build.version.sdk\n'
    inode = controller_snapshot(a.controller_pid)
    if a.mode == 'suspend':
        # Close the first adb shell before the host wait. No live polling/logcat
        # or heartbeat during the middle interval; USB can still prevent suspend.
        scripts = []
        for marker in ['SUSPEND_BEFORE', 'SUSPEND_AFTER']:
            body = common + f'point {marker}\n' + inode + 'wake_snapshot\n'
            if a.probe_dex.is_file() or dry:
                body += stage(a.probe_dex, 'probe.dex', remote_dir + '_' + marker.lower(), dry)
                body += 'CLASSPATH="$pen_probe_tmp/probe.dex" /system/bin/app_process /system/bin PenEventProbe clocks\n'
            else:
                body += "printf 'NO_CLOCK_PROBE: use suspend_stats + resume reason; absence is inconclusive\\n'\n"
            scripts.append((marker, body))
        return scripts, remote_dir
    body = common + 'point BEFORE\n' + inode
    if a.mode == 'snapshot':
        body += 'wake_snapshot\nbt_snapshot\n'
        # Adjacent sequence samples isolate the rate window from slow dumpsys.
        body += f'point RATE_BEFORE\nsleep {a.window}\npoint RATE_AFTER\n'
        body += inode + 'wake_snapshot\nbt_snapshot\n'
    elif a.mode in ('hall', 'events'):
        body += 'wake_snapshot\nbt_snapshot\n'
        body += stage(a.probe_dex, 'probe.dex', remote_dir, dry)
        if a.mode == 'hall':
            paths = [NODES['hall2'], NODES['hall3']] if a.nodes == 'hall' else [NODES[a.nodes]]
            args = ' '.join(shlex.quote(x) for x in paths)
            body += f'CLASSPATH="$pen_probe_tmp/probe.dex" /system/bin/app_process /system/bin PenEventProbe sysfs {a.window} {args}\n'
        else:
            body += f'CLASSPATH="$pen_probe_tmp/probe.dex" /system/bin/app_process /system/bin PenEventProbe events {a.window} {PEN}\n'
        body += 'pen_probe_status=$?\npoint AFTER\n' + inode + 'wake_snapshot\nbt_snapshot\nexit "$pen_probe_status"\n'
    else:
        body += stage(a.property_bin, 'property-wait', remote_dir, dry)
        body += 'chmod 700 "$pen_probe_tmp/property-wait"\n'
        body += f'"$pen_probe_tmp/property-wait" init.svc.c17fix_pen_hall {a.window}\npen_probe_status=$?\npoint AFTER\nexit "$pen_probe_status"\n'
    return [(a.mode.upper(), body)], remote_dir


def checked_output(path):
    path = path.resolve()
    try:
        path.relative_to(ROOT)
    except ValueError:
        raise ValueError(f'Output must remain under {ROOT}')
    return path


def run_remote(command, script, out):
    print('Executing:', display_command(command), flush=True)
    out.write('$ ' + display_command(command) + '\nSTDIN:\n' + script + '\nOUTPUT:\n')
    out.flush()
    proc = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True)
    try:
        # A small probe dex fits the pipe, but write stdin on a worker to avoid
        # blocking on a full stdout pipe while staging a larger artifact.
        import threading
        errors = []
        def send():
            try:
                proc.stdin.write(script)
                proc.stdin.close()
            except (BrokenPipeError, OSError) as e:
                errors.append(str(e))
        sender = threading.Thread(target=send, daemon=True)
        sender.start()
        for line in proc.stdout:
            print(line, end='', flush=True)
            out.write(line)
            out.flush()
        code = proc.wait()
        sender.join()
        if errors:
            out.write('STDIN_WRITE_ERROR ' + '; '.join(errors) + '\n')
        return code
    except KeyboardInterrupt:
        proc.terminate()
        proc.wait()
        raise


def main(argv=None):
    p = parser()
    a = p.parse_args(argv)
    if not 1 <= a.window <= 3600:
        p.error('--window must be 1..3600')
    if a.controller_pid is not None and a.controller_pid <= 0:
        p.error('--controller-pid must be positive')
    if a.serial and (a.serial.startswith('-') or any(c.isspace() for c in a.serial)):
        p.error('--serial must be a transport serial without whitespace or leading dash')
    dry = a.dry_run or not a.execute or not a.serial
    try:
        if a.output:
            checked_output(a.output)
        plan, remote_dir = make_plan(a, dry)
        command = adb_command(a.serial or '<serial>')
        if dry:
            print('DRY_RUN: no adb invocation; no device discovery; no device changes.')
            if not a.serial or not a.execute:
                print('Usage for FUTURE device use: --execute --serial SERIAL --mode MODE')
            print('Manual observations: pickup AND dock separately; do not change settings/services.')
            for i, (name, script) in enumerate(plan):
                if i:
                    print(f'HOST_ONLY_WAIT {a.window}s; close adb first; manually screen off/pick up once.')
                print(f'COMMAND [{name}]: {display_command(command)}\nSTDIN_BEGIN\n{script}STDIN_END')
            print('Cleanup: trap removes staged files. If interrupted, use the same root stdin form')
            print(f'and remove only {remote_dir} (suspend adds _suspend_before / _suspend_after).')
            return 0
        if not ADB.is_file():
            raise ValueError(f'adb is absent: {ADB}; no device command was run.')
        output = checked_output(a.output or ROOT / 'evidence' /
                                (datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%SZ') +
                                 '_' + a.mode + '_' + uuid.uuid4().hex[:8] + '.log'))
        output.parent.mkdir(parents=True, exist_ok=True)
        with output.open('x', encoding='utf-8') as out:
            out.write('READ_ONLY_PROBE\n')
            for i, (name, script) in enumerate(plan):
                if i:
                    message = (f'HOST_ONLY_WAIT {a.window}s: the adb shell is closed. '
                               'Manually screen off, let AP suspend, then pick up/dock once. '
                               'Do not run concurrent adb polling. See README validity rules.')
                    print(message, flush=True)
                    out.write(message + '\n')
                    time.sleep(a.window)
                code = run_remote(command, script, out)
                if code:
                    print(f'Probe/transport exit {code}. No repair/retry was attempted. Log: {output}', file=sys.stderr)
                    return code
            if a.mode == 'snapshot':
                out.flush()
                summary = rate_summary(output.read_text(encoding='utf-8'))
                print(summary)
                out.write('HOST_SUMMARY ' + summary + '\n')
        print(f'Evidence: {output}')
        return 0
    except (OSError, ValueError) as e:
        print(str(e), file=sys.stderr)
        return 2


if __name__ == '__main__':
    sys.exit(main())
