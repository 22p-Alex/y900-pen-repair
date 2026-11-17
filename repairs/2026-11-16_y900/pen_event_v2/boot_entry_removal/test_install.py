#!/usr/bin/env python3
"""Exercise replacement and rollback failure boundaries in disposable host files."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent
RESULTS = []
MOCK = r'''
import fcntl, hashlib, os, pathlib, sys
r=pathlib.Path(os.environ['PEN_ENTRY_TEST_ROOT']); name=pathlib.Path(sys.argv[0]).name; args=sys.argv[1:]
payloads={'adapter.apk':'e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225',
 'controller.dex':'1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e',
 'boot-events.dex':'890d5ef8fd1ca72a21a6dadb37084c20e8ad0b640bc67cc43f8b8c4f4ee627e6'}
def sha(p):
 p=pathlib.Path(p); data=p.read_bytes()
 if p.name in payloads and data==('fixture:'+p.name).encode(): return payloads[p.name]
 return hashlib.sha256(data).hexdigest()
if name=='sha256sum':
 if args[0]=='-c':
  for line in pathlib.Path(args[1]).read_text().splitlines():
   digest,path=line.split(None,1)
   if sha(path.lstrip('*'))!=digest: sys.exit(1)
 else:
  for p in args: print(sha(p)+'  '+p)
elif name=='id': print(0)
elif name=='getprop': print('sun' if args[-1]=='ro.board.platform' else 37)
elif name=='stat':
 s=os.stat(args[-1]); print(f'{s.st_mode & 0o777:o}:{s.st_uid}:{s.st_gid}')
elif name=='busybox':
 try: fcntl.flock(int(args[-1]),fcntl.LOCK_EX|fcntl.LOCK_NB)
 except BlockingIOError: sys.exit(1)
elif name=='restorecon':
 if (r/'fail-context').exists() and (r/'fail-context').read_text() in args[-1]: sys.exit(1)
elif name=='mv':
 source,target=map(pathlib.Path,args[-2:])
 if target.name=='service.sh' and (r/'fail-rename').exists(): sys.exit(1)
 os.replace(source,target)
else: raise AssertionError(name)
'''


class InstallationTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="pen-entry-test-", dir="/private/tmp")
        self.r = Path(self.temp.name)
        self.module = self.r / "data/adb/modules/pen_controller"
        self.stage = self.r / "data/local/tmp/pen-boot-entry-removal-26d2e794f6318b5e"
        self.backup = self.r / "data/local/tmp/pen-boot-entry-removal-backup-26d2e794f6318b5e"
        for path in (self.module, self.stage, self.r / "bin"):
            path.mkdir(parents=True)
        shutil.copyfile(ROOT / "baseline/service.sh", self.module / "service.sh")
        (self.module / "service.sh").chmod(0o755)
        shutil.copyfile(ROOT / "out/service-reviewed.sh", self.stage / "service-reviewed.sh")
        self.original = (self.module / "service.sh").read_bytes()
        for name in ("adapter.apk", "controller.dex", "boot-events.dex"):
            (self.module / name).write_bytes(("fixture:" + name).encode())
        self.sentinels = {name: (self.module / name).read_bytes() for name in ("adapter.apk", "controller.dex", "boot-events.dex")}
        (self.r / "boot_id").write_text("fixture-boot\n")
        mock = self.r / "bin/mock.py"
        mock.write_text("#!" + sys.executable + "\n" + MOCK)
        mock.chmod(0o755)
        for name in ("sha256sum", "id", "getprop", "stat", "busybox", "restorecon", "mv"):
            (self.r / "bin" / name).symlink_to(mock)
        source = (ROOT / "device-entry-removal.sh").read_text()
        source = source.replace("export PATH=/system/bin:/system/xbin:/vendor/bin:/product/bin:/data/adb/ksu/bin",
            "export PATH=" + str(self.r / "bin") + ":/usr/bin:/bin")
        source = source.replace("/data/adb/ksu/bin/busybox", str(self.r / "bin/busybox"))
        source = source.replace("/proc/sys/kernel/random/boot_id", str(self.r / "boot_id"))
        # Only paths change; policy, constants, traps and replacement order are the device script.
        source = source.replace("/data/", str(self.r) + "/data/")
        self.script = self.stage / "device-entry-removal.sh"
        self.script.write_text(source)
        self.env = dict(os.environ, PEN_ENTRY_TEST_ROOT=str(self.r))
        self.outputs = []

    def tearDown(self):
        for name, data in self.sentinels.items():
            self.assertEqual((self.module / name).read_bytes(), data)
        self.assertFalse(list(self.module.glob("*.tmp")))
        RESULTS.append({"test": self.id().split(".")[-1], "outputs": self.outputs})
        self.temp.cleanup()

    def action(self, name, success=True):
        result = subprocess.run(["/bin/sh", str(self.script), name], env=self.env,
            capture_output=True, text=True, timeout=15)
        self.outputs.append({"action": name, "rc": result.returncode,
            "stdout": result.stdout, "stderr": result.stderr})
        if success:
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0)
        return result

    def unchanged(self):
        self.assertEqual((self.module / "service.sh").read_bytes(), self.original)

    def test_check_has_no_file_writes(self):
        before = {str(p.relative_to(self.r)): p.read_bytes() for p in self.r.rglob('*') if p.is_file()}
        self.action("check")
        after = {str(p.relative_to(self.r)): p.read_bytes() for p in self.r.rglob('*') if p.is_file()}
        self.assertEqual(before, after)

    def test_install_and_rollback_preserve_metadata_and_other_payloads(self):
        stat = (self.module / "service.sh").stat()
        self.action("backup")
        self.action("install")
        self.assertEqual((self.module / "service.sh").read_bytes(), (self.stage / "service-reviewed.sh").read_bytes())
        self.assertEqual((self.backup / "progress").read_text().strip(), "installed_no_restart")
        self.action("rollback")
        self.unchanged()
        new = (self.module / "service.sh").stat()
        self.assertEqual((stat.st_mode, stat.st_uid, stat.st_gid), (new.st_mode, new.st_uid, new.st_gid))

    def test_candidate_corruption_blocks_backup(self):
        (self.stage / "service-reviewed.sh").write_bytes(b"unreviewed")
        self.action("backup", False)
        self.assertFalse(self.backup.exists())
        self.unchanged()

    def test_changed_live_version_is_not_overwritten(self):
        (self.module / "service.sh").write_bytes(b"external version")
        self.action("backup", False)
        self.assertFalse(self.backup.exists())
        self.assertEqual((self.module / "service.sh").read_bytes(), b"external version")

    def test_symlink_candidate_is_rejected(self):
        p = self.stage / "service-reviewed.sh"
        p.rename(self.stage / "aliased.sh")
        p.symlink_to(self.stage / "aliased.sh")
        self.action("backup", False)
        self.unchanged()

    def test_existing_backup_is_never_overwritten(self):
        self.action("backup")
        manifest = (self.backup / "backup.sha256").read_bytes()
        self.action("backup", False)
        self.assertEqual((self.backup / "backup.sha256").read_bytes(), manifest)
        self.unchanged()

    def test_install_without_backup_is_rejected(self):
        self.action("install", False)
        self.unchanged()

    def test_corrupt_backup_blocks_install(self):
        self.action("backup")
        (self.backup / "boot-id-before.txt").write_text("tampered")
        self.action("install", False)
        self.unchanged()

    def test_failure_before_rename_leaves_original_and_allows_rollback(self):
        self.action("backup")
        (self.r / "fail-context").write_text(".entry-removal.")
        self.action("install", False)
        self.unchanged()
        (self.r / "fail-context").unlink()
        self.action("rollback")
        self.unchanged()

    def test_rename_failure_leaves_original_and_cleans_temp(self):
        self.action("backup")
        (self.r / "fail-rename").touch()
        self.action("install", False)
        self.unchanged()
        (self.r / "fail-rename").unlink()
        self.action("rollback")
        self.unchanged()

    def test_failure_after_rename_can_restore_baseline(self):
        self.action("backup")
        (self.r / "fail-context").write_text("/service.sh")
        # Fail only the target context, after successful temporary context restoration.
        mock = (self.r / "bin/mock.py").read_text().replace(
            "(r/'fail-context').read_text() in args[-1]", "args[-1].endswith((r/'fail-context').read_text())")
        (self.r / "bin/mock.py").write_text(mock)
        self.action("install", False)
        self.assertEqual((self.module / "service.sh").read_bytes(), (self.stage / "service-reviewed.sh").read_bytes())
        (self.r / "fail-context").unlink()
        self.action("rollback")
        self.unchanged()

    def test_rollback_preserves_unrelated_later_version(self):
        self.action("backup")
        self.action("install")
        (self.module / "service.sh").write_bytes(b"later independent version")
        self.action("rollback", False)
        self.assertEqual((self.module / "service.sh").read_bytes(), b"later independent version")

    def test_rollback_does_not_remove_disable_marker(self):
        self.action("backup")
        self.action("install")
        (self.module / "disable").touch()
        self.action("rollback")
        self.unchanged()
        self.assertTrue((self.module / "disable").exists())

    def test_operation_lock_blocks_second_writer(self):
        import fcntl
        with Path(str(self.stage) + ".install.lock").open("w") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            self.action("backup", False)
        self.assertFalse(self.backup.exists())
        self.action("backup")
        self.unchanged()


if __name__ == "__main__":
    result = unittest.TextTestRunner(verbosity=2).run(unittest.defaultTestLoader.loadTestsFromTestCase(InstallationTests))
    out = ROOT / "test-output"
    out.mkdir(exist_ok=True)
    (out / "results.json").write_text(json.dumps({"tests": result.testsRun,
        "failures": len(result.failures), "errors": len(result.errors), "scenarios": RESULTS}, indent=2) + "\n")
    sys.exit(0 if result.wasSuccessful() else 1)
