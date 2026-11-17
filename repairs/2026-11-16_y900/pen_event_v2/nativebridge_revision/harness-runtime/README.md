# 离线 PenNativeState JVM 回归测试台

> 2026-11-17 返工修订：TX 是充电显示数据，不是弹窗许可条件；保留 120 种事件排列，四项实际依赖齐备时立即显示，TX 后到不得重复弹。新增 REQUIRE_TX_FOR_SHOW 定向负控制。P4 通过 `BridgeAdapter.AsyncTaskKind` 明确区分 LINK_STATE 和 RESOURCE_REGISTRATION：状态任务拒绝旧代次/卡片版本，登记任务同 owner/epoch 下跨卡片 revision 仍有效；旧 epoch 登记不可复活。资源适配器必须观察真实登记数量，捕获实际排队任务，不得在交付时改写 nativeLink。下文的历史计数与接入说明属于首版，新的实际计数以本次 evidence 输出为准。

本目录只验证给定的 P1–P6 性质。`ReferenceBridge` 和 `CurrentDefectsBridge` **均为 reference-only，不是实际 `local.penfix.compat.NativeBridge`，不部署、不重建 DEX**。真实源码尚未接入；外置参考适配器的通过记录只证明接线可用。

## 一条命令运行

```bash
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/harness/run.sh
```

只需要本机 `/usr/bin/javac`、`/usr/bin/java`（Corretto 11）和 Python 3。没有下载、网络请求、设备连接、真实 sleep 或定时轮询。优先编译自写 Android/Xposed 桩，默认不加载 `android.jar` 或 `api-82.jar`。

脚本依次编译、跑参考实现、跑当前缺陷变体、跑 11 个定向破坏变体，并核对结果。成功退出码为 0：参考实现全绿，同时每个破坏变体必须产生指定的 **AssertionError**。编译或运行时错误不能充当“预期失败”；异常错误退出码为 2。单独执行 Java 套件时，有断言失败退出 1。

所有生成文件都在本目录的 `.build/` 和 `evidence/`。每次运行只清理这里的 `.build/` 与 `evidence/traces/`，不会写同级目录。适配源码可以从其他目录只读编译，class 输出仍在本目录。

## 已运行结果和证据

最终默认参考套件：**45 个用例、1379 条实际检查、0 失败、0 异常错误**。其中 P3 覆盖五个事件的全部 $5!=120$ 种顺序；这 120 个场景计为一个参数化用例。

当前缺陷变体：**27 个预期断言失败**，失败性质恰好是 **P1/P2/P3/P5**；P4 和 P6 保留。另有 11 个定向破坏变体，六条性质都有自己的失败证据。

- `evidence/reference-output.txt` / `reference-summary.json`：完整绿色输出、断言数。
- `evidence/current-defects-output.txt` / `current-defects-summary.json`：完整红色用例清单及原因。
- `evidence/mutation-*-output.txt` / `mutation-*-summary.json`：各定向破坏变体。
- `evidence/verification-output.txt`：核对“指定用例确实失败、没有运行时错误”。
- `evidence/run-output.txt`：实际默认一键命令的合并输出。
- `evidence/integration-run-output.txt` / `external-adapter-output.txt`：使用 `harness.example.ExternalReferenceAdapter` 的接线验证，**不是实际 NativeBridge 的验证结果**。
- `evidence/traces/`：注册、身份读取、广播、虚拟时间、相位、实际写入、弹卡的有序轨迹。每个用例至少保存首个场景；失败时保留已运行的全部场景。
- `evidence/jdk-version.txt` / `compile-output.txt`：实际工具版本及编译输出。

## 目录与可信度边界

| 路径 | 作用 |
|---|---|
| `stubs/android/` | Context、ContextWrapper、Service、ContentResolver、Settings.Global、Intent/Filter/Receiver、ContentObserver、Handler/Looper、SystemClock、PowerManager、蓝牙、Log、Process 等 |
| `stubs/de/robv/android/xposed/` | hook 注册、反射 helper、before/after、replacement、unhook、load-package 桩 |
| `src/harness/runtime/` | 虚拟时钟、事件序列、独立观察记录、JSON 解析、生产静态字段隔离 |
| `src/harness/api/` | 契约常量、BridgeAdapter、只读 Snapshot |
| `src/harness/reference/` | reference-only 模型、当前缺陷变体及 11 个可选定向破坏模式 |
| `fixtures/` | 协作式 CoreService/native callback/UI spy，绝无真实蓝牙客户端 |
| `tests/harness/tests/PropertiesSuite.java` | 与桥接决策代码分离的性质断言 |
| `example-adapters/` | 可运行的外置参考适配器、待真实源码到位后填写的接入模板 |
| `run.sh` / `verify_evidence.py` | 一键执行、核对负控制结果 |

