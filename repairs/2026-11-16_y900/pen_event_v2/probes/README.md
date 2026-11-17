# Y900 手写笔事件驱动：只读实机验收工具

目标设备为 Lenovo Y900 / TB522FU，移植 ColorOS 17（OPD2511、SDK 37、sun），笔地址 `DC:EB:4D:06:AC:79`。本交付**没有执行任何 adb 命令或设备发现**，没有实机结果；已知的控制器事实来自任务说明。不要把本文的验收条件当成已通过的结论。

## 安全范围与离线入口

`collect.py` 默认为干跑；必须同时指定 `--execute --serial SERIAL` 才执行。`--dry-run` 始终优先，不调用 adb，连 `adb devices` 也不调用。采集只读 `/proc`、`/sys`、系统属性、`dumpsys`，或注册接收器并等待通知；**不重启、不配对/解绑、不改名、不启停蓝牙/服务、不修改设置、不写模块或 sysfs**。取笔、吸笔、按屏幕电源键、插拔充电器是测试者的物理动作，不由脚本执行。为覆盖某广播而修改蓝牙设置不在本测试范围内。

设备端仅在需要探针时创建 `/data/local/tmp/pen_event_v2_<随机ID>` 独立目录，写入 dex/可执行文件；`trap` 自动清理。快照模式无设备端临时文件。主机日志/构建产物全部留在本 `probes/` 内；执行日志使用排他创建，避免覆盖。网络访问或 adb 失败时不自动修复、不等待设备、不重试连接。

```sh
cd /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/probes
./collect.py --dry-run
./collect.py --dry-run --serial SERIAL --mode hall --label pickup --window 20
./collect.py --dry-run --serial SERIAL --mode events --window 120
./collect.py --dry-run --serial SERIAL --mode suspend --label pickup --window 60
./collect.py --dry-run --serial SERIAL --mode property --window 120
./build.py --dry-run
```

未来重新接上设备后，将下文命令的 `SERIAL` 换为实际序列号，再执行。root 的实际参数数组严格为：

```text
[/Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb,
 -s, SERIAL, shell, "su -c 'sh -s'"]
```

也就是如下形式，整个远程命令是**一个参数**，脚本通过 stdin 传入：

```sh
/Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb -s SERIAL shell "su -c 'sh -s'" <<'REMOTE'
getprop init.svc.c17fix_pen_hall
cat /sys/kernel/uevent_seqnum
REMOTE
```

中断导致 trap 未运行时，先从执行日志找出准确的随机目录名，仅清理那个目录，不使用通配符，不清理其他人的临时文件：

```sh
/Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb -s SERIAL shell "su -c 'sh -s'" <<'REMOTE'
rm -rf -- /data/local/tmp/pen_event_v2_REPLACE_WITH_EXACT_ID
REMOTE
```

`suspend` 使用两个分别带 `_suspend_before`、`_suspend_after` 后缀的目录，也在各自 shell 退出时清理。

## 先准备实际探针

快照采集无需 SDK。`hall` / `events` 使用 `src/PenEventProbe.java` 经 d8 编译后的 dex；`property` 使用 `src/property_wait.c` 的 arm64 Android 可执行文件。当前本机未找到 Android SDK/NDK，因此**未宣称这些源码已通过 Android 编译或实机执行**。`evidence/local-dry-run.txt` 记录的是离线计划、语法与约束检查，不是硬件验收。

使用已有 SDK（android.jar API 33 以上，建议 37）和 NDK 工具链，路径按本机实际安装位置填写。构建脚本不下载工具，不安装组件，不写本目录以外的位置：

```sh
./build.py --only java --android-jar /ABS/SDK/platforms/android-37/android.jar --d8 /ABS/SDK/build-tools/VERSION/d8
./build.py --only native --ndk-clang /ABS/NDK/toolchains/llvm/prebuilt/HOST/bin/aarch64-linux-android26-clang
```

产物为 `build/event-probe.dex` 和 `build/property-wait`。Java 的反射只用于取得 app_process 的 Context；广播订阅使用普通的 `Context.registerReceiver` API。若 ROM 拒绝 Context 获取、注册、权限或原生执行，记录 `OBSERVER_FAILED` / `REGISTER_FAILED`，**不能推断硬件或广播机制不可用**。app_process 探针以 su 的 UID/SELinux 域运行，测的是现有 root 控制器的可行性，不证明无权限第三方 APK 也能接收。

## 统一结论词与验收边界

