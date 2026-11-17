#!/system/bin/sh
# Return only the ODM service this controller explicitly retired.
MODDIR=/data/adb/modules/pen_controller
[ -e "$MODDIR/owns-odm-hall-stop" ] || exit 0
case "$(getprop init.svc.c17fix_pen_hall)" in
    running|restarting) ;;
    *) start c17fix_pen_hall 2>/dev/null ;;
esac
case "$(getprop init.svc.c17fix_pen_hall)" in
    running|restarting)
        rm -f "$MODDIR/owns-odm-hall-stop"
        echo 'Owned legacy hall service restored'
        ;;
    *) echo 'Legacy hall restore not confirmed; ownership retained'; exit 1 ;;
esac
