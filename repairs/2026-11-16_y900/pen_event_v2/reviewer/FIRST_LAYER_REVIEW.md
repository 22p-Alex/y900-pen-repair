# 第一层交付审阅：暂不通过

审阅日期：2026-11-17。范围：Sol 已交付的 NativeBridgeV2、离线测试、APK 构建及部署/回滚脚本；主代理只审阅，未修改生产实现、未部署、未操作平板。

## 1. 结论与依据

保留三层路线：先修原生弹窗桥接，再提高事件通道可靠性，最后取消控制器固定 tick。第一层的“先订阅、再解析身份、保存吸附请求、有限重试”方向成立，但**当前 APK 不通过审阅**。新增 7 项真实类补测全部失败，归为四类问题；其中五项在旧实现通过，属于此次新增回归，另外两项为未修复的服务重建缺陷。

本次结论对应这些固定输入：

| 输入 | SHA-256 |
| --- | --- |
| NativeBridgeV2.java | `4ca30b476dafb219cccc255ea6d9f04513e89869e7378a933e58c7e14b42893f` |
| 待审 APK | `d4f8f0f908c42765fb5ba8bbd3b4ccaf5369206526cd57abe08b2bf8b01efdcb` |
| 新增 classes2.dex | `680250863516758793f57d88aaffc71da7803312620fbaf160d88617eee2558e` |
| 基准 APK | `479b8cab2a3d0b3b3a960034c4b1a533e512c5364ec2af2b2b260c1895d02105` |

依据优先级：DESIGN.md 的业务条件、原件行为、真实生产类控制逻辑、可复现测试。测试模型选用的条件和数值不能自动升格为业务要求。

## 2. 已亲自核验通过的部分

- 复跑 `nativebridge/run-tests.sh`：旧类 14 通过、31 失败、0 错误；新类 45 用例、1345 断言全通过；17 项补测、50 条检查全通过。这确认了已覆盖的启动竞态修复，未覆盖场景仍需单独判断。
- 独立逐条目比对 APK：基准共 7 个 ZIP 条目，其中 6 个内容字节完全相同；仅修改 `assets/xposed_init` 中 NativeBridge 那一个类名，仅新增 `classes2.dex`。原 classes.dex、资源及历史 META-INF 条目未变。
- 独立执行 apksigner 35 验签：SDK 28 起的校验通过，有效签名为一位新 v2 signer。原 v1 条目虽保留，已不是有效 v1 签名。新证书 SHA-256 为 `511b38cc968391781d572cacf9ce81cc2bac28e24eef19d96dee08febf34eab4`。
- 亲自连续两次构建：所有 out 产物哈希相同，前提为源码、基准 APK、工具链及新签名密钥不变。zipalign 检查通过。
- 阅读生产源码确认：SDK 37、versionCode 17040000、原生 APK 指纹常量、MAC/NAME、`k0.b`、`B0/L/x3.c.i/g`、原厂 show 的 1800ms 窗口与 `h.args[0]=percent`、PROBE/SHOW uid 门、primed、READY 的 `no_gatt_client=true` 与三个原文件名保留。未新增 GATT 客户端。
- 部署、回滚及审阅测试脚本 `bash -n` 通过；没有执行设备端脚本。controller.dex 未改，本次不能据此宣称控制器已完全事件驱动或已改善续航。

## 3. 必须返工的四类问题

### R1 / P1：TX=1 被错误升级为弹窗前提

位置：`nativebridge/src/local/penfix/compat/NativeBridgeV2.java:318`。

DESIGN §5.3 的条件是：

$$\mathrm{Show}=D\land A\land C\land R\land U.$$

结合 §5.3“电量未知时不得伪造数值”，显示数字电量卡时还应要求已知有效电量 $B$。但 TX 是充电状态，不能代替吸附、连接或身份；原 showNative 也没有 TX 条件。

实现增加 `charging!=1` 拦截。补测设置已配对、已连接、READY、亮屏、已知电量 100、新吸附请求，唯一特殊条件是 TX=0：旧实现显示一次，新实现零次。该测试是合法输入组合，不宣称本次已在硬件上复现“满电关闭 TX”。若硬件出现该组合，当前代码必然漏弹。

**修正要求**：按 $D\land A\land C\land R\land U\land B$ 判断。TX 继续作为充电显示数据和可触发重新求值的事件，不作为显示许可。

测试台也有责任：`harness/tests/harness/tests/PropertiesSuite.java` 的 `P3.late_tx` 与 `all_120_dependency_orderings` 强制等待 TX，和设计文本冲突。必须先修正这个业务断言，再同步实现；保留每种事件顺序的“依赖满足即只显示一次”断言，不能仅删除失败测试。TX 到达前后都要覆盖，并检查其变化不会造成重复显示。

