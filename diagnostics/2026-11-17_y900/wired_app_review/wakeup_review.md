# Y900 两小时应用测试结束后的唤醒/休眠核查

## 边界与样本

- 正式 boot：`066ec023-b576-47c0-a618-7eda20cf796d`。
- App 归档的 `phase_end` 与 `run_end` 均为墙时间 `2026-11-17 01:39:12`、`BOOTTIME=12853 s`。三段时间线依次为哔哩哔哩、抖音、GoodNotes，各约 40 分钟。
- raw 归档共 584 个 sample（seq 0–583），`failed_samples=0`。分界后的状态样本为 seq 130–583，共 454 个。
- seq 129（`BOOTTIME=12841.927 s`, 01:39:00）仍为 `Awake`；seq 130（`BOOTTIME=12902.423 s`, 01:40:01）已为 `Asleep`。其后 `last_global_sleep_boottime_ms=12853434`，即 `12853.434 s`，比测试结束边界晚约 0.434 s；之后 `last_global_wake_boottime_ms` 一直保持 `5494090 ms`。因此采样到的唯一状态迁移是分界处的 `Awake -> Asleep`。

## 可用性

| 诊断段 | 分界后可用性 | seq / BOOTTIME 范围 | 备注 |
|---|---:|---|---|
| `POWER` | 30/30 非空 | seq 135–570，`13213.950–40073.561 s` | 约每 15 个 raw sample 一次 |
| `DEVICEIDLE` | 30/30 非空 | seq 135–570 | 与 `POWER` 同步 |
| `SENSORS` | 30/30 非空 | seq 135–570 | 与 `POWER` 同步 |
| `WAKEUP_SOURCES` | 91/91 非空 | seq 130–580，`12902.423–40691.161 s` | 每 5 个 raw sample 一次 |
| `SUSPEND_STATS` | 91/91 非空 | seq 130–580 | 每 5 个 raw sample 一次 |
| `INTERRUPTS` | 91/91 非空 | seq 130–580 | 每 5 个 raw sample 一次；每份约 308 行 |

所有成员均有成功样本记录；上述各段没有空段，也没有在区间中新增或消失的 wakeup source（首尾均为 120 个，名称和 id 一致，增量无负值）。

## 状态结论

- 454/454 个分界后端点均为 `Asleep`，未再采样到 `Awake`。但这是稀疏状态采样，不能把“采样到 Asleep”解释为 100% 时间内处于内核睡眠。
- 30/30 个 `DEVICEIDLE` 快照都是 `mState=ACTIVE mLightState=ACTIVE`；最后一次详细快照为 seq 570（`BOOTTIME=40073.561 s`, 09:12:52），仍不是 Deep Idle。seq 583 的最终 raw sample（`BOOTTIME=40869.016 s`, 09:26:07）仍为 `Asleep`，但其后约 795 s 没有新的 `DEVICEIDLE` 快照，因此不能声称知道最终毫秒时刻的 DeviceIdle 内部状态；从全部可得快照看，没有任何进入 IDLE 的迹象。
- 若用现有 `analyze.py` 的时钟假设，令 `Δsuspend = Δ(BOOTTIME - MONOTONIC)`，seq 130 的偏移约为 `-494.5 ns`，seq 583 约为 `-677.0 ns`，累计变化仅 `-182.5 ns`；所有相邻区间均未出现大于 10 ms 的偏移增长。因此该证据不支持发生过内核 suspend。
- `SUSPEND_STATS` 从 seq 130 到 seq 580 的 `success` 为 `0 -> 0`，`fail` 为 `0 -> 0`；各 `failed_*` 子项也全为 0，`last_failed_step/dev` 为空。与上一项一致，归档中没有成功 suspend 或失败 suspend 的记录。该窗口覆盖 `27788.738 s`（7 h 43 min 8.7 s）。

## Wakeup source 增量

增量窗口为 seq 130（`BOOTTIME=12902.423 s`）到 seq 580（`40691.161 s`）。表按 `total_time_ms` 增量排序。归档字段是 `event_count / wakeup_count / active_count / total_time_ms / prevent_suspend_time_ms`，没有单独的 `prevent_suspend_count` 字段；表中 `PS Δ` 是 `prevent_suspend_time_ms`。

