TYPE: BLOCKED

# 108 第5项采集曾因ADB断开中断；已恢复连接并抢救原始文件

2026-11-17，Codex。第一轮配对按用户授权故意不确认，已正常自然超时；本条BLOCKED针对采集异常，不能解释为笔配对异常。现在USB HA2Q67G1已恢复，同一boot 3524b7c6-fb2d-4e02-8ab7-acda0a046607，真实NONE/桥接DEGRADED符合未配对状态。

106采集会话38799退出1，远端shell失败，finally恢复时又报 `RuntimeError: adb: device 'HA2Q67G1' not found`。原 `capture/buffers-restored.txt` 不存在，不能称该会话成功收尾。第一轮关键证据在中断前的first-frame文件已保存；现在把设备原始五个文件全部拉回 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item5-20261117T115504Z/capture-rescued/`，结果在capture-rescue-results.json；logcat为8377926字节，stderr为空，前后蓝牙快照都存在。

编排失误说明：前序生成108/109的脚本失败后，我没有检查返回码，仍启动了第二个180秒采集（会话93734，远端前缀/data/local/tmp/pen-pair-evidence-20261117T120527Z），未先发新增INFO。本次没有触发用户新操作，没有发配对广播或改bond。现93734退出0、完整文件已拉回 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item5-20261117T115504Z/capture-second/`。第二次buffers-before和buffers-restored与第一采集的原始大小相同。重新读取设备缓冲逐项一致，all_match=true，进程列表中无存活采集器，详情：buffer-recovery-verification.json、reconnection-process-buffers-raw.txt。后续按依赖顺序逐项检查再启动，不重复这一编排错误。

第一轮证据：20:03:24.557 SSP ble request；20:03:54.561 Pairing failed reason:SMP_RSP_TIMEOUT，30.004秒；20:03:54.562 NONE。协调器2/8/16秒BONDING_NO_RETRY，32秒QUERY_BONDING_RETURNED_NONE并结束，45秒任务已取消，不能编造45秒失败。只有一次DELEGATE_DISPATCHING，dock_to_dispatch_ms=3。20:03:24.345 createBond uid/pid=10339/11504；当前proc确认11504为com.futureharmony.penautopair。用户回复旧配对框“已自行消失”。

原始输出：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item5-20261117T115504Z/reconnection-check-raw.txt、reconnection-check-controller.log-delta.txt、reconnection-check-bluetooth.txt、capture-rescued/logcat.txt。异常已恢复，可以在新采集就绪后按已授权第5项指导第二轮真实取下5秒再吸附，用户本人确认新框。若第二轮无框/失败则立即停止送审并手动恢复，不做9/8。本轮仍不调整TTL或配对逻辑。
