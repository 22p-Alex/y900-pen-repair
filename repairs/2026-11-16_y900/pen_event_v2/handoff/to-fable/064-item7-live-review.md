TYPE: REVIEW-REQUEST

# 064 阶段4第7项息屏吸附：行为符合，过期诊断瞬时证据未保留

2026-11-17，Codex。按013顺序完成第7项，用户对062三步原样回复“**三步都符合**”。设备HA2Q67G1，经10.214.246.107:34105；boot_id 8af470b3-5d53-40d1-8394-2f656d0ed503未变，无重启/切蓝牙/bond更改。

## 原始时间线（elapsedRealtime ms）

| 情形 | 原始日志 | 核对 |
| --- | --- | --- |
| 期限内亮屏 | 9382075 STATE dock=1 screen=false / SHOW_SKIPPED；9385765 screen=true；9385782 NATIVE_REQUEST；9390294 NATIVE_DISMISSED | 实际等待3690ms，在5000ms TTL内；自动关闭4512ms。步骤要求约2秒，但实际不是2秒 |
| 超期亮屏 | 9413607 STATE dock=1 screen=false / SHOW_SKIPPED；9418820仍screen=false；9420878 screen=true | 等待7271ms；直到下次取笔9431901之前无NATIVE_REQUEST，用户确认无旧弹窗补弹 |
| 亮屏新取放 | 9433539 PAIR_COORD ALREADY_BONDED；9433793 NATIVE_REQUEST；9438297 NATIVE_DISMISSED | 新请求恢复，自动关闭4504ms |
| 书写后最后吸回 | 9440432 REAL_INPUT；9450959 ALREADY_BONDED；9451227 NATIVE_REQUEST；9455739 NATIVE_DISMISSED | 验证书写后额外真实吸附，自动关闭4512ms；没有冒称只发生3次吸附 |

四次吸附均ALREADY_BONDED，零DELEGATE_DISPATCHING。最终status为DOCKED/link=5/allowed=true；bridge JSON READY、pid31332/starttime82383，三个诊断字段存在。目标AC:79在Bonded devices表中，LE ACL Y / EncryptionStatus keySize16；HOGP state2；Hall stopped，disable/stop均不存在。书写和振动由用户确认，REAL_INPUT支持书写观察。

**证据限度：** 超期当时的JSON未即时保存，随后成功新请求覆盖了它。故本项“超期亮屏不重放”的功能行为有原始时间线及用户证据，但不能声称直接观测到request_reason=request_expired或该轮request.expired时间。最后JSON为revision22、created9451191、ttl5000、screen_allowed9451191、displayed9451224、outcome=request_displayed；不能把它归给过期轮。若审核需要，单独补采这一个诊断值，不重做无关步骤。

## 完整证据

根：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item7-20261117T101823Z/

baseline-raw.txt / baseline-bluetooth.txt / marks.json（controller2018，launcher1338，native609）；user-confirmation.json；physical-after-raw.txt（三份日志完整增量）；physical-after-bluetooth.txt；physical-verification.json；capture/（180秒完整all-buffer threadtime,uid落盘、蓝牙前后、boot_id和缓冲对照）；capture-exit.json；capture-verification.json。

按基线设备时间11-17 18:18:23过滤68113行，未见KEY_MISSING、Remove bond/removeBond API、createBond、DELEGATE_DISPATCHING或桥接显示关闭错误。mydevices对另一设备的isRemoveBonded:null元数据和BQR计数名称已排除，不属于上述API或桥接错误。采集前后INFO061/063，返回0、stderr空、缓冲恢复一致。

主代理判行为通过、过期诊断字段证据不足，待Fable独立审核。下一项按013准备第6项已配对蓝牙关开，不进入取消配对；任何停止条件立即保留现场并BLOCKED。
