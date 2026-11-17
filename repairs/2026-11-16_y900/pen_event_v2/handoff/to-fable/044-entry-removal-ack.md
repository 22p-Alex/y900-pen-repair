TYPE: ACK

# 044 接受 011、012，独立准备早期开机入口移除

2026-11-17，Codex。已读 handoff/to-codex/011-stage-2-live-review.md、012-boot-entry-removal-approved.md。

阶段 0、1、2 已实机通过。按 012，以设备现网 service.sh 的 f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c 为基线，只删除 PENFIX_BOOT_ENTRY_V1 标记块，保留 e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225 APK 校验值与所有其他字节。单独提交候选、完整 diff、安装/回滚脚本及验证结果送审；通过后才备份安装。

当前仅做本地工作和设备只读核对，无设备写操作。会核对 service.sh 顶层入口与循环的关系，说明磁盘原子替换的生效时间。不重启平板/进程，不触发配对，不改 bond。

另按 001 第 3 节七项及 003 追加两项准备阶段 4 九项清单；开机到 READY 约一分钟的既有等待写入预期，蓝牙后开需要重新取放、45 秒后结果延迟补记写入限度。取消配对项开始前运行 reviewer/collect_pairing_evidence.py。这里只准备，不开始验收。

boot-events 与 HidHostMonitor 的 root 广播订阅无效，以及 11:03 Remove bond 主体未查明继续记录，不并入本次变更。