| 结论 | 必须有的证据 | 对实现的影响 |
|---|---|---|
| `EVENT_CAPABLE` | 已实际发生、已独立确认的状态变化，目标观察者在允许延迟内收到相关事件，两方向/相关场景都覆盖 | 可以用事件作为主路径；仍须满足初始快照、错误恢复、必要的补读条件 |
| `FALLBACK_REQUIRED` | 独立证实状态改变，但目标通知缺失，或事件定义不能代表业务状态，或已观察到丢包/监听失效 | 保留按条件补读/健康兜底，或改用另一个已验收的通知源 |
| `NOT_OBSERVED` | 测试窗口内未发生该类状态变化 | 未验证，不能将“无日志”解释为不可用或可靠 |
| `INCONCLUSIVE` / `OBSERVER_FAILED` | 权限拒绝、探针出错、真实 suspend 未证实、状态来源不清等 | 修正观测条件后再验收；取消兜底条件尚不满足 |

有限次成功只能证明已测场景。所谓“纯事件驱动”，应分清两件事：① 正常路径取消固定周期读取；② 在丢包、线程退出、设备重启等情况下也永远不补读。**本工具可以支持①的分项验收，不能用一段零丢包记录证明②。** 一次启动快照、收到通知后的读状态、监听重建后的校准，都不等于常驻定时轮询。

## 1. hall2 / hall3 的 POLLPRI / POLLERR

**目的。** 检验 sysfs 是否真有通知能力。可读节点并不自动支持“值变化唤醒”。kernfs 的 poll 等待 event 计数变化，驱动通常需调用 `sysfs_notify()`（最终进入 `kernfs_notify()`）或等价机制。[K1][K2] **uevent 能收到，并不代表 sysfs poll 能收到。** `POLLIN` 常常只是“随时可以读”，不能用来证明状态通知。

**怎么测。** 每个方向独立跑一轮，等待日志 `POLL_ARMED` 后再做动作；每次保持新状态至少 2 秒。建议取笔和吸笔各重复至少 5 次，测试 hall2 与 hall3 的实际变化关系，不预设它们是互补值。

```sh
# 初始笔吸附 -> 看到 POLL_ARMED 后取笔，窗口结束前不要再吸回
./collect.py --execute --serial SERIAL --mode hall --label pickup --window 20
# 初始笔已取下 -> 看到 POLL_ARMED 后吸笔，窗口结束前不要再取下
./collect.py --execute --serial SERIAL --mode hall --label dock --window 20
```

最小验证就是以下 Java 逻辑；完整源码处理了两个 fd、超时、错误、重读、关闭与时间戳：

```java
FileDescriptor fd = Os.open(path, OsConstants.O_RDONLY | OsConstants.O_CLOEXEC, 0);
// 先 lseek(fd, 0, SEEK_SET)，read 到 EOF，保存初始值并确认通知序号
StructPollfd p = new StructPollfd();
p.fd = fd;
p.events = (short)(OsConstants.POLLPRI | OsConstants.POLLERR);
int n = Os.poll(new StructPollfd[] { p }, 20000); // 验证用有限超时，正式监听才可 -1
// n > 0 时检查 revents，然后再次 lseek + read 到 EOF，最后重挂 poll
```

实际设备运行形式（由 collect 自动 staging，无须另写设备目录）：

```sh
CLASSPATH=/data/local/tmp/pen_event_v2_EXACT_ID/probe.dex /system/bin/app_process /system/bin PenEventProbe sysfs 20 /sys/devices/virtual/hall/och1909/hall2 /sys/devices/virtual/hall/och1909/hall3
```

常见 Android toybox / BusyBox 没有可配置任意 fd 的 `poll(POLLPRI|POLLERR)` 通用 applet。`cat` 会立即读完，`timeout cat` 也不是等待变化；反复 cat 就是轮询。`inotifyd` 测的是 fsnotify/inotify，不能替代此项：不同 kernfs 版本可能另有 fsnotify 支持，须单独验证，不能据 inotify 结果推出 poll 结果。[K1]

**怎么判读。**

