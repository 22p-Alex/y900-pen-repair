#!/system/bin/sh
set -eu
mod=/data/adb/modules/pen_controller
nsenter -t 1 -m -- sh -s "$mod" <<'INIT_NAMESPACE'
set -eu
mod=$1
target=/vendor/firmware/novatek_ts_38_new_fw.bin
actual=$(awk -v p="$target" '$5==p {print $1}' /proc/self/mountinfo)
if [ -n "$actual" ]; then
  [ -r "$mod/stock-touch.mount-id" ] && [ -r "$mod/stock-touch.boot-id" ] || exit 3
  [ "$actual" = "$(cat "$mod/stock-touch.mount-id")" ] || exit 3
  [ "$(cat /proc/sys/kernel/random/boot_id)" = "$(cat "$mod/stock-touch.boot-id")" ] || exit 3
  [ "$(stat -c '%d:%i' "$target")" = "$(stat -c '%d:%i' "$mod/firmware/novatek_ts_38_new_fw.bin")" ] || exit 3
  umount "$target"
fi
[ "$(sha256sum "$target" | cut -d ' ' -f1)" = 8a459f5459bb7357983c22651556a2a404b238d2a6a9257d658afee8d391fd82 ] || exit 4
rm -f "$mod/stock-touch.mount-id" "$mod/stock-touch.boot-id"
echo STOCK_TOUCH_ORIGINAL_FILE_RESTORED_SRAM_READBACK_AFTER_NORMAL_RESUME
INIT_NAMESPACE
