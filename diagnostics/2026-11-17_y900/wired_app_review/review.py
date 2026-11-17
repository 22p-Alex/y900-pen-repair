#!/usr/bin/env python3
"""Summarize complete, same-boot intervals inside actual app phase boundaries."""
import collections
import csv
import datetime as dt
import importlib.util
import io
import json
from pathlib import Path
import re
import statistics
import tarfile

HERE = Path(__file__).resolve().parent
PARSER = HERE.parents[1] / '2026-11-16_y900/overnight_wired/analyze.py'
SPEC = importlib.util.spec_from_file_location('overnight_analysis', PARSER)
OW = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(OW)
BJ = dt.timezone(dt.timedelta(hours=8))
APPS = {'10341': 'Bilibili', '10347': 'Douyin', '10340': 'Goodnotes'}


def load():
    with tarfile.open(HERE / 'y900_overnight_wired_20261116.tar') as tar:
        members = tar.getmembers()
        if any(not (m.isfile() or m.isdir()) for m in members):
            raise ValueError('archive has links or special files')
        if sum(m.size for m in members) > 256 * 1024 * 1024:
            raise ValueError('archive too large')
        base = 'y900_overnight_wired_20261116/'
        status = dict(line.split() for line in tar.extractfile(base + 'sample_status.txt').read().decode().splitlines())
        hz = int(tar.extractfile(base + 'clk_tck.txt').read())
        rows = []
        for member in members:
            match = re.search(r'/sample_(\d+)\.txt$', member.name)
            if match:
                seq = int(match[1])
                if status.get(str(seq)) != '0':
                    raise ValueError('sample failed: ' + str(seq))
                row = OW.parse(tar.extractfile(member).read().decode())
                if row['seq'] != seq:
                    raise ValueError('sample identity mismatch')
                rows.append(row)
        packages = tar.extractfile(base + 'packages_uid.txt').read().decode()
        package_map = {uid: name for name, uid in re.findall(r'package:(\S+) uid:(\d+)', packages)}
    rows.sort(key=lambda r: r['seq'])
    if len({r['seq'] for r in rows}) != len(rows) or len({r['boot_id'] for r in rows}) != 1:
        raise ValueError('sequence or boot mismatch')
    with tarfile.open(HERE / 'y900_app_cycle_apps_20261116.tar') as tar:
        base = 'y900_app_cycle_apps_20261116/'
        events = list(csv.DictReader(io.StringIO(tar.extractfile(base + 'events.tsv').read().decode()), delimiter='\t'))
        app_status = tar.extractfile(base + 'status.txt').read().decode()
    return rows, hz, package_map, events, app_status


def summarize(rows, hz, packages, lo, hi):
    selected = [r for r in rows if lo <= r['boottime_s'] <= hi]
    elapsed = energy = stable = suspend = 0.0
    processes, uids = collections.Counter(), collections.Counter()
    for a, b in zip(selected, selected[1:]):
        interval = b['boottime_s'] - a['boottime_s']
        if b['seq'] != a['seq'] + 1 or a['boot_id'] != b['boot_id'] or not 0 < interval <= 180:
            continue
        if a['usb_input_w'] is None or b['usb_input_w'] is None:
            continue
        elapsed += interval
        energy += (a['usb_input_w'] + b['usb_input_w']) / 2 * interval / 3600
        if (a['battery_current_now'] == b['battery_current_now'] == 0 and
                a['battery_charge_counter'] == b['battery_charge_counter'] and
                a['battery_status'] in ('Not charging', 'Full') and
                b['battery_status'] in ('Not charging', 'Full')):
            stable += interval
        suspend += interval - (b['clock_start']['monotonic_ns'] - a['clock_start']['monotonic_ns']) / 1e9
        for key, process in b['processes'].items():
            before = a['processes'].get(key)
            if before and process['ticks'] >= before['ticks']:
                processes[process['name']] += (process['ticks'] - before['ticks']) / hz
        for uid, cpu in b['uid_cpu'].items():
            if uid in a['uid_cpu'] and cpu >= a['uid_cpu'][uid]:
                uids[uid] += (cpu - a['uid_cpu'][uid]) / 1e6
    def rank(counter):
        return [{'name': name, 'cpu_s': cpu, 'cpu_pct_one_core_elapsed': 100 * cpu / elapsed}
                for name, cpu in counter.most_common(12)]
    return {
        'requested_lo_boottime_s': lo, 'requested_hi_boottime_s': hi,
        'samples': len(selected), 'from_seq': selected[0]['seq'], 'to_seq': selected[-1]['seq'],
        'coverage_s': elapsed, 'coverage_fraction': elapsed / (hi - lo),
        'mean_usb_w': energy * 3600 / elapsed, 'usb_wh_over_coverage': energy,
        'zero_current_stable_counter_endpoint_fraction': stable / elapsed,
        'signed_suspend_clock_delta_s': suspend,
        'wakefulness_samples': dict(collections.Counter(r.get('wakefulness', 'unknown') for r in selected)),
        'battery_status_samples': dict(collections.Counter(r['battery_status'] for r in selected)),
        'battery_soc_start_end': [selected[0]['battery_capacity'], selected[-1]['battery_capacity']],
        'battery_counter_start_end_uah': [selected[0]['battery_charge_counter'], selected[-1]['battery_charge_counter']],
        'median_usb_w': statistics.median(r['usb_input_w'] for r in selected),
        'apps_cpu_s': {name: uids[uid] for uid, name in APPS.items()},
        'top_processes': rank(processes),
        'top_uids': rank(collections.Counter({packages.get(uid, 'uid:' + uid): value for uid, value in uids.items()})),
    }


