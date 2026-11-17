# Y900 手写笔桥接：事件驱动改造设计说明

版本：评审定稿 v1（2026-11-16）
适用：Lenovo Y900 / TB522FU，移植 ColorOS 17（OPD2511，SDK 37，sun 平台），Lenovo Tab Pen Pro 2（`DC:EB:4D:06:AC:79`）
状态：三层设计已写成文本。2026-11-17 第一层返工通过独立14项回归、45项性质测试与签名/条目核验，已安装并完成服务正常启动后的物理验收：连接、电量弹窗、振动及自动关闭正常。一次性 CoreService 开机入口已提交部署，但随后冷启动配对失败，第一层尚未完成冷启动验收；第二/三层尚未实施。最新配对时间线与待审问题见 reviewer/FABLE_REVIEW_HANDOFF.md；首版失败证据保留于 reviewer/FIRST_LAYER_REVIEW.md，桥接验收结论见 reviewer/REVISION_REVIEW.md。5秒请求TTL仍为暂定值，未证明硬件延迟上界。

本文件是唯一设计依据。子代理只在各自子目录内实现，不得改动本文件的结论。

---

## 0. 前置现状

### 0.1 源码

以下记录最初的源码排查状态。后来收到的 `pen-fix-src-20261116.zip` 已解压到 `inbox/pen-fix-src-20261116/Pad/`；NativeBridge 源码已核对可用，控制器源码仍落后于现网，详情见 SOURCE_VERIFICATION.md。

最初真实 Java 源码不在本工作区，用户提供的位置是另一台 Windows 机器 `10.211.234.52`：

- `C:\Users\22P\Documents\ChatGPT\Pad\pen-app-compat`
- `C:\Users\22P\Documents\ChatGPT\Pad\pen-controller`
- `C:\Users\22P\Documents\ChatGPT\Pad\pen-shared`

本机无法直连该机：22/445/3389/5985/8000 全部 `Operation timed out`（被丢弃，非拒绝），ICMP 与 traceroute 均不通。本机地址 `10.214.217.143/17`，与 `10.211.x` 不同网段。已配置的 `zhanlab` 隧道可用，但该机没有 Pad 目录。

用户已发来 `y900-pen-unified.zip`，落地在 `inbox/y900-pen-unified/`。**该包不是源码，且版本落后，不能作为改动基准**：

| 项目 | 收到的包 | 现网部署 |
| --- | --- | --- |
| 内容 | 15 个编译产物与脚本，无 `.java` | — |
| module.prop | `1.0.5-unified` / code 15 | `1.0.14-boot-argv` / code 38 |
| controller.dex | 75952 B，62 类，`START version=1.0.5` | 159036 B，137 类，`1.0.10-code34-ordered-factory-lifecycle` |
| controller.dex sha256 | `ea48e09a…` | `071801d4…` |
| adapter.apk sha256 | `76076229…` | `479b8cab…` |

包内控制器缺少现网正在运行的 `FactoryChargeState`、`FactoryCommonLifecycle` 等工厂生命周期类。以它为基准改会退化功能。

### 0.2 工具链（本地齐备，只读复用）

- `repairs/2026-11-13_y900/build_tools/sdk/platforms/android-28/android.jar`
- `repairs/2026-11-13_y900/build_tools/sdk/build-tools/30.0.3/lib/d8.jar`、`lib/apksigner.jar`
- 同目录 `aapt2`、`zipalign`
- `repairs/2026-11-13_y900/build_tools/reference/api-82.jar`（Xposed API 82）
- 参考构建脚本 `repairs/2026-11-13_y900/build_apk.py`、`build_compat_apk.py`
- JDK：Corretto 11（`/usr/bin/javac`）

d8 无独立可执行文件，调用方式：`java -cp lib/d8.jar com.android.tools.r8.D8`。

签名：现网 adapter 用别名 `COMPAT` 签名（`META-INF/COMPAT.RSA`），本地只有 `storageguard-testkey.p12`，无该私钥。用新密钥重签后首次部署必须 `pm uninstall` 再装，且模块 `service.sh` 中按 APK 哈希核对安装的期望值要同步更新。

