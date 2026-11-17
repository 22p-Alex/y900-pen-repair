# Fable 审阅推导核对与执行边界

2026-11-17。用户提供了 fable-review 目录及文字结论，并授权按其推进。本文件记录主代理对该推导的独立理解。

## 已核对的恢复缺口

旧 `/odm/bin/pen_hall.sh` 在吸附时用 `pen_mac_colon` 是否为空决定是否请求 PenAutoPair。该函数优先读取 Settings.Global 的 ipe_pencil_mac_addr，因此残留地址能掩盖真实配对丢失。当前实机（11:55）该地址仍是目标笔；Bluetooth bonded devices 中却没有目标笔，ODM hall 服务为 stopped，模块拥有 owns-odm-hall-stop 标记。控制器和现用弹窗桥接没有 createBond；停止旧 hall 时未接管这条配对请求职责。

地址是目标身份提示，配对状态是认证关系。两者不能等同：

$$\mathrm{NeedsPair}=(\mathrm{BondState}=\mathrm{BOND\_NONE}),\qquad
\mathrm{KnownAddress}\not\Rightarrow\mathrm{Bonded}.$$

这解释了“新的吸附请求能到桥接，但没有任何配对请求”的恢复缺口；它没有单独证明笔一定会响应补发的请求。

旧 retire-hall.sh 只检查 native PID 名称和非空 controller status，未证明桥接 READY，也未证明新配对执行者已就绪。其旧 PID 记录可以跨 boot 残留；改进时应绑定 boot/PID/starttime，并先完成职责接管再退休旧入口。

## 纠正先前交接中的来源与证据结论

11:55新读到的 launcher.log 明确记录：新增空 action 开机命令返回255、`Error: Not found; no service started`，随后 BOOT_ENTRY failure。因此 11:03:12.448 的 BLE 进程不能归功于这条失败命令；ODM 与 retire-hall 的 startservice 都是待核对的其他来源。旧恢复观察器最终 startup_timeout，bluetooth_events=0，已退出。

原来11:03的 Bluetooth Java 日志已轮转。静态 ROM 中存在多条 removeBond 可达路径，也存在 createBond 路径；不能把“现网可用的 PenAutoPair 入口”扩大成“ROM静态代码只有这一个自动配对入口”。目前不能确定早期删除配对的主体。

毫秒间隔提示内部路径，但不能排除已经排队的异步调用或跨进程操作；同毫秒也不能确定内部先后。最初KEY_MISSING归因与失败恢复缺口应分开。

## 已执行的恢复与新证据

先把所有 logcat 临时缓冲从256KiB（stats原64KiB）扩至16MiB，并在本机持续保存日志。只调用现有已装 PenAutoPair，没有修改笔固件、蓝牙密钥或新增 GATT。

11:56:48按审阅建议发一次带目标MAC的 attach；11:57:49按用户“再发一下”重发一次。日志确认：

```text
BluetoothDevice: createBond(): called by: com.futureharmony.penautopair
BluetoothAdapterServiceBinder: createBond ... from uid/pid=10339/335
```

因此这个ROM确实有可用于下次取证的调用主体日志。两次请求均先到BONDING；PenAutoPair等待5秒后扫描3秒，未发现目标；约35秒后蓝牙报告BOND_NONE、Status9/hciReason104，期间未捕获到先前的Remove bond调用。当前不能把它称为重现旧解绑故障，也不能把发送成功称为配对成功。

用户之后取笔写字再吸附，但事件发生时前一轮尝试已经结束，新入口仍缺失，没有新的配对请求。用户反馈能写字、无振动、无弹窗。触控书写与BLE反馈/显示的依赖不同，这不证明BLE已连。

下一步使用 PairOnDockProbe：通过FileObserver监听控制器status.txt的CLOSE_WRITE/MOVED_TO，再读取物理吸附状态；订阅后快照，必须观察新的取笔→吸附，才发一次现有PenAutoPair请求，90秒内未等到事件即退出。第一版直接用root app_process的SystemContext读取Settings，被框架以未注册应用线程访问provider拒绝；已改为文件事件加正常settings/am CLI。它是有期限的诊断，不是生产健康扫描，不改ODM服务或控制器等待策略。

## 准备中的生产修改

1. 将依赖失败原因和单次请求结果拆分为 dependency_reason、request_reason；旧reason保持兼容。AG Sol在限定的nativebridge_revision目录实现及测试，尚未部署。
2. 配对接管必须以真实bond状态为依据，并保留显式未配对/配对中/已配对状态；只在吸附窗口委托现有PenAutoPair，无蓝牙开启、解绑、额外GATT或无界重复请求。
3. 只有新执行者完整订阅并完成快照、且其身份与当前boot/PID/starttime匹配，才能退休旧配对入口。开机命令重复与Not found问题需按事件/实际生命周期验证。
4. 暂缓原第二/三层事件可靠性和去tick，先稳定配对及开机。完成设计、独立测试、源码配置提交后才能部署下一版。

原始证据保存在 reviewer/device-revision-deploy/ 下的 fable-followup-baseline.txt、fable-followup-bluetooth-before.txt、pair-recovery-log-buffer.txt、pair-recovery-live-logcat.txt、pair-recovery-logcat-all.txt、pair-recovery-writing-physical.txt。前一交接 FABLE_REVIEW_HANDOFF.md 应结合本更新阅读。
