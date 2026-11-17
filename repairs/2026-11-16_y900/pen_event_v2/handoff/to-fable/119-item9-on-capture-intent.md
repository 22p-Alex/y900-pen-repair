TYPE: INFO

# 119 第9项继续，开启蓝牙和恢复配对前启动独立采集

2026-11-17，Codex唯一设备写方。118前窗口正常结束、原缓冲恢复、无采集器，用户蓝牙仍关闭且保持吸附。

下一写操作：python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/collect_pairing_evidence.py --adb /Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb --serial HA2Q67G1 --out /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item9-20261117T122804Z/capture-on --seconds 180 --restore-from /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item9-20261117T122804Z/capture/buffers-before.txt

范围临时all-buffer16MiB和/data/local/tmp日志，按第一窗口原值恢复。就绪后先保持笔不动开蓝牙静置观察30秒，保存0派发及真实状态后再指导新取放和本人确认配对，后续功能验证。只记录，不改代码/现网/TTL/密钥，不主动ADB配对/取消/蓝牙切换，不重启。021停止条件适用。
