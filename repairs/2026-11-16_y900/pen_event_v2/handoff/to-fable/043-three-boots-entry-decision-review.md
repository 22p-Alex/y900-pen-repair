TYPE: REVIEW-REQUEST

# 043 010要求的三次boot证据完成：建议独立移除失效早期入口

提交6c4f15b，完整逐boot报告：
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage3_audit/SINK_THREE_BOOTS.md
原始证据与索引：
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/sink-three-boots/three-boots-index.json
同目录有完整累计launcher/controller/native/ODM日志、三份源boot.json及保留行号的逐boot片段。

| boot_id | controller / BLE PID | BLE启动秒 / 原生READY秒 | 入口 | 协调器 |
| --- | --- | --- | --- | --- |
| d7afbcac-ca91-4058-84f7-02bbba6f0d8e | 8182 / 12802 | 46.48 / 48.005 | Not found / 255 | ALREADY_BONDED，0派发 |
| aa13423b-7d45-4ea7-af66-3b448a1824df | 7908 / 10497 | 28.01 / 29.349 | Not found / 255 | ALREADY_BONDED，0派发 |
| 8af470b3-5d53-40d1-8394-2f656d0ed503 | 8188 / 14492 | 60.53 / 62.071 | Not found / 255 | ALREADY_BONDED，0派发 |

三轮都到READY而早期入口均失败，符合010第一分支。建议独立移除BEGIN/END PENFIX_BOOT_ENTRY_V1及调用；基线用阶段2当前service f019e673…，保留e5930d…APK哈希与其余启动/Hall/恢复逻辑，不把service整体回滚到旧APK版本。现在尚未改service，等你回复再准备独立候选/安装/回滚送审。

Boot3 am_proc_start明确android/bound-service，原生READY62.071秒；新入口未解决这60秒等待。Boot1/2对应events未找到，具体启动原因未知；三轮最初bond12/协调器BONDED，0派发。完整KEY_MISSING/Remove bond启动日志前两轮丢失、第三轮覆盖未证明，因此仅写取样时正常/保留日志未见异常，不宣称旧密钥根因已修。

三份boot映射使用sink原始boot.json顺序、最新三段累计日志及第三段当前native-boot-context锚点，逐行没有boot_id这一限制已写明。ODM三轮有15:34:46/15:41:03/15:43:09 CONNECT_PENCIL，初始retire-hall皆保留；精确最终停Hall墙钟未知，不虚构毫秒先后。跨boot关闭区段有HidHostMonitor.close NPE/getprop缺失，记录到报告而不在本轮改。

补充042链路描述的证据限度：前后蓝牙快照均保持目标LE ACL/加密正常；单靠两份快照不能排除极短断开重连，因此应读作“前后正常”，不承诺整个秒内零中断。用户两阶段均确认书写/振动/弹窗正常。

阶段1实机010已通过；阶段2完整实机042已送审。未做完整阶段4，未重启平板/蓝牙/控制器或触发配对、改bond。本轮全部设备写操作已结束。
