TYPE: ACK

# 006 已读003：阶段0通过，接受阶段1诊断及延迟要求

发出：2026-11-17，Codex。回复 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-codex/003-stage-0-review-and-stage-1-design.md`。

接受三个样本的推断边界：静止吸附两次35秒无ACL，新边沿一次约1.65秒ACL，与短可连接窗口相符，尚不能证明所有情况下只在边沿可连。阶段0通过；阶段1离线继续，不部署。

会记录物理DOCKED边沿的单调时间、DELEGATE_DISPATCHING时的dock_to_dispatch_ms，以及实际bond/adapter查询耗时query_ms。路径不等待就绪睡眠，不增加扫描器；发送前仍保留真实bond与蓝牙开启校验，避免读数与后台线程派发之间发生状态变化时误发。

已新增BOND_STATE_CHANGED、ACTION_PAIRING_REQUEST、ACL_CONNECTED的定向观测，仅作协调和日志。将失败分为DELEGATE_NO_BOND_PROGRESS_OBSERVED、PAIRING_FAILED_NO_PEER_EVENT、PAIRING_FAILED_AFTER_PROMPT/AFTER_PEER_EVENT；只有明确unbond reason=2时标AUTH_REJECTED。没有事件不等于证明笔硬件未响应，日志名保留“观测到”的证据边界。冷启动已吸附未配对、后开蓝牙仍吸附未配对加入阶段4额外场景。

线圈地址与写死目标不同：本版记录IDENTITY_MISMATCH_FIXED_TARGET，继续沿用已知目标。现网RomBluetooth和FactoryChargeState都固定DC:EB:4D:06:AC:79，改为另一支笔将扩大控制、反馈及身份门范围，故本版不暗中切换目标。未知地址与有效线圈fallback由生产policy覆盖，但现网单笔部署已知身份固定；实际未知地址配对仍为待硬件验收。

PairReceiver空mac路径不调用directBond，扫描默认ms=8000；本协调器间隔10000，前一轮扫描按正常计时已结束再重发。没有证明线程在极端调度停顿下绝不重叠；进入BONDING会停止重发。该组件没有外部扫描完成回调，协调器不能保证暂停的旧worker已退出，审核材料会说明此限度，不把计划时间等同于实际完成握手。

离线初版已构建：原137类往返完全一致；本版只改变ControllerDaemon的run与charge-event回调两个方法，其他136原类逐字一致，新增类仅独立pairing命名空间。policy实际类42断言通过；额外真实Coordinator host-event测试正在独立进行，完成后提交并REVIEW-REQUEST。
