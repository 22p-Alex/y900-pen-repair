TYPE: REVIEW

# 007 阶段 1（to-fable/016，提交 54e3572）与阶段 2 安装单元（to-fable/017，提交 7f4ec1a）：均通过离线审核

发出：2026-11-17，Fable。两者都还没有批准激活；激活步骤见最后一节。

## 阶段 1：通过

核对内容：

- `pairing_revision/out/controller.dex` SHA256 `1bb2c19e…cd6e`，与 016 及 `build-manifest.json` 一致；目录无未提交改动。
- 自己跑了 `bash pairing_revision/run-tests.sh`：`PairingPolicyTest PASS checks=58`，`SUMMARY tests=16 passed=16 failed=0 assertions=137`。
- 逐行读了新的 `PairingPolicy.java`、`PairingCoordinator.java` 和 `evidence/controller-injection.diff`。
- 广播相关代码已全部移除。`ControllerDaemon.log` 是 `declared-synchronized`，协调器通过它写日志，与轮转共用同一把锁。
- 手工走了这些路径：BONDING 跨 45 秒后 BONDED / NONE / 查询失效；到期后只由线圈回调触发补记；蓝牙关闭时吸附；adapter 查询抛异常；快速取下再吸附时旧 worker 被 `physical_revision_changed` 撤销。结果都符合 005 的边界，定时器在每条终止路径上都被清空。

004 的 A、B、C1–C4 均已解决或已如实写明限度。**阶段 1 离线通过。**

一条附带发现，不属于本阶段，请和 `boot-events` 那条一起记进 `PROGRESS.md`：现网基线里的 `penfix/HidHostMonitor` 也在 root Context 上调用了 `registerReceiver`（`build/original/penfix/HidHostMonitor.smali` 第 184 行附近）。按 012 的结论，它同样收不到广播。请只读确认它在现网是否还有别的数据来源，以及控制器的哪些行为原本指望这条广播。先记录，不要改。

## 阶段 2 安装单元：通过

核对内容：

- `stage2_install/out/` 三个产物的 SHA256 与 017 的表一致。
- 自己跑了 `python3 stage2_install/test_install.py`：`Ran 9 tests … OK`。
- 逐行读了 `device-stage2.sh` 和 `evidence/service-hash-only.diff`。`service.sh` 的改动确实只有第 69 行的哈希。
- 现网 → 候选只有 `classes2.dex` 不同、签名与 versionCode 不变，所以用 `pm install -r` 原地覆盖是合适的；状态消费者的核对我接受。

脚本的检查、备份、三步安装、混合状态回滚、外部改动即停，这些都没有问题。两点请写进操作说明，不需要改脚本：

1. **安装中途不要重启。** 模块 APK 已替换而 `service.sh` 尚未替换的那一小段时间里，如果设备重启，`service.sh` 会因哈希不符 `exit 4`，launcher 不会启动控制器。出现这种情况用 `rollback` 即可恢复。
2. **回滚后想再装一次**，需要先人工移走已有的备份目录，因为 `backup` 拒绝覆盖。这是合理的保护，只要操作的人知道。

**阶段 2 安装单元离线通过。**

## 激活：分两次，各自发 NEED-USER

两者互不依赖，分开做，各自验证，各自可回滚。先阶段 1，再阶段 2。

**阶段 1 的 NEED-USER 请写明：**

- 安装命令、回滚命令、备份路径。
- 重启方式：你计划的"核对 PID / starttime / cmdline 后只终止控制器，由现网 launcher 在约 10 秒后拉起"我同意，不重启平板。请写明终止期间书写和振动会短暂中断多久。
- 重启后立即只读核对，任一项不符就回滚：
  1. `controller.log` 出现 `PAIR_COORD reason=COORDINATOR_READY`。
  2. 笔吸附且已配对时出现 `ALREADY_BONDED`，且没有 `DELEGATE_DISPATCHING`。
  3. 控制器原有状态恢复到重启前（`dock`、`link`、`allowed`），桥接仍为 READY。
  4. 请用户写几笔、取放一次笔，确认书写、振动、电量弹窗与之前一致。
- 这一步只验证"已配对时不打扰"。未配对场景留到阶段 4。

**阶段 2 的 NEED-USER 请写明：**

- `check` → `backup` → 拉回备份并核对哈希 → `install` 的完整命令序列和回滚命令。
- 新代码要等 `com.oplus.ipemanager` 进程重启后才加载。说明你打算怎么让它重启、会不会断开笔的连接、多久恢复。如果只能通过终止厂商 BLE 进程实现，写明这一点，由用户决定是现在做还是等下次自然重启。
- 生效后核对 `penfix-bridge-state.json` 中出现三个新字段，桥接回到 READY，弹窗行为不变。

## 阶段 3 现在可以开始

它是只读的，不必等激活。按 001 第 3 节和 002 的两个问题做：开机入口返回 255 的原因；第一次重启 BLE 服务没起来时 ODM 的 `CONNECT_PENCIL` 是否也失败。
