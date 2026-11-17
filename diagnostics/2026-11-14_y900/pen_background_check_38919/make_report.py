#!/usr/bin/env python3
import json
import re
from pathlib import Path
ROOT = Path(__file__).resolve().parent
a = json.loads((ROOT / "analysis.json").read_text())
b = json.loads((ROOT / "followup_analysis.json").read_text())
assert len(a["windows"]) == 4 and len(a["environments"]) == 5
assert all(p["same_instance"] for p in a["module_summary"])
assert all(b["memory"][str(p["pid"])]["same_as_primary_capture"] for p in a["module_summary"])
proc = {p["pid"]: p for p in a["top_processes"]}
pen_ids = (8279, 8353, 19039, 3844)
pen_pss = sum(b["memory"][str(pid)]["pss_mib"] for pid in pen_ids)
pen_swap = sum(b["memory"][str(pid)]["swap_pss_mib"] for pid in pen_ids)
pen_cpu = sum(p["self_one_core_pct"] for p in a["module_summary"] if p["pid"] in pen_ids)
qq = next(p for p in b["owner_cpu"] if p["pid"] == 12095)
gif = [t for t in b["top_threads"] if t["pid"] == 12095 and t["name"] == "GifRenderingExe"]
gif_cpu = sum(t["self_one_core_pct"] for t in gif)
gif_share = 100 * gif_cpu / qq["self_one_core_pct"]
assert len(gif) == 4 and 0 <= gif_share <= 100
available = [e["memory_kib"]["MemAvailable"] / 1024**2 for e in a["environments"]]
states = {}
state_lines = []
for suffix in ("start", "end"):
    states[suffix] = {}
    text = (ROOT / ("activity_processes_" + suffix + ".txt")).read_text()
    for block in re.split(r"(?=^  \*APP\* UID )", text, flags=re.M):
        head = block.splitlines()[0] if block else ""
        match = re.search(r"ProcessRecord\{[^}]* (\d+):", head)
        if not match or int(match[1]) not in (12095, 24350, 26529, 6645):
            continue
        pid = int(match[1])
        data = {}
        for key in ("curProcState", "cached", "isPendingFreeze", "isFrozen", "foregroundActivities"):
            value = re.search(r"\b" + key + r"=([^\s)]+)", block)
            data[key] = value[1] if value else None
        states[suffix][pid] = data
        state_lines.append(suffix + " " + head)
        state_lines.extend(x for x in block.splitlines()[1:] if len(x) < 550 and re.search(r"curProcState=|oom adj:|cached=|lastTopTime=|isPendingFreeze=|foregroundActivities=|ruleTargetAdj=", x))
(ROOT / "process_state_summary.txt").write_text("\n".join(state_lines) + "\n")
(ROOT / "process_state_summary.json").write_text(json.dumps(states, ensure_ascii=False, indent=2) + "\n")
def link(name):
    return "[" + name + "](" + str(ROOT / name) + ")"
report = [
    "# 后台占用与异常检查", "",
    "**发现 QQ 后台持续 GIF 相关线程活动，值得优先排查。手写笔模块未发现明显运行异常。**",
    f"主采样：{a['timestamps']['start_time']}—{a['timestamps']['end_time']}，四段 CPU 窗口共 {a['duration_s']:.2f} 秒。",
    f"线程复查：{b['thread_metadata']['start_time']}—{b['thread_metadata']['end_time']}，计数间隔 {b['thread_duration_s']:.2f} 秒。",
    f"内存复查：{b['memory_metadata']['start_time']}—{b['memory_metadata']['end_time']}；均为同一 boot。", "",
    "## 手写笔后台", "",
    "现有一个控制器、两个输入读取器、等待中的启动 shell，没有重复控制器或孤立读取器；未发现 boot observer/helper。",
    f"上述模块进程自身 CPU 合计 **{pen_cpu:.3f}% 单核等效**；最新常驻 smaps PSS 共 **{pen_pss:.1f} MiB**，另有 **{pen_swap:.1f} MiB SwapPSS** 逻辑换出数据。",
    "控制器四段约 0.25%–0.34% 一核等效，两个读取器和原生 BLE 在主窗口均没有新增自身 CPU tick。", "",
    "| 进程 | PID | 自身单核 CPU | 主采样 PSS 起点→终点 | 后续 PSS | 句柄数起点→终点→后续 |",
    "| --- | ---: | ---: | ---: | ---: | ---: |",
]
labels = {8279: "控制器", 8353: "笔尖读取器", 19039: "手势读取器", 3844: "启动 shell", 6645: "原生 BLE"}
for p in a["module_summary"]:
    m = b["memory"][str(p["pid"])]
    report.append(f"| {labels[p['pid']]} | {p['pid']} | {p['self_one_core_pct']:.3f}% | {p['pss_mib_start']:.2f}→{p['pss_mib_end']:.2f} MiB | {m['pss_mib']:.2f} MiB | {p['fd_start']}→{p['fd_end']}→{m['fd_count']} |")
