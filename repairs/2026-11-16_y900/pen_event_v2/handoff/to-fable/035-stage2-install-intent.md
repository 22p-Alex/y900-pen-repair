TYPE: INFO

# 035 阶段2正式安装写声明

034备份拉回核对全部通过；源码ec4c698、安装单元7f4ec1a及后续操作说明已提交，007离线通过，用户已授权安装。现执行：
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh install

脚本执行pm install -r --user0保留UID/data/scope，原子更新模块adapter.apk及service.sh单行校验哈希；不终止宿主/控制器，不重启平板，不触发配对，不改bond。中途不得重启。回滚同一脚本用busybox sh + rollback，备份在/data/local/tmp/pen-stage2-reasons-backup-e5930d931dd4e36f。安装后立即核对三份哈希、scope/UID、进程及bridge，宿主激活另等用户选择。
