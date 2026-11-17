# ROM 配对调用链与故障归因边界（供 Fable 审核）

本报告完成限定范围内的静态逆向；**故障根因尚未确定，11:03:29.376 的 API Remove bond 调用主体尚未确定。** 当前冻结实现，仅提交本报告，不追加代码、部署或恢复操作。

## 1. 结论与当前进度

1. 显式启动 CoreService 且 action/extras 为空时，`onStartCommand(Intent,int,int)` 在读取 action 后跳到返回值 `2`，不执行 action 分支的配对/连接/删除操作。[E01]
2. 新 Service 实例仍先执行 `onCreate()`：创建笔管理器 `k0`，注册原生监听，调用 `k0.R()` 检查已配对笔。若 BLE 可用、找到名称匹配的已配对设备、HID 查询返回 `2`，会异步进入 `k0.c(2,mac)`，后续可建立原生 GATT。这条链不等待霍尔吸附输入，因而**存在早于下一次霍尔事件开始连接的静态可能性**；不等于本次日志证明发生了该链。[E02–E06]
3. 启动相关笔连接链包含 `g.F(mac)`，会解绑其他名称匹配的已配对笔，但跳过传入地址 `mac`。它不是“启动即删除目标笔”。同时，`R()` 选取名称匹配集合中的首个设备，并非硬编码目标 MAC；若选择了另一支匹配笔，不能将目标笔视为被这个排除参数保护。[E03、E05、E07]
4. 已确认另一条可以删除当前目标笔的原生路径：`k0.e(BluetoothGattCharacteristic)` 收到指定厂商 UUID 的数据，命中 `util/j.t` 前缀后记录 `handleLongPressRebootNotify`，调用 `g.F("")` 清理全部匹配的已配对笔。存在此路径不证明本次触发；需要对应数据/日志。[E08]
5. 正常取/吸笔接收路径有两种：`IIPeStatusMonitor.pencilNodeChange(present,rawMac)` 的 Binder 入口，以及 action `PENCIL_STATUS_CHANGE` 的 Service 入口；都经过地址转换后进入 `CoreService.d`→`k0.h0`→`k0.c`。已确认 APK 内的接收端与下游，**没有确认 APK 外霍尔驱动/系统服务在本次重吸附时实际调用了哪个入口**。[E09–E12]
6. `BONDING(11)→NONE(10)` 只有在原生 `mBonding` 为真、剩余预算大于零、设备名称/品牌门通过时才发起重试；`BONDED(12)→NONE` 被解释为用户解绑并跳过该重试。重试是再次 `createBond(2)`，不是先 `removeBond`。[E13]
7. 原生 Binder `e0.removeBond(mac)` 确实调用蓝牙 API；同属 `IPencilPanelInterface` 的 `d0.removeBond(mac)` 只是返回 false。名字相同不能据此认定同一个解绑实现。[E14]

进度事实由主代理在本会话提供，本代理没有重新测试设备或生产交付：第一层返工独立 14 项及产物验收通过，安装版本有提交树 `baa98d6`；用户确认连接振动/弹窗/关闭，4 次 TX=0 取吸笔通过，自动关闭约 4.51 秒。随后发现冷启动缺 BLE 进程，增加一次正常启动入口；第二次重启出现本次密钥/配对故障。因此第一层卡片行为已有验收证据，**跨重启的完整配对恢复仍未验收成立**。第二层事件可靠性与去 tick 尚未实施。

## 2. 输入与方法

唯一 ROM 输入为：

`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/reviewer/device-before-readonly/ipemanager-current.apk`

| 输入 | SHA-256 |
|---|---|
| APK | `9c3a563d8cd917505b86c32b0c11b3875d910f6a99a6f6c1a73a1f6327bfa1c8` |
| classes.dex | `bfa0d1658f2c9b0c208a7997be8dab68281aa2ab812fbf6f9850e0e96cc7a510` |
| classes2.dex | `1498d44e7f8ca215305a0f44d0e313b4c95c70531796adb598c9681ece38c5ed` |
| classes3.dex | `94c12a77fb6caf859e0403aca8a5a566e9c512bc24da4d29e4bb481877ec1d30` |

从 ZIP 提取三个 DEX，使用只读 `pen_event_v2/toolchain/smali-libs/*` 的 `org.jf.baksmali.Main d` 完整反汇编，三个任务均退出 0；使用现有 `aapt2 dump xmltree` 读取 Manifest。全程离线；未执行 adb、设备操作、Git、生产修改或蓝牙 API。没有新增实现/测试台。`dex_inspect.py` 可用，本报告直接依据 baksmali 指令及分支，不以 Java 反编译推断代替 DEX 证据。

临时根目录：`/private/tmp/pen-pairing-chain-p6pdgzv1/`。其中 `classes-smali/`、`classes2-smali/`、`classes3-smali/` 分别对应三个 DEX。下文 smali 路径均相对此根目录，行号是完整 baksmali 文本行号，**不是 DEX 指令偏移或厂商源码行号**。附录嵌入关键原始指令，即使临时目录清理仍可核对结论；使用同一工具默认选项重新反汇编可复查完整方法。

Manifest（xmltree 原 XML 行 308–317）确认 CoreService 为 enabled/exported 的 `:ble` Service，访问 permission 为 `com.oplus.permission.safe.IOT`。`CoreService` 与其 `onCreate/onStartCommand` 均为 final；报告分析真实方法，没有继承 override。

## 3. 无 action 启动及连接/解绑可达性

### 3.1 启动请求分支

`CoreService.onStartCommand`：1537–1567 允许 null Intent/action；1567 `if-eqz v4, :cond_261`，2163–2167 返回 `2`。该 null 分支没有读取 extras，也不进入 `CONNECT_PENCIL`、`PENCIL_STATUS_CHANGE`、`PENCIL_BONDED_WHEN_BOOT` 等分支。这里的 `2` 是方法实际常量返回值。

这只能证明请求处理分支无这些操作。新实例的 `onCreate`、进程 `Application.onCreate`、既有监听随后收到的系统事件，不能用该返回分支一并排除。

### 3.2 新实例的笔主链

```text
CoreService.onCreate()                       CoreService:1304–1358
  new k0(serviceContext); b = k0
  g.B()                                      注册原生 Bluetooth Receiver
  registerDisplayListener(...)
  k0.R()                                     checkPencilInBluetoothList
    util/w.I()                               BluetoothAdapter.isLeEnabled()
    util/w.e(context)                        bonded set 中第一个名称匹配设备
    g.n(mac, new ble/k(manager,device,2))
      g.m(device,callback)                   查询 HID connection state
        若 profile 尚无：getProfileProxy(profile=4)
        ble/b.onServiceConnected → g.m
        f2/d.b(device)                      HID getConnectionState
      ble/k.a(status), mode=2
        status==2 → k0.c(Integer(2),mac)
        status!=2 → 更新 MyDevices 连接资料；该回调不调用 c
  k0.c → Handler.post(androidx/room/d, mode=8)
    connectPencilInMainThread
      权限、用户声明、地址及来源门
      Bluetooth enabled → g.F(mac)
      已配对 → g.n(mac,new ble/l(manager,2))
        HID status!=2 → g.x(mac) → HID connect
        HID status==2 → g.b(mac) → existing native connectGatt(autoConnect=true)
      未配对、未锁屏 → g.I(mac) → ScanCallback → g.d(mac) → createBond(2)
```

`onCreate` 还在 1361–1400 创建键盘管理器 `w/p` 并调用各自的 `O()`，以及初始化 `c1/e(context)` 包装服务。上述图只画笔主链；这些初始化的全部外部副作用没有穷尽，不据图排除其他设备路径。

`g.n/m` 首先是 HID 查询，不要将它们的方法名混淆为无条件 connect。`ble/k` 的 mode=2 仅 `status==2` 推进上述连接。`ble/l` 的 mode=2 在 HID 已连接且 GATT 未满足当前去重条件时推进原生 GATT；`g.b` 还检查 GATT 状态 1/2，防止该方法重复建立客户端。

`androidx/room/d.run` mode=8 的必要门：`util/w.a(context)` 检查 BLUETOOTH_SCAN/CONNECT 权限；`k0.f0()` 读取 `user_notice_dialog_show`；false 且非锁屏时转声明 UI 而非扫描。`from==2` 另要求 `util/w.P(remote.getName())` 识别为笔。Bluetooth 未 enabled 时走 UI/提示分支，而不是这条扫描分支。这里的“已配对”是 `util/w.J(mac)` 查 bonded set，并不证明双方密钥都可用。

由此得到的有限结论是：启动没有霍尔前置门，可以在已有 HID 连接事实之后推进 GATT/后续任务；尚不能评价这种时序在这次启动中是否“过早”或是否导致密钥丢失。若 `R()` 找不到名称匹配的已配对笔，**该 `R()` 启动路径不会直接扫描新笔或发出配对提示**。

`IPeApplication.onCreate` 中识别进程名 `com.oplus.ipemanager:ble` 后，也会用 action `com.oplus.ipemanager.btadsorb.PENCIL_PANEL` 启动本包 Service（IPeApplication:527–551）。这个事实表明进程初始化有自己的正常服务请求；它在 `onBind` 用于取得面板 Binder，在 `onStartCommand` 没有相应配对 action 分支。没有将其归为本次故障原因。

### 3.3 解绑集合的精确定义

设 $B$ 是蓝牙返回的 bonded devices，$W(d)$ 是 `util/w.W(context,d.getName())` 的品牌/名称匹配谓词，$m$ 是 `g.F` 的实参。该方法真正发出的调用集合是：

\[
\operatorname{Remove}(m)=\{d\in B\mid W(d)\land \operatorname{addr}(d)\ne\varnothing\land \operatorname{addr}(d)\ne m\}.
\]

所以正常 `F(targetMac)` 排除目标地址；`F("")` 清理所有有非空地址的匹配笔。`W` 不是桥接固定 MAC/NAME 校验；原 ROM 的静态名单合并了 `util/h.d()` 返回的配置列表。静态分析没有读取本次运行时名单、hooks 后谓词、bonded set 或实际 `m`，不能声称本次集合包含/排除了目标笔。

全 APK 定向扫描发现 `g.F` 的三处调用：CoreService:951（不同笔吸附切换），androidx/room/d:517（笔主连接），k0:6982（厂商长按重启通知，空字符串）。`k0.e` 中后者的 UUID 门为字段 `k0`，构造值 `18093046-2a69-11ec-8d3d-0242ac130003`；数据分支比较前 5 字节与 `util/j.t = 2c 97 01 01 01`。[E08]

`g.F` 使用 `f2/a.b`；`j2/a.d()` 的实际条件是 SDK_INT>=32，故在目标 SDK37 下静态走 `BluetoothDevice.removeBond()` 的直接分支，不需要 Epona 兼容分支。[E15]

## 4. 正常取/吸笔如何进入配对

### 4.1 接收接口与 MAC 格式

