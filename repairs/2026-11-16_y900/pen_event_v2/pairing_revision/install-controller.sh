#!/system/bin/sh
# Device-side only. Execute after Fable approval and source commit; does not restart anything.
set -eu
MODULE=/data/adb/modules/pen_controller
BASE_SHA=071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d
STAGED=${1:?staged controller.dex path required}
NEW_SHA=${2:?reviewed candidate sha256 required}
case "$NEW_SHA" in *[!0-9a-f]*|'') exit 2 ;; esac
[ "${#NEW_SHA}" -eq 64 ] || exit 2
[ "$(sha256sum "$STAGED" | cut -d ' ' -f 1)" = "$NEW_SHA" ] || exit 3
[ "$(sha256sum "$MODULE/controller.dex" | cut -d ' ' -f 1)" = "$BASE_SHA" ] || exit 4
BACKUP=/data/local/tmp/pen-pairing-backup-$NEW_SHA
mkdir -p "$BACKUP"
chmod 0700 "$BACKUP"
if [ ! -f "$BACKUP/controller.dex" ]; then cp -p "$MODULE/controller.dex" "$BACKUP/controller.dex"; fi
[ "$(sha256sum "$BACKUP/controller.dex" | cut -d ' ' -f 1)" = "$BASE_SHA" ] || exit 5
TMP=$MODULE/.controller-pairing-reviewed.tmp
trap 'rm -f "$TMP"' EXIT HUP INT TERM
cp -p "$MODULE/controller.dex" "$TMP"
cat "$STAGED" > "$TMP"
restorecon "$TMP"
[ "$(sha256sum "$TMP" | cut -d ' ' -f 1)" = "$NEW_SHA" ] || exit 6
mv -f "$TMP" "$MODULE/controller.dex"
restorecon "$MODULE/controller.dex"
[ "$(sha256sum "$MODULE/controller.dex" | cut -d ' ' -f 1)" = "$NEW_SHA" ] || exit 7
echo "INSTALLED_ON_DISK sha256=$NEW_SHA backup=$BACKUP restart_performed=false"
