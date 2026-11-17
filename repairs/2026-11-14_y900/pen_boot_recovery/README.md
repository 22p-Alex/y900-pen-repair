事件驱动交付，替代旧轮询版本。这里只改本机 service/helper、测试、说明、diff 和验证记录；未操作 Android/ADB，未改原快照、retire-hall.sh、controller/adapter、module.prop、固件或用户设置。events/Java、boot-events.dex、设备验证和部署由主代理负责。

service 保持 Controller → 原 retire-hall → 停旧 haptic → Java观察器的顺序，固定 Android PATH 并保留 KSU BusyBox：

```sh
CLASSPATH="$MODDIR/boot-events.dex" /data/adb/ksu/bin/busybox setsid app_process /system/bin penfix.boot.NativeBootEvents "$MODDIR" "$child" 9>&- &
```

观察器不继承 FD9；清理验证完整 app_process/app_process64 argv、模块/owner参数、starttime、PGID=PID，再 TERM 私有组并 wait，拒绝对已复用的旧 PID 发信号。helper 每次只决策一次，没有 sleep、持续循环、wake lock 或长期守护；Java负责初始快照、Bluetooth/FileObserver事件和整体180秒定时器。Java应串行合并调用，并过滤 helper 自己的 state/lock/temp 文件事件。

接口（安装到原模块目录后由主代理执行）：

```sh
/data/adb/ksu/bin/busybox sh /data/adb/modules/pen_controller/recover-native-boot.sh --event OWNER_PID
/data/adb/ksu/bin/busybox sh /data/adb/modules/pen_controller/recover-native-boot.sh --probe OWNER_PID
```

stdout **仅一行**，值均无空白：

```text
NATIVE_BOOT_RESULT state=ready|wait|signalled|stop delay_ms=NUM reason=TOKEN mode=event|probe owner=PID owner_start=TICKS context=0|1 ble=PID|none ble_start=TICKS|none state_pid=PID|none ready=0|1 ready_candidate=0|1 error_ms=NUM attempts=0|1|2 link=5|unproven
```

合法调用正常返回协议时退出0，包括 wait/stop；参数非法输出 stop/bad_arguments 并退出2。Java根据字段决策；无完整结果、异常退出/超时不得推定 READY 或发送 TERM。

| 返回 | 含义 |
| --- | --- |
| ready/0/handoff_complete | event 已调用原 retire-hall 并完成交接，观察器退出 |
| ready/0/ready_probe | probe 只读证明 READY，未执行交接 |
| wait/0/bluetooth_off | 完全不干预蓝牙，等 STATE_ON |
| wait/正数/controller_warmup | 当前已证实身份失败，45秒 owner 守卫最晚到期 |
| wait/正数/identity_settle | 当前已证实身份失败，失败后15秒守卫最晚到期 |
| wait/正数/restart_cooldown | 当前已证实身份失败，上次信号后20秒守卫最晚到期 |
| signalled/1000/term_sent | 本次只 TERM 一个精确 ble；1000ms 后仅做一次恢复快照 |
| wait/0/其他 | 只等相关事件，不周期查询、不安排无证据 timer |
| stop/0/其他 | 终止并保留 fallback |

**正延迟 reason 只有上述三个；term_sent 的1000ms仅用于一次恢复后快照。**已证明当前 BOOT_ERROR、owner START/STATE归属、link=5，并且次数/token允许时才计算：

```text
due = max(owner_start_ms+45000, error_ms+15000,
          attempts>0 ? last_term_ms+20000 : 0)
delay_ms = max(0, due-now_ms)
```

wait/0 reason：awaiting_evidence、native_process_unproven、awaiting_restart、attempt_limit、evidence_changed、target_changed、readiness_changed、term_failed、decision_busy、probe_only。decision_busy表示其他调用持锁，应由串行队列保留/合并事件；不是定时轮询锁。

stop/0 reason：no_checkpoint、owner、boot_changed、disabled_or_stop、device、enable、legacy_ownership、legacy_active、invalid_runtime、invalid_time、state_invalid、state_incomplete、state_write_failed、handoff_failed。交接失败有明确截止；不假报 READY。

service 在 Controller 启动前采集、停旧 haptic 后原子发布 native-boot-context：

