TYPE: INFO

# 024 阶段2备份设备写声明

执行sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh backup。备份目标/data/local/tmp/pen-stage2-reasons-backup-e5930d931dd4e36f，随后通过只读tar流拉回本机并逐份校验backup.sha256及原APK/service固定哈希。仅创建备份/进度/互斥锁，不安装、不重启、不配对、不改bond。核对通过后install另发INFO。
