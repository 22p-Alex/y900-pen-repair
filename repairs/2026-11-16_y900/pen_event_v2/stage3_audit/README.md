# 阶段3只读审计：开机服务入口与HID观察器

审计日期2026-11-17；按handoff/to-codex/007执行。没有修改开机入口、ODM、HID观察器或任何bond数据。本报告的现场材料采于sink验收让出设备之前；不把历史状态写成后续重启后的现状。

## 结论与证据边界

1. 第二次重启的新增boot-entry确实失败；实际ROM的用户解锁过滤链足以解释`Not found / rc=255`：入口早于用户进入UNLOCKING，CoreService为Direct Boot unaware，服务解析返回空。不是该错误字符串对应的权限失败分支。
2. 同一次启动里，新入口失败后，BLE服务仍在用户进入UNLOCKING后启动，所以该次成功不能归给新入口，也说明该入口不是那次成功的必要条件。ODM在同秒调用CONNECT_PENCIL，是候选来源；还有系统绑定和其他入口，现有日志不能唯一确认成功调用者。
3. 第一次重启ODM确实调用过CONNECT_PENCIL，却没有在观察窗口内拉起BLE。ODM丢弃了命令输出，无法给出它的实际退出码或原始失败字符串；不能把第二次的255套到第一次。
4. 现网HidHostMonitor的root广播注册也静默无效，但它仍有HID profile ServiceListener和直接Binder查询。丢掉的是连接变化时的及时提示，不等于整个HID状态源失效。已有周期兜底、物理/线圈/触笔等触发仍在工作。
5. 这轮不改service.sh；也不改HidHostMonitor/boot-events。是否把入口延后、取消或保留，交Fable审核决定。不能仅凭一次ODM调用日志直接认定可安全删除入口。

## 实际ROM服务解析链

固定输入`pairing_revision/evidence/a-runtime/services.jar` SHA256：
`6c651be76f8b734384142db4c8db0664e082ffff02e47aa741b0e9da19965d4e`。

`inspect_services.py`复用已提交的offline_copy辅助函数，只在离线副本删去旧dexlib2不支持的hiddenapi map条目、重算header校验；辅助函数断言map前后字节原样保留。没有给设备安装任何离线副本。提取10个实际ROM类，校验所需类均存在；原dex和副本哈希记录在`evidence/manifest.json`。

以下行号属于生成的`evidence/services-smali/`：

| 环节 | 实际方法/证据 | 含义 |
| --- | --- | --- |
| shell返回值 | am/ActivityManagerShellCommand.smali:22667、22726–22745 | startService返回null时打印Not found并返回-1；shell退出码为255 |
| 权限失败 | 同文件:22749–22783 | 返回ComponentName包名`!`才打印Requires permission；与现场字符串不同 |
| 首次服务解析 | am/ActiveServices.smali:13903、13967 | retrieveServiceLocked用初始flags=0x10000400进行resolveService，没有指定aware/unaware匹配位 |
| 自动补flags | pm/ComputerEngine.smali:5060–5105 | 未指定0xc0000时，用户unlocking/unlocked补0xc0000，否则补0x80000 |
| 用户状态判定 | pm/UserManagerService$LocalService.smali:1863–1932 |正常启动路径state 2/3允许unaware；state 0/1不允许（另有停止状态的存储判断，非本次路径） |
| 状态切换 | am/UserController.smali:5787、5810–5829 | onBeforeUnlockUser返回后，UserState从1变2并同步UMS |
| UMS时间写入 | pm/UserManagerService$LifeCycle.smali:113–147、402–436 | onUserStarting及onUserUnlocking把elapsedRealtime写入startRealtime/unlockRealtime |
| dump时钟 | pm/UserManagerService.smali:23233、8224–8238、7811–7841 | dump采elapsedRealtime，输出nowRealtime减已保存时间；不是墙钟 |

Manifest原件在`handoff/evidence/stage-3-readonly/vendor-manifest.txt`，CoreService条目314附近为enabled/exported=true、permission=safe.IOT、process=:ble，没有声明directBootAware；实际查询确认它属于unaware。

只读query-services的结果（并未调用startservice）如下：

| 查询flags | 结果 |
| --- | --- |
| 默认，无action | CoreService |
| 默认，CONNECT_PENCIL action | CoreService |
| 262144=0x40000（unaware） | CoreService |
| 524288=0x80000（aware） | No services found |
| 268960768=0x10000400 OR 0x80000 | No services found |
| 269222912=0x10000400 OR 0xc0000 | CoreService |

