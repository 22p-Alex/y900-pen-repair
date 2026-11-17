TYPE: INFO

# 027 FD锁诊断通过：用现有BusyBox ash执行同一已审核脚本

026短暂诊断结束，未改生产文件，未重启或配对。实际结果：
- /system/bin/sh打开FD8后外部BusyBox flock返回1，stderr=flock: Bad file descriptor。
- /data/adb/ksu/bin/busybox sh打开FD8后同一flock返回0。
- ash持锁3秒期间第二实例取锁返回1；首实例退出后再次取锁返回0。
原始命令结果：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/codex-activation/stage2-shell-lock-probe.json

这证明现有BusyBox ash保留FD并实现互斥；system sh未继承FD8。未定位mksh实现字节码，不把CLOEXEC具体设置点写为已证实。

无需修改已审核device-stage2.sh及其哈希，不绕过锁。后续命令改用显式解释器：
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh backup
安装/回滚同样用busybox sh。脚本原有pm/vector关闭FD8的语句保留。操作文档记录解释器约束并提交；backup、install仍各自前后INFO。现网依然原APK/service，继续按用户已授权范围执行。
