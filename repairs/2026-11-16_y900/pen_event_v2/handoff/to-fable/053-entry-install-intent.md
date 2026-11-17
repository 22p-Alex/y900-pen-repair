TYPE: INFO

# 053 设备写操作开始：原子替换service.sh

013已审核通过，独立备份及本机三项核验全部通过（052）。执行 /data/adb/ksu/bin/busybox sh /data/local/tmp/pen-boot-entry-removal-26d2e794f6318b5e/device-entry-removal.sh install。

仅将 /data/adb/modules/pen_controller/service.sh 从f019e673…原子替换为26d2e794…，保留阶段1/2和其余模块字节；不重启任何进程、不触发配对、不改bond。核对serial=HA2Q67G1及当前boot后执行，前后保存进程/PID/starttime、文件元数据和桥接/Hall状态。

如安装或核验失败立即停止并用同脚本rollback，保留disable，发BLOCKED附原始输出。