```text
BOOT_ID OWNER_PID OWNER_START_TICKS CAPTURE_UPTIME_SECONDS NATIVE_MARK CONTROLLER_MARK
MARK = device:inode:complete_line_byte_offset:partial_flag
```

每份日志只检查末尾最多4KiB定位完整换行。捕获时已有半行则 partial=1；helper 丢弃它后来完成的第一整条记录，避免把半行尾部误判为新事件。空文件为0:0，原先不存在为 absent；长半行无法确定边界时保守 stop。suffix最多64KiB，日志替换/截断、旧boot/owner或无效context拒绝。context仍为6字段，MARK现为4字段，旧三字段MARK不接受。

守卫固定：原模块路径；device=TB522FU/model=OPD2511/platform=sun/SDK37；enable、disable/stop和legacy所有权；controller.pid、完整 ControllerDaemon argv和starttime。精确 pidof com.oplus.ipemanager:ble 获取候选，仍验证唯一性、完整cmdline和真实starttime。READY必须是 fresh suffix中该pid在starttime之后的记录，且native-state.pid匹配。BOOT_ERROR无PID，仅接受checkpoint后出生的准确ble；Controller status必须精确匹配本次owner的START/STATE日志且link=5。不修改身份、不重配、不启动全app、不force-stop、不写disable。

跨事件状态 native-boot-recovery.state：

```text
v1 BOOT_ID OWNER_PID OWNER_START_TICKS ATTEMPTS LAST_TERM_MS TOKEN1 TOKEN2 OWNER_LOG_START_MS PHASE
TOKEN=PID:START_TICKS，空槽=-；PHASE=stable|reserved
```

固定 native-boot-recovery.lock/FD8非阻塞flock，umask077、临时文件和原子rename保护事务。最多2次，同PID:starttime不重复；新owner只有有效新checkpoint才可替换旧预算，损坏状态不重置。先保存reserved再TERM，最终stable提交记录**信号后的时间**保证20秒冷却。若中断留下reserved且尚无READY，stop/state_incomplete阻止不确定的第二次信号；后来真实READY仍可交接。锁仅在一次决策中持有，外部Android命令关闭FD8，退役前释放。

实机兼容证据（主代理提供）：KSU BusyBox ash 的 kill 内建把 `--` 当作非法 PID，临时命令组超时实测出现 `sh: invalid number '--'`。三处组清理已改为显式信号后直接负 PGID：`kill -TERM "-$recovery"`、`kill -KILL "-$group"`、`kill -KILL "-$retire_job"`；不会依赖 timeout 单杀 runner 来代替整组清理。不带 `--` 的设备验证由主代理完成，本任务未操作设备。

属性、蓝牙设置（cmd settings）、pidof和CLK_TCK查询单命令timeout2秒/+1秒强制截止。原retire-hall调用单次3秒/+1秒强制截止；其专用命令组在超时整体KILL，helper取消时验证token/PGID并清理/reap，避免遗留子命令。恢复笔始终只TERM校验过的ble，这个强制截止仅针对本任务启动的交接命令组。

probe完全只读：不创建/写context、state、lock、日志或ownership，不TERM/startservice/retire-hall。当前旧launcher无checkpoint可报告 stop/no_checkpoint context=0 ready=0 ready_candidate=1；无需重启已经恢复的模块来生成凭据。

验证：

```sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-14_y900/pen_boot_recovery/tests/verify.py
```

测试运行生产决策/parser/状态读写，只适配I/O，使用多个独立shell事件共享真实原子文件与flock。覆盖精确45/15/20秒、重复/并发两次上限、READY交接、BT-off零写入及ON恢复、旧boot/pid/日志/owner重用、probe哈希不变、完整/半行checkpoint、reserved中断和后续READY、私有PGID清理及嵌套timeout argv引用。真实/proc样本验证1884→18840ms、160620→1606200ms（CLK_TCK=100），两脚本通过/bin/sh -n。见validation.txt与patch.diff。

边界：上述 KSU kill 兼容性来自主代理实机结果；本地测试覆盖修正后的实际清理函数与嵌套 trap 参数。本地测试不代替广播/FileObserver、系统重绑、命令组超时完成效果或原退役的设备验证。mtime/相近毫秒数不能代替fresh证明。最后starttime检查与kill之间仍有纯shell无法消除的极短竞态。原Controller失败/disable/fallback规则保持原样，helper退出不增加失败计数。
