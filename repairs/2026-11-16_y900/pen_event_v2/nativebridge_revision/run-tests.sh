#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"
mkdir -p "$ROOT/evidence/reason-details"
python3 prepare_harness.py
ARGS=(--sources "$ROOT/harness-adapter" --sources "$ROOT/test-src/before" --sources "$ROOT/test-src/after")
status=0
bash "$ROOT/harness-runtime/run.sh" "${ARGS[@]}" --adapter harness.nativebridge.BeforeAdapter >"$ROOT/evidence/before-run.txt" 2>&1 || status=$?
[ "$status" = 1 ] || { cat "$ROOT/evidence/before-run.txt"; echo 'Legacy must fail by assertions'; exit 2; }
python3 - "$ROOT" <<'PY'
import json,shutil,sys
from pathlib import Path
r=Path(sys.argv[1]);s=json.loads((r/'harness-runtime/evidence/external-adapter-summary.json').read_text())
assert s['errors']==0 and {'P1','P2','P3','P5'}<=set(s['failed_properties']),s
p=r/'evidence/before'
if p.exists():shutil.rmtree(p)
shutil.copytree(r/'harness-runtime/evidence',p)
print('BEFORE actual NativeBridge: '+str(s))
PY
bash "$ROOT/harness-runtime/run.sh" "${ARGS[@]}" --adapter harness.nativebridge.NativeAdapter >"$ROOT/evidence/after-run.txt" 2>&1
/usr/bin/java "-Dharness.root=$ROOT/harness-runtime" -cp "$ROOT/harness-runtime/.build/classes" harness.nativebridge.SupplementalTest >"$ROOT/evidence/supplemental-output.txt" 2>&1
python3 - "$ROOT" <<'PY'
import json,shutil,sys
from pathlib import Path
r=Path(sys.argv[1]);s=json.loads((r/'harness-runtime/evidence/external-adapter-summary.json').read_text())
assert s['errors']==0 and s['failed']==0 and s['passed']==45,s
p=r/'evidence/after'
if p.exists():shutil.rmtree(p)
shutil.copytree(r/'harness-runtime/evidence',p)
print('AFTER actual NativeBridgeV2: '+str(s))
print((r/'evidence/supplemental-output.txt').read_text())
PY

review_status=0
/usr/bin/java -Dreview.before=true "-Dharness.root=$ROOT/harness-runtime" -cp "$ROOT/harness-runtime/.build/classes" harness.nativebridge.ReviewRegressions >"$ROOT/evidence/review-before.txt" 2>&1 || review_status=$?
[ "$review_status" = 1 ] || { cat "$ROOT/evidence/review-before.txt"; exit 2; }
for spec in 'ReviewRegressions:review-after' 'RevisionAcceptance:acceptance-after' 'RevisionSupplementalTest:revision-extra' 'ReasonStateTest:reason-details/reason-after'; do
  main=${spec%%:*}; label=${spec#*:}
  /usr/bin/java "-Dharness.root=$ROOT/harness-runtime" -cp "$ROOT/harness-runtime/.build/classes" "harness.nativebridge.$main" >"$ROOT/evidence/$label.txt" 2>&1
  cat "$ROOT/evidence/$label.txt"
done

python3 - "$ROOT" <<'PYVERIFY'
from pathlib import Path
import re,sys
r=Path(sys.argv[1]);s=(r/'evidence/review-before.txt').read_text()
assert 'SUMMARY REVIEW version=before failed=2 cases=7' in s,s
assert len(re.findall(r'^PASS REVIEW\.',s,re.M))==5 and len(re.findall(r'^FAIL REVIEW\.',s,re.M))==2,s
assert 'Exception in thread' not in s,s
print('Legacy review: 5 pass/2 assertion failures, no runtime exception')
PYVERIFY
