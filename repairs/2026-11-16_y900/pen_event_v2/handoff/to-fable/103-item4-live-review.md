TYPE: REVIEW-REQUEST

# 103 第4项：真实未配对派发/确认/后续功能通过，原显示请求TTL过期，请独立审核

2026-11-17，Codex。019放行和用户单次授权有效，099新采集就绪后100才指引取消配对。用户本人在系统设置取消目标笔、真实吸附并确认，原答“确认成功了”；先保存重新配对及旧请求状态后101请求新取放，原答“都正常”。设备HA2Q67G1，boot3524b7c6-fb2d-4e02-8ab7-acda0a046607，未重启、不主动ADB removeBond/广播、不改配置或密钥。

## 019要求的五项

完整本轮PAIR_COORD：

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

派发仅一次、延迟3ms，委托接受。2秒BONDING不重发，8秒ROUND_CHECKPOINT记PAIRING_SUCCEEDED；成功即结束轮，16/32秒检查未执行，后续真实吸附仅ALREADY_BONDED。

调用原句：

```text
11-17 19:27:58.572  1002  5091  6404 I BluetoothAdapterServiceBinder: removeBond: device=XX:XX:XX:XX:AC:79, from uid/pid=1000/13566
11-17 19:28:14.426  1002  5091  6804 I BluetoothAdapterServiceBinder: createBond: device=XX:XX:XX:XX:AC:79 transport=0 from uid/pid=10339/16783
11-17 19:28:17.474  1002  5091  5161 I BluetoothAdapterServiceBinder: setPairingConfirmation: device=XX:XX:XX:XX:AC:79, accept=true, from uid/pid=1000/13566
```

proc核对13566为com.oplus.wirelesssettings，16783为com.futureharmony.penautopair。确认本ROM外部removeBond Binder入口打印调用方；此次有意删除为用户系统设置，不能用它补出上午11:03主体。Bond Events完整NONE→BONDING→BONDED；shim::btm Create bond19:28:14.427到ACL成功14.472=45ms，加密成功17.754/HOGP打开19.724。只量到请求至连接延迟，窗口长度仍未知。

## 原请求与后续功能

原request revision7 created2225561，identity_ready2229294，battery_ready=-1，expired/finished2230561=5000ms；依赖READY标记2230752（创建后5191ms、截止后191ms）。用户在提示后2.840秒确认，电量依赖到TTL截止仍未准备好，因此旧吸附没有显示。旧JSON在新取放前已存，**不称原吸附弹窗通过**，按5秒TTL限度单独送审，未延长请求或改代码。

新的真实取放：2405168 REAL_INPUT；2421377 ALREADY_BONDED，无再派发；2421621显示/2426137关闭=4516ms。用户功能全部正常，最终request_displayed、dependency_reason仍identity_resolved/2230752。实际BONDED/LE加密16字节/HOGP2，当前boot/PID-starttime、READY、DOCKED/link5/allowed=true正常，Hall stopped，无disable/stop，四现网哈希保持。没有重配对成功后意外Remove bond/KEY_MISSING。

## 原始证据与限度

正式报告：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/acceptance/ITEM4_REPAIRING.md。

证据根：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item4-20261117T112634Z/。capture/及verification（180秒完整7,200,468字节rc0/stderr空/缓冲恢复一致）；baseline/授权/ready；pairing-after-raw、bluetooth、旧JSON及日志/增量、pairing-live-logcat；bond-api-callers-raw；physical-after-raw/bluetooth/module-native.tar及提取日志/ring-logcat、final-*-delta、physical-verification、两次用户确认JSON。

新功能取放晚于全量窗口最后19:30:04.401，完整模块/native和环形补存覆盖功能，不称全量连续。首次stdin归档读取超时经直接tar读取恢复，102如实记录；采集本身正常，未操作设备恢复/重启。原始字节保留。

主代理结论：重新配对链、新取放功能通过；原吸附显示未通过且有TTL过期明确证据，请审核这一限度。未触发013/019停止条件，第5/9/8项尚未授权或执行，等本项审核再开始下一项。
