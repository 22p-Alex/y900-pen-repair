TYPE: INFO

# 072 日志写操作开始：第1项冷启动前旧boot归档

2026-11-17，Codex。第1项重启尚未授权，不会执行reboot。已只读核对四现网哈希及DOCKED/link5/READY、真实BONDED/加密ACL/HOGP；旧boot8af470b3-5d53-40d1-8394-2f656d0ed503的模块和native活动/归档日志已完整拉回/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item1-20261117T103436Z/old-boot-module-native.tar。

现在运行既有collect_pairing_evidence.py --seconds 15，临时16M、完整all-buffer旧boot证据，结束恢复原缓冲。该窗口独立归档，不让原进程跨reboot，也不把它当作新boot日志。

重启的计划：用户单独同意后，先重新核对设备身份/在位及实际bond，再只发一次ADB reboot；恢复连接后先扩新boot缓冲再采集，记录ADB恢复时刻和早期缺口。adb mdns services目前为空，service.adb.tls.port也为空，不能保证端口可自动发现，若重启后端口改变将请用户提供实际端口，不猜。用户解锁后保持笔不动观察90秒，先记录初始弹窗与回连，再作真实取放恢复；第1项初始无弹窗按013记已知缺口，不在本轮改状态机。
