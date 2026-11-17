TYPE: INFO

# 126 第8项取消获单独授权，先启动旧boot全量采集

2026-11-17，Codex唯一设备写方。用户回复“同意，等日志就绪再取消”，证据 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item8-20261117T124000Z/unpair-authorization.json。基线pre-cancel-baseline-* 为旧boot3524b7c6…/实际BONDED加密HOGP2/READY、进程与四哈希不变，Hall stopped，无disable/stop。第9项报告已提交e70b567。

下一写操作：python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/collect_pairing_evidence.py --adb /Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb --serial HA2Q67G1 --out /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item8-20261117T124000Z/oldboot-capture --seconds 120

范围只临时all-buffer16MiB及/data/local/tmp日志，结束恢复原值。就绪后请用户取下并取消目标，保持不吸附/蓝牙开。确认真实NONE/UNDOCKED，保存旧boot活动归档和采集结果后，再另请求一次重启；本次尚未reboot授权。后续新boot最早可用ADB时先扩缓冲和落盘，不能用旧boot设置覆盖重启缺口。021五类停止条件适用，不改代码/现网/TTL/蓝牙数据，不主动ADB取消/配对。
