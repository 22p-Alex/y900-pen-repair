# PairingCoordinator 主机侧测试报告

执行日期：2026-11-17（Asia/Shanghai）

## 结论

- 最终结果：Policy **58 条断言通过**；真实 Coordinator **16/16 场景通过，137 条断言，0 失败**。
- 最近一次实际运行耗时：695 ms。
- 编译无警告：`runtime/compile-output.txt` 为 0 字节。
- 测试直接编译真实 `../src/penfix/pairing/PairingCoordinator.java` 与 `PairingPolicy.java`；没有复制生产状态机或在测试中另写 decision 实现。
- 本版夹具只通过反射读取生产类 private static `instance`，再从该实例读取 `thread`、`handler` 和 `RESULT_CHECKPOINT_OFFSETS_MS`；不再依赖 `Context.Registration`。
- 没有编辑生产源码、README、构建或运行入口、handoff；未连接设备、未发真实配对请求、未提交 Git。

## 命令与实际结果

从仓库根执行完整入口：

```bash
bash /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/run-tests.sh
```

实际最后输出：

```text
PairingPolicyTest PASS checks=58
SUMMARY tests=16 passed=16 failed=0 assertions=137 elapsed_ms=695
```

`test-runtime/run.sh` 实际使用的编译与测试命令：

```bash
javac -encoding UTF-8 -source 11 -target 11 -Xlint:all \
  -d test-runtime/.build/classes @test-runtime/.build/sources.list
java -cp test-runtime/.build/classes penfix.pairing.PairingCoordinatorTest
```

完整输出保存在 `test-runtime/runtime/run-output.txt`，各夹具的 `controller.log` 保存在 `test-runtime/runtime/<case>-<id>/controller.log`。宿主不存在 `/system/bin/am`；所有实际启动命令 worker 的正常派发用例都先等待 `DELEGATE_COMMAND_FAILED`，再推进虚拟时钟。

## 被验证的生产源码

| 文件 | SHA-256 |
| --- | --- |
| `src/penfix/pairing/PairingCoordinator.java` | `e2f68e3d9a62cb4e9721a80a4b5fe5462caed11eb4c86740cf075b09efbecf33` |
| `src/penfix/pairing/PairingPolicy.java` | `15e1d261f81b6977eb0206ec9b595e2e4644ce5191473d8e6e0453cd22a5aef1` |

上述哈希与 `run-tests.sh` 本次输出的 `PRODUCTION_SHA256` 一致。运行结束时生产源码与 Policy测试仍是主代理工作区的未提交改动。

## 场景与断言数

