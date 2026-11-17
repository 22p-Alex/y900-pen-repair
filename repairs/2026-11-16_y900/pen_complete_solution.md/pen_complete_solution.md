这套方案已恢复本机手写笔连接、原生电量弹窗和书写振动，并通过一次完整重启后的物理验收。本文汇总现有模块内容、修复逻辑、实际证据及恢复入口，不执行新的设备操作。

适用设备是 Lenovo Y900 / TB522FU，移植 ColorOS 17（OPD2511，SDK 37，sun 平台），目标笔是 Lenovo Tab Pen Pro 2。已部署并验收的笔模块版本为 `pen_controller 1.0.14-boot-argv`，versionCode `38`。模块按本机 ROM、面板、应用版本及笔身份做校验。

1. 方案组成

| 组件 | 作用 | 运行方式 |
| --- | --- | --- |
| KernelSU 模块 `pen_controller` | 启动控制器、保持模块所有权、配置适配器、管理固件覆盖与旧服务交接 | 开机自动启动 |
| `controller.dex` / `ControllerDaemon` | 处理磁吸及笔状态、集中管理反馈 GATT 和应用反馈请求、协调输入及手势 | 一个常驻控制器 |
| 两个 `InputReader` | 分别读取笔尖和笔身手势输入 | 两个职责不同的读取进程 |
| `adapter.apk` / `local.penfix.compat` | 原生笔管理、官方笔记、Goodnotes、抖音的应用适配 | 由 Vector 注入对应应用进程 |
| `NativeBridge` | 在原生笔 BLE 服务内同步连接、电量和吸附状态，调用原生卡片 | 原生服务内的适配逻辑，不创建额外 GATT 客户端 |
| `boot-events.dex` 与 `recover-native-boot.sh` | 监听启动阶段事件、判断身份初始化失败、在证据充分时恢复 BLE 服务 | 临时观察器，就绪或期限到达后退出 |
| 原厂触控固件覆盖 | 为对应 Novatek 面板提供 TB522FU 原厂 `38_new` 固件 `0x14` | 有校验及所有权记录的 bind mount |

依赖是 KernelSU、Zygisk Next 与 Vector 运行层，以及对应原生笔管理应用。`pen_controller` 与 `local.penfix.compat` 是同一方案的不同部分，缺少其中一个会缺失功能。

适配器当前保存的 Vector 作用域为：`com.coloros.note`、`com.goodnotesapp`、`com.oplus.ipemanager`、`com.ss.android.ugc.aweme`，均为用户 0。启动脚本按 APK 哈希核对安装，并设置这组作用域。

应用通过本机反馈协议向控制器提交请求；控制器统一安排笔端反馈，减少多个发送者争用。原生状态桥接读取现有蓝牙电量缓存，日志明确为 `no_gatt_client=true`。书写反馈有所有权及期限，结束书写、退出页面或丢失有效条件时释放，避免持续振动。

2. 模块包含的功能

| 功能 | 当前方案内容 |
| --- | --- |
| 连接与磁吸状态 | 协调平板输入、磁吸状态、蓝牙连接和原生笔服务；原生电量缓存保留 |
| 原生电量弹窗 | 将真实电量及连接状态同步到原生笔管理，按吸附、亮屏和连接条件调用原生卡片 |
| 官方笔记反馈 | 对应不同书写工具的反馈；笔尾贴屏擦除跟随笔记里选定的橡皮模式，结束后恢复原工具状态 |
| Goodnotes 反馈 | 映射其笔型、声音、振动请求到统一笔端反馈，尊重应用内的选择；代码记录 18 项映射契约 |
| 原生设置页 | 提供书写声音、书写振动、1–5 级反馈强度、笔身操作及抖音控制开关；已有明确设置值保留 |
| 笔身手势 | 读取原生输入，并按 `gestures.conf` 分发；有去重窗口 |
| 抖音遥控 | 在支持的视频播放页，上滑下一条、下滑上一条，可反转方向；对直播、评论覆盖层及不适配页面有条件检查 |
| 笔信息页 | 显示此前从真实 Device Information Service 读得的固件、硬件和制造商信息；打开页面只读取保存的快照 |

保存的手势配置为：单击切橡皮、双击切回上一支，长按/上滑/快捏配置为随心圈，下滑配置为调色盘；离屏笔帽不绑定动作，笔尾擦除作用于贴屏通路。抖音视频页的翻页规则由视频适配处理。

触控固件 `0x14` 属于平板触控侧。笔信息页保存的笔端固件为 `PARKER-V3 V1.38`、硬件 `PARKER-V3`、制造商 `MAXEYE`，读取日期为 2026-11-11；这两类固件不能混为一次笔端升级。

