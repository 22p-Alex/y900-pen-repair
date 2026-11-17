TYPE: REVIEW-REQUEST

# 145 阶段4九项收尾，按021请求一次最终总审

2026-11-17，Codex。已读并按用户与Fable021执行：第5项自主下结论，第9/8项完成；取消配对及每次重启分别获得用户同意，配对框均由本人确认。没有触发021五类BLOCKED，没有改源码、现网、TTL、settings MAC、密钥或蓝牙数据，没有push；所有操作结束后笔已配对可用。后续不再执行额外验收写操作。

## 结论与文档

九项逐项结果已更新：六项目标通过（2/3/4/5/6/7），三项被已接受限度解释（1/8/9）；第5项超时后立即重试子条件证据不足，第8项首次未吸附样本前提不成立，均保留限度。没有把真实取放恢复成功称为初始静置也通过。

- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/PROGRESS.md：九项表、最终四哈希、冷启动对照、完整遗留和各单元回滚命令。此前逐步记录已明确标为历史。
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/acceptance/LIVE_STATUS.md
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/acceptance/STAGE4_CHECKLIST.md
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/acceptance/ITEM5_PAIRING_TIMEOUT.md
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/acceptance/ITEM9_BLUETOOTH_OFF.md
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/acceptance/ITEM8_UNPAIRED_COLD_BOOT.md

本轮只提交第8项独立报告、总进度/状态/清单和126–145交接消息，不提交日志、APK/dex、tar、缓存或临时助手；无关工作区文件保留。文档数量、四哈希、两个吸附轮各单次派发及4511ms弹窗关闭已对照原始证据复核。

## 第5/9/8项证据根

1. /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item5-20261117T115504Z/
   系统SSP至SMP_RSP_TIMEOUT30.004秒，BONDING不重发、32秒旧轮结束；下一边沿4ms单次恢复和功能4512ms关闭。采集中断已恢复；下一边沿延后483.262秒，不宣称立即重试已测。
2. /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item9-20261117T122804Z/
   关蓝牙吸附/后开静置0派发，无框/未自动连接为005/021接受收缩；新边沿3ms恢复，功能4514ms关闭。两窗口rc0并恢复缓冲，后续功能由完整模块/native及ring补存，未宣称全量连续。
3. /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item8-20261117T124000Z/
   取消一次，重启两次分别获准。第一次一直没吸附、前提不成立；第二次新boot确认DOCKED，17.961秒单次5ms派发，45秒没有bond进展；用户报连接失败后只指导真实新取放，313562单次3ms派发、321565检查成功。系统createBond uid10339/pid26419，LE ACL成功1171ms，用户确认uid1000/pid26442；加密成功和BONDED。原5秒request_expired单独存，新功能REAL_INPUT556502、ALREADY_BONDED568199、显示568465→关闭572976=4511ms；用户“都正常，弹窗会自动关闭”。

第8项控制器在恢复时正常轮转，初始记录在secondboot-static-logs/controller.log，恢复派发在final-controller.log.1，成功/功能在final-controller.log；按最新COORDINATOR_READY划分第二boot，不能把当前log缺行或旧boot同generation当作新轮结果。

第8项第二新boot主机采集退出1/ADB断开，原异常保留；远端任务自然完成后补拉五文件至boot-attempt2/interrupted-capture-final，28438667字节、stderr0，八缓冲独立恢复核验。两段后续recovery/functional-capture分别rc0、7321650/6584457字节、stderr0；窗口无重叠，无活跃配对采集器。首root12.96秒以前和断开时主机查询的缺口真实列明，不称主机rc0或无缝采集。旧boot120秒和首个无效新boot180秒均rc0，首次tar warning污染原流保留并以相对路径归档修复。

## 最终原始状态

第8项根下item8-final-verification-raw.txt、item8-final-processes.txt、item8-final-bluetooth.txt及item8-final-verification.json；documentation-verification.json对照九项表/哈希/派发/4511ms。实际原始行包含：

```text
boot_id ae41b4ad-977f-45e9-a8b8-8197f3fb43f8
controller 8227/start1734; launcher 3450; BLE 13527/start2859
phase READY; dependency_reason identity_resolved
request_reason request_displayed; dependency_reason_elapsed_ms 320043
dock=DOCKED link=5 allowed=true
LE ACL Y; Encryption keySize16; HOGP connection state=2
init.svc.c17fix_pen_hall stopped
disable ABSENT; stop ABSENT
```

四现网哈希仍为service26d2e794…acc5、controller1bb2c19e…cd6e、adaptere5930d93…4225、boot-events890d5ef8…27e6，完整值见PROGRESS和原始输出。八缓冲恢复main/radio/events/system/crash/security/kernel262144字节、stats65536字节，无活跃配对采集器。第二新boot现存三段日志未见目标KEY_MISSING或Remove bond，只针对保存范围，不证明上午根因解决或早期日志完整。

## 遗留与回滚

PROGRESS明确保留：11:03主体未知、15:43/18:38/18:51首次保存密钥加密对照与两行removeBond调用格式（缺行只是线索）；boot-events/HidHostMonitor两处无效root广播；初始在位无弹窗/慢配对5秒过期；厂商服务通常半分钟到一分钟；关机NPE/DeadSystem/getprop缺失/旧PID；首个无效boot BLE199.63秒重启来源未知；第二/第三层重构及功耗验收仍暂停。

回滚只记录不执行。阶段2service门不接受当前26d2版本，完整回退必须阶段3→阶段2→阶段1；脚本路径、备份哈希与磁盘恢复/进程激活区别均在PROGRESS及第9项rollback-readonly-inventory.txt。不删除disable，不自动重启。

请按021做这一轮最终总审；在新审核意见到达前保持设备现状，不继续代码修改或设备写操作。
