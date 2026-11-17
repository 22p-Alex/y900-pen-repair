# 第5项：不确认至自然超时，再真实取放恢复配对

2026-11-17，设备 HA2Q67G1，boot_id `3524b7c6-fb2d-4e02-8ab7-acda0a046607`，目标笔 `DC:EB:4D:06:AC:79`。Fable020放行后，用户单项授权“同意，等日志就绪再操作”；用户自行取消目标配对、取下至少5秒再吸附，第一框不确认、不取消。第二轮新框由用户本人确认。Codex没有主动ADB removeBond、配对广播、蓝牙切换、重启或更改配置/密钥，现网源码和产物没有变更。

依据用户与Fable021的新边界，Codex自行判定第5项目标通过：第一轮系统30.004秒自然超时，旧框自行消失；期间只派发一次、BONDING不重发。下一次真实取放重新弹框并配对成功，书写、振动、弹窗均恢复。第二轮因采集异常恢复而延后约8分钟，因此该样本只证明“之后的下一真实边沿能恢复”，不能证明“超时后立即重试也能恢复”。第9/8项未开始。

## 系统自然超时与协调器期限

```text
11-17 20:03:11.137  1002  5091 16546 I BluetoothAdapterServiceBinder: removeBond: device=XX:XX:XX:XX:AC:79, from uid/pid=1000/13566
11-17 20:03:24.345  1002  5091  7682 I BluetoothAdapterServiceBinder: createBond: device=XX:XX:XX:XX:AC:79 transport=0 from uid/pid=10339/11504
shim::btm  2026-11-17 20:03:24.557 CBACK  SSP ble request          : xx:xx:xx:xx:ac:79 PairingVariant::CONSENT
shim::btm  2026-11-17 20:03:54.561 SMP    Pairing failed           : xx:xx:xx:xx:ac:79 reason:SMP_RSP_TIMEOUT
  20:03:54.562  xx:xx:xx:xx:ac:79  bond_state_changed   BT_BOND_STATE_NONE(0x0)
```

\[
T_{\mathrm{system}}=20{:}03{:}54.561-20{:}03{:}24.557=30.004\,\mathrm{s}.
\]

这是蓝牙栈本次“不确认”的自然超时，不是协调器45秒截止，也不能推断为用户拒绝。UID1000/PID13566为用户操作的 `com.oplus.wirelesssettings`；UID10339/PID11504为 `com.futureharmony.penautopair`，后者proc cmdline/start433531已补核。

| 检查点 | 实际单调时间 / ms | 结果 |
| --- | --- | --- |
| 2秒 | 4337274 | BONDING_NO_RETRY，未重发 |
| 8秒 | 4343277 | BONDING_NO_RETRY，未重发 |
| 16秒 | 4351279 | BONDING_NO_RETRY，未重发 |
| 32秒 | 4367278 | QUERY_BONDING_RETURNED_NONE，结束本轮 |
| 45秒 | 未执行 | 32秒终态已结束，后续任务清空；没有45秒失败日志 |

`PairingCoordinator.java` 的有限检查点与返回NONE终止路径说明取消原因；原始controller增量在45秒以后仍无本轮追加决策或派发。用户明确回复第一框“已自行消失”。第一轮Create bond 20:03:24.347到ACL成功24.388为41ms，派发延迟3ms。

## 第二轮新边沿

```text
11-17 20:11:57.822  1002  5091 16546 I BluetoothAdapterServiceBinder: createBond: device=XX:XX:XX:XX:AC:79 transport=0 from uid/pid=10339/11504
11-17 20:12:02.348  1002  5091  6404 I BluetoothAdapterServiceBinder: setPairingConfirmation: device=XX:XX:XX:XX:AC:79, accept=true, from uid/pid=1000/13566
shim::btm  2026-11-17 20:11:57.823 API    Create bond              : xx:xx:xx:xx:ac:79 transport:BT_TRANSPORT_AUTO
shim::btm  2026-11-17 20:11:58.916 ACL    Connection successful    : xx:xx:xx:xx:ac:79[public] Le
shim::btm  2026-11-17 20:11:59.068 CBACK  SSP ble request          : xx:xx:xx:xx:ac:79 PairingVariant::CONSENT
shim::btm  2026-11-17 20:12:02.637 SEC    Encryption success       : xx:xx:xx:xx:ac:79 status:HCI_SUCCESS transport:BT_TRANSPORT_LE is_encrypted:T
shim::btm  2026-11-17 20:12:02.700 SMP    Pairing success          : xx:xx:xx:xx:ac:79
  20:12:02.701  xx:xx:xx:xx:ac:79  bond_state_changed   BT_BOND_STATE_BONDED(0x2)
```