| wakeup id | source | total_time Δ ms | event Δ | wakeup Δ | active_count 末值（Δ） | PS Δ ms |
|---:|---|---:|---:|---:|---:|---:|
| 29 | `a600000.ssusb` | 27,788,077 | 0 | 0 | 1（0） | 0 |
| 44 | `charge_wakelock` | 4,339,326 | 0 | 0 | 3（0） | 0 |
| 92 | `qcom_rx_wakelock` | 1,531,916 | 958,131 | 0 | 28,000（+19,692） | 0 |
| 20 | `898000.qcom,qup_uart` | 90,048 | 204 | 0 | 5,551（+204） | 0 |
| 55 | `hal_bluetooth_lock` | 82,882 | 204 | 0 | 5,597（+204） | 0 |
| 62 | `[timerfd]` | 18,865 | 926 | 0 | 1,356（+926） | 0 |
| 49 | `soc:qcom,pmic_glink:qcom,battery_charger` | 14,084 | 281 | 0 | 513（+281） | 0 |
| 63 | `NETLINK` | 13,716 | 562 | 0 | 2,746（+562） | 0 |
| 48 | `battery` | 4,971 | 281 | 0 | 514（+281） | 0 |
| 71 | `[timerfd]` | 4,871 | 550 | 0 | 788（+550） | 0 |

全部 120 个 source 的 `wakeup_count` 和 `prevent_suspend_time_ms` 增量均为 0。这里的 `total_time`、`event_count` 和 `active_count` 是活动/计数证据，不是唤醒事件数，更不是耗电或因果归因。

## 有来源的候选线索

1. **USB wakeup source 持续活动。** `a600000.ssusb` 的 `active_count` 在首尾均为 1，`total_time_ms` 增加 27,788,077 ms，几乎等于整个 27,788,738 ms 的统计窗口；这不是 `wakeup_count`。它与有线供电状态同时存在，具体是否阻止 suspend 应由主代理结合 USB 电耗链路判断。
2. **分界后短窗口内 `qcom_rx_wakelock` 大幅跳变。** seq 130 -> 135 的约 311.5 s 内，`event_count` 增加 860,475，`total_time_ms` 增加 310,554；但其 `wakeup_count` 始终为 0。全窗口的 958,131 次 event 增量主要集中在这个窗口。记录只能定位到 source，不能从流量或 App 归属上证明因果。
3. **测试结束后仍有零散 userspace partial wake lock。** 30 个 `POWER` 快照中有 3 个持有 partial lock：seq 135 为 `VFS:Maintenance`（uid 10343，归档 `packages_uid.txt` 对应 `com.tencent.mm`）；seq 165 为 ART `BackgroundDexoptJobService`（uid 1000）；seq 345 为两个 GMS scheduler job（uid 10288）。其余 27 个快照 `Wake Locks: size=0`。这些是点采样，只能说明当时存在活动，不能单独解释整晚无 suspend。
4. **App 传感器活动在边界处停止。** seq 135 的 SENSORS 中，`icm4x6xa Accelerometer Non-wakeup` 最后事件时间为 `12853.380 s`，紧贴测试结束；之后未见新的加速度事件。Ambient Light 仍在产生非 wakeup 事件，Proximity、wakeup_aon、Hall 等 wakeup sensor 仍有连接，但仅凭“已连接”不能算发生唤醒。

## 局限

- 60 s 名义采样只能观察端点；分界后的首个 wakeup/suspend 统计点是 seq 130，距边界约 49.4 s，统计尾部止于 seq 580，距最终 sample 约 177.9 s。
- `Asleep` 是 Android/PowerManager 状态，不等于 kernel suspend、DeviceIdle 或 100% 睡眠。唤醒源计数不能直接换算为耗电，也不能直接证明某个 App 导致了唤醒。
- 本报告只核查两份归档和既有 `analyze.py`；未执行 ADB，未分析 USB 功率积分或 App 间比较。
