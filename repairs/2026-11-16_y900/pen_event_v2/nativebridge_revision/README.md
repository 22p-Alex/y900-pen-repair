# NativeBridge 第一层返工交付

2026-11-17 新增结构化原因分离及诊断补充：`dependency_reason` 保存依赖/生命周期原因，`dependency_reason_elapsed_ms` 记录其最近更新的单调时刻，`request_reason` 保存最近单次请求状态，旧 `reason` 保持最近一次写入语义。真实 bond=NONE / BONDING 分别诊断为 `target_pen_unpaired` / `target_pen_bonding`。此次仅离线修改和构建，尚未部署；源码和配置由主代理核对后独立提交，按 Fable 004 指示，阶段2与阶段1分开正式送审；诊断候选尚未部署。最新产物、测试和字段定义见 [本次报告](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/evidence/reason-details/REPORT.md)。`evidence/reason-split/` 是首轮字段分离的历史记录，以下原交付时间、哈希和安装说明为此前第一层返工的历史记录。

阶段2新增诊断的安装与回滚只使用 [独立安装单元](../stage2_install/README.md)，其脚本仍待Fable审核，未部署。以下 `reviewer/device-revision.sh`、deploy.sh/rollback.sh 与“首次替换需要卸载”的说明均为旧版首次部署历史，不能用于本次阶段2更新；旧脚本的APK及service基线已经过时。首次桥接返工曾使用设备端备份和/data/local/tmp+restorecon安装，后续现网增加了boot-entry配置，本次独立安装单元会保留它。

