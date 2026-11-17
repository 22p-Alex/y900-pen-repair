#!/usr/bin/env python3
"""Analyze saved Android process, memory and wake-lock observations locally."""
import csv
import hashlib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent
raw = (ROOT / "capture.txt").read_bytes()
lines = raw.decode("utf-8", errors="replace").splitlines()
sections = {}
counters = {}
scope = None
counter = None
hz = None
times = {}


def stat_fields(text):
    head, tail = text.rsplit(")", 1)
    pid, comm = head.split(" (", 1)
    fields = tail.split()
    return int(pid), {
        "comm": comm, "state": fields[0], "ppid": int(fields[1]),
        "utime": int(fields[11]), "stime": int(fields[12]),
        "cutime": int(fields[13]), "cstime": int(fields[14]),
        "threads": int(fields[17]), "starttime": int(fields[19]),
    }


for line in lines:
    if line.startswith("BEGIN_SECTION "):
        scope = line.split()[1]
        sections[scope] = []
    elif line.startswith("END_SECTION "):
        scope = None
    elif line.startswith("BEGIN_COUNTERS "):
        counter = int(line.split()[1])
        counters[counter] = {"processes": {}}
    elif line.startswith("END_COUNTERS "):
        counters[counter]["complete"] = True
        counter = None
    elif scope:
        sections[scope].append(line)
    elif counter is not None:
        snap = counters[counter]
        if re.fullmatch(r"[0-9a-f-]{36}", line):
            snap["boot_id"] = line
        elif re.fullmatch(r"\d+\.\d+ \d+\.\d+", line):
            snap["uptime_s"] = float(line.split()[0])
        elif line.startswith("cpu "):
            snap["cpu"] = list(map(int, line.split()[1:]))
        elif line.startswith("PID_STAT "):
            pid, values = stat_fields(line[len("PID_STAT "):])
            snap["processes"][pid] = values
    elif line.startswith("CLK_TCK "):
        hz = int(line.split()[1])
    elif line.startswith(("START_TIME ", "END_TIME ")):
        label, value = line.split(" ", 1)
        times[label.lower()] = value

if set(counters) != set(range(5)) or not all(s.get("complete") for s in counters.values()) or "end_time" not in times:
    raise SystemExit("Capture incomplete; no reports written.")
if len({s["boot_id"] for s in counters.values()}) != 1 or not hz:
    raise SystemExit("Reboot during capture or missing clock tick rate.")


def inventory(name):
    result = {}
    for line in sections[name]:
        values = line.split(None, 5)
        if len(values) == 6 and all(values[i].isdigit() for i in (0, 1, 2)):
            result[int(values[0])] = {"ppid": int(values[1]), "uid": int(values[2]),
                                     "state": values[3], "name": values[4], "args": values[5]}
    return result


def module(name):
    result = {"roles": {}, "processes": {}, "pen_rows": [], "legacy": {}, "files": {}}
    pid = None
    cgroup = False
    for line in sections[name]:
        if line.startswith("BEGIN_PROCESS_DETAIL "):
            pid = int(line.split()[1])
            result["processes"][pid] = {}
        elif line.startswith("END_PROCESS_DETAIL "):
            pid = None
        elif pid is not None:
            proc = result["processes"][pid]
            if line.startswith("CMDLINE "):
                proc["cmdline"] = line[len("CMDLINE "):].strip()
            elif line.startswith("STAT "):
                _, proc["stat"] = stat_fields(line[len("STAT "):])
            elif line.startswith("OOM_ADJ "):
                proc["oom_score_adj"] = int(line.split()[1])
            elif line.startswith("FD_COUNT "):
                proc["fd_count"] = int(line.split()[1])
            elif re.match(r"^\w.*:\s*\d", line):
                key, value = line.split(":", 1)
                if key in ("Rss", "Pss", "Pss_Anon", "Pss_File", "Pss_Shmem", "Private_Clean", "Private_Dirty", "Swap", "SwapPss", "VmRSS", "VmHWM", "VmSwap", "Threads", "voluntary_ctxt_switches", "nonvoluntary_ctxt_switches"):
                    proc[key] = int(value.split()[0])
            elif line.startswith("State:"):
                proc["state_detail"] = line.split(":", 1)[1].strip()
        elif line.startswith("ROLE "):
            _, role, value = line.split()
            result["roles"][role] = int(value)
        elif line.startswith("PEN_PROCESS "):
            result["pen_rows"].append(line[len("PEN_PROCESS "):].strip())
        elif line.startswith("LEGACY "):
            _, service, state = line.split()
            result["legacy"][service] = state
        elif line.startswith("FILE "):
            m = re.fullmatch(r"FILE (.+) bytes=(\d+) mtime=(\d+) inode=(\d+)", line)
            if m:
                result["files"][m[1]] = {"bytes": int(m[2]), "mtime": int(m[3]), "inode": int(m[4])}
        elif line.startswith("PEN_STATE "):
            result["pen_state"] = line[len("PEN_STATE "):]
    return result


