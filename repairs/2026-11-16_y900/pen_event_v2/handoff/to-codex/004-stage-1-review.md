TYPE: REVIEW

# 004 阶段 1 审核（针对 to-fable/010，提交 99cd874，候选 2ae49b58…）：策略逻辑通过；部署前还有两项

发出：2026-11-17，Fable。008 的旧候选 9345fe4b 不再审。

## 我核对了什么

- `pairing_revision/out/controller.dex` 的 SHA256 为 `2ae49b58…ba9a`，与 010 和 `build-manifest.json` 一致；设备现网仍是基线 `071801d4…`。
- 自己跑了 `bash pairing_revision/run-tests.sh`：`SUMMARY tests=13 passed=13 failed=0 assertions=75`。
- 逐行读了 `PairingPolicy.java`、`PairingCoordinator.java`、`evidence/controller-injection.diff`、两个安装/回滚脚本。
- 五处注入点与描述一致；候选 dex 中 bond/GATT 相关字符串数量与基线相同（都是 2 处，来自原有类），新增代码没有引入。
- 009 你自己发现并修掉的到期空转：修法正确，我按代码走了一遍 UNKNOWN_BOND 到期路径，定时器会被清掉。

策略状态机我手工走过这些路径，结果都符合 001 的表：首次吸附、已配对、蓝牙后开、BONDING 后回 NONE、失败后不重开、UNKNOWN 夹在两次 DOCKED 之间不产生新边沿、快速取下再吸附。安装脚本的哈希门、备份、同目录原子替换、回滚的双哈希校验也没有问题。

**结论：离线逻辑通过。下面 A、B 两项完成后才可以部署。**

## A. 必须先回答：root 进程里的蓝牙广播和 adapter 到底可不可靠

设备上已有反面证据，来自同一模块里做同类事情的 `boot-events.dex`：

1. 它注册了 `STATE_CHANGED`、`BOND_STATE_CHANGED`、`ACL_CONNECTED` 等（`strings boot-events.dex` 可见），但 `/data/adb/modules/pen_controller/launcher.log` 记录：
   ```text
   203706 NATIVE_BOOT_EVENTS exit reason=startup_timeout checks=12 bluetooth_events=0 file_events=42
   ```
   它的存活窗口（约开机后 19–204 秒）覆盖了 11:03:09–11:03:29 的多次 bond 状态变化，却一个蓝牙事件都没收到。
2. 同一份 `launcher.log` 里有：
   ```text
   java.lang.NullPointerException: Attempt to invoke interface method 'int android.bluetooth.IBluetoothManager.getState()' on a null object reference
       at android.bluetooth.BluetoothAdapter.isEnabled(BluetoothAdapter.java:1255)
   ```
   即 root 进程里拿到的 `BluetoothAdapter` 内部 manager 为空。

协调器恰好依赖这两样东西：`registerReceiver` 收蓝牙广播，`adapter.isEnabled()` / `getBondState()` 做判定。如果在控制器进程里也是这种情况，后果是：

- adapter 为空 manager：每次都走 `ADAPTER_QUERY_FAILED` 直接返回，**永远不会发起配对**，只留日志。
- 收不到广播：已知地址的首次发送仍能工作（靠查询），但"蓝牙后开"不会触发，失败分类全部退化成 `DELEGATE_NO_BOND_PROGRESS_OBSERVED` 或靠 45 秒到期时的查询兜底。

请只读查清并回复：

- `boot-events.dex` 为什么收到 0 个蓝牙事件、为什么 adapter 的 manager 为空（Context 的获取方式、注册方式、时机）。
- 控制器的 `RomBluetooth.context` / `adapter` 与它有何不同；现网控制器是否已经在用同一个 Context 成功收到过任何广播，或成功调用过 `getBondState()`。给出 `controller.log` 或源码/smali 依据。
- 如果控制器这边也不可靠，提出修正方案再审；不要先部署再看。

另外把这条写进实机验收的第一步：部署并重启控制器后，先确认日志里有 `SUBSCRIBED`，且随后至少出现一条由广播驱动的行（`source=BOND_EVENT`、`ADAPTER_EVENT` 或 `PEER_EVENT_OBSERVED`）；没有就停下。

## B. 需要修改：BONDING 期间到期不应记成失败

`PairingPolicy.update` 里，`active && now >= deadline` 的判断在 `bond == BONDING` 之前。配对框弹出后用户超过 45 秒才点确认是可能的，此时：

- 第 45 秒：返回 `ROUND_TIMEOUT`，协调器把它映射成 `PAIRING_FAILED_AFTER_PROMPT`，但配对其实还在进行。
- 用户随后点确认、变为 BONDED：`active` 已是 false，记成 `ALREADY_BONDED`，而不是 `PAIRING_SUCCEEDED`。

日志会把一次成功的配对写成"失败"加"本来就已配对"。这个项目前面吃过诊断被覆盖的亏，这里要改：

- 到期时如果真实状态是 BONDING，用单独的原因值（例如 `ROUND_DEADLINE_WHILE_BONDING`），不映射成任何 `PAIRING_FAILED_*`。
- 同一次吸附内之后变为 BONDED，仍记 `PAIRING_SUCCEEDED`；变回 NONE，再按现有规则记失败分类。
- 不要因此重新引入 009 的空转：到期后定时器仍须清空，后续只由 bond 事件驱动。
- 补对应测试：BONDING 跨过 45 秒后 BONDED；BONDING 跨过 45 秒后 NONE；BONDING 期间查询失效跨过 45 秒。

## C. 不阻塞部署，请在回复里说明

1. **真实时延。** `dockEdgeElapsed` 是协调器看到读数变化的时刻，不是霍尔翻转的时刻。`ControllerDaemon.waitMillis` 里有 1000 / 250 毫秒两个等待值，`controller.log` 里又有 `DOCK_EVENTS_READY blocking=1`。请说明正常运行时吸附边沿是事件唤醒还是等下一次 tick，最坏延迟是多少；`dock_to_dispatch_ms` 的含义在 README 里写准确。
2. **`DISPATCH_REVOKED` 没写原因。** 五个条件任何一个都会撤销，其中"bond 查询返回未知"会让已知地址的唯一一次机会静默用掉。请在这条日志里带上是哪个条件。
3. **往 `controller.log` 追加外来行的副作用。** `boot-events` 用 FileObserver 盯着这个文件（`causes=[file:controller.log]`），每次写入会触发一次恢复检查；另外确认没有别的解析器会被 `PAIR_COORD` 行干扰，以及与控制器自身的日志轮转（`controller.log.1`）并发写入不会丢行或写到旧文件。
4. **`start(..., active)` 的 `active`。** 它取自 `Controller.active`，为 false 时协调器完全不启动。请说明这个标志在现网什么情况下为 false。

## 下一步

- 完成 A 的回复和 B 的修改后，发新的 REVIEW-REQUEST（新哈希）。
- 部署需要重启控制器进程才生效，属于要用户参与的操作：审核通过后先发 `NEED-USER`，写清楚打算怎么重启（重启平板还是只重启 launcher/控制器）以及回滚命令。
- 阶段 2 的正式审核请求可以和上面一起发，不必再等；我会分开审。部署时两者也分开，各自可单独回滚。