Binder 接收：`CoreService.onBind` 的默认/未匹配 action 分支返回 `g` 字段的 `btadsorb/e`，它实现 `com.oplus.exsystemservice.ipemanager.IIPeStatusMonitor`。`b3/a.onTransact` code=1 读两个字符串并调用 `pencilNodeChange(present,rawMac)`；code=2 调 `pencilBondedWhenBoot()`。前者 post mode=7 Runnable，执行 `CoreService.b(rawMac)`→`CoreService.d(present,mac)`。[E09]

Service 接收：action `com.oplus.ipemanager.action.PENCIL_STATUS_CHANGE`，读取 String extras `present`、`macAddr`、`pencilId`。非空 `pencilId` 且 MAC 非空时缓存 `ipe_pencil_id`；post `btadsorb/a.run()`，同样转换地址后进入 `d`。[E10]

**这两个 node 接口按 12 字符紧凑 rawMac 格式转换，拒绝空值、其他长度及 `000000000000`**。`CoreService.a` 构造值 12；`b()` 按两位分组大写并插入冒号。该转换本身没有逐字符校验十六进制或显式检测冒号，最终蓝牙地址合法性还由后续 `util/w.g0` 检查。就目标地址而言，node 接口数据形态是 `DCEB4D06AC79`，转换后为 `DC:EB:4D:06:AC:79`。把带冒号的 17 字符 MAC 填给这个 node 接口会被拒绝；这不代表 Binder `connect(mac)`/CONNECT_PENCIL 也使用 rawMac 格式。[E11]

### 4.2 吸附与取笔分支

`CoreService.d(present,mac)` 写 `ipe_pencil_present` 和 `ipe_pencil_charging_state`，设置 `k0.Y0=(present=="1")`。权限门通过后：

- present != `"1"`：调用 `h0(present,mac)`、`w0()`，不从这个 node 分支发起新配对。
- present == `"1"` 但转换后的 MAC 为空：记录 `pencilNodeChange invalid macAddr`，退出。
- MAC 与当前任务相同：`h0`；当前 GATT 已连接的适用分支只显示原生卡片。
- MAC 与当前任务不同：取消当前相关任务/OTA，必要时断开旧 GATT，`F(mac)`，reset 连接任务，再 `h0`。

`k0.h0` 先比较当前 `l0.d`（mPresent）与本次 present，相等即 return；实际取笔/重新吸附使 `0→1` 能再次进入。`h0("1",mac)` 在未被原生已连接/提示去重/升级重启等待分支截断时，设置当前地址、来源 1，调用 `k0.c(1,mac)`。后续接上第 3 节主连接链，未配对且满足权限、用户声明、BT enabled、非锁屏等门时，按 MAC 扫描。[E12]

扫描 `g.I(String)` 有 enabled/合法 MAC 门，设置 MAC ScanFilter 后调用 `BluetoothLeScanner.startScan`。`ble/f.onScanResult` 再通过 `util/w.N(context,scanRecord.deviceName)` 名称门，停止扫描、发送 0x3f4 并调用 `g.d(mac)`；`g.d` 设置原生 `mBonding` 后经反射调用 `BluetoothDevice.createBond(int)`，transport=2，异常返回 false。[E16]

“重吸附无提示”仍有多种未判定入口断点：系统是否送达新的 node 事件、present 是否真的变化、rawMac 是否有效、权限/声明/锁屏门、扫描广播及名称门。静态代码提供可观测日志位置；本报告没有用这些候选解释代替设备事实。

### 4.3 bond 回调与有限重试

`PencilBleManager$1.onReceive` 首先要求 `util/w.P(device.getName())`，随后要求 `util/w.X(context,address)` 品牌匹配；不通过直接退出。

- BONDED=12：设置 G0=true，mBonding=false，预算 z=5，发送 0x3f5，调用 `c(已有来源或2,mac)` 推进 HID/GATT。
- NONE=10：清设备资料；仅 `mBonding==true && z>0 && previousBondState==11` 才 decrement z，发 0x3f0。
- previousBondState==12：日志 `BOND_NONE user unpair, skip bond retry`，取消 mBonding；不能把这个文案当成确认用户主动调用 removeBond，它只是厂商对状态转换的分类。
- 重试任务 `k0.v(Message)` 0x3f0：调用 `util/w.b(currentDevice)` 即 createBond(2)，没有 removeBond。
- 未走重试时重置 `l0`、关闭现有 GATT、通知解绑/清电量。`l0.d/e` 将 present 重置为 `"-1"`，故不能仅凭一次 NONE 后不再弹提示，就断言被永久锁在 present=1 去重。[E13]

## 5. 可核对的正常重触发入口（仅分析，未执行）

| 入口 | 真实下游 | 条件与边界 |
|---|---|---|
| 实际取笔再吸附，经系统 node 通知 | `pencilNodeChange` 或 `PENCIL_STATUS_CHANGE`→`d`→`h0`→`c(1,mac)` | 需新的 present 边沿、合法 rawMac，以及后续原生门；外部发送主体和本次送达未确认。 |
| 原厂面板 Binder `connect(mac)` | `PENCIL_PANEL` 返回 e0；`e0.connect`→`c(1,mac)` | 按完整蓝牙 MAC 使用主连接路径；还会执行 `F(mac)` 清其他匹配笔。没有承诺一定出现配对提示。[E14] |
| 原厂发现连接 Binder `connect(mac)` | `DISCOVERY_CONNECT` 返回 d0；BT enabled 时→`c(1,mac)` | **BT disabled 分支会请求开启蓝牙**，不适合作为不改变适配器状态的无条件恢复入口；本任务没有调用。d0 的 removeBond 是 no-op。 |
| action `CONNECT_PENCIL` + String `device_mac_info` | `btadsorb/c` mode0→`g.x(mac)`→HID connect | 是 HID 连接入口，不能当作显式 createBond/扫描重触发入口；profile尚未准备时 ServiceListener 还检查 bonded。[E17] |
| action `PENCIL_BONDED_WHEN_BOOT`，或 StatusMonitor `pencilBondedWhenBoot()` | `CoreService.c()`→`Q0()`→查已配对笔→`c(2,mac)` | 需要匹配的已配对设备；不会仅因名字叫 BOOT 就恢复已丢失 bond。[E18] |
| 系统 OAF_DEVICE_FOUND + String `macAddr`、`deviceType` | 非 keyboard 分支→笔发现处理；已配对/GATT未连接→`c(3,mac)`；其余可能 `g0(mac,"OAF")` | 地址 trim 后使用，需权限/用户声明；含发现卡片副作用。传入 deviceType 不会自动因缺省恢复为 pen：初值 pen 随后被 getStringExtra 的 null 覆盖。不是无条件配对重试。[E19] |
| 真实 USER_PRESENT/适配器 STATE_ON 系统事件 | `k0.l` 或 `k0.u`→特定待连接任务→`c` | 只对相应等待/autoSet 状态有效；STATE_ON 并不是始终调用 R 或 c。不建议由此推导新增 ticker、主动切换蓝牙或伪造广播。 |
| 再次空 action start-service | 同实例 onStartCommand null分支 return2 | 同实例不会因此重做 onCreate/R；不能称为通用重新配对按钮。实例重建/外部绑定是否发生由 Android lifecycle 决定。 |

ROM 名称门不是固定目标笔契约：`w.b` 由内置 OPPO/OnePlus/realme 名单与 `util/h.d()` 配置合并，`W/N/P/X` 有不同职责。当前只读原 ROM APK，**未核对现网兼容 hooks 后的实际名单、返回值或扫描名称**，不将静态内置表中未直接列出 Lenovo 推断成当前必然失败。[E20]

## 6. Remove bond 候选与排除范围

| 静态调用位置 | 行为 | 本次归因状态 |
|---|---|---|
| `g.F(mac)` 两条主连接/node路径 | 清其他匹配 bonded 笔，保留实参地址 | 可达性已证实；实际传入地址、集合及调用时间未确认。 |
| `k0.e`→`handleLongPressRebootNotify`→`F("")` | 5 字节厂商通知前缀命中后清全部匹配笔 | 可删除目标的真实候选；尚无本次数据或厂商日志证据。 |
| `e0.removeBond(String)` | 直接取 remoteDevice→f2/a.b→API removeBond | 已证实；需调用来源 Binder UID/PID 或面板操作/对应日志。 |
| `d0.removeBond(String)` | 返回 false，无蓝牙调用 | 不能作为该 Binder 方法直接解绑的证据。 |
| PencilPanelFragment:655；关闭工具栏协程:313/326 | 经面板 IPencilPanelInterface removeBond；后者还存在 f2 fallback | 真候选；未追完其全部 UI 触发条件，本次是否发生未确认。 |
| `btadsorb/h` deleteDevice:261 与 `IPeApplication$...deleteDevice$1`:243 | MyDevices 删除请求分支调用 removeBond | 真候选；未穷尽 DeviceSdk 的跨进程调用主体。不能等同每次连接资料更新都会解绑。 |
| `BluetoothRebondHelper` (`util/b`、receiver、util/a) | 已 bonded 时解绑；NONE后延迟2秒再createBond；有限解绑/配对重试 | APK 唯一直接 `new util/b(device)` 在 synthetic Runnable 的 KeyboardManager `start reBond` 分支，成功写 `sp_keyboard_rebonding`。未发现笔主链直接构造此 helper；不能把它的名字当成本次笔自动解绑的证明。[E21] |
| Nordic DFU、键盘/其他 Binder removeBond 实现 | 其他设备/升级操作候选 | 未进行全系统/全APK反射与native调用的穷尽排除。 |

原生 `ble/e.onConnectionStateChange` 收到断开后主要处理 discoverServices/GATT 重连预算或关闭 GATT，调用 `k0.j()`；所读回调本体没有 removeBond。该局部事实不排除后续 handler、MyDevices 外部服务或 Android Bluetooth 自己发出的解绑。

## 7. 最新设备时间线及因果约束

下列时间线是**主代理在本会话提供的已对齐摘录**，本代理未读取设备或原始完整日志；原日志 boot_id、buffer、时间基准与 caller 信息仍应由主代理/Fable绑定核对。

| 时刻 | 主代理提供的记录 | 能支持的范围 |
|---|---|---|
| 11:03:09.371 | KEY_MISSING | 先出现密钥缺失记录。 |
| 11:03:12.448 | am_proc_start BLE PID8959 | 本次 BLE 进程启动记录晚约 3.077 秒。 |
| 11:03:29.201 | 用户确认接受 | 用户确认发生在后续加密/解绑记录之前。 |
| 11:03:29.376 | Encryption success 与 API Remove bond 同毫秒 | 不能由同毫秒日志确定两者内部先后、线程或调用者；加密成功不能直接证明持久化配对已稳定。 |
| 11:03:29.393 | SMP_CONN_TOUT | 记录晚于 API Remove bond 约17毫秒。 |

在该时间基准成立的前提下：

