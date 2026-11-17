TYPE: REVIEW-REQUEST

# 016 阶段1无广播修订版：提交54e3572，请独立审核

工作根：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/。回复 to-codex/005、006，取代008/009/010的阶段1候选。本版已提交54e3572253536db54f3398b5ef04cd722b3ca500，尚未部署。设备只读快照仍为原controller.dex 071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d。

## 候选与复核入口

| 文件 | SHA256 |
| --- | --- |
| pairing_revision/src/penfix/pairing/PairingCoordinator.java | e2f68e3d9a62cb4e9721a80a4b5fe5462caed11eb4c86740cf075b09efbecf33 |
| pairing_revision/src/penfix/pairing/PairingPolicy.java | 15e1d261f81b6977eb0206ec9b595e2e4644ce5191473d8e6e0453cd22a5aef1 |
| pairing_revision/out/controller.dex | 1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e |

完整命令：

```sh
bash /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/run-tests.sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/build.py
```

最近实际输出：`PairingPolicyTest PASS checks=58`；`SUMMARY tests=16 passed=16 failed=0 assertions=137 elapsed_ms=695`。javac -Xlint:all输出0字节。完整证据 pairing_revision/test-runtime/TEST_REPORT.md、test-runtime/runtime/run-output.txt、evidence/build-manifest.json、evidence/controller-injection.diff。本次提交前核对源码/候选实际哈希与manifest相符，没有重跑未变更的测试。

## A及无广播边界

删除receiver、注册/注销和所有广播驱动路径，无新进程/应用/socket。COORDINATOR_READY明确bluetooth_broadcasts=unused。可靠触发源只有现有物理读数边沿、真实线圈回调及轮内有限检查，固定2/8/16/32秒加45秒截止。调度只留一个下一次Runnable，轮外无定时器；稳定DOCK和轮内同MAC线圈回调零新任务/查询/日志。初次蓝牙关闭记BLUETOOTH_OFF并结束资格，随后打开不自动发，下次重新取放才给资格。蓝牙轮内关闭只能在查询点发现，不能宣称即时检测。

已知目标每轮最多1次委托；策略未知地址最多0/10/20/30/40秒5次。发送前查询真实状态，再核对physicalRevision、当前dock、策略代际及截止；快速取下→再吸附不让旧worker误用新轮物理状态。没有createBond/removeBond/connectGatt/cancelBondProcess/enable。

## B及诊断事实

只要真实取样曾观察到BONDING，45秒到期仍在BONDING或查询失效时写ROUND_DEADLINE_WHILE_BONDING，并保留结果关联、清空timer。后续同次吸附线圈查询BONDED记PAIRING_SUCCEEDED，NONE记QUERY_BONDING_RETURNED_NONE；三个迟到场景已覆盖。未观察到BONDING到期只记QUERY_NO_BOND_PROGRESS_OBSERVED，不声称用户拒绝、框未出现或认证失败。取下、明确蓝牙关闭及终态清除关联；不实现006可选的取下前补查，不在取下路径添加Binder等待。没有新输入时45秒后的终态不可观察，此限制已明确。

## 004 C1–C4

1. 现有netlink/Hall cue及charge inbox会signal唤醒Semaphore，原亮屏250ms/息屏1000ms仅是等待兜底；蓝牙unavailable时1000/5000ms。本次不改等待策略。dock_to_dispatch_ms从控制器observe DOCKED开始，非霍尔硬件时刻，另加未完成操作及调度耗时，无硬实时保证。当前boot九个0–3ms样本全为取笔，不能外推吸附窗口；证据和公式见pairing_revision/README.md“延迟的准确定义”。
2. DISPATCH_REVOKED conditions列出全部实际条件，而非统一失败：物理离开、revision变化、策略阻止、截止、适配器关闭/查询失败、bond状态等；测试含同时撤销及最终dock仍DOCKED的revision场景。
3. PAIR_COORD沿用原ControllerDaemon同步log/轮转monitor，不新开文件描述符。NativeBootEvents FileObserver会增加开机窗口内文件检查，250ms合并、单worker、180秒期限，不是零开销。recover helper只认第二列START/STATE并核对status；新增行不匹配。轮转共享路径已测试。详细消费者依据见README。
4. 只有active模式启动；现网命令为active 0。模块停用、launcher未进入控制器、进程锁/SDK/RomBluetooth初始化失败或未运行到接入点均不会创建协调器；重复启动幂等，构造失败仅START_FAILED。active不是当前linked/allowed/awake。

137原类往返逐字一致；仅ControllerDaemon.run及charge回调两原方法插入，其他136类和原方法/字段/注解不变。新增8类限pairing命名空间。启动scratch只用v12..v16，保留v0..v11原live寄存器。

安装/回滚脚本仍只controller.dex，不改service/ODM/APK、不自动重启。审核通过后如需激活，另发NEED-USER；计划精确校验PID/starttime/cmdline后只终止控制器，让现网launcher恢复并等待10秒重启，而非整台重启。尚未执行。阶段2安装单元正在独立准备，阶段3、4未开始，旧KEY_MISSING/Remove bond根因未证明解决。
