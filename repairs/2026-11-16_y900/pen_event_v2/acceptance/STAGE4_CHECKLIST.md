# 阶段 4：九项实机验收清单

来源：`handoff/to-codex/001-implementation-plan.md` 第 3 节七项，`003-stage-0-review-and-stage-1-design.md` 追加两项；按 `005-stage-1-no-broadcast.md` 修订后的能力边界解释结果。入口移除通过并安装后才开始，逐项向用户发 NEED-USER，不把阅读清单当作同意重启、解绑或配对。

实时结果见 `LIVE_STATUS.md`。九项已完成：第2项由019通过，第4项获020独立审核通过；第5项由Codex按021自行判定目标通过（立即重试的时间条件未测），第9/8项按已接受限度解释且新边沿恢复/功能目标通过，见 `ITEM9_BLUETOOTH_OFF.md` 与 `ITEM8_UNPAIRED_COLD_BOOT.md`。第8项取消一次配对、两次重启均逐次获准，第一次未吸附的无效样本另列。以下清单保留验收目标，最终判定以PROGRESS.md及021边界为准。

目标设备 HA2Q67G1，目标笔 DC:EB:4D:06:AC:79。所有项目记录：项目号、用户授权和操作结果、boot_id、设备单调时间与主机时间、controller.log 完整增量、桥接状态（含三个诊断字段及 request 时间线）、当前真实 bond 状态与 HID/ACL/加密快照。冷启动还记录新 boot 的 launcher.log 增量和宿主 PID/starttime；不把跨 boot 的累计旧日志算作新结果。

| 项目 | 用户要做什么 | bond 与重启影响 | 预期及要核对的日志 |
| --- | --- | --- | --- |
| 1 已配对、冷启动、笔在位 | 保持吸附，同意一次整机重启；启动后解锁，先保持笔不动观察约 90 秒，再按提示写两笔 | 计划保持 bond；整机重启，可能暴露旧密钥问题 | COORDINATOR_READY、ALREADY_BONDED，0 次 DELEGATE_DISPATCHING，最终 READY/连接正常；新 boot 无 BOOT_ENTRY 调用。原验收目标包含不用额外取放即出现并自动关闭电量弹窗，须单独核对，不能由 READY 推定弹窗出现 |
| 2 已配对、冷启动、笔不在位 | 取下笔，同意一次重启；解锁后先等宿主 READY，再吸附并写字 | 计划保持 bond；整机重启 | 初始 UNDOCKED，真实吸附后 ALREADY_BONDED，0 派发；request_displayed 或已证明的厂商显示路径，约 4.5 秒自动关闭；新 boot 无 BOOT_ENTRY 调用 |
| 3 连续取放 | READY 后做三轮取下/吸附；一轮弹出后立即取下，一轮保持吸附至少 6 秒，穿插写字 | 不改 bond；不重启 | 每轮真实边沿，已配对 0 派发；吸附弹窗、取下立即关闭、保持时约 4.5 秒关闭，无重复弹窗，书写/振动正常 |
| 4 取消配对后重新吸附并确认 | 单独同意改变配对；在系统设置取消这支笔配对，取下等 5 秒再吸附；系统弹框时本人点配对，READY 后再取放验证弹窗 | 有意 BONDED→NONE→BONDING→BONDED；不重启 | 真实边沿产生 REQUEST_KNOWN、DELEGATE_DISPATCHING/ACCEPTED，记录 dock_to_dispatch_ms；蓝牙栈 UID10339 的 createBond 与用户确认时间，查询到 PAIRING_SUCCEEDED，最终 READY。及时确认时核对原吸附弹窗；超过桥接 5 秒 TTL 时记录 request_expired，并用新的真实取放验证显示，不假称旧请求延长 |
| 5 配对框不确认、超时后再次吸附 | 再次单独同意取消配对；吸附弹框后先不点，等待本轮 45 秒结束及系统实际回 NONE，再取下等 5 秒吸附，看到新框后确认 | 有意取消配对并再次配对；不重启 | 进入 BONDING 后不重发；45 秒仍 BONDING 记 ROUND_DEADLINE_WHILE_BONDING，不能记成用户拒绝；轮内查询或仍在原吸附会话的真实线圈回调观察到回 NONE 时才记 QUERY_BONDING_RETURNED_NONE；只在蓝牙栈里观察到失败时，不要求协调器一定有该行。截止后无轮外定时查询/派发；下次真实边沿有且只有新一轮并最终 BONDED。若原系统配对仍在进行，先记录并等结束，不能把 BONDING 中不再弹框算失败 |
| 6 已配对、蓝牙关闭再开启、笔在位 | 确认已配对；保持笔吸附，按提示关闭再开启蓝牙；先保持不动观察恢复，再写字/取放 | 主动断开链路；不取消 bond、不重启整机 | bond 保留；最终 link=5/allowed=true、READY；0 次重新配对派发。自动回连、恢复时间和回连期间异常独立记录；若必须取放才恢复，记原目标未通过，不用后续恢复覆盖失败 |
| 7 息屏吸附、亮屏 | 已配对且 READY，先息屏后吸附，约 2 秒内亮屏；再一轮息屏吸附等至少 6 秒再亮屏 | 不改 bond；不重启 | 息屏不显示，不持有残留卡片；期限内亮屏可完成待显示请求；超过默认 5000ms TTL 记 request_expired，亮屏不重放旧请求。重新取放可正常显示。分开记录 SHOW_SKIPPED、screen_allowed、request_reason，0 配对派发 |
| 8 未配对、冷启动、笔一直在位 | 单独同意取消配对和一次重启；取消后保持笔取下，避免在旧 boot 触发新一轮；在关机/重启期间按提示吸附，启动后观察；如有框本人确认，无响应后重新取放恢复 | 有意取消配对并可能重新配对；整机重启 | 在新 boot 初始 DOCKED 按一次边沿处理；蓝牙已开且 NONE 才可派发，蓝牙关则 BLUETOOTH_OFF 结束。静止吸附可能错过笔可连接窗口，按实际 QUERY_NO_BOND_PROGRESS_OBSERVED/QUERY_BONDING_RETURNED_NONE/截止仍BONDING区分；同轮不自动重开。先记录静置结果，再用新边沿恢复，不把后者当成静置通过 |
| 9 未配对、吸附时蓝牙关、之后再开 | 单独同意取消配对；取消后保持笔取下，关闭蓝牙再吸附；保持在位开启蓝牙观察，然后取下等 5 秒再吸附并确认系统框 | 有意取消及重建 bond；切换蓝牙、不重启整机 | 吸附时 BLUETOOTH_OFF，本轮结束；后来开启不自动派发，这是 005 接受的收缩。下一次真实吸附才 REQUEST_KNOWN/DELEGATE_DISPATCHING，确认后 BONDED/READY。若蓝牙栈自行配对/回连，单独标明主体，不能归给协调器 |

