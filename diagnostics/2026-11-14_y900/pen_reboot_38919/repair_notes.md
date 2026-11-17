# 手写笔振动与电量弹窗恢复记录

设备：TB522FU / OPD2511，ColorOS 17，ADB `10.214.246.107:38919`。
日期：2026-11-14，Asia/Shanghai。

## 用户现象与现场结论

用户关闭 USB 调试并重启后，所有场景的手写笔振动及原生电量弹窗同时消失。
`pen_controller` 仍启用，版本 `1.0.12-fw14-info-unified`；Vector 已将
`local.penfix.compat` 加载到原生笔服务、Notes 和 Goodnotes。

当前开机的蓝牙记录显示笔在 14:54:52 配对失效，并在 14:55:13 完成重新配对。
原生笔桥接在开机后 41337 ms 报
`BOOT_ERROR IllegalStateException Pen identity mismatch`，没有写入当前进程的 READY。
其 PID 文件仍指向已经结束的进程 11677，实际笔 BLE 服务为 14328。
这说明模块的身份校验发生在配对恢复之前，初始化失败后没有再次初始化。

## 当前功能恢复

在配对稳定后，通过 root 校验进程完整 cmdline，仅向
`com.oplus.ipemanager:ble` 的 PID 14328 发送 TERM。系统绑定自动启动新进程 6645。
原生日志随即出现 `READY version=1.0 unified pid=6645`，笔电量读取为 100%。
用户通过取下、吸附和书写实测确认：**弹窗和振动都恢复了**。
Goodnotes 随后提交反馈帧，GATT `WRITE_OK` 回调成功。

证据文件：

- `framework_before.txt`：Vector 启用状态、作用域、开机注入和原生初始化错误。
- `restored_state.txt`：当前原生 READY、真实反馈帧和写入结果。
- `runtime_for_patch.txt`：当前进程启动时间、内核启动时间及模块原始校验值。
- `user_verification.json`：用户的物理测试结果。
- `module_before.tar`、`original_hashes.json`：原模块备份及校验值。

## 持久修复

已安装 `pen_controller 1.0.13-boot-events`，versionCode `37`。
新增 `boot-events.dex` 和 `recover-native-boot.sh`，更新 `service.sh` 与版本信息。
`controller.dex`、`adapter.apk`、`retire-hall.sh` 的 SHA-256 与原备份一致。
补丁随 KernelSU 模块启动执行，恢复路径使用本机 Android 接口，不依赖 USB 调试或 ADB。

开机恢复采用事件驱动：先注册蓝牙接收器和文件监听，再检查一次当前状态，覆盖监听建立前已经完成的配对或连接。
蓝牙状态、目标笔的配对/连接/名称变化，以及原生 READY/BOOT_ERROR、Controller 状态文件变化均可触发检查。
密集事件合并，单次只运行一个检查；没有周期性查询。
监听器在可证明 READY、失去有效启动归属或约 180 秒期限到达后退出。

只有当前启动的 `Pen identity mismatch`、已连接的 Controller 状态及准确进程归属同时被证明时，才允许恢复。
启动前保存 boot ID、Controller PID/starttime 和日志的完整行边界，旧日志和重用 PID 不会授权信号。
每次只对准确的 `com.oplus.ipemanager:ble` 发送 TERM，最多两次，同一 PID/starttime 不重复。
延迟只用于已经满足失败/连接证据后的启动等待（45 秒）、错误稳定等待（15 秒）、重试间隔（20 秒），以及发出 TERM 后一次 1 秒状态快照。
这些时间是保守的工程参数，已通过边界测试；它们不是蓝牙协议规定的时限。

设备备份与回滚位于：

```text
/data/adb/pen_controller_boot_recovery/20261114_161420
```

该目录包含完整模块 `module_before.tar`（4,546,560 字节）、原启动脚本、原版本文件、哈希清单和回滚脚本。
需要恢复原启动逻辑时，在设备上以 root 执行：

```sh
su -c 'sh /data/adb/pen_controller_boot_recovery/20261114_161420/rollback.sh'
```

安装后的验证结果：

- 15 个 shell 场景测试与 41 个 Java 调度/协议断言通过；实际 Android shell 语法检查通过。
- 实机注册 exported 蓝牙接收器成功；初始化进程内 mainline 接口后，读取到笔已配对、已连接，名称正确。
- 实机 FileObserver 的三个临时文件事件合并成一次检查，观察器按时退出。
- 修正并实测 KSU BusyBox 的负 PGID 清理语法；专用临时进程组超时/TERM 清理通过。
- 原版本 launcher 没有新启动凭据：只读 probe 报 `context=0 ready_candidate=1`，表示实际 BLE 进程已 READY，但缺少新补丁的启动前边界。
- 以当前旧 owner 运行已安装的正式观察器时，只检查一次便因 `no_checkpoint` 退出，没有创建 checkpoint、恢复状态或锁，也没有向笔服务发送信号。
- 安装后 Controller 仍为 `8279`，已恢复的 BLE 仍为 `6645`，状态 `link=5`，笔连接正常。

**完整平板重启、重启后的自动恢复及实际蓝牙重连广播投递尚未实测。**
当前弹窗与振动已经由用户确认恢复；新的开机恢复逻辑从下一次模块启动起生效。
本次安装没有通过重启当前健康服务来制造启动凭据。

验证记录：`observer_runtime_audits.txt`、`ksu_group_cleanup_validation.txt`、`integration_validation.txt`。
部署文件和精确哈希：`deployment/manifest.json`、`deployment/deploy.sh`、`deployment/rollback.sh`。
