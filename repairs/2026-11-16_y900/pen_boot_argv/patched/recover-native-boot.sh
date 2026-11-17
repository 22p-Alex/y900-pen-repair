#!/system/bin/sh
# One event, one bounded decision. Bluetooth/FileObserver/timers belong to Java.
# --probe OWNER is strictly read-only, including when no checkpoint exists.
export PATH=/system/bin:/system/xbin:/vendor/bin:/product/bin:/odm/bin:/apex/com.android.runtime/bin:/data/adb/ksu/bin
BB=/data/adb/ksu/bin/busybox
MODDIR=/data/adb/modules/pen_controller
NATIVE=/data/user/0/com.oplus.ipemanager/files

# I/O boundary: tests replace these functions in a generated harness, never via
# an environment switch or an alternate path in the installed script.
nr_cat() { "$BB" cat "$1" 2>/dev/null; }
nr_exists() { [ -e "$1" ]; }
nr_mark() { "$BB" stat -c '%d:%i:%s' "$1" 2>/dev/null; }
nr_tail() { "$BB" tail -c "$2" "$1" 2>/dev/null; }
nr_args() { "$BB" tr '\000' ' ' <"/proc/$1/cmdline" 2>/dev/null; }
nr_first_arg() { "$BB" tr '\000' '\n' <"/proc/$1/cmdline" 2>/dev/null | "$BB" head -n 1; }
nr_cmdline_bytes() { "$BB" od -An -v -tu1 "/proc/$1/cmdline" 2>/dev/null; }
# Android's setArgV0 leaves NUL padding in the original zygote argv buffer.
# Accept the exact native argv[0] followed only by NUL bytes. A second nonempty
# argument, whitespace in argv[0], missing terminator, or short read is rejected.
nr_native_args_ok() {
    nr_cmdline_bytes "$1" | "$BB" awk '
        BEGIN {count = split("99 111 109 46 111 112 108 117 115 46 105 112 101 109 97 110 97 103 101 114 58 98 108 101", expected, " "); ok = 1}
        {for (i = 1; i <= NF; i++) {
            n++
            if (n <= count) {if ($i != expected[n]) ok = 0}
            else if ($i != 0) ok = 0
        }}
        END {exit !(ok && n > count)}'
}
nr_stat() { nr_cat "/proc/$1/stat"; }
nr_android() { "$BB" timeout -s TERM -k 1 2 "$@" 8>&- </dev/null 2>/dev/null; }
nr_device_ok() {
    nr_properties=$(nr_android /system/bin/getprop) || return 1
    printf '%s\n' "$nr_properties" | "$BB" awk '
        $0 == "[ro.product.device]: [TB522FU]" {d=1}
        $0 == "[ro.product.model]: [OPD2511]" {m=1}
        $0 == "[ro.board.platform]: [sun]" {p=1}
        $0 == "[ro.build.version.sdk]: [37]" {s=1}
        END {exit !(d && m && p && s)}'
}
nr_bluetooth() { nr_android /system/bin/cmd settings get global bluetooth_on; }
nr_hz() { nr_android /system/bin/getconf CLK_TCK; }
nr_now() { nr_cat /proc/uptime | "$BB" awk '{printf "%.0f\n", $1 * 1000}'; }
nr_boot() { nr_cat /proc/sys/kernel/random/boot_id; }
nr_candidates() {
    # Exact-name pidof supplies a small candidate list; argv must still match.
    # Never signal a package or a process selected by a substring.
    for nr_pid in $(nr_android /system/bin/pidof com.oplus.ipemanager:ble); do
        nr_uint "$nr_pid" || return 1
        [ "$(nr_first_arg "$nr_pid")" = com.oplus.ipemanager:ble ] && printf '%s\n' "$nr_pid"
    done
}
nr_term() { kill -TERM "$1" 2>/dev/null; }
nr_retire() {
    # Private, bounded command group. On timeout the runner kills its ENTIRE
    # group, including any original retire-hall descendants. No polling/sleep.
    "$BB" setsid "$BB" timeout -s TERM -k 1 3 "$BB" sh -c '
        bb=$1
        group=$("$bb" sed "s/^.*) //" /proc/$$/stat | "$bb" awk "{print \$3}")
        [ -n "$group" ] && [ "$group" -gt 1 ] || exit 2
        trap "kill -KILL \"-$group\"" TERM INT HUP
        "$bb" sh "$2" "$3" &
        wait "$!"
    ' pen-native-retire "$BB" "$MODDIR/retire-hall.sh" "$owner" 8>&- </dev/null >/dev/null 2>&1 &
    retire_job=$!
    retire_start=$(nr_start "$retire_job")
    wait "$retire_job" 2>/dev/null
    retire_rc=$?
    retire_job=
    return "$retire_rc"
}
nr_retire_stop() {
    if [ -n "$retire_job" ]; then
        retire_args=$(nr_args "$retire_job")
        case "$retire_args" in *pen-native-retire*)
            retire_group=$(nr_stat "$retire_job" | "$BB" sed 's/^.*) //' | "$BB" awk '{print $3}')
            if [ "$retire_group" = "$retire_job" ] && [ -n "$retire_start" ] && [ "$(nr_start "$retire_job")" = "$retire_start" ]; then
                kill -KILL "-$retire_job" 2>/dev/null
            fi ;;
        esac
        wait "$retire_job" 2>/dev/null
        retire_job=
    fi
}
nr_lock() {
    [ ! -L "$MODDIR/native-boot-recovery.lock" ] && [ ! -L "$MODDIR/native-boot-recovery.state" ] || return 1
    umask 077
    exec 8>"$MODDIR/native-boot-recovery.lock" || return 1
    "$BB" flock -n 8 || { exec 8>&-; return 1; }
    locked=1
}
nr_unlock() {
    if [ "$locked" = 1 ]; then
        "$BB" flock -u 8
        exec 8>&-
        locked=0
    fi
}
nr_save() {
    nr_tmp="$MODDIR/native-boot-recovery.state.tmp.$$"
    umask 077
    printf 'v1 %s %s %s %s %s %s %s %s %s\n' "$boot" "$owner" "$owner_start" "$attempts" "$last_term" "$token1" "$token2" "$owner_log_start" "$phase" >"$nr_tmp" &&
        "$BB" mv -f "$nr_tmp" "$MODDIR/native-boot-recovery.state"
}
nr_cleanup() {
    nr_retire_stop
    [ -n "$nr_tmp" ] && "$BB" rm -f "$nr_tmp"
    nr_unlock
}
nr_uint() { case "$1" in ''|*[!0-9]*) return 1 ;; esac; }
nr_start() {
    # comm may contain spaces or ')'; remove through its LAST closing paren.
    nr_stat "$1" | "$BB" sed 's/^.*) //' | "$BB" awk '{print $20}'
}
nr_start_ms() { "$BB" awk -v ticks="$1" -v hz="$hz" 'BEGIN {printf "%.0f\n", ticks * 1000 / hz}'; }
nr_owner_args_ok() {
    case "$(nr_args "$owner")" in
        'app_process /system/bin penfix.ControllerDaemon /data/adb/modules/pen_controller active 0 '|'app_process64 /system/bin penfix.ControllerDaemon /data/adb/modules/pen_controller active 0 ') return 0 ;;
        *) return 1 ;;
    esac
}
nr_guard() {
    reason=guard
    [ "${0%/*}" = "$MODDIR" ] || { reason=module_path; return 1; }
    nr_device_ok || { reason=device; return 1; }
    ! nr_exists "$MODDIR/disable" && ! nr_exists "$MODDIR/stop" || { reason=disabled_or_stop; return 1; }
    nr_exists "$MODDIR/unified-feedback.enabled" && nr_exists "$MODDIR/retire-legacy-hall.enabled" && nr_exists "$NATIVE/penfix-native-state.enable" || { reason=enable; return 1; }
    nr_exists "$MODDIR/owns-legacy-disable" && nr_exists /data/local/tmp/c17fix_pen.disable || { reason=legacy_ownership; return 1; }
    if nr_exists /data/adb/modules/c17fix_penpot && ! nr_exists /data/adb/modules/c17fix_penpot/disable; then reason=legacy_active; return 1; fi
    [ "$(nr_boot)" = "$boot" ] || { reason=boot_changed; return 1; }
    [ "$(nr_cat "$MODDIR/controller.pid")" = "$owner" ] && nr_owner_args_ok && [ "$(nr_start "$owner")" = "$owner_start" ] || { reason=owner; return 1; }
    reason=ok
}
nr_delta() {
    # Read only bytes added after the service checkpoint, capped at 64 KiB.
    # Replacement/truncation is not evidence. Discard a partial leading line.
    nr_path=$1
    nr_base=$2
    nr_current=$(nr_mark "$nr_path") || return 1
    nr_size=${nr_current##*:}
    nr_uint "$nr_size" || return 1
    if [ "$nr_base" = absent ]; then
        nr_offset=0
        nr_partial=0
    else
        IFS=: read nr_dev nr_inode nr_offset nr_partial <<MARK
$nr_base
MARK
        [ "${nr_current%:*}" = "$nr_dev:$nr_inode" ] || return 1
        nr_uint "$nr_offset" || return 1
    fi
    [ "$nr_size" -ge "$nr_offset" ] || return 1
    nr_bytes=$((nr_size - nr_offset))
    [ "$nr_bytes" -gt 0 ] || return 1
    if [ "$nr_bytes" -gt 65536 ]; then
        nr_tail "$nr_path" 65536 | "$BB" sed '1d'
    else
        if [ "$nr_partial" = 1 ]; then
            nr_tail "$nr_path" "$nr_bytes" | "$BB" sed '1d'
        else
            nr_tail "$nr_path" "$nr_bytes"
        fi
    fi
}
nr_context() {
    context=0
    nr_line=$(nr_cat "$MODDIR/native-boot-context") || return 1
    read ctx_boot ctx_owner ctx_start ctx_uptime native_mark controller_mark ctx_extra <<CTX
$nr_line
CTX
    [ -z "$ctx_extra" ] && [ "$ctx_boot" = "$boot" ] && [ "$ctx_owner" = "$owner" ] && [ "$ctx_start" = "$owner_start" ] || return 1
    checkpoint=$(printf '%s\n' "$ctx_uptime" | "$BB" awk '/^[0-9]+([.][0-9]+)?$/ {printf "%.0f\n", $1 * 1000}')
    nr_uint "$checkpoint" && [ "$checkpoint" -le "$owner_ms" ] || return 1
    for nr_base in "$native_mark" "$controller_mark"; do
        case "$nr_base" in absent) ;; *)
            printf '%s\n' "$nr_base" | "$BB" awk -F: 'NF == 4 && $1 ~ /^[0-9]+$/ && $2 ~ /^[0-9]+$/ && $3 ~ /^[0-9]+$/ && $4 ~ /^[01]$/ {ok=1} END {exit !ok}' || return 1 ;;
        esac
    done
    context=1
}
nr_native() {
    ble=
    ble_start=
    ready=0
    ready_candidate=0
    error_ms=0
    nr_pids=$(nr_candidates)
    # A second process or malformed candidate makes all actions ineligible.
    nr_uint "$nr_pids" || return 1
    ble=$nr_pids
    ble_start=$(nr_start "$ble")
    nr_uint "$ble_start" && [ "$ble_start" -gt 0 ] || return 1
    ble_ms=$(nr_start_ms "$ble_start")
    [ "$ble_ms" -le "$now" ] || return 1
    state_pid=$(nr_cat "$NATIVE/penfix-native-state.pid")
    # In probe, report a candidate even without trusted boot provenance.
    if [ "$mode" = probe ]; then
    nr_log=$(nr_tail "$NATIVE/penfix-native-state.txt" 65536)
    nr_ready_time=$(printf '%s\n' "$nr_log" | "$BB" awk -v pid="$ble" -v birth="$ble_ms" -v now="$now" '$1 ~ /^[0-9]+$/ && $1 >= birth && $1 <= now && $2 == "READY" && $3 == "version=1.0" && $4 == "unified" && $5 == "pid=" pid {t=$1} END {print t+0}')
    [ "$state_pid" = "$ble" ] && [ "$nr_ready_time" -gt 0 ] && ready_candidate=1
    fi
    [ "$context" = 1 ] || return 0
    nr_log=$(nr_delta "$NATIVE/penfix-native-state.txt" "$native_mark") || return 0
    read ready_time error_ms <<EVENTS
$(printf '%s\n' "$nr_log" | "$BB" awk -v pid="$ble" -v birth="$ble_ms" -v now="$now" '
    $1 ~ /^[0-9]+$/ && $1 >= birth && $1 <= now {
        if ($2 == "READY" && $3 == "version=1.0" && $4 == "unified" && $5 == "pid=" pid) r=$1
        if ($2 == "BOOT_ERROR" && $0 ~ /BOOT_ERROR .*Pen identity mismatch$/) e=$1
    } END {print r+0, e+0}')
EVENTS
    # BOOT_ERROR has no PID. A process born before our checkpoint is not
    # attributable from an appended error alone; decline that ambiguity.
    [ "$ble_ms" -ge "$checkpoint" ] || error_ms=0
    [ "$state_pid" = "$ble" ] && [ "$ready_time" -gt 0 ] && ready=1
    [ "$(nr_first_arg "$ble")" = com.oplus.ipemanager:ble ] && nr_native_args_ok "$ble" && [ "$(nr_start "$ble")" = "$ble_start" ] || { ready=0; error_ms=0; return 1; }
}
nr_link() {
    nr_log=$(nr_delta "$MODDIR/controller.log" "$controller_mark") || return 1
    # The START and exact STATE must both come from this owner's new log suffix.
    nr_proof=$(printf '%s\n' "$nr_log" | "$BB" awk -v birth="$owner_ms" -v now="$now" '$1 ~ /^[0-9]+$/ && $1 >= birth && $1 <= now && $2 == "START" && $0 ~ / mode=active duration_s=0$/ {t=$1} END {print t+0}')
    [ "$nr_proof" -gt 0 ] && owner_log_start=$nr_proof
    [ "$owner_log_start" -ge "$owner_ms" ] && [ "$owner_log_start" -le "$now" ] || return 1
    nr_state=$(nr_cat "$MODDIR/status.txt")
    nr_match=$(printf '%s\n' "$nr_log" | "$BB" awk -v birth="$owner_ms" -v now="$now" -v state="$nr_state" '
        $1 ~ /^[0-9]+$/ && $1 >= birth && $1 <= now && $2 == "STATE" {s=$0; sub(/ STATE /, " ", s)}
        END {if (s == state && s ~ / link=5( |$)/) print "yes"}')
    [ "$nr_match" = yes ]
}
nr_token_ok() {
    printf '%s\n' "$1" | "$BB" awk -F: 'NF == 2 && $1 ~ /^[0-9]+$/ && $2 ~ /^[0-9]+$/ && $1 > 1 && $2 > 0 {ok=1} END {exit !ok}'
}
nr_load() {
    attempts=0
    last_term=0
    token1=-
    token2=-
    owner_log_start=0
    phase=stable
    signal_pending=0
    nr_exists "$MODDIR/native-boot-recovery.state" || return 0
    nr_line=$(nr_cat "$MODDIR/native-boot-recovery.state") || return 1
    read st_version st_boot st_owner st_start st_attempts st_last st_token1 st_token2 st_proof st_phase st_extra <<STATE
$nr_line
STATE
    [ "$st_version" = v1 ] && [ -z "$st_extra" ] && nr_uint "$st_owner" && nr_uint "$st_start" || return 1
    # A valid checkpoint for a NEW owner may replace the prior owner's state.
    [ "$st_boot:$st_owner:$st_start" = "$boot:$owner:$owner_start" ] || return 0
    nr_uint "$st_attempts" && nr_uint "$st_last" && nr_uint "$st_proof" && [ "$st_last" -le "$now" ] || return 1
    [ "$st_proof" = 0 ] || { [ "$st_proof" -ge "$owner_ms" ] && [ "$st_proof" -le "$now" ]; } || return 1
    case "$st_attempts" in
        0) [ "$st_last" = 0 ] && [ "$st_token1" = - ] && [ "$st_token2" = - ] || return 1 ;;
        1) [ "$st_last" -gt 0 ] && nr_token_ok "$st_token1" && [ "$st_token2" = - ] || return 1 ;;
        2) [ "$st_last" -gt 0 ] && nr_token_ok "$st_token1" && nr_token_ok "$st_token2" && [ "$st_token1" != "$st_token2" ] || return 1 ;;
        *) return 1 ;;
    esac
    case "$st_phase" in stable) ;; reserved) [ "$st_attempts" -gt 0 ] || return 1; signal_pending=1 ;; *) return 1 ;; esac
    phase=$st_phase
    attempts=$st_attempts
    last_term=$st_last
    token1=$st_token1
    token2=$st_token2
    owner_log_start=$st_proof
}
nr_target_ok() {
    [ "$(nr_first_arg "$ble")" = com.oplus.ipemanager:ble ] && nr_native_args_ok "$ble" && [ "$(nr_start "$ble")" = "$ble_start" ]
}
nr_result() { result=$1; delay=$2; reason=$3; }
nr_decide() {
    nr_guard || { nr_result stop 0 "$reason"; return; }
    if [ "$context" != 1 ]; then
        nr_native || true
        nr_result stop 0 no_checkpoint
        return
    fi
    # The adapter is a user preference. Resume only on a future STATE_ON event.
    [ "$(nr_bluetooth)" = 1 ] || { nr_result wait 0 bluetooth_off; return; }
    nr_native || { nr_result wait 0 native_process_unproven; return; }
    if [ "$context" != 1 ]; then nr_result stop 0 no_checkpoint; return; fi
    if [ "$mode" = probe ]; then
        nr_load || { nr_result stop 0 state_invalid; return; }
        nr_guard || { nr_result stop 0 "$reason"; return; }
        [ "$ready" = 1 ] && nr_result ready 0 ready_probe || nr_result wait 0 probe_only
        return
    fi
    nr_lock || { nr_result wait 0 decision_busy; return; }
    nr_load || { nr_result stop 0 state_invalid; return; }
    nr_guard || { nr_result stop 0 "$reason"; return; }
    [ "$(nr_bluetooth)" = 1 ] || { nr_result wait 0 bluetooth_off; return; }
    # Refresh evidence after acquiring the lock; an event may have changed it.
    now=$(nr_now)
    nr_uint "$now" || { nr_result stop 0 invalid_time; return; }
    nr_native || { nr_result wait 0 native_process_unproven; return; }
    if [ "$ready" = 1 ]; then
        nr_guard && [ "$(nr_bluetooth)" = 1 ] && [ "$(nr_cat "$NATIVE/penfix-native-state.pid")" = "$ble" ] && nr_target_ok || { nr_result wait 0 readiness_changed; return; }
        nr_unlock
        if nr_retire; then nr_result ready 0 handoff_complete; else nr_result stop 0 handoff_failed; fi
        return
    fi
    # An interrupted reservation cannot authorize another signal until its
    # actual signal time is known. Proven READY above can still hand off safely.
    [ "$signal_pending" = 0 ] || { nr_result stop 0 state_incomplete; return; }
    # START provenance can be cached across events when the bounded tail rolls.
    previous_proof=$owner_log_start
    link=unproven
    nr_link && link=5
    if [ "$owner_log_start" != "$previous_proof" ]; then
        nr_save || { nr_result stop 0 state_write_failed; return; }
    fi
    [ "$error_ms" -gt 0 ] && [ "$link" = 5 ] || { nr_result wait 0 awaiting_evidence; return; }
    [ "$attempts" -lt 2 ] || { nr_result wait 0 attempt_limit; return; }
    [ "$ble:$ble_start" != "$token1" ] && [ "$ble:$ble_start" != "$token2" ] || { nr_result wait 0 awaiting_restart; return; }
    # Positive delays are solely the already-proven identity failure's guards.
    due=$((owner_ms + 45000))
    guard_reason=controller_warmup
    error_due=$((error_ms + 15000))
    if [ "$error_due" -gt "$due" ]; then due=$error_due; guard_reason=identity_settle; fi
    if [ "$attempts" -gt 0 ] && [ $((last_term + 20000)) -gt "$due" ]; then due=$((last_term + 20000)); guard_reason=restart_cooldown; fi
    [ "$now" -ge "$due" ] || { nr_result wait "$((due - now))" "$guard_reason"; return; }
    nr_guard || { nr_result stop 0 "$reason"; return; }
    [ "$(nr_bluetooth)" = 1 ] || { nr_result wait 0 bluetooth_off; return; }
    nr_link && nr_target_ok || { nr_result wait 0 evidence_changed; return; }
    attempts=$((attempts + 1))
    last_term=$(nr_now)
    nr_uint "$last_term" || { nr_result stop 0 invalid_time; return; }
    [ "$attempts" = 1 ] && token1="$ble:$ble_start" || token2="$ble:$ble_start"
    # Reserve before signalling; final stable commit records the time AFTER
    # TERM. An interruption leaves reserved state, preventing an early retry.
    phase=reserved
    nr_save || { nr_result stop 0 state_write_failed; return; }
    nr_guard || { nr_result stop 0 "$reason"; return; }
    [ "$(nr_bluetooth)" = 1 ] || { nr_result wait 0 bluetooth_off; return; }
    nr_link && nr_target_ok || { nr_result wait 0 target_changed; return; }
    if nr_term "$ble"; then term_sent=1; else term_sent=0; fi
    last_term=$(nr_now)
    nr_uint "$last_term" || { nr_result stop 0 invalid_time; return; }
    phase=stable
    nr_save || { nr_result stop 0 state_write_failed; return; }
    if [ "$term_sent" = 1 ]; then nr_result signalled 1000 term_sent; else nr_result wait 0 term_failed; fi
}
nr_run() {
    result=stop
    reason=bad_arguments
    delay=0
    context=0
    ready=0
    ready_candidate=0
    error_ms=0
    attempts=0
    link=unproven
    locked=0
    nr_tmp=
    retire_job=
    retire_start=
    mode=event
    case "$1" in --event) ;; --probe) mode=probe ;; *) nr_emit; return 2 ;; esac
    [ "$#" = 2 ] && nr_uint "$2" && [ "$2" -gt 1 ] || { nr_emit; return 2; }
    owner=$2
    boot=$(nr_boot)
    owner_start=$(nr_start "$owner")
    hz=$(nr_hz)
    if ! nr_uint "$owner_start" || [ "$owner_start" -le 0 ] || ! nr_uint "$hz" || [ "$hz" -le 0 ] || [ -z "$boot" ]; then nr_result stop 0 invalid_runtime; nr_emit; return 0; fi
    owner_ms=$(nr_start_ms "$owner_start")
    now=$(nr_now)
    if ! nr_uint "$now" || [ "$owner_ms" -gt "$now" ]; then nr_result stop 0 invalid_time; nr_emit; return 0; fi
    nr_context || context=0
    # No checkpoint is terminal even when Bluetooth is currently off.
    if [ "$context" != 1 ] && [ "$mode" = event ]; then nr_result stop 0 no_checkpoint; nr_emit; return 0; fi
    if [ "$mode" = event ]; then
        trap nr_cleanup EXIT
        trap 'nr_cleanup; exit 0' INT TERM HUP
    fi
    nr_decide
    nr_unlock
    nr_emit
}
nr_emit() {
    printf 'NATIVE_BOOT_RESULT state=%s delay_ms=%s reason=%s mode=%s owner=%s owner_start=%s context=%s ble=%s ble_start=%s state_pid=%s ready=%s ready_candidate=%s error_ms=%s attempts=%s link=%s\n' "$result" "$delay" "$reason" "$mode" "${owner:-none}" "${owner_start:-none}" "$context" "${ble:-none}" "${ble_start:-none}" "${state_pid:-none}" "$ready" "$ready_candidate" "$error_ms" "$attempts" "$link"
}

# Production entry point. No source file or environment-injected test adapter.
nr_run "$@"
