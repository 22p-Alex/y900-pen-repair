#!/usr/bin/env python3
"""Verify actual live inputs and prepare only the reviewed diagnostic installation unit."""
from pathlib import Path
import argparse
import difflib
import hashlib
import json
import shutil
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parent
TASK = ROOT.parent
LIVE = ROOT / "evidence/live"
OUT = ROOT / "out"
BASE_APK = "ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29"
NEW_APK = "e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225"
BASE_SERVICE = "6527f1bb83076b1c778ab50a099d2e2d4804d246561e0d7c54716fed0e12db56"
NEW_SERVICE = "f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c"
SOURCE_SHA = "7d5be30a8834eb1f7bf4c23a961d5d5bae3df697122aa4c04291a18c8e95613e"
CERT = "511b38cc968391781d572cacf9ce81cc2bac28e24eef19d96dee08febf34eab4"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def require_hash(path, expected):
    assert sha(path.read_bytes()) == expected, f"Input hash differs: {path}"


def main():
    arguments = argparse.ArgumentParser()
    arguments.add_argument("--for-delivery", action="store_true",
                           help="Require build/config inputs to match committed HEAD")
    options = arguments.parse_args()
    source = TASK / "nativebridge_revision/src/local/penfix/compat/NativeBridgeV2.java"
    workspace = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], cwd=ROOT, text=True).strip())
    commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    committed = True
    for path in (source, ROOT / "prepare.py", ROOT / "device-stage2.sh"):
        result = subprocess.run(["git", "show", "HEAD:" + str(path.relative_to(workspace))],
                                cwd=workspace, capture_output=True)
        committed = committed and result.returncode == 0 and result.stdout == path.read_bytes()
    if options.for_delivery and not committed:
        raise RuntimeError("Delivery requires committed source and config inputs")
    OUT.mkdir(exist_ok=True)
    evidence = ROOT / "evidence"
    candidate = TASK / "nativebridge_revision/out/local.penfix.compat-v2.apk"
    for path, expected in [(LIVE / "adapter.apk", BASE_APK), (LIVE / "installed.apk", BASE_APK),
                           (LIVE / "service.sh", BASE_SERVICE), (candidate, NEW_APK), (source, SOURCE_SHA)]:
        require_hash(path, expected)
    with zipfile.ZipFile(LIVE / "adapter.apk") as old, zipfile.ZipFile(candidate) as new:
        assert len(old.namelist()) == len(set(old.namelist())), "Duplicate baseline ZIP entry"
        assert len(new.namelist()) == len(set(new.namelist())), "Duplicate candidate ZIP entry"
        assert set(old.namelist()) == set(new.namelist()), "ZIP entry set changed"
        rows = [{"entry": name, "before_sha256": sha(old.read(name)),
                 "after_sha256": sha(new.read(name)), "identical": old.read(name) == new.read(name)}
                for name in old.namelist()]
        assert [row["entry"] for row in rows if not row["identical"]] == ["classes2.dex"]
        (evidence / "apk-entry-diff.json").write_text(json.dumps({
            "baseline_sha256": BASE_APK, "candidate_sha256": NEW_APK,
            "basis": "uncompressed ZIP payload bytes; APK signing block changes separately",
            "only_changed": ["classes2.dex"], "entries": rows}, indent=2) + "\n")
    for name, apk in [("baseline", LIVE / "adapter.apk"), ("candidate", candidate)]:
        result = subprocess.run(["java", "-jar", str(TASK / "toolchain/apksigner-35.jar"),
                                 "verify", "--verbose", "--print-certs", "--min-sdk-version", "37", str(apk)],
                                check=True, capture_output=True, text=True).stdout
        assert "Verified using v2 scheme (APK Signature Scheme v2): true" in result
        assert "Number of signers: 1" in result
        assert "Signer #1 certificate SHA-256 digest: " + CERT in result
        (evidence / (name + "-signature.txt")).write_text(result)
    original = (LIVE / "service.sh").read_bytes()
    before = ("_expected='" + BASE_APK + "'").encode()
    after = ("_expected='" + NEW_APK + "'").encode()
    assert original.count(before) == 1
    updated = original.replace(before, after)
    assert sha(updated) == NEW_SERVICE
    (OUT / "service-reviewed.sh").write_bytes(updated)
    (evidence / "service-hash-only.diff").write_text("".join(difflib.unified_diff(
        original.decode().splitlines(True), updated.decode().splitlines(True),
        fromfile="live/service.sh", tofile="candidate/service-reviewed.sh")))
    shutil.copyfile(candidate, OUT / "adapter.apk")
    shutil.copyfile(ROOT / "device-stage2.sh", OUT / "device-stage2.sh")
    # Source, constants and transformation define the config; out/ is reproducible delivery data.
    manifest = {"schema": 1, "device_written": False, "baseline_apk_sha256": BASE_APK,
                "baseline_service_sha256": BASE_SERVICE, "certificate_sha256": CERT,
                "source_sha256": SOURCE_SHA, "delivery_commit": commit, "inputs_match_commit": committed,
                "artifacts": {name: sha((OUT / name).read_bytes())
                              for name in ("adapter.apk", "service-reviewed.sh", "device-stage2.sh")}}
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()
