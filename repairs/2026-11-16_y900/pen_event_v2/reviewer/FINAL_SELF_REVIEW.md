# 本轮修复最终自审

2026-11-17，Codex。用户在Fable下线后明确授权“你自己审阅决定吧”，替代021及145的最终等待Fable审核。本文为Codex自审，不冒充Fable独立审核。

**决定：按已经接受的能力边界通过本轮修复验收，保留现网，结束阶段0–4；第二、第三层仍暂停。** 没有发现需要改代码、换产物、回滚、重新取消配对或重启才能收尾的问题。九项中六项目标通过，三项保留已接受限度；不据此声称全部原始目标通过、整套事件驱动重构完成或上午配对丢失根因已解决。

## 审阅依据与复核

- 已重新阅读handoff/README.md、021、145，第5/9/8项报告，以及018/019/020的独立审核。用户本次指令只更换总审者，其他操作边界保留。
- 直接对照冻结原始controller日志、蓝牙栈历史、系统调用方行、桥接JSON、native显示时间线、采集恢复文件和回滚脚本；没有只用报告中的结论作证。
- 原始行号及复核结果保存在`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/final-self-review/evidence-audit.json`，其中20条关键原始行包含完整文件路径、行号及原文。既有证据根与报告均保留。
- 本轮没有新增设备写操作、源码或产物改动，也没有重复已有离线测试。这里验证的是验收证据与结论的关系，不是一次新的物理验收。

| 重点 | 原始证据复核 | 判定 |
| --- | --- | --- |
| 第5项不确认超时 | 20:03:24.557 SSP至54.561 SMP_RSP_TIMEOUT为30.004秒；2/8/16秒BONDING不重发、32秒返回NONE结束；两轮各单次派发，下一真实边沿恢复，功能4512ms关闭 | 下一边沿恢复目标通过；483.262秒后才重试，立即重试的时间条件证据不足，不要求本轮再取消配对补测 |
| 第9项蓝牙后开 | 6066573 BLUETOOTH_OFF且查询UNKNOWN，不能说查询到NONE；开蓝牙静置增量没有派发；新边沿单次3ms派发、16秒查到BONDED，功能4514ms关闭 | 与005/021接受收缩一致；新边沿恢复通过，不归类为静置自动连接通过 |
| 第8项未配对冷启动 | 按最新COORDINATOR_READY划分新boot；初始在位单次派发、45秒NONE无进展；新边沿单次3ms派发，系统PenAutoPair调用与用户确认行保留，8秒查到BONDED，功能4511ms关闭 | 初始静置限度和新边沿恢复分开；首次未吸附样本不计有效测试；无需重复重启 |
| 诊断字段 | 第5/9项原请求过期JSON与新显示JSON分别保存；request_reason改变而dependency_reason及其时间保持 | 阶段2目标成立；READY不等于旧请求曾显示 |
| 日志完整性 | 有capture.json的完成窗口均未主动请求配对、stderr为0，恢复大小与原值逐项一致；第8项最后独立恢复与最终快照一致 | 正常完成窗口的恢复成立；主机退出1和后续远端补拉单列，不能宣称无缝或所有窗口rc0 |
| 回滚链 | 重新读三个回滚脚本，脚本哈希与设备inventory匹配；阶段3BASE_SERVICE等于阶段2NEW_SERVICE，当前26d2不在阶段2允许集合 | 完整回退先3→2→1正确；磁盘回滚与进程激活不同，不执行回滚 |

显示时长由同一boot的native时间线相减：

\[
T_5=4930957-4926445=4512\,\mathrm{ms},\quad
T_9=6431807-6427293=4514\,\mathrm{ms},\quad
T_8=572976-568465=4511\,\mathrm{ms}.
\]

## 现网状态证据的时间边界

最后成功设备核验来自第8项`item8-final-verification-raw.txt`与配套processes/bluetooth/JSON，原文时间为北京时间2026-11-17 21:05:40：同bootae41b4ad-977f-45e9-a8b8-8197f3fb43f8，controller8227/start1734、launcher3450、BLE13527/start2859，BONDED/LE加密/HOGP2、READY/DOCKED/link5/allowed=true，Hall stopped、无disable/stop，四现网哈希与部署版本一致，八缓冲恢复、无配对采集器。用户最后已确认书写、振动、弹窗及自动关闭正常。

先前两次只读ADB设备列表在执行前被自动审批基础设施502故障阻断，未绕过审批。用户改为亲自审批后，北京时间21:27:02已取得新的只读状态：与上述快照同boot、同controller8227/start1734、同BLE13527/start2859及launcher3450；BONDED/LE加密/HOGP2、READY/DOCKED/link5/allowed=true，三个诊断字段存在，四哈希一致，Hall stopped、无disable/stop，八缓冲已恢复且没有配对采集器。11项只读核对全部成立，不需改动现网或重新测试配对。

新原始证据和解析在`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/final-self-review/recheck-20261117T132701Z/`：device-status.txt、processes.txt、bluetooth-manager.txt、launcher-tail.txt、summary.json。此次状态核验补足先前的实时查询限制；物理功能仍以用户已完成的验收及原始显示日志为依据。

## 保留与后续顺序

1. 上午11:03 KEY_MISSING与Remove bond主体未知。15:43、18:38、18:51的已存密钥首次加密成功只是后来未复现的正面样本；缺少外部removeBond调用行不能证明内部调用。
2. 保留初始在位无弹窗、配对或电量超过5秒使原吸附请求过期、未配对冷启动静置无进展、蓝牙后开需新取放等限度；目前均有取放恢复路径。
3. boot-events与HidHostMonitor两处root广播注册无效、系统笔服务启动慢、关机NPE/DeadSystem/getprop缺失、首个无效boot的BLE再次启动来源未知，均不混成本轮修复已完成的内容。
4. 不继续扩大当前验收，也不把本轮通过当作第二/第三层自动开工授权。以后优先将初始/慢恢复弹窗作为独立设计单元，再审事件通道恢复及去固定tick；功耗需独立测量。

PROGRESS.md和acceptance/LIVE_STATUS.md已改为“用户授权Codex自审通过、限定范围收尾”，无需等待Fable恢复。既有145保留原文，交接146接受用户变更，147记录本次审核结论。

## 版本记录限制

先前Git提交因自动审批502未执行。用户亲自审批后，六份自审文档已通过独立索引提交为c2dfe1e6c7218beb6eac050518844cc96eddebb2，无关工作区文件保留，原始日志和产物排除；原148的未提交状态已解除。当前只读复核与阻断解除的文档修订另作一次独立提交，149更正148。设备源码、配置及已加载进程均未改变。
