#!/system/bin/sh
MODDIR=/data/adb/modules/pen_controller
[ -e "$MODDIR/owns-odm-haptic-stop" ] || exit 0
# The retired service also needs its old APK. Complete rollback restores both.
pm path com.futureharmony.lenovopenbridge >/dev/null 2>&1 || exit 0
if [ "$(getprop init.svc.c17fix_pen_haptic)" = stopped ]; then
    start c17fix_pen_haptic
fi
[ "$(getprop init.svc.c17fix_pen_haptic)" = running ] && rm -f "$MODDIR/owns-odm-haptic-stop"
