#!/usr/bin/env python3
"""Analyze saved battery and /proc counters without accessing the device."""
import csv
import hashlib
import json
import re
import statistics
from pathlib import Path

ROOT = Path(__file__).resolve().parent
raw = (ROOT / "capture.txt").read_bytes()
lines = raw.decode("utf-8", errors="replace").splitlines()
snapshots = {name: {"processes": {}, "roles": {}, "cpu": {}, "state": [],
                    "foreground": [], "legacy": {}, "wakelocks": []}
             for name in ("start", "end")}
samples = []
phase = None
in_counters = False
clock_ticks = None
timestamps = {}
completed = set()


def fields(text):
    result = {}
    for key, value in re.findall(r"(\w+)=([^\s]+)", text):
        if value == "NA":
            result[key] = None
        else:
            try:
                result[key] = float(value) if "." in value else int(value)
            except ValueError:
                result[key] = value
    return result


def process_stat(text):
    # comm may contain spaces and parentheses; numeric fields follow its last ')'.
    prefix, tail = text.rsplit(")", 1)
    pid, comm = prefix.split(" (", 1)
    values = tail.split()
    return int(pid), {
        "comm": comm, "ppid": int(values[1]),
        "utime": int(values[11]), "stime": int(values[12]),
        "cutime": int(values[13]), "cstime": int(values[14]),
        "threads": int(values[17]), "starttime": int(values[19]),
    }


for line in lines:
    if line.startswith("BEGIN_COUNTERS "):
        phase = line.split()[1]
        in_counters = True
        continue
    if line.startswith("END_COUNTERS "):
        completed.add(line.split()[1])
        in_counters = False
        continue
    if line.startswith(("START_TIME ", "END_TIME ")):
        label, value = line.split(" ", 1)
        timestamps[label.lower()] = value
    elif line.startswith("CLK_TCK "):
        clock_ticks = int(line.split()[1])
    elif line.startswith("SAMPLE "):
        row = fields(line)
        row["backlight"] = {}
        samples.append(row)
    elif line.startswith("BACKLIGHT "):
        values = fields(line)
        if samples and values["index"] == samples[-1]["index"]:
            samples[-1]["backlight"][values["path"]] = values["value"]
    elif phase:
        snap = snapshots[phase]
        if in_counters:
            if re.fullmatch(r"[0-9a-f-]{36}", line):
                snap["boot_id"] = line
            elif re.fullmatch(r"\d+\.\d+ \d+\.\d+", line):
                snap["uptime_s"] = float(line.split()[0])
            elif re.match(r"cpu\d* ", line):
                values = line.split()
                snap["cpu"][values[0]] = list(map(int, values[1:]))
            elif line.startswith("PID_STAT "):
                pid, values = process_stat(line[len("PID_STAT "):])
                snap["processes"][pid] = values
        elif line.startswith("ROLE "):
            _, name, pid = line.split()
            snap["roles"].setdefault(name, []).append(int(pid))
        elif line.startswith("BOOT_RECOVERY_COUNTS "):
            snap["boot_recovery_counts"] = fields(line)
        elif line.startswith("LEGACY "):
            values = line.split(maxsplit=2)
            snap["legacy"][values[1]] = values[2] if len(values) == 3 else ""
        elif line.startswith("POWER_STATE "):
            snap["state"].append(line[len("POWER_STATE "):].strip())
        elif line.startswith("FOREGROUND "):
            snap["foreground"].append(line[len("FOREGROUND "):].strip())
        elif line.startswith("PEN_STATE "):
            snap["pen_state"] = line[len("PEN_STATE "):]
        elif "Wake Locks: size=" in line:
            snap["wakelocks"].append(line.strip())
        elif re.search(r"\b[A-Z_]*WAKE_LOCK\b", line):
            snap["wakelocks"].append(line.strip())

if completed != {"start", "end"} or "end_time" not in timestamps:
    raise SystemExit("Capture has not finished; no analysis files written.")
if len(samples) != 61 or [s["index"] for s in samples] != list(range(61)):
    raise SystemExit("Incomplete or nonconsecutive battery sample indices.")
if not clock_ticks or snapshots["start"].get("boot_id") != snapshots["end"].get("boot_id"):
    raise SystemExit("Missing clock tick rate or device rebooted during measurement.")
