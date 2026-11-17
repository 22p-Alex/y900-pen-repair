#!/usr/bin/env python3
"""Exercise the real device script in disposable files with mocked Android commands."""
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
MOCK = r'''
import fcntl, hashlib, json, os, pathlib, shutil, sys
r=pathlib.Path(os.environ['PEN_TEST_ROOT']); name=pathlib.Path(sys.argv[0]).name; args=sys.argv[1:]
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
if name=='sha256sum':
 if args[0]=='-c':
  for line in pathlib.Path(args[1]).read_text().splitlines():
   digest,path=line.split(None,1)
   if sha(path.lstrip('*'))!=digest: sys.exit(1)
 else:
  for p in args: print(sha(p)+'  '+p)
elif name=='stat': print(10354 if pathlib.Path(args[-1])==r/'data/user/0/local.penfix.compat' else os.stat(args[-1]).st_uid)
elif name=='id': print(0)
elif name=='getprop': print(37)
elif name=='busybox':
 try: fcntl.flock(int(args[-1]),fcntl.LOCK_EX|fcntl.LOCK_NB)
 except BlockingIOError: sys.exit(1)
elif name=='app_process':
 print((r/('scope.json' if 'scope' in args else 'modules.json')).read_text(),end='')
elif name=='pm':
 if args[0]=='path': print('package:'+str(r/'data/app/fixture/base.apk'))
 elif args[0]=='install':
  with (r/'trace').open('a') as f: f.write('pm install\n')
  if (r/'fail-pm').exists(): print('Failure [TEST_UPDATE_FAILURE]'); sys.exit(1)
  shutil.copyfile(args[-1],r/'data/app/fixture/base.apk'); print('Success')
 else: raise AssertionError('Unexpected pm operation: '+repr(args))
elif name=='restorecon':
 if (r/'fail-context').exists() and (r/'fail-context').read_text() in args[-1]: sys.exit(1)
elif name=='chown': pass
else: raise AssertionError(name)
'''


class InstallationTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="pen-stage2-test-", dir="/private/tmp")
        self.r = Path(self.temp.name)
        self.module = self.r / "data/adb/modules/pen_controller"
        self.stage = self.r / "data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f"
        self.backup = self.r / "data/local/tmp/pen-stage2-reasons-backup-e5930d931dd4e36f"
        self.installed = self.r / "data/app/fixture/base.apk"
        for path in [self.module, self.stage, self.installed.parent, self.r / "bin",
                     self.r / "data/user/0/local.penfix.compat"]:
            path.mkdir(parents=True)
        live = ROOT / "evidence/live"
        for name in ["adapter.apk", "service.sh"]:
            shutil.copyfile(live / name, self.module / name)
        (self.module / "service.sh").chmod(0o755)
        shutil.copyfile(live / "installed.apk", self.installed)
        for name in ["adapter.apk", "service-reviewed.sh"]:
            shutil.copyfile(ROOT / "out" / name, self.stage / name)
        self.sentinel = self.module / "controller.dex"
        self.sentinel.write_bytes(b"unrelated production controller")
        self.scope = '{"success":true,"data":[{"APP_PACKAGE":"com.oplus.ipemanager","USER_ID":0}]}\n'
        (self.r / "scope.json").write_text(self.scope)
        (self.r / "modules.json").write_text('''{
  "data": [{
    "PACKAGE": "local.penfix.compat",
    "UID": 10354,
    "STATUS": "enabled"
  }],
  "success": true
}
''')
        (self.r / "boot_id").write_text("fixture-boot\n")
        mock = self.r / "bin/mock.py"
        mock.write_text("#!" + sys.executable + "\n" + MOCK)
        mock.chmod(0o755)
        for name in ["sha256sum", "stat", "id", "getprop", "busybox", "app_process", "pm", "restorecon", "chown"]:
            (self.r / "bin" / name).symlink_to(mock)
        original = (ROOT / "device-stage2.sh").read_text()
        script = original.replace("export PATH=/system/bin:/system/xbin:/vendor/bin:/product/bin:/data/adb/ksu/bin",
                                  "export PATH=" + str(self.r / "bin") + ":/usr/bin:/bin")
        script = script.replace("/data/adb/ksu/bin/busybox", str(self.r / "bin/busybox"))
        script = script.replace("/system/bin/pm", str(self.r / "bin/pm"))
        script = script.replace("/proc/sys/kernel/random/boot_id", str(self.r / "boot_id"))
        # Path-only seam. Policy, hashes, order, commands, traps and branching are unchanged.
        script = script.replace("/data/", str(self.r) + "/data/")
        self.script = self.stage / "device-stage2.sh"
        self.script.write_text(script)
        self.env = dict(os.environ, PEN_TEST_ROOT=str(self.r))
        self.before = [p.read_bytes() for p in [self.module / "adapter.apk", self.module / "service.sh", self.installed]]
        self.outputs = []

    def tearDown(self):
        self.assertEqual(self.sentinel.read_bytes(), b"unrelated production controller")
        RESULTS.append({"test": self.id().split(".")[-1], "outputs": self.outputs})
        self.temp.cleanup()

    def run_action(self, action, success=True):
        result = subprocess.run(["/bin/sh", str(self.script), action], env=self.env,
                                capture_output=True, text=True, timeout=15)
        self.outputs.append({"action": action, "returncode": result.returncode,
                             "stdout": result.stdout, "stderr": result.stderr})
        if success:
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0)
        return result

    def unchanged(self):
        self.assertEqual([p.read_bytes() for p in [self.module / "adapter.apk", self.module / "service.sh", self.installed]], self.before)

    def test_check_writes_no_files(self):
        self.run_action("check")
        self.unchanged()
        self.assertFalse(self.backup.exists())
        self.assertFalse(Path(str(self.stage) + ".install.lock").exists())

    def test_install_and_rollback_preserve_other_files_and_scope(self):
        self.run_action("backup")
        self.run_action("install")
        self.assertEqual((self.module / "adapter.apk").read_bytes(), (self.stage / "adapter.apk").read_bytes())
        self.assertEqual(self.installed.read_bytes(), (self.stage / "adapter.apk").read_bytes())
        self.assertEqual((self.module / "service.sh").read_bytes(), (self.stage / "service-reviewed.sh").read_bytes())
        self.assertEqual((self.module / "service.sh").stat().st_mode & 0o777, 0o755)
        self.assertEqual((self.backup / "progress").read_text().strip(), "installed_no_host_restart")
        self.assertEqual((self.r / "scope.json").read_text(), self.scope)
        self.run_action("rollback")
        self.unchanged()
        self.assertEqual((self.r / "trace").read_text().splitlines(), ["pm install", "pm install"])

    def test_bad_candidate_blocks_backup(self):
        (self.stage / "adapter.apk").write_bytes(b"unreviewed candidate")
        self.run_action("backup", False)
        self.unchanged()
        self.assertFalse(self.backup.exists())

    def test_changed_live_service_blocks_backup(self):
        (self.module / "service.sh").write_bytes(b"unrelated later configuration")
        self.run_action("backup", False)
        self.assertEqual((self.module / "service.sh").read_bytes(), b"unrelated later configuration")
        self.assertFalse(self.backup.exists())
        self.assertFalse((self.r / "trace").exists())

    def test_package_failure_retains_original_and_rolls_back(self):
        self.run_action("backup")
        (self.r / "fail-pm").touch()
        self.run_action("install", False)
        self.unchanged()
        self.assertFalse((self.stage / "package-install.apk").exists())
        self.run_action("rollback")
        self.unchanged()
        self.assertEqual((self.r / "trace").read_text().splitlines(), ["pm install"])

    def test_partial_update_before_service_rename_rolls_back(self):
        self.run_action("backup")
        (self.r / "fail-context").write_text("service.sh.stage2-reviewed.")
        self.run_action("install", False)
        self.assertEqual(self.installed.read_bytes(), (self.stage / "adapter.apk").read_bytes())
        self.assertEqual((self.module / "adapter.apk").read_bytes(), (self.stage / "adapter.apk").read_bytes())
        self.assertEqual((self.module / "service.sh").read_bytes(), self.before[1])
        self.assertFalse(list(self.module.glob("*.tmp")))
        (self.r / "fail-context").unlink()
        self.run_action("rollback")
        self.unchanged()

    def test_rollback_preserves_unrelated_later_service(self):
        self.run_action("backup")
        self.run_action("install")
        (self.module / "service.sh").write_bytes(b"external later version")
        result = self.run_action("rollback", False)
        self.assertIn("unrelated change", result.stderr)
        self.assertEqual((self.module / "service.sh").read_bytes(), b"external later version")
        self.assertEqual((self.r / "trace").read_text().splitlines(), ["pm install"])

    def test_corrupt_backup_cannot_trigger_update(self):
        self.run_action("backup")
        (self.backup / "adapter.apk").write_bytes(b"corrupt backup")
        self.run_action("install", False)
        self.unchanged()
        self.assertFalse((self.r / "trace").exists())

    def test_changed_scope_aborts_before_package_update(self):
        self.run_action("backup")
        (self.r / "scope.json").write_text('{"success":true,"data":[]}\n')
        self.run_action("install", False)
        self.unchanged()
        self.assertFalse((self.r / "trace").exists())


RESULTS = []
if __name__ == "__main__":
    report = ROOT / "test-output"
    report.mkdir(exist_ok=True)
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(InstallationTests)
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    (report / "results.json").write_text(json.dumps({"tests": result.testsRun,
        "failures": len(result.failures), "errors": len(result.errors), "scenarios": RESULTS}, indent=2) + "\n")
    sys.exit(0 if result.wasSuccessful() else 1)
