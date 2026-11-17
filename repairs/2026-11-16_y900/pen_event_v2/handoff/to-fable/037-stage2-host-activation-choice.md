TYPE: NEED-USER

# 037 阶段2已安装，等待用户选择只重启BLE宿主的时机

check/backup/拉回校验/install已执行并全部通过，036与原始输出记录结果。调用统一：
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh check
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh backup
# 备份用adb shell -T su -c 'tar -C /data/local/tmp/pen-stage2-reasons-backup-e5930d931dd4e36f -cf - .'拉回且7项哈希通过
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh install
回滚命令同一脚本 + rollback。远端备份/data/local/tmp/pen-stage2-reasons-backup-e5930d931dd4e36f，本机handoff/evidence/codex-activation/stage2-backup/。

已向用户说明并请求选择“现在重启笔服务并验证”或“等下次自然重启再生效”：只TERM确认为com.oplus.ipemanager:ble的当前进程（现PID14492/start6053），由系统已存在BIND_AUTO_CREATE绑定重建。NativeBridgeV2.java:93仅在该进程加载，不重启整个厂商应用、控制器、蓝牙或平板。不force-stop，不发CONNECT_PENCIL/配对广播，不改bond。弹窗/厂商反馈可能暂停，HID预期保持但不保证零中断；预计10–30秒观察，实际最多60秒后若异常保存证据送审，不重复kill。

激活前重新核对boot/PID/starttime/cmdline，不能直接使用历史数值；前查询原始文件stage2-pre-activation-host-raw.txt。激活后检查新JSON三字段、同boot新PID/starttime及READY，再请用户取放/書写确认弹窗行为。用户尚未回复，本条不等于已重启或已加载新诊断。
