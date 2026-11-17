# Y900 手写笔重构：进度与问题审核交接

更新：2026-11-17 11:15，北京时间。供 Fable 独立审核；本文记录证据和待查事项，尚未确认本次配对失败的根因。

## 1. 当前结论

**第一层弹窗桥接返工已通过离线检查及正常启动后的实机验收；新增开机入口已提交部署，但随后冷启动配对失败。整个修复尚未完成。第二层事件通道、第三层去掉固定 tick 尚未实施。**

最新用户反馈：重启后“显示无法配对笔”；按取笔等待5秒再吸附的方法尝试后，“没有出现配对提示”。最新只读检查仍为未连接、桥接 WAIT_IDENTITY。

审核的首要问题是：为什么原配对加密失败后，重新配对在加密成功的同一毫秒出现 Remove bond 调用；这个调用由谁触发，是否与既有模块或新增服务入口的时序有关。

## 2. 环境与修改边界

- 平板：Lenovo Y900 / TB522FU，ColorOS 17 移植 ROM，OPD2511、Android SDK 37；笔：Lenovo Tab Pen Pro 2。
- 有线 ADB 序列号 HA2Q67G1；KSU root。
- 主工作区：`/Users/22p/Documents/ChatGPT/Andriod`。
- 本任务目录：`repairs/2026-11-16_y900/pen_event_v2/`。下文路径均相对此目录。
- 主代理负责设计、独立审查、设备操作；AG 的 `ccs-ag/gpt-6.1-sol` 负责限定目录中的实现及 ROM 调用链逆向辅助。

本轮生产改动只有原生弹窗桥接 APK 和 launcher 的 service.sh；现网 controller.dex 未改。没有修改笔固件、触控固件或系统配对密钥，也没有在新桥接中增加 createBond、removeBond、connectGatt 调用。**这不等于排除了既有控制器、旧 hook、厂商服务或系统栈的影响。**

## 3. 原始问题与三层设计

原始症状是还能写字、有振动，但电量弹窗丢失。旧桥接在身份校验成功前不登记监听；开机身份未就绪时抛错退出，后续事件无法唤醒。吸附请求又在条件不满足时直接丢弃。

设计以单线程状态机、先订阅再快照、连接代次、卡片 revision、资源登记 token 为核心。显示条件为：

$$\mathrm{Show}=D\land A\land C\land R\land U\land B$$

其中 D=仍吸附，A=屏幕允许，C=目标笔连接，R=桥接 READY，U=有效吸附请求，B=已知有效电量。TX 是充电数据，不属于显示许可。单次超时用于有期限的操作；阻塞事件循环与固定周期轮询需区分。

| 层 | 内容 | 实际进度 |
| --- | --- | --- |
| 第一层 | 原生桥接订阅、身份握手、请求保留、生命周期 | 桥接返工离线及正常启动后实机通过；冷启动新增入口后配对失败，仍未验收通过 |
| 第二层 | netlink 通道重建、溢出后对账、事件可靠接收 | 设计及现网 dex 往返基线完成；尚未修改生产控制器 |
| 第三层 | 去固定 tick，屏幕/hall 服务/期限驱动等待 | 仅完成设计；尚未实施，不能称为完整事件驱动或宣称续航提升 |

## 4. 已完成且有证据的桥接修复

1. TX=0 可以显示电量卡；TX 更新不推进卡片 revision，因此不破坏取笔关闭及自动关闭。
2. 监听登记在应用 Context；真实 CoreService 每次 onCreate 重新读取 manager 字段 b 并握手，真实 onDestroy 退休对应 owner。
3. callback 登记 token 与卡片 revision 分离；旧注销或死亡不能删除同 Binder 的新登记。
4. ROM 的 k0→g→Object 链无 Binder 接口，删除无效 manager death watch；callback Binder 死亡仅清理其资源。
5. 身份未就绪仍保留监听和有限重试入口，要求 BOND_BONDED；不将 ACL 连通或配对中视为 READY。
6. 吸附请求有单调时间线，默认 TTL=5000ms，可配置且不续租。TTL 的硬件适用范围仍需实机慢恢复样本验证。

生产源码：`nativebridge_revision/src/local/penfix/compat/NativeBridgeV2.java`。

