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
PBR_BACKUP=/data/adb/pen_controller_boot_recovery/20261114_161420
check_hash "$PBR_MOD/service.sh" da8bc692206b1d8fa219c9b92aac91ed4147b174954c13e9c96679c6ec0e170f
check_hash "$PBR_MOD/recover-native-boot.sh" 9b1d6646ae26d65ec3924eb2561cbe64cf4327eb7ca28fdccd02126d1cdf23b7
check_hash "$PBR_MOD/boot-events.dex" 890d5ef8fd1ca72a21a6dadb37084c20e8ad0b640bc67cc43f8b8c4f4ee627e6
check_hash "$PBR_MOD/module.prop" 7be582f7192d822d090b82259ff59f4e08c7426483c5a8941e3f6dc516fb66aa
check_hash "$PBR_BACKUP/service.sh" 45f24ceb40c8f0aa7780d3547fc3b6edcb63b713a4131f05b6b2fe8b2b117931
check_hash "$PBR_BACKUP/module.prop" 17a6d6b9f58895de14b6b58081248c8e4baea85f46b5dbc45557b427937e171b
cp -p "$PBR_BACKUP/service.sh" "$PBR_MOD/.service.sh.restore"
cp -p "$PBR_BACKUP/module.prop" "$PBR_MOD/.module.prop.restore"
mv -f "$PBR_MOD/.service.sh.restore" "$PBR_MOD/service.sh"
mv -f "$PBR_MOD/.module.prop.restore" "$PBR_MOD/module.prop"
rm -f "$PBR_MOD/recover-native-boot.sh" "$PBR_MOD/boot-events.dex"
if [ -f "$PBR_MOD/boot-recovery-backup.path" ] && [ "$(cat "$PBR_MOD/boot-recovery-backup.path")" = "$PBR_BACKUP" ]; then
    rm -f "$PBR_MOD/boot-recovery-backup.path"
fi
echo 'Restored original boot files; next module start uses the original version.'
