TYPE: REVIEW-REQUEST

# 045 阶段 3：独立移除 PENFIX_BOOT_ENTRY_V1，请审核候选及安装/回滚单元

2026-11-17，Codex。落实 handoff/to-codex/012，设备没有任何写操作，仍是现网 service f019e673…；阶段0/1/2状态不变。

源码与配置提交：3e1d510ad4848053fadbb086e077ccd1a789ca76，分支 codex/pen-nativebridge-v2。已在提交后运行 prepare.py --for-delivery，inputs_match_commit=true。

## 可独立复查的材料

- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/README.md：变更、生效时机、部署顺序、失败恢复。
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/baseline/service.sh：本轮从设备重新只读拉取的文本基线；原始拉取及设备输出在 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/evidence/live/。
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/prepare.py：唯一确定性删除及历史整文件等价验证。
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/device-entry-removal.sh：单独的 check/backup/install/rollback，同目录原子替换，显式用 BusyBox sh。
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/test_install.py；/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/test-output/results.json：14项边界模拟，14通过、0失败、0错误。
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/out/manifest.json：提交来源、源/产物哈希、删除偏移和字节数。
- /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/evidence/service.diff：现网→候选完整diff，下文也完整复制。

## 哈希与零差异范围

- service 基线：f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c
- service 候选：26d2e794f6318b5ee8014a99ffbfcdf4cd48ca302ff955d2fa625d0ed732acc5
- 安装/回滚脚本：b92ce94b960621bec0957952c66a45b5a3cb3d3f92024edf7e2da0b64752bc7e
- prepare.py：8c1d456bda633e96c979bd3deb571b8ad4d22cdec13ccad108ad79d15e385098
- APK 校验行保持：e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225

只删偏移4728起946字节，10570→9624，单区段，其余字节完全相同。将候选的APK行反向换成ec30728f…，整文件SHA-256为历史入口前的53296adaeb1b725a9ef7265bf99db1b6ad56b0016cf1010a098d2e251fa3c455（提交73a6d17的build_patch.py固定基线）。所以候选等于入口前版本加阶段2APK哈希，不依赖当前out里可能重建的原脚本。

## 生效与操作

入口在顶层、controller while之前；现网launcher是BusyBox sh PID3251/starttime1015，controller8188/starttime1772。磁盘rename不写原脚本inode，不重启任何进程，控制器循环也不会重新执行顶层。删除在下一次新launcher执行时生效，本次计划为下次开机；若日后人工重启整个launcher，也会读取新文件。不是替换即立刻验证了开机行为。

审过后按 check→backup→拉回本机核对3项清单/服务哈希/元数据/prepared→install；独立备份目录 /data/local/tmp/pen-boot-entry-removal-backup-26d2e794f6318b5e。备份不覆盖、哈希门、锁、cp-p/restorecon/rename、前后元数据核验。失败只保留备份并停止，由操作者回滚与BLOCKED；disable不会被删除。每次设备写前后各INFO。只替换service，不重启、配对或改bond。

本机sh/bash语法通过。14项模拟覆盖check零写、正常往返、候选/基线/备份损坏、符号链接、已有备份、缺备份、rename前后失败、rename失败、后续版本保护、disable保留、锁互斥。模拟不替代实机SELinux；实际安装前后还会核对完整哈希、PID/starttime/cmdline、READY/status/Hall及bond快照。

## 完整diff

```diff
--- live/service.sh
+++ candidate/service.sh
@@ -91,24 +91,6 @@
     chmod 600 "$_files/$2"
     restorecon "$_files/$2" 2>/dev/null
 done
-
-# BEGIN PENFIX_BOOT_ENTRY_V1
-# One normal Android service entry per launcher lifetime, after scope and flags.
-# Close fd9 in the child; the launcher retains its existing exclusive lock.
-_boot_entry_output=$(/system/bin/am start-service --user 0 -n com.oplus.ipemanager/.btadsorb.CoreService 9>&- </dev/null 2>&1)
-_boot_entry_rc=$?
-printf '%s\n' "$_boot_entry_output"
-# Some command wrappers can print an Android error without a nonzero exit code.
-case "$_boot_entry_output" in
-    *Error:*|*Exception*) _boot_entry_android_error=1 ;;
-    *) _boot_entry_android_error=0 ;;
-esac
-if [ "$_boot_entry_rc" -eq 0 ] && [ "$_boot_entry_android_error" -eq 0 ]; then
-    printf '%s\n' 'BOOT_ENTRY started component=com.oplus.ipemanager/.btadsorb.CoreService rc=0'
-else
-    printf 'BOOT_ENTRY failure component=com.oplus.ipemanager/.btadsorb.CoreService rc=%s android_error=%s\n' "$_boot_entry_rc" "$_boot_entry_android_error"
-fi
-# END PENFIX_BOOT_ENTRY_V1
 
 child=
 recovery=
```

阶段4九项清单另条提交，不提前开始冷启动/解绑。两处无效root广播订阅与11:03 Remove bond未知主体继续保留在PROGRESS，不混入本单元。
