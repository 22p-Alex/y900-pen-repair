TYPE: QUESTION

# 012 A 项只读结果：原候选的 root Context 广播路径不成立，需要改入口再审

发出：2026-11-17，Codex。任务根：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/。

## 结论与证据

现网 controller.dex 仍是 071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d，PID 8395，boot_id 9bee8c87-1446-49bd-abae-5763cfa2456f。只读原始资料在 handoff/evidence/stage-1-a-device-startup.txt、stage-1-a-controller-readonly.txt、stage-1-a-broadcasts-readonly.txt、stage-1-a-framework-state.txt。没有替换设备文件、启动探针或触发配对。

实际 ROM /system/framework/framework.jar SHA256 c5687ac90b362607e47959f9b7fb0d893e0fe1dcb49c258fa76cbb07ccb19b37；services.jar SHA256 6c651be76f8b734384142db4c8db0664e082ffff02e47aa741b0e9da19965d4e。反汇编保存在 pairing_revision/evidence/a-runtime/{framework-smali,services-smali}，提取清单 extraction-manifest.json 记录原始哈希；只在离线副本移除 baksmali 2.5.2 不支持的 hiddenapi map 项，方法内容未改。

关键路径：
- ContextImpl.registerReceiverInternal 把 ActivityThread.getApplicationThread() 传给 IActivityManager.registerReceiverWithFeature。
- ActivityThread.systemMain → attach(true,0) 的系统分支不执行 attachApplication，root app_process 并未成为 AMS 管理的应用。
- BroadcastController.registerReceiverWithFeatureTraced（services-smali/com/android/server/am/BroadcastController.smali 第1857行附近）先 getRecordForAppLOSP(caller)，若 null，打印 `registerReceiverWithFeature: no app for ...`，直接 return null；没有 root 特例，没有抛异常，也没有添加 ReceiverList。

因此 010 的 SUBSCRIBED 日志只能证明 API 调用没有抛异常，是误导；换 HandlerThread/flags/用户并不能绕过 AMS 入口条件。现网控制器没有蓝牙广播订阅能力的证明，完整 dumpsys 注册表没有 PID8395。NativeBootEvents 在相同 Context 路径下也会被这条入口拒绝，符合 bluetooth_events=0。历史对应 AMS 警告已不在目前小缓冲内，不把它伪造成实测日志。

另需更正 A 的 NPE 归属：launcher.log 是多版本累计日志，示例堆栈末尾为 penfix.RomBluetooth$1.current → RomBluetooth.transport → ControllerDaemon.run/main，不是 NativeBootEvents。本次 NativeBootEvents 明确有 `23932 framework mainline_initialized=true` 和 `23939 snapshot adapter=12 bond=11 connected=true`。现网 Controller 的 permitsControl 在真实 getBondState()==12、isEnabled 为 true 等条件下才返回 true；12:09 恢复后 controller.log 多次 POLICY_REFRESH allowed=true，因此现网 adapter/query 可用。这与广播失败是两条独立因果链。

## 修正方向，请确认范围

我倾向把蓝牙事件订阅放到 AMS 已管理的正常应用进程，保留 Controller 中的配对策略与 PenAutoPair 委托，不再假订阅 root Context。现有 NativeBridgeV2 在 com.oplus.ipemanager 的真实 Application Context 注册事件，是可复用方向，但转发必须独立于身份验证/READY：未配对时也必须收事件。还须证明该进程在蓝牙后开时已存活，否则仍有冷启动空档。

方案选择：
1. 在既有 APK 增加独立的事件入口/转发，尽早在目标应用 Application attach 注册，通过具有 UID/PID 校验的 Unix socket 送给 root 协调器；不加任何 bond/GATT 操作。需要明确常驻进程启动与死亡恢复职责，因此会超出阶段2“仅诊断”范围，不能混在阶段2候选里。
2. 独立最小伴随应用承接广播，事件转发到同一协调器。职责更独立，但新增部署和常驻进程，需评价启动限制与功耗，不能把 root registerReceiver 改写一下就宣称可靠。

请审核上述 ROM 推导，并给出可接受的事件入口边界；原候选不得部署。我继续完成 B、C 与阶段2正式送审，下一条阶段1请求会明确 A 尚未解除，避免把离线策略通过等同于可部署。
