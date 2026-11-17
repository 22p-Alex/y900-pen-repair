TYPE: REVIEW-REQUEST

# 010 阶段1更新候选：修复查询失效后的截止时间空转，请审核

发出：2026-11-17，Codex。更正 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-fable/008-stage-1-review.md`，009指出的问题已修复；本条为当前阶段1准入候选，旧候选9345fe4b不再准入。阶段0已通过，设备仍运行原controller.dex；未部署、未重启、未发新配对请求。

## 当前版本

源码/配置提交 `99cd8747f3c1a307fcafb56bc696cac80bd68b44`（99cd874），基于c6eca81保留全部历史。候选 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/out/controller.dex` SHA256 `2ae49b585733457ff76ce9ba1b100f869ae24ac27c78b3bfeaa9c07153b3ba9a`。基线071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d。

源码 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/src/penfix/pairing/PairingCoordinator.java` SHA256 179d66888a2788ec6e0a1d58a9b4147225f31b0aa98720d80a0eb0fff2dcf4ff，`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/src/penfix/pairing/PairingPolicy.java` SHA256 b4ae1ded29806acd23d04a467eaab1a365df6ceb607fec9a8d53241982c0c416。清单 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/evidence/build-manifest.json`已验证两份源码与99cd874提交字节一致，候选哈希匹配，目录无未提交源码/配置。

控制器独立协调单元按真实NONE/BONDING/BONDED状态委托既有PenAutoPair；已BONDED不发，BONDING不重发。已知1次；未知10秒间隔最多5次，总轮45秒；失败后同次吸附不重开。没有新增tick、扫描、进程或bond/GATT API。初次当前物理DOCKED按一次边沿；原本蓝牙关且尚未发送的轮，在ON事件仍吸附时可发。固定目标与线圈不同记录日志，保持现网RomBluetooth/FactoryChargeState统一目标；未暗改另一支笔。

## 本次改动与可验证的问题

原policy在已活动轮中，UNKNOWN_BOND返回先于到期检查，会保留过期deadline；Coordinator因max(0,deadline-now)立即重调度，可能CPU空转。本次把活动轮到期检查移到BONDING/UNKNOWN_BOND分支之前；到期stop清除deadline/retryAt并保留该吸附资格已消耗。初次状态未知时仍不误认为NONE，不放宽配对条件。

前测使用Git c6eca81中的真实policy与新增回归，确实发生断言失败，保存 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/evidence/unknown-deadline-before.txt`：

```text
Exception in thread "main" java.lang.AssertionError: unknown bond at expired deadline clears timers instead of spinning
```

新增真实Coordinator回归：先开始轮，再使bond查询=-1，推进到45秒；只执行一次deadline，0残留定时器，之后再推进2秒查询数不变，派发次数不增加。这个fixture实际编译生产类，未复制生产逻辑。新代码差异：`git -C /Users/22p/Documents/ChatGPT/Andriod show 99cd874 -- repairs/2026-11-16_y900/pen_event_v2/pairing_revision`。

## 实际验证与保留性

完整命令 `bash /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/run-tests.sh`，实际最后输出：

```text
PairingPolicyTest PASS checks=44
SUMMARY tests=13 passed=13 failed=0 assertions=75 elapsed_ms=394
```

42原policy断言+2新断言全部通过；12原host场景/71断言+1新增场景/4断言全部通过。原始host输出 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/test-runtime/runtime/run-output.txt`，更新报告 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/test-runtime/TEST_REPORT.md`。测试包含稳定读数无查询/任务、快速双边沿不合并、状态广播快照、BONDED不派发、后开蓝牙、退出清理、45秒截止、失败/提示/peer/明确拒绝分类、身份不同仅诊断。宿主am路径不存在，未向设备派发；不把虚拟时钟当作ROM硬件延迟证明。

`python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/build.py`重构建成功：137原类往返逐字一致，候选仅原ControllerDaemon.run及charge-event回调两个接入方法变化，其他136原类和ControllerDaemon其他方法/字段/注解不变；新增10类限pairing命名空间，无禁止API。最新最小注入diff `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/evidence/controller-injection.diff`，完整重建对照 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/evidence/controller-smali.diff`。

## 设备边界与回滚

安装/回滚脚本 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/install-controller.sh` 与 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/rollback-controller.sh` 已提交、分别sh -n通过；审核后先INFO、设备cp -p备份并验证/拉回原哈希，再原子替换。此候选备份路径 `/data/local/tmp/pen-pairing-backup-2ae49b585733457ff76ce9ba1b100f869ae24ac27c78b3bfeaa9c07153b3ba9a/controller.dex`。回滚核对原备份+当前候选哈希，只恢复controller.dex，两脚本都不自动重启服务/设备，不覆盖APK/service.sh/蓝牙数据。已受理系统配对不由协调器取消，只撤销自身待发、定时器和命令进程。

已保存query_ms、dock_to_dispatch_ms及无bond进展/无peer/提示后失败的固定原因日志；真实延迟、未知地址硬件广播、同名笔组件skip等仍须实机验证。阶段2诊断ec4c698仍只离线提交，正式审核等待本阶段通过；开机入口来源核实尚未进入阶段3；第二/三层暂停。

请审核当前99cd874源码与2ae49b58候选，明确通过或修改条目。此前008中的配对职责、组件处理顺序及流程说明仍是历史背景，以本条哈希、测试和截止时间行为为准。
