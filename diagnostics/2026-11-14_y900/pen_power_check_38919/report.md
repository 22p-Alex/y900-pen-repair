# 手写笔修复后的功耗实测

当前弹窗和振动已由用户取下、吸附及书写实测确认恢复。
`1.0.13-boot-events` 开机自动恢复补丁已安装，但本次启动仍是旧 launcher；完整重启后的恢复尚未实测。
功能恢复证据见同目录上级 `pen_reboot_38919/repair_notes.md` 和 `user_verification.json`。

记录时间：2026-11-14T16:40:27+0800 — 2026-11-14T16:42:44+0800。
电池采样 61 点，实际跨度 126.04 s；CPU 计数跨度 130.79 s。
两端 boot_id 均为 `40bfdcc3-681f-4ce7-affe-7fc870984d25`；控制器与原生 BLE 的 PID/starttime 一致。

## 整机电池侧测量

| 指标 | 结果 |
| --- | ---: |
| 时间加权平均功率 | 5.023 W |
| 采样点功率中位数 | 4.136 W |
| 记录到的单点范围 | 2.971–17.996 W |
| 时间加权平均电流 | 1312.5 mA |
| 本次积分耗电量 | 45.95 mAh / 0.1759 Wh |
| 电池显示 | 47% → 46% |
| 温度范围 | 32.0–33.0 °C |
| 全核 CPU busy | 19.94% |

全部电池样本为 `Discharging`，两端均亮屏且未接外部供电。前台从桌面切到微信；
背光原始控制值范围为 1529–1819，未固定亮度。
因此这是一次日常操作场景的整机样本，不能与旧 B 站视频样本作受控前后比较，也不是待机功耗。
旧样本可比性由 `prior_comparison.md` 单独说明。

## 手写笔相关进程

下列百分比均以一个 CPU 核为 100%；没有把它解释为功率比例。
仅比较两端均存在且 starttime 相同的进程，补充 cmdline 同样经过 starttime 校验。

| 角色 | PID | 自身 CPU | 新增已回收子进程 CPU |
| --- | ---: | ---: | ---: |
| 控制器 | 8279 | 0.7952% | 0.2217% |
| 采样脚本 | 15754 | 0.5734% | 7.2406% |
| 输入读取器 gesture | 19039 | 0.0153% | 0.0000% |
| 输入读取器 tip | 8353 | 0.0153% | 0.0000% |
| 原生 BLE 服务 | 6645 | 0.0076% | 0.0000% |
| 模块启动脚本 | 3844 | 0.0000% | 0.0000% |

控制器加两个已确认归属的输入读取器，自身 CPU 合计 0.8258% 一核等效。
已回收子进程计数可能包含窗口前工作，故单独列出，避免与其他进程重复相加。
采样脚本的子进程 CPU 包含启动进程、读取信息和 dumpsys 的成本；采样本身会扰动负载，无法从整机瓦数中精确扣除。
端点均未发现 boot observer/helper，旧 Hall 与 haptic 服务均 `stopped`。
本次笔状态两端为 DOCKED、link=5、phase=IDLE；线圈控制值从 1/1 变为 0/0。
唤醒锁端点记录：

```text
start: Wake Locks: size=0
end: Wake Locks: size=1; PARTIAL_WAKE_LOCK                 'bluetooth_timer' ACQ=-381ms (uid=1002 isFrozen=false isAttributedUidCached=false pid=5479 powerGroupId=0)
```

## 条件续航预测

使用采样中 `charge_full` 的中位数作为容量。

\[P_i=\frac{I_{\mu A,i}V_{\mu V,i}}{10^{12}},\qquad \bar P\approx\frac{1}{T}\sum_i\frac{P_i+P_{i+1}}{2}(t_{i+1}-t_i)\]

\[\mathrm{CPU}_{\text{一核}}\%=100\frac{\Delta(utime+stime)}{HZ\,\Delta t}\]

\[\mathrm{耗电速率}\approx100\frac{\bar I_{\mathrm{mA}}}{C_{\mathrm{mAh}}}\ \%/\mathrm h,\qquad t_{\mathrm{剩余}}\approx\frac{fC}{\bar I}\]

代入平均电流 1312.5 mA、容量 12485 mAh：约 **10.5%/小时**。
保持这段负载，满电线性等效约 9.5 小时；当前显示 46% 对应约 **4.4 小时**。
改用最后一次 charge_counter 的余量，约 4.5 小时。
这些是短窗口、恒定平均电流的线性估计；未来亮度、应用、信号及电压变化都会改变结果。

电流积分为 45.95 mAh；charge_counter 下降 55.00 mAh，后者高 19.7%。
电量计有离散更新和延迟，故这次交叉检查不足以做精确校准；两分钟跨过显示百分比边界，也不能把显示减少 1% 直接外推为每小时减少 30%。

## 新事件补丁的功耗边界

新观察器只在启动阶段接收蓝牙/文件事件，合并密集事件；满足 READY、归属失效或约 180 秒期限后退出。
代码没有周期性查询或 WakeLock；存在少量仅用于已满足恢复条件后的延迟检查。
这次没有激活新观察器，所以只能确认当前没有其常驻进程，不能量化它下一次启动的能耗，也不能声称补丁降低了整机多少瓦。
设计上额外工作集中在启动阶段；启动能量需要下一次启动实际测量，再按两次启动之间的时长摊销。

## 数据与方法来源

- `capture.txt`、`samples.csv`：sysfs 电池数据与逐点时间；`analysis.json`：积分及预测结果。
- `process_cpu.csv`、`process_identities.txt`：/proc 计数与补充进程身份；`getconf CLK_TCK=100`。
- `capture.stderr.txt` 中一次短命进程 `/proc/15190/stat` 消失；不影响上述已匹配的手写笔进程。
- `analyze_capture.py` 可在本地重算全部结果，不访问设备。
- Linux power_supply 单位说明：https://docs.kernel.org/power/power_supply_class.html
- Linux /proc/PID/stat 字段说明：https://man7.org/linux/man-pages/man5/proc_pid_stat.5.html