观察与决策分开：Android 桩记录真正发生的订阅和身份读取；native UI spy 记录实际触达的弹卡方法；状态写入记录捕获已经关闭/提交的实际文件字节。P5 相位观察发生在相位真实赋值之后、写文件之前，因此删除写文件代码会直接产生缺失记录，而不是失去整个观察信号。

**JVM Xposed 桩没有字节码改写能力。** `CoreService.onCreate`、`NativeCallbacks.onLinkState`、`HookTarget.call` 是显式调用 `XposedBridge.dispatch` 的协作式假方法，能真实执行注册的 before/after/unhook。任意实际 Java 方法不会因为调用 `hookMethod` 自动被拦截。真实原生厂商入口须提供同签名的协作式 fixture；真实私有相位方法的观察须用已有测试接点，或仅在本目录内的源码测试副本中加入纯观察接点。不要把只注册了 hook 却未执行回调算成覆盖。

## 与设备契约一致的常量

| 项目 | 值 |
|---|---|
| 目标设备 | Lenovo Y900 / TB522FU；Build.VERSION.SDK_INT 桩为 37 |
| 笔 | `Lenovo Tab Pen Pro 2` / `DC:EB:4D:06:AC:79` |
| Global 连接 | `lenovo_pen_link_connected` |
| Global 发射开关 | `lenovo_pen_tx_enabled` |
| Global 物理吸附 | `lenovo_pen_physical_docked` |
| 日志 tag | `PenNativeState` |
| READY 内容 | `mode=native_state no_gatt_client=true` |
| 既有文件名 | `penfix-native-state.enable`、`penfix-native-state.txt`、`penfix-native-state.pid` |
| 新结构化状态文件 | 参考实现用 `penfix-bridge-state.json`；实际实现可另取新名，必须不占用以上三名 |

JSON 必须包含 `boot_id`、`pid`、`starttime`、`phase`、`reason`、`epoch`。允许附加嵌套字段；pid/starttime/epoch 接受精确整数值或可精确解码的十进制字符串。必须对应运行时身份，epoch 不能回退。参考模型另外写 revision/pending，这两个不是 P5 的必需文件字段。

离线进程身份为 `boot_id=offline-boot-id-0001`、`Process.myPid()=4242`、`starttime=123456`。starttime 是进程身份的启动计数，**不等于** elapsedRealtime；这些值是测试 fixture，不声称来自本机或设备的 `/proc`。

参考相位名和 **5000 ms 的 TTL 只是模型选值，不是已核实的实际 NativeBridge 契约**。真实适配器应返回真实 TTL，读取实际字段，并观察实际写入。蓝牙 `connectGatt` 桩会抛 AssertionError，拒绝新增 GATT 客户端。

## 事件序列与虚拟时钟

```java
TestEnvironment env = new TestEnvironment("my-case");
env.setting(Contract.LINK, 1);  // 配置初始依赖，尚未提供笔名字/配对身份
BridgeAdapter bridge = new ReferenceBridge();
env.boot(bridge);              // 首次刷新只 priming
new Events.Sequence(env)
    .events(Events.dock(1))
    .expect(e -> { if (!e.snapshot().pending) throw new AssertionError("lost request"); })
    .events(Events.identityReady())
    .expect(e -> { if (e.showCount != 1) throw new AssertionError("not exactly once"); });
```

`identityReady()` 先更新假设备 name/bond，再注入 NAME_CHANGED；也可以用 `identityAvailable()` 只更新身份，再分别注入 BOND_STATE_CHANGED、NAME_CHANGED、ACL_CONNECTED、STATE_CHANGED，独立证明四种事件均能恢复。

`Sequence.events()` 每个事件后只清空**当前虚拟时刻**到期的任务，不跳到下一截止时间。未来任务必须用 `advance(ms)` / `clock.advanceBy(ms)` 明确推进。相同截止时间按入队顺序执行；回调内 post 的零延迟任务排在已入队的同刻任务之后。支持 Handler 延迟、移除、token、Message。SystemClock 使用同一时钟，sleep/Looper.loop 被毒化为失败，禁止依赖真实线程时序。若实际源码调用 Java Thread/sleep/Executor 或 wall-clock deadline，须先把运行时接点接到确定性调度器，不能直接等待主机线程。

