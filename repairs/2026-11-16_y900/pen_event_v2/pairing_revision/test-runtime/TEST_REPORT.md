# PairingCoordinator 主机侧测试报告

执行日期：2026-11-17（Asia/Shanghai）

## 结论

- 最终结果：Policy **56 条断言通过**；Coordinator **19/19 场景通过，104 条断言，0 失败**。
- 最近一次实际运行耗时：612 ms。
- 编译无警告：`runtime/compile-output.txt` 为 0 字节。
- 测试直接编译真实 `../src/penfix/pairing/PairingCoordinator.java` 与 `PairingPolicy.java`；未复制生产逻辑。原12项由子代理完成；第13项修复UNKNOWN_BOND过期空转；本次新增第8–10项处理BONDING跨45秒的BONDED、NONE及查询失效路径，第11项验证DISPATCH_REVOKED列出全部实际条件。
- 未连接设备、未执行 Git、未发真实配对广播。主机上 `/system/bin/am` 不存在；`run.sh` 若检测到该路径存在会拒绝运行。

## 命令

从仓库根执行完整入口：

```bash
bash /Users/22p/Documents/ChatGPT/Andriod/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/run-tests.sh
```

`run-tests.sh` 先运行Policy测试，再调用`test-runtime/run.sh`。后者实际使用的编译与测试命令：

```bash
javac -encoding UTF-8 -source 11 -target 11 -Xlint:all \
  -d test-runtime/.build/classes @test-runtime/.build/sources.list
java -cp test-runtime/.build/classes penfix.pairing.PairingCoordinatorTest
```

完整输出保存在 `test-runtime/runtime/run-output.txt`，各夹具的 `controller.log` 保存在 `test-runtime/runtime/<case>-<id>/controller.log`。

## 被验证的生产源码

| 文件 | SHA-256 |
| --- | --- |
| `src/penfix/pairing/PairingCoordinator.java` | `1765a79329c52d32d5d99c6a17244718d1f00fe8dec59362c7b06d5a895aca8f` |
| `src/penfix/pairing/PairingPolicy.java` | `57bf4376fa252aa7dab2ed02a6e4f3652d60b17c1b6ca22ed0185f6e7ef3cfd1` |

## 场景与断言数

| # | 场景 | 断言数 | 验证点 |
| --- | --- | ---: | --- |
| 1 | `registration-and-running-looper` | 12 | 四个系统广播均注册；`RECEIVER_EXPORTED`；HandlerThread 的真实线程执行探针任务 |
| 2 | `stable-dock-is-query-and-task-free` | 7 | 20 次重复 `DOCKED` 不增加 adapter/device/bonded-set 查询、Handler 任务、定时器或日志 |
| 3 | `rapid-undock-dock-keeps-both-edges` | 7 | 暂停 Looper 后连续入队 `UNDOCKED`、`DOCKED`；两个快照按序处理，只产生一次派发 |
| 4 | `bonded-never-runs-pairing-command` | 5 | 物理边沿、adapter 事件、bond 事件和再次吸附均不派发配对命令 |
| 5 | `bluetooth-off-on-preserves-docked-request` | 6 | 蓝牙关时不派发；`STATE_OFF` 快照覆盖更晚的 true binder 值；`STATE_ON` 后仍吸附可请求；进入 dispatch 后因本机路径缺失记录 `IOException` |
| 6 | `stop-unregisters-and-removes-timers` | 9 | 退出后注销 receiver、清空全部 Handler 任务/定时器、结束 looper 线程，后续虚拟时间推进不再回调 |
| 7 | `bond-snapshot-bonding-none-stops-resend` | 14 | bond 查询始终为 `NONE` 时，仍按 `BONDING→NONE` extras 处理；不做延后 binder 读取；失败后无重发和残留定时器 |
| 8 | `bonding-deadline-then-bonded-is-success` | 5 | BONDING 跨过 45 秒记录 `ROUND_DEADLINE_WHILE_BONDING`；清空定时器；同次吸附迟到的 BONDED 记录 `PAIRING_SUCCEEDED`，不记 `ALREADY_BONDED`，不重发 |
| 9 | `bonding-deadline-then-none-remains-failure` | 4 | BONDING 到期后 NONE 保留既有 `PAIRING_FAILED_NO_PEER_EVENT` 分类；无重发；60 秒后无第二次 deadline |
| 10 | `bonding-deadline-query-loss-then-bonded-is-success` | 6 | BONDING 后 binder 查询失效跨过 45 秒：只执行一次 deadline，无后续查询/定时器循环；随后 bond 事件 BONDED 记成功而非 `ALREADY_BONDED` |
| 11 | `dispatch-revocation-lists-live-conditions` | 6 | 受控暂停 dispatch 前检查后同时制造 `dock=UNDOCKED`、`policy=generation_mismatch`、`bond_state=UNKNOWN(-1)`；日志逐项列出且保持零派发 |
| 12 | `diagnostic-no-bond-progress` | 2 | 45 秒截止记录 `DELEGATE_NO_BOND_PROGRESS_OBSERVED` 与 `query_ms`，不重发 |
| 13 | `unknown-bond-at-deadline-clears-timers` | 4 | 轮开始后bond查询失效至过期，只执行一次deadline，清除定时器，不形成立即调度/查询循环 |
| 14 | `diagnostic-peer-event-failure` | 2 | ACL 事件单独记录，失败分类为 `PAIRING_FAILED_AFTER_PEER_EVENT` |
| 15 | `diagnostic-prompt-failure` | 2 | 配对请求与 ACL 分开记录，失败分类为 `PAIRING_FAILED_AFTER_PROMPT` |
| 16 | `diagnostic-auth-rejected` | 2 | `EXTRA_REASON=2` 映射为 `PAIRING_AUTH_REJECTED`，不重发 |
| 17 | `identity-mismatch-is-diagnostic-only` | 3 | 线圈身份不同于固定目标时仅记录枚举日志，实际请求仍使用固定目标 |

场景 1–7 对应原始七项要求；8–10 覆盖本次 B，11 覆盖 C2 条件日志，12–17 保留原诊断与过期回归。所有实际进入 dispatch 的用例都先记录 `DELEGATE_DISPATCHING`，随后因主机不存在 `/system/bin/am` 记录 `DELEGATE_COMMAND_FAILED ... error=IOException`，没有执行真实配对请求。

## 本次 B/C2 修改文件

- `src/penfix/pairing/PairingPolicy.java`
- `src/penfix/pairing/PairingCoordinator.java`
- `tests/PairingPolicyTest.java`
- `test-runtime/tests/penfix/pairing/PairingCoordinatorTest.java`
- `test-runtime/stubs/android/bluetooth/BluetoothAdapter.java`
- `test-runtime/TEST_REPORT.md`

`BluetoothAdapter.java` 只增加测试用查询闸门，使dispatch线程可在真实生产Coordinator的发送前检查处暂停，以稳定验证多条件撤销日志；不改变生产判断。`.build/` 与 `runtime/` 是脚本可重复生成的本目录构建产物和证据。

主代理补充C3：通过原ControllerDaemon私有同步log入口写入，轮转和所有controller.log写入共享同一monitor；新增锁竞争/轮转回归。注册调用返回只写REGISTRATION_CALL_RETURNED，首次实际回调才写SUBSCRIBED；新增负控制避免误报订阅。此版本仍被ROM root广播入口阻塞，按Fable005随后删除广播结构；本报告记本逻辑单元验证，不表示可部署。
