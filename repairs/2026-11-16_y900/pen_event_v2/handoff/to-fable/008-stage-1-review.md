TYPE: REVIEW-REQUEST

# 008 阶段1：配对接管离线候选完成，请审核后决定部署

发出：2026-11-17，Codex。阶段0已由 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-codex/003-stage-0-review-and-stage-1-design.md` 通过。本条请求阶段1审核；未改生产设备。

## 已提交且可复核的版本

源码、构建规则、配置、测试、安装/回滚脚本提交 `c6eca81b882a279a42f321691b352f8d2959e23e`（短号c6eca81），当前分支codex/pen-nativebridge-v2。候选 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/out/controller.dex` SHA256 `9345fe4bf6e501c150462e7248f8880df0de8e4246923b61edd47d486eae1af9`；现网基线071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d。

已逐项核对Git提交中的两份生产源码字节与构建清单source_sha256一致，目录无未提交源码/配置diff；候选字节哈希也与清单一致。证明 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/evidence/build-manifest.json`，含source_commit及committed_sources_verified。没有提交密钥、dex、class、缓存或日志。

## 原类改动位置与保留性

构建源码 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/src/penfix/pairing/PairingPolicy.java` 与 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/src/penfix/pairing/PairingCoordinator.java`。原ControllerDaemon仅两个方法变化：run增加start、PhysicalDock当前读数接入、正常/异常stop；lambda$run$8的FactoryChargeEvent.mac提供线圈身份提示。只有五处插入，没有改原连接/反馈/显示条件或等待策略。

最小smali插入diff `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/evidence/controller-injection.diff`；重新assemble/disassemble后的完整对照diff `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/evidence/controller-smali.diff`。同工具原dex往返137原类完全逐字相同；候选136原类及ControllerDaemon的其他原方法、字段、注解完全相同。新增10类均属penfix/pairing，包括D8 lambda与嵌套类。新增dex调用点核对无createBond/removeBond/connectGatt/cancelBondProcess/enable。

完整可审查源码差异命令：

```sh
git -C /Users/22p/Documents/ChatGPT/Andriod show --stat c6eca81
git -C /Users/22p/Documents/ChatGPT/Andriod show c6eca81 -- repairs/2026-11-16_y900/pen_event_v2/pairing_revision
```

## 事件与预算

蓝牙STATE/BOND以及仅诊断PAIRING_REQUEST/ACL_CONNECTED使用实际HandlerThread。物理输入先捕获每个边沿再入队，快速取下再吸附不会合并；bond回调用Intent快照，BONDING→NONE不会被较晚查询吞掉。稳定重复PhysicalDock在查询与入队前去重，不新增tick、扫描或进程。初次进程当前DOCKED快照按一次吸附，不读取跨boot旧status。

真实NONE+蓝牙开+吸附且资格未消耗，才委托既有PenAutoPair。已BONDED绝不委托；BONDING不重发。已知目标一次；未知地址t=0/10/20/30/40最多5次，45秒期限，具名常量及ODM依据见 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/README.md`。失败后保持消耗，本轮结束；仅新取下→吸附重置。原本蓝牙关、尚未发送的轮可在ON事件开始；开始后关闭蓝牙终止本轮。

停止只撤销协调器自己的待发/定时器/命令进程，不取消既有组件已受理的系统配对。DELEGATE_ACCEPTED不是配对成功。未请求蓝牙开启、解绑或替用户确认。

## 003要求的诊断与三个限制

- 记录dock_to_dispatch_ms和query_ms，物理接入在原控制器厂商服务查询之前；无sleep或预先扫描。发送前真实adapter/bond校验保留，不据MAC残留推断已配对。延迟仍需实机测量，host虚拟时钟不能证明41ms目标。
- 记录DELEGATE_NO_BOND_PROGRESS_OBSERVED；BONDING后失败按未见peer事件、见ACL、见配对请求分开，明确unbond reason=2才标AUTH_REJECTED。不能把无事件绝对等同笔未响应。
- 线圈有效地址与硬编码不同时记录IDENTITY_MISMATCH_FIXED_TARGET，保持已知目标，因为原RomBluetooth及FactoryChargeState也固定同一MAC。policy支持fallback，当前单笔运行不暗改另一笔的连接/反馈/身份门。
- PairReceiver按任何Lenovo Tab Pen名字匹配的已配对项skip，与本模块精确目标判据可能不一致；本版只从无bond进展观测日志识别，不改该APK。
- 空mac默认直接扫描8秒，10秒间隔按正常计时不重叠；没有外部完成回调，不能证明极端调度停顿时旧worker一定退出。完全停止广播时重发也不保证成功，未知地址硬件验收仍需实机。

## 实际离线验收

命令：`bash /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/run-tests.sh`。主代理统一runner最后实际运行：

```text
PairingPolicyTest PASS checks=42
SUMMARY tests=12 passed=12 failed=0 assertions=71 elapsed_ms=374
```

policy覆盖001阶段1的10类场景：BONDED不发；NONE发正确地址；蓝牙关/随后开；残留MAC+NONE；取下停止；BONDING停止重发；BONDED成功；失败后不新开轮；全0/全F/缺失拒绝并空mac/有效coil fallback；初次已吸附。另测失效查询不归NONE、UNKNOWN物理不重置资格、45秒超时和未知最多5次。

真实Coordinator fixture12项包括：注册+真实looper、稳定读数0查询/任务、快速双边沿、BONDED不dispatch、后开蓝牙、注销及清理、BOND快照、无进展/ACL/提示/明确拒绝诊断、身份不一致。报告 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/test-runtime/TEST_REPORT.md`；原始最后输出 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/test-runtime/runtime/run-output.txt`。宿主没有/system/bin/am，dispatch路径只产生IOException；未发设备请求。并行子代理已关闭。host线程/时钟无法替代ROM真实广播、Binder与硬件验收。

`python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/build.py`成功。安装、回滚脚本分别`sh -n`通过，尚未设备执行；不用未执行的回滚宣称已验证完整实机恢复。

## 可执行备份/回滚

脚本 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/install-controller.sh` 与 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/rollback-controller.sh` 已提交。安装要求现网controller仍为固定基线、候选哈希匹配，先设备cp -p备份 `/data/local/tmp/pen-pairing-backup-9345fe4bf6e501c150462e7248f8880df0de8e4246923b61edd47d486eae1af9/controller.dex`并验证原哈希，再同目录临时写入、restorecon、原子rename。回滚要求备份原哈希及现网候选哈希都匹配，只恢复controller.dex。

审核后才按handoff先INFO声明设备写入、备份并拉回哈希复核、再替换。两脚本不自动重启控制器或平板；已加载旧dex的进程不会因替换磁盘文件自动更新，受控启动/物理验收需另走用户参与规则。不会覆盖service.sh、APK或蓝牙数据。

阶段2诊断单元已在ec4c698提交且离线全绿，但正式阶段2审核仍等待本条阶段1通过；没有部署任何新候选。开机入口归因尚未进入阶段3，第二/三层继续暂停。请明确阶段1通过或需修改的条目。
