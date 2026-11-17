# sink三次重启对笔开机入口的补充取证

2026-11-17，回应Fable handoff/to-codex/010。三次重启由sink任务执行，本笔任务只读拉取和整理；不计为阶段4物理验收。

## 结论与建议

三次新增boot-entry均以Not found / rc255失败，但三次BLE服务之后都启动并到了同轮READY，开机时目标笔都已配对，协调器没有派发配对请求。符合010的第一种分支，**建议单独移除失效的早期boot-entry**，保留原有厂商/ODM启动及当前恢复交接流程；不把入口延后或新增等待器。

这证明“早期入口未帮助这三次成功”，不证明所有厂商启动场景未来都无故障。第三次BLE较慢（60.53秒才启动），原生READY62.071秒，启动来源明确是android绑定；移除入口不会把这60秒等待变成即时连接。完整冷启动用户验收仍待阶段4。

本报告没有改service.sh。后续如果Fable批准独立service单元，基线应使用阶段2现网f019e673…，保留e5930d…APK哈希、其余启动顺序和Hall交接逻辑。不能把阶段2哈希回退成加入口前的旧值；“回到入口前”只应移除入口代码及其调用。安装/回滚需另送审，不与阶段2混在一起。

## boot_id映射的来源和限度

三份boot.json由sink任务原始采集，位于其工作树：
`/Users/22p/Documents/ChatGPT/Andriod/.worktrees/y900-color-sink-v121/diagnostics/2026-11-16_y900/color_rootfix/acceptance_1_2_1/`。

已只读复制到`handoff/evidence/sink-three-boots/`，每份源绝对路径及哈希记录在three-boots-index.json。笔launcher/controller/native日志是跨boot累计日志，每一行没有boot_id。映射按已确认的三次重启顺序、最新三次BOOT_ENTRY及COORDINATOR_READY分段建立；第三段与当前native-boot-context中的8af470b3/owner8188/start1772一致。

各boot的launcher/controller全文片段分别保存boot-1/2/3-*-excerpt.txt，保留累计原始行号；三轮间还包含shutdown输出。此映射是顺序与当前锚点推导，不伪称前两轮有逐行boot_id。BLE start秒数来自日志/proc starttime/100Hz；READY秒数来自原生日志elapsed毫秒，不用reboot命令的墙钟时间减出内核开机时间。

## 三次启动结果

| 次序 / boot_id | 控制器PID | BLE PID / 开机启动秒 | 原生READY秒 | 早期入口 | 配对协调器 |
| --- | --- | --- | --- | --- | --- |
| 1 / `d7afbcac-ca91-4058-84f7-02bbba6f0d8e` | 8182 | 12802 / 46.48 | 48.005 | Not found / 255 | COORDINATOR_READY、ALREADY_BONDED；0次派发 |
| 2 / `aa13423b-7d45-4ea7-af66-3b448a1824df` | 7908 | 10497 / 28.01 | 29.349 | Not found / 255 | COORDINATOR_READY、ALREADY_BONDED；0次派发 |
| 3 / `8af470b3-5d53-40d1-8394-2f656d0ed503` | 8188 | 14492 / 60.53 | 62.071 | Not found / 255 | COORDINATOR_READY、ALREADY_BONDED；0次派发 |

三次原生READY之后，boot-events的ready判据又核对该BLE PID/starttime及文本状态，分别在48.682、30.743、62.702秒确认handoff_complete；bluetooth_events一直为0。这是已有文件事件路径的成功，不能改称root蓝牙广播有效。

### Boot 1：d7afbcac-ca91-4058-84f7-02bbba6f0d8e

原始文件launcher.log:1208 / native-state.txt:532 / controller.log:1823。

```text
Starting service: Intent { cmp=com.oplus.ipemanager/.btadsorb.CoreService }
Error: Not found; no service started.
BOOT_ENTRY failure component=com.oplus.ipemanager/.btadsorb.CoreService rc=255 android_error=1
48005 READY version=1.0 unified pid=12802 mode=native_state no_gatt_client=true
48682 NATIVE_BOOT_EVENTS NATIVE_BOOT_RESULT state=ready delay_ms=0 reason=handoff_complete mode=event owner=8182 owner_start=1738 context=1 ble=12802 ble_start=4648 state_pid=12802 ready=1 ready_candidate=0 error_ms=0 attempts=0 link=unproven
17687 PAIR_COORD reason=COORDINATOR_READY source=BOOTSTRAP bluetooth_broadcasts=unused result_checkpoints=4
18000 PAIR_COORD reason=ALREADY_BONDED source=PHYSICAL_EDGE generation=1 mac=DC:EB:4D:06:AC:79 query_ms=1 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
```

2026-11-17 15:34:46 c17fix_pen: 吸附 → CONNECT_PENCIL DC:EB:4D:06:AC:79

### Boot 2：aa13423b-7d45-4ea7-af66-3b448a1824df

原始文件launcher.log:1261 / native-state.txt:548 / controller.log:1856。

