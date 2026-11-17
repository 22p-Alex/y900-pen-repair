#!/usr/bin/env python3
"""Build and test the exact observer sources using pinned local Android tools."""
from pathlib import Path
import hashlib
import json
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent
TOOLS = Path('/private/tmp/pen-reboot-tools')
BUILD = ROOT / 'build'
CLASSES = BUILD / 'classes'
TEST_CLASSES = BUILD / 'test-classes'
DEX = BUILD / 'dex'
for path in (CLASSES, TEST_CLASSES, DEX):
    if path.exists():
        shutil.rmtree(path)
    path.mkdir(parents=True)

sources = sorted((ROOT / 'src').rglob('*.java'))
subprocess.run(['/usr/bin/javac', '--release', '8', '-classpath', str(TOOLS / 'android.jar'),
                '-d', str(CLASSES)] + [str(p) for p in sources], check=True)
pure = [ROOT / 'src/penfix/boot/EventGate.java', ROOT / 'src/penfix/boot/RecoveryResult.java']
tests = sorted((ROOT / 'test').rglob('*.java'))
subprocess.run(['/usr/bin/javac', '--release', '8', '-d', str(TEST_CLASSES)] +
               [str(p) for p in pure + tests], check=True)
tested = subprocess.run(['/usr/bin/java', '-cp', str(TEST_CLASSES), 'penfix.boot.EventGateTest'],
                        check=True, text=True, capture_output=True)
print(tested.stdout, end='')
classes = sorted(CLASSES.rglob('*.class'))
subprocess.run(['/usr/bin/java', '-cp', str(TOOLS / 'r8.jar'), 'com.android.tools.r8.D8',
                '--min-api', '26', '--lib', str(TOOLS / 'android.jar'), '--output', str(DEX)] +
               [str(p) for p in classes], check=True)
artifact = ROOT / 'boot-events.dex'
shutil.copyfile(DEX / 'classes.dex', artifact)
if (DEX / 'classes2.dex').exists():
    raise SystemExit('Unexpected multidex')
manifest = {
    'artifact': str(artifact), 'sha256': hashlib.sha256(artifact.read_bytes()).hexdigest(),
    'size': artifact.stat().st_size, 'min_api': 26, 'target_sdk': 37,
    'java': 'Corretto 11.0.31, --release 8', 'd8': '8.3.37',
    'tools': {name: hashlib.sha256((TOOLS / name).read_bytes()).hexdigest() for name in ('android.jar', 'r8.jar')},
    'sources': {str(path.relative_to(ROOT)): hashlib.sha256(path.read_bytes()).hexdigest() for path in sources + tests},
    'validation': tested.stdout.strip(),
}
(BUILD / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
print(json.dumps({k: manifest[k] for k in ('artifact', 'sha256', 'size', 'validation')}, indent=2))
