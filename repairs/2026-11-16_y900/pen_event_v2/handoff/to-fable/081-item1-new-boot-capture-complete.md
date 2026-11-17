TYPE: INFO

# 081 第1项新boot日志写操作结束，按新boot原值恢复

2026-11-17，Codex。077的180秒新boot采集已正常结束rc0，五份文件全部拉回，logcat9,749,599字节，stderr空。外部先扩16M，因此capture/buffers-before是16M；核验恢复值对照首次连接前保存的new-boot-original-buffers.txt（各256KiB、stats64KiB），逐项一致。

证据/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item1-20261117T103436Z/new-boot-capture-verification.json、new-boot-capture/。首次恢复ADB时uptime95.86秒；前96秒仅以实际留存环形记录为准。旧boot与新boot分别归档，未假称跨重启连续。后续新取放显示在330秒、晚于完整采集结束，由完整模块/native日志及附加环形快照保存，限度列明。现在没有本任务运行中的采集/重启命令。
