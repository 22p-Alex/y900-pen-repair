#!/usr/bin/env python3
"""Save read-only pen/Bluetooth snapshots without resetting logs or settings."""
import concurrent.futures
import datetime
import hashlib
import json
from pathlib import Path
import subprocess
import sys
from zoneinfo import ZoneInfo

ADB = '/Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb'
SERIAL = 'HA2Q67G1'
ROOT = Path(__file__).resolve().parent
QUERIES = {
    'identity': """id
date '+%Y-%m-%d %H:%M:%S %z'
cat /proc/sys/kernel/random/boot_id
cat /proc/uptime
getprop ro.product.device
getprop ro.product.model
getprop ro.board.platform
getprop ro.build.version.sdk
getprop sys.boot_completed
settings get global bluetooth_on
ps -A -o USER,PID,PPID,NAME,ARGS
""",
    'module_logs': """for f in /data/adb/modules/pen_controller/launcher.log /data/adb/modules/pen_controller/controller.log /data/adb/modules/pen_controller/status.txt /data/adb/modules/pen_controller/native-boot-context /data/adb/modules/pen_controller/native-boot-recovery.state /data/user/0/com.oplus.ipemanager/files/penfix-native-state.txt /data/user/0/com.oplus.ipemanager/files/penfix-native-state.pid; do
printf '\\nFILE %s\\n' "$f"
if [ -f "$f" ]; then cat "$f"; else printf 'ABSENT\\n'; fi
done
""",
    'bluetooth_manager': 'dumpsys bluetooth_manager\n',
    'app_package': 'dumpsys package com.oplus.ipemanager\n',
    'app_services': 'dumpsys activity services com.oplus.ipemanager\n',
    'recent_logcat': 'logcat -d -b all -v threadtime -t 14000\n',
    'vector_readonly': """CLASSPATH=/data/adb/modules/pen_controller/tools/vector-cli.apk app_process /system/bin org.matrix.vector.daemon.Cli modules ls
CLASSPATH=/data/adb/modules/pen_controller/tools/vector-cli.apk app_process /system/bin org.matrix.vector.daemon.Cli scope ls local.penfix.compat
""",
    'probe_trace': """for pid in $(pidof com.oplus.ipemanager:ble); do
printf '\\nCMDLINE %s\\n' "$pid"
od -An -v -tu1 /proc/$pid/cmdline
cat /proc/$pid/stat
done
/data/adb/ksu/bin/busybox sh -x /data/adb/modules/pen_controller/recover-native-boot.sh --probe $(cat /data/adb/modules/pen_controller/controller.pid)
""",
    'recovery_run': """STAGE=/data/local/tmp/pen-boot-argv-20261116_143636
cat "$STAGE/observer.log"
printf '\\nRECOVERY_STATE\\n'
cat /data/adb/modules/pen_controller/native-boot-recovery.state
printf '\\nCURRENT_NATIVE_PID\\n'
cat /data/user/0/com.oplus.ipemanager/files/penfix-native-state.pid
pidof com.oplus.ipemanager:ble
printf '\\nCURRENT_CONTROLLER\\n'
cat /data/adb/modules/pen_controller/status.txt
printf '\\nRECENT_FEEDBACK\\n'
tail -100 /data/adb/modules/pen_controller/feedback.log
printf '\\nHALL_AND_HAPTIC\\n'
getprop init.svc.c17fix_pen_hall
getprop init.svc.c17fix_pen_haptic
""",
    'module_files': """ls -l /data/adb/modules/pen_controller
ls -l /data/user/0/com.oplus.ipemanager/files/penfix*
sha256sum /data/adb/modules/pen_controller/adapter.apk /data/adb/modules/pen_controller/controller.dex /data/adb/modules/pen_controller/boot-events.dex /data/adb/modules/pen_controller/service.sh /data/adb/modules/pen_controller/recover-native-boot.sh
pm path local.penfix.compat
for f in /data/adb/modules/pen_controller/service.sh /data/adb/modules/pen_controller/retire-hall.sh /data/adb/modules/pen_controller/restore-hall.sh /data/adb/modules/pen_controller/module.prop /data/adb/modules/pen_controller/device-information.json; do
printf '\\nFILE %s\\n' "$f"
cat "$f"
done
getprop init.svc.c17fix_pen_hall
getprop init.svc.c17fix_pen_haptic
""",
}


def capture_one(label, directory):
    body = QUERIES[label]
    began = datetime.datetime.now(ZoneInfo('Asia/Shanghai')).isoformat()
    try:
        result = subprocess.run(
            [ADB, '-s', SERIAL, 'shell', "su -c 'sh -s'"],
            input=body.encode(), stdout=subprocess.PIPE, stderr=subprocess.PIPE,
            timeout=35, check=False,
        )
        stdout, stderr, code = result.stdout, result.stderr, result.returncode
    except subprocess.TimeoutExpired as error:
        stdout, stderr, code = error.stdout or b'', error.stderr or b'', 'timeout'
    (directory / (label + '.txt')).write_bytes(stdout)
    (directory / (label + '.stderr.txt')).write_bytes(stderr)
    return {'label': label, 'began': began, 'exit_code': code, 'bytes': len(stdout),
            'sha256': hashlib.sha256(stdout).hexdigest(), 'script': body}


if __name__ == '__main__':
    phase = sys.argv[1] if len(sys.argv) > 1 else 'before'
    if not phase.replace('_', '').replace('-', '').isalnum():
        raise SystemExit('invalid phase')
    directory = ROOT / phase
    directory.mkdir(parents=True, exist_ok=False)
    labels = sys.argv[2:] or list(QUERIES)
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        results = list(pool.map(lambda label: capture_one(label, directory), labels))
    (directory / 'manifest.json').write_text(json.dumps(results, ensure_ascii=False, indent=2))
    print(json.dumps({'path': str(directory), 'results': [
        {k: v for k, v in r.items() if k != 'script'} for r in results]}, ensure_ascii=False))
