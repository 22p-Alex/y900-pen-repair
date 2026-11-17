#!/system/bin/sh
set -e
MOD=/data/adb/modules/pen_controller
BACK=/data/adb/pen_controller_boot_argv/20261116_143636
[ "$(id -u)" = 0 ]
[ "$(sha256sum "$MOD/recover-native-boot.sh" | cut -d ' ' -f 1)" = f1ad3a091e4d9d3140e62cf68d2972d6250e7693aab7c015b96c4dc0254cf009 ]
[ "$(sha256sum "$MOD/module.prop" | cut -d ' ' -f 1)" = 0f9f6532be7e39b771ed48bdaa1827b6d021e78b5ebd25b8a6d24be7f189178f ]
[ "$(sha256sum "$BACK/recover-native-boot.sh" | cut -d ' ' -f 1)" = 9b1d6646ae26d65ec3924eb2561cbe64cf4327eb7ca28fdccd02126d1cdf23b7 ]
[ "$(sha256sum "$BACK/module.prop" | cut -d ' ' -f 1)" = 7be582f7192d822d090b82259ff59f4e08c7426483c5a8941e3f6dc516fb66aa ]
cp -p "$BACK/recover-native-boot.sh" "$MOD/.recover-native-boot.rollback.tmp"
cp -p "$BACK/module.prop" "$MOD/.module.prop.rollback.tmp"
mv -f "$MOD/.recover-native-boot.rollback.tmp" "$MOD/recover-native-boot.sh"
mv -f "$MOD/.module.prop.rollback.tmp" "$MOD/module.prop"
printf 'Restored only recovery helper and module version.\n'
