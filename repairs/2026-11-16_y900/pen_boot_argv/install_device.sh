#!/system/bin/sh
set -e
MOD=/data/adb/modules/pen_controller
BACK=/data/adb/pen_controller_boot_argv/20261116_143636
STAGE=/data/local/tmp/pen-boot-argv-20261116_143636
[ "$(cat /proc/sys/kernel/random/boot_id)" = 1b7802f5-524f-4309-a23e-99bb83554ba0 ]
[ "$(cat "$MOD/controller.pid")" = 8465 ]
[ "$(/data/adb/ksu/bin/busybox sed 's/^.*) //' /proc/8465/stat | /data/adb/ksu/bin/busybox awk '{print $20}')" = 1872 ]
[ ! -e "$MOD/disable" ]
[ ! -e "$MOD/stop" ]
[ "$(sha256sum "$MOD/recover-native-boot.sh" | cut -d ' ' -f 1)" = 9b1d6646ae26d65ec3924eb2561cbe64cf4327eb7ca28fdccd02126d1cdf23b7 ]
[ "$(sha256sum "$MOD/module.prop" | cut -d ' ' -f 1)" = 7be582f7192d822d090b82259ff59f4e08c7426483c5a8941e3f6dc516fb66aa ]
[ "$(sha256sum "$STAGE/recover-native-boot.sh" | cut -d ' ' -f 1)" = f1ad3a091e4d9d3140e62cf68d2972d6250e7693aab7c015b96c4dc0254cf009 ]
[ "$(sha256sum "$STAGE/module.prop" | cut -d ' ' -f 1)" = 0f9f6532be7e39b771ed48bdaa1827b6d021e78b5ebd25b8a6d24be7f189178f ]
/data/adb/ksu/bin/busybox sh -n "$STAGE/recover-native-boot.sh"
mkdir -p "$BACK"
chmod 700 "$BACK"
cp -p "$MOD/recover-native-boot.sh" "$BACK/recover-native-boot.sh"
cp -p "$MOD/module.prop" "$BACK/module.prop"
cp "$STAGE/rollback.sh" "$BACK/rollback.sh"
chmod 700 "$BACK/rollback.sh"
complete=0
rollback_partial() {
    if [ "$complete" != 1 ]; then
        cp -p "$BACK/recover-native-boot.sh" "$MOD/.recover-native-boot.restore.tmp"
        mv -f "$MOD/.recover-native-boot.restore.tmp" "$MOD/recover-native-boot.sh"
        cp -p "$BACK/module.prop" "$MOD/.module.prop.restore.tmp"
        mv -f "$MOD/.module.prop.restore.tmp" "$MOD/module.prop"
    fi
}
trap rollback_partial EXIT
cp -p "$MOD/recover-native-boot.sh" "$MOD/.recover-native-boot.install.tmp"
cat "$STAGE/recover-native-boot.sh" >"$MOD/.recover-native-boot.install.tmp"
cp -p "$MOD/module.prop" "$MOD/.module.prop.install.tmp"
cat "$STAGE/module.prop" >"$MOD/.module.prop.install.tmp"
mv -f "$MOD/.recover-native-boot.install.tmp" "$MOD/recover-native-boot.sh"
mv -f "$MOD/.module.prop.install.tmp" "$MOD/module.prop"
[ "$(sha256sum "$MOD/recover-native-boot.sh" | cut -d ' ' -f 1)" = f1ad3a091e4d9d3140e62cf68d2972d6250e7693aab7c015b96c4dc0254cf009 ]
[ "$(sha256sum "$MOD/module.prop" | cut -d ' ' -f 1)" = 0f9f6532be7e39b771ed48bdaa1827b6d021e78b5ebd25b8a6d24be7f189178f ]
complete=1
printf 'BACKUP %s\n' "$BACK"
sha256sum "$MOD/recover-native-boot.sh" "$MOD/module.prop" "$MOD/service.sh" "$MOD/controller.dex" "$MOD/adapter.apk" "$MOD/boot-events.dex" "$MOD/retire-hall.sh"
/data/adb/ksu/bin/busybox sh "$MOD/recover-native-boot.sh" --probe 8465