def environment(name):
    result = {"memory_kib": {}, "pressure": {}, "wake_locks": [], "foreground": [], "vmstat": {}}
    pressure = None
    for line in sections[name]:
        if line.startswith("ENV_UPTIME "):
            result["uptime_s"] = float(line.split()[1])
        elif re.fullmatch(r"\w+:\s*\d+ kB", line):
            key, value, _ = line.split()
            result["memory_kib"][key.rstrip(":")] = int(value)
        elif line.startswith("PRESSURE "):
            pressure = line.split()[1]
        elif re.match(r"^(some|full) avg10=", line) and pressure:
            vals = line.split()
            result["pressure"].setdefault(pressure, {})[vals[0]] = {
                k: float(v) for k, v in (part.split("=") for part in vals[1:])}
        elif "topResumedActivity=" in line or "mResumedActivity=" in line:
            result["foreground"].append(line.strip())
        elif "Wake Locks: size=" in line or re.search(r"\b[A-Z_]+_WAKE_LOCK\b", line):
            result["wake_locks"].append(line.strip())
        elif line.strip().startswith(("mWakefulness=", "mIsPowered=", "mBatteryLevel=", "mWakeLockSummary=")):
            key, value = line.strip().split("=", 1)
            result[key] = value
        elif re.fullmatch(r"(?:pgmajfault|pswpin|pswpout|oom_kill|pgscan_kswapd|pgscan_direct|pgsteal_kswapd|pgsteal_direct) \d+", line):
            key, value = line.split()
            result["vmstat"][key] = int(value)
        elif line.startswith("ZRAM "):
            result.setdefault("zram", []).append(line)
    return result


inventories = {name: inventory("inventory_" + name) for name in ("start", "end")}
modules = {name: module("module_" + name) for name in ("start", "end")}
environments = [environment("environment_" + str(i)) for i in range(5)]
windows = []
process_series = {}
for i in range(4):
    start, end = counters[i], counters[i + 1]
    duration = end["uptime_s"] - start["uptime_s"]
    delta = [b - a for a, b in zip(start["cpu"], end["cpu"])]
    total = sum(delta[:8])
    window = {"index": i, "duration_s": duration,
              "cpu_busy_pct_all_cores": 100 * (total - delta[3] - delta[4]) / total,
              "iowait_pct": 100 * delta[4] / total}
    windows.append(window)
    for pid, after in end["processes"].items():
        before = start["processes"].get(pid)
        if before and before["starttime"] == after["starttime"]:
            own = after["utime"] + after["stime"] - before["utime"] - before["stime"]
            child = after["cutime"] + after["cstime"] - before["cutime"] - before["cstime"]
            kind = "same_instance"
        elif after["starttime"] >= start["uptime_s"] * hz:
            own = after["utime"] + after["stime"]
            child = after["cutime"] + after["cstime"]
            kind = "born_inside_window"
        else:
            continue
        key = (pid, after["starttime"])
        record = process_series.setdefault(key, {"pid": pid, "starttime_ticks": after["starttime"],
                                                 "comm": after["comm"], "windows": []})
        record["windows"].append({"index": i, "duration_s": duration, "kind": kind,
                                  "self_ticks": own, "self_one_core_pct": 100 * own / hz / duration,
                                  "reaped_child_ticks": child,
                                  "reaped_child_one_core_pct": 100 * child / hz / duration})