- `POLL_PRIMED` 是初始值，`POLL_EVENT` 给出 mask、等待时间、前后值，`POLL_FINAL` 是独立结束快照。正常 sysfs 通知可能同时带 `POLLPRI|POLLERR`；这里的 `POLLERR` 不应直接当成驱动失败。[K1]
- `POLLPRI`/`POLLERR` 返回后读到了该方向的实际新值，且两方向均反复成功，相关节点记 `EVENT_CAPABLE`。若只有一个节点能覆盖两方向，记录这个单一来源的覆盖范围；不必要求根本不会变的另一个节点也通知。
- `POLL_TIMEOUT`，但该次单方向的 `PRIMED` 与 `FINAL` 确实不同、没有对应事件：该路径记 `FALLBACK_REQUIRED`。读得到变化而等待不醒，符合没有通知调用/通知缺陷的表现。仅超时而前后相同是 `NOT_OBSERVED`；取笔后又吸回会掩盖缺失，因此务必两方向分开测。
- `POLLHUP`、`POLLNVAL`、重读失败或连续无变化立即返回的 `POLL_SPIN_INCONCLUSIVE` 不算通过。须重建 fd、处理节点删除/重建与启动快照。多次快速变化可能合并成一次通知，重读最终状态；若业务必须记录每一次边沿，sysfs 状态通知本身不够。
- hall sysfs 失败但 netlink 有可靠可恢复的 hall 通知，仍可选择 netlink 主路径；不是据此判定整个系统都必须固定周期轮询。息屏是否可用还要过第 2 项。

## 2. hall IRQ 是否是唤醒源、息屏取笔是否唤醒 AP

**目的。** 分开验证“屏幕不交互”和“AP 真正 suspend”。普通事件监听无法让没有 wake 能力的 IRQ 唤醒睡着的 AP。屏幕亮起不是唯一的 AP 唤醒证据：AP 可以短暂运行而显示器仍黑。[K3][A3]

**怎么测。** 快照包含完整 `/proc/interrupts`，避免 IRQ 名称不含 hall 导致漏看；先找 `hall` / `och1909` / 相关 GPIO/中断名，再比较相同 IRQ 各 CPU 列求和。还读取 `/sys/class/wakeup/*/name`、计数、`device` 链接和 `power/wakeup`，以及可访问的 `wakeup_sources`、suspend success/fail、`last_resume_reason`、`dumpsys power`。额外只读过滤 dmesg 的 hall/PM/wakeup 行，比较前后新增内容；不清空内核环形缓冲区，不启用 tracing。内核时间戳格式要按实机解释，不直接与 wall_ms 混算。

```sh
# 先做无动作对照，再分别取笔/吸笔；每次只做一个方向
./collect.py --execute --serial SERIAL --mode suspend --label no-action --window 60
./collect.py --execute --serial SERIAL --mode suspend --label pickup --window 60
./collect.py --execute --serial SERIAL --mode suspend --label dock --window 60
```

流程为：采“前”快照并关闭 adb shell → 主机等待 60 秒（期间**不调用 adb**）→ 测试者手动息屏、留足实际 suspend 时间、随后单次取笔/吸笔 → 采“后”快照。先看主机打印 `HOST_ONLY_WAIT` 再动作。前后如已有 dex，会各运行一次 `clocks`：

\[
\Delta t_{sleep}\approx\Delta\bigl(\text{elapsedRealtime}-\text{uptimeMillis}\bigr)
\]

前者含深度睡眠，后者不含，差值增量可以证明**窗口中发生过**深度睡眠，但不能单独证明动作发生那一刻 AP 正在睡。[A3] 对照计数、持久的内核 resume reason/已有日志及实际动作时刻一起判读。

**有效性限制。** USB、已有 wakelock、adb、充电状态都可能阻止真 suspend。不得用 `events` 模式的 100 ms 测量采样或重复 dumpsys 来测 suspend。不要为测试改唤醒开关/断开设置；若 USB 阻止 suspend，可使用事先已配置好的另一传输，或本轮记 `INCONCLUSIVE`。后快照自身也可能唤醒 AP，覆盖 `last_resume_reason`；如果无法将 hall resume 与采集唤醒分开，就不能通过。不能看到 `dumpsys power` 非交互就声称已进入 suspend。

**怎么判读。**

- \(\Delta IRQ=\sum_{CPU} IRQ_{after}-\sum_{CPU} IRQ_{before}\)。动作时 hall IRQ 增加，映射的 wake source 计数/恢复原因与 hall 一致，且已证实当时 AP suspend、排除了采集/其他唤醒：息屏 hall 路径可记 `EVENT_CAPABLE`。需分别验证取笔、吸笔；某方向不承担业务时可明确不要求它唤醒，但必须记下差异。
- 有 hall IRQ，但找不到 `/sys/class/wakeup` 名称：不等于不支持 wake，可能命名、归属或内核版本不同；要沿 `device` 链接和恢复原因查证。
- 仅 wakeup `name` 匹配或 `power/wakeup=enabled`：是配置/能力线索，不是实际唤醒成功。`event_count` 也不等于一定从 suspend 唤醒。[K3]
- 真 suspend 中取笔不唤醒，直到另一来源/采集唤醒后才看到 hall 新值：不能承诺即时息屏响应，记 `FALLBACK_REQUIRED`。普通定时器在 AP suspend 中也不会运行，**固定间隔轮询不能修复硬件无 wake 能力**；应降级为下一次 AP 唤醒时校准，或另行评估有权限的 wake 方案（本工具不配置）。
- 已证实 AP 醒了但 controller 没收到：检查 netlink/线程路径，而非直接归咎 wake IRQ。

