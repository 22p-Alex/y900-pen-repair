#!/system/bin/sh
set -e
file=/data/adb/penfix-unified-rollback.path
path=$(cat "$file" 2>/dev/null)
case "$path" in /data/local/tmp/pen-unified-*/restore-previous.sh) ;; *) echo 'No verified unified migration backup registered'; exit 2 ;; esac
[ -f "$path" ] || exit 3
exec sh "$path"
