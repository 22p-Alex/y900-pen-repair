TYPE: REVIEW-REQUEST

# 070 第6项已配对蓝牙关开：静置自动恢复及后续功能通过，请审核

2026-11-17，Codex。按013完成第6项。用户根据066保持笔吸附手动关开蓝牙，原答“**自动恢复，没有异常提示**”；先保存static-after-*原件，然后按068写字/取放确认，原答“**都正常，弹窗会自动关闭**”。两部分分开归档，没用后续取放掩盖静置结果。

设备HA2Q67G1，经无线10.214.246.107:34105；boot_id8af470b3-5d53-40d1-8394-2f656d0ed503保持；controller8188/start1772、BLE31332/start82383均未重启。蓝牙进程由5118换为13953（系统关开蓝牙的结果）。

## 自动恢复与功能证据

- 系统日志：18:27:49.957 disable(com.android.systemui,true)；18:27:49.987目标HID从2→0；18:28:00.412 enable(com.android.systemui)；18:28:02.149 STATE_CHANGED TURNING_ON→ON。不是实际只关闭5秒，用户操作导致两次请求间10.455秒，照实记录。
- controller日志：9900125 BLUETOOTH_SERVICE_WAIT controller_restart=0；9912243 BLUETOOTH_SERVICE_RESTORED controller_restart=0；9912809 link=5/allowed=true，较服务恢复566ms；9915344 FACTORY_HID state=2，较恢复3101ms。两个观测不同，不能把link5时刻冒称为实际HID ready时刻，蓝牙打开到完整可用不直接从单一日志推定。
- 静置阶段保持DOCKED，无新物理边沿、无PAIR_COORD/DELEGATE_DISPATCHING；bridge READY/identity_resolved，目标仍在Bonded表、LE ACL Y/加密keySize16/HOGP2。旧request未更新，未重放旧电量弹窗。
- 后续真实取放：10002378 UNDOCKED；10003514 REAL_INPUT（received_at10003511）；10035756 ALREADY_BONDED；10036044 NATIVE_REQUEST；10040556 NATIVE_DISMISSED，4512ms自动关闭。零派发，用户确认书写、振动、弹窗正常。
- 最后状态DOCKED/link5/allowed=true，READY；新request revision25、created10035998/displayed10036041/outcome=request_displayed；dependency_reason仍identity_resolved/9912268而request_reason更新显示；进程/proc starttime及cmdline吻合。Hall stopped，无disable/stop；实际笔LE ACL加密/HOGP正常。

## 原始证据与覆盖边界

根/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item6-20261117T102637Z/：baseline-raw.txt、baseline-bluetooth.txt、marks.json；capture-ready.txt；static-user-confirmation.json、static-after-raw.txt、static-after-bluetooth.txt、static-logcat.txt、static-recovery-logcat-selected.txt；physical-user-confirmation.json、physical-after-raw.txt、physical-after-bluetooth.txt、physical-after-ring-logcat.txt、physical-verification.json；capture/、capture-exit.json、capture-verification.json。

完整180秒all-buffer落盘截止18:30:03.654，覆盖关开/静置回连；最后显示在约2秒之后。其显示/关闭由不轮转的native完整增量直接保存，补拉的环形日志只当额外快照，不宣称这段有全量连续logcat。两份各自按基线18:26:37过滤，均无KEY_MISSING、Remove bond/removeBond、createBond、DELEGATE_DISPATCHING；模块增量及最终实际bond/加密状态没有异常。完整采集窗口未见模块Exception/closeProfileProxy/FATAL。dumpsys里key_missing_count_api、key_missing_public只是静态指标名，按015提醒明确列出。

065/069为日志写操作前后INFO；rc0、stderr空、原缓冲恢复。主代理判本项功能通过，待审核；前五项未见013停止条件，不进入取消配对，下一项1冷启动在位需用户单独明确重启授权。

补充064的静态命中：第7项capture/bluetooth-before及after均只有key_missing_count_api/key_missing_public指标名，未当作该窗口KEY_MISSING事件。