本目录为独立返工版本。所有写入仅在 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/`；原 nativebridge、reviewer、inbox、harness、设计文件及工具链保持只读。全程离线，没有执行设备、adb、部署、回滚、网络或控制器操作。第一版失败证据原件保留，并逐字节复制到 `evidence/first-version-review/`。

设计与事实依据：[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/DESIGN.md](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/DESIGN.md)、[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/SOURCE_VERIFICATION.md](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/SOURCE_VERIFICATION.md)、[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/FIRST_LAYER_REVIEW.md](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/FIRST_LAYER_REVIEW.md)。实际祖先与生命周期依据是 reviewer/device-before-readonly 下的 vendor-ancestor-contract.json、vendor-lifecycle-contract.json：k0→g→Object 全链无接口；CoreService 是 final Service，onCreate/onDestroy 都是 declared public final、无参数 void。没有重新验证已核实的 52 方法结论，也没有整包重建。

## 改动与职责

- R1：显示条件为 $D\land A\land C\land R\land U\land B$。B 表示有效已知电量，身份校验包含在 READY 中。TX 只更新充电数据并触发重新求值，TX=0/未知不阻止合法显示。
- R2：card revision 只随物理边沿/显式请求/有效渲染变化，TX 不推进 revision。唯一持卡标识仍为 ownedRevision；100ms queued 去抖与 4500ms dismiss 定时器保留。旧卡定时器和旧 manager 任务不能关闭新卡。
- R3：subscriptionContext 是 `c.getApplicationContext()`，Observer/Receiver 都在其上登记；缺少应用 Context 时静态 ERROR，绝不退回 Service 登记。活动 context 是真实 CoreService，随每次 onCreate 更新并重新读取当前 b。同实例更换 b 也重新握手。owner/manager cutover 提升 epoch、取消旧排队刷新/重试、清理登记、关闭旧持卡。真实 onDestroy 用 Xposed before hook；只清理仍匹配活动 service 与 manager 身份的 owner，连接 epoch 的变化不拒绝合法生命周期清理。应用监听保留，owner 缺席时不做 manager 查询或主动扫描，下一次 onCreate 恢复握手。
- R4：Registration 是每次真实 register hook 入口生成的 binder 登记实例 token，记录 owner 和 epoch。入站登记 Runnable 校验 token、当前 manager/epoch，跨 UI revision 允许。unregister/death 清理只针对对应登记 token；后续同 binder 重登记不会被旧清理删除。callbacks、deaths、pending registrations 与 unlink 一并清理。callback 失败、死亡、owner 销毁也完整清理。
- 删除现网永远不可达的 manager watchManager 分支。恢复来源是上述真实 Service 生命周期和既有蓝牙事件；callback Binder 的 DeathRecipient 仅负责其登记资源，不当作 manager 整体死亡事件源。
- 每次相位/原因变化以 tmp→fsync→rename 原子写 penfix-bridge-state.json。保留 boot_id、pid、starttime、phase、reason、epoch，并增加 card revision、TTL 配置及最近请求的单调时间线。失败、过期、取笔、显示、owner 销毁均有状态记录。

## 请求 TTL 与观测

唯一默认来源是生产类的 `DEFAULT_REQUEST_TTL=5000`。可选应用 files-dir 文件 `penfix-bridge-config.properties` 的 `request_ttl_ms` 正整数值覆盖默认；每进程只读一次。示例文件 [/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/penfix-bridge-config.properties.example](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/penfix-bridge-config.properties.example) 仅供主代理审阅，不自动部署，不添加到 APK。

每个 PendingShow 捕获 revision、created、当时 TTL。依赖事件、重试、服务 cutover 不修改 created，不续租。JSON 的 request 字段记录 created、identity_ready、link_ready、battery_ready、screen_allowed、finished、displayed、expired、outcome；未达到的时刻为 -1。时钟为 SystemClock.elapsedRealtime，包含深睡；Handler 定时器可能在唤醒后交付，执行/显示入口仍按 elapsedRealtime 检查实际过期。时间线记录桥接观察到的边沿（保留去抖），不等同于内核 hall 的硬件中断时刻。

5000ms 仍是暂定业务参数，没有设备侧等待分布证据。设计要求有过期，尚未证明此数值合理。由设计/实机负责人根据 $T_{request}>t_*-t_d+\delta$ 及采集分布选值；当前测试只证明默认/配置期限与不续租行为。默认 5 秒和配置 9 秒的慢恢复/息屏路径均有离线检查。

## 原样保留的契约

| 契约 | 返工实现与离线证据 |
| --- | --- |
| SDK_INT==37、versionCode==17040000 | validateRom；三个静态错误反例不重试并写 ERROR |
| 原生 ROM APK SHA-256 | `9c3a563d8cd917505b86c32b0c11b3875d910f6a99a6f6c1a73a1f6327bfa1c8` 原常量与校验保留 |
| k0 与 Service 字段 b | `com.oplus.ipemanager.btadsorb.ble.k0`，每次 onCreate 从活动 CoreService 读取 b |
| MAC / NAME | `DC:EB:4D:06:AC:79` / `Lenovo Tab Pen Pro 2` 原常量及配对身份校验保留 |
| native 查询/显示契约 | getBatteryLevel/isConnected、B0(int)、L、x3.c.i(Context)/g(Context) 保留 |
| stock 显示 | 原 1800ms lastShow 窗口、`h.args[0]=percent`；原补测检查 1799/1800 边界与数字覆盖 |
| uid 门 | PROBE/SHOW 只接受 0 / 2000 / 自身 uid；四个 uid 补测 |
| primed | 首次进程快照只 priming，启动已经吸附不自动弹卡；之后真实边沿可 latch |
| 既有 enable 文件 | penfix-native-state.enable 仍只作为是否启用的输入开关 |
| 既有 txt 文件 | penfix-native-state.txt 保留 elapsedRealtime+日志的追加写入；大文件归档保留历史而不删除 |
| 既有 pid 文件 | penfix-native-state.pid 仍覆盖写当前 pid 加换行 |
| READY 日志 | 保留 `mode=native_state no_gatt_client=true`；没有新建 GATT 客户端 |
| 现网其他功能 | 原 classes.dex、资源、历史 META-INF 条目及其他 entry payload 字节完全一致；仅新 dex 与一行入口变更 |

## 实际测试结果

真旧类直接复制自真实 NativeBridge.java；测试副本仅替换 ROM 指纹/proc 平台读取、观察接点及性质套件的去抖时钟。真实代码负责所有状态、hook、登记、显示决策和实际 JSON 写入。完整差异见 evidence/test-seams-before.diff、test-seams-after.diff。生产 APK 编译的是 canonical src，不是测试副本。

修正后的独立 harness 的 src/tests/run.sh/verify_evidence.py/README.md 与上级原件逐字节一致。仅复制目录中的厂商 fixture/stubs 增加协作式 hook 与平台 API。NativeAdapter 和继承的旧类适配器声明 RESOURCE_REGISTRATION；captureAsyncTask 捕获真实 register Runnable，交付时不改 nativeLink；registeredCallbackCount 反射真实 callbacks.size。P4 证明真实资源任务职责，不宣称已覆盖厂商所有蓝牙状态入站回调。

| 性质 | 真旧类 通过/失败 | 返工类 通过/失败 |
| --- | --- | --- |
| P1 先订阅后解析 | 0 / 4 | 4 / 0 |
| P2 有限恢复与幂等 | 1 / 10 | 11 / 0 |
| P3 请求 latch/撤销/120 排列 | 5 / 8 | 13 / 0 |
| P4 按资源任务职责拒绝旧代次 | 2 / 3 | 5 / 0 |
| P5 成功失败结构化状态 | 1 / 4 | 5 / 0 |
| P6 平台/进程隔离 | 3 / 0 | 3 / 0 |
| 合计 | 16 / 29，122 断言，0 runtime error | 45 / 0，1424 断言，0 runtime error |

- 修订参考实现：45 用例 / 1378 断言全绿；缺陷变体 26 条预期失败；12 个负控制各检出指定 AssertionError，0 runtime error。完整真实输出包含在 before/after 运行证据，未放宽独立断言。
- 主代理原 7 项：真旧类 5 通过、2 失败（服务切换）；第一版 0 通过、7 失败（原失败记录保留）；返工 7/7 通过。
- 主代理新增 7 项 RevisionAcceptance：返工 7/7 通过，覆盖真实 card revision 注销/死亡、同 binder 重登记、old owner 的登记/清理、4 次 cutover 监听幂等、TX 后息屏 hide。测试源码逐字节复制，未修改主代理断言。
- 原补测：17 项 / 50 条检查通过，保留真实 100ms、1800ms、4500ms 边界、uid 门、静态 ERROR、有限重试、未知电量、旧卡 timer、stock latch 与日志保留检查。
- 新返工补测：15 项 / 49 条检查通过，覆盖应用监听 Context、active/stale onDestroy、销毁后 latch、token 交付取消、同 binder 旧死亡、unlink 数量、跨连接 epoch 清理、失败 notify、旧刷新/显示/重试/定时器、TX 不续租及默认/可配置单调时间线。
- 所有设备脚本只生成；本机 bash -n 通过。没有执行任何设备脚本。真实 Android Binder 线程竞争、厂商 UI 与设备电量/唤醒时序尚未验收。

运行与检查（全部写入本目录）：

```bash
bash /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/run-tests.sh
bash /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/build.sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/check_reproducibility.py
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/verify_delivery.py
```

主代理已独立执行 reviewer/run-revision-acceptance.sh nativebridge_revision：原7项与新增7项全部通过。其真实输出只读复制在 evidence/main-independent，并保留来源与哈希。本代理只在自己目录执行逐字节复制的测试，未运行会写 reviewer 的脚本。

## 构建与产物

工作源码：[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/src/local/penfix/compat/NativeBridgeV2.java](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/src/local/penfix/compat/NativeBridgeV2.java)。
真实原件副本：[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/original/local/penfix/compat/NativeBridge.java](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/original/local/penfix/compat/NativeBridge.java)。
构建脚本：[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/build.py](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/build.py) / [/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/build.sh](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/build.sh)。
接入生成：[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/prepare_harness.py](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/prepare_harness.py)；适配目录：`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/harness-adapter/`。
部署与回滚：[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/deploy.sh](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/deploy.sh) / [/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/rollback.sh](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/rollback.sh)；均只写不执行。备份使用独立 penfix-nativebridge-revision-backup 名称，保留既有恢复设施。

真实基准 APK sha256 为 `479b8cab2a3d0b3b3a960034c4b1a533e512c5364ec2af2b2b260c1895d02105`。仅编译 NativeBridgeV2*，d8 35 实际 class_defs 检查通过。原 classes.dex 原字节保留，新增 classes2.dex，xposed_init 原顺序/换行保留且只换一行。ZIP 比对按解压后的 entry payload 字节；重打包、对齐与 signing block 会改变整包字节。

| 产物 | SHA-256 |
| --- | --- |
| src/local/penfix/compat/NativeBridgeV2.java | `43cfa8a3329c37e900748f4b1d2409fb903db764416566cd4dda7cd597e2e6bd` |
| out/local.penfix.compat-v2.apk | `ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29` |
| out/classes2.dex | `b8bd9c42b689b566161581f5d8a0868afea19534160995beff2f89eedbffa765` |
| out/service-v2.sh | `53296adaeb1b725a9ef7265bf99db1b6ad56b0016cf1010a098d2e251fa3c455` |

最终源码文件时间为北京时间 2026-11-17 10:02:24；最终完整测试日志完成于 10:02:34；第二次最终 APK/dex 生成时间为 10:03:09，两次构建核对完成于 10:03:10。时间来源是实际文件 mtime，未记录的构建开始时刻不作推断，详见 evidence/build-times.json。同 canonical 源码、工具链、基准与保留的第一版新密钥下，最终连续两次构建全部 7 个 out 文件哈希相同。apksigner 35 在 SDK28 起和精确 SDK37 均验签通过，zipalign -c -v 4 通过，有效 signer 1 位，仅 v2。第一版证书保留：`511b38cc968391781d572cacf9ce81cc2bac28e24eef19d96dee08febf34eab4`。密钥目录0700、文件0600；没有打印口令/私钥。历史 v1 META-INF 内容虽原样保留，已不是有效 v1 签名。

原签名与此证书不同，首次替换现网版本仍必须 pm uninstall local.penfix.compat 再安装，之后恢复模块与 scope。卸载会影响注册/设置，由主代理按脚本审阅并实机确认。service-v2.sh 仅把 APK 期望哈希固定为本次产物并加产物校验；控制器循环与 controller.dex 完全未改。manifest.env 同步新 APK / service 哈希，回滚验证基线并保留备份。

## Diff、证据与未验证风险

与真实原件的统一 diff：[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/evidence/source.diff](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/evidence/source.diff)；与第一版的返工 diff：[/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/evidence/revision.diff](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/evidence/revision.diff)。摘要：改名并保留原契约；拆静态/动态启动；先监听、有限重试；有效吸附请求 latch；隔离 card/epoch/Registration token；切换活动 Service，应用 Context 保留监听；hook 已核实 final onDestroy；移除不可达 manager Binder 分支；结构化状态与唯一 TTL 配置/时间线。

前/后测真实输出：evidence/before-run.txt、after-run.txt、full-tests-run.txt；原7项 before/after：review-before.txt、review-after.txt；新增7项：acceptance-after.txt；补测：supplemental-output.txt、revision-extra.txt。性质汇总 property-results.json；独立输入一致性 input-and-oracle-verification.json；APK 逐条目 apk-entry-verification.json；实际 dex class_defs dex-class-definitions.json；签名 signature-verification.txt、signature-sdk37-verification.txt；对齐 alignment-verification.txt；复现 reproducibility.json 与实际两次命令输出；build_manifest.json 和 SHA256SUMS.txt 为产物清单；delivery_manifest.json 和 DELIVERY_SHA256SUMS.txt 为来源、脚本及证据清单。

最需要人工复核：真实 B0→g 的调用时序与 Context（目前 fixture 同步调用，static g 的 owner 作用域不能代表已核实的厂商异步实现）；stock/bridge 卡片切换与实际 hide；5000ms TTL 是否能覆盖真实连接、电量、息屏等待。另需设备负责人验证 final Service 生命周期、广播送达、Binder 多线程及同 binder 重登记、真正电量100/TX0、蓝牙开关、重启、持续取吸笔，以及卸载重装后 scope/启动。该交付是第一层离线实现，控制器/事件通道/续航未改造或验收，所有既有恢复设施保留。