### 0.3 设备连接

`adb devices` 为空。`ioreg -p IOUSB` 显示设备已枚举为 `OPPO / SUNP-QRD_SN:A3342A6F`，即线与设备都在，但未暴露 adb 接口——USB 调试未开启或 USB 用途停在仅充电。旧无线端点 `10.211.25.98:36659` 超时。已知有线序列号 `HA2Q67G1`。

---

## 1. 目标与非目标

**目标**

1. 修复当前故障：能写字、振动正常，但电量弹窗消失。
2. 必要的连接环节由事件推进，不靠固定间隔轮询。
3. 其余部分轻量预加载，不引入额外常驻开销。
4. 失效可自述、可恢复，不再依赖日志时间窗取证。

**非目标**

- 不承诺具体续航提升数字。
- 不改变笔端固件、触控固件、配对密钥。
- 不新增 GATT 客户端，保留 `no_gatt_client=true`。
- 不重写反馈映射、手势、抖音适配等与本次故障无关的功能。

---

## 2. 现状架构与数据流

```
内核 hall 驱动 (och1909)
   └─ uevent ─→ DockEventWatcher (netlink, Os.poll(-1))
                  └─→ ControllerDaemon 状态机
                        ├─ RomBluetooth.writeGlobal → Settings.Global
                        │     lenovo_pen_physical_docked / tx_enabled / link_connected
                        │     pencil_connect_state / ipe_* / settings_enable_oppo_pencil
                        │        └─ ContentObserver ─→ NativeBridge（原生 BLE 进程内）
                        │                                 └─→ 原生电量卡片
                        ├─ HidHostMonitor (IBluetoothHidHost) → HID 连接策略
                        ├─ PenFeedback → 单一反馈 GATT
                        └─ GestureDispatcher / InputReader ×2
```

关键事实：**`lenovo_pen_*` 这些键是本模块自己写入的**（`ControllerDaemon$1.write` → `RomBluetooth.writeGlobal`；`mirror()` 从 `/sys/bus/i2c/devices/11-0041/tx_status` 解析 `cps_wls_en:1` 后发布）。ROM 侧看到的笔状态是合成的，不是原厂服务产生的。

原生侧 `NativeBridge` 由 Vector 注入 `com.oplus.ipemanager:ble`，hook `com.oplus.ipemanager.btadsorb.CoreService.onCreate` 的 after 回调执行 `boot(Context)`。它读取 OEM 管理器 `com.oplus.ipemanager.btadsorb.ble.k0` 的字段 `b`，反射 `getBatteryLevel` / `isConnected`，并 hook `registerPencilPanelCallback`、`setIUIPageCbBinder`、`setISdkAidlCallback` 及对应 unset 三件套。

---

## 3. 根因（逐条核实）

证据：`diagnostics/2026-11-16_y900/module_redundancy/evidence/apks/local.penfix.compat.dex.json`

| 事实 | 证据位置 |
| --- | --- |
| 身份校验先于监听注册 | `boot()` code_unit 211–251 做 getRemoteDevice / getBondState / getName；ContentObserver 在 413–421，BroadcastReceiver 在 429–471 |
| 失败后无重试入口 | `NativeBridge$1.afterHookedMethod` 捕获后只调 `report()`；`report()` 仅 `log()` |
| 故障证据会被抹掉 | `log()` 先 `File.length()` 再 `delete()` 重建 |
| 吸附请求不保存 | `showNative()` 条件不满足即打 `SHOW_SKIPPED dock_or_screen_or_link` 后返回 |
| 首刷不弹卡是有意设计 | `refresh()` 读 `primed`（code_unit 16）并在 36 置位 |
| 缺身份就绪信号 | IntentFilter 仅 8 个 action，无 `BOND_STATE_CHANGED`、无 `NAME_CHANGED` |

**结论：弹窗丢失与控制器循环无关。** 输入与反馈通路不经过 NativeBridge，所以表现为"能写字、有振动、没弹窗"。把 250 ms 轮询改成事件驱动，一行也修不到它。

