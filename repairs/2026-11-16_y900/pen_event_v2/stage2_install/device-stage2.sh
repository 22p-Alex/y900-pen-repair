#!/system/bin/sh
# Run only after independent review and backup verification. Never restart a host or change pairing.
set -eu
export PATH=/system/bin:/system/xbin:/vendor/bin:/product/bin:/data/adb/ksu/bin
ACTION=${1:?check/backup/install/rollback required}
MODULE=/data/adb/modules/pen_controller
STAGE=/data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f
BACKUP=/data/local/tmp/pen-stage2-reasons-backup-e5930d931dd4e36f
PKG=local.penfix.compat
DATA=/data/user/0/local.penfix.compat
BB=/data/adb/ksu/bin/busybox
BASE_APK=ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29
NEW_APK=e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225
BASE_SERVICE=6527f1bb83076b1c778ab50a099d2e2d4804d246561e0d7c54716fed0e12db56
NEW_SERVICE=f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c

fail() { printf 'stage2: %s\n' "$*" >&2; exit 1; }
sha() { sha256sum "$1" | cut -d ' ' -f 1; }
regular() { [ -f "$1" ] && [ ! -L "$1" ] || fail "not a regular non-symlink file: $1"; }
hash_is() { regular "$1"; [ "$(sha "$1")" = "$2" ] || fail "hash mismatch: $1"; }
pm() { /system/bin/pm "$@" 8>&-; }
vector() { CLASSPATH="$MODULE/tools/vector-cli.apk" app_process /system/bin org.matrix.vector.daemon.Cli "$@" 8>&-; }
installed_path() {
    path=$(pm path --user 0 "$PKG") || return 1
    [ "$(printf '%s\n' "$path" | wc -l)" -eq 1 ] || return 1
    case "$path" in package:/data/app/*/base.apk) printf '%s\n' "${path#package:}" ;; *) return 1 ;; esac
}
module_enabled() {
    vector modules --json ls | awk '
        /"PACKAGE": "local.penfix.compat"/ {target=1; next}
        target && /"STATUS":/ {if ($0 ~ /"enabled"/) ok=1; target=0}
        END {exit !ok}'
}
stage_check() {
    [ -d "$STAGE" ] && [ ! -L "$STAGE" ] || fail 'stage missing or symlink'
    hash_is "$STAGE/adapter.apk" "$NEW_APK"
    hash_is "$STAGE/service-reviewed.sh" "$NEW_SERVICE"
}
base_check() {
    hash_is "$MODULE/adapter.apk" "$BASE_APK"
    hash_is "$MODULE/service.sh" "$BASE_SERVICE"
    current=$(installed_path) || fail 'one installed base.apk required'
    hash_is "$current" "$BASE_APK"
    [ "$(stat -c %u "$DATA")" = 10354 ] || fail 'baseline UID changed'
    module_enabled || fail 'compat module not enabled'
}
progress() {
    printf '%s\n' "$1" >"$BACKUP/progress.tmp"
    mv -f "$BACKUP/progress.tmp" "$BACKUP/progress"
}
backup_check() {
    [ -d "$BACKUP" ] && [ ! -L "$BACKUP" ] || fail 'verified backup missing'
    hash_is "$BACKUP/adapter.apk" "$BASE_APK"
    hash_is "$BACKUP/installed.apk" "$BASE_APK"
    hash_is "$BACKUP/service.sh" "$BASE_SERVICE"
    (cd "$BACKUP" && sha256sum -c backup.sha256) || fail 'backup integrity check failed'
}
scope_unchanged() {
    vector scope --json ls "$PKG" >"$BACKUP/scope-after.json" || fail 'scope query failed'
    cmp -s "$BACKUP/scope-before.json" "$BACKUP/scope-after.json" || fail 'scope changed; stop before activation'
    module_enabled || fail 'module no longer enabled; stop before activation'
    [ "$(stat -c %u "$DATA")" = "$(cat "$BACKUP/uid-before.txt")" ] || fail 'app UID changed'
}
replace_file() {
    source=$1; target=$2; expected=$3
    regular "$target"
    tmp=$target.stage2-reviewed.$$.tmp
    [ ! -e "$tmp" ] && [ ! -L "$tmp" ] || fail "stale replacement file: $tmp"
    owned_tmp=$tmp
    cp -p "$target" "$tmp"
    cat "$source" >"$tmp"
    restorecon "$tmp" || fail 'temporary file context restore failed'
    hash_is "$tmp" "$expected"
    mv -f "$tmp" "$target"
    restorecon "$target" || fail 'target context restore failed'
    hash_is "$target" "$expected"
    owned_tmp=
}
install_package() {
    # Same effective signer and versionCode: replace in place, preserving UID, data and scopes.
    input=$STAGE/package-install.apk
    [ ! -e "$input" ] && [ ! -L "$input" ] || fail 'stale package install input'
    owned_input=$input
    cp "$1" "$input"
    chown 2000:2000 "$input"
    chmod 644 "$input"
    restorecon "$input" || fail 'package input context restore failed'
    if ! pm install -r --user 0 "$input" >"$BACKUP/pm-install-output.txt" 2>&1; then
        cat "$BACKUP/pm-install-output.txt" >&2
        fail 'package update failed; backup retained'
    fi
    grep -qx Success "$BACKUP/pm-install-output.txt" || fail 'pm did not report success'
    current=$(installed_path) || fail 'installed path absent after update'
    hash_is "$current" "$2"
    rm -f "$input"
    owned_input=
}
known_current() {
    regular "$1"
    case "$(sha "$1")" in "$2"|"$3") ;; *) fail "unrelated change: $1" ;; esac
}

[ "$(id -u)" = 0 ] || fail 'root required'
[ "$(getprop ro.build.version.sdk)" = 37 ] || fail 'SDK mismatch'
[ -d "$MODULE" ] && [ ! -L "$MODULE" ] || fail 'module missing or symlink'
[ ! -e "$MODULE/disable" ] && [ ! -e "$MODULE/stop" ] || fail 'module inactive'
case "$ACTION" in check|backup|install|rollback) ;; *) fail 'unsupported action' ;; esac
# check does not create a lock or write the device.
if [ "$ACTION" = check ]; then stage_check; base_check; echo 'STAGE2_BASELINE_OK'; exit 0; fi
umask 077
[ ! -L "$STAGE.install.lock" ] || fail 'operation lock is a symlink'
exec 8>"$STAGE.install.lock"
"$BB" flock -n 8 || fail 'another stage2 operation owns the lock'
owned_tmp=
owned_input=
cleanup() {
    [ -z "$owned_tmp" ] || rm -f "$owned_tmp"
    [ -z "$owned_input" ] || rm -f "$owned_input"
    return 0
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
case "$ACTION" in
backup)
    stage_check; base_check
    [ ! -e "$BACKUP" ] && [ ! -L "$BACKUP" ] || fail 'backup already exists'
    mkdir "$BACKUP"
    cp -p "$MODULE/adapter.apk" "$BACKUP/adapter.apk"
    cp -p "$MODULE/service.sh" "$BACKUP/service.sh"
    cp -p "$(installed_path)" "$BACKUP/installed.apk"
    vector scope --json ls "$PKG" >"$BACKUP/scope-before.json" || fail 'scope query failed'
    vector modules --json ls >"$BACKUP/modules-before.json" || fail 'module query failed'
    stat -c %u "$DATA" >"$BACKUP/uid-before.txt"
    cat /proc/sys/kernel/random/boot_id >"$BACKUP/boot-id-before.txt"
    (cd "$BACKUP" && sha256sum adapter.apk installed.apk service.sh scope-before.json modules-before.json uid-before.txt boot-id-before.txt >backup.sha256)
    backup_check; progress prepared
    printf 'STAGE2_BACKUP_READY path=%s\n' "$BACKUP"
    ;;
install)
    stage_check; backup_check; base_check
    [ "$(cat "$BACKUP/progress")" = prepared ] || fail 'prepared checkpoint required'
    scope_unchanged
    progress installing
    install_package "$STAGE/adapter.apk" "$NEW_APK"
    progress package_updated
    replace_file "$STAGE/adapter.apk" "$MODULE/adapter.apk" "$NEW_APK"
    progress module_updated
    replace_file "$STAGE/service-reviewed.sh" "$MODULE/service.sh" "$NEW_SERVICE"
    scope_unchanged
    progress installed_no_host_restart
    echo 'STAGE2_INSTALLED host_restart_performed=false'
    ;;
rollback)
    backup_check
    known_current "$MODULE/adapter.apk" "$BASE_APK" "$NEW_APK"
    known_current "$MODULE/service.sh" "$BASE_SERVICE" "$NEW_SERVICE"
    current=$(installed_path) || fail 'installed package absent; stop for review'
    known_current "$current" "$BASE_APK" "$NEW_APK"
    scope_unchanged
    progress rolling_back
    if [ "$(sha "$current")" != "$BASE_APK" ]; then
        install_package "$BACKUP/installed.apk" "$BASE_APK"
    fi
    replace_file "$BACKUP/adapter.apk" "$MODULE/adapter.apk" "$BASE_APK"
    replace_file "$BACKUP/service.sh" "$MODULE/service.sh" "$BASE_SERVICE"
    scope_unchanged
    progress rolled_back_no_host_restart
    echo 'STAGE2_ROLLED_BACK host_restart_performed=false'
    ;;
esac