独立检查：主代理14项回归全部通过；Sol 45用例/1424断言、原补测17项/50检查、返工补测15项/49检查通过。两次构建一致；SDK37签名、ZIP对齐和包条目审计通过，只增加 classes2.dex 并更换 xposed_init 一行。相关报告为 `reviewer/REVISION_REVIEW.md`、`reviewer/REVISION_OFFLINE_ACCEPTANCE.json`；首版失败对照保留在 `reviewer/FIRST_LAYER_REVIEW.md`。

## 5. 已通过的实机范围及其限制

第一次重启 boot_id=`7dc3eae6-9563-49dd-b1aa-323785cc224d`，厂商 BLE 服务没有运行。正常执行一次：

```sh
am start-service -n com.oplus.ipemanager/.btadsorb.CoreService
```

之后 BLE PID15535/starttime9750，桥接 READY。用户明确确认连接、电量弹窗、振动均正常，弹窗自动关闭。

日志记录4次 TX=0 吸附显示成功：两次取笔提前关闭为1395/754ms；两次保持吸附自动关闭为4511/4518ms；最近一次请求19ms完成。**这是服务启动后的物理验收，不是自动冷启动验收，19ms单个样本也不能证明5秒TTL覆盖慢恢复。**

短期后台观测100.92秒：BLE CPU新增计时0，PSS约24.94→24.97MiB；控制器单核CPU约0.852%，PSS约61.18→63.33MiB；uevent socket Drops=0。只能说明这个窗口内的占用，不能推导日常续航改善或排除长时间异常。

证据：`reviewer/device-revision-deploy/physical-verification.json`、`physical-state.txt`、`background-summary.json`。

## 6. 新增开机入口及失败结果

为补 BLE 服务不自启，在既有 launcher 完成 Vector 配置和 enable flag 后、Controller 启动前，新增每个 launcher 生命周期一次的命令：

```sh
/system/bin/am start-service --user 0 -n com.oplus.ipemanager/.btadsorb.CoreService 9>&- </dev/null 2>&1
```

它没有新 ticker/daemon/重试，不开启蓝牙、不杀进程；保留父 flock，子命令关闭 fd9；保存输出与退出码。返回0但有 Error/Exception 也记失败。**命令成功只代表系统接受服务请求，不代表配对成功、管理器就绪或桥接 READY。**

实现：`boot_entry_revision/build_patch.py`、`verify_patch.py`。主代理12个 mock、字节保留检查及设备 sh -n 通过；已提交部署，详见 `reviewer/BOOT_ENTRY_REVIEW.md`。尚未逆向证明直接启动 CoreService 的全部间接副作用。

第二次重启 boot_id=`9bee8c87-1446-49bd-abae-5763cfa2456f`，BLE PID8959/starttime2034，桥接已加载但身份握手未通过。开机快照 adapter=12（开启）、bond=11（配对中）、connected=true；随后断连，目标笔不在 bonded devices 中。未捕获到相关 Java 崩溃。

## 7. 配对失败时间线：不要把末尾错误直接当根因

以下时间来自 Bluetooth dumpsys 保存的历史与 logcat events；为同一开机、同一目标笔：

| 时间 | 已记录的事件 |
| --- | --- |
| 11:03:09.052 | ACL/GATT已打开，holders最初为系统 hid，随后有 BatteryService |
| 11:03:09.371 | Encryption failed，HCI_ERR_KEY_MISSING；系统发起本地断开 |
| 11:03:09.429–451 | key missing count增加；Create bond，进入 BONDING |
| 11:03:12.259 | SSP请求 CONSENT，等待确认 |
| 11:03:12.309 | 系统 BluetoothPairingDialog Activity 创建 |
| 11:03:12.448 | events中记录 BLE PID8959 的 am_proc_start，调用包为 com.android.shell |
| 11:03:29.201 | Ssp reply accept:Y；开始继续协商 |
| 11:03:29.376 | Encryption success；同一毫秒 API Remove bond，仍在配对流程中 |
| 11:03:29.393–394 | 断开后 SMP_CONN_TOUT，bond NONE/auth_failure |
| 11:03:29.460 | 目标笔 Remove from storage |

可确认的是 KEY_MISSING 发生在本次 BLE 进程启动事件之前，因此不能直接说“新桥接初始化导致最初密钥缺失”。但 launcher、既有控制器等已在运行，服务请求的更早时序仍需核对，不能因此排除整个模块影响。

同样，17秒确认延迟是事实，但日志在报超时前记录了加密成功与显式 Remove bond，不能把故障简化为“用户点击太晚”。加密成功也不等于 bond 已完成；要找到 Remove bond 的主体、调用原因与 bond pending 的处理，才能判断因果。

