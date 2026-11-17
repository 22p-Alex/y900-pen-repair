#!/system/bin/sh
sh /data/adb/modules/pen_controller/restore-stock-touch.sh || exit 3
# Remove only this module's exact /dev/null overlay; leave all other mounts intact.
BB=/data/adb/ksu/bin/busybox
[ -x "$BB" ] || exit 0
"$BB" nsenter -t 1 -m -- /system/bin/sh -c '
    bb=$1
    target=/odm/bin/penbridge.apk
    [ -c "$target" ] || exit 0
    [ "$("$bb" stat -c %t:%T "$target")" = "1:3" ] || exit 0
    [ "$("$bb" stat -c %i "$target")" = "$("$bb" stat -c %i /dev/null)" ] || exit 0
    "$bb" umount "$target"
' pen-progt-retirement-uninstall "$BB"
