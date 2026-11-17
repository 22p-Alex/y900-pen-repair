# PairingCoordinator 主机侧测试报告

执行日期：2026-11-17（Asia/Shanghai）

## 结论

- 最终结果：**13/13 场景通过，75 条断言，0 失败**。
- 最近一次实际运行耗时：394 ms。
- 编译无警告：`runtime/compile-output.txt` 为 0 字节。
- 测试直接编译真实 `../src/penfix/pairing/PairingCoordinator.java` 与 `PairingPolicy.java`；未复制生产逻辑。原12项由子代理完成；主代理随后补查发现UNKNOWN_BOND到期会保留过期deadline，新增第13项真实类回归并修正policy，后测全部通过。
- 未连接设备、未执行 Git、未发真实配对广播。主机上 `/system/bin/am` 不存在；`run.sh` 若检测到该路径存在会拒绝运行。

## 命令

从任务根 `/Users/22p/Documents/ChatGPT/Andriod/repairs/2026-11-16_y900/pen_event_v2/pairing_revision` 执行：

```bash
./test-runtime/run.sh
```

脚本实际使用的编译与测试命令：

```bash
javac -encoding UTF-8 -source 11 -target 11 -Xlint:all \
  -d test-runtime/.build/classes @test-runtime/.build/sources.list
java -cp test-runtime/.build/classes penfix.pairing.PairingCoordinatorTest
```

完整输出保存在 `test-runtime/runtime/run-output.txt`，各夹具的 `controller.log` 保存在 `test-runtime/runtime/<case>-<id>/controller.log`。

## 被验证的生产源码

| 文件 | SHA-256 |
| --- | --- |
| `src/penfix/pairing/PairingCoordinator.java` | `179d66888a2788ec6e0a1d58a9b4147225f31b0aa98720d80a0eb0fff2dcf4ff` |
| `src/penfix/pairing/PairingPolicy.java` | `b4ae1ded29806acd23d04a467eaab1a365df6ceb607fec9a8d53241982c0c416` |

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
| 8 | `diagnostic-no-bond-progress` | 2 | 45 秒截止记录 `DELEGATE_NO_BOND_PROGRESS_OBSERVED` 与 `query_ms`，不重发 |
| 9 | `unknown-bond-at-deadline-clears-timers` | 4 | 轮开始后bond查询失效至过期，只执行一次deadline，清除定时器，不形成立即调度/查询循环 |
| 10 | `diagnostic-peer-event-failure` | 2 | ACL 事件单独记录，失败分类为 `PAIRING_FAILED_AFTER_PEER_EVENT` |
| 11 | `diagnostic-prompt-failure` | 2 | 配对请求与 ACL 分开记录，失败分类为 `PAIRING_FAILED_AFTER_PROMPT` |
| 12 | `diagnostic-auth-rejected` | 2 | `EXTRA_REASON=2` 映射为 `PAIRING_AUTH_REJECTED`，不重发 |
| 13 | `identity-mismatch-is-diagnostic-only` | 3 | 线圈身份不同于固定目标时仅记录枚举日志，实际请求仍使用固定目标 |

场景 1–7 对应本任务的七项原始要求；场景 8–13 补充验证新增的只诊断监听、时间字段和失败分类。所有“进入 dispatch”用例都先记录 `DELEGATE_DISPATCHING`，随后因主机不存在 `/system/bin/am` 记录 `DELEGATE_COMMAND_FAILED ... error=IOException`，没有执行真实配对请求。

## 新增/修改文件

均在 `test-runtime/` 内：

- `run.sh`
- `stubs/android/bluetooth/BluetoothAdapter.java`
- `stubs/android/bluetooth/BluetoothDevice.java`
- `stubs/android/content/BroadcastReceiver.java`
- `stubs/android/content/Context.java`
- `stubs/android/content/Intent.java`
- `stubs/android/content/IntentFilter.java`
- `stubs/android/os/Handler.java`
- `stubs/android/os/HandlerThread.java`
- `stubs/android/os/Looper.java`
- `stubs/android/os/SystemClock.java`
- `tests/penfix/pairing/PairingCoordinatorTest.java`
- `TEST_REPORT.md`

`.build/` 与 `runtime/` 是 `run.sh` 可重复生成的本目录构建产物和证据。
