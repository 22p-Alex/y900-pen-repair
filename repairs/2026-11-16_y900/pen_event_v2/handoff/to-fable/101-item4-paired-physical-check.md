TYPE: NEED-USER

# 101 第4项配对/加密/READY已核实，保存旧请求后请真实取放验证

2026-11-17，Codex。用户100回复“确认成功了”。先保持吸附保存状态/完整增量/蓝牙快照/实时完整logcat，再指引功能取放。

2225337 REQUEST_KNOWN真实NONE，2225338 DELEGATE_DISPATCHING dock_to_dispatch_ms=3，2225440 DELEGATE_ACCEPTED；2227341 ROUND_CHECKPOINT见BONDING_NO_RETRY（2秒），2233344 ROUND_CHECKPOINT见PAIRING_SUCCEEDED/BONDED（8秒），无额外派发，成功后不再要求16/32秒检查。蓝牙createBond为19:28:14.426 from uid/pid=10339/16783，PenAutoPair确认；shim::btm Create bond19:28:14.427到ACL成功19:28:14.472=45ms，加密成功19:28:17.754。

用户有意取消配对的removeBond行已保存：19:27:58.572 BluetoothAdapterServiceBinder from uid/pid=1000/13566；稍后单独只读核对进程名。没有配对成功后意外Remove bond。

JSON当前boot3524b7c6…/PID11924/start2942/READY、实际目标笔BONDED/LE ACL Y/加密16字节/HOGP2，controller8153/start1737、DOCKED/link5/allowed=true，Hall stopped、无disable/stop。旧request revision7 created2225561、expired/finished2230561，identity_ready2229294但battery_ready=-1，到期前未显示；之后dependency_reason=identity_resolved2230752，request_reason保留request_expired。已保存，不能称原吸附弹窗通过。

原始文件：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item4-20261117T112634Z/pairing-after-raw.txt、pairing-after-bluetooth.txt、pairing-after-logs/、pairing-*-delta.txt、pairing-live-logcat.txt、pairing-user-confirmation.json。

现在请用户取下写几笔、吸回保持6秒，确认书写、振动、电量弹窗和自动关闭，最后保持吸附；异常停止，不反复重试。不主动ADB广播/removeBond，不用新请求成功覆盖原TTL过期。