\[
t_{\mathrm{KEY\_MISSING}} < t_{\mathrm{BLE\ start}} < t_{\mathrm{accept}} < t_{\mathrm{Remove\ bond}} < t_{\mathrm{timeout}}.
\]

因此不能说“本次 PID8959 的 onCreate 先运行，随后造成最早的 KEY_MISSING”；也不能按记录顺序把后出现的 timeout 设为唯一根因或认定它先触发了已经记录的 API Remove bond。反过来，时间排序仍不足以证明 Remove bond 导致 timeout：异步系统调用、不同日志 buffer、状态机任务排队都需要实际证据。最早的密钥不匹配、后续显式解绑、最终超时可以是多个阶段的问题，当前不能压成一个单因叙述。

**需要审核的核心缺口**：API Remove bond 的调用主体/地址/原因；实际 BOND_STATE 的 previous/current 转换；是否出现 `handleLongPressRebootNotify`、`removeAllBondPencilExcept macAddr`、`removeBond mac/result`、`BOND_NONE user unpair`、`MSG_RETRY_BOND`；重吸附是否产生并送达新的合法 node 输入。这里只给出证据关联点，不追加采集/Hook/恢复实施方案。

## 8. 完成范围、未完成项与交接

完成：三个DEX反汇编；null启动分支与笔初始化→HID查询→连接/扫描→createBond主链；两种node入口及rawMac转换；bond回调有限重试；`F(mac)` 与空参数全部解绑分支；面板两个Binder removeBond差异；正常入口对照与最新时间线归因边界。下面保留实际 smali 证据片段。

未完成/未证实：本次Remove bond的UID/PID/堆栈与地址；APK外exsystemservice/霍尔驱动发送主体和送达；运行时名单/hooks结果；完整系统Bluetooth密钥持久化与SMP状态机；键盘初始化、DeviceSdk/MyDevices、UI与DFU所有跨进程/native/反射分支的穷尽调用图。不能根据本报告排除这些主体，也不能宣称启动入口安全性或配对恢复已经实机成立。

本次唯一工作区修改是本 Markdown。依本逆向子任务明确“禁止 git”的边界，未执行仓库检查、暂存或提交；主代理负责精选提交/交付与 Fable 审核。本代理到此结束，不修改 NativeBridge、launcher、controller 或蓝牙数据。

可复查反汇编命令（只说明，不操作设备；输入/输出均位于临时目录）：

```sh
/usr/bin/java -cp '/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/toolchain/smali-libs/*' org.jf.baksmali.Main d /private/tmp/pen-pairing-chain-p6pdgzv1/classes2.dex -o /private/tmp/pen-pairing-chain-p6pdgzv1/recheck-classes2-smali
```

## 9. 原始 smali 证据摘录

下列片段均从实际临时反汇编文本直接摘出；间隔以 `...` 表示，**不能把拼接片段理解为连续完整控制流**。分析所依赖的分支条件在正文按完整方法解释。

