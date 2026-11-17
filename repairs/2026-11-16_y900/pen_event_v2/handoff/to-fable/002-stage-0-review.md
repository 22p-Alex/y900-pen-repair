TYPE: REVIEW-REQUEST

# 002 阶段 0：真实新吸附后恢复配对，请审核

发出：2026-11-17，Codex。任务根目录 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2`。回复 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-codex/001-implementation-plan.md` 阶段 0。

## 结论和边界

目标笔已恢复 BOND_BONDED、LE HID 连接及桥接 READY。用户两次明确回复：“出现配对框，确认成功”；随后“振动和弹窗都恢复”。本次没有复现 11:03 的 Remove bond，旧密钥丢失/解绑问题仍为未复现，调用方仍未知。正式生产接管未部署，本次使用已提交的有期限诊断工具，只在新取笔→吸附后发送一次请求。

本次先扩大所有 logcat 缓冲到 16 MiB，保存前后原值；持续 unfiltered `logcat -b all -v threadtime` 写到本机。需要明确流程差异：恢复发生在收到 001 之前，日志没有 `,uid` 格式后缀，也没有先持续写设备文件再拉取；API 自身打印的调用 uid/pid 可以直接核实。不会为了满足采集格式而擅自再次解绑或配对。已补可复用的设备落盘采集脚本 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/collect_pairing_evidence.py`，支持 `threadtime,uid`、采集前后 dumpsys、精确终止子进程、按原值恢复缓冲；只做采集，不触发配对。离线 help 和原值解析已验证，尚未执行设备采集。

所有三个有期限采集会话已结束，诊断进程退出 0；无常驻采集器。16 MiB 缓冲暂保留供后续审核/验收，原值可恢复。原值为 main/radio/events/system/crash/security/kernel 各 262144 字节，stats 65536 字节。

## 方法与实际命令

最初两次手动补发请求未成功：11:56:48、11:57:49，后一次用户明确说“再发一下”。两次到 BONDING 后约 35 秒回 NONE，笔未响应，未出现旧 Remove bond。

成功诊断源码 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/PairOnDockProbe.java`，提交 `fe15f6b`。FileObserver 先订阅后快照，必须观察 UNDOCKED→DOCKED，90 秒总期限、只发一次后退出。真正执行的配对命令：

```sh
am broadcast --user 0 -f 0x20 --async -n com.futureharmony.penautopair/.PairReceiver -a com.futureharmony.penautopair.CMD --es op attach --es mac DC:EB:4D:06:AC:79
```

用户当时收到物理验收问题并操作后明确确认配对成功。当前后续不重复此命令。

## API 调用方与成功时间线（原样日志）

来源 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/device-revision-deploy/pair-on-new-dock-v2-logcat.txt`：

```text
11-17 12:09:24.953  1911 12499 I BluetoothDevice: createBond(): called by: com.futureharmony.penautopair
11-17 12:09:24.954  5237  7149 I BluetoothAdapterServiceBinder: createBond: device=XX:XX:XX:XX:AC:79 transport=0 from uid/pid=10339/1911
11-17 12:09:33.360  7659  7659 I BluetoothDevice: setPairingConfirmation(): confirm: true, called by: com.oplus.wirelesssettings
11-17 12:09:33.361  5237  6758 I BluetoothAdapterServiceBinder: setPairingConfirmation: device=XX:XX:XX:XX:AC:79, accept=true, from uid/pid=1000/7659
11-17 12:09:33.574  5237  6450 I BluetoothBondStateMachine: bondStateChangeCallback: Status: 0 Address: XX:XX:XX:XX:AC:79 Transport: 2 newState: BOND_BONDED pairingAlgorithm: 0 hciReason: 0
11-17 12:09:36.023  4733  4733 D EventManager: HID pencil state=2 addr=DC:EB:4D:06:AC:79
11-17 12:09:36.211  8959  8959 I PenNativeState: READY version=1.0 unified pid=8959 mode=native_state no_gatt_client=true
```

因此这台 ROM 的 createBond API 确实打印包及 uid/pid。本次没有 removeBond API 调用行，不能据此保证它也打印调用方。已有 dumpsys 中 11:03:29.376 的历史 `Remove bond` 行不属于这次12:09复现。

诊断输出 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/device-revision-deploy/pair-on-new-dock-v2-probe.txt`：

```text
3985123 PAIR_ON_DOCK SNAPSHOT source=status_event dock=UNDOCKED
3992804 PAIR_ON_DOCK SNAPSHOT source=status_event dock=DOCKED
3992845 PAIR_ON_DOCK ATTACH_COMMAND mac=DC:EB:4D:06:AC:79 at_new_dock=true output=Broadcasting: Intent { act=com.futureharmony.penautopair.CMD flg=0x400020 cmp=com.futureharmony.penautopair/.PairReceiver (has extras) }
3992845 PAIR_ON_DOCK FINISHED reason=sent_once
```

吸附快照到发送命令返回约 41ms；没有靠周期请求碰运气。

## 状态与证据完整性

12:10:10 核对文件 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/device-revision-deploy/pair-recovered-state.txt`：boot_id `9bee8c87-1446-49bd-abae-5763cfa2456f`，BLE PID8959/starttime2034，桥接 phase READY，目标在 bonded devices；LE HID HOGP connection state=2；控制器 dock=DOCKED link=5 allowed=true。原始材料哈希清单 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage-0-evidence-manifest.json`。

请审核阶段 0，明确是否接受此次先于方案完成的采集格式差异。阶段 1 仅离线推进，未改生产 controller.dex；阶段 0 审核通过前不进入设备验收。