## 3. netlink Drops、接收队列与全局 uevent 速率

**目的。** 现有 listener 没有 SO_RCVBUF、内核过滤、ENOBUFS 恢复，线程异常后不重建。全局 uevent 突发可能塞满接收队列；Java 过滤发生在收包后，不能减少内核队列压力。netlink 本身不提供可靠送达保证，丢包时接收方需要重新同步。[K4]

**怎么测。** 空闲、物理插拔充电器/无线充 TX 变化、反复亮灭屏等 busy 场景各采一轮，建议再重复。不得调用命令切换充电、屏幕或蓝牙设置。已知控制器 PID 时附加 `--controller-pid`：

```sh
./collect.py --execute --serial SERIAL --mode snapshot --label idle --window 30 --controller-pid PID
./collect.py --execute --serial SERIAL --mode snapshot --label busy-charge-screen --window 30 --controller-pid PID
```

每轮 `RATE_BEFORE` 与 `RATE_AFTER` 的 `/sys/kernel/uevent_seqnum` 之间只有 sleep 与少量采集，避免把前置慢 dumpsys 当成精确速率窗。每个 seq 读数由前后两次 `/proc/uptime` 第一列夹住，取其中点 \(t_i\)：

\[
\widehat r=\frac{S_2-S_1}{t_2-t_1}\quad[\text{uevent/s}]
\]

uptime 含 suspend；记录读数区间宽度。`seq` 减少、重启、时间不递增时丢弃该窗。全局序号统计不是“该 socket 一定收到多少”，也不是字节速率。过滤、命名空间、被抑制的事件等可使监听者看到序号缺口；**缺口不是 hall 丢包的直接证据**。[K5]

执行完成后，主机从两次原始样本自动输出 `UEVENT_RATE_ESTIMATE`（含读取时间夹区间带来的速率范围）；样本不完整/不合法则输出 `UEVENT_RATE_INCONCLUSIVE`，不猜数值。

`/proc/net/netlink` 使用表头认列：通常为 `sk Eth Pid Groups Rmem Wmem Dump Locks Drops Inode`。`Eth=15` 对应 `NETLINK_KOBJECT_UEVENT`，组掩码应覆盖组 1。这里的 `Pid` 是 **netlink port ID**，不能直接当进程 PID。将 `Inode` 与 `/proc/PID/fd/* -> socket:[inode]` 对应，再比较同一 socket 的 Drops；脚本读取已给定 PID 的 namespace 链接和 `/proc/PID/net/netlink`，防止看错网络命名空间。[K4][K6] PID 复用/退出或 socket 重建必须作为新样本，不能机械相减。

同时读 `/proc/sys/net/core/rmem_default` 和 `rmem_max`。`Rmem` 是当前队列内存，不是 SO_RCVBUF 上限；default 是默认配置，不是每个 socket 的实测最大值。若设备已有 iproute2，可另以相同 root stdin 形式运行只读 `ss -a -n -f netlink -m` 看 socket 内存参数；没有这个工具就标为未测，不安装、不修改。[K7]

估算仅用于风险讨论：若有效接收预算为 \(B\)、每个消息平均队列内存开销为 \(\bar m\)，容量约为 \(N\approx B/\bar m\)，突发速率 \(r_{peak}\) 下最长不排队读包的时间约为 \(T\lesssim N/r_{peak}\)。本工具没有测 \(\bar m\) 和亚秒峰值，故不能从平均速率代入默认缓冲区就声称安全。30 秒平均值会掩盖瞬时突发。

**怎么判读。**

- 同 inode 的 \(\Delta Drops>0\)：已证实该 listener 窗口内丢包，记 `FALLBACK_REQUIRED`；即使丢的是别的 subsystem，也无法据当前 listener 保证 hall 全送达。
- Drops 不增加但 inode 消失/改变、controller 出现 `DOCK_EVENTS_UNAVAILABLE`：同样需要线程/套接字重建和状态校准。Drops 会随 socket 生命周期变化，不能以新 socket 的 0 覆盖旧失败。
- 多个 busy 窗口 Drops=0，listener 始终在，双向 hall 都及时到达：只可记“本窗口风险未显现”，可以用事件主路径，**不能证明完全取消丢包/失活兜底**。
- 全局 seq 不变：只说明本窗未观察到 uevent 生成，不证明 hall 有通知。checkpoint/restore 的全局 seq 只可触发保守校准，不能恢复某个丢失的 hall 值或证明 hall 没丢。
- 取消固定轮询的前提包括：ENOBUFS/其他异常处理、socket 失活监督、重建后读 hall/相关状态、可接受的队列预算；这些是后续控制器改造要求，本工具不修改控制器。[K4] 对“静默丢包且没有可观察恢复信号”的情况，还需按条件或低频健康校准。

