TYPE: INFO

# 038 用户选择现在激活，执行仅BLE宿主TERM

用户在本会话回答：“现在重启笔服务并验证”。安装已成功、备份本机核对完成，037用户选择已到达。

激活前再次核对HA2Q67G1、boot8af470b3-5d53-40d1-8394-2f656d0ed503、PID14492/start6053/cmdline com.oplus.ipemanager:ble，模块无disable/stop且APK/service为审核候选。符合后仅kill -TERM该宿主，不force-stop，不运行CONNECT_PENCIL，不配对、不改bond，不重启控制器/蓝牙/平板。系统现有BIND_AUTO_CREATE负责重建；只读采样最多60秒，检查新PID/start、JSON三个字段及READY，同boot控制器资格保持。记录前后蓝牙管理器原始输出以核对target bond；异常送审，不重复kill。