### R2 / P1：TX 改变卡片 revision，破坏既有关闭所有权

位置：`NativeBridgeV2.java:284`、`:285`、`:325`、`:328`。

新代码在 dock **或 TX** 变化时增加全局 revision，而持卡 `ownedRevision` 不变。若卡片显示后的状态是 $q=\mathrm{ownedRevision}=r$，一次 TX 变化得到：

$$r'=r+1,\qquad q'=q=r,\qquad q'\ne r'.$$

关闭定时器和 `dismissOwned()` 都要求 $q=r$，所以它们不再调用原生 hide。补测得到 `revision=3, ownedRevision=2`：等待超过 4500ms 后 hide 次数为 0；此后取笔也没有调用 hide。两项在旧类均通过。

**修正要求**：为每种标识限定职责。卡片 revision 表示显示实例/所有权；连接 epoch 表示连接或管理器实例。充电数据更新不应使正在持有的卡片失去关闭所有权。继续复用 `ownedRevision` 和既有 dismiss 定时器，避免增加另一个 shown 标志。若还有数据版本需求，应另行说明其用途，不能让它替代卡片身份。

验收必须同时覆盖：TX 切换后的 4500ms 自动关闭、取笔关闭、息屏关闭、旧卡定时器不能关闭新卡、重复事件不能重复显示。当前补测证明的是模块未发出 hide 调用；厂商 UI 是否还有自己的关闭路径尚未上机，不将它夸大为实机永久卡屏。

### R3 / P1：CoreService 重建事件无法切换到新管理器

位置：`NativeBridgeV2.java:86`、`:166`、`:198`。

`context=c` 只在 main 尚未创建时赋值；后续新 CoreService 的 onCreate 不替换 context。动态解析始终从旧 context 的字段 b 取 manager。并且 verified=true 时跳过重入解析。

两项补测：

1. 创建新的 CoreService 实例，执行真实 onCreate hook，再发送 NAME_CHANGED：仍引用旧实例的 context/manager。
2. 同一服务字段 b 换成新 k0，再执行重入 onCreate：verified=true 导致跳过新 manager。

旧类也失败，说明这是尚未修复的既有缺陷；不能将当前“开机竞态已修”扩大为“原生生命周期重建已覆盖”。第一项对应服务在同一进程中销毁后重建；第二项用于检查重入幂等性，不宣称 Android 会自动在同一实例反复调用 onCreate。

**修正要求**：进程级的静态 hook/监听与服务实例级 owner 分开管理。新服务的 onCreate 本身就是恢复事件，应在单写线程上更新活动 owner/context、使旧 owner 失效、提升 epoch，并重新快照当前 b；静态监听保持幂等。验证 READY、缓存、callback owner 与实际显示使用的新 manager 一致，旧 owner 的任务不得修改新状态。

`watchManager()` 仅在 k0 真正实现 IInterface/IBinder 时才安装 DeathRecipient，普通 k0 会直接返回。当前死亡回调只降级并清理，没有主动重新解析。这部分还需要厂商对象契约证据或实机验证，不能把条件分支存在当作“实际 binder 死亡恢复已验收”。

### R4 / P2：用卡片 revision 判断资源清理，会留下已注销/死亡 callback

位置：`NativeBridgeV2.java:369`、`:379`，注册任务另见 `:361`–`:363`。

注销任务与 DeathRecipient 都要求其捕获的 epoch/revision 等于当前值；卡片或 TX 事件一旦改变 revision，合法资源清理就被拒绝。

补测通过真实注册 hook 登记一个 callback。然后分别：（a）扣留真实注销 Runnable，改变 TX/revision，再交付；（b）改变 TX/revision 后让 binder 实际死亡。两种情况都保留 `callbacks=1, deaths=1`，旧类则均清空。残留可能继续接收通知或占用登记额度，不能靠未来另一事件偶然清扫才能恢复。

**修正要求**：区分“拒绝旧状态更新”和“清理旧资源”。前者要防止回退新连接/新卡；后者要识别当前 binder 的登记实例，避免删到后来重新登记的同一 binder。可复用 deaths 表里保存的 DeathRecipient 对象身份作为登记 token，而非卡片 revision。清理应同时完成 callbacks、deaths 与 unlink；不能只删集合元素。

验收还应覆盖：注销/死亡清理跨卡片 revision、跨 owner 重建、同一 binder 注销后重新注册、旧 cleanup 不删新登记。**不能粗暴去掉全部代次保护**。