```text
Starting service: Intent { cmp=com.oplus.ipemanager/.btadsorb.CoreService }
Error: Not found; no service started.
BOOT_ENTRY failure component=com.oplus.ipemanager/.btadsorb.CoreService rc=255 android_error=1
29349 READY version=1.0 unified pid=10497 mode=native_state no_gatt_client=true
30743 NATIVE_BOOT_EVENTS NATIVE_BOOT_RESULT state=ready delay_ms=0 reason=handoff_complete mode=event owner=7908 owner_start=1745 context=1 ble=10497 ble_start=2801 state_pid=10497 ready=1 ready_candidate=0 error_ms=0 attempts=0 link=unproven
17744 PAIR_COORD reason=COORDINATOR_READY source=BOOTSTRAP bluetooth_broadcasts=unused result_checkpoints=4
18075 PAIR_COORD reason=ALREADY_BONDED source=PHYSICAL_EDGE generation=1 mac=DC:EB:4D:06:AC:79 query_ms=3 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
```

2026-11-17 15:41:03 c17fix_pen: 吸附 → CONNECT_PENCIL DC:EB:4D:06:AC:79

### Boot 3：8af470b3-5d53-40d1-8394-2f656d0ed503

原始文件launcher.log:1302 / native-state.txt:564 / controller.log:1879。

```text
Starting service: Intent { cmp=com.oplus.ipemanager/.btadsorb.CoreService }
Error: Not found; no service started.
BOOT_ENTRY failure component=com.oplus.ipemanager/.btadsorb.CoreService rc=255 android_error=1
62071 READY version=1.0 unified pid=14492 mode=native_state no_gatt_client=true
62702 NATIVE_BOOT_EVENTS NATIVE_BOOT_RESULT state=ready delay_ms=0 reason=handoff_complete mode=event owner=8188 owner_start=1772 context=1 ble=14492 ble_start=6053 state_pid=14492 ready=1 ready_candidate=0 error_ms=0 attempts=0 link=unproven
18048 PAIR_COORD reason=COORDINATOR_READY source=BOOTSTRAP bluetooth_broadcasts=unused result_checkpoints=4
18379 PAIR_COORD reason=ALREADY_BONDED source=PHYSICAL_EDGE generation=1 mac=DC:EB:4D:06:AC:79 query_ms=3 adapter_enabled=true bond_state=BONDED awaiting_bond_result=false
```

2026-11-17 15:43:09 c17fix_pen: 吸附 → CONNECT_PENCIL DC:EB:4D:06:AC:79

## BLE启动原因、bond与ODM交接

- Boot1/Boot2：原生READY与观察器BLE PID/starttime保留完整，确认服务确实起来；没有找到对应两轮的原始am_proc_start/events存档，启动调用者和启动原因字段未知，不借用第三轮的bound-service填空。
- Boot3：阶段2重启宿主之前保存的logcat同boot，有以下事件：

```text
11-17 15:43:50.474 1000 2544 4212 I am_proc_start: [0,14492,10178,com.oplus.ipemanager:ble,bound-service,{com.oplus.ipemanager/com.oplus.ipemanager.btadsorb.CoreService},{ callingPackage = android, serviceType = bindService }]
```

原文件`handoff/evidence/codex-activation/stage2-post-restart-logcat.txt:1327`。因此第三次初始BLE启动是系统android的bindService，不能归给早期无action入口或ODM的startservice。后来15:56:33的PID31332是阶段2用户授权TERM之后的重建，不能当作冷启动PID。

三轮协调器BOOTSTRAP都读到BONDED，boot-events也都snapshot adapter12/bond12；没有DELEGATE_DISPATCHING。第三轮现网蓝牙管理器在阶段2宿主重启前后都显示AC:79 LE ACL:Y、16字节加密、le_linkkey_known:T/le_encrypted:T。上述证据说明取样时配对/加密正常。

前两轮完整蓝牙日志已随重启丢失，无法排除极短KEY_MISSING后系统恢复或缺失时段的Remove bond。第三轮保留的logcat和bluetooth_manager中未见实际KEY_MISSING/Remove bond事件，但没有证明蓝牙启动全过程缓冲完全覆盖。因此不写成“三次绝对没有密钥异常”，也不把本轮成功当作旧密钥丢失根因已修。

ODM三轮都先启动hall监视器，随后在各自15:34:46、15:41:03、15:43:09尝试CONNECT_PENCIL，后续还记录HID已在位。launcher三轮初始retire-hall都因native readiness未证实而保留hall，表示那时尚未完成ODM监视器交接。不能用“controller进程已启动”代表“Hall已停”：ODM仍在其启动期间执行了连接分支。未保存最终Hall停止的精确墙钟时间，不报告毫秒级先后。当前Hall已stopped。

ODM的CONNECT_PENCIL观察日志仍不检查退出码，所以不是命令成功凭据。Boot3的启动事件明确说明它没有在那一刻以startservice拉起BLE。Boot1/2的成功主体无法唯一确认。

## 附带异常，仅记录

跨boot launcher相邻关闭/重新启动区段有HidHostMonitor.close里的closeProfileProxy NPE，以及关机阶段restore-hall的getprop not found。新boot后均有正常COORDINATOR_READY/READY，当前未出现disable；这些行不能写成现网启动失败。它们属于既有关闭清理/依赖失效路径，未在本次阶段2或入口补证据中修改，供验收之后处理。

本轮没有删除开机入口，等待Fable回复。阶段2已安装激活且用户物理确认通过，042独立送审。
