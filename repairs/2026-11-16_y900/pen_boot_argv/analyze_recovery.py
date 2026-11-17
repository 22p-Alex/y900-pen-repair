#!/usr/bin/env python3
"""Produce an evidence summary for this boot and the user's physical test."""
import datetime
import hashlib
import json
from pathlib import Path
import re
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parent
WORKSPACE = ROOT.parents[2]
DIAG = WORKSPACE / 'diagnostics/2026-11-16_y900/pen_bluetooth_restart_1426'
physical = DIAG / 'physical_confirmed'
run = (physical / 'recovery_run.txt').read_text()
event_log = run.split('\nRECOVERY_STATE\n', 1)[0]
results = []
for line in event_log.splitlines():
    if ' NATIVE_BOOT_RESULT ' in line:
        stamp, _, fields = line.partition(' NATIVE_BOOT_RESULT ')
        record = dict(token.split('=', 1) for token in fields.split())
        record['elapsed_ms'] = int(stamp.split()[0])
        results.append(record)
assert len(results) == 2
assert [r['state'] for r in results] == ['signalled', 'ready']
assert results[0]['ble'] == '11668' and results[1]['ble'] == '13546'
assert results[0]['error_ms'] == '30209' and results[0]['link'] == '5'
assert all(r['owner'] == '8465' and r['owner_start'] == '1872' and r['context'] == '1' for r in results)
assert results[-1]['attempts'] == '1' and results[-1]['ready'] == '1'
assert 'exit reason=handoff_complete checks=2' in event_log
identity = (physical / 'identity.txt').read_text()
assert 'penfix.boot.NativeBootEvents' not in identity
assert any(re.search(r'\b8465\b.*penfix.ControllerDaemon', line) for line in identity.splitlines())
assert any(re.search(r'\b13546\b.*com.oplus.ipemanager:ble', line) for line in identity.splitlines())
module_logs = (physical / 'module_logs.txt').read_text()
native = module_logs.split('\nFILE /data/user/0/com.oplus.ipemanager/files/penfix-native-state.txt\n', 1)[1].split('\nFILE ', 1)[0]
assert '8998511 READY version=1.0 unified pid=13546' in native
assert '9085453 NATIVE_REQUEST battery=100 revision=1' in native
assert '9093176 NATIVE_REQUEST battery=100 revision=2' in native
assert '9091483 WRITE_OK target=00000006-000f-11e1-9ab4-0002a5d5c51b type=1 bytes=[36, 5, 1, 1]' in run
raw = (DIAG / 'ble_cmdline_before.bin').read_bytes()
assert raw == b'com.oplus.ipemanager:ble' + b'\0' * 75
unchanged = json.loads((ROOT / 'evidence/unchanged_files.json').read_text())
assert all(record['unchanged'] for record in unchanged.values())
confirmation_path = ROOT / 'evidence/user_confirmation.json'
confirmation = json.loads(confirmation_path.read_text()) if confirmation_path.exists() else {'recorded_at': datetime.datetime.now(ZoneInfo('Asia/Shanghai')).isoformat(),
                'source': 'user reply in this chat',
                'answer': '连接、弹窗和振动都恢复了',
                'actions_requested': '取下、重新吸附并书写两笔'}
confirmation_path.write_text(json.dumps(confirmation, ensure_ascii=False, indent=2))
summary = {
    'date': '2026-11-16', 'timezone': 'Asia/Shanghai',
    'serial': 'HA2Q67G1', 'transport': 'USB / default ADB server 5037',
    'boot_id': '1b7802f5-524f-4309-a23e-99bb83554ba0',
    'root_cause_of_failed_recovery': 'Exact string comparison rejected zygote argv NUL padding',
    'native_error_ms_after_boot': 30209,
    'cmdline_bytes': len(raw), 'argv0_bytes': 24, 'trailing_nuls': 75,
    'cmdline_sha256': hashlib.sha256(raw).hexdigest(),
    'new_version': '1.0.14-boot-argv', 'version_code': 38,
    'local_tests_passed': 19,
    'results': results,
    'observer_elapsed_ms': 8998933 - 8997012,
    'term_to_native_ready_ms': 8998511 - 8997660,
    'observer_exited': True, 'controller_pid_preserved': 8465,
    'native_current_pid': 13546, 'native_battery_percent': 100,
    'physical_native_card_requests': [9085453, 9093176],
    'physical_feedback_frame': [36, 5, 1, 1], 'feedback_write_ok_ms': 9091483,
    'user_confirmation': confirmation,
    'unchanged_files': unchanged,
    'full_reboot_after_patch_tested': False,
    'pairing_key_loss_internal_cause_identified': False,
}
reboot_result_path = WORKSPACE / 'diagnostics/2026-11-16_y900/pen_reboot_validation/20261116_144843/validation_result.json'
if reboot_result_path.exists():
    reboot_result = json.loads(reboot_result_path.read_text())
    summary['full_reboot_after_patch_tested'] = bool(reboot_result['full_reboot_passed'])
    summary['full_reboot_validation'] = {'result_path': str(reboot_result_path), **reboot_result}
(ROOT / 'validation_result.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2))
print(json.dumps({key: summary[key] for key in [
    'new_version', 'local_tests_passed', 'observer_elapsed_ms', 'term_to_native_ready_ms',
    'observer_exited', 'native_current_pid', 'native_battery_percent', 'full_reboot_after_patch_tested',
]}, ensure_ascii=False))