| # | 场景 | 断言数 | 验证点 |
| --- | --- | ---: | --- |
| 1 | `no-broadcast-ready-and-real-thread` | 17 | `Context.registerReceiver` 为 0；无 registration、无 `SUBSCRIBED`/广播事件路径；`COORDINATOR_READY` 声明广播未使用和 4 个检查点；生产 `handler` 与存活 `pen-pair-events` 线程执行真实探针；单 `checkpoint` Runnable 存在 |
| 2 | `stable-dock-is-query-task-and-log-free` | 7 | 20 次重复 `DOCKED` 和同 MAC coil 读数不增加 adapter/device/bonded-set 查询、Handler 任务、定时器或日志 |
| 3 | `rapid-undock-dock-keeps-both-edges` | 6 | Looper 暂停时快速 `UNDOCKED→DOCKED` 保留两个物理快照，只启动一轮且旧 revision 不被误判 |
| 4 | `bonded-never-runs-pairing-command` | 5 | 初次与下一次吸附均为 `ALREADY_BONDED`；零派发、零命令失败、零请求、零定时器 |
| 5 | `bluetooth-off-consumes-attachment-qualification` | 9 | 初次 DOCK 时蓝牙关闭记录 `BLUETOOTH_OFF` 并消耗资格；打开后 identity 或同 DOCK 不查询/不派发；只有新 `UNDOCKED→DOCKED` 才派发一次 |
| 6 | `stop-clears-single-timer-and-thread` | 9 | 停止后 instance 为空、单 timer/task 清空、真实线程退出、`CLOSED source=SHUTDOWN`；无注册/注销；之后输入和时钟推进均无任务或日志 |
| 7 | `physical-revision-revokes-stale-dispatch` | 5 | 在 dispatch 第二查询处设闸门，最终物理值恢复为 `DOCKED`；旧 worker 仍因 `physical_revision_changed` 撤销，未误报 dock 条件，也未发送命令 |
| 8 | `dispatch-revocation-lists-live-conditions` | 7 | 同时制造物理撤销、revision 变化、generation mismatch 和 unknown bond；`DISPATCH_REVOKED conditions=...` 列出全部实际条件且零派发 |
| 9 | `result-checkpoints-are-exactly-bounded` | 20 | 常量严格为 `{2000,8000,16000,32000}`；1999 ms 无查询，2/8/16/32 秒各查询一次，45 秒截止再查询一次；同 MAC 在 active 轮内不额外查询；45 秒后零 pending、零查询、零日志，已知目标仅派发一次 |
| 10 | `unknown-bond-at-deadline-does-not-spin` | 5 | 查询在 45 秒为 `-1` 时记录 `QUERY_NO_BOND_PROGRESS_OBSERVED`，无 late-result 资格、零定时器；继续推进无查询循环和重发 |
| 11 | `rapid-bonding-none-unobserved-is-no-progress` | 8 | 查询点之间快速 `BONDING→NONE` 时只记录实际查询到的 NONE 与未观察进展事实，不伪造 `BONDING_NO_RETRY` 或 `QUERY_BONDING_RETURNED_NONE` |
| 12 | `late-bonded-after-deadline-succeeds` | 11 | 首次检查点观察 BONDING，跨 45 秒记录 `ROUND_DEADLINE_WHILE_BONDING` 并清空 timers；同 MAC 的真实 coil 回调查询到 BONDED，记录 `PAIRING_SUCCEEDED`，不记 `ALREADY_BONDED`、不重发 |
| 13 | `late-none-after-deadline-is-explicit-failure` | 8 | BONDING 跨 deadline 后，同 MAC coil 回调查询到 NONE，固定记录 `QUERY_BONDING_RETURNED_NONE`；无重发，终态后不再查询 |
| 14 | `late-query-loss-does-not-spin-then-bonded-succeeds` | 11 | BONDING 跨 deadline 时查询为 `-1`：只执行一次 deadline、保留 late-result 资格、无立即重调度；随后同 MAC coil 回调查询 BONDED 并记成功，不重发 |
| 15 | `controller-log-rotation-shares-owner-monitor` | 5 | 持有原 Controller 私有同步 log monitor 时 Coordinator 无法越权轮转；释放后现有 controller 行和新协调器行共享同一轮转/追加路径 |
| 16 | `identity-mismatch-keeps-fixed-target` | 4 | 首次 valid 但不匹配的 coil 身份只是存储和记录错配日志，不触发查询；实际请求仍使用固定目标 MAC |

## 无广播与有界性证据

- 生产构造只启动 `HandlerThread("pen-pair-events")`，不调用任何 `Context.registerReceiver`；测试确认 register/unregister 计数均为 0。
- 生产日志固定使用 `COORDINATOR_READY source=BOOTSTRAP bluetooth_broadcasts=unused result_checkpoints=4`；测试确认不存在 `SUBSCRIBED`、`DOCK_EVENT`、`BOND_EVENT`、`PEER_EVENT_OBSERVED`。
- 一轮只保留一个 `checkpoint` Runnable；每次执行后按下一固定 offset 或 deadline 重新安排。检查点测试逐步推进 0→2→8→16→32→45 秒，并在 45 秒后推进 30 秒验证零 pending、零 bond 查询、零日志增长。
- 所有查询快照断言读取真实日志中的 `adapter_enabled`、`bond_state`、`awaiting_bond_result` 和 `query_ms`；没有从测试内部状态推断原因。
- 三条迟到结果用例都先通过真实检查点观察到 BONDING，再跨 deadline。45 秒后没有定时查询；只有真实 `PairingCoordinator.identity(KNOWN_MAC)` 回调可触发终态查询。
- 快速 UND→DOCK 的 revision 用例在 dispatch 第二个 `isEnabled()` 处暂停 worker，并让最终 dock 采样仍为 `DOCKED`，专门验证 `physical_revision_changed` 防线，而不是只靠最终 dock 字符串撤销。

## 本次测试修改文件

- `test-runtime/tests/penfix/pairing/PairingCoordinatorTest.java`
- `test-runtime/TEST_REPORT.md`

本次没有修改 `test-runtime/stubs`：现有 Handler/Looper 的虚拟时钟、pending/延迟计数，以及 BluetoothAdapter 的查询计数和闸门已能验证最终生产结构。`.build/` 与 `runtime/` 是脚本可重复生成的本目录构建产物和证据。

本报告只证明宿主虚拟时钟和真实生产 HandlerThread 上的结构/状态契约；不替代 ROM 的 Binder 延迟、蓝牙栈行为或实机配对验收。