if any(s["current_ua"] is None or s["voltage_uv"] is None for s in samples):
    raise SystemExit("Missing battery current or voltage.")

for row in samples:
    row["current_ma"] = row["current_ua"] / 1000.0
    row["voltage_v"] = row["voltage_uv"] / 1e6
    row["power_w"] = row["current_ua"] * row["voltage_uv"] / 1e12
    row["temp_c"] = row["temp_dC"] / 10.0 if row["temp_dC"] is not None else None


def integrate(key, selected=samples):
    return sum((a[key] + b[key]) * 0.5 * (b["uptime_s"] - a["uptime_s"])
               for a, b in zip(selected, selected[1:]))


def summarize(selected):
    duration = selected[-1]["uptime_s"] - selected[0]["uptime_s"]
    return {
        "duration_s": duration, "sample_count": len(selected),
        "mean_power_w": integrate("power_w", selected) / duration,
        "mean_current_ma": integrate("current_ma", selected) / duration,
        "min_power_w": min(s["power_w"] for s in selected),
        "max_power_w": max(s["power_w"] for s in selected),
        "sample_median_power_w": statistics.median(s["power_w"] for s in selected),
        "energy_wh": integrate("power_w", selected) / 3600,
        "charge_integrated_mah": integrate("current_ma", selected) / 3600,
    }


power = summarize(samples)
counter_duration = snapshots["end"]["uptime_s"] - snapshots["start"]["uptime_s"]
process_results = []
for pid, before in snapshots["start"]["processes"].items():
    after = snapshots["end"]["processes"].get(pid)
    if not after or before["starttime"] != after["starttime"]:
        continue
    own_ticks = after["utime"] + after["stime"] - before["utime"] - before["stime"]
    child_ticks = after["cutime"] + after["cstime"] - before["cutime"] - before["cstime"]
    roles_start = [r for r, ids in snapshots["start"]["roles"].items() if pid in ids]
    roles_end = [r for r, ids in snapshots["end"]["roles"].items() if pid in ids]
    process_results.append({
        "pid": pid, "comm": after["comm"], "starttime_ticks": after["starttime"],
        "roles_start": roles_start, "roles_end": roles_end,
        "self_ticks": own_ticks, "self_cpu_s": own_ticks / clock_ticks,
        "self_one_core_pct": 100 * own_ticks / clock_ticks / counter_duration,
        "reaped_children_ticks_delta": child_ticks,
        "reaped_children_one_core_pct": 100 * child_ticks / clock_ticks / counter_duration,
    })
process_results.sort(key=lambda r: r["self_ticks"], reverse=True)

# A post-capture read identifies Android Java processes whose comm is simply 'main'.
# Match starttime before attaching a name; do not ascribe reused PIDs to the sample.
identity_path = ROOT / "process_identities.txt"
if identity_path.exists():
    identities = {}
    for line in identity_path.read_text().splitlines():
        match = re.fullmatch(r"IDENTITY pid=(\d+) starttime=(\d+) (.*)", line)
        if match:
            pid, starttime, command = match.groups()
            identities[int(pid)] = (int(starttime), command.strip())
    owner_pid = snapshots["start"]["roles"].get("controller", [None])[0]
    owner_start = snapshots["start"]["processes"].get(owner_pid, {}).get("starttime")
    for result in process_results:
        identity = identities.get(result["pid"])
        if not identity or identity[0] != result["starttime_ticks"]:
            continue
        result["verified_cmdline_after_capture"] = identity[1]
        reader = re.fullmatch(r"(?:/system/bin/)?app_process /system/bin penfix\.InputReader "
                              r"(gesture|tip) /dev/input/event\d+ (\d+) (\d+)", identity[1])
        if reader and (int(reader[2]), int(reader[3])) == (owner_pid, owner_start):
            result["verified_input_reader_role"] = reader[1]

controller_group = [r for r in process_results if "controller" in r["roles_start"]
                    or "verified_input_reader_role" in r]

cpu_before = snapshots["start"]["cpu"]["cpu"]
cpu_after = snapshots["end"]["cpu"]["cpu"]
cpu_delta = [b - a for a, b in zip(cpu_before, cpu_after)]
# guest and guest_nice are already included in user and nice; omit them from total.
cpu_total = sum(cpu_delta[:8])
cpu_idle = cpu_delta[3]
cpu_iowait = cpu_delta[4]
busy_pct = 100 * (cpu_total - cpu_idle - cpu_iowait) / cpu_total