\[
\Delta t_{\mathrm{Create\to ACL}}=58.916-57.823=1.093\,\mathrm{s}.
\]

用户回复“出现新框，确认成功”。第二轮generation11派发4ms，只发一次；2秒BONDING不重发，8秒 `ROUND_CHECKPOINT` 查询到BONDED并记 `PAIRING_SUCCEEDED`，后续16/32/45秒任务取消。第一次失败到第二次Create bond相隔483.262秒，采集恢复造成这个间隔；它不是笔重新可连接所必需的等待时间，实际窗口长度和立即重试结果没有测到。

## 全部协调器原始决策

```text
4313700 PAIR_COORD reason=UNDOCKED source=PHYSICAL_EDGE generation=8 mac=DC:EB:4D:06:AC:79 query_ms=4 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
4335270 PAIR_COORD reason=REQUEST_KNOWN source=PHYSICAL_EDGE generation=9 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=NONE awaiting_bond_result=false
4335272 PAIR_COORD reason=DELEGATE_DISPATCHING source=COMMAND generation=9 dock_to_dispatch_ms=3
4335374 PAIR_COORD reason=DELEGATE_ACCEPTED source=COMMAND generation=9 timeout=false
4337274 PAIR_COORD reason=BONDING_NO_RETRY source=ROUND_CHECKPOINT generation=9 mac=DC:EB:4D:06:AC:79 query_ms=2 adapter_enabled=true bond_state=BONDING awaiting_bond_result=true
4343277 PAIR_COORD reason=BONDING_NO_RETRY source=ROUND_CHECKPOINT generation=9 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDING awaiting_bond_result=true
4351279 PAIR_COORD reason=BONDING_NO_RETRY source=ROUND_CHECKPOINT generation=9 mac=DC:EB:4D:06:AC:79 query_ms=0 adapter_enabled=true bond_state=BONDING awaiting_bond_result=true
4367278 PAIR_COORD reason=QUERY_BONDING_RETURNED_NONE source=ROUND_CHECKPOINT generation=9 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=NONE awaiting_bond_result=false
4840163 PAIR_COORD reason=UNDOCKED source=PHYSICAL_EDGE generation=10 mac=DC:EB:4D:06:AC:79 query_ms=2 adapter_enabled=true bond_state=NONE awaiting_bond_result=false
4848808 PAIR_COORD reason=REQUEST_KNOWN source=PHYSICAL_EDGE generation=11 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=NONE awaiting_bond_result=false
4848810 PAIR_COORD reason=DELEGATE_DISPATCHING source=COMMAND generation=11 dock_to_dispatch_ms=4
4848912 PAIR_COORD reason=DELEGATE_ACCEPTED source=COMMAND generation=11 timeout=false
4850813 PAIR_COORD reason=BONDING_NO_RETRY source=ROUND_CHECKPOINT generation=11 mac=DC:EB:4D:06:AC:79 query_ms=3 adapter_enabled=true bond_state=BONDING awaiting_bond_result=true
4856815 PAIR_COORD reason=PAIRING_SUCCEEDED source=ROUND_CHECKPOINT generation=11 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
4912674 PAIR_COORD reason=UNDOCKED source=PHYSICAL_EDGE generation=12 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
4926182 PAIR_COORD reason=ALREADY_BONDED source=PHYSICAL_EDGE generation=13 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
```

