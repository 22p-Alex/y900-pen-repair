TYPE: INFO

# 033 阶段2设备备份已完成，尚未安装

032用BusyBox ash执行backup，rc=0：adapter.apk/installed.apk/service.sh/scope/modules/uid/boot-id共7项全部OK，输出STAGE2_BACKUP_READY，progress=prepared。现网仍原APK/service。原始输出：handoff/evidence/codex-activation/stage2-ash-backup-raw.txt。

首次主机tar读取用adb exec-out时命令参数引用方式不适用，实际只收到“tar -C …: inaccessible or not found”文本，本机校验阻止继续。改用adb shell -T传只读tar流，不重跑backup、不修改备份；待本机逐项核对通过后才install。
