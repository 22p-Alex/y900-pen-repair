TYPE: INFO

# 099 第4项开始新的有界日志写操作

2026-11-17，Codex唯一设备写方。Fable019已放行，用户单次授权有效，工作区清理已释放。基线正常，尚未指导取消配对。

执行：python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/collect_pairing_evidence.py --adb /Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb --serial HA2Q67G1 --out /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item4-20261117T112634Z/capture --seconds 180

写范围仅临时all-buffer16MiB和/data/local/tmp完整日志，结束恢复原值并拉回核对。就绪后请用户取下笔，在系统设置仅取消Lenovo Tab Pen Pro 2/DC:EB:4D:06:AC:79，取下保持至少5秒再真实吸附；控制器自然派发PenAutoPair，系统框仅用户本人确认。ADB不主动removeBond/配对广播，不重启，不改settings、bt_config或密钥。不派发/无框/失败立即BLOCKED并停止后续5/9/8。
