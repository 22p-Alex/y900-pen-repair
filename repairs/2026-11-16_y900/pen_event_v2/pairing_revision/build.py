#!/usr/bin/env python3
"""Patch only two methods of the pinned current controller; preserve other classes."""
import hashlib
import difflib
import json
from pathlib import Path
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent
TASK = ROOT.parent
WORKSPACE = TASK.parents[2]
TOOLS = TASK / "toolchain"
BASE = WORKSPACE / "diagnostics/2026-11-14_y900/pen_reboot_38919/before/pen_controller/controller.dex"
EXPECTED = "071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d"
BUILD = ROOT / "build"
OUT = ROOT / "out"
EVIDENCE = ROOT / "evidence"
ALLOWED = {".method private run(I)V", ".method synthetic lambda$run$8$penfix-ControllerDaemon(Lpenfix/core/FactoryChargeEvent;)V"}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run(*args):
    result = subprocess.run([str(x) for x in args], capture_output=True, text=True)
    if result.returncode:
        raise RuntimeError(result.stdout + result.stderr)
    return result.stdout


def disassemble(dex, dest):
    return run("/usr/bin/java", "-cp", str(TOOLS / "smali-libs/*"), "org.jf.baksmali.Main",
               "disassemble", dex, "-o", dest)


def replace_once(text, old, new):
    assert text.count(old) == 1, old
    return text.replace(old, new)


def methods(text):
    return {m.group(0).splitlines()[0]: m.group(0) for m in
            re.finditer(r"^\.method .*?^\.end method$", text, re.MULTILINE | re.DOTALL)}


def preservation(before, after, allow_changes):
    originals = {p.relative_to(before): p for p in before.rglob("*.smali")}
    additions = set(p.relative_to(after) for p in after.rglob("*.smali")) - set(originals)
    assert all(str(p).startswith("penfix/pairing/Pairing") for p in additions), additions
    differences = []
    for name, original in originals.items():
        old, new = original.read_text(), (after / name).read_text()
        if old == new:
            continue
        assert allow_changes and str(name) == "penfix/ControllerDaemon.smali", name
        a, b = methods(old), methods(new)
        assert set(a) == set(b), name
        changed = {signature for signature in a if a[signature] != b[signature]}
        assert changed == ALLOWED, changed
        # Also prove original class fields, annotations and non-method content unchanged.
        for signature in ALLOWED:
            old = old.replace(a[signature], signature)
            new = new.replace(b[signature], signature)
        assert old == new, "class metadata changed"
        differences.extend(sorted(changed))
    return {"original_classes": len(originals), "unchanged_original_classes": len(originals) - bool(differences),
            "changed_original_methods": differences, "added_classes": [str(p) for p in sorted(additions)]}