counter_start = samples[0]["charge_uah"]
counter_end = samples[-1]["charge_uah"]
counter_mah = (counter_start - counter_end) / 1000 if counter_start is not None and counter_end is not None else None
counter_values = sorted({s["charge_uah"] for s in samples if s["charge_uah"] is not None})
counter_steps = [b - a for a, b in zip(counter_values, counter_values[1:])]
full_mah = statistics.median(s["full_uah"] for s in samples if s["full_uah"] is not None) / 1000
forecast = None
if all(s["status"] == "Discharging" and s["current_ua"] > 0 for s in samples):
    forecast = {
        "assumption": "Same sampled workload and average battery current; linear capacity approximation only.",
        "full_capacity_mah": full_mah,
        "drain_pct_per_h": 100 * power["mean_current_ma"] / full_mah,
        "full_equivalent_h": full_mah / power["mean_current_ma"],
        "last_capacity_pct": samples[-1]["capacity_pct"],
        "remaining_by_ui_h": full_mah * samples[-1]["capacity_pct"] / 100 / power["mean_current_ma"],
        "remaining_by_counter_h": counter_end / 1000 / power["mean_current_ma"] if counter_end is not None else None,
    }

metadata = {}
for name, snap in snapshots.items():
    metadata[name] = {k: v for k, v in snap.items() if k not in ("processes", "cpu")}
output = {
    "source": "capture.txt", "source_sha256": hashlib.sha256(raw).hexdigest(),
    "timestamps": timestamps, "metadata": metadata,
    "clock_ticks_hz": clock_ticks, "counter_duration_s": counter_duration,
    "cpu_busy_pct_all_cores": busy_pct, "cpu_iowait_pct": 100 * cpu_iowait / cpu_total,
    "power": power, "forecast": forecast,
    "counter_crosscheck": {
        "decrease_mah": counter_mah, "unique_readings": len(counter_values),
        "smallest_observed_step_uah": min(counter_steps) if counter_steps else None,
        "difference_from_integrated_pct": 100 * (counter_mah / power["charge_integrated_mah"] - 1) if counter_mah is not None else None,
    },
    "sample_environment": {
        "statuses": sorted({s["status"] for s in samples}),
        "battery_pct_start": samples[0]["capacity_pct"], "battery_pct_end": samples[-1]["capacity_pct"],
        "temp_c_start": samples[0]["temp_c"], "temp_c_end": samples[-1]["temp_c"],
        "temp_c_range": [min(s["temp_c"] for s in samples), max(s["temp_c"] for s in samples)],
        "backlight_unique_values": sorted({v for s in samples for v in s["backlight"].values()}),
    },
    "process_roles": [r for r in process_results if r["roles_start"] or r["roles_end"]
                      or "verified_input_reader_role" in r],
    "controller_and_input_readers": {
        "pids": [r["pid"] for r in controller_group],
        "self_one_core_pct_total": sum(r["self_one_core_pct"] for r in controller_group),
        "reaped_children_one_core_pct_total": sum(r["reaped_children_one_core_pct"] for r in controller_group),
    },
    "top_surviving_processes": process_results[:20],
    "limitations": [
        "Battery current and voltage report total tablet power, with no module rail attribution.",
        "Two-second sampling cannot resolve short transients or independently calibrate the battery gauge.",
        "Charge-counter updates are coarse and may be delayed; a two-minute delta is only a crosscheck.",
        "Foreground and wake-lock state were observed at endpoints only; brightness was read each sample.",
        "Process CPU includes snapshot/dumpsys overhead; only same PID/starttime processes are compared.",
        "Reaped-child CPU deltas can include work done before the interval; they are reported separately.",
        "New boot observer is installed but not active in this boot; its startup energy was not measured.",
        "Forecast applies to the sampled workload, not standby or guaranteed time until shutdown.",
    ],
}
# Show an optional descriptive tail without substituting it for the complete capture.
tail = [s for s in samples if s["uptime_s"] >= samples[0]["uptime_s"] + 20]
if len(tail) >= 2:
    output["after_first_20s_descriptive_only"] = summarize(tail)

