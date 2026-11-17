#!/usr/bin/env bash
set -euo pipefail
REVIEW_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
python3 - "$REVIEW_ROOT" "${1:-nativebridge_revision}" <<'PY'
from pathlib import Path
import shutil, subprocess, sys
review = Path(sys.argv[1])
candidate_name = sys.argv[2]
assert candidate_name in ('nativebridge', 'nativebridge_revision')
candidate = review.parent / candidate_name
original_classes = candidate / 'harness-runtime/.build/classes'
work = review / ('acceptance-' + candidate_name)
classes = work / '.build/classes'
if not original_classes.is_dir():
    raise SystemExit('First run the candidate run-tests.sh to compile its actual production test adapter.')
shutil.copytree(original_classes, classes, dirs_exist_ok=True)
for src in original_classes.rglob('*.class'):
    assert src.read_bytes() == (classes / src.relative_to(original_classes)).read_bytes()
sources = [review / 'ReviewRegressions.java', review / 'RevisionAcceptance.java']
subprocess.run(['/usr/bin/javac', '-cp', str(classes), '-d', str(classes)] + [str(p) for p in sources], check=True)
failed = False
work.mkdir(exist_ok=True)
for main in ('ReviewRegressions', 'RevisionAcceptance'):
    p = subprocess.run(['/usr/bin/java', '-Dharness.root=' + str(work), '-cp', str(classes), 'harness.nativebridge.' + main], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    (work / (main + '.txt')).write_text(p.stdout)
    print(p.stdout, end='')
    if p.returncode not in (0, 1):
        raise SystemExit(p.returncode)
    failed |= p.returncode != 0
raise SystemExit(1 if failed else 0)
PY