以上功能范围来自实际 APK、脚本和配置；2026-11-16 的新增物理验收覆盖连接、电量弹窗和振动，并未在该轮重新逐项测试所有手势、页面和笔型。

3. 重启后失效的原因

已记录的失败链是：开机时配对未稳定，原生桥接先执行笔身份校验，得到 `Pen identity mismatch`，因此没有生成本次进程的 READY；之后蓝牙恢复连接，原生桥接仍留在初始化失败状态。

2026-11-14 的恢复是在确认配对稳定后，只 TERM 准确的 `com.oplus.ipemanager:ble`，由系统绑定重新启动服务。随后原生 READY、电量读取和 Goodnotes GATT 写入均成功，用户确认电量弹窗及振动恢复。

2026-11-16 又发现自动恢复 helper 的进程校验存在错误：它把 `/proc/PID/cmdline` 中的 NUL 全部转成空格，却只接受名称后恰好一个空格。实机合法进程名后有 75 个 NUL，于是被误判为 `native_process_unproven`。

合法字节串可以写成：

\[
A=\operatorname{bytes}(\texttt{com.oplus.ipemanager:ble})\Vert\texttt{NUL}^{n},\qquad n\ge1.
\]

新版逐字节验证准确的 argv[0]，随后只允许 NUL 填充；仍拒绝错误名称、额外非空参数、名称内空格和缺少终止符。最新安装仅更改 `recover-native-boot.sh` 与 `module.prop`。

关闭 USB 调试后重启，是当时故障发生的场景。现有证据定位到配对/初始化时序及 helper 校验问题；运行与恢复逻辑在设备本地执行，不依赖 ADB 或电脑连接。

4. 开机自动恢复如何运行

观察器先注册蓝牙和文件事件，再做一次当前状态检查，覆盖监听建立之前已完成的连接。蓝牙开关、目标笔配对/连接/名称变化、原生 READY/BOOT_ERROR 及 Controller 状态变化都可以触发检查。密集事件合并，检查串行执行。

允许恢复的条件可以概括为：

\[
R=I\land L\land P\land B,
\]

其中 I 是当前启动边界后的身份初始化错误，L 是归属于当前 Controller 的已连接状态，P 是准确进程及 boot/PID/starttime/日志归属有效，B 是蓝牙已开启。条件不足时等待相关事件。

证据成立后才考虑以下工程等待边界：

\[
t_{\mathrm{due}}=\max\left(t_{\mathrm{Controller}}+45\,\mathrm{s},\ t_{\mathrm{error}}+15\,\mathrm{s},\ t_{\mathrm{last\ TERM}}+20\,\mathrm{s}\right).
\]

未发生过 TERM 时不使用第三项。这些是脚本的保守工程参数，不是蓝牙协议规定的时间。

恢复只向准确的 BLE 进程发送 TERM，同一 PID/starttime 不重复，每个有效启动归属最多两次；信号后仅安排一次 1 秒状态快照。旧 boot、旧 PID 文件或历史 READY 不授权恢复。蓝牙关闭时尊重用户开关。

观察器在确认 READY、失去有效归属或约 180 秒期限到达后退出，没有周期性查询和 WakeLock。这里说的是新增开机恢复观察器；正常笔控制器和输入读取仍按各自职责运行。

5. 持久化、旧服务与触控固件

模块的 `service.sh` 在本地开机流程中启动，设置 Android 命令 PATH 并使用 KernelSU BusyBox。launcher 和控制器所有权防止重复实例，运行失败时有已有 fallback/退出逻辑。

统一桥接工作时，旧 `c17fix_penpot`、旧 nativeui/Lenovo bridge 注入和旧 Hall/haptic 控制路径按所有权管理，避免与统一控制器同时运行。原生准备完成后交接旧 Hall；模块退出时通过对应恢复脚本归还自己停止的服务。

原厂触控固件只对匹配的平台、面板和源/目标 SHA-256 执行覆盖，记录 boot ID 及 mount ID；恢复时核对这些记录，只撤回自己拥有的挂载。固件文件覆盖随正常触控加载路径使用。

`bqrinspect` 已于 2026-11-16 15:05:17 备份并卸载。它只记录最多 20 个成功报文样本，其他修复模块没有引用它。`local.romcompat.bqr` 的报文解析兼容功能继续保留，属于另一项蓝牙兼容修复。

6. 验收与后台占用

