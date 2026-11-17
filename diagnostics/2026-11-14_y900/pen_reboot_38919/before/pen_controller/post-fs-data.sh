#!/system/bin/sh
# Optional unified-bridge retirement: hide only the obsolete ROM ProGT APK.
MODDIR=/data/adb/modules/pen_controller
sh "$MODDIR/mount-stock-touch.sh" >>"$MODDIR/stock-touch.log" 2>&1 || true
BB=/data/adb/ksu/bin/busybox
TARGET=/odm/bin/penbridge.apk
EXPECTED=ac3c5c640c5bef05f7eb683d9f5f4a5f8b188485f6c385534ff202898b43740e
LOG="$MODDIR/progt-retirement.log"
[ -x "$BB" ] || exit 0
[ -e "$MODDIR/retire-progt.enabled" ] || exit 0
[ -e "$MODDIR/owns-legacy-disable" ] || exit 0
[ -e "$MODDIR/unified-feedback.enabled" ] || exit 0
[ ! -e "$MODDIR/disable" ] || exit 0
[ ! -e "$MODDIR/stop" ] || exit 0
[ "$(getprop ro.board.platform)" = sun ] || exit 0
[ "$(getprop ro.build.version.sdk)" = 37 ] || exit 0
# Enter init's mount namespace so the ROM startup shell sees the same target.
"$BB" nsenter -t 1 -m -- /system/bin/sh -c '
    target=$1
    expected=$2
    bb=$3
    if [ -c "$target" ]; then
        [ "$("$bb" stat -c %t:%T "$target")" = "1:3" ] || exit 2
        [ "$("$bb" stat -c %i "$target")" = "$("$bb" stat -c %i /dev/null)" ] || exit 2
        echo "PROGT_SOURCE_ALREADY_RETIRED"
        exit 0
    fi
    [ -f "$target" ] || exit 2
    actual=$("$bb" sha256sum "$target")
    [ "${actual%% *}" = "$expected" ] || exit 2
    "$bb" mount -o bind /dev/null "$target" || exit 3
    [ -c "$target" ] && [ ! -f "$target" ] || exit 4
    echo "PROGT_SOURCE_RETIRED"
' pen-progt-retirement "$TARGET" "$EXPECTED" "$BB" >>"$LOG" 2>&1
