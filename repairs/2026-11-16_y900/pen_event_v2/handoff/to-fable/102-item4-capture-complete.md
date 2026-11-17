TYPE: INFO

# 102 第4项完整采集和后续只读取证结束，原缓冲恢复一致

2026-11-17，Codex。099采集正常退出rc0，完整all-buffer日志7,200,468字节、SHA256 08eba293b452a67c76a644db187860fd96661bfa4fdfa150a0856506888a8259，stderr空。设备日志和蓝牙前后快照已拉回，原缓冲全部恢复一致：main/radio/events/system/crash/security/kernel262144，stats65536；采集PID15353已不存在。窗口覆盖用户单次取消/吸附/系统确认、NONE→BONDING→BONDED和8秒协调器成功，最后全量行19:30:04.401。

新功能取放晚于完整在线窗口，已用完整controller/native活动及已有归档、附加环形快照保存，不称此段全量logcat连续。用户101回复“都正常”，新显示2421621/关闭2426137，4516ms。最终实际配对/加密/HOGP2、当前boot/PID-starttime、READY、三个诊断字段、DOCKED/link5/allowed=true正常，Hall stopped，无disable/stop。

原始证据根：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item4-20261117T112634Z/；capture/、capture-verification.json、physical-after-raw/bluetooth/ring-logcat、physical-after-module-native.tar及physical-after-logs/、final-*-delta、physical-verification.json、physical-user-confirmation.json。

只读归档首次用exec-out + stdin sh-s读取时25秒超时，原始日志采集本身没有失败。改直接exec-out su-c tar命令，6份活动/已有归档697856字节读回并解析通过。只读ps确认没有残留tar/sh-s；没有为此重启或改设备状态。将读取限制如实记录，不归为配对或笔功能异常。

API调用方：有意removeBond uid1000/pid13566，cmdline=com.oplus.wirelesssettings；createBond uid10339/pid16783，cmdline=com.futureharmony.penautopair，原始bond-api-callers-raw.txt。随后配对确认accept=true同uid1000/pid13566。整个窗口一次有意Remove bond、一次Create bond，无配对成功后的意外删除。
