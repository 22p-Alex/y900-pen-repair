#!/usr/bin/env python3
"""Small offline checks. Execute the new block with a mock am, never the launcher."""
from pathlib import Path
import errno
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from datetime import datetime
from zoneinfo import ZoneInfo
import build_patch as patch

ROOT = Path(__file__).resolve().parent
EVIDENCE = ROOT / 'evidence'
WORK = ROOT / '.checks'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def main():
    EVIDENCE.mkdir(exist_ok=True)
    WORK.mkdir(exist_ok=True)
    outputs = []
    snapshots = []
    for number in (1, 2):
        result = subprocess.run([sys.executable, str(ROOT / 'build_patch.py')], cwd=ROOT,
                                capture_output=True, text=True)
        assert result.returncode == 0, result.stdout + result.stderr
        outputs.append('BUILD ' + str(number) + '\n' + result.stdout + result.stderr)
        snapshots.append({name: sha((ROOT / name).read_bytes()) for name in
                          ('out/service-boot-entry.sh', 'out/manifest.env', 'build_manifest.json', 'SHA256SUMS.txt', 'evidence/service.diff')})
    assert snapshots[0] == snapshots[1], 'Consecutive patch outputs differ'
    (EVIDENCE / 'reproducibility-output.txt').write_text('\n'.join(outputs))
    (EVIDENCE / 'reproducibility.json').write_text(json.dumps({
        'identical': True, 'builds': snapshots,
        'condition': 'same pinned baseline and build_patch.py; no APK rebuilt'}, indent=2) + '\n')

    baseline, _ = patch.read_baseline()
    target = patch.TARGET.read_bytes()
    expected, offset = patch.patched(baseline)
    assert target == expected
    assert target.count(patch.BEGIN) == target.count(patch.END) == 1
    assert target[:offset] + target[offset + len(patch.BLOCK):] == baseline
    printf_lines = [line for line in patch.BLOCK.splitlines() if b'printf ' in line]
    assert len(printf_lines) == 3
    for line in printf_lines:
        fmt = line.split(b"'", 2)[1]
        assert fmt.endswith(b'\\n') and fmt.count(b'\\') == 1, 'printf must have exactly one newline escape'
    env_values = dict(re.findall(rb"^([A-Z_0-9]+)='([0-9a-f]{64})'$", (ROOT / 'out/manifest.env').read_bytes(), re.M))
    assert env_values == {b'BASE_SERVICE_SHA256': sha(baseline).encode(), b'NEW_SERVICE_SHA256': sha(target).encode()}
    assert patch.BLOCK.count(b'/system/bin/am start-service') == 1
    command = next(line for line in patch.BLOCK.splitlines() if b'/system/bin/am start-service' in line)
    assert b'9>&- </dev/null 2>&1' in command
    assert b'/system/bin/am start-service --user 0 -n com.oplus.ipemanager/.btadsorb.CoreService' in command
    assert target.index(b'vector modules enable local.penfix.compat') < offset
    assert target.index(b'vector scope set local.penfix.compat') < offset
    assert target.index(b"for _entry in ") < offset
    assert target.index(b'child=\n') == offset + len(patch.BLOCK)
    assert target.index(b'while [ -d "$MODDIR" ]') > offset + len(patch.BLOCK)
    assert baseline.count(b'exec 9>"$MODDIR/launcher.lock"') == target.count(b'exec 9>"$MODDIR/launcher.lock"') == 1
    assert baseline.count(b'busybox flock -n 9') == target.count(b'busybox flock -n 9') == 1
    for line in patch.BLOCK.decode().splitlines():
        if not line.strip().startswith('#'):
            assert not re.search(r'\b(hash|kill|sleep|while|until|nohup|connectGatt|daemon|ticker)\b', line), line
    assert not re.search(rb'\bhash\s*\(\)', target), 'Avoid Android hash alias function collision'
    assert b'$(hash ' not in target
    assert b'2>/dev/null' not in patch.BLOCK
    assert b' &\n' not in patch.BLOCK

    mock = WORK / 'mock-am.py'
    mock.write_text('''#!/usr/bin/python3
import errno,json,os,sys
try:
 os.fstat(9);fd9_closed=False
except OSError as e:
 fd9_closed=e.errno==errno.EBADF
record={'argv':sys.argv[1:],'fd9_closed':fd9_closed,'stdin_is_dev_null':os.fstat(0).st_rdev==os.stat('/dev/null').st_rdev and os.fstat(0).st_mode==os.stat('/dev/null').st_mode,'stdin_eof':os.read(0,1)==b''}
with open(os.environ['BOOT_ENTRY_MOCK_RECORD'],'a') as out:out.write(json.dumps(record)+'\\n')
case=os.environ['BOOT_ENTRY_MOCK_CASE']
if case=='success':print('Starting service: Intent { cmp=com.oplus.ipemanager/.btadsorb.CoreService }')
elif case=='nonzero':print('mock stdout preserved');print('mock stderr preserved',file=sys.stderr);sys.exit(17)
elif case=='android_error_zero':print('Error: Not found; no service started.')
elif case=='exception_zero':print('java.lang.SecurityException: Permission denied',file=sys.stderr)
else:raise AssertionError(case)
''')
    mock.chmod(0o755)
    shells = ['/bin/bash', '/bin/dash', '/bin/ksh']
    # Only select mksh if actually installed; ksh93 is reported under its real name.
    mksh = shutil.which('mksh')
    if mksh and mksh not in shells:
        shells.append(mksh)
    syntax = []
    execution = []
    for shell in shells:
        if not Path(shell).is_file():
            continue
        check = subprocess.run([shell, '-n', str(patch.TARGET)], capture_output=True, text=True)
        assert check.returncode == 0, shell + ': ' + check.stdout + check.stderr
        version = subprocess.run([shell, '-c', 'printf "%s\\n" "${KSH_VERSION:-${BASH_VERSION:-POSIX dash}}"'],
                                 capture_output=True, text=True)
        syntax.append({'shell': shell, 'reported_version': version.stdout.strip(), 'exit': check.returncode,
                       'output': check.stdout + check.stderr})
        for case in ('success', 'nonzero', 'android_error_zero', 'exception_zero'):
            record = WORK / (Path(shell).name + '-' + case + '.jsonl')
            record.unlink(missing_ok=True)
            # Replace just the executable path, leaving args/redirections/decisions unchanged.
            block = patch.BLOCK.decode().replace('/system/bin/am', '"' + str(mock) + '"')
            program = ('if [ -n "${BASH_VERSION:-}" ]; then shopt -s expand_aliases; fi\n'
                       "alias hash='alias -t'\n"
                       'exec 9>"$BOOT_ENTRY_MOCK_LOCK"\n'
                       'printf "parent-before\\n" >&9\n' + block +
                       'printf "parent-after\\n" >&9\n'
                       'printf "%s\\n" "CONTROLLER_PATH_REACHED"\n')
            path = WORK / (Path(shell).name + '-' + case + '.sh')
            path.write_text(program)
            env = os.environ.copy()
            env.update(BOOT_ENTRY_MOCK_CASE=case, BOOT_ENTRY_MOCK_RECORD=str(record),
                       BOOT_ENTRY_MOCK_LOCK=str(WORK / (Path(shell).name + '-' + case + '.lock')))
            run = subprocess.run([shell, str(path)], env=env, capture_output=True, text=True)
            assert run.returncode == 0, run.stdout + run.stderr
            calls = [json.loads(line) for line in record.read_text().splitlines()]
            assert len(calls) == 1, 'Exactly one mock Android entry per block execution'
            assert calls[0]['argv'] == ['start-service', '--user', '0', '-n', 'com.oplus.ipemanager/.btadsorb.CoreService']
            assert calls[0]['fd9_closed'] and calls[0]['stdin_is_dev_null'] and calls[0]['stdin_eof'], calls
            lock = Path(env['BOOT_ENTRY_MOCK_LOCK']).read_text()
            assert lock == 'parent-before\nparent-after\n', 'Parent fd9 must stay open'
            lines = run.stdout.splitlines()
            expected_rc = 17 if case == 'nonzero' else 0
            expected_error = 1 if case in ('android_error_zero', 'exception_zero') else 0
            expected_boot_line = ('BOOT_ENTRY started component=com.oplus.ipemanager/.btadsorb.CoreService rc=0'
                                  if case == 'success' else
                                  'BOOT_ENTRY failure component=com.oplus.ipemanager/.btadsorb.CoreService rc=' + str(expected_rc)
                                  + ' android_error=' + str(expected_error))
            assert lines[-2:] == [expected_boot_line, 'CONTROLLER_PATH_REACHED'], 'BOOT_ENTRY must be its own complete stdout line'
            assert run.stdout.endswith('\n') and '\\n' not in run.stdout, 'No literal backslash-n output'
            assert len(lines) == (4 if case == 'nonzero' else 3), 'Raw command output and BOOT_ENTRY must remain separate lines'
            if case == 'success':
                assert lines[0] == 'Starting service: Intent { cmp=com.oplus.ipemanager/.btadsorb.CoreService }'
            if case == 'nonzero':
                assert set(lines[:2]) == {'mock stdout preserved', 'mock stderr preserved'}
            if case == 'android_error_zero':
                assert lines[0] == 'Error: Not found; no service started.'
            if case == 'exception_zero':
                assert lines[0] == 'java.lang.SecurityException: Permission denied'
            if case == 'nonzero':
                assert 'rc=17' in run.stdout and 'mock stdout preserved' in run.stdout and 'mock stderr preserved' in run.stdout
            if case == 'android_error_zero':
                assert 'rc=0 android_error=1' in run.stdout and 'Error: Not found' in run.stdout
            if case == 'exception_zero':
                assert 'rc=0 android_error=1' in run.stdout and 'SecurityException' in run.stdout
            loaded = subprocess.run([shell, '-c', '. "$1"; printf "%s\\n%s\\n" "$BASE_SERVICE_SHA256" "$NEW_SERVICE_SHA256"',
                                     'manifest-check', str(ROOT / 'out/manifest.env')], capture_output=True, text=True)
            assert loaded.returncode == 0 and loaded.stdout.splitlines() == [sha(baseline), sha(target)], 'Manifest must load as shell variables'
            execution.append({'shell': shell, 'case': case, 'exit': run.returncode, 'calls': calls,
                              'parent_fd9_preserved': True, 'stdout_line_boundaries_verified': True, 'manifest_shell_load_verified': True, 'output': run.stdout + run.stderr})

    report = {
        'recorded_at': datetime.now(ZoneInfo('Asia/Shanghai')).isoformat(timespec='seconds'),
        'base_sha256': sha(baseline), 'target_sha256': sha(target),
        'structure': {'one_insertion': True, 'all_original_payload_bytes_identical': True,
                      'after_vector_scope_and_all_flags': True, 'before_controller_loop': True,
                      'existing_flock_unchanged': True, 'one_call': True, 'child_fd9_closed': True,
                      'stdin_dev_null': True, 'no_hash_alias_function': True,
                      'errors_not_suppressed': True, 'printf_single_newline_escape': True, 'deployment_manifest_matches_artifacts': True, 'no_added_retry_timer_daemon': True},
        'syntax': syntax, 'mock_execution': execution,
        'android_mksh_binary_available': bool(mksh),
        'android_mksh_executed': False,
        'limitation': 'Local shell/mock evidence only. Android mksh is unavailable here; ksh93 is not mksh. The inserted block uses POSIX syntax and avoids the known hash alias collision. No device commands executed.',
        'full_launcher_executed': False, 'apk_rebuilt': False, 'device_operations_performed': False,
        'pass': True,
    }
    (EVIDENCE / 'verification.json').write_text(json.dumps(report, indent=2) + '\n')
    print('PASS: one insertion, original bytes preserved, order/lock/redirections validated')
    print('PASS: syntax on ' + ', '.join(row['shell'] for row in syntax))
    print('PASS: ' + str(len(execution)) + ' mock cases; one call, fd9 closed in child/open in parent, failure visible')
    print('PASS: stdout line boundaries for started/failure; manifest shell loads match base/target hashes')
    print('PASS: two builds have identical output/diff/manifest/checksum hashes')
    print('LIMIT: no local mksh; ksh93 results are not Android mksh runtime evidence')


if __name__ == '__main__':
    main()