## 4. 蓝牙五类广播：普通动态接收器 + 权限 + 快照

**目的。** 验证在该 ROM、当前控制器运行身份下，普通注册能否收到目标笔的五类事件：

| action（源码使用常量） | 需要核对的事件字段/独立状态 |
|---|---|
| `BluetoothDevice.ACTION_BOND_STATE_CHANGED` | `EXTRA_DEVICE`、当前/前一 bond；常见 NONE=10、BONDING=11、BONDED=12 |
| `BluetoothDevice.ACTION_NAME_CHANGED` | 目标地址、`EXTRA_NAME`，与 dumpsys/查询到的目标名对照 |
| `BluetoothDevice.ACTION_ACL_CONNECTED` | 目标地址、底层 ACL 建链；不能直接等同笔 HID/profile 已可使用 |
| `BluetoothDevice.ACTION_ACL_DISCONNECTED` | 目标地址、ACL 断链；暂时无流量不是断链 |
| `BluetoothAdapter.ACTION_STATE_CHANGED` | `EXTRA_STATE`/`EXTRA_PREVIOUS_STATE`；OFF=10、TURNING_ON=11、ON=12、TURNING_OFF=13 |

**怎么测。**

```sh
./collect.py --execute --serial SERIAL --mode events --label natural-bt-screen --window 120
```

探针逐项 `registerReceiver(..., RECEIVER_EXPORTED)`，记录 `REGISTERED` / `REGISTER_FAILED`，**所有注册尝试完成后**才读取 adapter state、目标 bond/name、PowerManager 状态与 sysfs。`ACTION_STATE_CHANGED` **不是 sticky 广播**：不能先快照再注册，也不能用 `registerReceiver(null, filter)` 期待旧状态补发。[A1][A2] 即使注册在先，事件可在快照期间入队，所以每次收到广播还读当前状态；不把较旧广播 extras 覆盖为比当前快照更“新”的状态。

Android S（API 31）起，对于相应目标版本，蓝牙事件/查询通常要求 `BLUETOOTH_CONNECT`，早期用 `BLUETOOTH`；以各 action 当前 API 文档和 ROM 权限结果为准。现代 Android 的导出标记影响来自蓝牙等高权限组件的广播，不能一律用 `RECEIVER_NOT_EXPORTED`。[A1][A2][A4] root 接收成功不意味着普通 APK 无须权限；权限失败先修正观察身份，不能归纳为 ROM 没广播。

`collect` 在监听前后输出完整 `dumpsys bluetooth_manager`。定位目标地址（可能脱敏）、name、bonded device、adapter state 与最近 state/event 日志；有些 ROM 将 profile/连接细节放在其子服务，字段缺失记未测。核对两次 dumpsys 及监听期间快照是否能独立证明发生了对应变化。adapter 的 `ON` 不代表目标笔已 ACL 连接，`BONDED` 不代表已连接，profile connected 也不自动等同刚发生 ACL_CONNECTED。历史日志只有时间戳落在本窗才可充当本窗证据。

**怎么判读。**

- 每一 action 单独验收：自然状态变化已经证实，收到了该 action，`target=true`（adapter 无目标地址），时间关系/字段一致，记该 action `EVENT_CAPABLE`。订阅主路径配合注册后快照，可替代相应固定间隔读取。
- 注册成功但 120 秒没有重新配对/改名/adapter 变化：该项只能 `NOT_OBSERVED`。**本只读测试不为凑齐五类覆盖而解绑、重新配对、改名或切换蓝牙设置**；一次连接会话往往只能验证 ACL 和屏幕项。未覆盖项的取消兜底条件尚不满足。
- 独立证实本窗目标状态变化，却缺少对应广播，且观察者权限/健康已验证：该项 `FALLBACK_REQUIRED`，可由另一个已验收的相关事件触发权威补读，必要时保留健康校准。
- 收到其他设备的 action 不代表目标笔路径通过；只有一条 ACL_CONNECTED 不证明断链事件通过。广播已发但接收进程停了，也不会构成持久事件队列：启动/重建后须快照。

## 5. bl_power 与 SCREEN_ON / SCREEN_OFF 的状态和时间关系