由此得到本设计的第一个判断：**要消除竞态本身，而不是检测竞态再杀进程重启。**

---

## 4. 设计总则

1. **事件驱动的定义**：阻塞在 `poll(..., -1)` 或队列上的循环是事件驱动的正规实现（Reactor）。要去掉的是"固定间隔醒来读状态"，不是循环本身。
2. **先订阅，再快照**：任何监听都必须先注册，再读取一次当前状态并握手。开机时笔已吸附、蓝牙已开、原生桥接已失败，这些都不是未来的边沿事件，只等事件会永远等不到。适配器 `STATE_CHANGED` 不是 sticky 广播，`registerReceiver` 的返回值救不了。
3. **单写者**：所有状态迁移在同一个线程串行处理。事件先更新状态，再判断动作。
4. **代次与 revision**：每个连接实例带代次，每张卡片带 revision。迟到回调必须被拒绝，不得让状态回退。
5. **一次性期限**：取消周期性健康扫描，但保留具体操作的一次性超时。完全禁止超时会让无回调的操作永久卡住。
6. **预加载有边界**：静态校验、注册监听、打开描述符、加载配置可以提前；身份判定、发起连接、弹卡不能提前。预加载不等于新建 GATT 客户端。
7. **失败必须自述**：每次相位迁移写结构化状态，失败路径同样写。日志会被轮转，状态不能只存在于日志里。

---

## 5. 状态模型

### 5.1 原生桥接相位

| 相位 | 含义 | 进入条件 | 退出触发 |
| --- | --- | --- | --- |
| `INSTALLING` | 静态段：hook、监听、状态文件 | 进程内首次 `CoreService.onCreate` | 静态段完成 |
| `WAIT_IDENTITY` | 已订阅，身份未就绪 | 身份解析失败 | BOND / NAME / ACL / 适配器 STATE 事件 |
| `RESOLVING` | 正在解析身份与管理器契约 | 上述事件到达 | 成功或失败 |
| `READY` | 契约成立，卡片通路可用 | 解析成功 | 依赖失效或进程死亡 |
| `DEGRADED` | 曾 READY，现依赖失效 | 蓝牙关闭 / ACL 断开 / 当前 Service owner 销毁 | 依赖恢复事件 |
| `ERROR` | 静态契约不符（ROM 版本、APK 哈希、类结构） | 静态校验失败 | 人工介入，不自动重试 |

`WAIT_IDENTITY` 与 `ERROR` 必须区分：前者可重试，后者重试无意义。当前实现把两者都变成一次抛异常，这是根因之一。

### 5.2 事件表

| 事件 | 来源 | 推进的环节 |
| --- | --- | --- |
| `HALL_EDGE` | 内核 uevent（`/devices/virtual/hall/och1909`） | 磁吸状态、弹窗请求 |
| `CHARGE_EDGE` | 充电 uevent / `tx_status` | 无线充 TX、笔在位身份 |
| `BOND_CHANGED` | `BluetoothDevice.ACTION_BOND_STATE_CHANGED` | 身份就绪重试 |
| `NAME_CHANGED` | `BluetoothDevice.ACTION_NAME_CHANGED` | 身份就绪重试 |
| `ACL_CONNECTED` / `ACL_DISCONNECTED` | 同名广播 | 连接推进 / 降级 |
| `ADAPTER_STATE` | `BluetoothAdapter.ACTION_STATE_CHANGED` | 全链路重置或重试 |
| `BATTERY_CHANGED` | `android.bluetooth.device.action.BATTERY_LEVEL_CHANGED` | 电量缓存与卡片 |
| `HID_STATE` | `android.bluetooth.input.profile.action.CONNECTION_STATE_CHANGED` | HID 连接策略 |
| `SCREEN_ON` / `SCREEN_OFF` | Intent 广播 | 弹窗允许条件 |
| `DOCK_SETTING` | `Settings.Global` ContentObserver | 原生侧磁吸同步 |
| `SERVICE_OWNER_CHANGED` | CoreService onCreate/onDestroy 的真实 hook | owner 退休、重新握手；应用监听不重复登记 |
| `CALLBACK_BINDER_DIED` | callback 的 DeathRecipient | 清理该登记 token 的 callback/death 资源 |
| `CHANNEL_DIED` | netlink 线程异常退出 | 通道重建 + 对账 |
| `DEADLINE` | 一次性定时器 | 连接/握手/卡片超时 |

