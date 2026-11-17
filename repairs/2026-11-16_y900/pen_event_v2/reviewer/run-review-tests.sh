#!/usr/bin/env bash
set -euo pipefail
REVIEW_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
python3 - "$REVIEW_ROOT" "${1:-after}" <<'PY'
from pathlib import Path
import hashlib, shutil, subprocess, sys
review = Path(sys.argv[1])
stage = sys.argv[2]
assert stage in ('before', 'after')
original_classes = review.parent / 'nativebridge/harness-runtime/.build/classes'
classes = review / '.build/classes'
if not original_classes.is_dir():
    raise SystemExit('First run nativebridge/run-tests.sh to build the actual class adapter.')
shutil.copytree(original_classes, classes, dirs_exist_ok=True)
for src in original_classes.rglob('*.class'):
    assert src.read_bytes() == (classes / src.relative_to(original_classes)).read_bytes()
subprocess.run(['/usr/bin/javac', '-cp', str(classes), '-d', str(classes), str(review / 'ReviewRegressions.java')], check=True)
p = subprocess.run(['/usr/bin/java', '-Dharness.root=' + str(review), '-Dreview.before=' + str(stage == 'before').lower(), '-cp', str(classes), 'harness.nativebridge.ReviewRegressions'], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
(review / ('regressions-' + stage + '.txt')).write_text(p.stdout)
print(p.stdout, end='')
raise SystemExit(p.returncode)
PY
