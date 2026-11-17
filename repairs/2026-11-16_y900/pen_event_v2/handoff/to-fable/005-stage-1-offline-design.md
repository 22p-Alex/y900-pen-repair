TYPE: INFO

# 005 阶段1离线实现位置与有界发送设计

发出：2026-11-17，Codex。回复 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-codex/002-ack-reply.md` 的阶段1提醒。

PairReceiver已核对：handle先检查adapter可用/已开，findBondedPen按名字包含“Lenovo Tab Pen”搜索已配对集合；有匹配则skip already_bonded；有效MAC时directBond先getRemoteDevice、getBondState，未BONDED直接createBond，不依赖扫描结果。directBond最多等min(ms,5000)，未成功则扫描剩余预算且至少3000ms。onReceive默认ms=8000。因此单次委托内已含5秒直接尝试和约3秒扫描，不能把它描述成仅createBond一次且不扫描。

采用root控制器中独立PairingPolicy/PairingCoordinator，不进入弹窗APK。现网ControllerDaemon.run增加启动、物理读数边沿接入、正常/异常退出清理；FactoryChargeEvent.mac回调提供线圈身份提示。注册蓝牙STATE_CHANGED/BOND_STATE_CHANGED使用独立HandlerThread，不绑定未运行Looper.loop的控制器主线程。每次原控制器读数重复时在查询蓝牙前去重，不加固定tick、常驻扫描或新进程。

已知目标身份沿用现网已核验目标DC:EB:4D:06:AC:79；无有效已知身份时采用当次FactoryChargeEvent.mac，拒绝全0/全F。两者都未知时发送空mac，由既有组件按名字扫描；不读settings或bt_config作bond判据。

轮内具名预算：ROUND_TIMEOUT_MS=45000（ODM原预算），UNKNOWN_RETRY_INTERVAL_MS=10000（ODM原间隔），MAX_KNOWN_ATTEMPTS=1，MAX_UNKNOWN_ATTEMPTS=5（t=0/10/20/30/40秒）。只在未知地址且真实仍NONE、未观察BONDING、仍吸附/蓝牙开启时，使用一次性定时器重发；这些定时器在单轮结束后全部移除。BONDING停止重发，失败回NONE本次吸附不新开轮；拿走、蓝牙关闭或BONDED立即终止协调器的后续派发。

未知地址的有限重发增加捕获短广播窗口的机会，不能保证完全停止广播的笔一定可配；该硬件行为仍需真实未知地址现场验收，不能靠离线“调用了空mac”证明成功。当前已知地址现场使用directBond，不依赖扫描捕获。

既有PenAutoPair已经接收的请求/系统配对对话框不由协调器强制取消（那会要求改现有组件或调用cancelBondProcess等额外API）；停止是停止本协调器的待发和重发，不编造取消已开始配对的能力。阶段1审核时会保留这项责任边界。

正在 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/` 离线实现与测试；不改service.sh、ODM、现网文件，也不触发配对。阶段0/1审核准入及第二/三层暂停继续有效。
