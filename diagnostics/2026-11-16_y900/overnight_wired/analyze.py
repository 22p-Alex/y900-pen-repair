#!/usr/bin/env python3
"""Analyze complete raw samples in an archive without extracting its paths."""
import argparse
import collections
import csv
import io
import json
from pathlib import Path
import re
import tarfile

SECTIONS = {'CLOCK_START', 'CLOCK_END', 'CHARGE_CONTROL', 'ENERGY_STATE', 'ENERGY_LATEST',
            'CPU_STAT', 'UID_CPU', 'PROCESSES', 'PROCESS_NAMES', 'NET_DEV', 'INTERRUPTS',
            'SUSPEND_STATS', 'WAKEUP_SOURCES', 'POWER', 'DEVICEIDLE', 'SENSORS'}

def parse(raw):
    sections = collections.defaultdict(list)
    section = 'META'
    for line in raw.splitlines():
        if line in SECTIONS:
            section = line
        else:
            sections[section].append(line)
    if not raw.rstrip().endswith('END_SAMPLE'):
        raise ValueError('incomplete sample')
    # The measurement fields follow CLOCK_START before CHARGE_CONTROL.
    sections['META'].extend(line for line in sections['CLOCK_START']
                            if not line.startswith(('boottime_', 'monotonic_ns=', 'realtime_ns=')))
    row = {'seq': int(sections['META'][0].split()[1])}
    for line in sections['META']:
        if line.startswith('BOOT '): row['boot_id'] = line[5:]
        elif line.startswith('EPOCH '): row['epoch_s'] = int(line[6:])
        elif '=' in line:
            key, value = line.split('=', 1)
            try: value = int(value)
            except ValueError: pass
            row[key] = value
    for name in ['CLOCK_START', 'CLOCK_END']:
        row[name.lower()] = {k: int(v) for k, v in
                             (line.split('=', 1) for line in sections[name]
                              if line.startswith(('boottime_', 'monotonic_ns=', 'realtime_ns=')))}
    clock = row['clock_start']
    row['boottime_s'] = (clock['boottime_before_ns'] + clock['boottime_after_ns']) / 2e9
    row['sample_duration_s'] = (row['clock_end']['boottime_after_ns'] - clock['boottime_before_ns']) / 1e9
    row['usb_input_w'] = (row['usb_voltage_now'] * row['usb_current_now'] / 1e12
                          if isinstance(row.get('usb_voltage_now'), int) and
                          isinstance(row.get('usb_current_now'), int) and row.get('usb_online') == 1 else None)
    energy = list(csv.DictReader(sections['ENERGY_LATEST']))
    if len(energy) == 1:
        latest = energy[0]
        row['energy_snapshot_age_s'] = row['boottime_s'] - float(latest['boottime_s'])
        if latest['boot_id'] == row['boot_id'] and 0 <= row['energy_snapshot_age_s'] <= 90:
            for key in ['wakefulness', 'power_is_powered', 'plug_type', 'last_wake_uptime_ms',
                        'last_sleep_uptime_ms', 'last_global_wake_boottime_ms', 'last_global_sleep_boottime_ms']:
                row[key] = latest[key]
    names = {}
    for line in sections['PROCESS_NAMES']:
        fields = line.split(None, 2)
        if len(fields) == 3 and fields[0].isdigit():
            names[int(fields[0])] = {'uid': fields[1], 'name': fields[2]}
    row['processes'] = {}
    for line in sections['PROCESSES']:
        match = re.match(r'^(\d+) \((.*)\) (.*)$', line)
        if not match: continue
        pid, comm, suffix = match.groups()
        values = suffix.split()
        if len(values) < 20: continue
        pid = int(pid)
        row['processes'][(pid, int(values[19]))] = {
            'ticks': int(values[11]) + int(values[12]),
            'name': names.get(pid, {}).get('name', comm), 'uid': names.get(pid, {}).get('uid')}
    row['uid_cpu'] = {}
    for line in sections['UID_CPU']:
        match = re.match(r'^(\d+):\s+(\d+)\s+(\d+)$', line)
        if match: row['uid_cpu'][match[1]] = int(match[2]) + int(match[3])
    return row

