#!/usr/bin/env python3
"""Local build only; never downloads SDKs or invokes adb. Outputs stay in probes/."""
import argparse
from pathlib import Path
import shlex
import subprocess
import sys

ROOT = Path(__file__).resolve().parent


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--dry-run', action='store_true')
    p.add_argument('--android-jar', help='API 33+ android.jar (recommended API 37)')
    p.add_argument('--d8', help='Android build-tools d8 executable')
    p.add_argument('--ndk-clang', help='NDK aarch64-linux-android26-clang executable')
    p.add_argument('--only', choices=['java', 'native', 'all'], default='all')
    a = p.parse_args()
    commands = []
    if a.only in ('java', 'all'):
        if not a.dry_run and (not a.android_jar or not a.d8):
            p.error('Java build requires --android-jar and --d8; no device action is performed')
        commands += [
            ['javac', '-encoding', 'UTF-8', '-source', '8', '-target', '8', '-classpath',
             a.android_jar or '<android.jar>', '-d', str(ROOT / 'build/classes'),
             str(ROOT / 'src/PenEventProbe.java')],
            ['jar', 'cf', str(ROOT / 'build/event-probe.jar'), '-C', str(ROOT / 'build/classes'), '.'],
            [a.d8 or '<build-tools/d8>', '--min-api', '33', '--lib', a.android_jar or '<android.jar>',
             '--output', str(ROOT / 'build/dex'), str(ROOT / 'build/event-probe.jar')],
        ]
    if a.only in ('native', 'all'):
        if not a.dry_run and not a.ndk_clang:
            p.error('Native build requires --ndk-clang; no device action is performed')
        commands.append([a.ndk_clang or '<NDK/aarch64-linux-android26-clang>', '-std=c11',
                         '-Wall', '-Wextra', '-Werror', '-O2',
                         str(ROOT / 'src/property_wait.c'), '-o', str(ROOT / 'build/property-wait')])
    for cmd in commands:
        print(shlex.join(cmd))
    if a.only in ('java', 'all'):
        print(f'Local copy: {ROOT / "build/dex/classes.dex"} -> {ROOT / "build/event-probe.dex"}')
    if a.dry_run:
        print('DRY_RUN: no compiler, adb, directory creation or download was invoked.')
        return 0
    (ROOT / 'build/classes').mkdir(parents=True, exist_ok=True)
    (ROOT / 'build/dex').mkdir(parents=True, exist_ok=True)
    for cmd in commands:
        subprocess.run(cmd, check=True)
    if a.only in ('java', 'all'):
        (ROOT / 'build/event-probe.dex').write_bytes((ROOT / 'build/dex/classes.dex').read_bytes())
    return 0


if __name__ == '__main__':
    sys.exit(main())
