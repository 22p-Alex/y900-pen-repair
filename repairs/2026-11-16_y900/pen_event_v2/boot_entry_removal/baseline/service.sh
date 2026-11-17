#!/system/bin/sh
# Android commands must remain resolvable even under the KSU BusyBox shell.
export PATH=/system/bin:/system/xbin:/vendor/bin:/product/bin:/odm/bin:/apex/com.android.runtime/bin:/data/adb/ksu/bin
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
_expected='e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225'
[ "$(sha256sum "$APK" | cut -d ' ' -f 1)" = "$_expected" ] || { echo 'adapter artifact hash mismatch'; exit 4; }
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

# BEGIN PENFIX_BOOT_ENTRY_V1
# One normal Android service entry per launcher lifetime, after scope and flags.
# Close fd9 in the child; the launcher retains its existing exclusive lock.
_boot_entry_output=$(/system/bin/am start-service --user 0 -n com.oplus.ipemanager/.btadsorb.CoreService 9>&- </dev/null 2>&1)
_boot_entry_rc=$?
printf '%s\n' "$_boot_entry_output"
# Some command wrappers can print an Android error without a nonzero exit code.
case "$_boot_entry_output" in
    *Error:*|*Exception*) _boot_entry_android_error=1 ;;
    *) _boot_entry_android_error=0 ;;
esac
if [ "$_boot_entry_rc" -eq 0 ] && [ "$_boot_entry_android_error" -eq 0 ]; then
    printf '%s\n' 'BOOT_ENTRY started component=com.oplus.ipemanager/.btadsorb.CoreService rc=0'
else
    printf 'BOOT_ENTRY failure component=com.oplus.ipemanager/.btadsorb.CoreService rc=%s android_error=%s\n' "$_boot_entry_rc" "$_boot_entry_android_error"
fi
# END PENFIX_BOOT_ENTRY_V1

child=
recovery=
recovery_start=
# /proc stat field 22, including comm values containing spaces or parentheses.
proc_start() {
    /data/adb/ksu/bin/busybox sed 's/^.*) //' "/proc/$1/stat" 2>/dev/null |
        /data/adb/ksu/bin/busybox awk '{print $20}'
}
proc_group() {
    /data/adb/ksu/bin/busybox sed 's/^.*) //' "/proc/$1/stat" 2>/dev/null |
        /data/adb/ksu/bin/busybox awk '{print $3}'
}
# Capture a complete-line offset. If EOF was partial, exclude that pending
# record too when it later completes; do not parse its newly appended suffix.
recovery_log_mark() {
    mark=$(/data/adb/ksu/bin/busybox stat -c '%d:%i:%s' "$1" 2>/dev/null) || { echo absent; return; }
    bytes=${mark##*:}
    if [ "$bytes" = 0 ]; then printf '%s:0\n' "$mark"; return; fi
    count=$bytes
    [ "$count" -gt 4096 ] && count=4096
    offset=$((bytes - count))
    complete=$(/data/adb/ksu/bin/busybox dd if="$1" bs=1 skip="$offset" count="$count" 2>/dev/null |
        /data/adb/ksu/bin/busybox od -An -v -tu1 |
        /data/adb/ksu/bin/busybox awk -v base="$offset" '{for(i=1;i<=NF;i++){n++;if($i==10)last=n}} END {if(last>0)print base+last;else if(base==0)print 0;else print "invalid"}')
    case "$complete" in ''|*[!0-9]*) echo invalid; return ;; esac
    partial=0
    [ "$complete" -lt "$bytes" ] && partial=1
    printf '%s:%s:%s\n' "${mark%:*}" "$complete" "$partial"
}
stop_recovery() {
    if [ -n "$recovery" ]; then
        recovery_args=$(/data/adb/ksu/bin/busybox tr '\000' ' ' <"/proc/$recovery/cmdline" 2>/dev/null)
        case "$recovery_args" in
            "app_process /system/bin penfix.boot.NativeBootEvents $MODDIR $child "|"app_process64 /system/bin penfix.boot.NativeBootEvents $MODDIR $child ")
                if [ "$(proc_group "$recovery")" = "$recovery" ] && [ -n "$recovery_start" ] && [ "$(proc_start "$recovery")" = "$recovery_start" ]; then
                    kill -TERM "-$recovery" 2>/dev/null
                fi ;;
        esac
        wait "$recovery" 2>/dev/null
        recovery=
        recovery_start=
    fi
}
cleanup() {
    stop_recovery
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
    # Capture provenance BEFORE this owner can append logs. Fixed paths only.
    recovery_boot=$(cat /proc/sys/kernel/random/boot_id)
    read recovery_uptime rest </proc/uptime
    recovery_native_mark=$(recovery_log_mark /data/user/0/com.oplus.ipemanager/files/penfix-native-state.txt)
    recovery_controller_mark=$(recovery_log_mark "$MODDIR/controller.log")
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
    # This event observer owns no launcher lock and runs only for this controller.
    # Publish an atomic, boot/owner-bound checkpoint for read-only --probe.
    recovery_owner_start=$(proc_start "$child")
    printf '%s %s %s %s %s %s\n' "$recovery_boot" "$child" "$recovery_owner_start" "$recovery_uptime" "$recovery_native_mark" "$recovery_controller_mark" >"$MODDIR/native-boot-context.tmp"
    mv -f "$MODDIR/native-boot-context.tmp" "$MODDIR/native-boot-context"
    CLASSPATH="$MODDIR/boot-events.dex" /data/adb/ksu/bin/busybox setsid app_process /system/bin penfix.boot.NativeBootEvents "$MODDIR" "$child" 9>&- &
    recovery=$!
    recovery_start=$(proc_start "$recovery")
    wait "$child"
    rc=$?
    stop_recovery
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