def analyze(archive, output):
    with tarfile.open(archive, 'r:*') as tar:
        members = tar.getmembers()
        if any(not m.isfile() and not m.isdir() for m in members):
            raise ValueError('archive contains links or special files')
        if sum(m.size for m in members) > 256 * 1024 * 1024:
            raise ValueError('archive too large')
        clk = [m for m in members if m.name.endswith('/clk_tck.txt')]
        if len(clk) != 1: raise ValueError('missing CLK_TCK')
        hz = int(tar.extractfile(clk[0]).read())
        if hz <= 0: raise ValueError('invalid CLK_TCK')
        statuses = [m for m in members if m.name.endswith('/sample_status.txt')]
        if len(statuses) != 1: raise ValueError('missing sample status')
        status = dict(line.split() for line in tar.extractfile(statuses[0]).read().decode().splitlines())
        rows, rejected, seen = [], [], set()
        for member in members:
            match = re.search(r'/sample_(\d+)\.txt$', member.name)
            if not match: continue
            seq = int(match[1])
            if seq in seen: raise ValueError('duplicate sample')
            seen.add(seq)
            if status.get(str(seq)) != '0' or member.size > 2 * 1024 * 1024:
                rejected.append({'seq': seq, 'reason': 'failed/missing status or oversized sample'})
                continue
            try:
                row = parse(tar.extractfile(member).read().decode(errors='replace'))
                if row['seq'] != seq: raise ValueError('sequence mismatch')
                rows.append(row)
            except (KeyError, ValueError, IndexError, TypeError) as exc:
                rejected.append({'seq': seq, 'reason': str(exc)})
    rows.sort(key=lambda r: r['seq'])
    windows, processes, uid_totals = [], {}, collections.Counter()
    energy_ws = covered_s = 0.0
    event_keys = ['last_wake_uptime_ms', 'last_sleep_uptime_ms',
                  'last_global_wake_boottime_ms', 'last_global_sleep_boottime_ms']
    for a, b in zip(rows, rows[1:]):
        dt = b['boottime_s'] - a['boottime_s']
        valid = a['boot_id'] == b['boot_id'] and b['seq'] == a['seq'] + 1 and dt > 0
        window = {'from_seq': a['seq'], 'to_seq': b['seq'], 'elapsed_s': dt}
        if not valid:
            window['invalid_reason'] = 'identity, sequence or time discontinuity'
            windows.append(window)
            continue
        window['asleep_observed'] = (a.get('wakefulness') == b.get('wakefulness') == 'Asleep'
                                    and all(k in a and k in b and a[k] == b[k] for k in event_keys))
        window['battery_nonparticipation_observed'] = (
            a.get('usb_online') == b.get('usb_online') == 1 and
            a.get('battery_current_now') == b.get('battery_current_now') == 0 and
            a.get('battery_status') in ['Not charging', 'Full'] and
            b.get('battery_status') in ['Not charging', 'Full'] and
            isinstance(a.get('battery_charge_counter'), int) and
            a.get('battery_charge_counter') == b.get('battery_charge_counter'))
        if a['usb_input_w'] is not None and b['usb_input_w'] is not None and dt <= 180:
            window['approx_usb_input_w'] = (a['usb_input_w'] + b['usb_input_w']) / 2
            window['approx_usb_input_wh'] = window['approx_usb_input_w'] * dt / 3600
            energy_ws += window['approx_usb_input_w'] * dt
            covered_s += dt
        else:
            window['usb_integration_excluded'] = 'missing/offline input or gap over 180s'
        ca, cb = a['clock_start'], b['clock_start']
        dm = (cb['monotonic_ns'] - ca['monotonic_ns']) / 1e9
        window['system_suspend_fraction_bounds'] = [
            max(0, (cb['boottime_before_ns'] - ca['boottime_after_ns']) / 1e9 - dm) / dt,
            min(dt, max(0, (cb['boottime_after_ns'] - ca['boottime_before_ns']) / 1e9 - dm)) / dt]
        ranking = []
        for key, current in b['processes'].items():
            before = a['processes'].get(key)
            if before is None: continue
            ticks = current['ticks'] - before['ticks']
            if ticks < 0: continue
            pct = 100 * ticks / hz / dt
            ranking.append({'pid': key[0], 'start_ticks': key[1], 'name': current['name'],
                            'uid': current['uid'], 'cpu_pct_one_core_elapsed': pct})
            total = processes.setdefault(key, {'pid': key[0], 'start_ticks': key[1],
                                              'name': current['name'], 'uid': current['uid'], 'cpu_s': 0.0})
            total['cpu_s'] += ticks / hz
        window['top_processes'] = sorted(ranking, key=lambda r: r['cpu_pct_one_core_elapsed'], reverse=True)[:10]
        for uid, cpu in b['uid_cpu'].items():
            if uid in a['uid_cpu'] and cpu >= a['uid_cpu'][uid]:
                uid_totals[uid] += cpu - a['uid_cpu'][uid]
        windows.append(window)
    summary = {'archive': str(archive.resolve()), 'accepted_samples': len(rows), 'rejected_samples': rejected,
               'elapsed_s': rows[-1]['boottime_s'] - rows[0]['boottime_s'] if len(rows) > 1 else None,
               'usb_integrated_coverage_s': covered_s,
               'approx_mean_usb_input_w_over_covered_intervals': energy_ws / covered_s if covered_s else None,
               'approx_usb_input_wh_over_covered_intervals': energy_ws / 3600,
               'instantaneous_usb_input_range_w': [min(r['usb_input_w'] for r in rows if r['usb_input_w'] is not None),
                                                   max(r['usb_input_w'] for r in rows if r['usb_input_w'] is not None)]
                                                   if any(r['usb_input_w'] is not None for r in rows) else None,
               'battery_current_values_ua': sorted({r['battery_current_now'] for r in rows if isinstance(r.get('battery_current_now'), int)}),
               'top_process_cpu_seconds': sorted(processes.values(), key=lambda r: r['cpu_s'], reverse=True)[:20],
               'top_uid_cpu_microseconds': uid_totals.most_common(20), 'windows': windows,
               'limits': ['USB input includes charging and conversion loss.',
                          'Sparse samples omit short peaks; intervals over 180s are excluded from USB energy.',
                          'Two zero-current, stable-counter endpoints do not exclude battery participation between samples.',
                          'Process deltas omit processes not present at both endpoints; UID deltas retain more exited-process work.',
                          'CPU time is evidence of work, not a per-app watt measurement.']}
    output.mkdir(exist_ok=False)
    (output / 'analysis.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2))
    samples = [{k: v for k, v in row.items() if k not in ['processes', 'uid_cpu', 'clock_start', 'clock_end']} for row in rows]
    (output / 'samples.json').write_text(json.dumps(samples, ensure_ascii=False, indent=2))
    print(json.dumps({k: v for k, v in summary.items() if k not in ['windows', 'top_process_cpu_seconds', 'limits']}, ensure_ascii=False, indent=2))

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('archive', type=Path)
    parser.add_argument('--out', required=True, type=Path)
    args = parser.parse_args()
    analyze(args.archive, args.out)
