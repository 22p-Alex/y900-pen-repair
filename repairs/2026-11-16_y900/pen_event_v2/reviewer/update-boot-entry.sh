#!/system/bin/sh
# This step changes only service.sh; APK and controller have separate backups.
set -eu
export PATH=/system/bin:/system/xbin:/vendor/bin:/data/adb/ksu/bin
ACTION=${1:?install/rollback required}
STAGE=${2:?verified stage directory required}
MOD=/data/adb/modules/pen_controller
BACKUP=/data/local/tmp/penfix-nativebridge-boot-entry-backup
. "$STAGE/manifest.env"
fail() { echo "boot-entry: $*" >&2; exit 1; }
file_sha256() { sha256sum "$1" | cut -d ' ' -f 1; }
replace_service() {
    cp "$1" "$MOD/service.sh.boot-entry.tmp"
    chown 0:0 "$MOD/service.sh.boot-entry.tmp"
    chmod 755 "$MOD/service.sh.boot-entry.tmp"
    mv -f "$MOD/service.sh.boot-entry.tmp" "$MOD/service.sh"
    restorecon "$MOD/service.sh" 2>/dev/null || true
}
[ "$(id -u)" = 0 ] || fail 'root required'
[ "$(getprop ro.build.version.sdk)" = 37 ] || fail 'SDK mismatch'
[ ! -e "$MOD/disable" ] || fail 'pen controller disabled'
[ "$BASE_SERVICE_SHA256" = 53296adaeb1b725a9ef7265bf99db1b6ad56b0016cf1010a098d2e251fa3c455 ] || fail 'unexpected source baseline'
[ "$(file_sha256 "$MOD/adapter.apk")" = ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29 ] || fail 'bridge APK changed'
[ "$(file_sha256 "$MOD/controller.dex")" = 071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d ] || fail 'controller changed'
case "$ACTION" in
install)
    [ ! -e "$BACKUP" ] || fail 'backup already exists'
    [ "$(file_sha256 "$MOD/service.sh")" = "$BASE_SERVICE_SHA256" ] || fail 'service baseline changed'
    [ "$(file_sha256 "$STAGE/service-boot-entry.sh")" = "$NEW_SERVICE_SHA256" ] || fail 'staged service mismatch'
    umask 077
    mkdir "$BACKUP"
    cp "$MOD/service.sh" "$BACKUP/service.sh"
    cp "$STAGE/manifest.env" "$BACKUP/manifest.env"
    cat /proc/sys/kernel/random/boot_id >"$BACKUP/boot-id-before.txt"
    sha256sum "$BACKUP/service.sh" >"$BACKUP/service-sha256.txt"
    replace_service "$STAGE/service-boot-entry.sh"
    [ "$(file_sha256 "$MOD/service.sh")" = "$NEW_SERVICE_SHA256" ] || fail 'updated service mismatch'
    printf '%s\n' installed_needs_reboot >"$BACKUP/progress"
    echo 'BOOT_ENTRY_INSTALLED_NEEDS_REBOOT=true'
    ;;
rollback)
    [ -d "$BACKUP" ] || fail 'backup missing'
    [ "$(file_sha256 "$BACKUP/service.sh")" = "$BASE_SERVICE_SHA256" ] || fail 'backup mismatch'
    [ "$(file_sha256 "$MOD/service.sh")" = "$NEW_SERVICE_SHA256" ] || fail 'service changed after install'
    replace_service "$BACKUP/service.sh"
    printf '%s\n' rolled_back_needs_reboot >"$BACKUP/progress"
    echo 'BOOT_ENTRY_ROLLED_BACK_NEEDS_REBOOT=true'
    ;;
*) fail 'unsupported action' ;;
esac
