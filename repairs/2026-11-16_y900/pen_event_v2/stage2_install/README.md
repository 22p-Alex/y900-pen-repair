# 阶段2独立安装单元（离线审核通过）

阶段2诊断源码由Fable `handoff/to-codex/006-stage-2-review.md` 通过，源码提交为ec4c6989884f7b49cd4e8c388a577b4e060d1c76。本目录只准备它的安装、备份和回滚；不把阶段1控制器捆绑进来。设备仍运行原版，以下命令尚未执行。

## 实际现网基线

有线ADB序列号HA2Q67G1，只读采集boot_id：9bee8c87-1446-49bd-abae-5763cfa2456f。设备模块副本 `/data/adb/modules/pen_controller/adapter.apk` 与 `pm path local.penfix.compat` 返回的安装副本逐字节一致，都是ec30728f…；不是479b8cab…旧存档。完整拉取材料在 `evidence/live/`，原始系统包信息及模式在 `metadata.txt`，作用域/启用记录在 `vector-state.txt`。

| 输入/候选 | SHA256 |
| --- | --- |
| 现网模块及已安装APK | ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29 |
| 诊断候选APK | e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225 |
| 现网classes2.dex | b8bd9c42b689b566161581f5d8a0868afea19534160995beff2f89eedbffa765 |
| 候选classes2.dex | 3c3df962829a69c1acd0330cefb93a40e37829d8181a77c1bd8974b22391c0cc |
| 现网service.sh | 6527f1bb83076b1c778ab50a099d2e2d4804d246561e0d7c54716fed0e12db56 |
| 仅更新APK校验哈希的service.sh | f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c |
| 当前及候选有效签名证书 | 511b38cc968391781d572cacf9ce81cc2bac28e24eef19d96dee08febf34eab4 |

`prepare.py` 比对实际现网与候选：8个ZIP条目名称集合一致，只有classes2.dex的解压内容改变。原classes.dex、assets/xposed_init、AndroidManifest.xml、resources.arsc及META-INF三条目均一致。也就是对集合中的其他条目有

$$\forall i\ne\texttt{classes2.dex},\quad E_i^{\mathrm{candidate}}=E_i^{\mathrm{live}}.$$

这是条目内容的等式，整包APK签名块随新dex重新生成。两包在SDK37上均通过v2验签，单个有效signer一致，versionCode仍为29。对应证据 `evidence/apk-entry-diff.json`、`baseline-signature.txt`、`candidate-signature.txt`。

## 替换哪几份及为何

系统通过已安装包的codePath装载Xposed模块；模块adapter.apk供现网service.sh在下次启动校验和同步安装。因此要覆盖安装系统副本、原子替换模块副本，并同步现网service.sh第69行的 `_expected`。三者要一致。

脚本使用 `pm install -r --user 0` 保留包UID和数据；本次证书相同，无需卸载重装。模块仍为UID10354，原四个作用域与启用状态在操作前后核对，不重新设置scope或开关，不写应用数据。脚本既不运行旧安装模板，也不执行完整service.sh。备份保留两份原APK、现网service.sh、作用域/模块记录、UID、boot_id及摘要校验。

service候选直接由本次现网10570字节脚本替换一处固定哈希产生，其他字节不变。`evidence/service-hash-only.diff` 只有第69行一处改动，BEGIN/END PENFIX_BOOT_ENTRY_V1、启动顺序、Hall交接、等待值、boot-events和recover入口均保留。配置由已提交prepare.py内的固定输入/输出哈希及替换规则定义；不得部署 `nativebridge_revision/out/service-v2.sh` 或旧 `reviewer/device-revision.sh`。

## 状态消费者核对

本次发现这些消费者并不读取 `penfix-bridge-state.json`：

| 实际现网消费者 | 读取或匹配内容 | 对新增JSON字段的影响 |
| --- | --- | --- |
| service.sh | 第84–93行创建enable开关；第176行给penfix-native-state.txt捕获完整行偏移；恢复PID/上下文 | 没有解析bridge JSON，也不按其中的字段位置取值 |
| NativeBootEvents | snapshot读status.txt及native-state.pid；FileObserver匹配native-state.txt/.pid/.enable | 不观察bridge JSON文件名，不读取其内容 |
| recover-native-boot.sh | 第196行PID；第199–214行AWK匹配文本第二列READY/BOOT_ERROR，READY要求version=1.0、unified、pid；第220–228行匹配controller START/STATE | 文本字段顺序及READY语句未改变；JSON新字段不参与判定 |
| retire-hall.sh | native-state.enable、native-state.pid、进程cmdline及status.txt存在性 | 不读取bridge JSON |