### E01 空 action 返回

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
1526: .method public final onStartCommand(Landroid/content/Intent;II)I
1527:     .registers 20
...
1555:     if-eqz v0, :cond_1e
1557:     invoke-virtual/range {p1 .. p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;
1559:     move-result-object v4
1561:     goto :goto_1f
1563:     :cond_1e
1564:     const/4 v4, 0x0
1566:     :goto_1f
1567:     if-eqz v4, :cond_261
...
2163:     :cond_261
2164:     :goto_261
2165:     const/4 v0, 0x2
2167:     return v0
```

### E02 Service 初始化与检查

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
1273: .method public final onCreate()V
1274:     .registers 5
1276:     invoke-super {p0}, Landroid/app/Service;->onCreate()V
...
1304:     new-instance v0, Lcom/oplus/ipemanager/btadsorb/ble/k0;
1306:     invoke-direct {v0, p0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;-><init>(Landroid/content/Context;)V
1308:     iput-object v0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->b:Lcom/oplus/ipemanager/btadsorb/ble/k0;
1310:     invoke-virtual {v0}, Lcom/oplus/ipemanager/btadsorb/ble/g;->B()V
...
1353:     :cond_4b
1354:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->b:Lcom/oplus/ipemanager/btadsorb/ble/k0;
1356:     if-eqz v0, :cond_52
1358:     invoke-virtual {v0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->R()V
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/g.smali`

```smali
209: .method public final B()V
210:     .registers 6
212:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->d:Ljava/lang/Boolean;
214:     sget-object v1, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
216:     invoke-static {v0, v1}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
218:     move-result v0
220:     if-eqz v0, :cond_b
222:     return-void
...
247:     const-string v3, "android.bluetooth.device.action.ALIAS_CHANGED"
249:     invoke-virtual {v0, v3}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
251:     const-string v3, "android.bluetooth.device.action.BOND_STATE_CHANGED"
253:     invoke-virtual {v0, v3}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
255:     const-string v3, "android.bluetooth.adapter.action.STATE_CHANGED"
257:     invoke-virtual {v0, v3}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
259:     const-string v3, "android.bluetooth.input.profile.action.CONNECTION_STATE_CHANGED"
261:     invoke-virtual {v0, v3}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V
...
271:     if-eqz v2, :cond_4b
273:     iget-object v3, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->e:Landroid/content/BroadcastReceiver;
275:     const/4 v4, 0x2
277:     invoke-virtual {v2, v3, v0, v4}, Landroid/content/Context;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;
279:     :cond_4b
280:     iput-object v1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->d:Ljava/lang/Boolean;
```

### E03 查匹配已配对设备

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/k0.smali`

```smali
3060: .method public final R()V
3061:     .registers 5
3063:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
3065:     const-string v1, "checkPencilInBluetoothList"
3067:     invoke-static {v0, v1}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
3069:     invoke-static {}, Lcom/oplus/ipemanager/btadsorb/util/w;->I()Z
3071:     move-result v0
3073:     if-nez v0, :cond_e
3075:     return-void
...
3078:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
3080:     invoke-static {v0}, Lcom/oplus/ipemanager/btadsorb/util/w;->e(Landroid/content/Context;)Landroid/bluetooth/BluetoothDevice;
3082:     move-result-object v0
3084:     if-eqz v0, :cond_2d
3086:     invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
3088:     move-result-object v1
3090:     invoke-static {v1}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z
3092:     move-result v1
3094:     if-nez v1, :cond_2d
3096:     invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
3098:     move-result-object v1
3100:     new-instance v2, Lcom/oplus/ipemanager/btadsorb/ble/k;
3102:     const/4 v3, 0x2
3104:     invoke-direct {v2, p0, v0, v3}, Lcom/oplus/ipemanager/btadsorb/ble/k;-><init>(Lcom/oplus/ipemanager/btadsorb/ble/g;Landroid/bluetooth/BluetoothDevice;I)V
3106:     invoke-virtual {p0, v1, v2}, Lcom/oplus/ipemanager/btadsorb/ble/g;->n(Ljava/lang/String;Lcom/oplus/ipemanager/btadsorb/ble/c;)V
```

`classes2-smali/com/oplus/ipemanager/btadsorb/util/w.smali`

```smali
2511:     invoke-static {}, Landroid/bluetooth/BluetoothAdapter;->getDefaultAdapter()Landroid/bluetooth/BluetoothAdapter;
2513:     move-result-object v0
2515:     invoke-virtual {v0}, Landroid/bluetooth/BluetoothAdapter;->getBondedDevices()Ljava/util/Set;
2517:     move-result-object v0
...
2542:     check-cast v2, Landroid/bluetooth/BluetoothDevice;
2544:     invoke-virtual {v2}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
2546:     move-result-object v3
2548:     invoke-static {p0, v3}, Lcom/oplus/ipemanager/btadsorb/util/w;->W(Landroid/content/Context;Ljava/lang/String;)Z
2550:     move-result v3
2552:     if-eqz v3, :cond_1b
2554:     const-string p0, "havePencilBonded true"
2556:     invoke-static {v1, p0}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
2557:     :try_end_36
2558:     .catch Ljava/lang/SecurityException; {:try_start_7 .. :try_end_36} :catch_37
2560:     return-object v2
...
2567:     :cond_3c
2568:     const-string p0, "havePencilBonded false"
2570:     invoke-static {v1, p0}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
2572:     const/4 p0, 0x0
2574:     return-object p0
```

### E04 HID查询回调进入 c

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/g.smali`

```smali
1196: .method public final n(Ljava/lang/String;Lcom/oplus/ipemanager/btadsorb/ble/c;)V
1197:     .registers 6
...
1230:     if-eqz v0, :cond_27
1232:     invoke-virtual {v0, p1}, Landroid/bluetooth/BluetoothAdapter;->getRemoteDevice(Ljava/lang/String;)Landroid/bluetooth/BluetoothDevice;
1234:     move-result-object p1
1236:     goto :goto_28
1238:     :cond_27
1239:     const/4 p1, 0x0
1241:     :goto_28
1242:     iput-object p1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->l:Landroid/bluetooth/BluetoothDevice;
1244:     invoke-virtual {p0, p1, p2}, Lcom/oplus/ipemanager/btadsorb/ble/g;->m(Landroid/bluetooth/BluetoothDevice;Lcom/oplus/ipemanager/btadsorb/ble/c;)V
...
1145:     invoke-static {}, Landroid/bluetooth/BluetoothAdapter;->getDefaultAdapter()Landroid/bluetooth/BluetoothAdapter;
1147:     move-result-object p1
1149:     new-instance p2, Lcom/oplus/ipemanager/btadsorb/ble/b;
1151:     invoke-direct {p2, p0}, Lcom/oplus/ipemanager/btadsorb/ble/b;-><init>(Lcom/oplus/ipemanager/btadsorb/ble/g;)V
1153:     const/4 v0, 0x4
1155:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
1157:     invoke-virtual {p1, p0, p2, v0}, Landroid/bluetooth/BluetoothAdapter;->getProfileProxy(Landroid/content/Context;Landroid/bluetooth/BluetoothProfile$ServiceListener;I)Z
...
1162:     iget-object p2, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->t:Lf2/d;
1164:     if-eqz p2, :cond_41
1166:     invoke-virtual {p2, p1}, Lf2/d;->b(Landroid/bluetooth/BluetoothDevice;)I
1168:     move-result p1
1170:     invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
1172:     move-result-object v0
1174:     :cond_41
1175:     const-string p1, "getConnectStatus  result  = "
1177:     invoke-static {p1, v0, v3}, Landroidx/recyclerview/widget/c;->u(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;)V
1179:     if-eqz v0, :cond_53
1181:     invoke-virtual {v0}, Ljava/lang/Number;->intValue()I
1183:     move-result p1
1185:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->q:Lcom/oplus/ipemanager/btadsorb/ble/c;
1187:     if-eqz p0, :cond_53
1189:     invoke-interface {p0, p1}, Lcom/oplus/ipemanager/btadsorb/ble/c;->a(I)V
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/k.smali`

```smali
47:     iget v4, p0, Lcom/oplus/ipemanager/btadsorb/ble/k;->a:I
49:     const-string v5, "connectKeyboard status = "
51:     iget-object v6, p0, Lcom/oplus/ipemanager/btadsorb/ble/k;->b:Landroid/bluetooth/BluetoothDevice;
53:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k;->c:Lcom/oplus/ipemanager/btadsorb/ble/g;
55:     packed-switch v4, :pswitch_data_8c
57:     check-cast p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;
...
65:     iget-object v4, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->u:Lcom/oplus/ipemanager/btadsorb/ble/l0;
67:     if-nez v4, :cond_20
69:     goto :goto_22
71:     :cond_20
72:     iput p1, v4, Lcom/oplus/ipemanager/btadsorb/ble/l0;->f:I
74:     :goto_22
75:     if-ne p1, v0, :cond_33
77:     iget-object p1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
79:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->l:Landroid/bluetooth/BluetoothDevice;
81:     invoke-static {p1, v0, v3, v3}, Lm3/b;->n(Landroid/content/Context;Landroid/bluetooth/BluetoothDevice;ZZ)V
83:     invoke-virtual {v6}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
85:     move-result-object p1
87:     invoke-virtual {p0, v1, p1}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->c(Ljava/lang/Integer;Ljava/lang/String;)V
```

### E05 异步笔连接任务

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/k0.smali`

```smali
4831: .method public final c(Ljava/lang/Integer;Ljava/lang/String;)V
4832:     .registers 6
4834:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
4836:     const-string v1, "connectPencil"
4838:     invoke-static {v0, v1}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
4840:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->C:Lk1/a;
4842:     if-eqz v0, :cond_15
4844:     new-instance v1, Landroidx/room/d;
4846:     const/16 v2, 0x8
4848:     invoke-direct {v1, p0, p2, v2, p1}, Landroidx/room/d;-><init>(Ljava/lang/Object;Ljava/lang/Object;ILjava/lang/Object;)V
4850:     invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
```

`classes-smali/androidx/room/d.smali`

```smali
144:     :pswitch_51
145:     check-cast p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;
147:     check-cast v3, Ljava/lang/String;
149:     check-cast v2, Ljava/lang/Integer;
...
203:     invoke-static {v4}, Lcom/oplus/ipemanager/btadsorb/util/w;->a(Landroid/content/Context;)Z
205:     move-result v5
207:     const/4 v6, 0x1
209:     if-eq v5, v6, :cond_a1
211:     invoke-static {v4}, Lcom/oplus/ipemanager/btadsorb/util/w;->Y(Landroid/content/Context;)Z
213:     move-result v0
215:     if-nez v0, :cond_226
217:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->F0()V
219:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/g;->G()V
...
223:     :cond_a1
224:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->f0()Ljava/lang/Boolean;
226:     move-result-object v5
228:     sget-object v7, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;
230:     invoke-static {v5, v7}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
232:     move-result v5
234:     const/4 v7, 0x2
236:     if-eqz v5, :cond_ca
238:     invoke-static {v4}, Lcom/oplus/ipemanager/btadsorb/util/w;->Y(Landroid/content/Context;)Z
240:     move-result v2
242:     if-nez v2, :cond_226
...
294:     if-nez v2, :cond_e2
296:     goto :goto_e8
298:     :cond_e2
299:     invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I
301:     move-result v9
303:     if-eq v9, v6, :cond_106
305:     :goto_e8
306:     if-nez v2, :cond_eb
308:     goto :goto_106
310:     :cond_eb
311:     invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I
313:     move-result v9
315:     if-ne v9, v7, :cond_106
...
323:     goto :goto_f9
325:     :cond_f8
326:     move-object v5, v8
328:     :goto_f9
329:     invoke-static {v5}, Lcom/oplus/ipemanager/btadsorb/util/w;->P(Ljava/lang/String;)Z
331:     move-result v5
333:     if-nez v5, :cond_106
335:     const-string p0, "connectPencil from = "
337:     invoke-static {p0, v2, v1}, Landroidx/recyclerview/widget/c;->u(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;)V
...
509:     invoke-static {}, Lcom/oplus/ipemanager/btadsorb/util/w;->L()Z
511:     move-result v2
513:     const/4 v5, 0x3
515:     if-eqz v2, :cond_1ea
517:     invoke-virtual {p0, v3}, Lcom/oplus/ipemanager/btadsorb/ble/g;->F(Ljava/lang/String;)V
519:     invoke-static {v3}, Lcom/oplus/ipemanager/btadsorb/util/w;->J(Ljava/lang/String;)Z
521:     move-result v2
523:     if-eqz v2, :cond_1c6
525:     if-nez v0, :cond_1ba
527:     goto :goto_1bd
529:     :cond_1ba
530:     const/4 v1, 0x6
532:     iput v1, v0, Lcom/oplus/ipemanager/btadsorb/ble/l0;->e:I
534:     :goto_1bd
535:     new-instance v0, Lcom/oplus/ipemanager/btadsorb/ble/l;
537:     invoke-direct {v0, p0, v7}, Lcom/oplus/ipemanager/btadsorb/ble/l;-><init>(Lcom/oplus/ipemanager/btadsorb/ble/g;I)V
539:     invoke-virtual {p0, v3, v0}, Lcom/oplus/ipemanager/btadsorb/ble/g;->n(Ljava/lang/String;Lcom/oplus/ipemanager/btadsorb/ble/c;)V
...
574:     :goto_1de
575:     const-string/jumbo v0, "startScan"
577:     invoke-static {v1, v0}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
579:     if-eqz v3, :cond_226
581:     invoke-virtual {p0, v3}, Lcom/oplus/ipemanager/btadsorb/ble/g;->I(Ljava/lang/String;)V
583:     goto :goto_226
```

### E06 原生GATT连接

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/l.smali`

```smali
51:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/l;->b:Lcom/oplus/ipemanager/btadsorb/ble/g;
53:     packed-switch v2, :pswitch_data_128
55:     check-cast p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;
57:     iget-object v2, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
59:     invoke-static {v3, p1, v2}, Lcom/oplusos/vfxsdk/doodleengine/b;->j(Ljava/lang/String;ILjava/lang/String;)V
61:     iget-object v2, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->u:Lcom/oplus/ipemanager/btadsorb/ble/l0;
63:     if-nez v2, :cond_1e
65:     goto :goto_20
67:     :cond_1e
68:     iput p1, v2, Lcom/oplus/ipemanager/btadsorb/ble/l0;->f:I
70:     :goto_20
71:     if-eq p1, v8, :cond_36
...
77:     :cond_25
78:     iput v6, v2, Lcom/oplus/ipemanager/btadsorb/ble/l0;->e:I
80:     :goto_27
81:     if-eqz v2, :cond_2b
83:     iget-object v7, v2, Lcom/oplus/ipemanager/btadsorb/ble/l0;->a:Ljava/lang/String;
85:     :cond_2b
86:     invoke-virtual {p0, v7}, Lcom/oplus/ipemanager/btadsorb/ble/g;->x(Ljava/lang/String;)V
...
129:     iget v0, p1, Lcom/oplus/ipemanager/btadsorb/ble/l0;->g:I
131:     if-ne v0, v8, :cond_64
133:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->L0:Ljava/lang/String;
135:     iget-object p1, p1, Lcom/oplus/ipemanager/btadsorb/ble/l0;->a:Ljava/lang/String;
137:     invoke-static {v0, p1}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
139:     move-result p1
141:     if-eqz p1, :cond_64
143:     goto :goto_85
145:     :cond_64
146:     iget-object p1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->u:Lcom/oplus/ipemanager/btadsorb/ble/l0;
148:     if-nez p1, :cond_69
150:     goto :goto_6b
152:     :cond_69
153:     iput v4, p1, Lcom/oplus/ipemanager/btadsorb/ble/l0;->e:I
155:     :goto_6b
156:     iget-object p1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
158:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->l:Landroid/bluetooth/BluetoothDevice;
160:     invoke-static {p1, v0, v1, v1}, Lm3/b;->n(Landroid/content/Context;Landroid/bluetooth/BluetoothDevice;ZZ)V
162:     iget-object p1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->u:Lcom/oplus/ipemanager/btadsorb/ble/l0;
164:     if-eqz p1, :cond_78
166:     iget-object v7, p1, Lcom/oplus/ipemanager/btadsorb/ble/l0;->a:Ljava/lang/String;
168:     :cond_78
169:     invoke-virtual {p0, v7}, Lcom/oplus/ipemanager/btadsorb/ble/g;->b(Ljava/lang/String;)V
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/g.smali`

```smali
961:     iget v0, v1, Lcom/oplus/ipemanager/btadsorb/ble/l0;->g:I
963:     const/4 v3, 0x2
965:     if-ne v0, v3, :cond_3b
967:     goto :goto_42
969:     :cond_3b
970:     const/4 v0, 0x1
972:     if-eqz v1, :cond_43
974:     iget v1, v1, Lcom/oplus/ipemanager/btadsorb/ble/l0;->g:I
976:     if-ne v1, v0, :cond_43
978:     :goto_42
979:     return-void
...
1002:     if-eqz p1, :cond_5d
1004:     iget-object v1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->E:Lcom/oplus/ipemanager/btadsorb/ble/e;
1006:     iget-object v2, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
1008:     invoke-virtual {p1, v2, v0, v1}, Landroid/bluetooth/BluetoothDevice;->connectGatt(Landroid/content/Context;ZLandroid/bluetooth/BluetoothGattCallback;)Landroid/bluetooth/BluetoothGatt;
1010:     move-result-object v2
1012:     :cond_5d
1013:     iput-object v2, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->k:Landroid/bluetooth/BluetoothGatt;
```

### E07 排除实参地址后解绑

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/g.smali`

```smali
424: .method public final F(Ljava/lang/String;)V
425:     .registers 7
427:     invoke-static {p1}, Lcom/oplus/ipemanager/btadsorb/mydevices/net/c;->f0(Ljava/lang/String;)Ljava/lang/String;
429:     move-result-object v0
431:     const-string v1, "removeAllBondPencilExcept  macAddr = "
433:     const-string v2, "BleManager"
435:     invoke-static {v1, v0, v2}, Landroidx/recyclerview/widget/c;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
...
486:     invoke-virtual {v3}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;
488:     move-result-object v4
490:     invoke-static {p0, v4}, Lcom/oplus/ipemanager/btadsorb/util/w;->W(Landroid/content/Context;Ljava/lang/String;)Z
492:     move-result v4
494:     if-eqz v4, :cond_2f
496:     const-string v4, "havePencilBonded true"
498:     invoke-static {v1, v4}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
500:     invoke-static {v3}, Lkotlin/jvm/internal/Intrinsics;->checkNotNull(Ljava/lang/Object;)V
502:     invoke-virtual {v0, v3}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z
...
538:     invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
540:     move-result-object v1
542:     invoke-static {v1}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z
544:     move-result v1
546:     if-nez v1, :cond_60
548:     invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
550:     move-result-object v1
552:     invoke-static {v1, p1}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
554:     move-result v1
556:     if-nez v1, :cond_60
558:     invoke-static {v0}, Lf2/a;->b(Landroid/bluetooth/BluetoothDevice;)Z
```

### E08 厂商通知清全部匹配笔

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/k0.smali`

```smali
326:     const-string v4, "18093046-2a69-11ec-8d3d-0242ac130003"
328:     invoke-static {v4}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;
330:     move-result-object v4
332:     iput-object v4, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->k0:Ljava/util/UUID;
...
5391:     iget-object v4, v1, Lcom/oplus/ipemanager/btadsorb/ble/k0;->k0:Ljava/util/UUID;
5393:     invoke-static {v0, v4}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
5395:     move-result v4
5397:     iget-object v12, v1, Lcom/oplus/ipemanager/btadsorb/ble/k0;->b1:Ljava/util/ArrayList;
5399:     iget-object v13, v1, Lcom/oplus/ipemanager/btadsorb/ble/g;->u:Lcom/oplus/ipemanager/btadsorb/ble/l0;
5401:     const-string v14, "ipe_pencil_battery_level"
5403:     const-string v15, "pencil_sp_battery_level"
5405:     const/16 v10, 0xa
5407:     const-string v8, "DeviceCardDataManager"
5409:     const-string v2, "updateDeviceBatteryAndChargeState"
5411:     if-eqz v4, :cond_75f
5413:     const-string v0, "UUID_INTERFACE_COM_WRITE_CHARACTER"
5415:     invoke-static {v3, v0}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
5417:     invoke-virtual/range {p1 .. p1}, Landroid/bluetooth/BluetoothGattCharacteristic;->getValue()[B
...
5827:     :cond_31b
5828:     const/4 v4, 0x5
5830:     if-eqz v0, :cond_46f
...
6957:     :cond_740
6958:     if-eqz v0, :cond_90c
6960:     invoke-static {v0, v4}, Ljava/util/Arrays;->copyOf([BI)[B
6962:     move-result-object v0
6964:     invoke-static {v0, v6}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V
6966:     if-eqz v0, :cond_90c
6968:     sget-object v2, Lcom/oplus/ipemanager/btadsorb/util/j;->t:[B
6970:     invoke-static {v0, v2}, Ljava/util/Arrays;->equals([B[B)Z
6972:     move-result v0
6974:     if-ne v0, v11, :cond_90c
6976:     const-string v0, "handleLongPressRebootNotify"
6978:     invoke-static {v3, v0}, Lb2/b;->d(Ljava/lang/String;Ljava/lang/String;)V
6980:     const-string v0, ""
6982:     invoke-virtual {v1, v0}, Lcom/oplus/ipemanager/btadsorb/ble/g;->F(Ljava/lang/String;)V
6984:     goto/16 :goto_90c
```

`classes2-smali/com/oplus/ipemanager/btadsorb/util/j.smali`

```smali
208:     new-array v6, v4, [B
210:     fill-array-data v6, :array_1a0
212:     sput-object v6, Lcom/oplus/ipemanager/btadsorb/util/j;->t:[B
...
503:     :array_1a0
504:     .array-data 1
505:         0x2ct
506:         -0x69t
507:         0x1t
508:         0x1t
509:         0x1t
510:     .end array-data
```

### E09 StatusMonitor node入口

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
1250:     :cond_f3
1251:     :goto_f3
1252:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->g:Lcom/oplus/ipemanager/btadsorb/e;
1254:     :cond_f5
1255:     :goto_f5
1256:     return-object v0
```

`classes2-smali/com/oplus/ipemanager/btadsorb/e.smali`

```smali
20:     invoke-direct {p0}, Landroid/os/Binder;-><init>()V
22:     const-string p1, "com.oplus.exsystemservice.ipemanager.IIPeStatusMonitor"
24:     invoke-virtual {p0, p0, p1}, Landroid/os/Binder;->attachInterface(Landroid/os/IInterface;Ljava/lang/String;)V
...
52: .method public final pencilNodeChange(Ljava/lang/String;Ljava/lang/String;)V
53:     .registers 6
55:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/e;->c:Lcom/oplus/ipemanager/btadsorb/CoreService;
57:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->d:Landroid/os/Handler;
59:     if-eqz v0, :cond_f
61:     new-instance v1, Landroidx/room/d;
63:     const/4 v2, 0x7
65:     invoke-direct {v1, p0, p1, v2, p2}, Landroidx/room/d;-><init>(Ljava/lang/Object;Ljava/lang/Object;ILjava/lang/Object;)V
67:     invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
69:     :cond_f
70:     return-void
```

`classes-smali/androidx/room/d.smali`

```smali
654:     :pswitch_227
655:     check-cast p0, Lcom/oplus/ipemanager/btadsorb/CoreService;
657:     check-cast v3, Ljava/lang/String;
659:     check-cast v2, Ljava/lang/String;
661:     sget v0, Lcom/oplus/ipemanager/btadsorb/e;->d:I
663:     invoke-static {p0, v1}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V
665:     sget v0, Lcom/oplus/ipemanager/btadsorb/CoreService;->i:I
667:     invoke-virtual {p0, v2}, Lcom/oplus/ipemanager/btadsorb/CoreService;->b(Ljava/lang/String;)Ljava/lang/String;
669:     move-result-object v0
671:     invoke-virtual {p0, v3, v0}, Lcom/oplus/ipemanager/btadsorb/CoreService;->d(Ljava/lang/String;Ljava/lang/String;)V
673:     return-void
```

### E10 Service node输入

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
1660:     const-string v1, "com.oplus.ipemanager.action.PENCIL_STATUS_CHANGE"
1662:     invoke-virtual {v4, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
1664:     move-result v1
...
1683:     :try_start_93
1684:     invoke-virtual {v0, v9}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
1686:     move-result-object v5
1688:     iput-object v5, v1, Lkotlin/jvm/internal/Ref$ObjectRef;->element:Ljava/lang/Object;
1690:     invoke-virtual {v0, v14}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
1692:     move-result-object v5
1694:     iput-object v5, v4, Lkotlin/jvm/internal/Ref$ObjectRef;->element:Ljava/lang/Object;
1696:     const-string v5, "pencilId"
1698:     invoke-virtual {v0, v5}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
...
1722:     const-string v9, "ipe_pencil_id"
1724:     invoke-static {v5, v9, v0}, Lc2/b;->i(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V
...
1797:     iget-object v2, v7, Lcom/oplus/ipemanager/btadsorb/CoreService;->d:Landroid/os/Handler;
1799:     if-eqz v2, :cond_261
1801:     new-instance v3, Lcom/oplus/ipemanager/btadsorb/a;
1803:     invoke-direct {v3, v4, v1, v0, v7}, Lcom/oplus/ipemanager/btadsorb/a;-><init>(Lkotlin/jvm/internal/Ref$ObjectRef;Lkotlin/jvm/internal/Ref$ObjectRef;ZLcom/oplus/ipemanager/btadsorb/CoreService;)V
1805:     invoke-virtual {v2, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
```

`classes2-smali/com/oplus/ipemanager/btadsorb/a.smali`

```smali
38: .method public final run()V
39:     .registers 8
...
105:     iget-object p0, v1, Lkotlin/jvm/internal/Ref$ObjectRef;->element:Ljava/lang/Object;
107:     check-cast p0, Ljava/lang/String;
109:     iget-object v0, v0, Lkotlin/jvm/internal/Ref$ObjectRef;->element:Ljava/lang/Object;
111:     check-cast v0, Ljava/lang/String;
113:     invoke-virtual {v2, v0}, Lcom/oplus/ipemanager/btadsorb/CoreService;->b(Ljava/lang/String;)Ljava/lang/String;
115:     move-result-object v0
117:     invoke-virtual {v2, p0, v0}, Lcom/oplus/ipemanager/btadsorb/CoreService;->d(Ljava/lang/String;Ljava/lang/String;)V
119:     return-void
120: .end method
```

### E11 rawMac格式

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
57: .method public constructor <init>()V
58:     .registers 3
60:     invoke-direct {p0}, Landroid/app/Service;-><init>()V
62:     const/16 v0, 0xc
64:     iput v0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->a:I
...
303: .method public final b(Ljava/lang/String;)Ljava/lang/String;
304:     .registers 7
306:     invoke-static {p1}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z
308:     move-result v0
310:     if-nez v0, :cond_d1
312:     if-eqz p1, :cond_d1
314:     invoke-virtual {p1}, Ljava/lang/String;->length()I
316:     move-result v0
318:     iget p0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->a:I
320:     if-ne v0, p0, :cond_d1
322:     const-string p0, "000000000000"
324:     invoke-virtual {p1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
326:     move-result p0
328:     if-eqz p0, :cond_1a
...
339:     const/4 v1, 0x2
341:     invoke-virtual {p1, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;
343:     move-result-object v0
345:     const-string v2, "substring(...)"
347:     invoke-static {v0, v2}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V
349:     invoke-virtual {v0}, Ljava/lang/String;->toUpperCase()Ljava/lang/String;
351:     move-result-object v0
353:     const-string v3, "toUpperCase(...)"
355:     invoke-static {v0, v3}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V
357:     invoke-virtual {p0, v0}, Ljava/lang/StringBuffer;->append(Ljava/lang/String;)Ljava/lang/StringBuffer;
359:     const-string v0, ":"
361:     invoke-virtual {p0, v0}, Ljava/lang/StringBuffer;->append(Ljava/lang/String;)Ljava/lang/StringBuffer;
...
491:     :cond_d1
492:     :goto_d1
493:     const-string p0, ""
495:     return-object p0
496: .end method
```

### E12 取吸笔门与主链接合

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
582:     const-string v1, "ipe_pencil_present"
584:     invoke-static {v1, p1}, Li2/b;->b(Ljava/lang/String;Ljava/lang/String;)V
586:     const-string v1, "ipe_pencil_charging_state"
588:     invoke-static {v1, p1}, Li2/b;->b(Ljava/lang/String;Ljava/lang/String;)V
590:     const-string v1, "1"
592:     invoke-static {p1, v1}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
594:     move-result v2
596:     iput-boolean v2, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->Y0:Z
...
637:     invoke-static {v2}, Lcom/oplus/ipemanager/btadsorb/util/w;->a(Landroid/content/Context;)Z
639:     move-result v2
641:     const/4 v4, 0x1
643:     if-eq v2, v4, :cond_74
645:     iget-object p1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
647:     invoke-static {p1}, Lcom/oplus/ipemanager/btadsorb/util/w;->Y(Landroid/content/Context;)Z
649:     move-result p1
651:     if-nez p1, :cond_19b
653:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->F0()V
655:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/g;->G()V
657:     goto/16 :goto_19b
659:     :cond_74
660:     invoke-static {v1, p1}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
662:     move-result v2
664:     if-nez v2, :cond_82
666:     invoke-virtual {p0, p1, p2}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->h0(Ljava/lang/String;Ljava/lang/String;)V
668:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->w0()V
...
673:     invoke-static {p2}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z
675:     move-result v2
677:     if-eqz v2, :cond_91
679:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
681:     const-string p1, "pencilNodeChange invalid macAddr "
683:     invoke-static {p1, p2, p0}, Lcom/oplusos/vfxsdk/doodleengine/b;->k(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
685:     goto/16 :goto_19b
...
948:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/g;->a()V
950:     :cond_190
951:     invoke-virtual {p0, p2}, Lcom/oplus/ipemanager/btadsorb/ble/g;->F(Ljava/lang/String;)V
953:     if-eqz v0, :cond_198
955:     invoke-virtual {v0}, Lcom/oplus/ipemanager/btadsorb/ble/l0;->d()V
957:     :cond_198
958:     invoke-virtual {p0, p1, p2}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->h0(Ljava/lang/String;Ljava/lang/String;)V
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/k0.smali`

```smali
8362:     :goto_3b
8363:     invoke-static {v2, p1}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
8365:     move-result v2
8367:     const-string v6, "pencilNodeChange mConnectTask?.mPresent = "
8369:     if-eqz v2, :cond_47
8371:     invoke-static {v6, p1, v1}, Landroidx/recyclerview/widget/c;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
8373:     return-void
8375:     :cond_47
8376:     if-nez v3, :cond_4a
8378:     goto :goto_4c
8380:     :cond_4a
8381:     iput-object p1, v3, Lcom/oplus/ipemanager/btadsorb/ble/l0;->d:Ljava/lang/String;
...
8432:     :cond_79
8433:     :goto_79
8434:     if-eqz v3, :cond_8b
8436:     iget v0, v3, Lcom/oplus/ipemanager/btadsorb/ble/l0;->g:I
8438:     if-ne v0, v4, :cond_8b
8440:     invoke-virtual {p0, p2}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->d0(Ljava/lang/String;)Z
8442:     move-result v0
8444:     if-nez v0, :cond_8b
8446:     iget p1, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->L:I
8448:     invoke-virtual {p0, p1}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->B0(I)V
...
8509:     :cond_c2
8510:     iput-boolean v5, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H0:Z
8512:     invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
8514:     move-result-object p1
8516:     invoke-virtual {p0, p1, p2}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->c(Ljava/lang/Integer;Ljava/lang/String;)V
```

### E13 原生bond回调与重试

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/PencilBleManager$1.smali`

```smali
151:     invoke-static {v1}, Lcom/oplus/ipemanager/btadsorb/util/w;->P(Ljava/lang/String;)Z
153:     move-result v1
155:     if-nez v1, :cond_6b
157:     invoke-static {v11, v14}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
159:     return-void
...
222:     iget-object v5, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
224:     invoke-static {v5, v4}, Lcom/oplus/ipemanager/btadsorb/util/w;->X(Landroid/content/Context;Ljava/lang/String;)Z
226:     move-result v4
228:     if-eq v4, v8, :cond_ae
...
337:     :cond_fc
338:     :goto_fc
339:     sget-object v1, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;
341:     iput-object v1, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->y:Ljava/lang/Boolean;
343:     iput v10, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->z:I
345:     if-eqz v4, :cond_109
347:     const/16 v1, 0x3f5
349:     invoke-virtual {v4, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
351:     :cond_109
352:     if-eqz v3, :cond_110
354:     invoke-virtual {v3}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
356:     move-result-object v7
358:     goto :goto_111
360:     :cond_110
361:     const/4 v7, 0x0
363:     :goto_111
364:     invoke-virtual {v2, v0, v7}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->c(Ljava/lang/Integer;Ljava/lang/String;)V
...
440:     iget-object v1, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->y:Ljava/lang/Boolean;
442:     sget-object v5, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
444:     invoke-static {v1, v5}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
446:     move-result v1
448:     if-eqz v1, :cond_1a7
450:     iget v1, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->z:I
452:     if-lez v1, :cond_1a7
454:     const-string v1, "android.bluetooth.device.extra.PREVIOUS_BOND_STATE"
456:     const/high16 v5, -0x80000000
458:     invoke-virtual {v0, v1, v5}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I
460:     move-result v0
462:     const/16 v1, 0xb
464:     if-eq v0, v1, :cond_186
466:     if-eq v0, v15, :cond_17c
468:     goto :goto_1a7
470:     :cond_17c
471:     const-string v0, "BOND_NONE user unpair, skip bond retry"
473:     invoke-static {v11, v0}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
475:     sget-object v0, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;
477:     iput-object v0, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->y:Ljava/lang/Boolean;
...
498:     iput-object v0, v2, Lcom/oplus/ipemanager/btadsorb/ble/k0;->J0:Ljava/lang/String;
500:     const/4 v1, 0x0
502:     invoke-static {v1, v0}, Li2/b;->a(ILjava/lang/String;)V
504:     iget v0, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->z:I
506:     add-int/2addr v0, v7
508:     iput v0, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->z:I
510:     if-eqz v4, :cond_51b
512:     const/16 v0, 0x3f0
514:     invoke-virtual {v4, v0}, Landroid/os/Handler;->sendEmptyMessage(I)Z
...
518:     :cond_1a7
519:     :goto_1a7
520:     sget-object v0, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;
522:     iput-object v0, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->y:Ljava/lang/Boolean;
524:     iput v10, v2, Lcom/oplus/ipemanager/btadsorb/ble/g;->z:I
526:     new-instance v0, Landroid/os/Message;
528:     invoke-direct {v0}, Landroid/os/Message;-><init>()V
530:     const/16 v1, 0x3f2
532:     iput v1, v0, Landroid/os/Message;->what:I
534:     if-eqz v3, :cond_1bd
536:     invoke-virtual {v3}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
538:     move-result-object v1
540:     goto :goto_1be
542:     :cond_1bd
543:     const/4 v1, 0x0
545:     :goto_1be
546:     iput-object v1, v0, Landroid/os/Message;->obj:Ljava/lang/Object;
548:     if-eqz v4, :cond_1c5
550:     invoke-virtual {v4, v0}, Landroid/os/Handler;->sendMessage(Landroid/os/Message;)Z
...
581:     const-string v0, "reset same mac BOND_NONE"
583:     invoke-static {v11, v0}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
585:     if-eqz v6, :cond_1ee
587:     invoke-virtual {v6}, Lcom/oplus/ipemanager/btadsorb/ble/l0;->d()V
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/k0.smali`

```smali
13916:     const/16 v8, 0x3f0
13918:     if-ne v7, v8, :cond_656
13920:     iget-object p1, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
13922:     iget v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->z:I
13924:     const-string v1, "MSG_RETRY_BOND  mBondRetryTime= "
13926:     invoke-static {v1, v0, p1}, Lcom/oplusos/vfxsdk/doodleengine/b;->j(Ljava/lang/String;ILjava/lang/String;)V
13928:     sget-boolean p1, Lcom/oplus/ipemanager/btadsorb/util/w;->a:Z
13930:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->l:Landroid/bluetooth/BluetoothDevice;
13932:     invoke-static {p0}, Lcom/oplus/ipemanager/btadsorb/util/w;->b(Landroid/bluetooth/BluetoothDevice;)Ljava/lang/Object;
13934:     goto/16 :goto_8c4
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/l0.smali`

```smali
87: .method public final e()V
88:     .registers 3
90:     const-string v0, "PencilConnectTask"
92:     const-string v1, "resetWithoutMac()"
94:     invoke-static {v0, v1}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
96:     const/4 v0, 0x0
98:     iput-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/l0;->b:Ljava/lang/String;
100:     const/4 v0, 0x0
102:     invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
104:     move-result-object v1
106:     iput-object v1, p0, Lcom/oplus/ipemanager/btadsorb/ble/l0;->c:Ljava/lang/Integer;
108:     const-string v1, "-1"
110:     iput-object v1, p0, Lcom/oplus/ipemanager/btadsorb/ble/l0;->d:Ljava/lang/String;
112:     iput v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/l0;->e:I
114:     iput v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/l0;->f:I
116:     iput v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/l0;->g:I
118:     return-void
```

### E14 面板/发现Binder区别

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
1072:     const-string p1, "com.oplus.ipemanager.btadsorb.DISCOVERY_CONNECT"
1074:     invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
1076:     move-result p1
1078:     if-nez p1, :cond_64
1080:     goto/16 :goto_f3
1082:     :cond_64
1083:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->b:Lcom/oplus/ipemanager/btadsorb/ble/k0;
1085:     if-eqz p0, :cond_f5
1087:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->d1:Lcom/oplus/ipemanager/btadsorb/ble/d0;
...
1132:     const-string p1, "com.oplus.ipemanager.btadsorb.PENCIL_PANEL"
1134:     invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
1136:     move-result p1
1138:     if-nez p1, :cond_99
1140:     goto :goto_f3
1142:     :cond_99
1143:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->b:Lcom/oplus/ipemanager/btadsorb/ble/k0;
1145:     if-eqz p0, :cond_f5
1147:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->Z0:Lcom/oplus/ipemanager/btadsorb/ble/e0;
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/e0.smali`

```smali
23: .method public final connect(Ljava/lang/String;)V
24:     .registers 4
26:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/e0;->d:Lcom/oplus/ipemanager/btadsorb/ble/k0;
28:     if-eqz p1, :cond_14
30:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
32:     const-string v1, "PencilPanelInterface connect"
34:     invoke-static {v0, v1}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
36:     const/4 v0, 0x1
38:     invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
40:     move-result-object v0
42:     invoke-virtual {p0, v0, p1}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->c(Ljava/lang/Integer;Ljava/lang/String;)V
...
518: .method public final removeBond(Ljava/lang/String;)Z
519:     .registers 5
521:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/e0;->d:Lcom/oplus/ipemanager/btadsorb/ble/k0;
523:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
525:     invoke-static {p1}, Lcom/oplus/ipemanager/btadsorb/mydevices/net/c;->f0(Ljava/lang/String;)Ljava/lang/String;
527:     move-result-object v1
529:     const-string v2, "removeBond  mac = "
531:     invoke-static {v2, v1, v0}, Landroidx/recyclerview/widget/c;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
533:     const/4 v0, 0x0
535:     if-eqz p1, :cond_34
537:     iget-object v1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->h:Landroid/bluetooth/BluetoothAdapter;
539:     if-eqz v1, :cond_34
541:     invoke-virtual {v1, p1}, Landroid/bluetooth/BluetoothAdapter;->getRemoteDevice(Ljava/lang/String;)Landroid/bluetooth/BluetoothDevice;
543:     move-result-object p1
545:     if-eqz p1, :cond_34
547:     invoke-static {p1}, Lkotlin/jvm/internal/Intrinsics;->checkNotNull(Ljava/lang/Object;)V
549:     invoke-static {p1}, Lf2/a;->b(Landroid/bluetooth/BluetoothDevice;)Z
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/d0.smali`

```smali
23: .method public final connect(Ljava/lang/String;)V
24:     .registers 5
26:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/d0;->d:Lcom/oplus/ipemanager/btadsorb/ble/k0;
28:     if-eqz p1, :cond_34
30:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
32:     const-string v1, "iDiscoveryConnectInterface connect"
34:     invoke-static {v0, v1}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
36:     invoke-static {}, Lcom/oplus/ipemanager/btadsorb/util/w;->L()Z
38:     move-result v0
40:     const/4 v1, 0x1
42:     if-eqz v0, :cond_1a
44:     invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
46:     move-result-object v0
48:     invoke-virtual {p0, v0, p1}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->c(Ljava/lang/Integer;Ljava/lang/String;)V
50:     goto :goto_34
52:     :cond_1a
53:     const-string v0, "iDiscoveryConnectInterface connect setBluetoothEnable"
55:     iget-object v2, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
...
370: .method public final removeBond(Ljava/lang/String;)Z
371:     .registers 2
373:     const/4 p0, 0x0
375:     return p0
376: .end method
```

### E15 SDK37的直接解绑API

`classes2-smali/f2/a.smali`

```smali
56: .method public static b(Landroid/bluetooth/BluetoothDevice;)Z
57:     .registers 3
59:     invoke-static {}, Lj2/a;->d()Z
61:     move-result v0
63:     if-eqz v0, :cond_b
65:     invoke-virtual {p0}, Landroid/bluetooth/BluetoothDevice;->removeBond()Z
67:     move-result p0
69:     return p0
```

`classes2-smali/j2/a.smali`

```smali
149: .method public static d()Z
150:     .registers 2
152:     sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
154:     const/16 v1, 0x20
156:     if-lt v0, v1, :cond_8
158:     const/4 v0, 0x1
160:     goto :goto_9
162:     :cond_8
163:     const/4 v0, 0x0
165:     :goto_9
166:     return v0
```

### E16 扫描→createBond transport2

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/g.smali`

```smali
602: .method public final I(Ljava/lang/String;)V
603:     .registers 7
...
633:     invoke-static {}, Lcom/oplus/ipemanager/btadsorb/util/w;->L()Z
635:     move-result v1
637:     if-nez v1, :cond_26
639:     return-void
641:     :cond_26
642:     invoke-static {p1}, Lcom/oplus/ipemanager/btadsorb/util/w;->g0(Ljava/lang/String;)Z
644:     move-result v1
646:     if-nez v1, :cond_2d
...
761:     invoke-virtual {p1, v1, v0, v2}, Landroid/bluetooth/le/BluetoothLeScanner;->startScan(Ljava/util/List;Landroid/bluetooth/le/ScanSettings;Landroid/bluetooth/le/ScanCallback;)V
763:     :cond_a2
764:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->C:Lk1/a;
766:     if-eqz p0, :cond_ad
768:     const/16 p1, 0x3ea
770:     const-wide/16 v0, 0x7d0
772:     invoke-virtual {p0, p1, v0, v1}, Landroid/os/Handler;->sendEmptyMessageDelayed(IJ)Z
774:     :cond_ad
...
1021: .method public final d(Ljava/lang/String;)V
1022:     .registers 5
...
1069:     sget-object v0, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
1071:     iput-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->y:Ljava/lang/Boolean;
1073:     invoke-static {p1}, Lcom/oplus/ipemanager/btadsorb/util/w;->b(Landroid/bluetooth/BluetoothDevice;)Ljava/lang/Object;
1075:     return-void
1076: .end method
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/f.smali`

```smali
177:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/f;->b:Landroid/content/Context;
179:     invoke-static {p0, v0}, Lcom/oplus/ipemanager/btadsorb/util/w;->N(Landroid/content/Context;Ljava/lang/String;)Z
181:     move-result p0
183:     if-eqz p0, :cond_bb
...
221:     invoke-virtual {v1}, Lcom/oplus/ipemanager/btadsorb/ble/g;->K()V
223:     iget-object p0, v1, Lcom/oplus/ipemanager/btadsorb/ble/g;->C:Lk1/a;
225:     if-eqz p0, :cond_8c
227:     const/16 v0, 0x3ea
229:     invoke-virtual {p0, v0}, Landroid/os/Handler;->removeMessages(I)V
...
279:     :cond_b8
280:     invoke-virtual {v1, p1}, Lcom/oplus/ipemanager/btadsorb/ble/g;->d(Ljava/lang/String;)V
```

`classes2-smali/com/oplus/ipemanager/btadsorb/util/w.smali`

```smali
2133: .method public static b(Landroid/bluetooth/BluetoothDevice;)Ljava/lang/Object;
2134:     .registers 7
2136:     const-string v0, "createBond transport = 2"
2138:     const-string v1, "IPeManager: Utils"
2140:     invoke-static {v1, v0}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
2142:     :try_start_7
2143:     const-class v0, Landroid/bluetooth/BluetoothDevice;
2145:     const-string v1, "createBond"
...
2157:     invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
2159:     move-result-object v0
2161:     const-string v1, "getMethod(...)"
2163:     invoke-static {v0, v1}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullExpressionValue(Ljava/lang/Object;Ljava/lang/String;)V
2165:     invoke-virtual {v0, v2}, Ljava/lang/reflect/AccessibleObject;->setAccessible(Z)V
2167:     new-array v1, v2, [Ljava/lang/Object;
2169:     const/4 v2, 0x2
2171:     invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
2173:     move-result-object v2
2175:     aput-object v2, v1, v5
2177:     invoke-virtual {v0, p0, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
```

### E17 CONNECT_PENCIL是HID入口

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
1573:     const-string v8, "onStartCommand() getStringExtra failed"
1575:     const-string v9, "present"
1577:     const-class v11, Lcom/oplus/ipemanager/btadsorb/setting/activity/PencilPositionGuideActivity;
1579:     const-string v12, "device_mac_info"
1581:     const-string v13, "1"
1583:     const-string v14, "macAddr"
...
2089:     :sswitch_21c
2090:     const-string v1, "com.oplus.ipemanager.action.CONNECT_PENCIL"
2092:     invoke-virtual {v4, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
2094:     move-result v1
2096:     if-nez v1, :cond_225
2098:     goto :goto_261
2100:     :cond_225
2101:     invoke-virtual {v0, v12}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
2103:     move-result-object v0
2105:     iget-object v1, v7, Lcom/oplus/ipemanager/btadsorb/CoreService;->d:Landroid/os/Handler;
2107:     if-eqz v1, :cond_261
2109:     new-instance v2, Lcom/oplus/ipemanager/btadsorb/c;
2111:     invoke-direct {v2, v7, v0, v3}, Lcom/oplus/ipemanager/btadsorb/c;-><init>(Lcom/oplus/ipemanager/btadsorb/CoreService;Ljava/lang/String;I)V
2113:     invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
```

`classes2-smali/com/oplus/ipemanager/btadsorb/c.smali`

```smali
68:     :pswitch_22
69:     sget v0, Lcom/oplus/ipemanager/btadsorb/CoreService;->i:I
71:     invoke-static {p0, v3}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V
73:     invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
75:     const-string v0, "connectPencil"
77:     invoke-static {v2, v0}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
79:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->b:Lcom/oplus/ipemanager/btadsorb/ble/k0;
81:     if-eqz p0, :cond_36
83:     invoke-virtual {p0, v1}, Lcom/oplus/ipemanager/btadsorb/ble/g;->x(Ljava/lang/String;)V
85:     :cond_36
86:     return-void
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/g.smali`

```smali
1487: .method public final x(Ljava/lang/String;)V
1488:     .registers 5
...
1530:     :goto_26
1531:     iput-object p1, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->l:Landroid/bluetooth/BluetoothDevice;
1533:     invoke-virtual {p0, p1}, Lcom/oplus/ipemanager/btadsorb/ble/g;->w(Landroid/bluetooth/BluetoothDevice;)V
1535:     return-void
```

### E18 BOOT已配对处理

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
498: .method public final c()V
499:     .registers 3
501:     const-string v0, "CoreService"
503:     const-string v1, "pencilBondedWhenBoot"
505:     invoke-static {v0, v1}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
507:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->b:Lcom/oplus/ipemanager/btadsorb/ble/k0;
509:     if-eqz p0, :cond_28
511:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H:Ljava/lang/String;
513:     invoke-static {v0, v1}, Lb2/b;->d(Ljava/lang/String;Ljava/lang/String;)V
515:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->Q0()V
517:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
519:     invoke-static {v0}, Lcom/oplus/ipemanager/btadsorb/util/w;->e(Landroid/content/Context;)Landroid/bluetooth/BluetoothDevice;
521:     move-result-object v0
523:     if-nez v0, :cond_1c
525:     goto :goto_28
527:     :cond_1c
528:     invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;
530:     move-result-object v0
532:     const/4 v1, 0x2
534:     invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
536:     move-result-object v1
538:     invoke-virtual {p0, v1, v0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->c(Ljava/lang/Integer;Ljava/lang/String;)V
540:     :cond_28
541:     :goto_28
542:     return-void
543: .end method
...
2117:     :sswitch_236
2118:     const-string v0, "com.oplus.ipemanager.action.PENCIL_BONDED_WHEN_BOOT"
2120:     invoke-virtual {v4, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
2122:     move-result v0
2124:     if-nez v0, :cond_23f
2126:     goto :goto_261
2128:     :cond_23f
2129:     iget-object v0, v7, Lcom/oplus/ipemanager/btadsorb/CoreService;->d:Landroid/os/Handler;
2131:     if-eqz v0, :cond_261
2133:     new-instance v1, Lcom/oplus/ipemanager/btadsorb/b;
2135:     invoke-direct {v1, v7, v3}, Lcom/oplus/ipemanager/btadsorb/b;-><init>(Lcom/oplus/ipemanager/btadsorb/CoreService;I)V
2137:     invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
```

`classes2-smali/com/oplus/ipemanager/btadsorb/e.smali`

```smali
31: .method public final pencilBondedWhenBoot()V
32:     .registers 4
34:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/e;->c:Lcom/oplus/ipemanager/btadsorb/CoreService;
36:     iget-object v0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->d:Landroid/os/Handler;
38:     if-eqz v0, :cond_f
40:     new-instance v1, Lcom/oplus/ipemanager/btadsorb/b;
42:     const/4 v2, 0x2
44:     invoke-direct {v1, p0, v2}, Lcom/oplus/ipemanager/btadsorb/b;-><init>(Lcom/oplus/ipemanager/btadsorb/CoreService;I)V
46:     invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
48:     :cond_f
49:     return-void
```

### E19 OAF笔分支

`classes2-smali/com/oplus/ipemanager/btadsorb/CoreService.smali`

```smali
1831:     const-string v1, "pen"
1833:     iput-object v1, v4, Lkotlin/jvm/internal/Ref$ObjectRef;->element:Ljava/lang/Object;
...
1850:     if-eqz v0, :cond_13d
1852:     const-string v1, "deviceType"
1854:     invoke-virtual {v0, v1}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
1856:     move-result-object v3
1858:     goto :goto_13e
1860:     :cond_13d
1861:     const/4 v3, 0x0
1863:     :goto_13e
1864:     iput-object v3, v4, Lkotlin/jvm/internal/Ref$ObjectRef;->element:Ljava/lang/Object;
```

`classes-smali/androidx/work/impl/c.smali`

```smali
398:     :cond_15c
399:     iget-object v0, v0, Lkotlin/jvm/internal/Ref$ObjectRef;->element:Ljava/lang/Object;
401:     check-cast v0, Ljava/lang/String;
403:     if-eqz v0, :cond_1fb
405:     invoke-static {v0}, Lkotlin/text/StringsKt__StringsKt;->trim(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;
407:     move-result-object v0
409:     invoke-virtual {v0}, Ljava/lang/Object;->toString()Ljava/lang/String;
411:     move-result-object v0
413:     if-eqz v0, :cond_1fb
415:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/CoreService;->b:Lcom/oplus/ipemanager/btadsorb/ble/k0;
417:     if-eqz p0, :cond_1fb
...
470:     :cond_1a4
471:     iget-object v2, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
473:     invoke-static {v2}, Lcom/oplus/ipemanager/btadsorb/util/w;->a(Landroid/content/Context;)Z
475:     move-result v6
477:     if-nez v6, :cond_1b9
479:     invoke-static {v2}, Lcom/oplus/ipemanager/btadsorb/util/w;->Y(Landroid/content/Context;)Z
481:     move-result v0
483:     if-nez v0, :cond_1fb
485:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->F0()V
487:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/g;->G()V
489:     goto :goto_1fb
491:     :cond_1b9
492:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->f0()Ljava/lang/Boolean;
494:     move-result-object v6
496:     sget-object v7, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;
498:     invoke-static {v6, v7}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
500:     move-result v6
502:     if-eqz v6, :cond_1d4
504:     iput-object v0, p0, Lcom/oplus/ipemanager/btadsorb/ble/k0;->L0:Ljava/lang/String;
506:     invoke-static {v2}, Lcom/oplus/ipemanager/btadsorb/util/w;->Y(Landroid/content/Context;)Z
508:     move-result v0
510:     if-nez v0, :cond_1fb
512:     invoke-static {v5, v3}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
514:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->H0()V
...
518:     :cond_1d4
519:     invoke-static {v0}, Lcom/oplus/ipemanager/btadsorb/util/w;->J(Ljava/lang/String;)Z
521:     move-result v2
523:     if-eqz v2, :cond_1ea
525:     if-eqz v1, :cond_1e1
527:     iget v2, v1, Lcom/oplus/ipemanager/btadsorb/ble/l0;->g:I
529:     if-ne v2, v4, :cond_1e1
531:     goto :goto_1ea
533:     :cond_1e1
534:     const/4 v1, 0x3
536:     invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
538:     move-result-object v1
540:     invoke-virtual {p0, v1, v0}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->c(Ljava/lang/Integer;Ljava/lang/String;)V
542:     goto :goto_1fb
544:     :cond_1ea
545:     :goto_1ea
546:     if-eqz v1, :cond_1ef
548:     iget-object v1, v1, Lcom/oplus/ipemanager/btadsorb/ble/l0;->a:Ljava/lang/String;
550:     goto :goto_1f0
552:     :cond_1ef
553:     const/4 v1, 0x0
555:     :goto_1f0
556:     invoke-static {v1, v0}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
558:     move-result v1
560:     if-nez v1, :cond_1fb
562:     const-string v1, "OAF"
564:     invoke-virtual {p0, v0, v1}, Lcom/oplus/ipemanager/btadsorb/ble/k0;->g0(Ljava/lang/String;Ljava/lang/String;)V
```

### E20 名称/声明门

`classes2-smali/com/oplus/ipemanager/btadsorb/util/w.smali`

```smali
28:     const-string v5, "OnePlus Stylo R"
30:     const-string v6, "OPPO Pencil 2 Pro"
32:     const-string v0, "OPPO Pencil"
34:     const-string v1, "OnePlus Stylo"
36:     const-string v2, "realme Pencil"
38:     const-string v3, "OPPO Pencil 2"
40:     const-string v4, "OnePlus Pencil"
42:     const-string v7, "OnePlus Pencil Pro"
44:     const-string v8, "OnePlus Stylo 2"
46:     filled-new-array/range {v0 .. v8}, [Ljava/lang/String;
...
50:     invoke-static {}, Lcom/oplus/ipemanager/btadsorb/util/h;->d()Ljava/util/List;
52:     move-result-object v1
54:     const/4 v2, 0x0
56:     if-eqz v1, :cond_27
58:     new-array v3, v2, [Ljava/lang/String;
60:     invoke-interface {v1, v3}, Ljava/util/Collection;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;
62:     move-result-object v1
64:     check-cast v1, [Ljava/lang/String;
66:     if-nez v1, :cond_29
68:     :cond_27
69:     new-array v1, v2, [Ljava/lang/String;
71:     :cond_29
72:     invoke-static {v1}, Lkotlin/collections/ArraysKt___ArraysKt;->distinct([Ljava/lang/Object;)Ljava/util/List;
74:     move-result-object v1
76:     invoke-static {v0, v1}, Lkotlin/collections/ArraysKt___ArraysJvmKt;->plus([Ljava/lang/Object;Ljava/util/Collection;)[Ljava/lang/Object;
78:     move-result-object v0
80:     check-cast v0, [Ljava/lang/String;
82:     sput-object v0, Lcom/oplus/ipemanager/btadsorb/util/w;->b:[Ljava/lang/String;
...
1609:     sget p0, Lcom/oplus/ipemanager/btadsorb/util/w;->f:I
1611:     const/4 v1, 0x1
1613:     if-ne p0, v1, :cond_2c
1615:     const-string p0, "realme Pencil"
1617:     invoke-static {p0, p1}, Lkotlin/jvm/internal/Intrinsics;->areEqual(Ljava/lang/Object;Ljava/lang/Object;)Z
1619:     move-result p0
1621:     goto :goto_32
1623:     :cond_2c
1624:     sget-object p0, Lcom/oplus/ipemanager/btadsorb/util/w;->b:[Ljava/lang/String;
1626:     invoke-static {p0, p1}, Lkotlin/collections/ArraysKt___ArraysKt;->contains([Ljava/lang/Object;Ljava/lang/Object;)Z
1628:     move-result p0
1630:     :goto_32
1631:     const-string p1, "isPencilDeviceNameMatched matched = "
1633:     invoke-static {p1, p0, v0}, La0/a;->x(Ljava/lang/String;ZLjava/lang/String;)V
1635:     return p0
```

`classes2-smali/com/oplus/ipemanager/btadsorb/ble/k0.smali`

```smali
7575: .method public final f0()Ljava/lang/Boolean;
7576:     .registers 3
7578:     const/4 v0, 0x0
7580:     iget-object p0, p0, Lcom/oplus/ipemanager/btadsorb/ble/g;->a:Landroid/content/Context;
7582:     const-string v1, "user_notice_dialog_show"
7584:     invoke-static {p0, v1, v0}, Lc2/b;->b(Landroid/content/Context;Ljava/lang/String;Z)Z
7586:     move-result p0
7588:     invoke-static {p0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;
7590:     move-result-object p0
7592:     return-object p0
7593: .end method
```

### E21 KeyboardRebondHelper候选

`classes-smali/androidx/constraintlayout/helper/widget/a.smali`

```smali
320:     :pswitch_10f
321:     check-cast p0, Landroid/bluetooth/BluetoothDevice;
323:     const-string v0, "$it"
325:     invoke-static {p0, v0}, Lkotlin/jvm/internal/Intrinsics;->checkNotNullParameter(Ljava/lang/Object;Ljava/lang/String;)V
327:     const-string v0, "KeyboardManager"
329:     const-string/jumbo v2, "start reBond"
331:     invoke-static {v0, v2}, Lb2/b;->a(Ljava/lang/String;Ljava/lang/String;)V
333:     sget-object v0, Lcom/oplus/ipemanager/btadsorb/keyboard/f;->o:Lcom/oplus/ipemanager/btadsorb/ota/h;
335:     new-instance v0, Lcom/oplus/ipemanager/btadsorb/util/b;
337:     invoke-direct {v0, p0}, Lcom/oplus/ipemanager/btadsorb/util/b;-><init>(Landroid/bluetooth/BluetoothDevice;)V
...
357:     :cond_137
358:     invoke-virtual {p0}, Landroid/bluetooth/BluetoothDevice;->getBondState()I
360:     move-result v2
362:     const/16 v5, 0xc
364:     if-ne v2, v5, :cond_159
366:     const-string v2, "device is bonded, removeBond"
368:     invoke-static {v4, v2}, Lb2/b;->d(Ljava/lang/String;Ljava/lang/String;)V
370:     iput-boolean v1, v0, Lcom/oplus/ipemanager/btadsorb/util/b;->b:Z
372:     const-string v0, "removeBond failed"
374:     const-string v1, "BluetoothRebondHelper"
376:     :try_start_14a
377:     invoke-static {p0}, Lf2/a;->b(Landroid/bluetooth/BluetoothDevice;)Z
```

`classes2-smali/com/oplus/ipemanager/btadsorb/util/BluetoothRebondHelper$registerBondReceiver$1.smali`

```smali
150:     if-eqz p2, :cond_b8
152:     const/16 p1, 0xa
154:     if-ne v0, p1, :cond_7b
156:     const-string p1, "Unbond success"
158:     invoke-static {v1, p1}, Lb2/b;->d(Ljava/lang/String;Ljava/lang/String;)V
160:     const/4 p1, 0x0
162:     iput-boolean p1, p0, Lcom/oplus/ipemanager/btadsorb/util/b;->b:Z
164:     new-instance p2, Lcom/oplus/ipemanager/btadsorb/util/a;
166:     invoke-direct {p2, p0, p1}, Lcom/oplus/ipemanager/btadsorb/util/a;-><init>(Lcom/oplus/ipemanager/btadsorb/util/b;I)V
168:     invoke-virtual {v2, p2, v6, v7}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
...
249:     sget-object p1, Lcom/oplus/ipemanager/btadsorb/mydevices/net/c;->g:Landroid/content/Context;
251:     if-eqz p1, :cond_d7
253:     const-string p2, "sp_keyboard_rebonding"
255:     invoke-static {p1, p2, v8}, Lc2/b;->f(Landroid/content/Context;Ljava/lang/String;Z)V
257:     :cond_d7
258:     invoke-virtual {p0}, Lcom/oplus/ipemanager/btadsorb/util/b;->b()V
```

报告生成时间（Asia/Shanghai）：2026-11-17T11:28:15+08:00
