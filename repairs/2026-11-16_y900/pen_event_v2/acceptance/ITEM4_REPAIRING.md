# 第4项：用户取消配对后真实吸附重新配对

2026-11-17，设备HA2Q67G1，boot_id `3524b7c6-fb2d-4e02-8ab7-acda0a046607`，目标笔 `DC:EB:4D:06:AC:79`。用户单次授权“同意，等日志就绪再操作”；Fable019放行后、仓库清理释放后，099重开180秒完整日志采集，再由用户在系统设置取消、取下至少5秒、真实吸附并本人确认。没有主动ADB removeBond、广播、重启或配置/密钥改写。

配对链和新的真实取放功能已获Fable020独立审核通过。原吸附电量弹窗没有显示，已保存为5秒TTL过期，审核接受为已知限度，本轮不修。

## 本轮协调器全部决策

```text
2201474 PAIR_COORD reason=UNDOCKED source=PHYSICAL_EDGE generation=4 mac=DC:EB:4D:06:AC:79 query_ms=7 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
2225337 PAIR_COORD reason=REQUEST_KNOWN source=PHYSICAL_EDGE generation=5 mac=DC:EB:4D:06:AC:79 query_ms=2 adapter_enabled=true bond_state=NONE awaiting_bond_result=false
2225338 PAIR_COORD reason=DELEGATE_DISPATCHING source=COMMAND generation=5 dock_to_dispatch_ms=3
2225440 PAIR_COORD reason=DELEGATE_ACCEPTED source=COMMAND generation=5 timeout=false
2227341 PAIR_COORD reason=BONDING_NO_RETRY source=ROUND_CHECKPOINT generation=5 mac=DC:EB:4D:06:AC:79 query_ms=2 adapter_enabled=true bond_state=BONDING awaiting_bond_result=true
2233344 PAIR_COORD reason=PAIRING_SUCCEEDED source=ROUND_CHECKPOINT generation=5 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
2403567 PAIR_COORD reason=UNDOCKED source=PHYSICAL_EDGE generation=6 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
2421377 PAIR_COORD reason=ALREADY_BONDED source=PHYSICAL_EDGE generation=7 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
```

一次派发，`dock_to_dispatch_ms=3`。2秒检查为BONDING，不重发；8秒检查为BONDED并结束本轮，16/32秒检查未执行。后续真实取放为ALREADY_BONDED，没有再发配对。`PAIRING_SUCCEEDED`来源明确为8秒 `ROUND_CHECKPOINT`。

## 系统配对调用方与状态变化

```text
11-17 19:27:58.572  1002  5091  6404 I BluetoothAdapterServiceBinder: removeBond: device=XX:XX:XX:XX:AC:79, from uid/pid=1000/13566
11-17 19:28:14.426  1002  5091  6804 I BluetoothAdapterServiceBinder: createBond: device=XX:XX:XX:XX:AC:79 transport=0 from uid/pid=10339/16783
11-17 19:28:17.474  1002  5091  5161 I BluetoothAdapterServiceBinder: setPairingConfirmation: device=XX:XX:XX:XX:AC:79, accept=true, from uid/pid=1000/13566
```

只读proc核对：13566/start202005为 `com.oplus.wirelesssettings`；16783/start222538为 `com.futureharmony.penautopair`。因此本ROM的外部 `removeBond` Binder路径确实打印调用UID/PID。本次删除来自用户操作的系统无线设置，不是蓝牙栈自发删除。上午11:03的相应Java日志仍已丢失；本次可打印调用方的发现不能补出上午的主体，也不能说明蓝牙栈内部路径一定有相同行为。

Bond Events：19:27:58.574/58.620删除至NONE；19:28:14.427开始并变BONDING，14.634仍BONDING；19:28:17.818变BONDED。用户回复“确认成功了”。目标笔 `shim::btm` 新Create bond为19:28:14.427，ACL连接成功为14.472：

\[
\Delta t_{\mathrm{Create\to ACL}}=14.472-14.427=0.045\;\mathrm{s}.
\]

这是本次请求到连接的实测延迟，笔可连接窗口的长度仍未测得。系统配对提示19:28:14.634，用户确认17.474，相隔2.840秒；加密成功17.754，HOGP打开19.724。没有重配对成功后的意外Remove bond或KEY_MISSING。

## 原请求过期和新请求显示分开记录

旧请求revision7，created2225561，identity_ready2229294，battery_ready=-1，expired/finished2230561，恰好5000ms；request_reason=request_expired。依赖重新就绪时间2230752，比请求创建晚5191ms、比截止晚191ms。即使用户较快确认，电量依赖也没有在TTL内准备好，旧吸附没有弹窗。该JSON在新取放前已单独保存。

保存上述状态后，101请用户真实取放/写字。2405168 REAL_INPUT，2421377 ALREADY_BONDED，2421621 NATIVE_REQUEST，2426137 NATIVE_DISMISSED，显示4516ms。用户回复“都正常”。最终新request_reason=request_displayed，而dependency_reason仍identity_resolved/2230752。没有更改TTL、显示条件或诊断字段逻辑。

## 最终状态与取证限制

controller8153/start1737及BLE11924/start2942保持，cmdline与实际进程一致；桥接当前boot/PID匹配且READY，实际笔BONDED/LE ACL Y/Encryption keySize16/HOGP2；DOCKED/link5/allowed=true，Hall stopped，无disable/stop，四现网文件哈希保持。

完整180秒all-buffer采集rc0，7,200,468字节，stderr空；最后全量logcat行19:30:04.401，取消/吸附/确认和8秒结果检查均覆盖。新功能取放晚于此窗口，证据来自完整模块/native活动及归档、补存的环形logcat；没有把这一段称为全量连续。原缓冲逐项恢复一致，采集进程已退出。

首次stdin sh-s归档读取25秒超时，改直接exec-out su-c tar后6份活动/已有归档697856字节解析通过，没有遗留读取进程；此问题未改变设备配对或服务。102已记录。完整日志保持原始字节，分析时容错解码，没有删除NUL或非UTF8字节。

原始证据根：`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item4-20261117T112634Z/`。包含baseline-raw/bluetooth/marks和user-authorization；capture-ready-raw、capture-device-prefix；capture/及capture-verification；pairing-after-raw/bluetooth/提取日志/完整增量和旧JSON、pairing-live-logcat；bond-api-callers-raw；physical-after-raw/bluetooth/模块tar及提取日志/ring-logcat、final-*-delta、physical-verification、两次用户确认JSON。未提交日志、APK、dex或归档。

本项没有触发013/019的“无派发、无框、配对失败”停止条件。Fable020已放行第5项，待用户单项授权后执行；第9/8项未开始。
