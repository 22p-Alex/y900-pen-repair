#!/usr/bin/env python3
import hashlib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent

def stat(text):
    head, tail = text.rsplit(")", 1)
    pid, comm = head.split(" (", 1)
    values = tail.split()
    return int(pid), {"comm": comm, "utime": int(values[11]), "stime": int(values[12]), "starttime": int(values[19])}

raw = (ROOT / "followup.txt").read_bytes()
thread_sets = {}
owner_sets = {}
uptimes = {}
metadata = {}
scope = None
anr = False
anr_lines = []
for line in raw.decode().splitlines():
    if line.startswith("BEGIN_THREADS "):
        scope = line.split()[1]
        thread_sets[scope] = {}
        owner_sets[scope] = {}
    elif line.startswith("END_THREADS "):
        scope = None
    elif scope and line.startswith("UPTIME "):
        uptimes[scope] = float(line.split()[1])
    elif scope and line.startswith("PROCESS "):
        _, owner, text = line.split(" ", 2)
        _, values = stat(text)
        owner_sets[scope][int(owner)] = values
    elif scope and line.startswith("THREAD_STAT "):
        _, owner, text = line.split(" ", 2)
        tid, values = stat(text)
        thread_sets[scope][(int(owner), tid)] = values
    elif line == "BEGIN_ANR":
        anr = True
    elif line == "END_ANR":
        anr = False
    elif anr:
        anr_lines.append(line)
    elif line.startswith(("START_TIME ", "END_TIME ", "BOOT_ID ", "CLK_TCK ", "FREEZER_SETTING ", "FREEZER_DEVICE_CONFIG ")):
        key, val = line.split(" ", 1)
        metadata[key.lower()] = val

if "end_time" not in metadata or set(uptimes) != {"start", "end"}:
    raise SystemExit("Thread capture incomplete.")
hz = int(metadata["clk_tck"])
duration = uptimes["end"] - uptimes["start"]
rows = []
for key, before in thread_sets["start"].items():
    owner, tid = key
    after = thread_sets["end"].get(key)
    if not after or before["starttime"] != after["starttime"]:
        continue
    if owner_sets["start"][owner]["starttime"] != owner_sets["end"].get(owner, {}).get("starttime"):
        continue
    ticks = after["utime"] + after["stime"] - before["utime"] - before["stime"]
    rows.append({"pid": owner, "tid": tid, "name": after["comm"], "ticks_delta": ticks,
                 "self_one_core_pct": 100 * ticks / hz / duration})
rows.sort(key=lambda r: r["self_one_core_pct"], reverse=True)
owner_cpu = []
for pid, before in owner_sets["start"].items():
    after = owner_sets["end"].get(pid)
    if not after or before["starttime"] != after["starttime"]:
        continue
    ticks = after["utime"] + after["stime"] - before["utime"] - before["stime"]
    owner_cpu.append({"pid": pid, "starttime_ticks": before["starttime"],
                      "self_one_core_pct": 100 * ticks / hz / duration})

mem_raw = (ROOT / "memory_followup.txt").read_bytes()
memory = {}
mem_times = {}
pid = None
for line in mem_raw.decode().splitlines():
    if line.startswith(("START_TIME ", "END_TIME ", "BOOT_ID ")):
        key, val = line.split(" ", 1)
        mem_times[key.lower()] = val
    elif line.startswith("BEGIN_PROCESS_DETAIL "):
        pid = int(line.split()[1])
        memory[pid] = {}
    elif line.startswith("END_PROCESS_DETAIL "):
        pid = None
    elif pid is not None:
        proc = memory[pid]
        if line.startswith("CMDLINE "):
            proc["cmdline"] = line[len("CMDLINE "):].strip()
        elif line.startswith("STAT "):
            _, proc["stat"] = stat(line[len("STAT "):])
        elif line.startswith("FD_COUNT "):
            proc["fd_count"] = int(line.split()[1])
        elif re.match(r"^\w+:\s+\d", line):
            key, val = line.split(":", 1)
            proc[key] = int(val.split()[0])
if "end_time" not in mem_times:
    raise SystemExit("Memory followup incomplete.")
for pid, proc in memory.items():
    proc["pss_mib"] = proc["Pss"] / 1024
    proc["swap_pss_mib"] = proc["SwapPss"] / 1024
    proc["private_resident_mib"] = (proc["Private_Clean"] + proc["Private_Dirty"]) / 1024
main = json.loads((ROOT / "analysis.json").read_text())
if main["boot_id"] != metadata["boot_id"] or main["boot_id"] != mem_times["boot_id"]:
    raise SystemExit("Boot changed between observations.")
for old in main["module_summary"]:
    new = memory.get(old["pid"])
    previous = main["module_raw"]["end"]["processes"].get(str(old["pid"]))
    if new and previous:
        new["same_as_primary_capture"] = new["stat"]["starttime"] == previous["stat"]["starttime"]

output = {"thread_capture_sha256": hashlib.sha256(raw).hexdigest(),
          "memory_capture_sha256": hashlib.sha256(mem_raw).hexdigest(),
          "thread_metadata": metadata, "thread_duration_s": duration,
          "anr_text": "\n".join(anr_lines), "owner_cpu": owner_cpu,
          "top_threads": rows[:20], "memory_metadata": mem_times, "memory": memory}
(ROOT / "followup_analysis.json").write_text(json.dumps(output, ensure_ascii=False, indent=2) + "\n")
print(json.dumps({key: output[key] for key in ("thread_metadata", "thread_duration_s", "anr_text", "owner_cpu", "top_threads")}, ensure_ascii=False, indent=2))
print("MEMORY", json.dumps({pid: {k: v for k, v in p.items() if k in ("cmdline", "pss_mib", "swap_pss_mib", "private_resident_mib", "Threads", "fd_count", "same_as_primary_capture")} for pid,p in memory.items()}, ensure_ascii=False))