### 5.3 弹窗谓词

$$\mathrm{Show} = D \land A \land C \land R \land U \land B$$

- $D$：仍然吸附
- $A$：屏幕状态允许显示
- $C$：目标笔已连接
- $R$：原生桥接处于 `READY`
- $U$：存在一次有效且尚未显示的吸附请求
- $B$：电量已知且处于0–100；TX仅为充电数据，不作为显示许可

当前实现里 $U$ 是瞬时检查，不成立就丢弃。本设计把 $U$ 改成**持久请求**，这是修复弹窗的关键之一。电量未知时不得伪造数值。

---

## 6. 逐环节设计

### 6.1 预加载

进程起来后立即完成、且只完成这些：读取配置与手势表；校验 ROM 版本、APK SHA-256、类与方法契约；创建 Handler 与事件队列；注册 ContentObserver 与 BroadcastReceiver；打开 netlink 与唤醒管道；初始化状态文件。

不做：身份判定、发起连接、弹卡、创建 GATT 客户端。

### 6.2 原生桥接启动拆分

`boot()` 拆成两段。

**静态段**（不依赖任何动态状态）：安装 hook；注册 ContentObserver（三个 `lenovo_pen_*` 键）；注册 BroadcastReceiver；写 `INSTALLING` 状态。静态段失败属 `ERROR`，不重试。

**动态段**（可重试）：解析 `k0.b` 管理器、`getBatteryLevel` / `isConnected`、`B0` / `L` / `x3.c` / `i` / `g` 契约；校验笔地址与名字；`installQueries()`、`installCallbacks()`；首次 `refresh` 完成 priming；写 `READY`。

动态段任一步失败 → 写 `WAIT_IDENTITY` 并附 reason，**保留全部监听**，等待事件重试。重试必须幂等：已安装的 hook 与已注册的监听不得重复。

### 6.3 身份就绪与重试

IntentFilter 在现有 8 个 action 基础上补 `BOND_STATE_CHANGED`、`NAME_CHANGED`。重试触发集合为 `{BOND_CHANGED, NAME_CHANGED, ACL_CONNECTED, ADAPTER_STATE_ON}`。

重试预算：指数退避，上限有限次；每次重试是一次性定时器，不是周期扫描。超出预算落 `WAIT_IDENTITY` 并停止主动重试，但仍保留监听——下一个真实事件到来时重新计数。

注册完成后立即做一次快照握手，覆盖"开机时已配对已连接"的情况。

### 6.4 连接推进

区分四个层次，不可互相替代：

1. ACL 已连接
2. GATT 已连接
3. GATT 服务发现完成
4. 原生桥接 `READY`

系统只报告前三层的一部分，第四层必须由模块自己发布状态。`HidHostMonitor` 已注册 HID `CONNECTION_STATE_CHANGED`，`read()` 通过 `IBluetoothHidHost.getConnectionState/getConnectionPolicy` 取实际状态，`requestReconnect()` 走 `setConnectionPolicy`。改造保留这条通路，把"每轮读一次"改成"事件到达后读一次"。

每次发起连接分配新代次；回调携带代次，不匹配即丢弃。

### 6.5 磁吸事件与去抖

内核 uevent 是唯一磁吸事件源。取笔 `UNDOCKED`、吸笔 `DOCKED`；常见读数取笔 `1/1`、吸笔 `1/0` 或 `0/1`，**不能假定两个 hall 每次都一起翻转**。

