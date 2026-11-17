#!/system/bin/sh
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
PBR_STAGE=/data/local/tmp/pen-boot-recovery-20261114
PBR_BACKUP=/data/adb/pen_controller_boot_recovery/20261114_161420
[ ! -e "$PBR_MOD/disable" ] && [ ! -e "$PBR_MOD/stop" ] || exit 16
[ ! -e "$PBR_MOD/recover-native-boot.sh" ] && [ ! -L "$PBR_MOD/recover-native-boot.sh" ] || exit 17
[ ! -e "$PBR_MOD/boot-events.dex" ] && [ ! -L "$PBR_MOD/boot-events.dex" ] || exit 17
[ ! -e "$PBR_BACKUP" ] && [ ! -L "$PBR_BACKUP" ] || exit 18
check_hash "$PBR_MOD/service.sh" 45f24ceb40c8f0aa7780d3547fc3b6edcb63b713a4131f05b6b2fe8b2b117931
check_hash "$PBR_MOD/module.prop" 17a6d6b9f58895de14b6b58081248c8e4baea85f46b5dbc45557b427937e171b
check_hash "$PBR_MOD/controller.dex" 071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d
check_hash "$PBR_MOD/adapter.apk" 479b8cab2a3d0b3b3a960034c4b1a533e512c5364ec2af2b2b260c1895d02105
check_hash "$PBR_MOD/retire-hall.sh" aadcc7d397521555c09e943a9f9968991d40bfb09172aa0ebd1f548323d64852
check_hash "$PBR_STAGE/service.sh" da8bc692206b1d8fa219c9b92aac91ed4147b174954c13e9c96679c6ec0e170f
check_hash "$PBR_STAGE/recover-native-boot.sh" 9b1d6646ae26d65ec3924eb2561cbe64cf4327eb7ca28fdccd02126d1cdf23b7
check_hash "$PBR_STAGE/boot-events.dex" 890d5ef8fd1ca72a21a6dadb37084c20e8ad0b640bc67cc43f8b8c4f4ee627e6
check_hash "$PBR_STAGE/module.prop" 7be582f7192d822d090b82259ff59f4e08c7426483c5a8941e3f6dc516fb66aa
check_hash "$PBR_STAGE/rollback.sh" cd6757bf26b247d419c5b24378fcf1235ff01b8258324e4cf70ac5d815d8c3cc
check_hash "$PBR_STAGE/manifest.json" d2ec021bf5bf572cbd3db389294060fba1af0d968979bd0ec3ca00a3966070ca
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
pbr_finish() {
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
}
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
printf '%s\n' "$PBR_BACKUP" > "$PBR_MOD/boot-recovery-backup.path"
check_hash "$PBR_MOD/service.sh" da8bc692206b1d8fa219c9b92aac91ed4147b174954c13e9c96679c6ec0e170f
check_hash "$PBR_MOD/recover-native-boot.sh" 9b1d6646ae26d65ec3924eb2561cbe64cf4327eb7ca28fdccd02126d1cdf23b7
check_hash "$PBR_MOD/boot-events.dex" 890d5ef8fd1ca72a21a6dadb37084c20e8ad0b640bc67cc43f8b8c4f4ee627e6
check_hash "$PBR_MOD/module.prop" 7be582f7192d822d090b82259ff59f4e08c7426483c5a8941e3f6dc516fb66aa
check_hash "$PBR_MOD/controller.dex" 071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d
check_hash "$PBR_MOD/adapter.apk" 479b8cab2a3d0b3b3a960034c4b1a533e512c5364ec2af2b2b260c1895d02105
check_hash "$PBR_MOD/retire-hall.sh" aadcc7d397521555c09e943a9f9968991d40bfb09172aa0ebd1f548323d64852
PBR_COMMITTED=1
echo 'Installed pen_controller 1.0.13-boot-events.'
echo "Original files and rollback: $PBR_BACKUP"