**目的。** 现控制器读取的是 panel `bl_power`，而 SCREEN 广播通常描述系统是否交互；AOD、显示关闭延迟、多显示器、vendor 行为可使二者不同。不能在未验证语义前用广播替换 sysfs 判屏。[A3][A5][K8]

**怎么测。** 用上一节的 `events` 模式，等待 `EVENTS_ARMED` 后手动至少 10 轮亮/灭屏，每个状态保持 2 秒以上。若自然出现 AOD/充电等状态，一并记录，**不改设置来启用这些模式**。并行采样是测试用、有限时的 100 ms nominal 读操作，只在值变化时输出，含实际读区间，不能用于第 2 节的 suspend 证明。

- `BL_SNAPSHOT` / `POWER_SNAPSHOT`：注册后的初始值与 `isInteractive`。
- `BROADCAST_RECEIVED receipt_ns=B`：回调收到 SCREEN 的时间，不是硬件发生时间或广播发出时间。
- `BL_AT_SCREEN_EVENT`：回调当时的 bl_power（带读时间区间）。
- `SAMPLE_CHANGE change_lower_ns=l change_upper_ns=u`：旧采样开始至新采样完成给出变化时刻的保守界；首次样本 `previous=null` 没有有效变化区间。

内核标准 backlight ABI 常用 0=UNBLANK，1/2/3 为不同 blank/suspend 级，4=POWERDOWN；**以该设备实测值为准**，不预置“非 0 一律等于息屏”。[K8] 用 boot_ns 统一对齐时间，不拿可跳变的 wall clock 做延迟判据：

\[
t_{BL}\in[l,u],\qquad \Delta=t_{broadcast\_receipt}-t_{BL}\in[B-u,B-l]
\]

先定义业务允许的延迟 \(\tau\)；可用 300 ms 作为初次筛查阈值，**这是本测试建议，不是 Android 保证**。采样调度变慢会扩大区间；区间跨过阈值时记不确定，不虚报精确的 100 ms 延迟。正值是广播回调晚于 sysfs，负值是收到时面板可能尚未切换。

**怎么判读。**

- 所有相关已测场景下 SCREEN 与 bl_power 业务判断一一对应，初始快照正确，两个方向变化都有广播，且延迟界满足 \(\tau\)：如果业务要的是交互状态，可用 SCREEN + `isInteractive` 启动快照；若确实要 panel blank 状态，则还需证明二者语义覆盖所有支持场景，才记 `EVENT_CAPABLE`。
- 广播先到且 `BL_AT_SCREEN_EVENT` 仍是旧值：只在回调立即读一次可能用错状态；考虑短暂延后补读/有限重试或另一个 sysfs 通知源，而不是直接取消所有校准。
- bl_power 改变却无 SCREEN，或 SCREEN 改变但 panel 保持不同于业务约定的状态：业务判屏路径 `FALLBACK_REQUIRED`，保留条件补读或验收原生面板通知。读失败为 `OBSERVER_FAILED`。
- `./collect.py --execute --serial SERIAL --mode hall --nodes backlight --window 30` 可额外验证 bl_power 的 POLLPRI 能力；同样要实际亮/灭屏两方向验证，不能据普通文件可读推断会 notify。

## 6. hall 服务存活与属性通知

**目的。** 读取 `init.svc.c17fix_pen_hall`。AOSP init 通常发布 `running`、`stopping`、`stopped`、`restarting` 等服务状态，空值表示属性缺失/尚未发布/读不到，要结合读取错误判断。[A6] `running` 只说明 init 的进程状态，不能证明 hall 线程仍响应。

**怎么测。** 快照/其他模式前后都打印该属性；构建 native 后运行：

```sh
./collect.py --execute --serial SERIAL --mode property --label natural-service --window 120
```

`property_wait.c` 查找指定 `prop_info`，用 `__system_property_read_callback` 读取一致的 `(value, serial)` 初始快照，再阻塞于 `__system_property_wait(property, serial, ...)`。返回后重读 callback 的最新 serial，再挂等待，避免“快照与订阅之间变了状态”漏掉最新值。只有一个测试截止时间，不循环 getprop；底层是属性 serial/futex 通知。[A7] 等待以 active/monotonic 时间计，深睡可能延长墙钟观察时长。

本工具不制造服务状态变化；只有自然发生的状态变化才可验收。`PROPERTY_NOTIFY` + 最新 `PROPERTY_SAMPLE` 对应属性真实变化，可证明 bionic 通知在该运行域可用；窗口内一直 running、无 notify 是 `NOT_OBSERVED`。首次属性不存在时当前最小探针记 `PROPERTY_ABSENT_OR_DENIED`，不把它视作通知机制失败；正式实现可用 property-area serial 的全局 wait 等待创建，然后订阅目标 entry，或启动后校准。[A7]

