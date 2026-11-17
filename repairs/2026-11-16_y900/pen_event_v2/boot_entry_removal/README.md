# 阶段 3：移除失效的早期开机入口

范围来自 `handoff/to-codex/012-boot-entry-removal-approved.md`。本目录是一项独立的 service.sh 文件替换，不重建或安装 APK，不重启 launcher、控制器、BLE 宿主或平板，不执行蓝牙操作。

## 基线、差异与历史等价性

2026-11-17 只读重新拉取 HA2Q67G1 的现网文件，存于 `evidence/live/service.sh`；可提交的文本配置副本是 `baseline/service.sh`。两份 SHA-256 都为：

```text
f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c
```

`prepare.py` 校验整份基线，只删除唯一的 BEGIN/END PENFIX_BOOT_ENTRY_V1 区段及区段后的一个空行。字节偏移 4728、删除 946 字节、10570 → 9624 字节。其余字节完全一致；完整单区段 diff 在 `evidence/service.diff`。候选为：

```text
26d2e794f6318b5ee8014a99ffbfcdf4cd48ca302ff955d2fa625d0ed732acc5
```

APK 校验行仍为 `_expected='e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225'`。将这一行反向替换为阶段 2 之前的 ec30728f…，结果 SHA-256 恰好为 `boot_entry_revision/build_patch.py` 在提交 73a6d17 固定的历史入口前基线 `53296adaeb1b725a9ef7265bf99db1b6ad56b0016cf1010a098d2e251fa3c455`。因此候选等于“加入口之前的脚本，仅更新阶段 2 APK 校验值”，不是回退到旧 APK 配置。历史比较由 prepare.py 做整文件哈希验证，不依赖后来被重建的 out/service-v2.sh。

## 生效时机

现网 launcher PID3251 的命令行是 `/data/adb/ksu/bin/busybox sh /data/adb/modules/pen_controller/service.sh`。被删除的调用是顶层内联代码，在 controller 的 while/wait 循环之前，既非函数也无循环内调用。

安装通过同目录临时文件加 rename 原子替换路径，不向原脚本 inode 写入。运行中的 shell 继续原来的执行实例；没有 signal、exec、start-service 或重启命令。控制器重启只在已存在的循环里重建 child，也不重新执行顶层入口。

所以本次替换无需重启进程。删除行为在**下一次新 launcher 执行时**体现，按本次操作计划就是下次开机；若以后人工停止并重启整个 launcher，也会读取新文件。安装后只验证磁盘内容与进程身份保持，开机行为留给阶段 4 冷启动项验证。

## 离线核对

```sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/prepare.py
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/test_install.py
```

14 项文件操作模拟通过，覆盖：check 零文件写入、安装/回滚及元数据、候选损坏、现网漂移、候选符号链接、备份不覆盖、缺备份、备份损坏、rename 前 context 失败、rename 失败、rename 后 context 失败可回滚、保留其他版本、保留 disable 标记、锁互斥。测试使用真实脚本的路径替换和 Android 命令 mock；service 文件的实际哈希与替换流程不变。其他三个生产二进制用保持不变的小文件代替，由 mock 提供固定哈希，未执行或模拟蓝牙协议。

`/bin/sh -n` 检查基线、候选与安装脚本通过。送审后另以标准输入在设备实际 BusyBox ash 上只运行候选和安装脚本的 `sh -n`，两项退出码均为 0，未执行脚本或写设备文件；原始结果见 `evidence/busybox-syntax.json`。模拟不能替代 Android SELinux/BusyBox 实机结果。现网 BusyBox ash 的 FD8 锁继承和互斥已经在前一安装单元实测，见 `handoff/to-fable/026-stage2-lock-probe-intent.md`、`027-stage2-shell-lock-result.md`。务必使用 BusyBox sh，不能改成 `/system/bin/sh`。

源码和配置提交后，用 `prepare.py --for-delivery` 再生成交付；它核对 prepare.py、device-entry-removal.sh、baseline/service.sh 与 HEAD 字节一致，在 out/manifest.json 写明提交、源码及产物哈希。out、原始设备日志、缓存不提交。

## 审核后设备操作顺序

每项设备写操作前后各发 INFO。通过独立审核后才暂存到 `/data/local/tmp/pen-boot-entry-removal-26d2e794f6318b5e/`；主机先核对本地产物和提交，再推送并核对设备端两个哈希。阶段目录不得预先存在或为符号链接。三个动作均显式使用：

```sh
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-boot-entry-removal-26d2e794f6318b5e/device-entry-removal.sh check
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-boot-entry-removal-26d2e794f6318b5e/device-entry-removal.sh backup
```

备份在 `/data/local/tmp/pen-boot-entry-removal-backup-26d2e794f6318b5e/`。拉回全部 service.sh、metadata-before.txt、boot-id-before.txt、backup.sha256、progress；本机核对清单三项、整份 service 基线哈希、元数据及 prepared 检查点，保存清单本身哈希。只有本机核验全部通过才运行：

```sh
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-boot-entry-removal-26d2e794f6318b5e/device-entry-removal.sh install
```

脚本设 root/SDK/board/模块状态门和 service/adapter/controller/boot-events 哈希门。备份不得覆盖；锁非阻塞。复制现网文件元数据到同目录临时文件，再写候选、restorecon、查哈希/元数据、重查现网哈希、原子 rename、restorecon 并复查。install 任何失败都保留备份，由操作者停止推进并回滚/报告，不自动重启。

安装前后记录 boot_id、launcher/controller/BLE 的 PID/starttime/cmdline、各产物哈希、service 模式/UID/GID/SELinux context、disable/stop、Hall、status、桥接 JSON、目标笔 bond/HID 快照。预期只有 service 哈希变化，各进程身份不变、READY 保持、无新 DELEGATE_DISPATCHING。送 REVIEW-REQUEST，并保留未做冷启动验证这一限度。

## 独立回滚

```sh
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-boot-entry-removal-26d2e794f6318b5e/device-entry-removal.sh rollback
```

只恢复 f019e673… 的 service.sh。保留阶段 1 controller 与阶段 2 APK，不碰旧阶段备份。只接受 service 为本单元新/旧两种已知哈希，外部后续版本或损坏备份一律停止。临时文件和原子替换规则与安装相同。出现 disable 不删除；发 NEED-USER，异常或回滚发 BLOCKED 附原始日志。回滚不启动任何进程，其顶层行为同样等下次新 launcher 执行。
