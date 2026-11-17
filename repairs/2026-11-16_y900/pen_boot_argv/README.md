本次已恢复笔连接状态、原生电量弹窗和振动，并完成一次整机重启验收；用户在重启后再次取下、吸附及书写，确认三项都正常。修正已安装为 `pen_controller 1.0.14-boot-argv`，versionCode `38`。时间均为 2026-11-16、Asia/Shanghai；设备 TB522FU / OPD2511，本轮通过有线 ADB `HA2Q67G1`（默认服务端 5037）操作。

故障由两个连续环节构成。开机蓝牙日志在 12:07:44 报配对密钥缺失并移除旧记录，12:08:00 配对失败，12:10:34 完成重配。原生桥接在开机后 30.209 秒执行身份校验，此时配对尚未稳定，写入 `BOOT_ERROR IllegalStateException Pen identity mismatch`，没有写入本次进程的 READY。PID 文件仍记录旧启动的 6645，实际 BLE 服务是 11668。

开机恢复观察器正常注册了蓝牙接收器及文件监听，也收到 Controller 与状态文件事件，但每次都返回 `native_process_unproven`，最终在开机后 211.050 秒退出。只读 shell 跟踪确定，拒绝发生在完整命令行字符串比较：旧脚本把全部 NUL 转成空格，然后要求名称后恰好有一个空格。真实 `/proc/11668/cmdline` 有 99 字节，包括 24 字节的准确名称及 75 个 NUL；旧判断因此不成立。蓝牙已经连上以后，恢复脚本仍无法重绑初始化失败的原生服务。

用字节串表示，合法进程命令行为

\[
A=\operatorname{bytes}(\texttt{com.oplus.ipemanager:ble})\Vert 0^n,\qquad n\ge1.
\]

旧脚本实际只接受 \(n=1\)，本机样本为 \(n=75\)。修正按字节检查准确的 argv[0]，其后只允许 NUL，因此不会接受第二个非空参数、空格参数、名称前后空格、缺少终止符或错误名称。进程唯一性、boot ID、PID/starttime、启动前日志边界、身份错误与已连接状态证据，以及最多两次 TERM 的预算均保留。

只更新 `recover-native-boot.sh` 和 `module.prop`。原 `service.sh`、`controller.dex`、`adapter.apk`、`boot-events.dex`、`retire-hall.sh` 的实机 SHA-256 均与完整模块备份一致。原事件调度器依然只在模块启动后最多 180 秒内观察，达到 READY 后退出，没有新增常驻轮询。

验收包含 19 项本地测试：复用原 15 项恢复场景，并增加真实 75-NUL 样本的旧版失败/新版成功对照、不同填充长度、非空额外参数与错误名称拒绝、修正脚本语法。原有测试继续覆盖启动凭据、旧 boot、PID 复用、蓝牙关闭、并发预算、两次上限、冷却及只读 probe。实机安装后先执行只读 probe，正确读到 `error_ms=30209`，不再误报无法确认进程。

随后以原 Controller 8465、本次启动前 checkpoint 运行正式有界观察器。它只 TERM 一次准确的 BLE 11668；系统绑定启动 13546，在 TERM 后 851 ms 出现 `READY version=1.0 unified pid=13546`，原生电量查询为 100%、连接状态为 2。观察器完成交接并退出，全程约 1.921 秒、两次决策。Controller 及两个输入读取进程保持原实例。蓝牙确认 LE 链路加密已连接，HOGP 状态为 2。

用户实际测试后，日志记录两次 `NATIVE_REQUEST battery=100`；Goodnotes 的非零反馈帧 `[36, 5, 1, 1]` 收到 GATT `WRITE_OK`，停止后零帧及 CCCD 恢复完成。用户明确回复“连接、弹窗和振动都恢复了”。最终进程快照中没有遗留恢复观察器。

随后按用户要求在 14:48:43 执行一次整机重启。新 boot ID 为 `5e3145bc-e166-47e0-a341-c205b8104d1c`，Controller 8583/starttime 1895，BLE 11345。原生服务在开机后 25.518 秒自动 READY，事件观察器一次检查完成交接，在 27.154 秒退出，重试次数为 0。原配对保留，蓝牙配对事件和崩溃次数均为 0，LE 加密链路及 HOGP 已连接。重启后用户物理测试触发原生电量弹窗和两次非零反馈帧的成功写入，用户确认“连接、弹窗和振动都正常”。因此本次整机重启后的自动就绪及功能验收已通过。

这次启动没有再次触发身份校验错误，因此没有执行 TERM 补救分支；该分支的含错实机恢复和真实 argv 回归证据见前述记录。开机配对密钥缺失的内部调用仍未定位。本结论覆盖这次完整重启与物理验证，不承诺所有未来配对故障都能恢复。

本地证据：

- [启动前快照、只读跟踪及实际取放后的日志](/Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-16_y900/pen_bluetooth_restart_1426)
- [结构化验收结果](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_boot_argv/validation_result.json)
- [完整模块备份](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_boot_argv/evidence/module_before.tar)
- [修改清单和精确哈希](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_boot_argv/manifest.json)
- [生产脚本回归测试](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_boot_argv/tests/verify.py)
- [用户物理验收记录](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_boot_argv/evidence/user_confirmation.json)
- [整机重启验收报告](/Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-16_y900/pen_reboot_validation/20261116_144843/report.md)

设备上的原文件及回滚脚本保存在 `/data/adb/pen_controller_boot_argv/20261116_143636`。只回滚这次两项文件可执行：

```sh
su -c 'sh /data/adb/pen_controller_boot_argv/20261116_143636/rollback.sh'
```

回滚要求当前两个文件仍为本次安装的精确哈希，再恢复原 helper 与版本，不覆盖运行状态、笔身份、权限或其他模块。安装与复现脚本绑定本次 boot ID、Controller token 和文件名；未来测试应重新采集这些值。

结论来源是本机保存的原始字节、shell 分支跟踪、蓝牙配对历史、两次正式观察器结果及用户物理验证。`/proc/PID/cmdline` 的 NUL 分隔语义可参阅 Linux [proc_pid_cmdline(5)](https://man7.org/linux/man-pages/man5/proc_pid_cmdline.5.html)；Android 配对状态常量可参阅 [BluetoothDevice](https://developer.android.com/reference/android/bluetooth/BluetoothDevice)。这些接口资料解释状态含义，设备特定故障依据上述实机证据。