report += [
    "",
    "控制器 PSS 50.45→52.81→50.56 MiB，没有持续上涨；控制器及两读取器线程数一直为 30/13/13。",
    "原生 BLE 线程数 19→20，句柄一直为 119；一条线程增加不足以证明泄漏。",
    "关键 PID/starttime 均未改变，笔连接 link=5、DOCKED、IDLE，线圈输出 0/0；旧 Hall/haptic 服务均停止。",
    "主观察期 controller、launcher 和原生状态日志均零字节增长，没有重连重试刷屏或新初始化错误。",
    "旧日志中的 IBluetoothManager NPE 与 Pen identity mismatch 属于历史启动失败，当前真实 PID 6645 已有 READY。", "",
    "## QQ 的可疑后台 GIF 工作", "",
    f"QQ 主采样自身平均 **{proc[12095]['self_one_core_pct_over_full_window']:.2f}% 单核 CPU**，四段约 6.39%–7.27%。",
    "五次前台快照均为 UU 远程；QQ 两端为服务进程 curProcState=10、cached=false，lastTopTime 由约 5 分钟前变为约 7 分钟前。",
    f"后续 QQ 复查为 **{qq['self_one_core_pct']:.2f}% 单核 CPU**，四条 GifRenderingExe 合计 {gif_cpu:.2f}%，占 QQ 自身 CPU 的 **{gif_share:.1f}%**。",
    "线程名和计数强烈指向 GIF 相关工作；没有获取调用栈，所以结论是疑似后台动图渲染没有暂停。", "",
    "| TID | 名称 | 单核 CPU |", "| --- | --- | ---: |",
]
for t in gif:
    report.append(f"| {t['tid']} | {t['name']} | {t['self_one_core_pct']:.3f}% |")
report += [
    "",
    "QQ 的 MSF 消息推送锁在三个快照中分别持有约 3.8/2.4/1.3 秒，是多次短暂获取，与四条 GIF 线程的 CPU 来源不同。",
    "可通过关闭当前聊天中的动图、收起动态表情页面或结束 QQ 会话后再测，验证 GIF 工作是否停止。", "",
    "## 其他应用与系统", "",
    f"Goodnotes 主窗口约 **{proc[24350]['self_one_core_pct_over_full_window']:.2f}% 单核 CPU**，后续仍约 2.02%。",
    "它为 cached=true、curProcState=16、isPendingFreeze=true、isFrozen=false；ColorOS 同时标记 virtualFreeze=true，虚拟冻结不能等同于内核已停止调度。",
    "主要活跃的是主线程及未细分命名的应用线程；本次未定位到明确异常循环或手写笔模块调用栈。",
    "cached_apps_freezer=device_default，device_config use_freezer 未明确设置，不能据此断言全局冻结被关闭。",
    f"UU 远程为前台 TOP，平均 {proc[26529]['self_one_core_pct_over_full_window']:.2f}% 一核 CPU。",
    "五次快照都有其 WorkSource 的亮屏及 AudioMix 音频锁，持续约 5–7 分钟，与前台远程会话相符。",
    "没有观察到以笔模块为持有者的长期 framework 唤醒锁；一次 bluetooth_timer 持有约 200 ms。", "",
    "| 主进程 | 单核 CPU，主窗口 | 后续 smaps 常驻 PSS | 后续 SwapPSS |",
    "| --- | ---: | ---: | ---: |",
]
for pid, label in ((12095, "QQ"), (24350, "Goodnotes"), (26529, "UU 远程")):
    m = b["memory"][str(pid)]
    report.append(f"| {label} | {proc[pid]['self_one_core_pct_over_full_window']:.2f}% | {m['pss_mib']:.1f} MiB | {m['swap_pss_mib']:.1f} MiB |")
