#!/usr/bin/env python3
"""Install the argv guard correction with exact backups and an isolated rollback."""
import datetime
import hashlib
import json
from pathlib import Path
import shlex
import subprocess
from zoneinfo import ZoneInfo

ADB = '/Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb'
SERIAL = 'HA2Q67G1'
BOOT = '1b7802f5-524f-4309-a23e-99bb83554ba0'
OWNER = '8465'
OWNER_START = '1872'
MOD = '/data/adb/modules/pen_controller'
ROOT = Path(__file__).resolve().parent
OLD_HELPER_SHA = '9b1d6646ae26d65ec3924eb2561cbe64cf4327eb7ca28fdccd02126d1cdf23b7'


def digest(data):
    return hashlib.sha256(data).hexdigest()


def adb(args, data=None, timeout=35):
    result = subprocess.run([ADB, '-s', SERIAL] + args, input=data,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout)
    if result.returncode:
        raise RuntimeError(f'ADB {args[:1]} failed: {result.returncode}\n'
                           f'{result.stdout.decode(errors="replace")}\n'
                           f'{result.stderr.decode(errors="replace")}')
    return result.stdout


def root_script(body):
    return adb(['shell', "su -c 'sh -s'"], body.encode())


if __name__ == '__main__':
    evidence = ROOT / 'evidence'
    evidence.mkdir(exist_ok=False)
    stamp = datetime.datetime.now(ZoneInfo('Asia/Shanghai')).strftime('%Y%m%d_%H%M%S')
    backup = '/data/adb/pen_controller_boot_argv/' + stamp
    stage = '/data/local/tmp/pen-boot-argv-' + stamp
    old_helper = adb(['exec-out', "su -c 'cat /data/adb/modules/pen_controller/recover-native-boot.sh'"])
    old_prop = adb(['exec-out', "su -c 'cat /data/adb/modules/pen_controller/module.prop'"])
    if digest(old_helper) != OLD_HELPER_SHA:
        raise SystemExit('helper changed since diagnosis; installation aborted')
    new_helper = (ROOT / 'patched/recover-native-boot.sh').read_bytes()
    prop_text = old_prop.decode()
    if 'version=1.0.13-boot-events\n' not in prop_text or 'versionCode=37\n' not in prop_text:
        raise SystemExit('unexpected module version; installation aborted')
    new_prop = prop_text.replace('version=1.0.13-boot-events\n', 'version=1.0.14-boot-argv\n').replace('versionCode=37\n', 'versionCode=38\n').encode()
    (evidence / 'recover-native-boot.before.sh').write_bytes(old_helper)
    (evidence / 'module.before.prop').write_bytes(old_prop)
    (ROOT / 'patched/module.prop').write_bytes(new_prop)
    archive = adb(['exec-out', "su -c 'tar -C /data/adb/modules -cf - pen_controller'"], timeout=45)
    (evidence / 'module_before.tar').write_bytes(archive)
    preflight = f"""set -e
[ "$(id -u)" = 0 ]
[ "$(cat /proc/sys/kernel/random/boot_id)" = {shlex.quote(BOOT)} ]
[ "$(cat {MOD}/controller.pid)" = {OWNER} ]
[ "$(/data/adb/ksu/bin/busybox sed 's/^.*) //' /proc/{OWNER}/stat | /data/adb/ksu/bin/busybox awk '{{print $20}}')" = {OWNER_START} ]
[ ! -e {MOD}/disable ]
[ ! -e {MOD}/stop ]
[ ! -e {backup} ]
mkdir -p {stage}
"""
    (evidence / 'preflight.txt').write_bytes(root_script(preflight))
    adb(['push', str(ROOT / 'patched/recover-native-boot.sh'), stage + '/recover-native-boot.sh'])
    adb(['push', str(ROOT / 'patched/module.prop'), stage + '/module.prop'])
    new_sha = digest(new_helper)
    new_prop_sha = digest(new_prop)
    old_prop_sha = digest(old_prop)
    rollback = f"""#!/system/bin/sh
set -e
MOD={MOD}
BACK={backup}
[ "$(id -u)" = 0 ]
[ "$(sha256sum "$MOD/recover-native-boot.sh" | cut -d ' ' -f 1)" = {new_sha} ]
[ "$(sha256sum "$MOD/module.prop" | cut -d ' ' -f 1)" = {new_prop_sha} ]
[ "$(sha256sum "$BACK/recover-native-boot.sh" | cut -d ' ' -f 1)" = {OLD_HELPER_SHA} ]
[ "$(sha256sum "$BACK/module.prop" | cut -d ' ' -f 1)" = {old_prop_sha} ]
cp -p "$BACK/recover-native-boot.sh" "$MOD/.recover-native-boot.rollback.tmp"
cp -p "$BACK/module.prop" "$MOD/.module.prop.rollback.tmp"
mv -f "$MOD/.recover-native-boot.rollback.tmp" "$MOD/recover-native-boot.sh"
mv -f "$MOD/.module.prop.rollback.tmp" "$MOD/module.prop"
printf 'Restored only recovery helper and module version.\\n'
"""
    (ROOT / 'rollback.sh').write_text(rollback)
    adb(['push', str(ROOT / 'rollback.sh'), stage + '/rollback.sh'])
    install = f"""#!/system/bin/sh
set -e
MOD={MOD}
BACK={backup}
STAGE={stage}
[ "$(cat /proc/sys/kernel/random/boot_id)" = {shlex.quote(BOOT)} ]
[ "$(cat "$MOD/controller.pid")" = {OWNER} ]
[ "$(/data/adb/ksu/bin/busybox sed 's/^.*) //' /proc/{OWNER}/stat | /data/adb/ksu/bin/busybox awk '{{print $20}}')" = {OWNER_START} ]
[ ! -e "$MOD/disable" ]
[ ! -e "$MOD/stop" ]
[ "$(sha256sum "$MOD/recover-native-boot.sh" | cut -d ' ' -f 1)" = {OLD_HELPER_SHA} ]
[ "$(sha256sum "$MOD/module.prop" | cut -d ' ' -f 1)" = {old_prop_sha} ]
[ "$(sha256sum "$STAGE/recover-native-boot.sh" | cut -d ' ' -f 1)" = {new_sha} ]
[ "$(sha256sum "$STAGE/module.prop" | cut -d ' ' -f 1)" = {new_prop_sha} ]
/data/adb/ksu/bin/busybox sh -n "$STAGE/recover-native-boot.sh"
mkdir -p "$BACK"
chmod 700 "$BACK"
cp -p "$MOD/recover-native-boot.sh" "$BACK/recover-native-boot.sh"
cp -p "$MOD/module.prop" "$BACK/module.prop"
cp "$STAGE/rollback.sh" "$BACK/rollback.sh"
chmod 700 "$BACK/rollback.sh"
complete=0
rollback_partial() {{
    if [ "$complete" != 1 ]; then
        cp -p "$BACK/recover-native-boot.sh" "$MOD/.recover-native-boot.restore.tmp"
        mv -f "$MOD/.recover-native-boot.restore.tmp" "$MOD/recover-native-boot.sh"
        cp -p "$BACK/module.prop" "$MOD/.module.prop.restore.tmp"
        mv -f "$MOD/.module.prop.restore.tmp" "$MOD/module.prop"
    fi
}}
trap rollback_partial EXIT
cp -p "$MOD/recover-native-boot.sh" "$MOD/.recover-native-boot.install.tmp"
cat "$STAGE/recover-native-boot.sh" >"$MOD/.recover-native-boot.install.tmp"
cp -p "$MOD/module.prop" "$MOD/.module.prop.install.tmp"
cat "$STAGE/module.prop" >"$MOD/.module.prop.install.tmp"
mv -f "$MOD/.recover-native-boot.install.tmp" "$MOD/recover-native-boot.sh"
mv -f "$MOD/.module.prop.install.tmp" "$MOD/module.prop"
[ "$(sha256sum "$MOD/recover-native-boot.sh" | cut -d ' ' -f 1)" = {new_sha} ]
[ "$(sha256sum "$MOD/module.prop" | cut -d ' ' -f 1)" = {new_prop_sha} ]
complete=1
printf 'BACKUP %s\\n' "$BACK"
sha256sum "$MOD/recover-native-boot.sh" "$MOD/module.prop" "$MOD/service.sh" "$MOD/controller.dex" "$MOD/adapter.apk" "$MOD/boot-events.dex" "$MOD/retire-hall.sh"
/data/adb/ksu/bin/busybox sh "$MOD/recover-native-boot.sh" --probe {OWNER}
"""
    (ROOT / 'install_device.sh').write_text(install)
    installed = root_script(install)
    (evidence / 'install_result.txt').write_bytes(installed)
    manifest = {'time': datetime.datetime.now(ZoneInfo('Asia/Shanghai')).isoformat(),
                'serial': SERIAL, 'boot_id': BOOT, 'owner_pid': OWNER, 'owner_start_ticks': OWNER_START,
                'device_backup': backup, 'device_stage': stage,
                'changed': [{'path': MOD + '/recover-native-boot.sh', 'before_sha256': OLD_HELPER_SHA, 'after_sha256': new_sha},
                            {'path': MOD + '/module.prop', 'before_sha256': old_prop_sha, 'after_sha256': new_prop_sha}],
                'module_archive_sha256': digest(archive), 'module_archive_bytes': len(archive),
                'rollback': backup + '/rollback.sh'}
    (ROOT / 'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2))
    print(installed.decode(errors='replace'))
    print(json.dumps(manifest, ensure_ascii=False))
