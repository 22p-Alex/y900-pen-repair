#!/system/bin/sh
# Retire only the obsolete hall3 controller after the current native adapter is ready.
MODDIR=/data/adb/modules/pen_controller
NATIVE=/data/user/0/com.oplus.ipemanager/files
[ -e "$MODDIR/retire-legacy-hall.enabled" ] || exit 0
if [ -d /data/adb/modules/c17fix_penpot ] && [ ! -e /data/adb/modules/c17fix_penpot/disable ]; then exit 0; fi
[ -e "$MODDIR/owns-legacy-disable" ] || exit 0
[ -e "$NATIVE/penfix-native-state.enable" ] || exit 0
owner=$1
case "$owner" in ''|*[!0-9]*) exit 0 ;; esac
owner_args=$(tr '\000' ' ' </proc/$owner/cmdline 2>/dev/null)
case "$owner_args" in *'penfix.ControllerDaemon /data/adb/modules/pen_controller active '*) ;; *) exit 0 ;; esac
owner_start=$(awk '{print $22}' /proc/$owner/stat 2>/dev/null)
native_started=0
count=0
while [ "$count" -lt 12 ]; do
    [ -e "$MODDIR/disable" ] && exit 0
    [ -e "$MODDIR/stop" ] && exit 0
    [ "$(awk '{print $22}' /proc/$owner/stat 2>/dev/null)" = "$owner_start" ] || exit 0
    native_pid=$(cat "$NATIVE/penfix-native-state.pid" 2>/dev/null)
    case "$native_pid" in ''|*[!0-9]*) ;; *)
        args=$(tr '\000' '\n' </proc/$native_pid/cmdline 2>/dev/null | head -n 1)
        if [ "$args" = 'com.oplus.ipemanager:ble' ] && [ -s "$MODDIR/status.txt" ]; then
            case "$(getprop init.svc.c17fix_pen_hall)" in running|restarting)
                : >"$MODDIR/owns-odm-hall-stop"
                stop c17fix_pen_hall 2>/dev/null
                echo "legacy hall retire requested: native_pid=$native_pid state=$(getprop init.svc.c17fix_pen_hall)"
                ;;
            esac
            exit 0
        fi ;;
    esac
    # Start only the existing native service; it owns its usual lifecycle.
    if [ "$native_started" = 0 ]; then
        native_started=1
        am startservice --user 0 -n com.oplus.ipemanager/.btadsorb.CoreService </dev/null >/dev/null 2>&1
    fi
    sleep 1
    count=$((count+1))
done
echo 'legacy hall retained: current native adapter readiness was not confirmed'
