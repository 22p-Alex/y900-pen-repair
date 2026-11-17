#!/system/bin/sh
# Two-minute measurement. Reads only; does not change screen, Bluetooth or HAL.
export PATH=/system/bin:/system/xbin:/vendor/bin:/data/adb/ksu/bin
PWR_BB=/data/adb/ksu/bin/busybox
PWR_MOD=/data/adb/modules/pen_controller
[ "$(id -u)" = 0 ] || exit 10
[ "$(getprop ro.product.device)" = TB522FU ] || exit 11
[ "$(getprop ro.product.model)" = OPD2511 ] || exit 11

pwr_roles() {
    for PWR_ENTRY in controller launcher; do
        if [ -r "$PWR_MOD/$PWR_ENTRY.pid" ]; then
            IFS= read -r PWR_PID <"$PWR_MOD/$PWR_ENTRY.pid"
            printf 'ROLE %s %s\n' "$PWR_ENTRY" "$PWR_PID"
        fi
    done
    printf 'ROLE sampler %s\n' "$$"
    for PWR_PID in $(/system/bin/pidof com.oplus.ipemanager:ble); do
        printf 'ROLE native_ble %s\n' "$PWR_PID"
    done
    PWR_OBSERVERS=0
    PWR_HELPERS=0
    for PWR_PID in $(/system/bin/pidof app_process app_process64 sh); do
        [ -r "/proc/$PWR_PID/cmdline" ] || continue
        PWR_ARGS=$("$PWR_BB" tr '\000' ' ' <"/proc/$PWR_PID/cmdline" 2>/dev/null)
        case "$PWR_ARGS" in
            'app_process /system/bin penfix.boot.NativeBootEvents '*|'app_process64 /system/bin penfix.boot.NativeBootEvents '*)
                PWR_OBSERVERS=$((PWR_OBSERVERS + 1)); printf 'ROLE boot_observer %s\n' "$PWR_PID" ;;
            *' sh /data/adb/modules/pen_controller/recover-native-boot.sh --event '*)
                PWR_HELPERS=$((PWR_HELPERS + 1)); printf 'ROLE boot_helper %s\n' "$PWR_PID" ;;
        esac
    done
    printf 'BOOT_RECOVERY_COUNTS observers=%s helpers=%s\n' "$PWR_OBSERVERS" "$PWR_HELPERS"
    for PWR_SERVICE in c17fix_pen_hall c17fix_pen_haptic; do
        printf 'LEGACY %s %s\n' "$PWR_SERVICE" "$(getprop init.svc.$PWR_SERVICE)"
    done
}

pwr_state() {
    dumpsys power | "$PWR_BB" awk '/mWakefulness=|mIsPowered=|mPlugType=|mBatteryLevel=|mWakeLockSummary=|mHoldingWakeLockSuspendBlocker=|mHoldingDisplaySuspendBlocker=/ {print "POWER_STATE " $0}'
    dumpsys activity activities | "$PWR_BB" awk '/mResumedActivity|topResumedActivity/ {print "FOREGROUND " $0}'
    dumpsys power | "$PWR_BB" sed -n '/Wake Locks: size=/,/Proxyed Wake Locks:/p'
    [ ! -r "$PWR_MOD/status.txt" ] || { printf 'PEN_STATE '; cat "$PWR_MOD/status.txt"; }
}

pwr_snapshot() {
    printf 'BEGIN_COUNTERS %s\n' "$1"
    cat /proc/sys/kernel/random/boot_id /proc/uptime /proc/stat
    for PWR_STAT_FILE in /proc/[0-9]*/stat; do
        if IFS= read -r PWR_STAT_LINE <"$PWR_STAT_FILE" 2>/dev/null; then
            printf 'PID_STAT %s\n' "$PWR_STAT_LINE"
        fi
    done
    printf 'END_COUNTERS %s\n' "$1"
    pwr_roles
    pwr_state
}

pwr_field() {
    PWR_PATH=/sys/class/power_supply/battery/$2
    PWR_VALUE=NA
    if [ -r "$PWR_PATH" ]; then IFS= read -r PWR_VALUE <"$PWR_PATH" || PWR_VALUE=NA; fi
    printf ' %s=%s' "$1" "$PWR_VALUE"
}

printf 'START_TIME '; date '+%Y-%m-%dT%H:%M:%S%z'
printf 'CLK_TCK '; getconf CLK_TCK
printf 'CPU_ONLINE '; cat /sys/devices/system/cpu/online
pwr_snapshot start
PWR_SAMPLE=0
while [ "$PWR_SAMPLE" -le 60 ]; do
    read PWR_UPTIME PWR_IDLE </proc/uptime
    printf 'SAMPLE index=%s uptime_s=%s' "$PWR_SAMPLE" "$PWR_UPTIME"
    pwr_field status status
    pwr_field current_ua current_now
    pwr_field voltage_uv voltage_now
    pwr_field charge_uah charge_counter
    pwr_field full_uah charge_full
    pwr_field design_uah charge_full_design
    pwr_field capacity_pct capacity
    pwr_field temp_dC temp
    pwr_field power_uw power_now
    printf '\n'
    for PWR_BACKLIGHT in /sys/class/backlight/*/brightness; do
        [ -r "$PWR_BACKLIGHT" ] || continue
        IFS= read -r PWR_LIGHT <"$PWR_BACKLIGHT" || PWR_LIGHT=NA
        printf 'BACKLIGHT index=%s path=%s value=%s\n' "$PWR_SAMPLE" "$PWR_BACKLIGHT" "$PWR_LIGHT"
    done
    PWR_SAMPLE=$((PWR_SAMPLE + 1))
    [ "$PWR_SAMPLE" -gt 60 ] || sleep 2
done
pwr_snapshot end
printf 'END_TIME '; date '+%Y-%m-%dT%H:%M:%S%z'
