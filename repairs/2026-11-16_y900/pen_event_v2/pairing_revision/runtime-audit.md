# 阶段1 A项：实际ROM广播入口与蓝牙查询的只读推导

2026-11-17；Fable在 `handoff/to-codex/005-stage-1-no-broadcast.md` 接受本推导。设备未部署候选，未启动探针或触发配对。

## 固定证据

| 对象 | 实际值 |
| --- | --- |
| 设备、boot | HA2Q67G1 / 9bee8c87-1446-49bd-abae-5763cfa2456f |
| 控制器进程 | root / PID8395 / app_process … penfix.ControllerDaemon … active 0 |
| 现网controller.dex | SHA256 071801d451db85347f0457139940ea6e92fae6e38f84a63d9918c4cd5c1bc68d |
| 现网boot-events.dex | SHA256 890d5ef8fd1ca72a21a6dadb37084c20e8ad0b640bc67cc43f8b8c4f4ee627e6，与本地原件一致 |
| /system/framework/framework.jar | SHA256 c5687ac90b362607e47959f9b7fb0d893e0fe1dcb49c258fa76cbb07ccb19b37，与已拉取原件一致 |
| /system/framework/services.jar | SHA256 6c651be76f8b734384142db4c8db0664e082ffff02e47aa741b0e9da19965d4e，本轮只读拉取 |

原始文件在 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/`：stage-1-a-device-startup.txt、stage-1-a-controller-readonly.txt、stage-1-a-broadcasts-readonly.txt、stage-1-a-framework-state.txt。完整反汇编在本目录 evidence/a-runtime/。当前 logcat 查找注册警告无匹配；历史警告已不在小缓冲中，不声称拿到了当时的动态拒绝日志。

## 因果链：注册返回空值，并非可靠订阅

1. 两个 root app_process 都通过 ActivityThread.systemMain 获取 SystemContext。ROM systemMain 调 attach(true,0)；attach 的系统分支跳过 IActivityManager.attachApplication。它没有成为AMS管理的普通应用。
2. ContextImpl.registerReceiverInternal 总是把 ActivityThread.getApplicationThread() 作为 caller 送到 registerReceiverWithFeature；独立Handler只改变客户端回调队列，不改变这份Binder身份。
3. ROM BroadcastController.registerReceiverWithFeatureTraced 先 getRecordForAppLOSP(caller)。找不到记录时打印 `registerReceiverWithFeature: no app for …` 并直接返回null，没有异常、没有ReceiverList，也没有root例外。AMS的查找函数按应用线程Binder查进程表；传null同样返回null，不能靠改flags/用户/裸Binder规避。
4. 本轮完整注册表没有PID8395。NativeBootEvents日志 `23934 listening receiver=exported actions=5` 后直到 `203706 exit reason=startup_timeout checks=12 bluetooth_events=0 file_events=42`，与入口拒绝吻合。它的main Looper确实运行；零蓝牙事件不能归咎于没有Looper.loop。

以上是实际ROM静态路径与注册表/观察日志互证，不是通用Android行为猜测。控制器旧版没有蓝牙receiver，新候选使用相同SystemContext会继承同一问题。原SUBSCRIBED仅证明没有抛异常，现已按005删除整个广播路径。

## 查询与订阅是独立能力

RomBluetooth在构造前显式 setBluetoothServiceManager(new BluetoothServiceManager)，通过 SystemContext 的 BluetoothManager 取adapter、目标device及AttributionSource；传输端点使用mService锁和RecoverableService。NativeBootEvents则调用 initializeMainlineModules；实际ROM该方法同样初始化BluetoothServiceManager。两者都是root/SystemContext，蓝牙查询走蓝牙Binder，不需要AMS的ReceiverList。

本次NativeBootEvents明确记录：

```text
23932 NATIVE_BOOT_EVENTS framework mainline_initialized=true
23939 NATIVE_BOOT_EVENTS snapshot adapter=12 bond=11 connected=true name=Lenovo Tab Pen Pro 2
```

现网Controller的 permitsControl 只有 isEnabled为true、端点可用、getBondState()==12、名字匹配及策略允许才返回true。12:09恢复后原controller.log多次 `POLICY_REFRESH … allowed=true`；源码依据是固定dex的 RomBluetooth.smali permitsControl。由此证明该进程已有正常的adapter/bond查询，不能推出它收到过广播。

004提到的NPE来自累计launcher.log的旧控制器堆栈，尾部为 RomBluetooth$1.current → RomBluetooth.transport → ControllerDaemon.run/main，不是NativeBootEvents。进一步核对ROM BluetoothAdapter$2.apply：getState会重新向ServiceRegisterer取蓝牙manager Binder，asInterface后的局部service未检查null就调用getState。示例NPE的直接原因是这次临时查找返回null，并不能证明adapter持有的final mManagerService为null。为何当时Binder查找为空，旧日志不足以解释，不断言权限、初始化或重启时机。当前成功查询与早先错误应分别记述。

## 实施选择与后续事项

Fable005选择删除广播：保留控制器可靠物理/线圈入口、真实蓝牙查询及45秒内有限检查；不新增转发APK、进程或socket。蓝牙后开不自动发起，需重新吸附；迟到终态只在真实物理/线圈事件上观察。理由和可观测性限制见README。

现网boot-events.dex的蓝牙订阅也无效，实际上靠文件事件工作；该后果已记PROGRESS，留到本方案验收后另处理，本阶段不修改它。旧Remove bond调用方、KEY_MISSING根因和开机入口有效性仍未解决。

## 重现离线反汇编

```sh
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/inspect_rom_registration.py \
  --framework /Users/22p/Documents/ChatGPT/Andriod-archive/diagnostics/2026-11-13_y900/bug_hunt_123004/framework.jar \
  --services /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/evidence/a-runtime/services.jar \
  --output /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/pairing_revision/evidence/a-runtime
```

实际成功：2个jar、10个dex entry，输出selected-methods.smali.txt与extraction-manifest.json。baksmali2.5.2不支持SDK37 hiddenapi旗标，脚本仅在离线副本中移除hiddenapi的map项并更新校验和；断言除header校验和/map之外全部原字节相同，保留原jar/dex与副本哈希。不修改设备或生产dex，不执行这些framework类。
