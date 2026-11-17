#!/system/bin/sh
# Reviewed device operations: backup first, deploy separately, retain rollback.
set -eu
export PATH=/system/bin:/system/xbin:/vendor/bin:/data/adb/ksu/bin
ACTION=${1:?backup/deploy/rollback required}
STAGE=${2:?verified stage directory required}
MOD=/data/adb/modules/pen_controller
PKG=local.penfix.compat
BACKUP=/data/local/tmp/penfix-nativebridge-revision-reviewed-backup
. "$STAGE/manifest.env"
fail() { echo "revision: $*" >&2; exit 1; }
file_sha256() { sha256sum "$1" | cut -d ' ' -f 1; }
vector() { CLASSPATH="$MOD/tools/vector-cli.apk" app_process /system/bin org.matrix.vector.daemon.Cli "$@"; }
installed_path() {
    p=$(pm path "$PKG" 2>/dev/null || true)
    case "$p" in package:*) printf '%s\n' "${p#package:}" ;; *) return 1 ;; esac
}
install_apk_compatible() {
    # Follow the existing service's /data/local/tmp + restorecon installation path.
    install_input=/data/local/tmp/penfix-nativebridge-revision-reviewed-install.apk
    cp "$1" "$install_input"
    chown 2000:2000 "$install_input"
    chmod 644 "$install_input"
    restorecon "$install_input"
    pm install "$install_input" || return 1
    rm -f "$install_input"
}
baseline_check() {
    [ "$(file_sha256 "$MOD/adapter.apk")" = "$BASE_APK_SHA256" ] || fail 'module APK baseline changed'
    [ "$(file_sha256 "$MOD/service.sh")" = "$BASE_SERVICE_SHA256" ] || fail 'service baseline changed'
    [ "$(file_sha256 "$(installed_path)")" = "$BASE_APK_SHA256" ] || fail 'installed APK baseline changed'
}
replace_module() {
    cp "$1" "$MOD/adapter.apk.revision.tmp"
    cp "$2" "$MOD/service.sh.revision.tmp"
    chmod 644 "$MOD/adapter.apk.revision.tmp"
    chmod 755 "$MOD/service.sh.revision.tmp"
    chown 0:0 "$MOD/adapter.apk.revision.tmp" "$MOD/service.sh.revision.tmp"
    mv -f "$MOD/adapter.apk.revision.tmp" "$MOD/adapter.apk"
    mv -f "$MOD/service.sh.revision.tmp" "$MOD/service.sh"
    restorecon "$MOD/adapter.apk" "$MOD/service.sh" 2>/dev/null || true
}
restore_package_data() {
    new_uid=$(stat -c %u "/data/user/0/$PKG")
    [ "$new_uid" -ge 10000 ] || fail 'new app UID missing'
    # Archives contain only this package's CE/DE directories; no native-app data.
    for kind in ce de; do
        if [ -f "$BACKUP/$kind.tar" ]; then tar -xpf "$BACKUP/$kind.tar" -C /; fi
    done
    cache_gid=$((new_uid + 10000))
    for dir in "/data/user/0/$PKG" "/data/user_de/0/$PKG"; do
        [ -d "$dir" ] || continue
        chown -R "$new_uid:$new_uid" "$dir"
        for name in cache code_cache; do
            if [ -d "$dir/$name" ]; then chown -R "$new_uid:$cache_gid" "$dir/$name"; fi
        done
        restorecon -RF "$dir"
    done
}
restore_scope() {
    # Exact scope independently read and reviewed before deployment.
    vector modules disable "$PKG" >/dev/null 2>&1 || true
    vector modules enable "$PKG"
    vector scope set "$PKG" com.coloros.note/0 com.goodnotesapp/0 com.oplus.ipemanager/0 com.ss.android.ugc.aweme/0
    vector scope --json ls "$PKG" >"$BACKUP/scope-after.json"
    vector modules --json ls >"$BACKUP/modules-after.json"
}
[ "$(id -u)" = 0 ] || fail 'root required'
[ "$(getprop ro.build.version.sdk)" = 37 ] || fail 'SDK mismatch'
[ -d "$MOD" ] && [ ! -e "$MOD/disable" ] || fail 'pen_controller not active'
[ "$(file_sha256 "$STAGE/local.penfix.compat-v2.apk")" = "$NEW_APK_SHA256" ] || fail 'staged APK mismatch'
[ "$(file_sha256 "$STAGE/service-v2.sh")" = "$NEW_SERVICE_SHA256" ] || fail 'staged service mismatch'
case "$ACTION" in
backup)
    baseline_check
    [ ! -e "$BACKUP" ] || fail 'backup already exists'
    umask 077
    mkdir "$BACKUP"
    cp "$MOD/adapter.apk" "$BACKUP/adapter.apk"
    cp "$MOD/service.sh" "$BACKUP/service.sh"
    cp "$(installed_path)" "$BACKUP/installed.apk"
    cp "$STAGE/manifest.env" "$BACKUP/manifest.env"
    vector scope --json ls "$PKG" >"$BACKUP/scope-before.json"
    vector modules --json ls >"$BACKUP/modules-before.json"
    stat -c '%u:%g %a %n' "/data/user/0/$PKG" >"$BACKUP/data-metadata.txt"
    for entry in ce:data/user/0 de:data/user_de/0; do
        kind=${entry%%:*}; base=${entry#*:}
        if [ -d "/$base/$PKG" ]; then
            tar -cpf "$BACKUP/$kind.tar" -C / "$base/$PKG"
            tar -tf "$BACKUP/$kind.tar" >"$BACKUP/$kind-members.txt"
        fi
    done
    cat /proc/sys/kernel/random/boot_id >"$BACKUP/boot-id-before.txt"
    sha256sum "$BACKUP"/*.apk "$BACKUP"/*.sh "$BACKUP"/*.tar >"$BACKUP/backup-sha256.txt"
    printf '%s\n' prepared >"$BACKUP/progress"
    echo "BACKUP_READY=$BACKUP"
    ;;
deploy|resume-install)
    (cd /; sha256sum -c "$BACKUP/backup-sha256.txt")
    if [ "$ACTION" = deploy ]; then
        [ "$(cat "$BACKUP/progress")" = prepared ] || fail 'verified prepared backup required'
        baseline_check
        replace_module "$STAGE/local.penfix.compat-v2.apk" "$STAGE/service-v2.sh"
        printf '%s\n' module_staged >"$BACKUP/progress"
        pm uninstall "$PKG" || fail 'uninstall failed; rollback available'
        printf '%s\n' uninstalled >"$BACKUP/progress"
    else
        [ "$(cat "$BACKUP/progress")" = uninstalled ] || fail 'uninstalled checkpoint required'
        if installed_path >/dev/null; then fail 'package unexpectedly installed'; fi
        [ "$(file_sha256 "$MOD/adapter.apk")" = "$NEW_APK_SHA256" ] || fail 'staged module APK changed'
        [ "$(file_sha256 "$MOD/service.sh")" = "$NEW_SERVICE_SHA256" ] || fail 'staged service changed'
    fi
    install_apk_compatible "$MOD/adapter.apk" || fail 'install failed; rollback available'
    [ "$(file_sha256 "$(installed_path)")" = "$NEW_APK_SHA256" ] || fail 'installed APK mismatch'
    restore_package_data
    restore_scope
    [ -f /data/user/0/com.oplus.ipemanager/files/penfix-native-state.enable ] || fail 'native enable flag absent'
    printf '%s\n' installed_needs_reboot >"$BACKUP/progress"
    echo 'DEPLOYED_NEEDS_REBOOT=true'
    ;;
rollback)
    [ -d "$BACKUP" ] || fail 'backup missing'
    (cd /; sha256sum -c "$BACKUP/backup-sha256.txt")
    [ "$(file_sha256 "$BACKUP/adapter.apk")" = "$BASE_APK_SHA256" ] || fail 'backup APK mismatch'
    [ "$(file_sha256 "$BACKUP/service.sh")" = "$BASE_SERVICE_SHA256" ] || fail 'backup service mismatch'
    case "$(file_sha256 "$MOD/adapter.apk")" in "$BASE_APK_SHA256"|"$NEW_APK_SHA256") ;; *) fail 'module changed after deployment' ;; esac
    case "$(file_sha256 "$MOD/service.sh")" in "$BASE_SERVICE_SHA256"|"$NEW_SERVICE_SHA256") ;; *) fail 'service changed after deployment' ;; esac
    if current=$(installed_path); then
        case "$(file_sha256 "$current")" in "$BASE_APK_SHA256"|"$NEW_APK_SHA256") ;; *) fail 'installed package changed' ;; esac
        pm uninstall "$PKG" || fail 'rollback uninstall failed'
    fi
    replace_module "$BACKUP/adapter.apk" "$BACKUP/service.sh"
    install_apk_compatible "$MOD/adapter.apk" || fail 'baseline install failed'
    [ "$(file_sha256 "$(installed_path)")" = "$BASE_APK_SHA256" ] || fail 'restored installed hash mismatch'
    restore_package_data
    restore_scope
    printf '%s\n' rolled_back_needs_reboot >"$BACKUP/progress"
    echo 'ROLLED_BACK_NEEDS_REBOOT=true'
    ;;
*) fail 'unsupported action' ;;
esac