| 候选机制 | 什么时候可以替代周期性 getprop | 什么时候不可直接用 |
|---|---|---|
| `Process.waitFor()` | 控制器自己创建并持有该子进程的 Process；wait 观察退出，再重启逻辑由既有授权另行决定 | 此服务通常是 init 的子进程，控制器没有对应 Process；不能拿任意 PID 塞给 waitFor。它也不直接提供 init 的 restarting/running 状态 |
| 状态文件 `inotify` | 服务**已经**可靠维护状态文件/目录，实际变化时能产生被验证的 close-write/modify/move 等事件；原子替换要 watch 父目录并重挂 | 当前任务未证明存在这种文件；本工具不创建状态文件，不写服务。对 mmap 属性区监控 inotify 不能替代属性的 futex 通知 |
| bionic `__system_property_wait` | API/链接可用，属性可访问，实测自然变化能唤醒；启动快照与 serial 循环正确，可 JNI/原生线程接入控制器 | 纯 Java 公共 API 无直接暴露；仅启动一次 `getprop` 子进程并 waitFor 只等查询结束，不等属性改变；符号/域受限时保留其他观测路径 |

**怎么判读。** 若属性 wait 通过，可取消该 init 状态的固定查询，并在通知后读取新状态。若 native 观察者异常退出/属性不可读，需要监督重建与启动快照；状态文件未经证实、服务又不是自己的子进程，则不得把 waitFor/inotify 写成“已可用替代”。服务进程 running 而 hall/控制器线程死掉，还须单独线程健康机制；属性通知不解决工作线程失活。

## 附加：TX 状态是完全事件驱动的独立缺口

强制六项之外，现实现还读 `/sys/bus/i2c/devices/11-0041/tx_status`。快照记录它，`events` 中也记录它的变化与屏幕事件关系；这只能测相关性，不证明 TX 有事件源。可先用已有最小 poll 探针验证：

```sh
./collect.py --execute --serial SERIAL --mode hall --nodes tx --label natural-tx --window 60
```

仅观察用户自然的充电/吸附行为，两方向保持最终状态。若 TX 改变但 sysfs 不 notify，且没有另一个已验收的电源/充电事件能覆盖其全部业务变化，TX 仍需条件补读/兜底。**hall、蓝牙、屏幕全部通过也不能直接推导整个控制器完全事件驱动。**

## 一次复连后的最小采集顺序与记录表

先构建需要的本地产物。执行空闲/busy `snapshot` → 取笔/吸笔分开的 `hall` → 自然蓝牙与屏幕 `events` → 独立的 `suspend` 对照及两个方向 → 自然服务 `property` → TX 可选 poll。不同测试不要并行，以免采样干扰休眠或混淆动作。未发生的 bond/name/adapter/service 状态变化允许记未覆盖，不能通过写设置来补齐。

| 项目 | 实测证据填写 | 可取消的查询 / 必须保留的条件 |
|---|---|---|
| hall2/hall3 | pickup/dock 的 PRIMED、mask、EVENT、FINAL、延迟 | 相关两方向 notify 才可用 sysfs 等待；否则评估 netlink/补读 |
| wake/AP | IRQ delta、source、resume reason、真实 suspend 证据、采集干扰 | 未能从 suspend 唤醒则无法承诺即时息屏响应；下一次 wake 校准 |
| netlink | namespace、port ID、inode、Drops 前后、rmem、seq 速率、busy 标签 | 有丢包/失活要重建+校准；零 Drops 不能取消异常兜底 |
| 五类蓝牙 | 每类自然变化、注册结果、目标地址、broadcast、独立快照 | 逐 action 验收；未触发或身份错误不可通过 |
| screen/panel | 数值映射、变化区间、回调时间、延迟界、自然特殊场景 | 语义一致才可替换；否则条件补读/面板通知 |
| init service | 属性值/serial、自然变化、wait 返回、运行域 | wait 真唤醒才取消属性轮询；不等于线程健康 |
| TX（附加） | 实际变化、poll mask、其他事件覆盖 | 未找到完整通知源时保留 TX 补读 |

从目前已知事实看，现 netlink 的异常退出不重建、ENOBUFS 缺失已使“永不补读”的前提不成立。最值得优先排除的硬件问题是**真 suspend 时 hall IRQ 是否能唤醒 AP**：若不行，软件上的 poll/netlink/广播订阅都不能提供即时响应。hall sysfs 是否 notify 也可能直接否定改用 sysfs 无限 poll 的方案，但不自动否定 netlink 主路径。

