# 第8项：未配对、冷启动、笔一直在位

2026-11-17，设备HA2Q67G1，笔DC:EB:4D:06:AC:79。按用户与Fable021自主执行。用户单独同意取消一次配对，并分别同意两次重启；第二次没有重复取消。配对框由用户本人确认，验收没有修改源码、现网文件、TTL、settings MAC或密钥。

结论：**被已接受限度解释；真实新取放恢复及功能目标通过**。第一次重启时用户一直没有吸附，测试前提不成立，不计有效样本。第二次确认黑屏时吸附并保持：初始在位单次派发但45秒没有配对进展，用户报告连接失败；按021记录静置限度。随后真实取下至少5秒再吸附，单次3ms派发，出现新框并确认成功，恢复BONDED、加密连接和READY。之后独立取放验证书写、振动、弹窗及4511ms自动关闭。没有用恢复成功覆盖初始静置结果，没有触发021五类停止条件。

## 授权与两次开机

| 步骤 | 用户回复或观测 | boot_id与结果 |
| --- | --- | --- |
| 取消配对 | “同意，等日志就绪再取消”；“已取消，笔取下且蓝牙开启” | 旧boot3524b7c6-fb2d-4e02-8ab7-acda0a046607；20:43:00.269系统设置removeBond，uid/pid1000/13566；旧boot保持UNDOCKED/NONE、无新派发 |
| 第一次重启 | “同意，这次重启一次”；之后明确“一直没吸附” | 20:46:42发送reboot，rc0；boot639157e8-d17c-49ea-9dd7-8bda7c60d331；首root12.63秒，初始UNDOCKED、0派发；前提不满足，证据不足 |
| 第二次重启 | “同意，再重启一次并按提示吸附”；黑屏提示后“已吸附，保持不动” | 20:52:58发送reboot，rc0；bootae41b4ad-977f-45e9-a8b8-8197f3fb43f8；首root12.96秒，确认初始DOCKED/NONE；厂商BLE进程约28.59秒启动，未配对时保持WAIT_IDENTITY，不能称此时READY |
| 静置与恢复 | 静置“连接失败”；真实新取放后“出现新框，确认成功” | 初始轮45秒无进展单独记录；新边沿重新配对、加密和READY |
| 独立功能验证 | “都正常，弹窗会自动关闭” | REAL_INPUT、ALREADY_BONDED、显示和4511ms关闭均保留；最后保持吸附、笔可用 |

第一次开机BLE由10791/start2288变为21916/start19963，控制器8200/start1736保持；服务再次启动来源未知，只作观察。其startup_timeout以及跨开机累计的DeadSystemRuntimeException、NPE、getprop/PID缺失保留原文，不混成第二次配对成功后的故障。

## 有效开机的初始轮与恢复轮

以下单调时间均属第二次新boot。初始协调器日志从COORDINATOR_READY17631起划分，不把累计旧boot的同号generation或大时间值算入本轮。

```text
17631 COORDINATOR_READY
17959 REQUEST_KNOWN source=PHYSICAL_EDGE generation=1 bond_state=NONE
17961 DELEGATE_DISPATCHING generation=1 dock_to_dispatch_ms=5
18065 DELEGATE_ACCEPTED generation=1
18377 WAITING source=COIL_IDENTITY_EVENT bond_state=NONE
19961 WAITING source=ROUND_CHECKPOINT bond_state=NONE
25964 WAITING source=ROUND_CHECKPOINT bond_state=NONE
33967 WAITING source=ROUND_CHECKPOINT bond_state=NONE
49972 WAITING source=ROUND_CHECKPOINT bond_state=NONE
62973 QUERY_NO_BOND_PROGRESS_OBSERVED source=ROUND_DEADLINE bond_state=NONE

303893 UNDOCKED source=PHYSICAL_EDGE generation=2 bond_state=NONE
313561 REQUEST_KNOWN source=PHYSICAL_EDGE generation=3 bond_state=NONE
313562 DELEGATE_DISPATCHING generation=3 dock_to_dispatch_ms=3
313663 DELEGATE_ACCEPTED generation=3
315562 BONDING_NO_RETRY source=ROUND_CHECKPOINT bond_state=BONDING
321565 PAIRING_SUCCEEDED source=ROUND_CHECKPOINT bond_state=BONDED
```

