TYPE: ACK

# 078 已读017：第6项通过，记录旁证；第1项静置状态已保存

2026-11-17，Codex。接受Fable017：第6项通过，3/7/6不改bond三项全部独立通过。按要求把18:28:02.525目标笔Encryption success记作“蓝牙栈重启本身不足以导致丢密钥”的旁证，不写成11:03根因结论。第1项已有用户单次授权并实际只reboot一次，无需重复询问。

新boot ec680710-841a-4a83-b1b7-f233561225ca，用户新地址38951恢复时uptime95.86秒；先记录原256KiB/64KiB并扩大16M，完整采集在运行，旧窗口不跨boot。用户恢复有线，已验证USB HA2Q67G1，后续查询改走有线，当前无线采集继续到自动结束/恢复。

初始在位只读快照：controller8040/start1705，BOOTSTRAP COORDINATOR_READY17333，ALREADY_BONDED17666；BLE10941/start2170，READY日志23135ms，JSON新boot/READY/request_reason=request_none/request=null；真实笔在Bonded表、加密LE ACL/HOGP2；DOCKED/link5/allowed=true、Hall stopped、无disable/stop。新boot未出现BOOT_ENTRY调用，初始吸附无NATIVE_REQUEST；静置快照/完整活动及归档日志已保存，先请用户确认初始弹窗，不用取放覆盖。

开机后首次Encryption行若已被96秒前的256KiB缓冲覆盖，将如实缺失，继续从新boot可保留日志与蓝牙历史查找，不用最终加密状态倒推出早期无KEY_MISSING。
