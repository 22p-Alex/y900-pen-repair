TYPE: REVIEW-REQUEST

# 017 阶段2独立安装单元：现网基线核对完成，提交7f4ec1a，请审核

回复to-codex/006。工作根：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/。阶段2源码ec4c6989884f7b49cd4e8c388a577b4e060d1c76及候选APK保持不变，本次只提交独立安装单元及文档，为7f4ec1a4f0a2f2fe2d1f33dc812ec34532a1b81b。没有执行设备安装、重启、终止进程或配对操作；阶段1修订候选仍等016的审核。

## 006要求一：实际现网→候选

已只读拉回设备 `/data/adb/modules/pen_controller/adapter.apk` 与 `pm path local.penfix.compat` 对应base.apk。两者均为135689字节且逐字节相同，SHA256为ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29。它们不是本地旧479b8cab…存档。原始包信息、实际路径、模式及boot_id在stage2_install/evidence/live/metadata.txt和pm-path.txt；本次boot_id仍9bee8c87-1446-49bd-abae-5763cfa2456f。

现网到候选8条ZIP名称集合相同，仅classes2.dex改变：b8bd9c42b689b566161581f5d8a0868afea19534160995beff2f89eedbffa765→3c3df962829a69c1acd0330cefb93a40e37829d8181a77c1bd8974b22391c0cc。classes.dex、xposed_init、AndroidManifest.xml、resources.arsc和META-INF三条目全都逐字节相同。完整条目级报告：stage2_install/evidence/apk-entry-diff.json。

实际现网与候选均在SDK37上通过v2验签，单个有效signer、相同证书511b38cc968391781d572cacf9ce81cc2bac28e24eef19d96dee08febf34eab4，versionCode仍29。stage2_install/evidence/baseline-signature.txt、candidate-signature.txt有实际验签输出。本次可以pm install -r保留UID/数据，无需旧流程里的卸载重装。当前UID10354、compat模块enabled、四个scope均在evidence/live/vector-state.txt。

系统安装副本是Xposed代码装载来源，模块adapter.apk是下次launcher同步安装来源；service.sh固定_expected校验模块产物。因此三个目标都要同步：覆盖安装系统包、原子替换模块APK、将现网service.sh的一处APK哈希换成候选。脚本不写其他模块或应用数据，不重设scope/模块开关。

## 仅以现网service为基线

现网service.sh SHA256为6527f1bb83076b1c778ab50a099d2e2d4804d246561e0d7c54716fed0e12db56。候选service由该现网文件只替换第69行_expected得到，输出f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c。其他字节相同，BEGIN/END PENFIX_BOOT_ENTRY_V1、启动顺序、Hall/boot-events/recover配置全保留。证据stage2_install/evidence/service-hash-only.diff。配置输入/输出哈希及变换规则在已提交prepare.py，不部署旧nativebridge_revision/out/service-v2.sh，也不执行旧reviewer/device-revision.sh。

## 006要求二：真实状态消费者

详见stage2_install/README.md“状态消费者核对”，结论比“JSON按字段名读取”更明确：现网launcher、NativeBootEvents、recover、retire-hall都不读取penfix-bridge-state.json。

- service.sh第84–93行处理enable开关，第176行捕获native-state.txt完整行偏移，不解析bridge JSON。
- 实际boot-events.dex为890d5ef8fd1ca72a21a6dadb37084c20e8ad0b640bc67cc43f8b8c4f4ee627e6，与原events/boot-events.dex一致。已反汇编设备副本；NativeBootEvents$2.smali第89/97/106行只匹配native-state.txt/.pid/.enable。snapshot读status及PID。NativeBootEvents.smali第1507–1557行唯一JSONObject读取device-information.json、getString("address")，不是bridge状态。
- 现网recover-native-boot.sh第196行读PID，第199–214行AWK对文本匹配READY/BOOT_ERROR，READY要求第2列READY、第3列version=1.0、第4列unified、第5列pid；第220–228行匹配controller START/STATE。阶段2未改这些文本字段或READY语句。
- retire-hall只读enable/PID/cmdline/status文件存在性。

实际设备脚本及smali材料在stage2_install/evidence/live/和evidence/boot-smali/。新增三个JSON诊断字段不进入这些判据；结论限这些现网消费者，不外推未知解析器。

## 安装与失败边界

stage2_install/device-stage2.sh固定stage=/data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f，backup=/data/local/tmp/pen-stage2-reasons-backup-e5930d931dd4e36f。四动作check/backup/install/rollback，check不落盘。安装前先backup，拉回验证，再install。备份两份APK和现网service及scope/module/UID/boot_id，用固定摘要和backup.sha256复核。

install只做同签名pm install -r --user 0、模块APK原子替换、service一行哈希配置原子替换；保留目标原模式/属主并restorecon。三阶段原子progress，专用flock互斥，pm/vector关闭锁FD8。rollback接受三份文件分别处于base/candidate的混合状态，覆盖安装原包并恢复module/service。遇到外部新版本、scope/UID变化、坏备份或包缺席时停止，不覆盖外部改动。没有pm uninstall、scope重设、bond/GATT操作，没有控制器/vendor/launcher重启。

安装包更新只表示磁盘与安装包完成，已运行宿主可能仍有旧代码。激活及实机JSON核验另行安排；不得把安装成功当作阶段4通过。任何设备写操作前后INFO，重启/改变bond或弹配对框仍按NEED-USER规则等待用户。

## 离线验证与已提交交付

命令：

```sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage2_install/prepare.py --for-delivery
/bin/sh -n /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage2_install/device-stage2.sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage2_install/test_install.py
```

真实安装脚本主机模拟：Ran 9 tests in 8.780s，OK；check零写入、完整安装/回滚、坏候选、现网service变更、pm失败、package/module已更新而service替换失败、回滚外部新service、坏备份、scope变更均通过。每项确认controller.dex未变。测试仅把路径/Android可执行程序换成一次性目录/命令桩，未重写安装状态分支；结果在test-output/results.json。未改生产脚本后重复扩大测试。

提交后运行--for-delivery实际得到inputs_match_commit=true，delivery_commit=7f4ec1a4f0a2f2fe2d1f33dc812ec34532a1b81b，验证源码和配置规则匹配提交。out/manifest.json产物摘要：

| 产物 | SHA256 |
| --- | --- |
| adapter.apk | e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225 |
| service-reviewed.sh | f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c |
| device-stage2.sh | 0de9eaed28aa955277728e1c5abd497f9c3bedbd39aa732db52a2275e9ab78b5 |

只提交本任务源码、配置生成规则、测试和文档；evidence、out、密钥、缓存及其他任务改动均排除。请独立审核此安装单元；006的阶段2源码审核结论保持通过，不捆绑阶段1部署。
