#!/usr/bin/env python3
"""Offline, deterministic insertion into the pinned installed launcher script."""
from pathlib import Path
import difflib
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT.parent / 'nativebridge_revision/out/service-v2.sh'
SOURCE_MANIFEST = ROOT.parent / 'nativebridge_revision/out/manifest.env'
EXPECTED_BASE_SHA256 = '53296adaeb1b725a9ef7265bf99db1b6ad56b0016cf1010a098d2e251fa3c455'
TARGET = ROOT / 'out/service-boot-entry.sh'
BEGIN = b'# BEGIN PENFIX_BOOT_ENTRY_V1\n'
END = b'# END PENFIX_BOOT_ENTRY_V1\n'
ANCHOR = b'done\n\nchild=\nrecovery=\nrecovery_start=\n'
BLOCK = rb'''# BEGIN PENFIX_BOOT_ENTRY_V1
# One normal Android service entry per launcher lifetime, after scope and flags.
# Close fd9 in the child; the launcher retains its existing exclusive lock.
_boot_entry_output=$(/system/bin/am start-service --user 0 -n com.oplus.ipemanager/.btadsorb.CoreService 9>&- </dev/null 2>&1)
_boot_entry_rc=$?
printf '%s\n' "$_boot_entry_output"
# Some command wrappers can print an Android error without a nonzero exit code.
case "$_boot_entry_output" in
    *Error:*|*Exception*) _boot_entry_android_error=1 ;;
    *) _boot_entry_android_error=0 ;;
esac
if [ "$_boot_entry_rc" -eq 0 ] && [ "$_boot_entry_android_error" -eq 0 ]; then
    printf '%s\n' 'BOOT_ENTRY started component=com.oplus.ipemanager/.btadsorb.CoreService rc=0'
else
    printf 'BOOT_ENTRY failure component=com.oplus.ipemanager/.btadsorb.CoreService rc=%s android_error=%s\n' "$_boot_entry_rc" "$_boot_entry_android_error"
fi
# END PENFIX_BOOT_ENTRY_V1

'''


def digest(data):
    return hashlib.sha256(data).hexdigest()


def read_baseline():
    data = SOURCE.read_bytes()
    assert digest(data) == EXPECTED_BASE_SHA256, 'Pinned installed service source differs'
    manifest = SOURCE_MANIFEST.read_bytes()
    match = re.search(rb"^NEW_SERVICE_SHA256='([0-9a-f]{64})'$", manifest, re.M)
    assert match and match.group(1).decode() == EXPECTED_BASE_SHA256, 'Source manifest differs'
    assert data.count(ANCHOR) == 1, 'Insertion anchor must be unique'
    assert BEGIN not in data and END not in data, 'Source already contains boot entry'
    return data, manifest


def patched(data):
    offset = data.index(ANCHOR) + len(b'done\n\n')
    return data[:offset] + BLOCK + data[offset:], offset


def build():
    data, source_manifest = read_baseline()
    output, offset = patched(data)
    assert output[:offset] + output[offset + len(BLOCK):] == data
    for folder in ('out', 'evidence'):
        (ROOT / folder).mkdir(exist_ok=True)
    TARGET.write_bytes(output)
    TARGET.chmod(0o755)
    env_data = ("BASE_SERVICE_SHA256='" + digest(data) + "'\n"
                + "NEW_SERVICE_SHA256='" + digest(output) + "'\n").encode('ascii')
    (ROOT / 'out/manifest.env').write_bytes(env_data)
    delta = ''.join(difflib.unified_diff(
        data.decode('utf-8').splitlines(True), output.decode('utf-8').splitlines(True),
        fromfile=str(SOURCE), tofile=str(TARGET), n=3))
    assert sum(line.startswith('@@ ') for line in delta.splitlines()) == 1
    assert all(not line.startswith('-') or line.startswith('---') for line in delta.splitlines())
    (ROOT / 'evidence/service.diff').write_text(delta)
    manifest = {
        'schema': 1,
        'offline': True,
        'source': {'path': str(SOURCE), 'sha256': digest(data), 'size': len(data)},
        'source_manifest': {'path': str(SOURCE_MANIFEST), 'sha256': digest(source_manifest)},
        'target': {'path': 'out/service-boot-entry.sh', 'sha256': digest(output), 'size': len(output)},
        'deployment_manifest': {'path': 'out/manifest.env', 'sha256': digest(env_data), 'size': len(env_data)},
        'insertion': {'byte_offset': offset, 'byte_count': len(BLOCK), 'sha256': digest(BLOCK),
                      'source_line_after': data[:offset].count(b'\n'), 'hunks': 1},
        'all_original_bytes_preserved_in_order': True,
        'normal_android_start_service_calls_added': 1,
        'launcher_lock_and_controller_payload_unchanged': True,
        'apk_rebuilt': False,
        'device_operations_performed': False,
    }
    (ROOT / 'build_manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
    (ROOT / 'SHA256SUMS.txt').write_text(digest(output) + '  out/service-boot-entry.sh\n'
                                      + digest(env_data) + '  out/manifest.env\n')
    print('BASE_SHA256=' + digest(data))
    print('TARGET_SHA256=' + digest(output))
    print('ONE INSERTION; ALL ORIGINAL PAYLOAD BYTES PRESERVED; NO APK BUILD')
    return manifest


if __name__ == '__main__':
    build()
