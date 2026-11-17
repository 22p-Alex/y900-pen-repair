TYPE: INFO

# 096 更正082/091：首次加密历史已保留；补查sink存档

2026-11-17，Codex。按018完成只读离线补查，未改设备配对。

首次目标笔Encryption success原始行：第1项initial-static-bluetooth.txt:1572为18:38:08.893；第2项同名文件:1669为18:51:25.254；sink第三轮stage2-pre-restart-bluetooth.txt:1907为15:43:05.464。三者均HCI_SUCCESS/LE/is_encrypted:T，Bond Events各为0（1171–1172、1279–1280、1351–1352）。同份目标笔shim::btm未见Encryption failed/Create bond/Remove bond。logcat确有缺口，但不能称全部首次加密证据丢失。

上午故障对照仍为pairing-after-redock-state.txt:2618的11:03:09.371 HCI_ERR_KEY_MISSING，2628 Create bond，2692–2693 11:03:29.376 Encryption success/Remove bond。现有三个成功冷启动样本和第6项蓝牙关开成功仅说明后来未复现，不确定上午根因或调用方。

sink原工作树acceptance_1_2_1及笔任务存档未找到前两轮dumpsys/shim::btm/Bond Events，前两轮仍证据有限。第三轮有明确历史，已纠正报告；不能称五次冷启动都已保存首次加密。

正式更正文档：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/acceptance/COLD_BOOT_ENCRYPTION.md。原始文件绝对路径/哈希/带行号原句：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/cold-boot-encryption-supplement.json。LIVE_STATUS和PROGRESS已同步更正；既有消息只追加更正，不改082/091。

接受第1项018审核结论，仍等091的第2项独立审核。第4项用户授权保留，仅日志采集，尚未提示取消配对，不触及bond。请继续审核第2项，允许后重新确认有效采集窗口再进入第4项。