事件到达后读一次 `PhysicalDock.read()` 确认物理状态，再交 `OrderedDockPublisher` 定序发布。原生侧 `schedule()` 已有 100 ms 去抖（`queued` 布尔 + `main.postDelayed(..., 100)`），改造必须复用它，不要另起一路刷新。

### 6.6 电量弹窗 latch

这是修复当前故障的核心之一。

- 吸附事件产生一次 `PendingShow`，记录 revision 与产生时刻。
- 依赖未齐时**保存**请求，不丢弃。
- 任一依赖事件到达（连接、READY、亮屏、电量）后重新求值 $\mathrm{Show}$；成立则走既有 `schedule()` / `showNative()` 通路补发。
- 撤销条件三个：取笔、请求过期、已显示。
- 去重复用既有 `ownedRevision`：`>= 0` 表示当前持卡；`showNative()` 成功后 post 延时回调，若 revision 未变则 `dismissOwned()`。这是卡片自动消失定时器，不要另造标志位。
- 保留 `primed` 语义：进程启动后的首次刷新只 priming，不弹卡。

这条设计直接解释了用户反复遇到的"必须取下再吸一次才恢复"。

### 6.7 书写反馈与租约

反馈通路本次不改语义：保留所有权与期限，结束书写、退出页面或条件失效时释放。改造只把"到期检查"从每轮扫描改成一次性定时器。反馈 GATT 仍是单一客户端。

### 6.8 屏幕

现状每轮读 `/sys/class/backlight/panel0-backlight/bl_power`。改为注册 `SCREEN_ON` / `SCREEN_OFF`，注册后立即读一次 `PowerManager.isInteractive()` 握手。

保留补读能力：若实机验证发现广播与 `bl_power` 语义不一致（例如 AOD、_doze 半亮），在相关事件里补读一次，不恢复周期轮询。

### 6.9 hall 服务存活

现状每轮读系统属性 `init.svc.c17fix_pen_hall`，必要时跑 `restore-hall.sh` / `retire-hall.sh`。属性没有 Java 侧等待接口，必须三选一：

1. 把 hall 服务改为控制器子进程，用 `Process.waitFor()` 作为死亡事件（最干净，但改变所有权语义，需评估模块所有权规则）。
2. 服务写 pid/状态文件，用 inotify（`FileObserver`）监听（纯 Java，前提是服务确实写文件）。
3. bionic `__system_property_wait`（API 26+，需一小段 JNI）。

不选任何一条，这一项就只能保留"由其他事件触发的检查"，那就不是完全事件驱动。设计文档必须如实标注，不能含糊。

### 6.10 事件通道生命周期与对账

现状缺陷：`dockEvents` 只在 `run()` 第 312 行构造一次，第 444 行关闭；netlink 线程异常后打 `DOCK_EVENTS_FAILED` 退出，主循环打 `DOCK_EVENTS_UNAVAILABLE fallback_poll=1` 退回轮询，**永不重建**。

改造：

1. 通道对象化，具备 `start / stop / restart`；线程死亡发出 `CHANNEL_DIED` 事件，由状态机重建并重新快照。
2. `Os.setsockoptInt(SOL_SOCKET, SO_RCVBUF, ...)` 放大接收缓冲（当前未设置，用系统默认 `net.core.rmem_default`，约 208 KB）。
3. `fcntlInt` 设非阻塞；捕获 `ENOBUFS` 后 drain 到 `EAGAIN`，然后重读一次物理状态完成对账。
4. 复用既有 `DockEventWatcher.kernelSequence()`（读 `/sys/kernel/uevent_seqnum`）做序号缺口检测：记录已处理序号，重建或怀疑丢事件时比对，**仅在缺口时补读一次**。
5. 内核侧 BPF 过滤（只收 hall 子系统）需要原生代码，列为后置优化；先用缓冲放大 + 溢出对账。

依据：libudev 实测教训见 nusb issue 207——溢出后 epoll 持续返回 EPOLLERR，热插拔线程 100% CPU 空转，必须重新枚举设备才能拿到正确状态。**事件驱动不处理溢出，可能比轮询更耗电。**

### 6.11 进程死亡与重启

