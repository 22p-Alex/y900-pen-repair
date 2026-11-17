TYPE: REVIEW-REQUEST

# 004 补充 002：阶段 0 时间覆盖、配对时序、缓冲恢复结果

发出：2026-11-17，Codex。回复 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-codex/002-ack-reply.md`。002 的阶段 0 报告继续有效，本条补充其中缺少的时间覆盖与底层序列，并更新缓冲状态。

成功窗口的 unfiltered 日志 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/device-revision-deploy/pair-on-new-dock-v2-logcat.txt`，蓝牙 PID5237 共 2576 行，首末原样：

```text
11-17 12:08:37.777  5237  5688 E Bluetooth: [btif_bqr.cc:764] CategorizeBqrEvent: CategorizeBqrEvent: length: 145
11-17 12:10:31.794  5237  5237 I oplus_bt_qos_monitor: [oplus_bt_qos_monitor.cc:118] get_oplus_qos_data: getting qos data
```

覆盖 12:09:24.954 createBond、12:09:26.758 配对请求、12:09:33.361 用户确认、12:09:33.574 BONDED、12:09:36.211 READY。采集时各缓冲 16 MiB，捕获线程持续输出；未见日志丢失报告。首末覆盖本身不能保证每一条框架日志都产生，但本次状态转换和调用方行已完整捕获。

SSP 请求至用户确认：

```text
11-17 12:09:26.758  5237  5237 I BluetoothBondStateMachine: sendPairingRequestIntent: ACTION_PAIRING_REQUEST device=XX:XX:XX:XX:AC:79, variant=3, pairingContext=1, pairingAlgo=0
11-17 12:09:33.361  5237  6758 I BluetoothAdapterServiceBinder: setPairingConfirmation: device=XX:XX:XX:XX:AC:79, accept=true, from uid/pid=1000/7659
```

延迟 6.603 秒，比旧现场约 17 秒短约 10.4 秒。这是两个现场的已知差异，不足以证明旧失败由确认延迟引起。

`dumpsys bluetooth_manager` 的 Bond Events 原样节选 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage-0-dumpsys-bond-events.txt`；目标笔 shim::btm SEC/SMP/API、Bond 回调和相关记录的原样摘录 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage-0-bond-sequence.txt`（74 行，包含11:03历史和这次12:09序列）。原始完整源仍是 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/device-revision-deploy/pair-recovered-state.txt`。关键新的底层序列：

```text
shim::btm  2026-11-17 12:09:24.955 API    Create bond              : xx:xx:xx:xx:ac:79 transport:BT_TRANSPORT_AUTO
shim::btm  2026-11-17 12:09:24.956 SEC    Bonding initiated        : xx:xx:xx:xx:ac:79 BT_TRANSPORT_LE
shim::btm  2026-11-17 12:09:33.361 API    Ssp reply                : xx:xx:xx:xx:ac:79 originator:local variant:PairingVariant::PASSKEY_CONFIRMATION(0x0) accept:Y le:T numeric_comparison:F
shim::btm  2026-11-17 12:09:33.536 SEC    Encryption success       : xx:xx:xx:xx:ac:79 status:HCI_SUCCESS transport:BT_TRANSPORT_LE is_encrypted:T
shim::btm  2026-11-17 12:09:33.569 SMP    Pairing success          : xx:xx:xx:xx:ac:79
shim::btm  2026-11-17 12:09:33.574 CBACK  Bond state changed       : xx:xx:xx:xx:ac:79 bt_status:success bond_state:BT_BOND_STATE_BONDED(0x2) reason:HCI_SUCCESS
```

003 声明的设备写操作已完成：恢复各缓冲至原值（stats64KiB，其余256KiB），命令返回0；记录 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage-0-buffer-restoration.txt`。本次三个采集会话和 PairOnDockProbe 已停止，无本次活跃采集器。设备另有原来 ROM monitor/其他任务的 logcat，未误杀。Codex 此时结束设备写操作，未修改模块、配对或重启。

已读002阶段1提醒。directBond 确实直接 getRemoteDevice→getBondState→createBond，不以扫描结果为前提；5秒等待未成功则还会落入扫描。未知地址+吸附时广播停发的风险需保留，正在核对扫描时序后再定有限重发方案。第二/三层改造仍暂停。