duration = counters[4]["uptime_s"] - counters[0]["uptime_s"]
processes = list(process_series.values())
for record in processes:
    pid = record["pid"]
    record["self_cpu_s_observed"] = sum(w["self_ticks"] for w in record["windows"]) / hz
    record["self_one_core_pct_over_full_window"] = 100 * record["self_cpu_s_observed"] / duration
    record["inventory_end"] = inventories["end"].get(pid)
    record["inventory_start"] = inventories["start"].get(pid)
processes.sort(key=lambda r: r["self_one_core_pct_over_full_window"], reverse=True)
module_rows = []
for pid, start in modules["start"]["processes"].items():
    end = modules["end"]["processes"].get(pid)
    if not end or start["stat"]["starttime"] != end["stat"]["starttime"]:
        module_rows.append({"pid": pid, "same_instance": False})
        continue
    row = {"pid": pid, "same_instance": True, "cmdline": end["cmdline"],
           "pss_mib_start": start.get("Pss", 0) / 1024, "pss_mib_end": end.get("Pss", 0) / 1024,
           "swap_pss_mib_start": start.get("SwapPss", 0) / 1024, "swap_pss_mib_end": end.get("SwapPss", 0) / 1024,
           "threads_start": start.get("Threads"), "threads_end": end.get("Threads"),
           "fd_start": start.get("fd_count"), "fd_end": end.get("fd_count"),
           "state_start": start.get("state_detail"), "state_end": end.get("state_detail")}
    series = process_series.get((pid, end["stat"]["starttime"]), {})
    row["self_one_core_pct"] = series.get("self_one_core_pct_over_full_window")
    row["windows"] = series.get("windows")
    module_rows.append(row)

file_deltas = {}
for name, start in modules["start"]["files"].items():
    end = modules["end"]["files"].get(name)
    if end and start["inode"] == end["inode"]:
        file_deltas[name] = end["bytes"] - start["bytes"]

output = {
    "source_sha256": hashlib.sha256(raw).hexdigest(), "timestamps": times,
    "boot_id": counters[0]["boot_id"], "hz": hz, "duration_s": duration,
    "windows": windows, "environments": environments,
    "module_summary": module_rows, "module_raw": modules, "file_size_deltas": file_deltas,
    "top_processes": processes[:30],
    "vmstat_delta": {key: environments[-1]["vmstat"].get(key, val) - val
                     for key, val in environments[0]["vmstat"].items()},
    "limitations": [
        "Foreground and active wake locks were sampled at five instants, not continuously.",
        "Only processes observed at counter boundaries are ranked; short-lived processes can be missed.",
        "Read-only diagnostics themselves add CPU work, so their process and child time are separate.",
        "Reaped child counters can include earlier work and are not added to surviving process CPU.",
        "PSS apportions shared pages; RSS sums must not be treated as independent physical usage.",
        "SwapPss is logical swapped data, not the compressed zram physical RAM footprint.",
        "This short observation can identify growth, not prove absence of a memory leak over hours.",
    ],
}
(ROOT / "analysis.json").write_text(json.dumps(output, ensure_ascii=False, indent=2) + "\n")
with (ROOT / "process_cpu_windows.csv").open("w", newline="") as file:
    names = ["pid", "starttime_ticks", "comm", "window", "duration_s", "self_one_core_pct", "reaped_child_one_core_pct"]
    writer = csv.DictWriter(file, fieldnames=names)
    writer.writeheader()
    for proc in processes:
        for w in proc["windows"]:
            writer.writerow({"pid": proc["pid"], "starttime_ticks": proc["starttime_ticks"], "comm": proc["comm"],
                             "window": w["index"], "duration_s": w["duration_s"],
                             "self_one_core_pct": w["self_one_core_pct"], "reaped_child_one_core_pct": w["reaped_child_one_core_pct"]})
for name, content in sections.items():
    (ROOT / (name + ".txt")).write_text("\n".join(content) + "\n")
print(json.dumps({key: output[key] for key in ("timestamps", "duration_s", "windows", "module_summary", "file_size_deltas", "vmstat_delta")}, ensure_ascii=False, indent=2))
print("TOP_PROCESSES", json.dumps([{k: r[k] for k in ("pid", "comm", "self_one_core_pct_over_full_window", "inventory_end")} for r in processes[:16]], ensure_ascii=False))