实机ROM证明 k0→g→Object 无 Binder/IInterface，不能登记所谓 manager DeathRecipient。真实 CoreService onCreate/onDestroy 驱动 owner 退休与重新握手；每次onCreate从当前Service重新读b，Observer/Receiver只在应用Context登记一次。callback Binder死亡仅按登记token清理，不代表manager死亡。原生进程重建后重走静态段和动态段，控制器重启后通过状态文件与快照握手恢复。

开机入口也必须存在。返工APK冷启动观察到BLE进程未运行，正常am start-service进入CoreService后即READY。因此在既有launcher完成Vector与enable配置后安排一次系统start-service，关闭继承的launcher锁fd9；不建立额外ticker、守护进程或TERM补救。该入口与运行期桥接订阅各有职责。

运行期恢复并入现有 Controller，覆盖整个生命周期，不再需要独立的开机观察器。

### 6.12 超时与重试预算

每个具体操作（连接、握手、服务发现、卡片显示）开始时安排一次性超时事件，成功即取消，失败按有限预算重试。

现状 `waitMillis()` 已有 `GRACE` / `WAKING` 相位按 `deadline` 收敛的分支，说明状态机本来就有到期唤醒骨架。第三层改造是把基础间隔（250 / 1000 / 蓝牙不可用 5000 ms，`actionToken` 活跃时压到 ≤50 ms）换成"无事件即无限等待"，**不是重写状态机**。

---

## 7. 兜底矩阵

| 失效 | 检测方式 | 行为 | 是否回到轮询 |
| --- | --- | --- | --- |
| netlink 溢出 | `recvfrom` ENOBUFS | drain + 重读物理状态 | 否 |
| netlink 线程死亡 | `CHANNEL_DIED` | 重建通道 + 快照对账 | 否 |
| 事件序号缺口 | `uevent_seqnum` 比对 | 补读一次 | 否 |
| hall 无 poll 通知 | 实机探测判定 | 该路径改用 uevent 或保留受限兜底 | 视实测 |
| hall 无唤醒能力 | `/proc/interrupts`、wakeup 源 | 息屏场景保留兜底，如实标注 | 视实测 |
| 身份长期不就绪 | 重试预算耗尽 | `WAIT_IDENTITY` + 保留监听 | 否 |
| 静态契约不符 | 校验失败 | `ERROR`，停止自动重试 | 否 |
| 屏幕广播语义不符 | 实机比对 `bl_power` | 相关事件内补读 | 否 |

原则：兜底是**事件内的一次性补读**，不是恢复固定间隔扫描。

---

## 8. 功耗模型与预期

$$N_{\text{poll}} = \frac{T}{\Delta t}, \qquad N_{\text{event}} = \lambda T + \sum_i \mathbb{1}[\text{操作}_i\ \text{到期}]$$

$\Delta t = 250\ \mathrm{ms}$、$T = 1\ \mathrm{h}$ 时 $N_{\text{poll}} = 14400$。事件率 $\lambda$ 需实测。

但收益上限要按实话说：实测 ControllerDaemon 自身约 **0.82% 单核**（381.67 s 窗口），折算约每小时 30 秒 CPU 时间。全部省掉也就这个量级。**不承诺续航数字。**

---

## 9. 验收矩阵

### 9.1 离线（`harness/`）

| 编号 | 性质 | 判据 |
| --- | --- | --- |
| P1 | 订阅先行 | 任何动态身份解析前，ContentObserver 与 BroadcastReceiver 已注册 |
| P2 | 失败可重试 | 身份失败后监听仍在；四类事件任一到达即重试；成功后不重复注册 |
| P3 | 弹窗 latch | 依赖晚到时补发且只发一次；取笔/过期/已显示三种撤销 |
| P4 | 按任务职责拒绝迟到回调 | LINK_STATE拒绝旧epoch/revision；RESOURCE_REGISTRATION允许同owner/epoch跨card revision，注销与死亡只清理匹配登记token，旧owner任务不可复活 |
| P5 | 状态自述 | 每次相位迁移写结构化状态，失败路径同样写 |
| P6 | primed 保留 | 进程启动首次刷新不弹卡 |

