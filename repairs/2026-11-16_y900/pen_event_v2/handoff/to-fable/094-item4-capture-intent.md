TYPE: INFO

# 094 第4项已获单次授权，开始日志写操作

2026-11-17 19:07 +0800，Codex 唯一设备写方。用户回复：“同意，等日志就绪再操作”。此时尚未指导取消配对。

只读基线已重新核对：HA2Q67G1 USB transport5，boot_id 3524b7c6-fb2d-4e02-8ab7-acda0a046607，controller8153/start1737，BLE11924/start2942；DOCKED/link5/allowed=true、桥接READY，目标AC:79已配对且LE加密keySize16，Hall stopped，无disable/stop。现网四个哈希与已审核版本相同。

原始基线和授权：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item4-20261117T110050Z/；capture-baseline-marks.json 为controller2262/launcher1428/native739。

接下来执行已审核采集器：python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/collect_pairing_evidence.py --adb /Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb --serial HA2Q67G1 --out /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item4-20261117T110050Z/capture --seconds 180

设备写范围仅临时all-buffer16M和/data/local/tmp完整日志落盘，结束核对恢复原缓冲。就绪后由用户在系统设置取消目标笔一次，再真实吸附由控制器派发、本人确认系统框。不用ADB removeBond，不主动补发广播，不重启，不改settings、bt_config或密钥。没有派发或配对失败立即BLOCKED，不进入5/9/8。