(ROOT / "analysis.json").write_text(json.dumps(output, ensure_ascii=False, indent=2) + "\n")
with (ROOT / "samples.csv").open("w", newline="") as file:
    keys = [k for k in samples[0] if k != "backlight"] + ["backlight_json"]
    writer = csv.DictWriter(file, fieldnames=keys)
    writer.writeheader()
    for s in samples:
        writer.writerow({**{k: v for k, v in s.items() if k != "backlight"},
                         "backlight_json": json.dumps(s["backlight"], sort_keys=True)})
with (ROOT / "process_cpu.csv").open("w", newline="") as file:
    writer = csv.DictWriter(file, fieldnames=list(dict.fromkeys(k for r in process_results for k in r)))
    writer.writeheader()
    writer.writerows(process_results)

report = [
    "# 手写笔修复后的功耗实测", "",
    "当前弹窗和振动已由用户取下、吸附及书写实测确认恢复。",
    "`1.0.13-boot-events` 开机自动恢复补丁已安装，但本次启动仍是旧 launcher；完整重启后的恢复尚未实测。",
    "功能恢复证据见同目录上级 `pen_reboot_38919/repair_notes.md` 和 `user_verification.json`。", "",
    f"记录时间：{timestamps['start_time']} — {timestamps['end_time']}。",
    f"电池采样 {len(samples)} 点，实际跨度 {power['duration_s']:.2f} s；CPU 计数跨度 {counter_duration:.2f} s。",
    f"两端 boot_id 均为 `{metadata['start']['boot_id']}`；控制器与原生 BLE 的 PID/starttime 一致。", "",
    "## 整机电池侧测量", "",
    "| 指标 | 结果 |", "| --- | ---: |",
    f"| 时间加权平均功率 | {power['mean_power_w']:.3f} W |",
    f"| 采样点功率中位数 | {power['sample_median_power_w']:.3f} W |",
    f"| 记录到的单点范围 | {power['min_power_w']:.3f}–{power['max_power_w']:.3f} W |",
    f"| 时间加权平均电流 | {power['mean_current_ma']:.1f} mA |",
    f"| 本次积分耗电量 | {power['charge_integrated_mah']:.2f} mAh / {power['energy_wh']:.4f} Wh |",
    f"| 电池显示 | {samples[0]['capacity_pct']}% → {samples[-1]['capacity_pct']}% |",
    f"| 温度范围 | {output['sample_environment']['temp_c_range'][0]:.1f}–{output['sample_environment']['temp_c_range'][1]:.1f} °C |",
    f"| 全核 CPU busy | {busy_pct:.2f}% |", "",
    "全部电池样本为 `Discharging`，两端均亮屏且未接外部供电。前台从桌面切到微信；",
    f"背光原始控制值范围为 {min(output['sample_environment']['backlight_unique_values'])}–{max(output['sample_environment']['backlight_unique_values'])}，未固定亮度。",
    "因此这是一次日常操作场景的整机样本，不能与旧 B 站视频样本作受控前后比较，也不是待机功耗。",
    "旧样本可比性由 `prior_comparison.md` 单独说明。", "",
    "## 手写笔相关进程", "",
    "下列百分比均以一个 CPU 核为 100%；没有把它解释为功率比例。",
    "仅比较两端均存在且 starttime 相同的进程，补充 cmdline 同样经过 starttime 校验。", "",
    "| 角色 | PID | 自身 CPU | 新增已回收子进程 CPU |",
    "| --- | ---: | ---: | ---: |",
]
labels = {"controller": "控制器", "native_ble": "原生 BLE 服务", "launcher": "模块启动脚本", "sampler": "采样脚本"}
for r in output["process_roles"]:
    label = labels.get(r["roles_start"][0], r["roles_start"][0]) if r["roles_start"] else "输入读取器 " + r["verified_input_reader_role"]
    report.append(f"| {label} | {r['pid']} | {r['self_one_core_pct']:.4f}% | {r['reaped_children_one_core_pct']:.4f}% |")
