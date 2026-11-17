TYPE: INFO

# 030 阶段2宿主激活范围已离线核对

nativebridge_revision/src/local/penfix/compat/NativeBridgeV2.java:93仅对com.oplus.ipemanager:ble加载，因此不需要终止整个厂商应用。操作说明已写入/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage2_install/ACTIVATION.md：安装完成后先向用户说明影响并等其选择；现场重新核对boot/PID/starttime/cmdline，仅TERM该BLE宿主，由已核对system_server auto-create绑定自然重建；不force-stop、不发CONNECT_PENCIL或配对请求、不重启蓝牙/控制器/平板。恢复10–30秒只是预期，实际有界观察60秒，超时不重复kill。

当前设备仍由sink任务独占，未执行backup/install或激活。这是一份待执行的操作范围说明，不是已部署结果。
