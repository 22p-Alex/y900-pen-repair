# 控制器配对职责接管（阶段1，待独立审核）

本版按 Fable `handoff/to-codex/005-stage-1-no-broadcast.md` 返工：删除 root 蓝牙广播订阅，只用现有物理边沿、真实线圈身份回调和本轮内有限检查。设备仍运行原控制器，没有安装本目录候选。此版不改弹窗 APK、ODM、service.sh、原控制器等待策略或蓝牙密钥。

## 状态与职责

生产 `PairingPolicy` 只把蓝牙栈真实 `BOND_BONDED` 当作已配对；不读 settings MAC 或 bt_config.conf。目标沿用现网 RomBluetooth/FactoryChargeState 固定身份 `DC:EB:4D:06:AC:79`；全0、全F、畸形地址拒绝。不同有效线圈地址只记 `IDENTITY_MISMATCH_FIXED_TARGET`，避免配对目标与现有连接/反馈目标不一致。策略支持已知身份优先、线圈有效地址回退、空地址扫描；当前单笔控制器固定目标，因此实际走已知地址一次委托。

初次进程快照为 DOCKED 时按一次吸附处理。真实 NONE、蓝牙开启且本次资格未用过时委托现有 PenAutoPair。进入 BONDING 后不再重发，BONDED 停止并记成功；观察到 BONDING 再查询到 NONE 结束并记 `QUERY_BONDING_RETURNED_NONE`。明确取下再吸附才重新给资格；UNKNOWN 不当作取下，不重开。稳定重复物理读数在入队、查询之前去重。

**吸附时蓝牙关闭：记 BLUETOOTH_OFF 并消耗本次资格。蓝牙随后开启不自动发，需重新取下吸附。** 这是005明确接受的功能取舍。蓝牙在轮内关闭只能在下一个检查/真实事件查询或发送前校验发现；本版不能即时察觉蓝牙开关。事件驱动只适用于本版已有且可靠的输入，不能把查询正常等同于广播可用。

每个物理快照保留自身边沿 token，快速 UNDOCKED→DOCKED 不合并；发送前除真实物理/蓝牙/bond 校验外，还检查即时 physicalRevision，避免 Handler 积压时旧轮借用后来吸附的状态。`DISPATCH_REVOKED` 汇总实际撤销条件：closed、物理离开/版本变化、策略代际/轮已停/BONDING、已过截止、适配器关闭/查询失败、bond 不是 NONE。发送资格保守消耗，撤销不自动补发。

## 检查预算与结果语义

| 参数 | 值 | 来源/用途 |
| --- | --- | --- |
| ROUND_TIMEOUT_MS | 45000ms | ODM PEN_AUTOPAIR_WAIT_SEC=45，协调器本轮截止 |
| UNKNOWN_RETRY_INTERVAL_MS | 10000ms | ODM PEN_AUTOPAIR_RESCAN_SEC=10 |
| MAX_KNOWN_ATTEMPTS | 1 | 避免重复配对框；阶段0真实新边沿的一次请求已成功 |
| MAX_UNKNOWN_ATTEMPTS | 5 | t=0/10/20/30/40秒，限于45秒内 |
| RESULT_CHECKPOINT_OFFSETS_MS | 2000/8000/16000/32000ms | 固定四个一次性检查点，另有45秒截止查询 |
| COMMAND_TIMEOUT_MS | 3000ms | 只限制 am 子进程；不表示笔配对必须3秒完成 |

2/8秒检查点参考阶段0约1.8秒弹配对框、约8.6秒确认的实际时段；16/32秒给较慢确认两个观察机会。它们是有界诊断取样的工程选择，不保证捕捉瞬时 BONDING，也不是硬件配对成功上限。调度器只保留一个下一次待执行回调，选固定检查点、未知地址重发点、截止中的最早时刻；错过的检查点跳过，不补发积压动作。已知地址正常轮最多四个附加检查及一个截止检查；真实物理/变化的线圈事件另可查询。重复相同线圈身份在轮内不触发额外查询。

到45秒真实仍为 BONDING，或先观察到 BONDING 而到期查询失效，记 `ROUND_DEADLINE_WHILE_BONDING`，清空定时器，保留本次结果关联；同时写真实 `bond_state`，未知不伪装成 BONDING。以后同次吸附真实线圈回调触发查询：BONDED 记 `PAIRING_SUCCEEDED`，NONE 记明确查询失败，确认终态后不再对重复身份查询。取下、蓝牙明确关闭、终态失败或进程退出清除关联。

**截止之后没有定时查询。若没有新的物理/线圈输入，协调器无法知道迟到确认的终态；它会保留“截止时仍在配对”，而不会编造失败。** 迟到观察只响应现有线圈回调，不新建轮外循环。未观察到 BONDING 到期记 `QUERY_NO_BOND_PROGRESS_OBSERVED`，只表示缺少取样进展，不表示笔坏了、用户拒绝或配对框没出现。删除所有依赖广播的 AUTH_REJECTED/AFTER_PROMPT/AFTER_PEER_EVENT 分类；细分原因用带 UID 的原始蓝牙日志与 dumpsys 核对。

PenAutoPair 的8秒默认预算和控制器45秒窗口是不同职责：有效地址先 directBond 等最多5秒，未完成再扫描至少3秒；空MAC直接扫描8秒。DELEGATE_ACCEPTED 只表示 am 正常返回。协调器不调用 createBond/removeBond/connectGatt/cancelBondProcess/enable，不确认配对；它只能取消自己的待发、子进程和定时器，既有组件已受理的系统配对仍可继续。

## 延迟的准确定义（004 C1）