## 已知行为和验收风险

三次既有冷启动宿主在开机后约 29–62 秒才 READY；这是此前入口全失败时的系统行为，不能当作移除后的性能保证。开机约一分钟内吸附没有弹窗应先按宿主依赖核对，记录等待时长。第 2 项等 READY 才吸附，避免把早期请求过期和连接失败混在一起。

第 1 项“从开机一直吸附就自动显示”实测未达到，Fable018接受为本轮已知缺口。现有桥接源码 `refresh()` 只在 `primed && lastDock==0 && dock==1` 时创建吸附请求；初始读到 dock=1 本身不创建它。不能把 READY 或用户随后重新取放的成功称为初始自动显示通过，不在本轮改显示逻辑。

配对协调器一轮 45 秒和桥接显示请求 5 秒是两种独立期限。系统配对超时以系统实际日志为准；协调器期限不会取消 createBond 或撤销用户稍后确认。45 秒后才成功，若仍在同一次吸附会话，后续真实线圈回调查询到 BONDED 可补记 PAIRING_SUCCEEDED；若先取下再吸附，UNDOCKED 会清除旧会话的待结果标志，新会话只记 ALREADY_BONDED，不能称为补记旧轮成功。若另加晚确认观察，作为第 5 项的附加子步骤，先再次征得改变 bond 的同意。

## 取证、停止与恢复

第 4、5、8、9 项任何取消配对之前，先发日志写操作 INFO 并启动 `reviewer/collect_pairing_evidence.py`，确认完整 all-buffer 采集已工作，再允许用户操作。第 1、2、8 项重启前也先启动旧 boot 采集并归档，ADB 恢复后立即另开新 boot 采集，逐 boot 记录。**现脚本是最多 180 秒的单次在线窗口，不保证跨重启连续；新 boot 中早于 ADB 恢复的日志可能缺失，必须如实标注。** 冷启动的具体采集衔接在执行前核对，不能直接让原进程跨 reboot 并假称不中断。

标准在线采集命令（输出目录每项用新的唯一目录）：

```sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/collect_pairing_evidence.py \
  --adb /Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb \
  --serial HA2Q67G1 \
  --out /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item-N-unique \
  --seconds 180
```

不加过滤，增大至 16M 后恢复原缓冲。每次确认缓冲恢复，并拉回原始日志及蓝牙前后快照。不中途清日志、不清蓝牙数据、不改 settings MAC、bt_config 或密钥；配对框只由用户本人确认。若 Remove bond 再现，立即停止下一项，保存调用方行以及前后 50ms 蓝牙进程全部记录，发 BLOCKED；主体未知则如实未知。任何模块 disable 或状态异常不自行删除标记，不用额外自动配对掩盖现场。

每项报告区分目标通过、可重复失败、被已接受限度解释、证据不足四种，不把“最后重新取放恢复”概括成整个项目通过。所有涉及 bond 变化的项目结束时让笔恢复到 BONDED、连接/READY、书写/振动/弹窗正常。021已替代原逐项REVIEW-REQUEST流程，第5/9/8项自主完成后合并一次最终总审。

## 013 指定的执行顺序与停止条件

Fable 正式审核 `handoff/to-codex/013-entry-removal-and-stage-4-checklist-review.md` 通过本清单。按项目号 3 → 7 → 6 → 1 → 2 → 4 → 5 → 9 → 8 执行，先验证已配对状态，再集中处理 bond 风险。

前五项（3/7/6/1/2）任何一项出现 KEY_MISSING、bond 丢失或 Remove bond，立即停止，发 BLOCKED，不进入取消配对项目。第 4 项若协调器不派发或派发后配对失败，也先停止送审，不继续 5/9/8。取消配对的四项各自单独送审；其余项目可连续几项合并送审。

冷启动新 boot 的 logcat 缓冲会复位。不能依赖重启前的 16M 设置；ADB 恢复后先在新 boot 扩缓冲再开始读取。早于 ADB 的日志能保留多少算多少，明确记录缺口。第 1 项若连接正常却初始不弹窗，记为已知缺口，不在本轮修改桥接状态机。

## 021 最新自主收尾边界

用户与Fable021取消了013/019/020的逐项等待审核门；第5项结论、第9/8项由Codex自行判断并完成。取消配对和重启仍逐次同意，框本人确认，不改源码/现网/TTL/密钥或push。仅021列的五类异常停止发BLOCKED；蓝牙后开不派发、未配对冷启动静置失败、原吸附5秒过期以及偶发ADB/采集中断按已接受边界记录和恢复。全部结束一次最终REVIEW-REQUEST，不再逐项送审。