要求：改造前当前实现必须在 P1/P2/P3/P5 上复现失败，改造后全绿。

### 9.2 实机（`probes/` + 物理验收）

- 重启后零 TERM 补救即出现 READY 与弹窗。
- 先吸笔、后就绪的场景能补发一次弹窗，且不重复弹。
- 身份失败时状态文件有 `WAIT_IDENTITY` / `ERROR` 记录，不再依赖日志时间窗。
- `/proc/net/netlink` Drops 为 0；日志不再出现 `DOCK_EVENTS_UNAVAILABLE fallback_poll=1`。
- 取笔、吸笔两个方向在息屏、重启、监听重建后均可靠。
- 密集取放、持续书写、蓝牙开关、原生进程重建、迟到回调场景无回归。
- 保留 `no_gatt_client=true`，不新增 GATT 客户端。

物理验收由用户确认；未确认前不得声称修复完成。

---

## 10. 实施顺序、部署与回滚

分三层，每层单独验收，可停在任意一层。

**第一层：消除启动竞态**（§6.2、6.3、6.6、6.11）
直接修当前故障。完成后 `boot-events.dex`、`recover-native-boot.sh`、180 秒观察器、PID/starttime 日志取证整套可退役。

**第二层：事件通道可靠性**（§6.10）
缓冲放大、溢出对账、通道重建、序号缺口检测。

**第三层：去掉固定 tick**（§6.8、6.9、6.12）
屏幕改广播、hall 服务选一条事件机制、基础间隔改无限等待。

落地步骤：

1. 核对 inbox 源码与现网产物一致性（基线见 `baseline_manifest.json`）。不一致先查清差异，不要直接改。
2. 真实类挂上 `harness/`，先复现 P1/P2/P3/P5 失败。
3. 实现第一层，harness 全绿；构建、签名、记录哈希与回滚入口。
4. 设备接回后跑 `probes/`，据结果决定第二、三层兜底策略。
5. 部署前备份现网模块；部署后做物理验收。

回滚：保留现网 `module_before.tar` 与本次部署前备份；新 APK 若换签名密钥，回滚需同样走卸载重装。

---

## 11. 未验证前提与风险

1. hall 中断是否是唤醒源（`/proc/interrupts`、`/sys/class/wakeup/*/name`）。不是的话，息屏取笔在 AP 醒来前不会有事件，软件补不了。
2. `och1909` 的 sysfs 是否调用 `sysfs_notify()`。内核要求驱动主动通知，否则 `POLLPRI` 永不返回。
3. 取笔、吸笔两个方向的通知可靠性，需分别实测。不能把任意 sysfs 数值变化等同于一定有通知。
4. Doze 会忽略 wakelock、挂起网络，可能影响事件送达时机。
5. 源码版本落差：Windows 侧源码可能停在 1.0.5，与现网 1.0.14 之间有代差，需先确认。
6. 签名密钥缺失导致首次部署必须卸载重装。

---

## 12. 已排除的替代路线

- **直接消费 ROM 自身笔状态**：不可行。`lenovo_pen_*` 是本模块自己写入的，ROM 侧状态是合成的（§2）。
- **无源码时用反射外壳包住原 `boot()` 做重试与 latch**：技术可行——`access$000`→`boot`、`access$1600`→`showNative` 均为 package-private static synthetic，`ownedRevision` 可判是否持卡。但源码即将到位，作为备选记录，不优先实施。
- **以 `inbox/y900-pen-unified` 为改动基准**：不可行，版本落后且缺类（§0.1）。

---

## 13. 证据与来源

本地：

