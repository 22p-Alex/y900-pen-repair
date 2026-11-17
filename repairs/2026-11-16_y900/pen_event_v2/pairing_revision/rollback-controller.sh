#!/system/bin/sh
# Restore only the scoped controller file; no automatic service or tablet restart.
set -eu
MODULE=/data/adb/modules/pen_controller
BASE_SHA=071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d
NEW_SHA=${1:?installed reviewed candidate sha256 required}
case "$NEW_SHA" in *[!0-9a-f]*|'') exit 2 ;; esac
[ "${#NEW_SHA}" -eq 64 ] || exit 2
BACKUP=/data/local/tmp/pen-pairing-backup-$NEW_SHA
[ "$(sha256sum "$BACKUP/controller.dex" | cut -d ' ' -f 1)" = "$BASE_SHA" ] || exit 3
[ "$(sha256sum "$MODULE/controller.dex" | cut -d ' ' -f 1)" = "$NEW_SHA" ] || exit 4
TMP=$MODULE/.controller-pairing-rollback.tmp
trap 'rm -f "$TMP"' EXIT HUP INT TERM
cp -p "$BACKUP/controller.dex" "$TMP"
restorecon "$TMP"
mv -f "$TMP" "$MODULE/controller.dex"
restorecon "$MODULE/controller.dex"
[ "$(sha256sum "$MODULE/controller.dex" | cut -d ' ' -f 1)" = "$BASE_SHA" ] || exit 5
echo "ROLLED_BACK_ON_DISK sha256=$BASE_SHA restart_performed=false"