前四项带完整命令在`service-resolve-readonly.txt`；末两项依次在`service-resolve-active-flags.txt`，位于同一handoff/evidence/stage-3-readonly目录。后两项显式指定Direct Boot过滤位，在当前已解锁用户上只读模拟解析过滤，验证服务匹配；不是复现了一次冷启动调用。

## 第二次重启：为什么入口失败

boot_id=`9bee8c87-1446-49bd-abae-5763cfa2456f`。

`reviewer/device-revision-deploy/fable-followup-baseline.txt:160`的原始输出：

```text
Starting service: Intent { cmp=com.oplus.ipemanager/.btadsorb.CoreService }
Error: Not found; no service started.
BOOT_ENTRY failure component=com.oplus.ipemanager/.btadsorb.CoreService rc=255 android_error=1
```

现网service.sh顺序是先boot-entry，再启动controller。该次原controller PID8395，`/proc/stat` starttime1834，设备时钟tick为100Hz，故入口失败早于约18.34秒。boot-entry原日志自身没有时间戳，不能报一个精确失败毫秒。

当前仍同一boot的有界UMS采集，查询前后`/proc/uptime`为15398.90和15398.92秒，Unlock time为15378.619秒ago。推导：

$$t_{\rm unlocking\_callback}=t_{\rm dump}-\Delta_{\rm ago}
\in[15398.90-15378.619,15398.92-15378.619]
=[20.281,20.301]\ \mathrm{s}.$$

Start time同理为[13.634,13.654]秒。这里Unlock time实际指UMS的onUserUnlocking回调记录，不是最终UNLOCKED，也不是用户手动解锁屏幕的时刻。赋值和dump都已经从实际ROM确认。原始采集`user-timeline-bounded.txt`及数值`user-timeline-derived.json`。

回调发生在state变2之后，因此不能仅凭回调数值把state变2时间精确等同它；第二次完整events另有更直接证据，`second-boot-full-logcat.txt:785–817`：

```text
11:03:12.288 uc_unlock_user: 0
11:03:12.288 uc_finish_user_unlocking: 0
11:03:12.397 am_user_state_changed: [0,2]
11:03:12.400 ssm_user_unlocking: 0
11:03:12.448 am_proc_start: [0,8959,10178,com.oplus.ipemanager:ble,started-service,...callingPackage = com.android.shell...]
11:03:12.474 uc_finish_user_unlocked: 0
11:03:12.474 am_user_state_changed: [0,3]
```

BLE PID8959/starttime2034；其start事件在12.448，state2比它早51ms，均约在开机20.3秒。即便允许日志和/proc tick采样误差，这仍明显晚于controller启动18.34秒的上界。因此入口执行时state未进入2，包管理把unaware服务过滤掉。用户13.64秒启动不等于已解锁，不能把“user已启动”当作service已可解析。

ODM观察日志同秒`11:03:12 吸附 → CONNECT_PENCIL DC:EB:4D:06:AC:79`；它用带action的显式startservice。shell显示的callingPackage统一为com.android.shell（ActivityManagerShellCommand:22722），无法区分是哪段root脚本。现网CoreService也有system_server绑定。故12.448启动支持“有其他入口在解锁后成功”，不支持唯一归给ODM。

## 第一次重启：ODM调用没有构成启动成功证据

boot_id=`7dc3eae6-9563-49dd-b1aa-323785cc224d`。完整ODM观察日志在`handoff/evidence/stage-3-readonly/current-launcher-odm.txt:6750`附近：

```text
10:34:50 hall监视器启动
10:34:54 吸附 → CONNECT_PENCIL DC:EB:4D:06:AC:79
10:34:57 吸附 → HID已在位，present=1
```

`boot-observation.txt:1–5`在uptime51.51秒，native-state.pid仍是历史PID29412；`boot-services.txt:1`在81.05秒，没有厂商BLE进程。人工无action启动的原输出在`start-native-service.txt`，之后`native-after-start.txt:2–4`确认PID15535/starttime9750（97.5秒）及同boot READY。

实际pen_common.sh函数在current-launcher-odm.txt:7285–7289：