def main():
    rows, hz, packages, events, app_status = load()
    launches = [e for e in events if e['event'] == 'launch_requested']
    ends = [e for e in events if e['event'] == 'phase_end']
    if len(launches) != 3 or len(ends) != 3 or 'status=complete' not in app_status:
        raise ValueError('app phases not complete')
    phases = {}
    for name, start, end in zip(APPS.values(), launches, ends):
        phases[name] = summarize(rows, hz, packages, int(start['boottime_s']), int(end['boottime_s']))
        phases[name]['launch_time'] = start['wall_time']
        phases[name]['end_time'] = end['wall_time']
    end = int(ends[-1]['boottime_s'])
    first_full = next(r for r in rows if r['boottime_s'] > end and r['battery_status'] == 'Full')
    after = summarize(rows, hz, packages, end, rows[-1]['boottime_s'])
    full = summarize(rows, hz, packages, first_full['boottime_s'], rows[-1]['boottime_s'])
    result = {'accepted_samples': len(rows), 'boot_id': rows[0]['boot_id'],
              'phases': phases, 'after_screen_off': after, 'after_first_full': full,
              'first_full_wall_time': dt.datetime.fromtimestamp(first_full['epoch_s'], BJ).isoformat(),
              'limits': ['Only consecutive, same-boot intervals <=180s fully inside each phase are integrated.',
                         'Launch overhead and concurrent background apps are included; no standardized playback or writing.',
                         'USB input includes conversion losses and any battery charging.',
                         'Two stable zero-current endpoints cannot rule out battery participation between samples.',
                         'CPU time does not measure per-app watts. Near-zero suspend delta is subject to clock precision.']}
    (HERE / 'phase_summary.json').write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
    print(json.dumps({'phases': {k: {x: v[x] for x in ('samples', 'coverage_s', 'mean_usb_w', 'usb_wh_over_coverage')}
                                 for k, v in phases.items()},
                      'after_first_full_mean_usb_w': full['mean_usb_w'],
                      'after_screen_off_suspend_clock_s': after['signed_suspend_clock_delta_s']}, indent=2))

    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    dates = [dt.datetime.fromtimestamp(r['epoch_s'], BJ) for r in rows]
    fig, axes = plt.subplots(2, 1, figsize=(12, 6), sharex=True, constrained_layout=True)
    axes[0].plot(dates, [r['usb_input_w'] for r in rows], color='#2563eb', lw=1, label='USB input (sampled)')
    axes[0].set(ylabel='USB input (W)', ylim=(0, 10.6), title='Pad wired observation | 16 Nov 23:26 - 17 Nov 09:26 (Beijing)')
    axes[1].plot(dates, [r['battery_capacity'] for r in rows], color='#059669', lw=1.5, label='Battery level')
    axes[1].set(ylabel='Battery (%)', ylim=(85, 102), xlabel='Beijing time (UTC+8)')
    for name, phase, color in zip(phases, phases.values(), ('#dbeafe', '#fef3c7', '#ede9fe')):
        start = dt.datetime.fromisoformat(phase['launch_time'])
        stop = dt.datetime.fromisoformat(phase['end_time'])
        for ax in axes:
            ax.axvspan(start, stop, color=color, alpha=0.7)
        axes[0].text(start + (stop - start) / 2, 10.1, name, ha='center', fontsize=9)
    sleep_time = dt.datetime.fromisoformat(ends[-1]['wall_time'])
    for ax in axes:
        ax.axvline(sleep_time, color='#dc2626', ls='--', lw=1)
        ax.grid(axis='y', alpha=0.2)
    axes[0].text(sleep_time, 8.1, 'Screen off\n01:39', color='#dc2626', fontsize=9, ha='left')
    from matplotlib.dates import DateFormatter, HourLocator
    axes[1].xaxis.set_major_locator(HourLocator(tz=BJ))
    axes[1].xaxis.set_major_formatter(DateFormatter('%H:%M', tz=BJ))
    fig.savefig(HERE / 'power_timeline.png', dpi=160)
    plt.close(fig)


if __name__ == '__main__':
    main()
