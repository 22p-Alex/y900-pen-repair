TYPE: INFO

# 130 第8项单次重启及新boot采集即将执行

2026-11-17，Codex唯一设备写方。用户回复“同意，这次重启一次”，授权 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item8-20261117T124000Z/reboot-authorization.json；129旧boot收尾/归档/原缓冲及UNDOCKED条件全部通过。

执行一次 /Users/22p/Documents/ChatGPT/Andriod-pen/.tools/platform-tools/adb -s HA2Q67G1 reboot。用户黑屏后再吸附、新boot保持在位。执行后立即运行 /private/tmp/pen-item8-newboot-monitor.py，在新boot首个root可用时保存boot/uptime/原缓冲、立刻扩all-buffer16MiB，然后启动既有collect_pairing_evidence.py的180秒newboot-capture，使用新boot原值恢复。监视器有180秒连接期限，记录早于ADB缺口。不会重发reboot或主动配对/取消；若初始静置预期失败，保存后真实新边沿恢复。全程按021，不改源码/现网/TTL/密钥；写完成后INFO。