| 检查 | 已取得的结果 |
| --- | --- |
| 事件恢复初版 | 15 个 shell 场景及 41 个 Java 调度/协议断言通过，另有真实接收器、FileObserver 和进程组清理验证 |
| 最新 argv 修正 | 19 项本地回归通过，包括真实 75-NUL 样本、错误名称和额外参数拒绝、旧 boot/PID、两次预算及只读 probe |
| 实机含错恢复 | 一次 TERM 后约 851 ms 出现新原生 READY，连接状态和电量查询恢复，反馈帧得到 WRITE_OK |
| 整机重启验收 | 2026-11-16 14:48:43 发起重启；25.518 秒原生自动 READY，27.154 秒观察器退出，零 TERM 补救 |
| 用户物理验证 | 重启后取下、吸附和书写，用户确认连接、电量弹窗和振动均正常；有两次非零反馈帧成功写入 |
| 卸载 bqrinspect 后 | 蓝牙与笔桥接 PID/starttime 未变，其他 Vector 状态及笔作用域一致，没有新增崩溃 |

最近的 2026-11-16 B站播放场景中，381.67 秒进程窗口的 ControllerDaemon 自身 CPU 约 0.82% 单核，两个 InputReader 各约 0.01%。这表示一个核为 100% 的软件计时，不是电池耗电百分比。

2026-11-14 的另一组后台短测未发现重复控制器、孤立读取器、持续句柄增长或笔模块持有的长期 framework 唤醒锁。该窗口新增模块进程常驻 PSS 合计约 89.8 MiB；原生 BLE 另列。它是历史短窗内存数据。

现有测量不支持给手写笔模块分配精确瓦数，也没有证明删除采样器能明显改善整机续航。配对密钥丢失的内部调用原因仍未定位；已验证的是初始化失败后的恢复，以及一次完整重启后的功能正常。

7. 排查与回滚入口

发生类似故障时，应重新读取本次 boot ID、Controller PID/starttime、原生 BLE 进程和启动前日志边界，检查当前 READY、连接状态、Vector 模块和四个应用作用域。旧日志里的错误与旧 PID 文件不能直接代表当前故障。

helper 的只读接口是：

```sh
/data/adb/ksu/bin/busybox sh /data/adb/modules/pen_controller/recover-native-boot.sh --probe OWNER_PID
```

`OWNER_PID` 必须使用当前控制器 PID。这是设备 root shell 内的诊断命令；probe 不写恢复状态，不发信号。未来复现不应直接沿用历史安装脚本绑定的 boot ID 与 PID。

只撤回 2026-11-16 的两文件 argv 修正，可在设备上按已保存的回滚入口执行：

```sh
su -c 'sh /data/adb/pen_controller_boot_argv/20261116_143636/rollback.sh'
```

该脚本要求当前两个文件仍是本次安装的精确哈希，然后恢复旧 helper 与版本；它不表示卸载整套笔方案。完整模块备份保存于下方链接的 `module_before.tar`，其中是 argv 修正前的 1.0.13 版本；重建 1.0.14 还需对应的新 helper 和版本记录。

原事件恢复部署的回滚入口及整套桥接的旧方案恢复入口各有独立所有权/路径校验，详见相应记录；本文未运行任何回滚。

证据与来源：

- [本机功能模块备份及脚本](</Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_boot_argv/evidence/module_before.tar>)：本文模块表、服务交接、固件覆盖及手势配置的来源。
- [适配 APK 完整 DEX](</Users/22p/Documents/ChatGPT/Andriod-archive/diagnostics/2026-11-16_y900/module_redundancy/evidence/apks/local.penfix.compat.dex.txt>)：原生状态、笔记、Goodnotes、设置页、抖音及信息页的代码依据。
- [首次功能恢复及事件补丁部署](</Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-14_y900/pen_reboot_38919/repair_notes.md>)。
- [事件 helper、等待公式与权限条件](</Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-14_y900/pen_boot_recovery/README.md>)。
- [最新 argv 修正及回滚](</Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_boot_argv/README.md>)、[实际修正脚本](</Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_boot_argv/patched/recover-native-boot.sh>)。
- [完整重启物理验收](</Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-16_y900/pen_reboot_validation/20261116_144843/report.md>)。
- [最近进程 CPU 实测](</Users/22p/Documents/ChatGPT/Andriod-archive/diagnostics/2026-11-16_y900/current_component_power_1630/report.md>)、[历史后台与内存检查](</Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-14_y900/pen_background_check_38919/report.md>)。
- [bqrinspect 清理与恢复](</Users/22p/Documents/ChatGPT/Andriod-archive/repairs/2026-11-16_y900/bqrinspect_cleanup/README.md>)。

`/proc/PID/cmdline` 的 NUL 分隔语义见 Linux [proc_pid_cmdline(5)](https://man7.org/linux/man-pages/man5/proc_pid_cmdline.5.html)，CPU、PSS 口径见 [Linux /proc 文档](https://docs.kernel.org/filesystems/proc.html)。设备故障和实际效果以本地代码、日志和用户物理验收为依据。