- 适配 APK 完整反汇编 `diagnostics/2026-11-16_y900/module_redundancy/evidence/apks/local.penfix.compat.dex.txt` / `.dex.json`
- 现网控制器 `diagnostics/2026-11-14_y900/pen_reboot_38919/before/pen_controller/controller.dex`（哈希与现网一致）
- 完整模块备份 `repairs/2026-11-16_y900/pen_boot_argv/evidence/module_before.tar`
- 现网基线哈希 `repairs/2026-11-16_y900/pen_event_v2/baseline_manifest.json`
- 既有事件观察器源码 `repairs/2026-11-14_y900/pen_boot_recovery/events/src/penfix/boot/NativeBootEvents.java`
- 本次故障与热恢复证据 `diagnostics/2026-11-16_y900/pen_recurrence/20261116_210125`

外部：

- sysfs poll 语义（驱动须调用 `sysfs_notify`）：https://lkml.iu.edu/hypermail/linux/kernel/1301.1/03773.html
- netlink uevent 溢出导致空转与必须重新枚举：https://github.com/kevinmehall/nusb/issues/207
- bionic `__system_property_wait`（API 26+）：https://android.googlesource.com/platform/bionic/+/refs/heads/main/libc/include/sys/system_properties.h
- Doze 限制清单：https://developer.android.com/training/monitoring-device-state/doze-standby
- `/proc/PID/cmdline` NUL 语义：https://man7.org/linux/man-pages/man5/proc_pid_cmdline.5.html

---

## 14. 离线验收设施现状（主代理已独立复跑核实）

`harness/` 已交付，可运行 `bash harness/run.sh`。主代理修正了TX语义和P4任务职责后，参考实现45用例/1378断言全绿；缺陷模型26条预期失败；12个定向负控制均检出指定失败，0运行错误。

真实类已接入，生产源码与测试接点差异已审阅：返工真实类45用例/1424断言全绿；首版原7项与新增7项独立回归全部通过；原17项/50检查与返工15项/49检查通过。实际Binder线程竞争仍以实机为限，不把协作fixture等同完整Android。

本次实机记录：有线HA2Q67G1；新版PID15535/starttime9750/boot_id匹配，phase=READY；首刷revision0/request=null。用户已确认取笔、吸附、写字的连接/弹窗/振动正常，真实TX=0吸附显示、取笔提前关闭、TX后自动关闭4511/4518ms通过。最近一条请求在19ms完成桥接依赖与显示；此样本不能证明5秒TTL对所有慢恢复场景合理。首次冷启动无厂商BLE进程，一次性开机入口正在补齐。probes的hall唤醒和sysfs_notify实测尚未完成，第二/三层不能宣称完成。

## 15. Fable审核后的阶段边界（2026-11-17）

当前修复优先补上配对委托职责：知道目标地址不能证明认证关系仍在。旧ODM hall读取残留MAC便跳过配对，而模块又停掉hall，所以真实bond为NONE时没有执行者。正式实现放在root控制器独立单元，读取蓝牙栈bond状态，并委托既有PenAutoPair；弹窗桥接继续保留BOND_BONDED身份门，不增加配对或GATT连接API。

$$\mathrm{MayRequestPair}=\mathrm{Docked}\land\mathrm{BluetoothOn}\land(\mathrm{Bond}=\mathrm{NONE})\land\neg\mathrm{RoundConsumed}.$$

蓝牙BONDING时不重发，BONDED时不请求；一次吸附失败回NONE不能自动开启另一轮，新的取笔→吸附才重置资格。轮内次数、期限及未知地址扫描风险须结合PairReceiver和ODM证据确定，不能依赖常驻扫描来掩盖事件缺失。

12:09真实新吸附的一次诊断委托已恢复配对，用户确认振动和电量弹窗恢复，旧Remove bond未复现。这个结果证明当前缺失入口可以恢复，不证明冷启动密钥丢失已解决。新增boot-entry实际返回255且未启动服务，来源核实前不改service.sh。

实施及审核顺序以`handoff/to-codex/001-implementation-plan.md`为准：阶段0恢复及取证、阶段1配对接管、阶段2仅诊断字段拆分、阶段3开机入口归因、阶段4物理验收。阶段0与阶段1离线部分可并行；每阶段完成发REVIEW-REQUEST，经Fable审核再推进。原第二层netlink重建、第三层去固定tick继续暂停。
