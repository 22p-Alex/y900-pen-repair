#!/system/bin/sh
# Invoke using /data/adb/ksu/bin/busybox sh. Only replaces the launcher on disk.
set -eu
export PATH=/system/bin:/system/xbin:/vendor/bin:/product/bin:/data/adb/ksu/bin
ACTION=${1:?check/backup/install/rollback required}
MODULE=/data/adb/modules/pen_controller
STAGE=/data/local/tmp/pen-boot-entry-removal-26d2e794f6318b5e
BACKUP=/data/local/tmp/pen-boot-entry-removal-backup-26d2e794f6318b5e
BB=/data/adb/ksu/bin/busybox
BASE_SERVICE=f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c
NEW_SERVICE=26d2e794f6318b5ee8014a99ffbfcdf4cd48ca302ff955d2fa625d0ed732acc5
APK=e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225
CONTROLLER=1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e
BOOT_EVENTS=890d5ef8fd1ca72a21a6dadb37084c20e8ad0b640bc67cc43f8b8c4f4ee627e6

fail() { printf 'entry-removal: %s\n' "$*" >&2; exit 1; }
sha() { sha256sum "$1" | cut -d ' ' -f 1; }
regular() { [ -f "$1" ] && [ ! -L "$1" ] || fail "not a regular non-symlink file: $1"; }
hash_is() { regular "$1"; [ "$(sha "$1")" = "$2" ] || fail "hash mismatch: $1"; }
enabled() { [ ! -e "$MODULE/disable" ] && [ ! -e "$MODULE/stop" ] || fail 'module inactive'; }
payload_check() {
    hash_is "$MODULE/adapter.apk" "$APK"
    hash_is "$MODULE/controller.dex" "$CONTROLLER"
    hash_is "$MODULE/boot-events.dex" "$BOOT_EVENTS"
}
stage_check() {
    [ -d "$STAGE" ] && [ ! -L "$STAGE" ] || fail 'stage missing or symlink'
    hash_is "$STAGE/service-reviewed.sh" "$NEW_SERVICE"
}
base_check() { enabled; payload_check; hash_is "$MODULE/service.sh" "$BASE_SERVICE"; }
backup_check() {
    [ -d "$BACKUP" ] && [ ! -L "$BACKUP" ] || fail 'backup missing or symlink'
    hash_is "$BACKUP/service.sh" "$BASE_SERVICE"
    regular "$BACKUP/backup.sha256"
    (cd "$BACKUP" && sha256sum -c backup.sha256) || fail 'backup integrity check failed'
}
progress() {
    printf '%s\n' "$1" >"$BACKUP/progress.tmp"
    mv -f "$BACKUP/progress.tmp" "$BACKUP/progress"
}
replace_file() {
    source=$1; expected=$2; previous=$3
    hash_is "$MODULE/service.sh" "$previous"
    metadata=$(stat -c '%a:%u:%g' "$MODULE/service.sh")
    tmp=$MODULE/service.sh.entry-removal.$$.tmp
    [ ! -e "$tmp" ] && [ ! -L "$tmp" ] || fail "stale temporary file: $tmp"
    owned_tmp=$tmp
    cp -p "$MODULE/service.sh" "$tmp"
    cat "$source" >"$tmp"
    restorecon "$tmp" || fail 'temporary context restore failed'
    hash_is "$tmp" "$expected"
    [ "$(stat -c '%a:%u:%g' "$tmp")" = "$metadata" ] || fail 'temporary metadata changed'
    # Recheck immediately before rename; never overwrite an unrelated version.
    hash_is "$MODULE/service.sh" "$previous"
    mv -f "$tmp" "$MODULE/service.sh"
    owned_tmp=
    restorecon "$MODULE/service.sh" || fail 'target context restore failed; rollback required'
    hash_is "$MODULE/service.sh" "$expected"
    [ "$(stat -c '%a:%u:%g' "$MODULE/service.sh")" = "$metadata" ] || fail 'target metadata changed'
}

[ "$(id -u)" = 0 ] || fail 'root required'
[ "$(getprop ro.build.version.sdk)" = 37 ] || fail 'SDK mismatch'
[ "$(getprop ro.board.platform)" = sun ] || fail 'board mismatch'
[ -d "$MODULE" ] && [ ! -L "$MODULE" ] || fail 'module missing or symlink'
case "$ACTION" in check|backup|install|rollback) ;; *) fail 'unsupported action' ;; esac
# check performs no device writes, including no lock file creation.
if [ "$ACTION" = check ]; then stage_check; base_check; echo 'ENTRY_REMOVAL_BASELINE_OK'; exit 0; fi
umask 077
[ ! -L "$STAGE.install.lock" ] || fail 'operation lock is a symlink'
exec 8>"$STAGE.install.lock"
"$BB" flock -n 8 || fail 'another entry-removal operation owns the lock'
owned_tmp=
cleanup() { [ -z "$owned_tmp" ] || rm -f "$owned_tmp"; return 0; }
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
case "$ACTION" in
backup)
    stage_check; base_check
    [ ! -e "$BACKUP" ] && [ ! -L "$BACKUP" ] || fail 'backup already exists'
    mkdir "$BACKUP"
    cp -p "$MODULE/service.sh" "$BACKUP/service.sh"
    stat -c '%a:%u:%g' "$MODULE/service.sh" >"$BACKUP/metadata-before.txt"
    cat /proc/sys/kernel/random/boot_id >"$BACKUP/boot-id-before.txt"
    (cd "$BACKUP" && sha256sum service.sh metadata-before.txt boot-id-before.txt >backup.sha256)
    backup_check; progress prepared
    printf 'ENTRY_REMOVAL_BACKUP_READY path=%s\n' "$BACKUP"
    ;;
install)
    stage_check; backup_check; base_check
    [ "$(cat "$BACKUP/progress")" = prepared ] || fail 'prepared checkpoint required'
    [ "$(stat -c '%a:%u:%g' "$MODULE/service.sh")" = "$(cat "$BACKUP/metadata-before.txt")" ] || fail 'baseline metadata changed'
    progress installing
    replace_file "$STAGE/service-reviewed.sh" "$NEW_SERVICE" "$BASE_SERVICE"
    payload_check
    progress installed_no_restart
    echo 'ENTRY_REMOVAL_INSTALLED process_restart_performed=false'
    ;;
rollback)
    backup_check
    regular "$MODULE/service.sh"
    current=$(sha "$MODULE/service.sh")
    case "$current" in "$BASE_SERVICE"|"$NEW_SERVICE") ;; *) fail 'unrelated current service; stop for review' ;; esac
    progress rolling_back
    replace_file "$BACKUP/service.sh" "$BASE_SERVICE" "$current"
    progress rolled_back_no_restart
    echo 'ENTRY_REMOVAL_ROLLED_BACK process_restart_performed=false'
    # A disabled module remains disabled. No launcher, controller or host is started.
    ;;
esac
