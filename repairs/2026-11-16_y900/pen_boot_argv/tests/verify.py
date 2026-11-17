#!/usr/bin/env python3
"""Run the existing recovery scenarios against the corrected production helper.

The captured Android cmdline is the regression input. Only /proc I/O is mapped
to fixture files; error provenance, limits, state commits, and decisions run
the actual shell code. No Android or ADB mutation occurs here.
"""
import hashlib
import importlib.util
from pathlib import Path
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]
WORKSPACE = ROOT.parents[2]
OLD_TEST = WORKSPACE / 'repairs/2026-11-14_y900/pen_boot_recovery/tests/verify.py'
NEW_HELPER = ROOT / 'patched/recover-native-boot.sh'
CAPTURE = WORKSPACE / 'diagnostics/2026-11-16_y900/pen_bluetooth_restart_1426/ble_cmdline_before.bin'
spec = importlib.util.spec_from_file_location('previous_pen_recovery_tests', OLD_TEST)
previous = importlib.util.module_from_spec(spec)
spec.loader.exec_module(previous)
OLD_DEFS = previous.DEFS
previous.SOURCE = NEW_HELPER.read_text()
previous.DEFS = previous.SOURCE.split('# Production entry point.')[0]
previous.ADAPTER = previous.ADAPTER.replace(
    'nr_run "$@"',
    'nr_cmdline_bytes() { od -An -v -tu1 "$(nr_fixture "/proc/$1/cmdline")" 2>/dev/null; }\n'
    'nr_run "$@"',
)
ARGV0 = b'com.oplus.ipemanager:ble'


def install_harness(fixture, definitions):
    mapped = definitions.replace(
        '"$MODDIR/native-boot-recovery',
        '"$fixture/data/adb/modules/pen_controller/native-boot-recovery',
    )
    fixture.harness.write_text(mapped + previous.ADAPTER)


class CapturedArgvTests(unittest.TestCase):
    def fixture(self):
        fixture = previous.EventFixture()
        self.addCleanup(fixture.close)
        return fixture

    def test_captured_boot_failure_rejected_before_and_recovered_after(self):
        captured = CAPTURE.read_bytes()
        self.assertEqual(hashlib.sha256(captured).hexdigest(),
                         '2e45766c8dc73fb5200f60684c93a9ea27dd4fbd6fe68c7634ecfb1b878dbbde')
        self.assertEqual(captured, ARGV0 + b'\0' * 75)
        fixture = self.fixture()
        fixture.ble(11668, 2930, '30209 BOOT_ERROR IllegalStateException Pen identity mismatch\n')
        fixture.put('/proc/11668/cmdline', captured)
        fixture.put(previous.NATIVE + '/penfix-native-state.pid', '6645\n')
        install_harness(fixture, OLD_DEFS)
        before = fixture.run(60000)
        self.assertEqual(before['reason'], 'native_process_unproven')
        self.assertEqual(fixture.actions(), [])
        install_harness(fixture, previous.DEFS)
        after = fixture.run(60000)
        self.assertEqual((after['state'], after['error_ms'], after['link']),
                         ('signalled', '30209', '5'))
        self.assertEqual(fixture.actions(), ['TERM 60000 11668'])
        self.assertEqual(fixture.run(60001)['reason'], 'awaiting_restart')
        self.assertEqual(fixture.actions(), ['TERM 60000 11668'])

    def test_only_empty_padding_is_accepted_with_fresh_ready(self):
        for padding in [1, 75, 512]:
            with self.subTest(padding=padding):
                fixture = self.fixture()
                fixture.ble(14328, 200, '3100 READY version=1.0 unified pid=14328 mode=native_state\n')
                fixture.put('/proc/14328/cmdline', ARGV0 + b'\0' * padding)
                result = fixture.run()
                self.assertEqual(result['state'], 'ready')
                self.assertEqual(fixture.actions(), ['RETIRE 8279'])

    def test_nonempty_extra_arguments_and_inexact_names_are_rejected(self):
        invalid = [
            b'', ARGV0, ARGV0[:-1] + b'\0', ARGV0 + b' \0',
            ARGV0 + b'\0extra\0', ARGV0 + b'\0 \0',
            ARGV0 + b'\0\0\n\0', ARGV0 + b'\n\0',
            b'com.oplus.ipemanager\0', ARGV0 + b'x\0',
        ]
        for raw in invalid:
            with self.subTest(cmdline=raw):
                fixture = self.fixture()
                fixture.put('/proc/14328/cmdline', raw)
                result = fixture.run(46000)
                self.assertNotIn(result['state'], ['ready', 'signalled'])
                self.assertEqual(fixture.actions(), [])

    def test_new_helper_shell_syntax(self):
        result = subprocess.run(['/bin/sh', '-n', str(NEW_HELPER)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == '__main__':
    suite = unittest.TestSuite([
        unittest.defaultTestLoader.loadTestsFromModule(previous),
        unittest.defaultTestLoader.loadTestsFromTestCase(CapturedArgvTests),
    ])
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    raise SystemExit(0 if result.wasSuccessful() else 1)