吸附请求性质可写成：

$$\mathrm{valid}(t)=\mathrm{pending}\land\mathrm{docked}\land(t<t_{expiry})\land\neg\mathrm{consumed}.$$

初次快照只设置 primed；后续 $0\to1$ 的吸附边沿才形成请求。取笔、到期、已显示分别撤销。依赖尚缺时保留一次请求，依赖齐全才消费。迟到回调只在

$$e_{captured}=e_{current}\ \land\ r_{captured}=r_{current}$$

时有效。以上公式是题给性质的测试表达，不是对尚未拿到的实际实现进行推断。

## 性质、用例与定向失败证明

| 性质 / 用例数 | 实际用例（套件中的名称） | 独立失败证明 |
|---|---|---|
| P1 / 4 | `subscriptions_before_identity_success`；`subscriptions_before_identity_failure_{remote,bond,name}` | `mutation-identity-first`：身份提前，4 红 |
| P2 / 11 | `identity_failure_keeps_listeners`；`retry_on_{bond,name,acl,adapter}`；`all_ten_actions_registered`；`success_no_duplicate_subscriptions_or_hooks`；`lookup_exception_recovers_{remote,bond,name}`；`ready_contract_and_no_gatt` | `mutation-missing-retries`：7 红；`mutation-duplicate-subscriptions`：1 红 |
| P3 / 13 | `dock_then_identity_latched_once`；`identity_then_dock_once`；`late_{link,tx,screen,adapter}`；`all_120_dependency_orderings`；`undock_revokes_request`；`expiry_revokes_request`；`dependency_at_exact_expiry_rejected`；`display_consumes_request_no_repeats`；`old_expiry_cannot_cancel_new_request`；`next_adsorption_is_new_request` | `mutation-drop-request`：8 红；`mutation-keep-on-undock`：1 红；`mutation-ignore-expiry`：2 红；`mutation-repeat-shown`：7 红 |
| P4 / 5 | `current_callback_actually_delivers`（非空接点证明）；`stale_epoch_cannot_show_or_mutate`；`stale_revision_same_epoch_rejected`；`stale_disconnect_cannot_roll_back`；`callback_after_display_cannot_roll_back` | `mutation-accept-stale`：4 红，当前回调正控制保持绿 |
| P5 / 5 | `each_boot_phase_has_structured_state`；`identity_failure_has_structured_state`；`request_cancel_show_phases_have_state`；`lookup_exception_failure_has_state`；`long_log_preserves_failure_evidence` | `mutation-failure-no-state`：2 红；`mutation-recreate-log`：1 红 |
| P6 / 3 | `fully_ready_startup_snapshot_no_popup`；`startup_dock_late_link_no_popup`；`post_priming_real_edge_still_shows` | `mutation-skip-priming`：3 红 |
| 运行时 / 4 | `virtual_clock_fifo_cancel_no_sleep`；`xposed_after_hook_and_unhook`；`state_json_parser_negative_controls`；`production_statics_are_isolated` | 内含取消、禁 sleep、反例 JSON、真实 hook 执行/unhook、独立静态字段检查 |

P5 逐次核对：每个实际相位迁移必须在**下一次相位迁移之前**产生与 phase/reason/epoch 对应的实际写入；仅最终 READY JSON 不够。日志测试种入 32 KiB 先前故障证据，允许安全归档到同日志名前缀的文件，但先前完整字节须仍在。

`verify_evidence.py` 对定向变体还要求指定的关键用例失败，避免另一条无关断言失败冒充验证成功。当前缺陷 27 条失败的机器可读完整列表在 `current-defects-summary.json`。

## 真实 NativeBridge 到位后的具体适配点

先复制/填写本目录的 `example-adapters/harness/example/RealNativeBridgeAdapter.java`。它默认在未填写时显式失败，不会把参考实现作为实际实现偷偷跑绿。