report += [
    "",
    f"控制器加两个已确认归属的输入读取器，自身 CPU 合计 {output['controller_and_input_readers']['self_one_core_pct_total']:.4f}% 一核等效。",
    "已回收子进程计数可能包含窗口前工作，故单独列出，避免与其他进程重复相加。",
    "采样脚本的子进程 CPU 包含启动进程、读取信息和 dumpsys 的成本；采样本身会扰动负载，无法从整机瓦数中精确扣除。",
    "端点均未发现 boot observer/helper，旧 Hall 与 haptic 服务均 `stopped`。",
    "本次笔状态两端为 DOCKED、link=5、phase=IDLE；线圈控制值从 1/1 变为 0/0。",
    "唤醒锁端点记录：", "",
    "```text",
    *[name + ': ' + '; '.join(metadata[name]['wakelocks']) for name in ('start', 'end')],
    "```", "",
    "## 条件续航预测", "",
    "使用采样中 `charge_full` 的中位数作为容量。", "",
    r"\[P_i=\frac{I_{\mu A,i}V_{\mu V,i}}{10^{12}},\qquad \bar P\approx\frac{1}{T}\sum_i\frac{P_i+P_{i+1}}{2}(t_{i+1}-t_i)\]", "",
    r"\[\mathrm{CPU}_{\text{一核}}\%=100\frac{\Delta(utime+stime)}{HZ\,\Delta t}\]", "",
    r"\[\mathrm{耗电速率}\approx100\frac{\bar I_{\mathrm{mA}}}{C_{\mathrm{mAh}}}\ \%/\mathrm h,\qquad t_{\mathrm{剩余}}\approx\frac{fC}{\bar I}\]", "",
]
if forecast:
    report += [
        f"代入平均电流 {power['mean_current_ma']:.1f} mA、容量 {full_mah:.0f} mAh：约 **{forecast['drain_pct_per_h']:.1f}%/小时**。",
        f"保持这段负载，满电线性等效约 {forecast['full_equivalent_h']:.1f} 小时；当前显示 {forecast['last_capacity_pct']}% 对应约 **{forecast['remaining_by_ui_h']:.1f} 小时**。",
        f"改用最后一次 charge_counter 的余量，约 {forecast['remaining_by_counter_h']:.1f} 小时。",
    ]
report += [
    "这些是短窗口、恒定平均电流的线性估计；未来亮度、应用、信号及电压变化都会改变结果。", "",
    f"电流积分为 {power['charge_integrated_mah']:.2f} mAh；charge_counter 下降 {counter_mah:.2f} mAh，后者高 {output['counter_crosscheck']['difference_from_integrated_pct']:.1f}%。",
    "电量计有离散更新和延迟，故这次交叉检查不足以做精确校准；两分钟跨过显示百分比边界，也不能把显示减少 1% 直接外推为每小时减少 30%。", "",
    "## 新事件补丁的功耗边界", "",
    "新观察器只在启动阶段接收蓝牙/文件事件，合并密集事件；满足 READY、归属失效或约 180 秒期限后退出。",
    "代码没有周期性查询或 WakeLock；存在少量仅用于已满足恢复条件后的延迟检查。",
    "这次没有激活新观察器，所以只能确认当前没有其常驻进程，不能量化它下一次启动的能耗，也不能声称补丁降低了整机多少瓦。",
    "设计上额外工作集中在启动阶段；启动能量需要下一次启动实际测量，再按两次启动之间的时长摊销。", "",
    "## 数据与方法来源", "",
    "- `capture.txt`、`samples.csv`：sysfs 电池数据与逐点时间；`analysis.json`：积分及预测结果。",
    "- `process_cpu.csv`、`process_identities.txt`：/proc 计数与补充进程身份；`getconf CLK_TCK=100`。",
    "- `capture.stderr.txt` 中一次短命进程 `/proc/15190/stat` 消失；不影响上述已匹配的手写笔进程。",
    "- `analyze_capture.py` 可在本地重算全部结果，不访问设备。",
    "- Linux power_supply 单位说明：https://docs.kernel.org/power/power_supply_class.html",
    "- Linux /proc/PID/stat 字段说明：https://man7.org/linux/man-pages/man5/proc_pid_stat.5.html",
    "",
]
(ROOT / "report.md").write_text("\n".join(report), encoding="utf-8")

print(json.dumps({k: output[k] for k in ("timestamps", "power", "forecast", "counter_crosscheck",
                 "sample_environment", "counter_duration_s", "cpu_busy_pct_all_cores", "process_roles")},
                 ensure_ascii=False, indent=2))
