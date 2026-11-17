#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD="$ROOT/.build"
EVIDENCE="$ROOT/evidence"
EXTRA_SOURCES=()
ADAPTER=""
EXTRA_CLASSPATH=""
while (($#)); do
  case "$1" in
    --sources) EXTRA_SOURCES+=("$2"); shift 2 ;;
    --adapter) ADAPTER="$2"; shift 2 ;;
    --classpath) EXTRA_CLASSPATH="$2"; shift 2 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done
if [[ ${EXTRA_SOURCES[@]+present} == present ]] && [[ -z "$ADAPTER" ]]; then
  echo '--sources requires --adapter (BridgeAdapter implementation)' >&2; exit 2
fi
# Generated content only. Every writable path is anchored inside this harness.
rm -rf "$BUILD"
mkdir -p "$BUILD/classes" "$EVIDENCE"
rm -rf "$EVIDENCE/traces"
python3 - "$ROOT" ${EXTRA_SOURCES[@]+"${EXTRA_SOURCES[@]}"} <<'PY_SOURCES'
from pathlib import Path
import sys
root=Path(sys.argv[1])
sources=[]
for name in ('stubs','src','fixtures','tests'):
    sources.extend((root/name).rglob('*.java'))
for arg in sys.argv[2:]:
    path=Path(arg)
    if not path.exists(): raise SystemExit('Source path does not exist: '+arg)
    sources.extend(path.rglob('*.java') if path.is_dir() else [path])
def quote(path):
    return '"'+str(path.resolve()).replace('\\','\\\\').replace('"','\\"')+'"'
(root/'.build/sources.list').write_text('\n'.join(quote(p) for p in sorted(set(sources)))+'\n')
PY_SOURCES
JAVAC_ARGS=(-encoding UTF-8 --release 11 -d "$BUILD/classes")
if [[ -n "$EXTRA_CLASSPATH" ]]; then JAVAC_ARGS+=(-classpath "$EXTRA_CLASSPATH"); fi
/usr/bin/javac "${JAVAC_ARGS[@]}" @"$BUILD/sources.list" > "$EVIDENCE/compile-output.txt" 2>&1 || { cat "$EVIDENCE/compile-output.txt"; exit 2; }
JAVA_CLASSPATH="$BUILD/classes${EXTRA_CLASSPATH:+:$EXTRA_CLASSPATH}"
JAVA=(/usr/bin/java "-Dharness.root=$ROOT" -cp "$JAVA_CLASSPATH" harness.tests.PropertiesSuite)
/usr/bin/javac -version > "$EVIDENCE/jdk-version.txt" 2>&1
"${JAVA[@]}" --mode reference --suite reference | tee "$EVIDENCE/reference-output.txt"
negative() {
  local mode="$1" name="$2" property="${3:-}" status=0
  local selection=()
  if [[ -n "$property" ]]; then selection=(--property "$property"); fi
  "${JAVA[@]}" --mode "$mode" --suite "$name" ${selection[@]+"${selection[@]}"} > "$EVIDENCE/$name-output.txt" 2>&1 || status=$?
  if [[ "$status" != 1 ]]; then
    cat "$EVIDENCE/$name-output.txt"
    echo "Negative control $name must fail via assertions (exit=1), actual=$status" >&2; exit 2
  fi
}
negative current current-defects
negative IDENTITY_FIRST mutation-identity-first P1
negative MISSING_RETRY_ACTIONS mutation-missing-retries P2
negative DUPLICATE_REGISTRATION mutation-duplicate-subscriptions P2
negative DROP_REQUEST mutation-drop-request P3
negative KEEP_ON_UNDOCK mutation-keep-on-undock P3
negative IGNORE_EXPIRY mutation-ignore-expiry P3
negative REPEAT_SHOWN mutation-repeat-shown P3
negative REQUIRE_TX_FOR_SHOW mutation-require-tx P3
negative ACCEPT_STALE_CALLBACKS mutation-accept-stale P4
negative NO_STATE_ON_FAILURE mutation-failure-no-state P5
negative RECREATE_LOG mutation-recreate-log P5
negative SKIP_PRIMING mutation-skip-priming P6
python3 "$ROOT/verify_evidence.py" "$EVIDENCE" | tee "$EVIDENCE/verification-output.txt"
if [[ -n "$ADAPTER" ]]; then
  "${JAVA[@]}" --adapter "$ADAPTER" --suite external-adapter | tee "$EVIDENCE/external-adapter-output.txt"
fi