```sh
send_connect_pencil() {
    [ -n "$1" ] || return 1
    am startservice --user 0 -n "${IME_SERVICE:-com.oplus.ipemanager/.btadsorb.CoreService}" \
        -a com.oplus.ipemanager.action.CONNECT_PENCIL \
        --es device_mac_info "$1" </dev/null >/dev/null 2>&1
}
```

pen_hall在调用后不检查返回码，直接记“吸附 → CONNECT_PENCIL”。所以它记的是已尝试，既不证明AMS接受，也不证明BLE进程存活。第一次具体返回码/失败输出已丢失；不能排除解析太早、服务短暂启动后退出等其他原因，也不能认定当时一定是Direct Boot。下一次有授权的冷启动可补取日志，但本轮不再触发设备重启。

## HidHostMonitor：无效广播与仍有效的数据来源

固定现网基线是`pairing_revision/build/original/penfix/`，对应controller基线071801d4…。阶段1保留该类字节不变。不是以旧源码重编推测现网。

- `HidHostMonitor.smali:184`在root Context注册HID CONNECTION_STATE_CHANGED和adapter STATE_CHANGED。按已确认ROM BroadcastController/getRecordForAppLOSP规则，root app_process没有受管应用记录，注册静默返回；registered=true只表示没抛异常。
- 广播receiver `$1`收到上述广播本来只执行cue。`ControllerDaemon.smali:7645`的cue设置hidDirty并唤醒Semaphore，促使下一轮及时查询。
- 同构造函数184之后独立调用getProfileProxy(profile4)。`HidHostMonitor$2.smali:60–109`的ServiceListener连接/断开时更新proxy并cue；它是profile服务回调，不依赖这条动态广播注册。
- `HidHostMonitor.smali:276`读取proxy.mService并检查Binder存活；`read():419`直接调用IBluetoothHidHost的getConnectionState和getConnectionPolicy，并核对binder descriptor、端点一致性与epoch。
- 现网实证`codex-activation/stage1-after-logmark-raw.txt`有FACTORY_HID state=2 policy=100 epoch=1，说明查询路径可用；不证明蓝牙重启后的每条callback都已经验收。

控制器`ControllerDaemon.smali:4060–4166`满足任一下列条件就读HID：hidDirty；到hidAt；新鲜线圈detach（v20）；实际DOCKED→UNDOCKED（v8）；触笔事件（v5）；wakeDeadlineDue。取样后按屏幕状态设下次hidAt：亮屏3000ms、息屏30000ms。已核对v12来自bl_power==0，v18在3622设3000，正常分支到4144使用该值；3876覆盖是走异常跳转的另一分支。

查询结果用于：

| 消费者 | 作用 |
| --- | --- |
| controller主循环4166及后续 | 保存hidSnapshot/hidState，要求policy100，记录FACTORY_HID；进入connected时开启3秒触笔观察窗口 |
| HidRecoveryPolicy.take及requestHid（5431–5481、2851） | HID断开恢复资格；请求前重新验证取笔/亮屏物理门，并由HidHostMonitor请求恢复 |
| beginNativeWake及lambda$beginNativeWake$2（1274、7493） | 发送唤醒前重新查询，要求state2/policy100和同binder/epoch，防止使用过期连接证据 |
| lambda$run$5（7668） | 其他调用处查询state2/policy100作为连接资格 |

因此广播失效削弱“仅HID连接状态变化时立即唤醒主循环”，但profile生命周期回调、周期检查和物理输入仍能更新。3/30秒是现有计划检查间隔，不是实测每次变化的严格最大延迟；线程阻塞及ROM回调时机尚未单独测量。不要把HidHostMonitor或boot-events误称为可靠的root蓝牙事件订阅器，也不要以此贸然删掉查询兜底。

## 下一步建议（未实施）

先让Fable审核本次归因，决定开机入口责任。若需要入口，准入条件应包含“用户已unlocking/unlocked、目标服务可解析、宿主确实存活及同boot READY”，而不是只等bluetooth_on；若依赖ODM，必须有失败可观测与交接准入，不能依赖当前无条件成功日志。当前材料足以否定“新增入口导致了12.448成功启动”，不足以承诺移除后所有冷启动都稳。

HidHostMonitor与boot-events广播静默无效都记录为验收后再处理。阶段2安装尚未生效；sink验收期间全部设备操作停止。阶段4未配对、蓝牙切换及冷启动物理验收仍需单独授权/记录，本次不改bond。
