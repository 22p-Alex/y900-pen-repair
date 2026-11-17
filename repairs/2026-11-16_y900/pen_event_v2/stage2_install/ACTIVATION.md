# 阶段2激活操作说明

阶段2候选只改诊断输出；安装和激活是两件事。安装APK不会替换已经加载到厂商进程里的Xposed类。

## 激活范围和依据

`nativebridge_revision/src/local/penfix/compat/NativeBridgeV2.java:93`仅在包com.oplus.ipemanager、进程com.oplus.ipemanager:ble中加载。因此只需重启这个BLE宿主，不必终止整个厂商应用的其他进程、蓝牙系统或控制器。

激活前再次只读检查：设备序列号HA2Q67G1；安装包和模块adapter均为e5930d…，service为f019e673…；controller存活且无disable/stop；已有bond保持；用户已选择当场激活。检查厂商宿主当前PID/starttime/cmdline、同boot桥接JSON及`dumpsys activity services com.oplus.ipemanager`绑定。禁止直接使用历史PID8959。

只终止确认为com.oplus.ipemanager:ble的当前进程，核对`(boot_id,pid,starttime,cmdline)`不变后发`kill -TERM <pid>`。现网曾有system_server的BIND_AUTO_CREATE绑定（current-runtime.txt:172），预期由系统重建服务；这只是恢复依据，不保证具体耗时。先观察至60秒，不因超时反复kill。

不运行force-stop、am startservice CONNECT_PENCIL、PenAutoPair广播、蓝牙开关、解绑或平板reboot。BLE宿主短暂停止时，弹窗及厂商反馈可能暂停；HID在蓝牙系统进程里，预期保持，但不承诺用户零中断。预计恢复观察窗口10–30秒，实际记录新PID/READY耗时；若无新进程或仍不READY，保存日志并送Fable核查。

## 结果判定

旧进程退出、新PID/starttime变化；JSON的boot_id保持本次boot、pid/starttime对应新宿主；同时包含dependency_reason、dependency_reason_elapsed_ms、request_reason；phase=READY；控制器恢复原dock/link/allowed，配对保持。随后请用户书写/振动/取放弹窗确认，弹窗自动关闭行为不变。只有字段确实出现才写“新诊断已生效”；只有磁盘哈希一致时写“已安装待激活”。

每次设备写前后INFO，完成发REVIEW-REQUEST；用户若选择等待自然重启，仅完成安装记录，后续加载不能提前声称。回滚同样用已验证解释器：`/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh rollback`，恢复磁盘后还需重新加载旧宿主代码；不自行重启平板。
