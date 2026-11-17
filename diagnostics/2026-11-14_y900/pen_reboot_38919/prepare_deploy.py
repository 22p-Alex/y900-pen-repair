#!/usr/bin/env python3
"""Stage the exact-device boot recovery patch and guarded rollback."""

from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo
import hashlib
import json
import re
import shutil


ROOT = Path(__file__).resolve().parent
WORKSPACE = ROOT.parents[2]
PATCHED = WORKSPACE / 'repairs/2026-11-14_y900/pen_boot_recovery/patched'
OBSERVER = PATCHED.parent / 'events/boot-events.dex'
BEFORE = ROOT / 'before/pen_controller'
STAGING = ROOT / 'deployment'
REMOTE_STAGE = '/data/local/tmp/pen-boot-recovery-20261114'
MODULE = '/data/adb/modules/pen_controller'


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


STAGING.mkdir(exist_ok=True)
for name in ('service.sh', 'recover-native-boot.sh'):
    source = PATCHED / name
    if not source.is_file():
        raise SystemExit('Patch is not ready: ' + str(source))
    shutil.copyfile(source, STAGING / name)
if not OBSERVER.is_file() or not OBSERVER.read_bytes().startswith(b'dex\n'):
    raise SystemExit('Observer DEX is not ready')
shutil.copyfile(OBSERVER, STAGING / 'boot-events.dex')

prop = (BEFORE / 'module.prop').read_text()
prop, changed_version = re.subn(r'^version=.*$', 'version=1.0.13-boot-events', prop, flags=re.M)
prop, changed_code = re.subn(r'^versionCode=.*$', 'versionCode=37', prop, flags=re.M)
if changed_version != 1 or changed_code != 1:
    raise SystemExit('Unexpected module metadata')
(STAGING / 'module.prop').write_text(prop)

