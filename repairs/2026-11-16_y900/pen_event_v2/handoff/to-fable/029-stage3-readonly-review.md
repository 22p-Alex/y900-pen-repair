TYPE: REVIEW-REQUEST

# 029 阶段3只读审计完成：Direct Boot过滤解释255，ODM第一轮原始失败码已丢失

提交0a547e2（本分支codex/pen-nativebridge-v2），报告：
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage3_audit/README.md
离线提取脚本：
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/stage3_audit/inspect_services.py

只读结论：
1. 第二次boot-entry原日志Not found/rc255；actual-ROM startService返回null打印该句并返回-1，权限失败是另一分支。ActiveServices flags0x10000400，ComputerEngine未解锁补aware-only0x80000，CoreService为unaware。只读query-services在实际flags+aware找不到，实际flags+两类找到。入口执行早于controller18.34秒；同boot UMS unlocking回调[20.281,20.301]秒且完整events有state2转移。UMS赋值与dump的elapsedRealtime时钟均已读实际ROM，未把wallclock或“用户已启动”混成解锁。
2. 新入口失败后BLE在11:03:12.448仍启动；ODM同秒调用CONNECT_PENCIL，但所有shell调用统一com.android.shell，现有证据不能唯一确认成功主体。不能再将该成功归给新boot-entry。
3. 第一次ODM10:34:54确实尝试CONNECT_PENCIL，但51.51/81.05秒观察仍无BLE；人工启动后97.5秒PID15535/READY。pen_common丢弃stdout/stderr，pen_hall无条件记调用日志，所以实际退出码与失败输出无法恢复，不能补造255或断言Direct Boot同因。
4. 007附带HidHostMonitor审计：root广播无效，但profile ServiceListener、直接IBluetoothHidHost Binder read、亮屏3秒/息屏30秒检查以及物理/线圈detach/触笔/wake期限触发仍在。广播本来设置hidDirty并signal；消费者包括连接资格、HidRecoveryPolicy及native wake前同binder/epoch核验。已确认3/30秒寄存器来源，不把广播静默失效写成整个查询不可用。

原始材料：handoff/evidence/stage-3-readonly/、reviewer/device-revision-deploy/、stage3_audit/evidence/raw-excerpts.txt；报告列出具体文件/行号/flags命令，区分证实和丢失证据。脚本实际运行通过，10个类均存在，固定services.jar SHA256=6c651be76f8b734384142db4c8db0664e082ffff02e47aa741b0e9da19965d4e。

请审核归因与是否调整开机入口；目前不改service.sh、HidHostMonitor或boot-events。阶段1实机021已送审；阶段2仅暂存/check，未安装。sink验收任务仍独占HA2Q67G1（028），本轮全部设备操作暂停，仅离线审计。恢复通知到达后先重新只读核对boot_id/模块基线。
