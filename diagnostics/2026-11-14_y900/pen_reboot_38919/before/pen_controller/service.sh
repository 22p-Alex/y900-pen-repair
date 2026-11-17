#!/system/bin/sh
if [ "${PEN_CONTROLLER_SHELL:-}" != ash ]; then
    export PEN_CONTROLLER_SHELL=ash
    exec /data/adb/ksu/bin/busybox sh "$0"
fi
MODDIR=${0%/*}
[ "$MODDIR" = /data/adb/modules/pen_controller ] || exit 2
[ -e "$MODDIR/disable" ] && exit 0
[ -e "$MODDIR/stop" ] && exit 0
[ "$(getprop ro.board.platform)" = sun ] || exit 2
[ "$(getprop ro.build.version.sdk)" = 37 ] || exit 2
[ -r /sys/devices/virtual/hall/och1909/hall3 ] || exit 2
[ -r /sys/devices/virtual/hall/och1909/hall2 ] || exit 2

# The original module is kept on disk for explicit rollback, but must not
# operate its control loops while this controller owns the pen.
if [ -d /data/adb/modules/c17fix_penpot ] && [ ! -e /data/adb/modules/c17fix_penpot/disable ]; then exit 3; fi
[ -e "$MODDIR/owns-legacy-disable" ] || exit 3
[ -e /data/local/tmp/c17fix_pen.disable ] || exit 3

exec 9>"$MODDIR/launcher.lock"
/data/adb/ksu/bin/busybox flock -n 9 || exit 0
printf '%s\n' "$$" >"$MODDIR/launcher.pid"

exec >>"$MODDIR/launcher.log" 2>&1
until [ "$(getprop sys.boot_completed)" = 1 ]; do
    [ -e "$MODDIR/disable" ] && exit 0
    sleep 2
done

sh "$MODDIR/mount-stock-touch.sh" >>"$MODDIR/stock-touch.log" 2>&1 || true

# Reconcile an owned stop marker left across reboot when init already
# restarted Hall. restore-hall.sh only returns ownership while it is running;
# the controller still requires stable native readiness before retiring Hall.
if [ -f "$MODDIR/owns-odm-hall-stop" ] && [ ! -L "$MODDIR/owns-odm-hall-stop" ]; then
    case "$(getprop init.svc.c17fix_pen_hall)" in
        running|restarting) sh "$MODDIR/restore-hall.sh" ;;
    esac
fi

# Restore a recorded, device-bound DIS snapshot only if app data has no copy.
# Opening the page never creates a GATT connection or writes OTA caches.
_info_source="$MODDIR/device-information.json"
_info_dir=/data/user/0/com.oplus.ipemanager/files
_info_target="$_info_dir/penfix-device-information.json"
if [ -f "$_info_source" ] && [ -d /data/user/0/com.oplus.ipemanager ] && [ ! -e "$_info_target" ]; then
    mkdir -p "$_info_dir"
    cp "$_info_source" "$_info_target"
    _info_uid=$(stat -c %u /data/user/0/com.oplus.ipemanager)
    chown "$_info_uid:$_info_uid" "$_info_target"
    chmod 600 "$_info_target"
    restorecon "$_info_target" 2>/dev/null
fi

# Notes treats an absent setting as muted. Initialize only absence; explicit 0 survives.
_writing_sound=$(settings get global ipe_pencil_write_sound </dev/null 2>/dev/null)
if [ "$_writing_sound" = null ]; then
    settings put global ipe_pencil_write_sound 1 </dev/null 2>/dev/null
fi

# Keep one installed adapter and one scope. No app is started as a feedback sender.
pm() { /system/bin/pm "$@" 9>&- </dev/null 2>/dev/null; }
APK="$MODDIR/adapter.apk"
_installed=$(pm path local.penfix.compat)
_installed=${_installed#package:}
_expected=$(sha256sum "$APK" | cut -d ' ' -f 1)
_actual=$(sha256sum "$_installed" 2>/dev/null | cut -d ' ' -f 1)
if [ "$_expected" != "$_actual" ]; then
    cp "$APK" /data/local/tmp/penfix-unified-adapter.apk || exit 4
    chmod 600 /data/local/tmp/penfix-unified-adapter.apk
    restorecon /data/local/tmp/penfix-unified-adapter.apk
    pm install -r /data/local/tmp/penfix-unified-adapter.apk >/dev/null || { echo 'adapter install failed'; exit 4; }
fi
vector() { CLASSPATH="$MODDIR/tools/vector-cli.apk" app_process /system/bin org.matrix.vector.daemon.Cli "$@" 9>&-; }
vector modules disable local.penfix.compat >/dev/null 2>&1 || exit 4
vector modules enable local.penfix.compat || exit 4
vector scope set local.penfix.compat com.coloros.note/0 com.goodnotesapp/0 com.oplus.ipemanager/0 com.ss.android.ugc.aweme/0 || exit 4
# The merged class owns native state; never load the old native module alongside it.
vector modules disable local.penfix.nativeui com.futureharmony.lenovopenbridge >/dev/null 2>&1 || true
for _entry in 'com.coloros.note penfix-tail.enable' 'com.coloros.note penfix-marker-feedback.enable' 'com.coloros.note penfix-pencil-feedback.enable' 'com.coloros.note penfix-notes-sound-setting.enable' 'com.goodnotesapp penfix-feedback.enable' 'com.oplus.ipemanager penfix-native-state.enable'; do
    set -- $_entry
    _files=/data/user/0/$1/files
    mkdir -p "$_files"
    touch "$_files/$2"
    _uid=$(stat -c %u "/data/user/0/$1")
    chown "$_uid:$_uid" "$_files/$2"
    chmod 600 "$_files/$2"
    restorecon "$_files/$2" 2>/dev/null
done

child=
cleanup() {
    [ -n "$child" ] && kill -TERM "$child" 2>/dev/null
    [ -n "$child" ] && wait "$child" 2>/dev/null
    sh "$MODDIR/restore-hall.sh"
    sh "$MODDIR/restore-haptic.sh"
}
trap cleanup EXIT
trap 'exit 0' INT TERM HUP

failures=0
while [ -d "$MODDIR" ] && [ ! -e "$MODDIR/disable" ] && [ ! -e "$MODDIR/stop" ]; do
    # Bluetooth off is a user preference. Wait; never turn the adapter on.
    if [ "$(settings get global bluetooth_on </dev/null 2>/dev/null)" != 1 ]; then
        sleep 5
        continue
    fi
    read started rest </proc/uptime
    started=${started%.*}
    CLASSPATH="$MODDIR/controller.dex" app_process /system/bin penfix.ControllerDaemon "$MODDIR" active 0 9>&- &
    child=$!
    printf '%s\n' "$child" >"$MODDIR/controller.pid"
    sh "$MODDIR/retire-hall.sh" "$child"
    if [ -e "$MODDIR/unified-feedback.enabled" ] && [ "$(getprop init.svc.c17fix_pen_haptic)" = running ]; then
        : >"$MODDIR/owns-odm-haptic-stop"
        stop c17fix_pen_haptic
    fi
    wait "$child"
    rc=$?
    # Even repeated startup failures must return the fallback service we retired.
    sh "$MODDIR/restore-hall.sh"
    sh "$MODDIR/restore-haptic.sh"
    read ended rest </proc/uptime
    ended=${ended%.*}
    [ $((ended - started)) -ge 60 ] && failures=0
    child=
    [ -e "$MODDIR/disable" ] && break
    [ -e "$MODDIR/stop" ] && break
    if [ "$(settings get global bluetooth_on </dev/null 2>/dev/null)" != 1 ]; then
        continue
    fi
    failures=$((failures + 1))
    echo "controller exited rc=$rc attempt=$failures"
    if [ "$failures" -ge 3 ]; then
        echo 'controller stopped after repeated errors; use rollback.sh to restore the legacy module'
        : >"$MODDIR/disable"
        break
    fi
    sleep 10
done
