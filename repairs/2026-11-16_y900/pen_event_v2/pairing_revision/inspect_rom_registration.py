#!/usr/bin/env python3
"""Read local ROM jars; extract registration evidence without executing device code."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import struct
import subprocess
import zipfile
import zlib

TASK = Path(__file__).resolve().parent.parent
CLASSPATH = str(TASK / 'toolchain/smali-libs/*')
CLASSES = {
    'framework': ('Landroid/app/ContextImpl;', 'Landroid/app/ActivityThread;',
                  'Landroid/bluetooth/BluetoothAdapter;', 'Landroid/bluetooth/BluetoothAdapter$2;',
                  'Landroid/bluetooth/BluetoothFrameworkInitializer;'),
    'services': ('Lcom/android/server/am/BroadcastController;',
                 'Lcom/android/server/am/ActivityManagerService;'),
}
METHODS = {
    'framework': {'ContextImpl': ('registerReceiverInternal',),
                  'ActivityThread': ('systemMain', 'attach', 'initializeMainlineModules'),
                  'BluetoothAdapter': ('createAdapter',), 'BluetoothAdapter$2': ('apply',)},
    'services': {'BroadcastController': ('registerReceiverWithFeatureTraced',),
                 'ActivityManagerService': ('getRecordForAppLOSP',)},
}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def offline_copy(data):
    # dexlib2 2.5.2 cannot parse ROM SDK37 hidden-API flags. Omit only their
    # map entry in a scratch copy; all instruction/field/method bytes stay intact.
    copy = bytearray(data)
    offset = struct.unpack_from('<I', copy, 0x34)[0]
    count = struct.unpack_from('<I', copy, offset)[0]
    entries = [bytes(copy[offset + 4 + 12*i:offset + 16 + 12*i]) for i in range(count)]
    kept = [entry for entry in entries if struct.unpack_from('<H', entry)[0] != 0xf000]
    if count != len(kept):
        struct.pack_into('<I', copy, offset, len(kept))
        copy[offset+4:offset+4+12*count] = b''.join(kept) + bytes(12*(count-len(kept)))
        copy[12:32] = hashlib.sha1(copy[32:]).digest()
        struct.pack_into('<I', copy, 8, zlib.adler32(copy[12:]) & 0xffffffff)
        assert copy[32:offset] == data[32:offset]
        assert copy[offset+4+12*count:] == data[offset+4+12*count:]
    return bytes(copy), count - len(kept)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--framework', type=Path, required=True)
    parser.add_argument('--services', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    manifest = []
    extracts = []
    for family in ('framework', 'services'):
        jar = getattr(args, family)
        with zipfile.ZipFile(jar) as archive:
            for entry in archive.namelist():
                if not re.fullmatch(r'classes(?:[2-9]|[1-9][0-9]+)?\.dex', entry):
                    continue
                original = archive.read(entry)
                copy, removed = offline_copy(original)
                dest = args.output / (family + '-' + entry)
                dest.write_bytes(copy)
                smali = args.output / (family + '-smali')
                subprocess.run(['/usr/bin/java', '-cp', CLASSPATH, 'org.jf.baksmali.Main',
                                'disassemble', str(dest), '--classes', ','.join(CLASSES[family]),
                                '-o', str(smali)], check=True)
                manifest.append({'jar': str(jar.resolve()), 'jar_sha256': digest(jar.read_bytes()),
                                 'entry': entry, 'original_dex_sha256': digest(original),
                                 'offline_copy_sha256': digest(copy), 'hiddenapi_map_entries_omitted': removed})
        for file in sorted(smali.rglob('*.smali')):
            names = METHODS[family].get(file.stem, ())
            for match in re.finditer(r'^\.method .*?^\.end method$', file.read_text(), re.M | re.S):
                header = match.group().splitlines()[0]
                if any(re.search(r'\b' + re.escape(name) + r'\(', header) for name in names):
                    extracts.extend((f'# {family}: {file.relative_to(smali)}', match.group(), ''))
    (args.output/'extraction-manifest.json').write_text(json.dumps(manifest, indent=2)+'\n')
    (args.output/'selected-methods.smali.txt').write_text('\n'.join(extracts))
    print(json.dumps({'jars': len({x['jar'] for x in manifest}), 'dex_entries': len(manifest),
                      'selected_methods_file': str((args.output/'selected-methods.smali.txt').resolve())}))


if __name__ == '__main__':
    main()
