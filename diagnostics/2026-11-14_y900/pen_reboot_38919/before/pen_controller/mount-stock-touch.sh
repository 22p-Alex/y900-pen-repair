#!/system/bin/sh
set -eu
mod=/data/adb/modules/pen_controller
[ -e "$mod/stock-touch.enabled" ] || exit 0
for marker in disable stop remove; do [ ! -e "$mod/$marker" ] || exit 0; done
[ "$(getprop ro.board.platform)" = sun ] || exit 2
[ "$(getprop ro.build.version.sdk)" = 37 ] || exit 2
grep -q 'mdss_dsi_panel_mojito_boe_nt36536e_38_dvt2:' /proc/cmdline || exit 2
source="$mod/firmware/novatek_ts_38_new_fw.bin"
[ "$(sha256sum "$source" | cut -d ' ' -f1)" = 56b3b2c312ba57336c88070814fa28ff0f4cf5512e097bc24b6472d3e6382e92 ] || exit 2
chmod 644 "$source"
chcon u:object_r:vendor_firmware_file:s0 "$source"
nsenter -t 1 -m -- sh -s "$mod" "$source" <<'INIT_NAMESPACE'
set -eu
mod=$1
source=$2
target=/vendor/firmware/novatek_ts_38_new_fw.bin
[ -r "$target" ] || exit 2
boot=$(cat /proc/sys/kernel/random/boot_id)
actual=$(awk -v p="$target" '$5==p {print $1}' /proc/self/mountinfo)
if [ -n "$actual" ]; then
  [ -r "$mod/stock-touch.mount-id" ] && [ -r "$mod/stock-touch.boot-id" ] || exit 3
  [ "$actual" = "$(cat "$mod/stock-touch.mount-id")" ] || exit 3
  [ "$boot" = "$(cat "$mod/stock-touch.boot-id")" ] || exit 3
  [ "$(stat -c '%d:%i' "$target")" = "$(stat -c '%d:%i' "$source")" ] || exit 3
  [ "$(sha256sum "$target" | cut -d ' ' -f1)" = 56b3b2c312ba57336c88070814fa28ff0f4cf5512e097bc24b6472d3e6382e92 ] || exit 3
  echo STOCK_TOUCH_ALREADY_OWNED
  exit 0
fi
[ "$(sha256sum "$target" | cut -d ' ' -f1)" = 8a459f5459bb7357983c22651556a2a404b238d2a6a9257d658afee8d391fd82 ] || exit 3
mount --bind "$source" "$target"
actual=$(awk -v p="$target" '$5==p {print $1}' /proc/self/mountinfo)
printf '%s\n' "$actual" > "$mod/stock-touch.mount-id"
printf '%s\n' "$boot" > "$mod/stock-touch.boot-id"
if [ "$(sha256sum "$target" | cut -d ' ' -f1)" != 56b3b2c312ba57336c88070814fa28ff0f4cf5512e097bc24b6472d3e6382e92 ]; then
  umount "$target"; exit 4
fi
echo STOCK_TOUCH_MOUNTED_NORMAL_RESUME_LOAD_ONLY
INIT_NAMESPACE