两轮合计2次派发；后续功能取放只记ALREADY_BONDED，没有第三次派发。成功后的已保存全量窗口及最终蓝牙历史未见新Remove bond或KEY_MISSING。上午11:03根因仍未知。

## 原吸附请求与新的功能请求分开保存

第二轮配对后、用户新功能取放前保存JSON：revision14，created4849060、identity_ready4853742、battery_ready=-1、expired4854061，旧请求5001ms过期；依赖4855629就绪，比创建晚6569ms。桥接READY不能推出这次原吸附有电量弹窗，本次没有把它记为显示成功。这与020接受的5秒TTL限度一致，本轮不修改。

保存旧JSON后才请用户取下写字再吸回。4913572 REAL_INPUT；4926182 ALREADY_BONDED；4926445 NATIVE_REQUEST→4930957 NATIVE_DISMISSED，显示4512ms。用户回复“都正常，弹窗会自动关闭”。新JSON request_reason=request_displayed，dependency_reason仍identity_resolved，dependency_reason_elapsed_ms仍4855629，诊断字段没有互相覆盖。

最终controller.pid8153/start1737、cmdline为penfix.ControllerDaemon，BLE11924/start2942保持且状态JSON同boot/PID一致；READY、DOCKED/link5/allowed=true，实际目标笔在Bonded devices列表、LE ACL Y、Encryption keySize16、HOGP2。Hall stopped，无disable/stop，四现网哈希保持原值。

## 采集异常与证据覆盖限度

1. 第一180秒采集会话38799主机退出1，远端调用失败，finally恢复又报 `adb: device 'HA2Q67G1' not found`；capture/buffers-restored.txt未生成，不能称正常退出。中断前first-frame保存关键证据；恢复USB后从设备抢救原始五文件至capture-rescued，logcat8377926字节、stderr0、前后蓝牙快照齐全，最后日志20:04:30.190，覆盖系统超时、32秒终态和45秒以后。最终恢复大小另行核验，不以首会话finally成功为前提。
2. 编排错误：前序本地脚本失败未检查返回码，仍启动第二180秒静置采集93734，未先发新INFO。没有指引用户操作或改bond；93734退出0，capture-second完整保存，logcat2882517字节。其before/restored大小均与第一采集原值一致；该窗口没有新配对操作，不能作为第二轮操作证据。108已如实补报，保留原消息。
3. 确认两个旧采集器结束、原缓冲逐项恢复、旧框消失/NONE后，109先发INFO，再启动唯一新180秒采集40991，明确使用第一采集原值 `--restore-from`。110确认就绪后才让用户执行第二轮新边沿。40991退出0，capture-retry-round全量7027502字节、stderr0，最后20:14:00.153，覆盖第二轮配对、8秒检查与新功能显示/关闭。结束后缓冲逐项核对原值，无活跃采集器。
4. 一次补充只读蓝牙快照因本地subprocess输入str/bytes类型错误失败；前一进程/哈希输出保存，改直接dumpsys后final-bluetooth成功。这没有改变设备状态。三个采集窗口不称为无缝连续，但两轮关键操作均有各自完整原始日志及系统历史交叉证据。

原始字节保持，分析容错解码，不提交日志、归档或产物。证据根：`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item5-20261117T115504Z/`。主要文件：baseline/user-authorization；first-frame及reconnection-check状态/全增量；capture-rescued、capture-second及各自恢复结果；first-dialog-user-result；retry-capture就绪；retry-pairing-after状态/蓝牙/旧JSON；retry-physical-after状态/完整增量/新JSON；两次用户结果；final-process-hashes、final-bluetooth；item5-final-verification、capture-final-process-buffers；capture-retry-round完整日志。

Fable020要求的系统超时、固定检查点、旧框消失、新轮时延/弹框和最终可用状态均已提交证据；“超时后立即下一边沿”的时间条件因ADB恢复间隔没有覆盖，该时间条件记录为证据不足，保留在最终总审；本项目标指向下一真实边沿而非固定重试时限。第9/8项按021自主继续，仍分别征求取消配对/重启授权。