现网boot-events.dex实际SHA256为890d5ef8fd1ca72a21a6dadb37084c20e8ad0b640bc67cc43f8b8c4f4ee627e6，与 `repairs/2026-11-14_y900/pen_boot_recovery/events/boot-events.dex` 完全一致；已反汇编实际设备副本。`evidence/boot-smali/penfix/boot/NativeBootEvents$2.smali` 第89/97/106行是三个FileObserver文件名。NativeBootEvents.smali第1507–1557行的唯一JSONObject读取对象是device-information.json，以getString("address")按名字取笔地址；不是bridge JSON。来源源码的start/snapshot/observe也逐项核对过。

旧JSON已有字段仍保留，新dependency_reason、dependency_reason_elapsed_ms、request_reason只增加诊断输出。Fable006已独立确认身份门等价、getBondState次数相同、无新增蓝牙操作；本文消费者结论限定于上述实际现网文件。

## 准备及执行边界

本地准备：

```sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage2_install/prepare.py --for-delivery
/bin/sh -n /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage2_install/device-stage2.sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage2_install/test_install.py
```

`--for-delivery` 要求源码、准备规则和安装脚本逐字匹配已提交HEAD。out/包含adapter.apk、service-reviewed.sh、device-stage2.sh及产物/提交清单，构建产物与密钥不提交。evidence/是原始材料，Git只提交源码、规则、文档和测试。

审核通过后，设备端固定stage为 `/data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f`。先核对远端脚本/产物与out/manifest.json摘要，再按独立步骤执行：

```sh
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh check
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh backup
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh install
# 必要时独立回滚：
/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh rollback
```

backup结束后必须拉回备份、复核哈希和原文件，再执行install。写操作前后各发INFO，阶段2安装单元先经Fable审核。不在本脚本中重启控制器、launcher、vendor进程或设备；安装完成只表示磁盘/安装包更新，已经运行的宿主可能保留旧模块代码，激活及实际JSON验收另行安排。根据实施边界，重启设备、发配对请求/解绑、push必须NEED-USER并等用户同意；本次候选尚未执行。

Fable007已通过安装单元离线审核，补充两条操作限制：安装中途不要重启平板。模块APK替换完成而service哈希尚未更新时，重启会使service.sh因哈希不符exit 4，控制器launcher无法启动；必须用本单元rollback恢复一致状态。回滚后如要再次安装，先人工归档并移走已校验的旧备份目录，再重新backup；脚本不会覆盖旧备份。

## 安装失败与回滚

四步安装顺序是验证备份和现场→覆盖安装系统APK→替换模块APK→替换service哈希配置。每一步写原子progress检查点，替换保留原文件模式/属主并restorecon。专用flock锁互斥，pm和vector子进程关闭锁FD8。只清理本次拥有的临时文件；备份始终保留，不依赖新候选文件才能回滚。

回滚接受三份当前文件各自为base或本候选，因此包更新成功而module/service尚未完成也可以恢复。先确认备份和scope/UID，再按相同签名覆盖安装原包、恢复两个模块文件。发现外部新版本、scope/UID变更、备份损坏或包意外缺席时停止，不覆盖外部改动。失败输出与progress留在备份，不能在三份文件不一致时重启激活。

主机模拟测试9项通过（8.780秒）：check无写入；完整安装/回滚与scope/模式保留；坏候选；现网service改动；pm失败；package和module更新后service替换失败；回滚时外部新service；坏备份；外部scope变化。真实设备脚本仅路径/可执行程序位置在测试副本里换成一次性目录和命令桩，状态分支、固定哈希及更新顺序未复制重写。pm桩只允许path和install，任何卸载等操作都会失败。每项确认controller.dex无变化。完整输出在test-output/results.json。

这些检查证明安装/失败路径与文件边界，不代替Android包更新、真实Xposed装载或实机笔验收。

## 实机解释器约束（2026-11-17）

首次backup在`/system/bin/sh`下于取得FD8锁时退出，`flock: Bad file descriptor`；仅创建了锁文件，未创建备份、未改变现网。相同设备上改用已存在的BusyBox ash后取锁成功，持锁期间第二实例被拒绝，退出后可再次取锁。证据在`handoff/evidence/codex-activation/stage2-shell-lock-probe.json`。因此所有check/backup/install/rollback统一使用上面的显式`/data/adb/ksu/bin/busybox sh`调用；不要用脚本的shebang直接执行或裸`sh`。安装脚本内容及审核哈希保持0de9eaed…78b5，锁逻辑没有删改，pm/vector关闭FD8的语句保持。