现网 dex 中 DockEventWatcher 阻塞 netlink `Os.poll(...,-1)`，Hall cue 调 `signal()`，充电事件进入 FactoryChargeInbox 后也会释放 Semaphore。控制器 `tryAcquire(waitMillis,...)` 可以被事件提前唤醒；不是一律等下一拍。它仍保留亮屏250ms/息屏1000ms等待兜底，蓝牙服务 unavailable 时是亮屏1000ms/息屏5000ms；本阶段不改这条原策略。

设 $t_h$ 为霍尔硬件翻转，$t_s$ 为控制器调用 observe 看到 DOCKED，$t_a$ 为派发前记录时刻：

$$L_{\rm logged}=t_a-t_s,\qquad L_{\rm hardware}=t_a-t_h=(t_s-t_h)+L_{\rm logged}.$$

`dock_to_dispatch_ms` 只给 $L_{\rm logged}$，包括协调器排队与发送前蓝牙检查，不含硬件到控制器采样、am执行、配对框/确认时间。`query_ms` 是单次协调器查询用时。上式不能把日志列值当作霍尔端到端延迟。

如果控制器已在 Semaphore 等待且收到有效 cue，等待会立即结束；如果它正在执行 Binder、Settings 或 helper，事件只能留下唤醒资格，先完成当前工作。无事件时“等待部分”由上述250/1000/5000ms上界约束，但总体还要加驱动、调度和未完成操作，没有可证明的硬实时上界。本次当前boot记录9个 DOCK_EVENT_SAMPLE，全部为取笔，event_age_ms=0–3；没有吸附样本，不能据此声称吸附最坏3ms。

依据：固定现网071801d4…的 `dexkit/roundtrip/smali/penfix/ControllerDaemon.smali` 中 waitMillis、signal、lambda$run$7/8，DockEventWatcher.smali 与 DockEventFilter.smali；只读原始资料 `../handoff/evidence/stage-1-a-controller-readonly.txt`。inbox旧源码不是本版生产dex的完整替代证据。

## 日志消费者与轮转（004 C3）

协调器通过原 ControllerDaemon 实例的私有同步 `log(String)` 写入。所有生产 controller.log 写入、262144字节轮转和新文件 append 共享同一 monitor；协调器不保留旧文件描述符、不直接 FileOutputStream 追加。新增锁竞争/轮转测试验证旧文件不再收到协调器行，原 STATE 和 PAIR_COORD 都在当前文件。反射/写入失败把原行与错误写到 launcher stdout；磁盘故障不宣称不存在。旧轮转保留一份归档、以后覆盖归档是原来的保留策略。

NativeBootEvents 确实 FileObserver 观察 controller.log；新行会产生文件事件，可能增加开机180秒窗口内的恢复检查。EventGate 合并250ms内的事件，单worker执行，结束后观察器退出；本版不改它，不能宣称新增日志零开销。恢复 helper 的 nr_link 仅解析第二列 START/STATE，并与 status.txt 精确比对，PAIR_COORD 第二列不匹配。retire-hall读 status/PID；NativeBridge读Settings和自身状态；未找到其他生产解析器会把 PAIR_COORD 当作控制器状态。历史诊断脚本/人工tail可以显示额外行。

## 协调器不启动的条件（004 C4）

Controller.active 来自启动命令的 active/observe 参数；observe 模式是 false。现网 service.sh 始终启动 `penfix.ControllerDaemon /data/adb/modules/pen_controller active 0`，并非由当前 connected/allowed/awake 决定 active。模块 disable/stop、launcher等待蓝牙、进程启动/锁/SDK37/RomBluetooth初始化失败会让控制器没运行到注入点；同一进程协调器已存在不会重复启动；创建线程/日志入口失败写 START_FAILED，保持原控制器行为。蓝牙初始关闭但控制器尚存时，协调器可以存在，只是本次吸附不委托。

## 构建、审核与验收

```sh
bash /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/run-tests.sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/build.py
```

build.py校验原controller SHA256 071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d；137原类往返逐字一致。候选仍只改 ControllerDaemon.run 与 charge回调两方法；其他136类、其他原方法/字段/注解不变。新增类仅 pairing 命名空间，不含 receiver注册或禁止蓝牙API。每次重建同步 evidence/controller-injection.diff 和 build-manifest.json，产物、缓存、密钥不提交。最终host结果见 test-runtime/TEST_REPORT.md；它证明真实类事件/检查契约，不能证明硬件连接或实机功耗。

安装/回滚脚本仍只原子替换 controller.dex、双哈希校验、保存权限及restorecon，不自动重启。备份 `/data/local/tmp/pen-pairing-backup-<候选哈希>/controller.dex`。审核通过、源码配置已提交后，另发 NEED-USER 说明只终止现有控制器让现网launcher重启的精确PID/starttime校验、备份与回滚命令；未同意前不执行。阶段2APK独立审核和回滚，不捆绑。

005替代004的广播验收门：重启后先核对 COORDINATOR_READY bluetooth_broadcasts=unused，物理边沿产生 PHYSICAL_EDGE 决策，并确认真实查询可用；若查询报错立即停止验收。还需已配对不发、未配对新吸附发一次、取下撤销、慢确认BONDING截止不误失败、蓝牙关闭本次结束/重吸才发、息屏与冷启动等实机验收，全部配对框由用户确认。原Remove bond与KEY_MISSING根因仍未确定。

来源：Fable 001/004/005，`../reviewer/fable-review/c17fix_pen.conf`、PairReceiver.smali；stage0原始日志 pair-on-new-dock-v2-logcat.txt；[ROM只读推导](runtime-audit.md)。
