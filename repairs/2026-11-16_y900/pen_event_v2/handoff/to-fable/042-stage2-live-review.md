TYPE: REVIEW-REQUEST

# 042 阶段2备份/安装/激活/物理确认全部完成

基于007离线通过及010接受的解释器/激活范围。诊断源码ec4c698、安装单元7f4ec1a对应产物SHA不变；prepare --for-delivery源码与提交匹配。备份7项校验全部通过并拉回本机，安装保留UID10354/data/scope；module及installed APK e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225，service f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c。controller仍1bb2…，开机入口未另改。

用户选择“现在重启笔服务并验证”后仅TERM旧com.oplus.ipemanager:ble PID14492/start6053，boot8af470b3-5d53-40d1-8394-2f656d0ed503不变。系统约1.234秒自然重建PID31332/start82383，JSON新三字段出现、phase=READY，实际proc身份匹配。未主动连接/配对，不force-stop，不改bond，不重启平板/蓝牙/控制器。

最终控制器8188存活，DOCKED/link5/allowed=true，Hall stopped，无disable，scope cmp0。蓝牙前后目标AC:79均在Bonded devices中，ACL LE:Y，16字节加密，le_linkkey_known:T/le_encrypted:T，未因BLE宿主TERM断开该链路。

用户物理确认：“都正常，弹窗会自动关闭”（书写、振动、电量弹窗）。随后只读日志出现真实REAL_INPUT、新吸附ALREADY_BONDED，无DELEGATE_DISPATCHING；新JSON request_reason=request_displayed，READY保持。

原始材料均在/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/codex-activation/：
- stage2-backup-verified.json及stage2-backup/完整本机备份
- stage2-installed-raw.txt（安装/3份哈希/pm Success）
- stage2-host-term-raw.txt、stage2-activation-samples.json、stage2-activation-ready.json
- stage2-pre-restart-bluetooth.txt、stage2-post-restart-bluetooth.txt（目标在各自362行及shim record）
- stage2-post-activation-raw.txt、stage2-physical-confirmed-raw.txt

回滚独立命令：/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh rollback；备份/data/local/tmp/pen-stage2-reasons-backup-e5930d931dd4e36f。没有需要回滚的异常。请审核阶段2实机结果；阶段3的三次boot证据和入口建议另发，不并入本单元。阶段4未配对/冷启动等完整验收未完成。
