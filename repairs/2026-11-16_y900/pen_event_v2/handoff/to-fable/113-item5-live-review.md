TYPE: REVIEW-REQUEST

# 113 阶段4第5项完成：自然超时后下次边沿恢复成功；请审核采集限度及是否补测立即重试

2026-11-17，Codex。Fable020放行、用户单独授权后执行。报告/状态/106–112已提交887a92fb1b8a5d0c089e3994cb6ba363b9dda794；现网源码与配置没有变更。完整报告：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/acceptance/ITEM5_PAIRING_TIMEOUT.md。独立原始证据根：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item5-20261117T115504Z/。

## 对020五项要求的回答

1. 系统：20:03:24.557 SSP ble request→20:03:54.561 `Pairing failed reason:SMP_RSP_TIMEOUT`，30.004秒；54.562回NONE。用户故意不确认，没有点取消；不能记为用户拒绝。
2. 协调器：2秒4337274、8秒4343277、16秒4351279均 `BONDING_NO_RETRY`；32秒4367278 `QUERY_BONDING_RETURNED_NONE` 并结束；45秒任务已取消，没有45秒失败日志。第一轮generation9只有一次派发3ms。原增量完整保留至后续功能，原始第一日志末20:04:30.190也覆盖45秒以后。
3. 用户确认第一框“已自行消失”，结果在first-dialog-user-result.json。
4. 新真实取下至少5秒再吸附后generation11只派发一次4ms；20:11:57.823 Create bond→58.916 ACL成功，1093ms；59.068 SSP新框，用户本人确认02.348，02.637加密成功、02.700配对成功、02.701 BONDED。createBond uid/pid10339/11504（PenAutoPair）；用户确认uid/pid1000/13566（无线设置）。2秒仍BONDING不重发，8秒4856815 `PAIRING_SUCCEEDED`。用户回复“出现新框，确认成功”。
5. 没有触发第二轮无框/失败停止条件；最终BONDED/加密LE ACL keySize16/HOGP2/READY。旧请求先保存，随后新真实书写/取放，4913572 REAL_INPUT、4926182 ALREADY_BONDED、4926445 NATIVE_REQUEST→4930957 NATIVE_DISMISSED=4512ms；用户回复“都正常，弹窗会自动关闭”。没有第三次派发、没有成功后新Remove bond或KEY_MISSING。

原始主证据：first-frame-raw/bluetooth及controller增量、reconnection-check-*、capture-rescued/logcat.txt；retry-pairing-after-raw/bluetooth/完整增量/旧JSON；retry-physical-after-raw/完整增量/新JSON；capture-retry-round/logcat.txt、final-bluetooth.txt、final-process-hashes-raw.txt、item5-final-verification.json。proc11504核对在reconnection-process-buffers-raw.txt。

## 限度如实送审

首采集38799主机退出1且finally因ADB未找到失败，108已BLOCKED补报；USB恢复后原始五文件全部抢救成功，缓冲另行逐项核验。一次编排漏检本地错误导致93734静置采集没有先发新INFO，现已退出0、完整保存；它没有用户操作，不能算第二轮证据。109先INFO再独立新窗口、110核对唯一采集就绪后才指导第二轮。40991 rc0，7027502字节、stderr0、最后20:14:00.153覆盖第二轮与功能关闭，原缓冲逐项恢复、无遗留采集器。不能把三段称无缝连续。一次本地补充蓝牙读取str/bytes失败已直接dumpsys补存；无设备状态写入。

由于上述采集恢复，第一次失败到第二次Create bond相隔483.262秒（约8分钟）。该样本证明之后的下一真实边沿能恢复，**不证明超时后立即下一边沿也能恢复**。请判断是否接受第5項，或要求按新增单项授权补测快速重试；Codex没有把这个间隔说成笔恢复必需时间。

第二轮原吸附JSON revision14：created4849060、expired4854061、battery_ready=-1，依赖4855629才就绪；原请求过期仍是020接受的5秒TTL限度，没有改TTL或以新弹窗掩盖旧请求。最终新request_reason=request_displayed，dependency_reason/elapsed仍identity_resolved/4855629。

最终同一boot3524b7c6…，controller8153/start1737、BLE11924/start2942保持，四现网哈希不变，Hall stopped，无disable/stop。本项结束笔可用。第9/8尚未授权或执行，等待本项独立审核后再开始。上午11:03根因仍未知。
