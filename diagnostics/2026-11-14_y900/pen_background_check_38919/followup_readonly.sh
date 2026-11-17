#!/system/bin/sh
export PATH=/system/bin:/system/xbin:/vendor/bin:/data/adb/ksu/bin
BG_BB=/data/adb/ksu/bin/busybox
[ "$(id -u)" = 0 ] || exit 10
[ "$(getprop ro.product.device)" = TB522FU ] || exit 11
printf 'START_TIME '; date '+%Y-%m-%dT%H:%M:%S%z'
printf 'BOOT_ID '; cat /proc/sys/kernel/random/boot_id
printf 'CLK_TCK '; getconf CLK_TCK
printf 'FREEZER_SETTING '; settings get global cached_apps_freezer
printf 'FREEZER_DEVICE_CONFIG '; device_config get activity_manager_native_boot use_freezer
printf 'BEGIN_ANR\n'; dumpsys activity lastanr; printf 'END_ANR\n'
bg_threads() {
    printf 'BEGIN_THREADS %s\n' "$1"
    printf 'UPTIME '; cat /proc/uptime
    for BG_PID in 12095 24350; do
        [ -r "/proc/$BG_PID/cmdline" ] || continue
        BG_CMD=$("$BG_BB" tr '\000' ' ' <"/proc/$BG_PID/cmdline")
        case "$BG_PID:$BG_CMD" in
            12095:com.tencent.mobileqq*|24350:com.goodnotesapp*) ;;
            *) printf 'IDENTITY_MISMATCH %s\n' "$BG_PID"; continue ;;
        esac
        printf 'PROCESS %s ' "$BG_PID"; cat "/proc/$BG_PID/stat"
        for BG_STAT in /proc/$BG_PID/task/[0-9]*/stat; do
            if { IFS= read -r BG_LINE <"$BG_STAT"; } 2>/dev/null; then
                printf 'THREAD_STAT %s %s\n' "$BG_PID" "$BG_LINE"
            fi
        done
    done
    printf 'END_THREADS %s\n' "$1"
}
bg_threads start
sleep 15
bg_threads end
printf 'BEGIN_PEN_MEMORY\n'
for BG_PID in 8279 8353 19039 3844 6645; do
    [ -r "/proc/$BG_PID/stat" ] || continue
    printf 'PEN_PID %s ' "$BG_PID"; cat "/proc/$BG_PID/stat"
    "$BG_BB" awk '/^(Pss|Private_Clean|Private_Dirty|SwapPss):/' "/proc/$BG_PID/smaps_rollup"
done
printf 'END_PEN_MEMORY\n'
printf 'END_TIME '; date '+%Y-%m-%dT%H:%M:%S%z'
