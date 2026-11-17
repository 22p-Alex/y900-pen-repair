TYPE: INFO

# 026 FD继承/锁兼容诊断声明

只使用本次已创建的/data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f.install.lock，不替换任何生产文件。用/system/bin/sh和/data/adb/ksu/bin/busybox sh分别只读打开FD8、调用BusyBox flock；若ash成功，再验证持锁子进程期间第二实例确实拒绝，以及退出后可重取。只短暂获取/释放诊断锁；不安装、不重启、不配对、不改bond。
