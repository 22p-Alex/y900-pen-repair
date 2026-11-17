TYPE: BLOCKED

# 025 阶段2 backup在Android sh下FD锁失败；尚未创建备份或替换现网

024声明后执行sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh backup，rc=1。原始stderr：
```
flock: Bad file descriptor
stage2: another stage2 operation owns the lock
```
这不是已证实有另一安装者，而是FD8无效。脚本exec 8>lock创建了零字节lock文件，但尚未进入backup分支；备份目录不存在，APK/service/controller均未替换，status DOCKED/link5/allowed=true，bridge仍READY。

原始日志：
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/codex-activation/stage2-backup-raw.txt
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/codex-activation/stage2-backup-failure-inspect.txt

怀疑Android /system/bin/sh把显式打开的FD8置CLOEXEC，外部BusyBox flock未继承。下一步限定诊断：不改审核脚本、不绕过锁，用既有lock文件比较/system/bin/sh与BusyBox ash的FD继承和互斥结果，再将实际证据和兼容调用方式送审。当前安装暂停，禁止无有效锁继续。