def main():
    assert sha(BASE) == EXPECTED, "Current controller baseline differs"
    for path in (BUILD, OUT, EVIDENCE):
        path.mkdir(exist_ok=True)
    original, merged, extra, rebuilt = [BUILD / x for x in ("original", "merged", "extra", "rebuilt")]
    for path in (original, merged, extra, rebuilt, BUILD / "classes", BUILD / "dex"):
        shutil.rmtree(path, ignore_errors=True)
    disassemble(BASE, original)
    # A round-trip reference is rebuilt using the identical tools as the actual patch.
    run("/usr/bin/java", "-cp", str(TOOLS / "smali-libs/*"), "org.jf.smali.Main", "assemble",
        original, "-o", BUILD / "roundtrip.dex")
    reference = BUILD / "reference"
    shutil.rmtree(reference, ignore_errors=True)
    disassemble(BUILD / "roundtrip.dex", reference)
    reference_proof = preservation(original, reference, False)
    shutil.copytree(original, merged)

    controller = merged / "penfix/ControllerDaemon.smali"
    text = controller.read_text()
    startup = """    iget-object v12, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;
    iget-object v13, v12, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;
    iget-object v12, v12, Lpenfix/RomBluetooth;->context:Landroid/content/Context;
    iget-object v14, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;
    iget-object v15, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;
    iget-boolean v15, v15, Lpenfix/core/Controller;->active:Z
    # Range v12..v16 is scratch here; v0..v11 retain original live strings and parameters.
    move-object/from16 v16, v1
    invoke-static/range {v12 .. v16}, Lpenfix/pairing/PairingCoordinator;->start(Landroid/content/Context;Landroid/bluetooth/BluetoothAdapter;Ljava/nio/file/Path;ZLjava/lang/Object;)V

"""
    marker = "    .line 294\n    iget-object v12, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;"
    text = replace_once(text, marker, startup + marker)
    marker = "    iget-object v13, v2, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;\n"
    text = replace_once(text, marker, marker + "\n    invoke-static {v13}, Lpenfix/pairing/PairingCoordinator;->observe(Ljava/lang/Object;)V\n")
    marker = "    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->checkpointIdentity()V\n"
    assert text.count(marker) == 2
    text = text.replace(marker, "    invoke-static {}, Lpenfix/pairing/PairingCoordinator;->stop()V\n\n" + marker)
    signature = ".method synthetic lambda$run$8$penfix-ControllerDaemon(Lpenfix/core/FactoryChargeEvent;)V"
    old = methods(text)[signature]
    insertion = """    if-eqz p1, :pair_no_identity
    iget-object v0, p1, Lpenfix/core/FactoryChargeEvent;->mac:Ljava/lang/String;
    invoke-static {v0}, Lpenfix/pairing/PairingCoordinator;->identity(Ljava/lang/String;)V
    :pair_no_identity

"""
    new = replace_once(old, "    .line 313\n", insertion + "    .line 313\n")
    controller.write_text(text.replace(old, new))
    diff = "".join(difflib.unified_diff(
        (original / "penfix/ControllerDaemon.smali").read_text().splitlines(keepends=True),
        controller.read_text().splitlines(keepends=True),
        fromfile="baseline/ControllerDaemon.smali", tofile="candidate/ControllerDaemon.smali"))
    (EVIDENCE / "controller-injection.diff").write_text(diff)

    classes, dex = BUILD / "classes", BUILD / "dex"
    classes.mkdir(); dex.mkdir()
    sources = sorted((ROOT / "src").rglob("*.java"))
    assert len(sources) == 2
    run("/usr/bin/javac", "-encoding", "UTF-8", "--release", "11", "-cp", TOOLS / "android-35.jar",
        "-d", classes, *sources)
    bytecode = sorted(classes.rglob("*.class"))
    assert all(str(p.relative_to(classes)).startswith("penfix/pairing/Pairing") for p in bytecode)
    run("/usr/bin/java", "-cp", TOOLS / "d8-35.jar", "com.android.tools.r8.D8", "--min-api", "28",
        "--lib", TOOLS / "android-35.jar", "--output", dex, *bytecode)
    disassemble(dex / "classes.dex", extra)
    for path in extra.rglob("*.smali"):
        target = merged / path.relative_to(extra)
        assert not target.exists(), "cannot replace original class"
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, target)
    run("/usr/bin/java", "-cp", str(TOOLS / "smali-libs/*"), "org.jf.smali.Main", "assemble",
        merged, "-o", OUT / "controller.dex")
    disassemble(OUT / "controller.dex", rebuilt)
    proof = preservation(reference, rebuilt, True)
    forbidden = ("->registerReceiver(", "->createBond(", "->removeBond(", "->connectGatt(", "->cancelBondProcess(", "->enable(")
    new_text = "\n".join(p.read_text() for p in extra.rglob("*.smali"))
    assert not any(token in new_text for token in forbidden), "unallowed Bluetooth mutation API"
    manifest = {"baseline_sha256": EXPECTED, "output_sha256": sha(OUT / "controller.dex"),
                "source_sha256": {str(p.relative_to(ROOT)): sha(p) for p in sources},
                "roundtrip": reference_proof, "preservation": proof,
                "forbidden_api_calls": [], "device_deployed": False,
                "bluetooth_broadcast_subscription": "not_used",
                "event_ingress": ["physical_read_edges", "coil_identity_callbacks", "finite_round_checkpoints"]}
    (EVIDENCE / "build-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()