report += [
    "",
    "应用内存表只列指定进程的 smaps 常驻 PSS，不包含其他子进程或未映射进地址空间的硬件/GPU 缓冲，与 dumpsys 内存汇总不能直接混用。",
    f"全机 MemAvailable **{min(available):.2f}–{max(available):.2f} GiB**，全核 CPU busy 8.83%–11.07%；内存 PSI some avg10 最高 0.02%。",
    "窗口无新增内核 oom_kill，也没有严重内存等待；dumpsys meminfo 的 RAM 状态为 normal。",
    "zram 实际压缩存储约 1.4 GiB，逻辑换出数据约 4.6 GiB；SwapPSS 不能当成同量的 RAM。",
    "logcat crash 缓冲为空，ActivityManager 明确报告本次开机没有 ANR。", "",
    "## 计算与边界", "",
    r"\[\mathrm{CPU}_{\text{一核}}\%=100\frac{\Delta(utime+stime)}{HZ\,\Delta t},\qquad HZ=100\]",
    "",
    f"同一线程窗口 QQ GIF 占比 = {gif_cpu:.4f}/{qq['self_one_core_pct']:.4f} × 100 = {gif_share:.2f}%。",
    "进程/线程校验了 PID/TID 与 starttime，已回收子进程 CPU 在 CSV 单列；采样与 dumpsys 自身会产生开销。",
    "PSS 按比例分摊共享驻留页，RSS 不能跨进程简单相加；CPU 百分比不能直接换成模块毫瓦数。",
    "短测不能排除持续数小时才出现的泄漏；没有息屏或退出 UU/QQ 的对照，尚未验证会话结束后的锁释放及 GIF 的独立电池功率。", "",
    "## 数据与方法来源", "",
    "- 主采样：" + link("capture.txt") + "、" + link("analysis.json") + "、" + link("process_cpu_windows.csv") + "。",
    "- 应用状态：" + link("process_state_summary.txt") + "、" + link("process_state_summary.json") + "。",
    "- 线程及内存：" + link("followup.txt") + "、" + link("memory_followup.txt") + "、" + link("followup_analysis.json") + "。",
    "- 日志与全机内存：" + link("pen_logs_end.txt") + "、" + link("crash_log.txt") + "、" + link("system_meminfo.txt") + "。",
    "- 本地重算：" + link("analyze_capture.py") + "、" + link("analyze_followup.py") + "、" + link("make_report.py") + "。",
    "- [Linux /proc/PID/stat 字段](https://man7.org/linux/man-pages/man5/proc_pid_stat.5.html)。",
    "- [Linux PSS 与 SwapPSS](https://docs.kernel.org/filesystems/proc.html)。",
    "- [Linux PSI 内存压力](https://docs.kernel.org/accounting/psi.html)。", "",
]
(ROOT / "report.md").write_text("\n".join(report), encoding="utf-8")
print(json.dumps({"duration_s": a["duration_s"], "module_single_core_cpu_pct": pen_cpu,
                  "module_resident_pss_mib": pen_pss, "module_swap_pss_mib": pen_swap,
                  "qq_gif_threads": len(gif), "qq_gif_share_of_qq_cpu_pct": gif_share,
                  "available_gib_range": [min(available), max(available)]}, indent=2))
