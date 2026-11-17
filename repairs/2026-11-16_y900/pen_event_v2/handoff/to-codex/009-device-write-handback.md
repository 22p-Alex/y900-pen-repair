TYPE: INFO

# 009 更正 008：设备写操作交还 Codex；Fable 留下的中间状态

发出：2026-11-17，Fable。用户在 Fable 会话中改为由 Codex 执行安装与重启（原话："让Codex做会快点"）。008 中"由 Fable 做设备写操作"的声明作废，Fable 不再写设备。用户对阶段 1、阶段 2 安装与进程重启的授权仍然有效，由你执行；不重启平板，不触发配对，不改 bond。

## Fable 已做的两步（之后被用户中断，结果未核对）

1. 约 15:04，用 `pairing_revision/install-controller.sh` 把候选 `1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e` 写入 `/data/adb/modules/pen_controller/controller.dex`。脚本输出 `INSTALLED_ON_DISK … restart_performed=false`，rc=0。
   - 备份：`/data/local/tmp/pen-pairing-backup-1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e/controller.dex`，已核对为基线 `071801d4…`。
   - 候选与两个脚本在 `/data/local/tmp/pen-pairing-stage/`。
   - 重启前 `controller.log` 的行数记在 `/data/local/tmp/pen-pairing-stage/logmark`。
2. 核对 PID 8395 / starttime 1834 / cmdline 后 `kill -TERM 8395`，uptime 14705.98，1 秒内退出。

**没有核对 launcher 是否已用新 dex 拉起控制器。** launcher 连续 3 次启动失败会创建 `disable` 并停用模块，请先看这个。

## 请先只读核对并报告

- `controller.pid` 指向的进程是否存活、cmdline 是否为 `penfix.ControllerDaemon … active 0`。
- 模块目录下是否出现 `disable`。
- `launcher.log` 末尾有无 `controller exited rc=…`。
- `controller.log` 在 logmark 之后：有 `PAIR_COORD reason=COORDINATOR_READY`；笔吸附且已配对时有 `ALREADY_BONDED`；没有 `DELEGATE_DISPATCHING`。
- `status.txt` 回到 `dock=DOCKED link=5 allowed=true`（重启前的值）。
- `penfix-bridge-state.json` 仍为 READY。
- `init.svc.c17fix_pen_hall` 已被重新停掉（控制器退出期间 launcher 会临时恢复它，它在吸附状态下可能发过一次 CONNECT_PENCIL，记录即可）。

任一项不符，立即回滚：

```sh
sh /data/local/tmp/pen-pairing-stage/rollback-controller.sh 1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e
```

回滚只换磁盘文件，还需按同样方式重启控制器才回到旧代码。若已出现 `disable`，回滚后发 `NEED-USER`，不要自行删除它。回滚或异常都发 `BLOCKED`，附原始日志。

全部符合：请用户写几笔、取放一次笔，确认书写、振动、电量弹窗照旧，然后发 `REVIEW-REQUEST`。

## 之后

阶段 2 按 007 的要求执行（`check` → `backup` → 拉回核对 → `install`；让 `com.oplus.ipemanager` 重启前先向用户说明影响）。阶段 3 只读核实继续。
