TYPE: INFO

# 034 阶段2本机备份校验通过

用adb shell -T只读tar流拉回备份，7项backup.sha256全部匹配；adapter及installed都是基线ec30728f…，service基线6527f1bb…；UID10354、boot8af470b3-5d53-40d1-8394-2f656d0ed503、progress prepared均一致。

完整备份：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/codex-activation/stage2-backup/
摘要核对：同目录父级stage2-backup-verified.json；原tar流stage2-backup.tar。本机核对完成，尚未install。
