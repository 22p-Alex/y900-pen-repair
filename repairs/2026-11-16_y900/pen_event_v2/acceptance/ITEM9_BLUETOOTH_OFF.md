# 第9项：未配对、吸附时蓝牙关闭，之后开启

2026-11-17，HA2Q67G1，boot3524b7c6-fb2d-4e02-8ab7-acda0a046607；目标DC:EB:4D:06:AC:79。021授权自主判定，用户单独同意本项取消配对，再按提示本人操作取消/蓝牙关开/取放/确认。Codex没有主动ADB配对、取消、切蓝牙或重启，源码、现网文件和TTL没有改动。

结论：**被已接受限度解释；新边沿恢复与功能目标通过**。关闭蓝牙吸附时BLUETOOTH_OFF，之后开蓝牙静置没有框/自动连接及协调器新派发，符合005/021的功能收缩。下一真实取放单次派发，用户确认后恢复配对、加密连接和READY，书写、振动及弹窗正常。未触发021五类停止条件，直接进入第8项单项授权。

## 状态与时间线

- 20:31:56.679 removeBond uid/pid1000/13566，为用户操作的系统无线设置。
- 6040395 UNDOCKED/BONDED；6066573真实吸附BLUETOOTH_OFF，adapter_enabled=false，bond查询UNKNOWN（不能把关闭蓝牙时的UNKNOWN写成查到NONE），0派发。
- 蓝牙重新开启后，用户保持吸附静置回复“没有配对框，也未自动连接”；6243.84秒快照DOCKED/link0、epoch2，WAIT_IDENTITY且dependency_reason=target_pen_unpaired，完整controller增量仍无派发。
- 下一取下6285445查询真实NONE；6295938 REQUEST_KNOWN→6295940 DELEGATE_DISPATCHING，3ms；2/8秒BONDING不重发，16秒6311944 PAIRING_SUCCEEDED，本轮只派发一次。
- 20:36:05.012 createBond uid10339/pid3190，proc确认PenAutoPair；ACL成功10.161，相隔5149ms；SSP10.329、用户确认13.086（uid1000/pid13566）、加密13.390、配对成功13.455。用户回复“出现配对框，确认成功”。
- 原吸附request revision21 created6296160/expired6301160，依赖6306390才就绪（10230ms）；5秒请求过期单独保存，没有把READY视为原吸附有弹窗。之后才让用户新书写/取放。
- 新功能 6413369 REAL_INPUT generation=24 received_at=6413366；6427029 ALREADY_BONDED；6427293 NATIVE_REQUEST→6431807 NATIVE_DISMISSED=4514ms。用户回复“都正常，弹窗会自动关闭”。新request_reason=request_displayed，dependency_reason/elapsed仍identity_resolved/6306390。

完整协调器原始增量：

```text
6040395 PAIR_COORD reason=UNDOCKED source=PHYSICAL_EDGE generation=14 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
6066573 PAIR_COORD reason=BLUETOOTH_OFF source=PHYSICAL_EDGE generation=15 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=false bond_state=UNKNOWN(-1) awaiting_bond_result=false
6285445 PAIR_COORD reason=UNDOCKED source=PHYSICAL_EDGE generation=16 mac=DC:EB:4D:06:AC:79 query_ms=0 adapter_enabled=true bond_state=NONE awaiting_bond_result=false
6295938 PAIR_COORD reason=REQUEST_KNOWN source=PHYSICAL_EDGE generation=17 mac=DC:EB:4D:06:AC:79 query_ms=0 adapter_enabled=true bond_state=NONE awaiting_bond_result=false
6295940 PAIR_COORD reason=DELEGATE_DISPATCHING source=COMMAND generation=17 dock_to_dispatch_ms=3
6296042 PAIR_COORD reason=DELEGATE_ACCEPTED source=COMMAND generation=17 timeout=false
6297942 PAIR_COORD reason=BONDING_NO_RETRY source=ROUND_CHECKPOINT generation=17 mac=DC:EB:4D:06:AC:79 query_ms=2 adapter_enabled=true bond_state=BONDING awaiting_bond_result=true
6303945 PAIR_COORD reason=BONDING_NO_RETRY source=ROUND_CHECKPOINT generation=17 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDING awaiting_bond_result=true
6311944 PAIR_COORD reason=PAIRING_SUCCEEDED source=ROUND_CHECKPOINT generation=17 mac=DC:EB:4D:06:AC:79 query_ms=0 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
6411511 PAIR_COORD reason=UNDOCKED source=PHYSICAL_EDGE generation=18 mac=DC:EB:4D:06:AC:79 query_ms=0 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
6427029 PAIR_COORD reason=ALREADY_BONDED source=PHYSICAL_EDGE generation=19 mac=DC:EB:4D:06:AC:79 query_ms=0 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
```

## 最终与取证覆盖

最终同一boot，controller8153/start1737、BLE11924/start2942保持，四现网哈希正常，READY/DOCKED/link5/allowed=true。实际笔在Bonded devices且LE ACL Y/Encryption keySize16/HOGP2，Hall stopped，无disable/stop。成功后的完整窗口和最终蓝牙历史未见新Remove bond或KEY_MISSING。

两段各180秒、无重叠的all-buffer/threadtime,uid采集均退出0，7452014/12444298字节、stderr均0，原缓冲逐项恢复，无活跃采集器。第一段末20:32:51.636覆盖取消/蓝牙关闭/吸附；用户保持关闭时收尾，然后下一段就绪才指导开蓝牙，第二段末20:36:38.219覆盖开蓝牙静置、重新配对和16秒结果。新功能取放晚于第二段窗口，由完整module/native增量与补存ring快照保存，不称全量连续。没有采集异常，没有将查询未知当作确定未配对。

证据根：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item9-20261117T122804Z/。主要文件：user-authorization、off-attach/on-static/pairing/physical-user-result；pre-permission-baseline、bluetooth-off-attached、bluetooth-on-static、pairing-recovered（含旧JSON）、physical-final（含新JSON）及各完整增量/蓝牙快照；capture/和capture-on/；capture-verification；physical-final-ring-logcat；item9-final-verification；rollback-readonly-inventory。原始日志和产物不提交。
