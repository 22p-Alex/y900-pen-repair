#!/usr/bin/env python3
"""Remove only the reviewed boot-entry block from a pinned live text baseline."""
import argparse
import difflib
import hashlib
import json
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent
BASE = "f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c"
NEW = "26d2e794f6318b5ee8014a99ffbfcdf4cd48ca302ff955d2fa625d0ed732acc5"
APK = "e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225"
OLD_APK = "ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29"
PRE_ENTRY = "53296adaeb1b725a9ef7265bf99db1b6ad56b0016cf1010a098d2e251fa3c455"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--for-delivery", action="store_true")
    args = parser.parse_args()
    original = (ROOT / "baseline/service.sh").read_bytes()
    assert sha(original) == BASE, "Live baseline hash mismatch"
    begin = b"# BEGIN PENFIX_BOOT_ENTRY_V1\n"
    end = b"# END PENFIX_BOOT_ENTRY_V1\n\n"
    assert original.count(begin) == original.count(end) == 1
    first = original.index(begin)
    last = original.index(end, first) + len(end)
    removed = original[first:last]
    target = original[:first] + original[last:]
    assert sha(target) == NEW
    assert target[:first] + removed + target[first:] == original
    assert b"BOOT_ENTRY" not in target and b"_boot_entry" not in target
    assert b"/system/bin/am start-service" not in target
    apk_row = ("_expected='" + APK + "'").encode()
    assert target.count(apk_row) == 1
    # Reconstruct the exact historical pre-entry baseline using its pinned hash.
    historical = target.replace(apk_row, ("_expected='" + OLD_APK + "'").encode())
    assert sha(historical) == PRE_ENTRY
    out = ROOT / "out"
    out.mkdir(exist_ok=True)
    (ROOT / "evidence").mkdir(exist_ok=True)
    (out / "service-reviewed.sh").write_bytes(target)
    (out / "service-reviewed.sh").chmod(0o755)
    shutil.copyfile(ROOT / "device-entry-removal.sh", out / "device-entry-removal.sh")
    delta = "".join(difflib.unified_diff(original.decode().splitlines(True),
        target.decode().splitlines(True), fromfile="live/service.sh", tofile="candidate/service.sh"))
    assert sum(line.startswith("@@ ") for line in delta.splitlines()) == 1
    assert not any(line.startswith("+") and not line.startswith("+++") for line in delta.splitlines())
    (ROOT / "evidence/service.diff").write_text(delta)
    workspace = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], cwd=ROOT, text=True).strip())
    commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    sources = [ROOT / name for name in ("prepare.py", "device-entry-removal.sh", "baseline/service.sh")]
    matching = True
    for path in sources:
        stored = subprocess.run(["git", "show", "HEAD:" + str(path.relative_to(workspace))],
            cwd=workspace, capture_output=True)
        matching = matching and stored.returncode == 0 and stored.stdout == path.read_bytes()
    if args.for_delivery and not matching:
        raise RuntimeError("Delivery requires committed source and configuration")
    for path in (ROOT / "baseline/service.sh", out / "service-reviewed.sh", ROOT / "device-entry-removal.sh"):
        subprocess.run(["/bin/sh", "-n", str(path)], check=True)
    manifest = {"schema": 1, "delivery_commit": commit, "inputs_match_commit": matching,
        "baseline_sha256": BASE, "candidate_sha256": NEW, "apk_sha256_unchanged": APK,
        "baseline_size": len(original), "candidate_size": len(target),
        "removed": {"offset": first, "bytes": len(removed), "sha256": sha(removed), "hunks": 1},
        "remaining_bytes_identical": True, "historical_pre_entry_sha256": sha(historical),
        "historical_equivalence": "pre-entry service plus only the stage-2 APK hash substitution",
        "device_written": False,
        "artifacts": {name: sha((out / name).read_bytes())
            for name in ("service-reviewed.sh", "device-entry-removal.sh")},
        "source_sha256": {str(path.relative_to(ROOT)): sha(path.read_bytes()) for path in sources}}
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()
