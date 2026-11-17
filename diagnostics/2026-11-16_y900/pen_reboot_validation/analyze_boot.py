#!/usr/bin/env python3
"""Validate this reboot using the fresh checkpoint, not earlier READY records."""
import datetime
import hashlib
import json
from pathlib import Path
import re
import sys
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parent
run = ROOT / sys.argv[1]
if run.parent != ROOT or not run.is_dir():
    raise SystemExit('invalid run')
request = json.loads((run / 'reboot_request.json').read_text())
auto = run / 'auto_recovered'
physical = run / 'physical_confirmed'


def sections(path):
    result = {}
    for block in path.read_bytes().split(b'\nFILE ')[1:]:
        name, _, value = block.partition(b'\n')
        result[name.decode()] = value
    return result


def fields(line):
    return dict(word.split('=', 1) for word in line.split() if '=' in word)


logs = sections(auto / 'module_logs.txt')
final_logs = sections(physical / 'module_logs.txt')
mod = '/data/adb/modules/pen_controller/'
native_path = '/data/user/0/com.oplus.ipemanager/files/penfix-native-state.txt'
identity = (auto / 'identity.txt').read_text().splitlines()
boot = identity[2]
assert boot != request['old_boot_id'] and identity[8] == '1'
context = logs[mod + 'native-boot-context'].decode().strip().split()
assert len(context) == 6 and context[0] == boot
owner, owner_start = context[1:3]
auto_probe = fields((auto / 'probe.txt').read_text())
assert auto_probe['owner'] == owner and auto_probe['state'] == 'ready' and auto_probe['context'] == '1'
offset = int(context[4].split(':')[2])
assert context[4].split(':')[3] == '0'
fresh_native = logs[native_path][offset:].decode()
assert 'BOOT_ERROR' not in fresh_native
ready_lines = [line for line in fresh_native.splitlines() if ' READY version=1.0 unified ' in line]
assert len(ready_lines) == 1
native_ready_ms = int(ready_lines[0].split()[0])
native_pid = fields(ready_lines[0])['pid']
assert native_pid == logs['/data/user/0/com.oplus.ipemanager/files/penfix-native-state.pid'].decode().strip()
assert native_pid == '11345' and owner == '8583' and owner_start == '1895'
assert re.search(r'\bconnected=2\b', fresh_native) and re.search(r'\bbattery=100\b', fresh_native)
launcher = logs[mod + 'launcher.log'].decode()
event_results = []
for line in launcher.splitlines():
    if ' NATIVE_BOOT_RESULT ' in line:
        result = fields(line.partition(' NATIVE_BOOT_RESULT ')[2])
        if result.get('owner') == owner and result.get('owner_start') == owner_start:
            result['elapsed_ms'] = int(line.split()[0])
            event_results.append(result)
assert len(event_results) == 1
assert event_results[0]['state'] == 'ready' and event_results[0]['reason'] == 'handoff_complete'
assert event_results[0]['attempts'] == '0' and event_results[0]['ble'] == native_pid
assert '27154 NATIVE_BOOT_EVENTS exit reason=handoff_complete checks=1' in launcher
status = logs[mod + 'status.txt'].decode().strip()
assert 'link=5' in status and 'allowed=true' in status
final_identity = (physical / 'identity.txt').read_text()
assert 'penfix.boot.NativeBootEvents' not in final_identity
assert sum('penfix.ControllerDaemon ' in line for line in final_identity.splitlines()) == 1
assert sum('penfix.InputReader ' in line for line in final_identity.splitlines()) == 2
assert sum(re.search(r'\bcom\.oplus\.ipemanager:ble\s+com\.oplus\.ipemanager:ble\s*$', line) is not None
           for line in final_identity.splitlines()) == 1
probe = fields((physical / 'probe.txt').read_text())
assert probe['state'] == 'ready' and probe['ready'] == '1' and probe['context'] == '1'
assert probe['ble'] == native_pid and probe['owner'] == owner
bluetooth = (auto / 'bluetooth_manager.txt').read_bytes().replace(b'\0', b'').decode(errors='replace')
assert 'Total Number of events: 0' in bluetooth.split('Bond Events:', 1)[1]
assert any('Lenovo Tab Pen Pro 2' in line and 'LE:Y' in line for line in bluetooth.splitlines())
assert any('XX:XX:XX:XX:AC:79' in line and 'HOGP connection state=2' in line for line in bluetooth.splitlines())
assert 'Bluetooth crashed 0 times' in bluetooth
fresh_final_native = final_logs[native_path][offset:].decode()
card_requests = [int(line.split()[0]) for line in fresh_final_native.splitlines()
                 if ' NATIVE_REQUEST battery=100 ' in line]
assert card_requests
before_feedback = (run / 'before/feedback.txt').read_bytes()
final_feedback = (physical / 'feedback.txt').read_bytes()
assert final_feedback.startswith(before_feedback)
fresh_feedback = final_feedback[len(before_feedback):].decode()
write_lines = []
uptime_ms = int(float(final_identity.splitlines()[3].split()[0]) * 1000)
for line in fresh_feedback.splitlines():
    match = re.match(r'^(\d+) WRITE_OK target=00000006-000f-11e1-9ab4-0002a5d5c51b type=1 bytes=(\[[^]]+\])$', line)
    if match and native_ready_ms <= int(match[1]) <= uptime_ms:
        frame = json.loads(match[2])
        if any(frame):
            write_lines.append({'elapsed_ms': int(match[1]), 'frame': frame})
assert write_lines
files = (auto / 'module_files.txt').read_text()
hashes = dict((line.split()[1].rsplit('/', 1)[1], line.split()[0])
              for line in files.splitlines() if re.match(r'^[0-9a-f]{64}  /data/adb/modules/', line))
assert hashes['recover-native-boot.sh'] == 'f1ad3a091e4d9d3140e62cf68d2972d6250e7693aab7c015b96c4dc0254cf009'
confirmation = {'recorded_at': datetime.datetime.now(ZoneInfo('Asia/Shanghai')).isoformat(),
                'source': 'user reply after this complete reboot',
                'answer': '连接、弹窗和振动都正常',
                'physical_actions': '取下、重新吸附并书写两笔'}
result = {'reboot_requested_at': request['time'], 'serial': request['serial'],
          'old_boot_id': request['old_boot_id'], 'boot_id': boot,
          'full_reboot_passed': True, 'native_ready_ms_after_boot': native_ready_ms,
          'observer_exit_ms_after_boot': 27154, 'observer_checks': 1,
          'automatic_term_attempts': 0, 'manual_recovery_used': False,
          'controller_pid': int(owner), 'controller_start_ticks': int(owner_start),
          'native_pid': int(native_pid), 'native_battery_percent': 100,
          'bluetooth_bond_events': 0, 'bluetooth_crash_count': 0,
          'hogp_connected': True, 'current_native_identity_error': False,
          'observer_exited': True, 'duplicate_module_processes': False,
          'card_requests_ms': card_requests, 'successful_nonzero_feedback_writes': write_lines,
          'user_confirmation': confirmation, 'live_hashes': hashes,
          'limitations': ['This boot initialized normally; its identity-error TERM branch was not triggered.',
                          'The earlier pairing-key-loss internal cause remains unidentified.']}
(run / 'validation_result.json').write_text(json.dumps(result, ensure_ascii=False, indent=2))
(run / 'user_confirmation.json').write_text(json.dumps(confirmation, ensure_ascii=False, indent=2))
print(json.dumps(result, ensure_ascii=False))
