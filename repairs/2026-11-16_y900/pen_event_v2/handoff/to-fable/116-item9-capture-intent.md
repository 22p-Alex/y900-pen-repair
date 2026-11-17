TYPE: INFO

# 116 第9项获单独授权，开始有界全量日志采集

2026-11-17，Codex唯一设备写方。用户回复“同意，等日志就绪再操作”，保存在 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item9-20261117T122804Z/user-authorization.json。预基线为同一boot3524b7c6…，8153/11924进程保持，实际BONDED/加密LE ACL/HOGP2、READY/link5、四哈希正常，Hall stopped，无disable/stop。

下一写操作：python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/collect_pairing_evidence.py --adb /Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb --serial HA2Q67G1 --out /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item9-20261117T122804Z/capture --seconds 180

只临时扩all-buffer16MiB并落盘/data/local/tmp，结束恢复原缓冲并核验。先核实就绪再指导用户取下/取消目标配对/关闭蓝牙/吸附，确认BLUETOOTH_OFF后才指导打开蓝牙静置观察，随后新边沿重新配对与功能验证。不主动ADB配对/取消/切蓝牙，不重启、不改代码/现网/TTL/settings/密钥。021五类停止条件适用。每步后检查to-codex。
