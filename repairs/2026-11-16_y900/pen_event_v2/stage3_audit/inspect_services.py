#!/usr/bin/env python3
"""Extract actual ROM service/user resolution code into offline audit evidence."""
from pathlib import Path
import hashlib
import importlib.util
import json
import re
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parent
TASK = ROOT.parent
HELPER = TASK / "pairing_revision/inspect_rom_registration.py"
JAR = TASK / "pairing_revision/evidence/a-runtime/services.jar"
EXPECTED = "6c651be76f8b734384142db4c8db0664e082ffff02e47aa741b0e9da19965d4e"
CLASSES = ["Lcom/android/server/am/ActivityManagerShellCommand;", "Lcom/android/server/am/ActiveServices;",
           "Lcom/android/server/am/UserController;", "Lcom/android/server/am/UserState;",
           "Lcom/android/server/pm/ComputerEngine;", "Lcom/android/server/pm/ResolveIntentHelper;",
           "Lcom/android/server/pm/UserManagerService;", "Lcom/android/server/pm/UserManagerService$UserData;",
           "Lcom/android/server/pm/UserManagerService$LocalService;",
           "Lcom/android/server/pm/UserManagerService$LifeCycle;"]


def main():
    sha = lambda data: hashlib.sha256(data).hexdigest()
    assert sha(JAR.read_bytes()) == EXPECTED
    spec = importlib.util.spec_from_file_location("offline_registration", HELPER)
    helper = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(helper)
    out = ROOT / "evidence"
    out.mkdir(exist_ok=True)
    rows = []
    with zipfile.ZipFile(JAR) as archive:
        for entry in archive.namelist():
            if not re.fullmatch(r"classes(?:[2-9]|[1-9][0-9]+)?\.dex", entry):
                continue
            original = archive.read(entry)
            copy, removed = helper.offline_copy(original)
            dest = out / entry
            dest.write_bytes(copy)
            subprocess.run(["java", "-cp", str(TASK / "toolchain/smali-libs/*"),
                            "org.jf.baksmali.Main", "disassemble", str(dest),
                            "--classes", ",".join(CLASSES), "-o", str(out / "services-smali")], check=True)
            rows.append({"entry": entry, "original_sha256": sha(original), "offline_sha256": sha(copy),
                         "hiddenapi_map_entries_omitted": removed})
    for descriptor in CLASSES:
        file = out / "services-smali" / (descriptor[1:-1] + ".smali")
        assert file.is_file(), "Requested ROM class missing: " + descriptor
    (out / "manifest.json").write_text(json.dumps({"jar_sha256": EXPECTED,
        "helper_sha256": sha(HELPER.read_bytes()), "classes": CLASSES, "dex_entries": rows}, indent=2) + "\n")
    print("EXTRACTED_ACTUAL_ROM", EXPECTED, "dex_entries=" + str(len(rows)))


if __name__ == "__main__":
    main()