P4 目前接入的是厂商注册 hook 排出的 Runnable，不是一个经确认的厂商链路状态入站回调；适配器在运行它之前改测试端 nativeLink。它能证明这段排队任务被拒绝，不能证明全部实际蓝牙迟到回调均安全。相应测试应按任务职责拆开，避免为了绿灯把资源登记/清理也当成旧状态写入拒绝。

## 4. 5000ms 请求有效期：数值尚无业务或实测依据

设计允许请求过期，因此“有 TTL”成立；但 DESIGN 没有给出 5000ms。该数值来自参考模型，当前测试只证明实现遵守所选数值，不能证明其适合硬件。

显示时刻取决于各依赖在吸附请求之后何时可用。设各依赖第一次同时满足时刻为 $t_*$，请求产生时刻为 $t_d$，调度延迟为 $\delta$，避免过早撤销至少需要：

$$T_{\mathrm{request}}>t_*-t_d+\delta.$$

这不是给真实 BLE 延迟设定了已知上界。当前重试间隔本身累加为 $250+500+1000+2000=3750$ms，再加 100ms 去抖，已占掉 5 秒预算的大部分；连接、电量与亮屏的等待尚无实测上界。预算之间是否并行也需按实际时间线核对。

**修正要求**：为 TTL 指定业务策略与唯一配置来源，采集 created、identity_ready、link_ready、battery_ready、screen_allowed、displayed/expired 的单调时间线，检查实际分布；覆盖慢恢复和较长息屏后亮屏。不得随意把 5 秒换成另一个看似安全的数字，也不得为每次依赖事件重设 created 而无限续租。该项是未定参数，区别于上面四类已复现代码问题。

## 5. 审阅补测与可复现命令

源码：`reviewer/ReviewRegressions.java`。主代理只新增审阅测试与文档，生产源码未动。

```bash
bash repairs/2026-11-16_y900/pen_event_v2/nativebridge/run-tests.sh
bash repairs/2026-11-16_y900/pen_event_v2/reviewer/run-review-tests.sh before
bash repairs/2026-11-16_y900/pen_event_v2/reviewer/run-review-tests.sh after
```

后两条当前分别退出 1，表示期望性质确实失败，**不是运行错误**。输出为 `regressions-before.txt` 与 `regressions-after.txt`。脚本复用并逐字节核验 Sol 已编译的真实类测试接入，将运行副本放进 reviewer/.build；生产 decision 路径不变，保留真实 100ms 去抖。SHA、/proc 与 Android/Xposed fixture 仍使用 Sol 已披露的平台接点。因此这些是离线代码路径证据，不是设备或厂商 UI 行为的证明。

| 补测 | 旧 NativeBridge | 新 NativeBridgeV2 |
| --- | --- | --- |
| 满电、TX=0 允许显示 | 通过 | 失败 |
| TX 变化后自动关闭 | 通过 | 失败 |
| TX 变化后取笔关闭 | 通过 | 失败 |
| 新服务实例切换 owner | 失败 | 失败 |
| onCreate 重入发现新 manager | 失败 | 失败 |
| 跨 revision 的注销清理 | 通过 | 失败 |
| 跨 revision 的死亡清理 | 通过 | 失败 |

## 6. 给 Sol 的交付要求

1. 先对齐测试和业务谓词，去掉 TX 许可门；同步修正错误的 TX 等待断言。
2. 限定连接 epoch、卡片 revision、callback 登记身份各自职责，修复持卡关闭及资源清理。保留既有 ownedRevision/dismiss 骨架。
3. 把服务 owner 重建事件纳入握手，补齐新旧 manager 的切换与旧任务拒绝验证。
4. 将上述 7 项补测及必要的登记重用/旧任务反例纳入交付，保留改造前失败证据。基于修正后的业务 oracle 复跑 P1–P6，不把原“45 全绿”当作现版通过依据。
5. 重新构建并生成新哈希、逐条目证据、签名/对齐证据与可复现清单；必须保留其他现网功能。
6. 离线通过后再做设备验收：重启、先吸附后身份就绪、满电/TX=0、蓝牙开关、息屏亮屏、服务重建、持续取吸笔。零 TERM 补救，连接/振动/弹窗都正常；观察 UI 关闭与后台异常。通过之前不退役现有恢复设施。

第二、三层仍需通道重建/溢出对账、hall 唤醒与服务存活事件证据。原生桥接修复与控制器去轮询应分层验收，不能为赶“完全事件驱动”而提前移除未被可靠事件覆盖的等待路径。本轮未派发或实施返工，以上文本可直接交给 Sol。
