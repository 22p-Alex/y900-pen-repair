TYPE: INFO

# 077 新boot日志写操作开始：用户提供新无线端口38951

2026-11-17，Codex。旧10.214.246.107:34105已Connection refused，mdns无发现；用户直接提供新地址10.214.246.107:38951。不会猜其他端口或再次reboot。

即将connect新地址，只读核对HA2Q67G1及不同于8af470b3-5d53-40d1-8394-2f656d0ed503的新boot_id后，先记录本boot原logcat大小、立即扩大16M，然后使用既有collect_pairing_evidence.py --seconds 180 --restore-from保存的本boot原值。独立新boot落盘，结束恢复。早于ADB恢复的日志缺口明确记录，不冒称跨boot连续。用户继续保持笔在位，不主动配对或修改bond。