original = json.loads((ROOT / 'original_hashes.json').read_text())
new = {name: digest(STAGING / name) for name in ('service.sh', 'recover-native-boot.sh', 'boot-events.dex', 'module.prop')}
backup = '/data/adb/pen_controller_boot_recovery/' + datetime.now(ZoneInfo('Asia/Shanghai')).strftime('%Y%m%d_%H%M%S')
manifest = {'module': MODULE, 'version': '1.0.13-boot-events', 'backup': backup, 'original': original, 'new': new}
(STAGING / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')

common = '''#!/system/bin/sh
set -eu
export PATH=/system/bin:/system/xbin:/vendor/bin:/data/adb/ksu/bin
umask 077
PBR_MOD=/data/adb/modules/pen_controller
[ "$(id -u)" = 0 ] || exit 10
[ "$(getprop ro.product.device)" = TB522FU ] || exit 11
[ "$(getprop ro.product.model)" = OPD2511 ] || exit 11
[ "$(getprop ro.board.platform)" = sun ] || exit 11
[ "$(getprop ro.build.version.sdk)" = 37 ] || exit 12
[ -d "$PBR_MOD" ] && [ ! -L "$PBR_MOD" ] || exit 13
check_hash() {
    [ -f "$1" ] && [ ! -L "$1" ] || exit 14
    PBR_ACTUAL=$(sha256sum "$1")
    [ "${PBR_ACTUAL%% *}" = "$2" ] || { echo "Hash guard failed: $1"; exit 15; }
}
'''

rollback = common + f'''PBR_BACKUP={backup}
check_hash "$PBR_MOD/service.sh" {new['service.sh']}
check_hash "$PBR_MOD/recover-native-boot.sh" {new['recover-native-boot.sh']}
check_hash "$PBR_MOD/boot-events.dex" {new['boot-events.dex']}
check_hash "$PBR_MOD/module.prop" {new['module.prop']}
check_hash "$PBR_BACKUP/service.sh" {original['service.sh']}
check_hash "$PBR_BACKUP/module.prop" {original['module.prop']}
cp -p "$PBR_BACKUP/service.sh" "$PBR_MOD/.service.sh.restore"
cp -p "$PBR_BACKUP/module.prop" "$PBR_MOD/.module.prop.restore"
mv -f "$PBR_MOD/.service.sh.restore" "$PBR_MOD/service.sh"
mv -f "$PBR_MOD/.module.prop.restore" "$PBR_MOD/module.prop"
rm -f "$PBR_MOD/recover-native-boot.sh" "$PBR_MOD/boot-events.dex"
if [ -f "$PBR_MOD/boot-recovery-backup.path" ] && [ "$(cat "$PBR_MOD/boot-recovery-backup.path")" = "$PBR_BACKUP" ]; then
    rm -f "$PBR_MOD/boot-recovery-backup.path"
fi
echo 'Restored original boot files; next module start uses the original version.'
'''
(STAGING / 'rollback.sh').write_text(rollback)

deploy = common + f'''PBR_STAGE={REMOTE_STAGE}
PBR_BACKUP={backup}
[ ! -e "$PBR_MOD/disable" ] && [ ! -e "$PBR_MOD/stop" ] || exit 16
[ ! -e "$PBR_MOD/recover-native-boot.sh" ] && [ ! -L "$PBR_MOD/recover-native-boot.sh" ] || exit 17
[ ! -e "$PBR_MOD/boot-events.dex" ] && [ ! -L "$PBR_MOD/boot-events.dex" ] || exit 17
[ ! -e "$PBR_BACKUP" ] && [ ! -L "$PBR_BACKUP" ] || exit 18
check_hash "$PBR_MOD/service.sh" {original['service.sh']}
check_hash "$PBR_MOD/module.prop" {original['module.prop']}
check_hash "$PBR_MOD/controller.dex" {original['controller.dex']}
check_hash "$PBR_MOD/adapter.apk" {original['adapter.apk']}
check_hash "$PBR_MOD/retire-hall.sh" {original['retire-hall.sh']}
check_hash "$PBR_STAGE/service.sh" {new['service.sh']}
check_hash "$PBR_STAGE/recover-native-boot.sh" {new['recover-native-boot.sh']}
check_hash "$PBR_STAGE/boot-events.dex" {new['boot-events.dex']}
check_hash "$PBR_STAGE/module.prop" {new['module.prop']}
check_hash "$PBR_STAGE/rollback.sh" {digest(STAGING / 'rollback.sh')}
check_hash "$PBR_STAGE/manifest.json" {digest(STAGING / 'manifest.json')}
/data/adb/ksu/bin/busybox sh -n "$PBR_STAGE/service.sh"
/system/bin/sh -n "$PBR_STAGE/recover-native-boot.sh"
/system/bin/sh -n "$PBR_STAGE/rollback.sh"
mkdir -p /data/adb/pen_controller_boot_recovery
[ ! -L /data/adb/pen_controller_boot_recovery ] || exit 18
mkdir "$PBR_BACKUP"
chmod 700 "$PBR_BACKUP"
tar -cf "$PBR_BACKUP/module_before.tar" -C /data/adb/modules pen_controller
cp -p "$PBR_MOD/service.sh" "$PBR_BACKUP/service.sh"
cp -p "$PBR_MOD/module.prop" "$PBR_BACKUP/module.prop"
cp "$PBR_STAGE/manifest.json" "$PBR_BACKUP/manifest.json"
cp "$PBR_STAGE/rollback.sh" "$PBR_BACKUP/rollback.sh"
chmod 700 "$PBR_BACKUP" "$PBR_BACKUP/rollback.sh"
PBR_COMMITTED=0
pbr_finish() {{
    trap - EXIT
    if [ "$PBR_COMMITTED" != 1 ]; then
        cp -p "$PBR_BACKUP/service.sh" "$PBR_MOD/.service.sh.restore"
        cp -p "$PBR_BACKUP/module.prop" "$PBR_MOD/.module.prop.restore"
        mv -f "$PBR_MOD/.service.sh.restore" "$PBR_MOD/service.sh"
        mv -f "$PBR_MOD/.module.prop.restore" "$PBR_MOD/module.prop"
        rm -f "$PBR_MOD/recover-native-boot.sh" "$PBR_MOD/boot-events.dex"
        echo 'Installation failed; original boot files restored.'
    fi
    for PBR_FILE in recover-native-boot.sh boot-events.dex service.sh module.prop; do
        rm -f "$PBR_MOD/.$PBR_FILE.new"
    done
}}
trap pbr_finish EXIT
trap 'exit 1' HUP INT TERM
for PBR_FILE in recover-native-boot.sh boot-events.dex service.sh module.prop; do
    cp "$PBR_STAGE/$PBR_FILE" "$PBR_MOD/.$PBR_FILE.new"
    chown 0:0 "$PBR_MOD/.$PBR_FILE.new"
    case "$PBR_FILE" in *.sh) chmod 755 "$PBR_MOD/.$PBR_FILE.new" ;; *) chmod 644 "$PBR_MOD/.$PBR_FILE.new" ;; esac
    restorecon "$PBR_MOD/.$PBR_FILE.new" 2>/dev/null || true
done
mv -f "$PBR_MOD/.recover-native-boot.sh.new" "$PBR_MOD/recover-native-boot.sh"
mv -f "$PBR_MOD/.boot-events.dex.new" "$PBR_MOD/boot-events.dex"
mv -f "$PBR_MOD/.service.sh.new" "$PBR_MOD/service.sh"
mv -f "$PBR_MOD/.module.prop.new" "$PBR_MOD/module.prop"
printf '%s\\n' "$PBR_BACKUP" > "$PBR_MOD/boot-recovery-backup.path"
check_hash "$PBR_MOD/service.sh" {new['service.sh']}
check_hash "$PBR_MOD/recover-native-boot.sh" {new['recover-native-boot.sh']}
check_hash "$PBR_MOD/boot-events.dex" {new['boot-events.dex']}
check_hash "$PBR_MOD/module.prop" {new['module.prop']}
check_hash "$PBR_MOD/controller.dex" {original['controller.dex']}
check_hash "$PBR_MOD/adapter.apk" {original['adapter.apk']}
check_hash "$PBR_MOD/retire-hall.sh" {original['retire-hall.sh']}
PBR_COMMITTED=1
echo 'Installed pen_controller 1.0.13-boot-events.'
echo "Original files and rollback: $PBR_BACKUP"
'''
(STAGING / 'deploy.sh').write_text(deploy)
print(json.dumps(manifest, indent=2))
