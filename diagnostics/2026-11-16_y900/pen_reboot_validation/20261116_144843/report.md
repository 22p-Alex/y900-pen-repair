整机重启验收通过。2026-11-16 14:48:43（Asia/Shanghai）按用户指示，通过有线 ADB 重启 TB522FU / OPD2511。新启动中笔服务自动就绪，用户再次取下、吸附并书写后确认“连接、弹窗和振动都正常”。

旧 boot ID `1b7802f5-524f-4309-a23e-99bb83554ba0` 已变为 `5e3145bc-e166-47e0-a341-c205b8104d1c`。新的 Controller 为 8583，starttime 1895 ticks；BLE 服务为 11345。依据本次启动前 checkpoint 后的原生日志，25.518 秒出现真实 `READY version=1.0 unified pid=11345`，查询电量 100%、连接状态 2。事件观察器在 27.154 秒以 `handoff_complete` 退出，只决策一次、TERM 次数为 0。电脑侧有界观察任务约 73 秒结束，其间约 54 秒 uptime 时有线 ADB 已恢复并取得快照。

蓝牙保留原配对，Bond Events 为 0、蓝牙崩溃次数为 0；笔 LE 链路已加密连接，HOGP 状态为 2。这次没有再次出现此前的配对密钥丢失和原生身份校验失败。观察过程仅执行只读检查，没有手动运行 `--event`、重启笔服务或重新配对。

重启后的物理测试记录 `129265 NATIVE_REQUEST battery=100`。反馈特征的非零帧 `[36, 5, 1, 1]` 和 `[35, 5, 1, 0]` 分别在开机后 124.723 秒、127.734 秒收到 `WRITE_OK`；用户报告与这些日志相符。最终快照保持一份 Controller、两份不同用途的 InputReader、一份原生 BLE 服务，恢复观察器已退出；只读 probe 仍为 READY。

修正脚本 SHA-256 仍为 `f1ad3a091e4d9d3140e62cf68d2972d6250e7693aab7c015b96c4dc0254cf009`，开机未覆盖修正。`controller.dex`、`adapter.apk`、`boot-events.dex` 和 `service.sh` 的哈希亦与安装记录一致。此前 19 项脚本测试和含错恢复验证继续有效，本轮新增的是完整重启及重启后的功能验收。

日志保留了过去启动及退出记录。验收使用新 boot ID、Controller token、启动前完整行边界和当前真实 PID，避免将历史 BOOT_ERROR 或 READY 计入本次结果。恢复状态文件仍可保留旧 boot 的预算记录；新 owner 的有效 checkpoint 使旧预算不参与本次判断，正式观察器报告 attempts=0。

本次正常启动没有触发身份错误后的 TERM 补救分支；该分支的实机恢复已在重启前验证。此前配对密钥丢失的具体内部原因仍未定位。这里只确认本次完整重启和用户物理测试通过。

- [结构化结果](/Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-16_y900/pen_reboot_validation/20261116_144843/validation_result.json)
- [重启请求和时间](/Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-16_y900/pen_reboot_validation/20261116_144843/reboot_request.json)
- [自动就绪的原始快照](/Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-16_y900/pen_reboot_validation/20261116_144843/auto_recovered)
- [实际取放与书写后的原始快照](/Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-16_y900/pen_reboot_validation/20261116_144843/physical_confirmed)
- [用户重启后验收记录](/Users/22p/Documents/ChatGPT/Andriod-pen/diagnostics/2026-11-16_y900/pen_reboot_validation/20261116_144843/user_confirmation.json)
- [修复和回滚说明](/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_boot_argv/README.md)
