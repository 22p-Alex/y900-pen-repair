#!/system/bin/sh
# Read-only inventory and four approximately 20-second CPU observation windows.
export PATH=/system/bin:/system/xbin:/vendor/bin:/data/adb/ksu/bin
BG_BB=/data/adb/ksu/bin/busybox
BG_MOD=/data/adb/modules/pen_controller
[ "$(id -u)" = 0 ] || exit 10
[ "$(getprop ro.product.device)" = TB522FU ] || exit 11
[ "$(getprop ro.product.model)" = OPD2511 ] || exit 11

bg_section() { printf 'BEGIN_SECTION %s\n' "$1"; }
bg_endsection() { printf 'END_SECTION %s\n' "$1"; }

bg_module() {
    bg_section "module_$1"
    cat "$BG_MOD/module.prop"
    for BG_ROLE in controller launcher; do
        if [ -r "$BG_MOD/$BG_ROLE.pid" ]; then
            IFS= read -r BG_PID <"$BG_MOD/$BG_ROLE.pid"
            printf 'ROLE %s %s\n' "$BG_ROLE" "$BG_PID"
        fi
    done
    printf 'ROLE sampler %s\n' "$$"
    BG_PEERS=$(ps -A -o PID,ARGS -w | "$BG_BB" awk '
        $2 ~ /(^|\/)app_process(64)?$/ && $3=="/system/bin" &&
        ($4=="penfix.ControllerDaemon" || $4=="penfix.InputReader" || $4=="penfix.boot.NativeBootEvents") {print}
        /(^| )sh \/data\/adb\/modules\/pen_controller\/recover-native-boot.sh --event( |$)/ {print}
    ')
    printf '%s\n' "$BG_PEERS" | "$BG_BB" sed '/^$/d;s/^/PEN_PROCESS /'
    BG_PIDS=$( { printf '%s\n' "$BG_PEERS" | "$BG_BB" awk '{print $1}';
        cat "$BG_MOD/controller.pid" "$BG_MOD/launcher.pid" 2>/dev/null;
        pidof com.oplus.ipemanager:ble; } | "$BG_BB" tr ' ' '\n' | "$BG_BB" awk '/^[0-9]+$/ && !seen[$0]++ {print}')
    for BG_PID in $BG_PIDS; do
        [ -r "/proc/$BG_PID/stat" ] || continue
        printf 'BEGIN_PROCESS_DETAIL %s\n' "$BG_PID"
        printf 'CMDLINE '; "$BG_BB" tr '\000' ' ' <"/proc/$BG_PID/cmdline"; printf '\n'
        printf 'STAT '; cat "/proc/$BG_PID/stat"
        printf 'OOM_ADJ '; cat "/proc/$BG_PID/oom_score_adj"
        printf 'CGROUP\n'; cat "/proc/$BG_PID/cgroup"
        "$BG_BB" awk '/^(Name|State|PPid|Uid|Threads|VmRSS|VmHWM|VmSwap|voluntary_ctxt_switches|nonvoluntary_ctxt_switches):/' "/proc/$BG_PID/status"
        if [ -r "/proc/$BG_PID/smaps_rollup" ]; then
            "$BG_BB" awk '/^(Rss|Pss|Pss_Anon|Pss_File|Pss_Shmem|Private_Clean|Private_Dirty|Swap|SwapPss):/' "/proc/$BG_PID/smaps_rollup"
        fi
        printf 'FD_COUNT '; ls "/proc/$BG_PID/fd" 2>/dev/null | "$BG_BB" wc -l
        printf 'END_PROCESS_DETAIL %s\n' "$BG_PID"
    done
    for BG_SERVICE in c17fix_pen_hall c17fix_pen_haptic; do
        printf 'LEGACY %s %s\n' "$BG_SERVICE" "$(getprop init.svc.$BG_SERVICE)"
    done
    for BG_FILE in controller.log launcher.log native-boot-context native-boot-events.log native-boot-recovery.log status.txt; do
        [ ! -e "$BG_MOD/$BG_FILE" ] || "$BG_BB" stat -c 'FILE %n bytes=%s mtime=%Y inode=%i' "$BG_MOD/$BG_FILE"
    done
    for BG_FILE in /data/user/0/com.oplus.ipemanager/files/penfix-native-state.txt; do
        [ ! -e "$BG_FILE" ] || "$BG_BB" stat -c 'FILE %n bytes=%s mtime=%Y inode=%i' "$BG_FILE"
    done
    printf 'PEN_STATE '; cat "$BG_MOD/status.txt" 2>/dev/null
    bg_endsection "module_$1"
}

bg_environment() {
    bg_section "environment_$1"
    printf 'ENV_UPTIME '; cat /proc/uptime
    dumpsys power | "$BG_BB" awk '
        /mWakefulness=|mIsPowered=|mPlugType=|mBatteryLevel=|mWakeLockSummary=|mHoldingWakeLockSuspendBlocker=|Wake Locks: size=|[A-Z_]+_WAKE_LOCK/ {print}
    '
    dumpsys activity activities | "$BG_BB" awk '/topResumedActivity|mResumedActivity|mFocusedApp/ {print}'
    cat /proc/meminfo
    for BG_PRESSURE in cpu memory io; do
        if [ -r "/proc/pressure/$BG_PRESSURE" ]; then
            printf 'PRESSURE %s\n' "$BG_PRESSURE"; cat "/proc/pressure/$BG_PRESSURE"
        fi
    done
    cat /proc/swaps
    for BG_FILE in /sys/block/zram*/mm_stat; do
        [ ! -r "$BG_FILE" ] || { printf 'ZRAM %s ' "$BG_FILE"; cat "$BG_FILE"; }
    done
    "$BG_BB" awk '/^(pgmajfault|pswpin|pswpout|oom_kill|pgscan_direct|pgscan_kswapd|pgsteal_direct|pgsteal_kswapd) /' /proc/vmstat
    for BG_FILE in /sys/kernel/debug/wakeup_sources /d/wakeup_sources; do
        if [ -r "$BG_FILE" ]; then
            printf 'WAKEUP_SOURCES %s\n' "$BG_FILE"; cat "$BG_FILE"; break
        fi
    done
    bg_endsection "environment_$1"
}

bg_counters() {
    printf 'BEGIN_COUNTERS %s\n' "$1"
    cat /proc/sys/kernel/random/boot_id /proc/uptime /proc/stat
    for BG_STAT_FILE in /proc/[0-9]*/stat; do
        if { IFS= read -r BG_STAT_LINE <"$BG_STAT_FILE"; } 2>/dev/null; then
            printf 'PID_STAT %s\n' "$BG_STAT_LINE"
        fi
    done
    printf 'END_COUNTERS %s\n' "$1"
}

printf 'START_TIME '; date '+%Y-%m-%dT%H:%M:%S%z'
printf 'CLK_TCK '; getconf CLK_TCK
bg_section inventory_start
ps -A -o PID,PPID,UID,STAT,NAME,ARGS -w
cat /proc/loadavg
cat /proc/sys/kernel/random/boot_id
bg_endsection inventory_start
bg_module start
bg_section activity_processes_start
dumpsys activity processes
bg_endsection activity_processes_start
bg_counters 0
bg_environment 0
BG_WINDOW=1
while [ "$BG_WINDOW" -le 4 ]; do
    sleep 20
    bg_counters "$BG_WINDOW"
    bg_environment "$BG_WINDOW"
    BG_WINDOW=$((BG_WINDOW + 1))
done
bg_module end
bg_section inventory_end
ps -A -o PID,PPID,UID,STAT,NAME,ARGS -w
cat /proc/loadavg
bg_endsection inventory_end
bg_section activity_processes_end
dumpsys activity processes
bg_endsection activity_processes_end
bg_section activity_services_end
dumpsys activity services
bg_endsection activity_services_end
bg_section crash_log
logcat -b crash -d -v epoch -t 160
bg_endsection crash_log
bg_section pen_logs_end
for BG_FILE in "$BG_MOD/controller.log" "$BG_MOD/launcher.log" "$BG_MOD/native-boot-events.log" "$BG_MOD/native-boot-recovery.log" /data/user/0/com.oplus.ipemanager/files/penfix-native-state.txt; do
    [ -r "$BG_FILE" ] || continue
    printf 'LOG_PATH %s\n' "$BG_FILE"
    "$BG_BB" tail -n 100 "$BG_FILE"
done
bg_endsection pen_logs_end
printf 'END_TIME '; date '+%Y-%m-%dT%H:%M:%S%z'