1. **加载、启动、静态隔离**：模板以 child-first loader 隔离 `local.penfix.compat.*`，Android/Xposed/fixture 仍共享。每个用例创建新适配器，所以真实静态字段不跨用例残留。已知 `boot(Context)` 可反射调用；若实际 hook 安装在独立入口，应改为调用该实际入口一次，再驱动协作式 `CoreService.onCreate` 的 after 回调。重复 boot 用例必须复用同一个实际类实例/loader，不能每次 boot 都重置。
2. **Context 和进程身份/文件接点**：传入 `env.context`，用其 getFilesDir/openFileOutput。若真实实现直接读 `/proc` 或写 `/data` 绝对路径，在本目录的源码测试副本或已有依赖注入接点中，把平台 I/O 映射为 `env.bootId`、`env.processStarttime` 和 fixture 目录；保留实际业务逻辑、状态字段与字节。不要写原源码/同级 nativebridge 目录。Android ContentObserver/BroadcastReceiver/Bluetooth 对象沿用本套桩，无需另外实现监听计数。
3. **只读 Snapshot**：读取真实 phase、epoch、revision、linked、pending request、identityReady、primed 字段；将表示方式转为 `Snapshot`。P4 比较回调前后整个快照；不能把已显示计数反推为 pending 或伪造状态。
4. **捕获实际异步回调**：`captureLinkCallback(boolean)` 要在调用时捕获实际 native fixture 保存的生产回调对象/实际排队 Runnable 及其已绑定的代次、revision，返回可以延迟交付的 Runnable。交付时不能重新绑定最新代次；不能直接调用 reference 的逻辑。P4 当前回调正控制确保接点确实能改变真实状态。
5. **弹卡 spy 和 native hook 目标**：按源码提供的实际方法名/签名补同名 fixture，方法内用 `XposedBridge.dispatch` 调度实际安装的 hook。只有实际触达成功显示入口后才调用 `env.note("SHOW")`；不要仅在收到 SHOW 广播、产生 pending 或计划调用时计数。参考的 `harness.fixtures.NativeCard`/`NativeCallbacks` 不宣称是实际厂商签名。
6. **独立相位/写入观察**：实际相位字段赋值之后、文件写入之前调用 `env.observeTransition(actualPhase, actualReason, actualEpoch)`。若实际文件 writer 走 `Context.openFileOutput`，close 后已经自动捕获；若它走 FileOutputStream/Files/原子 rename，实际提交后调用 `env.recordStateWrite(actualFile, actualBytesReadFromDisk)`。同一次写入只记录一次。观察迁移和观察写入须保持独立；不能在 writer 中才“观察”迁移，更不能由适配器合成 JSON。
7. **TTL / 状态文件名 / 清理**：返回真实 `requestTtlMillis()`、真实新状态文件名。close 时回收实际 hook 和测试任务；类隔离与 fixture reset 负责下一用例环境。TTL 的边界用例使用实际 TTL，不强制 5000 ms。

接入命令（将路径替换为实际源码与已填写适配器）：

```bash
./run.sh \
  --sources /absolute/path/to/real/NativeBridge.java \
  --sources /absolute/path/to/real/needed/helper-sources \
  --sources "$PWD/example-adapters/harness/example/RealNativeBridgeAdapter.java" \
  --adapter harness.example.RealNativeBridgeAdapter
```

`--sources` 可重复，接受 Java 文件或目录；只选择需要的真实源码，避免整个 Android 工程生成源/同名桩重复编译。确有纯 Java 依赖时可加 `--classpath /absolute/path/dependency.jar`，默认仍以本套桩优先。未知 Android/vendor API 应在本目录新增最小桩，而不是用 Android stub.jar 的 throwing 方法运行测试。

实际适配器套件输出到 `evidence/external-adapter-output.txt` / `external-adapter-summary.json`，头部必须显示实际适配器类名。一键脚本仍先验证参考/负控制，再运行所选适配器。

已实际跑通的接线自检：

```bash
./run.sh --sources example-adapters --adapter harness.example.ExternalReferenceAdapter
```

这会编译接入模板并使用外置**参考**适配器跑全部用例，证明 Java 源码、工厂、loader、CLI、输出接线正确；没有加载或验证真实 `local.penfix.compat.NativeBridge`。

## 输入来源

- 缺陷、P1–P6 和常量来源：本次任务提供的逐条 DEX 核实结果；本测试台没有另外反汇编，也没有得到真实 Java 源码。
- 只读测试风格参考：`repairs/2026-11-14_y900/pen_boot_recovery/events/test/penfix/boot/EventGateTest.java`。
- 只读桩参考：`repairs/2026-11-16_y900/lhdc_audio_fix/codec_probe/tests/android/os/Looper.java`。
- 虚拟时钟 FIFO、5000 ms TTL、reference 相位名和进程身份是本测试台的显式模型选择；正确性由参考正控制和独立负控制的实际输出验证，不把它们当作设备源码事实。