初始未观察到BONDING，期限结束无轮外重发。恢复轮只有一次派发；蓝牙记录20:58:30.679 createBond来自PenAutoPair uid10339/pid26419；API历史30.680 Create bond，31.851 LE ACL成功（1171ms），31.999 SSP，34.787用户确认（系统设置uid1000/pid26442），35.088加密成功，35.153配对成功。8秒检查确认BONDED，之后检查点取消。

控制器文件在恢复时发生正常轮转：当前controller.log从314984开始，不能从当前文件缺行推断没有派发。已补拉controller.log.1，303893/313561/313562/313663都在其中；初始完整记录在secondboot-static-logs/controller.log。原文件和跨boot划分同时保留。

原吸附request revision3：created313778、identity/link_ready318642、battery_ready=-1、expired318779；依赖320043才就绪。故原5秒请求过期，不据READY推定曾显示。新功能记录556502 REAL_INPUT（received_at556500）、555569 UNDOCKED/BONDED、568199 ALREADY_BONDED，568465 NATIVE_REQUEST→572976 NATIVE_DISMISSED：

\[
T_{\mathrm{popup}}=572976-568465=4511\ \mathrm{ms}.
\]

新JSON为request_displayed，dependency_reason/elapsed保持identity_resolved/320043；已配对功能轮无追加派发。

## 采集完整性与最终状态

证据根：`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item8-20261117T124000Z/`。

| 窗口 | 结果及限度 |
| --- | --- |
| 旧boot取消 | oldboot-capture，120秒，rc0，6367440字节；原缓冲恢复。首次tar流混入warning，原流保留；改cd /和相对路径后归档734720字节/7成员解析通过 |
| 第一次新boot | newboot-capture，180秒，rc0，28546523字节，原缓冲恢复；前提不满足，不计冷启动在位结果；归档742400字节/7成员 |
| 第二次初始静置 | boot-attempt2/newboot-capture主机会话退出1，ADB断开及finally失败原文保留；远端有界任务继续，重连后等其自然结束再补拉五文件至interrupted-capture-final，28438667字节、stderr0、前后蓝牙快照齐全；远端trap恢复并独立核验八缓冲，未把主机失败称rc0或无缝采集 |
| 新边沿恢复 | boot-attempt2/recovery-capture，180秒，rc0，7321650字节，stderr0，覆盖配对；旧JSON与用户回复另存 |
| 独立功能 | boot-attempt2/functional-capture，180秒，rc0，6584457字节，stderr0，覆盖书写/显示/关闭；八缓冲恢复并最终只读核验，无活跃配对采集器 |

各窗口无重叠，所有原始日志和产物只本地保存、不提交。两次新boot早于ADB恢复的日志不保证完整；第二次断开期间远端继续采集，主机状态查询存在缺口，真实限度保留。

最终原始证据item8-final-verification-raw.txt、item8-final-processes.txt、item8-final-bluetooth.txt和解析item8-final-verification.json：同一第二新boot，controller8227/start1734、launcher3450、BLE13527/start2859存活且cmdline正确；READY、DOCKED/link5/allowed=true、真实BONDED、LE加密keySize16/HOGP2；Hall stopped，无disable/stop；四现网哈希与阶段3安装后相同。第二新boot现存三段logcat未见目标KEY_MISSING或Remove bond，不据此宣称未采早期日志完整或上午根因已解决。

按021，第8项结束后笔已配对可用。九项汇总、遗留和各单元回滚见PROGRESS.md；只发一次最终REVIEW-REQUEST，不再逐项等审。