## 来源及适用边界

以下是可定位机制的公开一手来源。本次网络访问未成功，**未在线核验链接内容，也未审阅该移植 ROM 的驱动源码**；链接对应上游接口/实现，不代表 TB522FU vendor 内核已采用相同实现。实机记录 `uname -a` 与 SDK 后，再与对应版本核对。

- [K1] Linux kernfs poll/notify 实现：[`fs/kernfs/file.c`（v6.6）](https://github.com/torvalds/linux/blob/v6.6/fs/kernfs/file.c)，定位 `kernfs_fop_poll`、`kernfs_notify`、`kernfs_notify_workfn`。event 计数、错误 mask、fsnotify 路径应以实机内核版本为准。
- [K2] Linux sysfs 通知入口：[`fs/sysfs/file.c`（v6.6）](https://github.com/torvalds/linux/blob/v6.6/fs/sysfs/file.c)，定位 `sysfs_notify`。
- [K3] Linux 设备 wakeup API：[`Device Power Management Basics`](https://docs.kernel.org/driver-api/pm/devices.html) 与 [`drivers/base/power/wakeup.c`（v6.6）](https://github.com/torvalds/linux/blob/v6.6/drivers/base/power/wakeup.c)，定位 wakeup capability、wakeup source 计数。
- [K4] [`netlink(7)`](https://man7.org/linux/man-pages/man7/netlink.7.html)：port ID、multicast、非可靠送达、接收 ENOBUFS 后需 resynchronize。
- [K5] Linux uevent 序号生成：[`lib/kobject_uevent.c`（v6.6）](https://github.com/torvalds/linux/blob/v6.6/lib/kobject_uevent.c)，定位 `uevent_seqnum`、`SEQNUM`。
- [K6] Linux netlink proc 表：[`net/netlink/af_netlink.c`（v6.6）](https://github.com/torvalds/linux/blob/v6.6/net/netlink/af_netlink.c)，定位 `netlink_seq_show`、Drops、receive overrun。
- [K7] Linux [`net.core sysctl`](https://docs.kernel.org/admin-guide/sysctl/net.html) 与 [`socket(7)`](https://man7.org/linux/man-pages/man7/socket.7.html)：rmem_default/rmem_max、SO_RCVBUF 的配置和内核记账含义。
- [K8] Linux [`Backlight Support`](https://docs.kernel.org/gpu/backlight.html) 与 [`ABI stable sysfs-class-backlight`](https://github.com/torvalds/linux/blob/v6.6/Documentation/ABI/stable/sysfs-class-backlight)：bl_power/blank 值及 driver 接口。
- [A1] Android [`BluetoothDevice`](https://developer.android.com/reference/android/bluetooth/BluetoothDevice)：四类 device action、extras、BLUETOOTH_CONNECT 权限。
- [A2] Android [`BluetoothAdapter`](https://developer.android.com/reference/android/bluetooth/BluetoothAdapter#ACTION_STATE_CHANGED) 与 [AOSP `BluetoothAdapter.java`](https://android.googlesource.com/platform/packages/modules/Bluetooth/+/refs/heads/main/framework/java/android/bluetooth/BluetoothAdapter.java)：STATE_CHANGED、adapter state、非 sticky 的初始化快照要求。
- [A3] Android [`SystemClock`](https://developer.android.com/reference/android/os/SystemClock) 和 [`PowerManager.isInteractive`](https://developer.android.com/reference/android/os/PowerManager#isInteractive())：含/不含深睡的时钟、交互与显示状态差异。
- [A4] Android [`Broadcasts overview`](https://developer.android.com/develop/background-work/background-tasks/broadcasts)：动态注册、导出标记以及来自高权限组件的广播。
- [A5] Android [`Intent.ACTION_SCREEN_ON`](https://developer.android.com/reference/android/content/Intent#ACTION_SCREEN_ON) / [`ACTION_SCREEN_OFF`](https://developer.android.com/reference/android/content/Intent#ACTION_SCREEN_OFF)：交互状态、需动态注册。
- [A6] AOSP init [`service.cpp`](https://android.googlesource.com/platform/system/core/+/refs/heads/main/init/service.cpp)：`NotifyStateChange`、`init.svc.*`。
- [A7] AOSP bionic [`sys/system_properties.h`](https://android.googlesource.com/platform/bionic/+/refs/heads/main/libc/include/sys/system_properties.h) 与 [`system_property_api.cpp`](https://android.googlesource.com/platform/bionic/+/refs/heads/main/libc/bionic/system_property_api.cpp)：`__system_property_find/read_callback/wait`（callback/wait 为 API 26+）、serial 与 futex 通知。