证据：`reviewer/device-revision-deploy/pairing-after-redock-state.txt`（Bluetooth历史，第2618–2708行附近）；`pairing-after-redock-logcat.txt`（events中的Activity/进程时间）；早期快照为 `boot-entry-second-boot.txt`。部分原始日志含 NUL，读取时应替换 NUL 或用 rg -a。

## 8. 最新状态与未解问题

11:14之后只读核对：Controller仍为 DOCKED、awake=true、link=0、allowed=false、BLOCKED；桥接仍 WAIT_IDENTITY，当前 request revision=8 创建后约5004ms过期，identity_ready/link_ready/battery_ready均=-1、displayed=-1。说明新的吸附请求到达了桥接，但配对/身份/连接未恢复，所以不能显示卡片。

最新 reason 为 request_expired；此前是 identity_failure: retry_budget_exhausted。请求期限和身份失败共享 reason 字段，最后一次事件会覆盖前一诊断原因，需审核是否应拆分长期依赖失败原因与单次请求结果。

当前不确定性：

- 最初 KEY_MISSING 是笔端、主机存储/缓存还是已有连接逻辑导致，尚无证据区分。
- Remove bond 的调用主体未定位；不应仅凭蓝牙栈中的 API 记录认定为某个应用。
- 重新吸附有真实 hall/充电变化，但没有新的配对提示；需要查正常配对入口的资格、连接策略、设备缓存及失败后的恢复状态。
- CoreService 无 extras 启动、厂商 CONNECT_PENCIL action 及既有恢复设施是否有竞争/副作用，正在由 Sol 逆向辅助核对，尚无完成结论。
- BOND_BONDED身份门目前是正确保护，不能用放宽门槛来伪造 READY。

## 9. 请 Fable 优先审核

1. **因果取证**：怎样用调用主体日志/Hook或已有框架日志确认 Remove bond 的UID、堆栈与原因；哪些证据足以区分主动清理、内部超时清理和配对状态冲突？
2. **服务入口**：直接启动 CoreService 是否符合 ROM 契约；是否需要监听系统就绪事件再做一次快照，或把“轻量订阅”与“厂商连接副作用”分开？不依赖固定 sleep 猜时序。
3. **职责边界**：已有 HID、反馈 GATT、ROM BLE 服务和恢复观察器的连接权责是否冲突；失败恢复应由哪一层单一负责？
4. **状态模型**：开机已吸附、配对中→失败、用户确认、蓝牙重启、Service owner重建，是否都有可靠事件和一次性期限；reason字段是否足够自述？
5. **验收准入**：下一版需同时覆盖已配对冷启动、未配对/密钥失配重新配对、取笔吸笔、TX变化、息屏与蓝牙切换；离线测试必须补配对调用链，不能只测显示状态机。
6. **后续重构**：在配对恢复和冷启动稳定之前，是否应暂缓第二/三层，以减少同时变化并保留可比较基线？

## 10. 版本、证据和回滚

当前分支 `codex/pen-nativebridge-v2`，相关提交：baa98d6（桥接验收与安全部署）、abe2854（热启动物理验收与开机缺口）、73a6d17（一次性开机入口）。更早的源码被并发色彩任务提交 f526715 一并纳入，已保留历史，没有重写。

11:14实机重新核对哈希：

```text
adapter.apk    ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29
service.sh     6527f1bb83076b1c778ab50a099d2e2d4804d246561e0d7c54716fed0e12db56
controller.dex 071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d
```

以上哈希已与实机证据 `reviewer/device-revision-deploy/fable-handoff-state.txt` 核对；生产控制器保持原基线。

设备有两级备份：`/data/local/tmp/penfix-nativebridge-boot-entry-backup`（仅service）与 `/data/local/tmp/penfix-nativebridge-revision-reviewed-backup`（前一APK、配置、模块自身CE/DE及scope）。局部撤销使用 `reviewer/update-boot-entry.sh`；完整撤销要先撤boot入口，再用 `reviewer/device-revision.sh` 回退APK层。

模块CE/DE备份不是系统蓝牙密钥备份，不能据此恢复配对。当前只做诊断，没有为本次故障清空蓝牙数据、改写密钥或反复杀BLE；后续修复应先有调用链证据，再选择最小可回滚改动。

统一设计为 `DESIGN.md`，进度为 `PROGRESS.md`。本文供审核使用，未替用户向 Fable 发送消息。
