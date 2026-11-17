# 控制器配对职责接管（阶段1，离线候选）

当前设备仍运行原controller.dex。本目录不改弹窗APK、ODM、service.sh、原控制器等待策略或蓝牙密钥。部署须经Fable审核，源码与配置先提交，设备备份并验证回滚。

## 行为与来源

`PairingPolicy.java` 是实际生产决策类。已配对的目标永远不委托配对；真实NONE、蓝牙开启且吸附时开始一次有界轮次。BONDING之后不重发；失败回NONE、超时或已开始后关闭蓝牙，都消耗本次吸附资格。明确取下再吸附才重新允许。蓝牙原本关闭时尚未消耗资格，随后开启且仍吸附时可以发起。初次当前进程物理DOCKED快照按一次吸附处理，不读跨boot旧status.txt。

`PairingCoordinator.java` 在现有root控制器内运行。蓝牙广播使用真实HandlerThread；物理输入复用现有PhysicalDock读数，在所有厂商服务查询之前接入。稳定重复读数在入队、查询蓝牙之前去重，因此原有tick不会产生新配对任务。快速UNDOCKED→DOCKED分别捕获，不合并成最终值；bond事件携带自己的状态快照，避免BONDING→NONE被一次较晚查询抹掉。

| 参数 | 值 | 依据 |
| --- | --- | --- |
| ROUND_TIMEOUT_MS | 45000 | ODM c17fix_pen.conf 的PEN_AUTOPAIR_WAIT_SEC=45 |
| UNKNOWN_RETRY_INTERVAL_MS | 10000 | ODM PEN_AUTOPAIR_RESCAN_SEC=10 |
| MAX_KNOWN_ATTEMPTS | 1 | 真实新边沿请求成功；静止吸附两次失败；避免重复提示 |
| MAX_UNKNOWN_ATTEMPTS | 5 | t=0/10/20/30/40秒，严格限于45秒轮内 |
| COMMAND_TIMEOUT_MS | 3000 | 本次正常异步am命令约41ms；这里只约束命令子进程，不当作硬件配对上限 |

未知地址重发是本轮的一次性定时器，结束后移除；没有常驻轮询。PenAutoPair的默认预算8000ms：有效地址先直接createBond并最多等待5000ms，未完成再扫描至少3000ms；空mac直接扫描8000ms。正常10秒间隔大于8秒扫描预算，但组件没有外部完成回调，不能证明极端调度停顿时旧线程已退出。吸附充电停止广播时，有限重发也不能保证配对成功。

目标沿用现网RomBluetooth及FactoryChargeState的固定身份DC:EB:4D:06:AC:79。生产policy支持有效已知身份优先、再用FactoryChargeEvent.mac；拒绝全0、全F、畸形地址。现网单笔版本若线圈报告另一有效地址，记录IDENTITY_MISMATCH_FIXED_TARGET并保持目标，避免只改配对却让连接、反馈和身份门仍指向旧笔。该限制不会静默切换另一支笔。

PairReceiver会对任何名字含Lenovo Tab Pen的已配对设备直接跳过，这与控制器的精确目标判据不同。本版不改该APK；发送后没有观察到BONDING/BONDED时记录DELEGATE_NO_BOND_PROGRESS_OBSERVED。没有ACL/配对请求事件的失败、出现提示后的失败、明确拒绝分别记录；未收到事件只能证明缺少观测，不能证明硬件故障。`dock_to_dispatch_ms`及`query_ms`保留真实边沿到派发的延迟。发送前不睡眠或预先扫描，真实身份/蓝牙校验仍保留。

协调器只取消自己的待发、子进程和重发，不调用createBond/removeBond/connectGatt/cancelBondProcess，也不替用户开启蓝牙或确认配对；既有组件已经受理的系统配对可继续。日志DELEGATE_ACCEPTED只表示am命令成功返回，不表示配对已成功。

来源：`../reviewer/fable-review/work/smali/com/futureharmony/penautopair/PairReceiver.smali`；`../reviewer/fable-review/c17fix_pen.conf`与`pen_hall.sh`；`../handoff/to-codex/003-stage-0-review-and-stage-1-design.md`。Android广播常量与unbond reason使用Android35 API及[AOSP BluetoothDevice.java](https://android.googlesource.com/platform/packages/modules/Bluetooth/+/refs/heads/main/framework/java/android/bluetooth/BluetoothDevice.java)；日志只在reason=2时标记明确AUTH_REJECTED。

## 构建与保留性

```sh
bash /Users/22p/Documents/ChatGPT/Andriod/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/run-tests.sh
python3 /Users/22p/Documents/ChatGPT/Andriod/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/build.py
```

build.py先核对现网基线哈希071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d，再建立同工具往返基线。原137类往返逐字一致；候选只改变ControllerDaemon.run及其charge-event回调两方法，其余136原类及其他原方法、字段、注解不变。新增类仅在penfix/pairing/，核验其dex不调用禁止API。输出controller.dex及证据build-manifest.json留本地，不提交构建产物。

实际生产policy的44条断言通过；独立host fixture直接编译实际Coordinator，13项/75条断言通过，覆盖订阅、稳定读数无任务/查询、快速双边沿、BONDED无派发、后开蓝牙、退出清理、BONDING→NONE状态快照及失败诊断。run-tests.sh统一运行两套测试；fixture不会连接设备，宿主没有/system/bin/am，进入派发只会失败为IOException。虚拟时钟和宿主线程验证事件契约，不能证明ROM广播一定送达、真实边沿延迟或硬件连接成功。

## 设备备份与回滚（尚未执行）

审核通过后以当版build-manifest.json中的output_sha256为准，将候选和两份脚本推到/data/local/tmp，再用root执行install-controller.sh，参数为候选绝对路径和审核哈希。脚本要求现网文件仍等于固定基线，先把原文件cp -p备份到/data/local/tmp/pen-pairing-backup-<候选哈希>/controller.dex，验证原哈希，再在同模块目录临时文件写入并原子rename，保留权限并restorecon。

回滚执行rollback-controller.sh，唯一参数为当版候选哈希；先核对备份=原哈希、现网=该候选，再原子恢复原文件。两脚本不自动重启服务或平板，避免没有用户参与就触发配对。替换磁盘文件不会更新已经加载dex的控制器进程；后续受控启动与物理验收另按handoff规则执行。它们只备份controller.dex，不能当作蓝牙密钥或整个模块的备份。

## 仍需实机验收

Fable方案的7项物理验收及额外两项：未配对且开机已吸附；未配对且一直吸附、之后开启蓝牙。两项可能发起但笔不响应，必须区分日志；取下重新吸附应有新的资格。冷启动和bond变化前启用带uid的原始日志采集。所有配对框由用户确认。

主代理补查并修复了轮开始后UNKNOWN_BOND直至deadline的异常分支：到期判断先于未知状态返回，清除所有轮内定时器。新增policy前测失败，后测通过；真实Coordinator新增一次性deadline/0后续查询的回归，防止故障时后台空转。
