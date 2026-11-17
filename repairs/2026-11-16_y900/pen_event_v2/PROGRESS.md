# 重构进度

更新：2026-11-17；阶段0/1/2已生效，阶段3开机入口已移除并经冷启动验证，阶段4九项已执行完毕。145总审请求后，用户因Fable下线明确改由Codex自行审阅决定；本轮按已接受的能力边界自审通过并收尾，见reviewer/FINAL_SELF_REVIEW.md，无需等待Fable恢复。验收没有改源码、现网文件、TTL或密钥，没有push。

版本记录：用户改为亲自审批后，六份自审文档已提交为c2dfe1e6c7218beb6eac050518844cc96eddebb2；原始日志和产物未提交。21:27只读ADB再次核验通过，先前148的审批/提交阻断已解除，见handoff/to-fable/149-approval-restored-live-recheck.md。设备实现和配置保持此前已提交版本，无新部署或重启。

| 层 | 范围 | 当前状态 | 还需完成 |
| --- | --- | --- | --- |
| 第一层 | 原生弹窗桥接：订阅、身份握手、请求保留、生命周期；本轮配对恢复 | 实现和安装完成；阶段4六项目标通过、三项被已接受限度解释；用户授权Codex最终自审通过，限定范围收尾；最后成功快照笔已配对可用 | 初始在位自动弹窗、慢配对原请求TTL及静置连接限度保留；旧Remove bond主体未知；后续改动独立设计和验收 |
| 第二层 | 事件通道：重建、溢出对账、可靠接收 | 设计与现网 dex 往返基线已完成；尚未修改现网控制器 | smali 局部补丁、非目标方法零差异、通道失效/恢复验收 |
| 第三层 | 去掉固定 tick：屏幕、hall 存活、一次性 deadline | 设计已完成；尚未实施 | 核验唤醒/通知能力，选择 hall 服务事件机制，再改等待策略并测后台与功耗 |

## 阶段4最终九项判定

执行顺序3→7→6→1→2→4→5→9→8。分类针对各项目原目标，不用后续取放恢复覆盖初始静置结果；“可重复失败”没有在本轮新增复测证据。取消配对四项均分别获用户同意，整机重启均逐次同意，框仅由用户本人确认。第8项额外一次重启也单独获准。

| 项目 | 判定 | 依据与实际限度 |
| --- | --- | --- |
| 1 已配对、冷启动在位 | 被已接受限度解释 | Fable018连接通过；初始无弹窗，重新取放正常/4515ms关闭；原初始自动显示目标未达到 |
| 2 已配对、冷启动不在位 | 目标通过 | Fable019；初始UNDOCKED，READY后吸附即显示，功能正常；4505/4515ms关闭；既有密钥首次加密成功 |
| 3 连续取放 | 目标通过 | Fable015；三轮正常、取下关闭1399ms、保持关闭4513/4511ms，无配对派发 |
| 4 取消配对后重新吸附 | 目标通过 | Fable020；新边沿3ms单次派发、8秒检查BONDED，功能4516ms关闭；配对原吸附5秒请求过期另列已知限度 |
| 5 不确认至超时再吸附 | 目标通过 | 系统30.004秒自然超时，BONDING不重发、32秒结束旧轮；新边沿4ms单次恢复，功能4512ms关闭；重试延后483.262秒，超时后立即重试子条件证据不足 |
| 6 已配对蓝牙关开 | 目标通过 | Fable017；保持吸附自动回连、既有配对密钥加密，之后功能正常；未重新派发配对 |
| 7 息屏吸附/亮屏 | 目标通过 | Fable016接受行为及瞬时过期JSON未保留的限度；期限内显示、期限外不补旧弹窗、新吸附正常 |
| 8 未配对、冷启动在位 | 被已接受限度解释 | 第一次未吸附、前提不成立，证据不足；第二次初始DOCKED单次5ms派发/45秒无进展；真实新边沿3ms单次配对恢复、功能4511ms关闭；ADB中断后远端资料补拉并恢复缓冲 |
| 9 未配对且吸附时蓝牙关 | 被已接受限度解释 | 关时吸附及后开静置0派发、无框/未自动连接，符合005/021收缩；新边沿3ms恢复、功能4514ms关闭 |

第5/9/8项原始材料分别在：

- `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item5-20261117T115504Z/`
- `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item9-20261117T122804Z/`
- `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item8-20261117T124000Z/`

对应报告在acceptance/ITEM5_PAIRING_TIMEOUT.md、ITEM9_BLUETOOTH_OFF.md、ITEM8_UNPAIRED_COLD_BOOT.md；已配对五项和第4项的原始审核仍保留在handoff/to-codex/015–020。采集范围、断开、延迟和缺失均按各报告记录，不宣称全程无缝。

## 最终现网与收尾状态

第8项结束时的成功快照在下文保留。先前两次ADB查询因自动审批服务502未执行；用户亲自审批后，北京时间21:27:02已完成新的只读核验：同一boot、controller8227/start1734、launcher3450、BLE13527/start2859仍存活，BONDED/加密HOGP2、READY/DOCKED/link5/allowed=true，四哈希保持，Hall stopped、无disable/stop，八缓冲恢复且无配对采集器。新证据在handoff/evidence/final-self-review/recheck-20261117T132701Z/，11项只读核对全部成立；没有重复物理验收或任何设备写操作。

最后只读核验boot_id `ae41b4ad-977f-45e9-a8b8-8197f3fb43f8`：controller8227/start1734、launcher3450、BLE13527/start2859存活且命令行正确；实际BONDED、LE加密keySize16/HOGP2，桥接READY，DOCKED/link5/allowed=true，Hall stopped，无disable/stop。用户最终确认“都正常，弹窗会自动关闭”，原始显示时间568465→572976=4511ms。三个诊断字段存在，request_reason变为request_displayed，dependency_reason及其时间仍identity_resolved/320043。

| 现网文件（/data/adb/modules/pen_controller/） | SHA-256 |
| --- | --- |
| service.sh | 26d2e794f6318b5ee8014a99ffbfcdf4cd48ca302ff955d2fa625d0ed732acc5 |
| controller.dex | 1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e |
| adapter.apk | e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225 |
| boot-events.dex | 890d5ef8fd1ca72a21a6dadb37084c20e8ad0b640bc67cc43f8b8c4f4ee627e6 |

所有有界配对采集已结束；八个logcat缓冲恢复为main/radio/events/system/crash/security/kernel各262144字节、stats65536字节，无活跃配对采集器。第8项最终证据为上述item8根下item8-final-verification-raw.txt、item8-final-processes.txt、item8-final-bluetooth.txt及item8-final-verification.json。现存第二新boot三段日志未见目标KEY_MISSING/Remove bond，不能证明未保留的早期日志也没有。

## 遗留问题与证据边界

1. **上午11:03密钥缺失及Remove bond主体仍未知。** 冷启动首次加密对照如下，完整来源/行号在acceptance/COLD_BOOT_ENCRYPTION.md。

   | 开机 | 首次目标笔加密 | bond记录 |
   | --- | --- | --- |
   | 11:03故障 | Encryption failed / HCI_ERR_KEY_MISSING | Create bond后Remove bond；对应Java调用方行已丢失 |
   | 15:43 sink第三轮 | Encryption success / HCI_SUCCESS | Bond Events 0 |
   | 18:38第1项 | Encryption success / HCI_SUCCESS | Bond Events 0 |
   | 18:51第2项 | Encryption success / HCI_SUCCESS | Bond Events 0 |

   本ROM外部Binder调用会打印两行：`BluetoothDevice: removeBond() for device=<MAC> called by pid=<PID> tid=<TID>`与`BluetoothAdapterServiceBinder: removeBond: device=<MAC>, from uid/pid=<UID>/<PID>`。有完整行可核对主体；shim记录有删除但缺行，只是调查内部路径的线索，须先核对日志完整性，不能凭缺行断言调用来自内部。
2. **两处root蓝牙广播订阅静默无效。** boot-events与HidHostMonitor的root app_process没有AMS受管理应用记录，ROM注册入口直接忽略；现网保留其他文件/查询等机制，本轮未改这两处。
3. **弹窗两个缺口。** 请求只在真实吸附边沿创建、只等5秒：开机一直在位不创建初始弹窗；配对/电量就绪超过5秒时原吸附请求过期，需新的取放。第1/4/5/9/8项均分别保存初始请求与后续正常显示，不改TTL。
4. **静置与服务启动限度。** 未配对且蓝牙后开不会自动请求，需要新取放；未配对冷启动初始在位可能无进展，本轮已实际观测。厂商笔服务通常开机约半分钟到一分钟才就绪，既有样本约29–62秒，本轮已配对约23/31秒READY；第8项有效boot约28.59秒服务启动，但配对之前WAIT_IDENTITY不是READY。
5. **关机/既有观察器清理异常保留。** NPE、DeadSystemRuntimeException、restore-hall的getprop: not found、旧PID缺失以及startup_timeout记录尚未处理；跨boot累计原文按新boot划分，不当作本轮成功配对后的新故障。第8项首个无效boot的BLE约199.63秒再次启动来源未知，控制器稳定。
6. **第二层、第三层仍暂停。** 尚未实施netlink通道失效/恢复与去固定tick；本次完成配对恢复、诊断字段及入口移除的限定验收，不宣称完成全事件驱动重构或完成功耗验收。

## 各安装单元回滚（只记录，未执行）

脚本和备份只读核验见item9证据根rollback-readonly-inventory.txt。以下是设备root shell命令；不会自动删除disable，也不在本轮额外重启激活。

```sh
# 阶段3：恢复移除前的service.sh；磁盘恢复，下次新launcher生效
/data/adb/ksu/bin/busybox sh \
  /data/local/tmp/pen-boot-entry-removal-26d2e794f6318b5e/device-entry-removal.sh rollback

# 阶段2：原APK与service哈希；当前须先回滚阶段3
/data/adb/ksu/bin/busybox sh \
  /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh rollback

# 阶段1：原controller.dex；磁盘恢复，激活另需控制器重启
sh /data/local/tmp/pen-pairing-stage/rollback-controller.sh \
  1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e
```

阶段2脚本service门只接受6527f1bb…或f019e673…，当前26d2e794…不能直接回滚阶段2；完整回退顺序为阶段3→阶段2→阶段1。阶段3备份service为f019e673…a93c，阶段2原service为6527f1bb…db56、原APK为ec30728f…bd29，阶段1原controller为071801d4…bc68d。回滚不等同于进程已加载原代码，APK与控制器激活需另核验并按用户授权执行。

## 历史实施记录

以下保留此前逐步记录；其中“未开始”“待审”等描述是当时状态，当前结论以上面的最终九项汇总为准。

第一层失败证据固定保留在 nativebridge/ 与 reviewer/FIRST_LAYER_REVIEW.md。返工产物单独放在 nativebridge_revision/，避免覆盖旧版对照。

主代理已修正独立测试台的两处契约问题：TX 只作为充电数据；P4 区分 LINK_STATE 和 RESOURCE_REGISTRATION 任务。修正后的参考实现 45 用例/1378 断言全绿，缺陷模型 26 条预期失败，12 个定向负控制通过核对。另加真实 card revision、同 binder 再登记、owner 切换等 7 项独立验收，首版在其中 6 项失败。

设备已通过有线 ADB 连通：HA2Q67G1。最初只读基线确认 controller、adapter、service 哈希与旧版一致，当时 dock=1、tx=0、link=1；该读数不是当前故障状态。返工 APK 已安装，数据和作用域恢复已核验；baa98d6、abe2854记录桥接与正常启动后的物理验收。正常启动CoreService后曾READY，用户确认连接/弹窗/振动/自动关闭；开机时CoreService缺席由73a6d17补一次性入口，后来核对发现这条命令返回255，不能认为生效。第二次重启曾配对失败并停在WAIT_IDENTITY；12:09重新配对成功后已READY。正式自动恢复和冷启动验收仍未完成。原始基线保存在 reviewer/device-before-readonly/baseline.txt。

5 秒请求期限保留为可配置的暂定值并增加单调时间线；实际合理性待设备数据核对，不作为已验证的硬件恢复上限。

第一层本版离线独立报告见 reviewer/REVISION_REVIEW.md。45 项性质测试、14 项主代理回归、原/返工补测及产物核验通过。设备与本机保留完整回滚备份；安装使用现网 /data/local/tmp+restorecon 方式。源码、配置与脚本提交后再继续重启和交付。

服务启动后的物理验收已确认，日志显示TX=0吸附弹窗正常；取笔提前关闭，保持吸附自动关闭4511/4518ms。该成功窗口最近请求19ms完成；不据单次样本证明5秒TTL对慢恢复适用。一次性start-service入口在boot_entry_revision目录完成、提交部署，不改控制器dex；冷启动实机结果不通过。

2026-11-17 11:15配对故障更新：同一boot中11:03:09.371记录HCI_ERR_KEY_MISSING，11:03:12.448的events才记录BLE进程启动；11:03:29.376加密成功后同毫秒出现API Remove bond，11:03:29.393随后报SMP_CONN_TOUT并移除目标笔配对。不能只归因于确认太晚，也未定位Remove bond调用主体。用户重新吸附后没有配对提示；最新桥接仍WAIT_IDENTITY，新吸附请求约5004ms后过期。完整时间线、证据及Fable审核问题见 reviewer/FABLE_REVIEW_HANDOFF.md。Sol继续限定范围的ROM调用链分析，没有新增实现或设备变更。

后续取证手段（Fable020，第4项实测）：本ROM外部Binder路径的`removeBond`同时打印客户端/服务端两行，固定格式如下。第4项实际uid1000/pid13566属于com.oplus.wirelesssettings，来源是用户有意取消配对。

```text
BluetoothDevice: removeBond() for device=<MAC> called by pid=<PID> tid=<TID>
BluetoothAdapterServiceBinder: removeBond: device=<MAC>, from uid/pid=<UID>/<PID>
```

以后若意外删除且这两行被完整保留，可以定位外部调用方。若shim::btm有API Remove bond而缺两行，可作为调查蓝牙内部路径的线索；缺行本身不能替代完整性与路径核验，上午对应Java日志已经丢失，调用主体继续未知。原始正面证据在handoff/evidence/stage4/item4-20261117T112634Z/capture/logcat.txt及bond-api-callers-raw.txt。

2026-11-17 12:09恢复对照：`fe15f6b` 的90秒诊断先订阅控制器文件事件，收到真实UNDOCKED→DOCKED后仅请求PenAutoPair一次。12:09:24.954调用主体为UID10339/PID1911；12:09:26.758系统配对请求，12:09:33.361用户确认（6.603秒），12:09:33.574 BONDED，12:09:36.211桥接READY。用户确认“出现配对框，确认成功”，继而“振动和弹窗都恢复”。boot_id为9bee8c87-1446-49bd-abae-5763cfa2456f。旧Remove bond未复现，生产controller.dex未修改。

按`handoff/README.md`与`handoff/to-codex/001-implementation-plan.md`推进：阶段0已发送002/004审核请求；阶段1仅允许离线并行。Sol的既有诊断任务先收尾、不部署。每阶段审核通过后再进下一阶段，设备写操作前后INFO；重启、配对请求、解绑与push按NEED-USER边界等待用户。三个有期限日志采集会话已退出；临时logcat缓冲已恢复原值，结果见`handoff/evidence/stage-0-buffer-restoration.txt`。这不是无人值守配对接管已完成的证明。

Fable在`handoff/to-codex/003-stage-0-review-and-stage-1-design.md`通过阶段0，接受采集格式差异，并同意阶段1的位置与45秒/10秒/已知1次/未知最多5次预算。`pairing_revision/`离线候选完成：137原类往返一致，仅ControllerDaemon.run与charge-event回调两方法增加接入，其他136原类一致。生产policy42断言及真实Coordinator fixture12项/71断言通过；具备边沿延迟、同名笔委托无进展、不同线圈身份和配对失败分类日志；安装与回滚脚本只操作controller.dex，不自动启动。阶段1待Fable审核，不部署。

Sol诊断单元已在ec4c698独立提交：dependency_reason/request_reason拆分、dependency_reason_elapsed_ms及真实NONE/BONDING原因，新增10项/1746断言、原14项/45用例及补测通过，未部署。正式阶段2审核等待阶段1通过。开机入口归因与阶段4全部物理验收尚未完成，第二/三层重构仍暂停。

阶段1后续补查：原c6eca81候选在活动轮查询失效至deadline时可能形成0延迟重调度，已用新增前测确认失败并修复。当前policy44断言、真实Coordinator13项/75断言通过，新增到期后0定时器、0后续查询验证。原008审核请求已由009消息撤回候选准入，等待新版审核；设备未部署。

2026-11-17 阶段1审核补充：Fable004接受原策略逻辑，但要求A蓝牙能力只读证明、B迟到成功诊断。A读取实际ROM字节码后确认 root app_process 的 systemMain 没有AMS应用记录；注册入口 getRecordForAppLOSP 为空直接返回，不抛异常，原SUBSCRIBED不能证明有效订阅。现网PID8395确实无ReceiverList；旧launcher累计NPE来自旧控制器，现网Controller与NativeBootEvents查询已有成功证据。Fable005接受推导，明确删除广播，改现有物理/线圈事件和45秒内有限检查，不新加APK/socket/进程；初始蓝牙关闭的吸附资格消耗，开启后需重吸。B/C2先以cd4a870提交，C3共享原同步日志/轮转入口以4187ca2独立提交；最新无广播版本继续离线验证后再送审，没有部署。阶段2已按004发013正式审核请求，取代先前等待阶段1的安排。

待本方案验收后另处理：现网 boot-events.dex 的蓝牙注册同样静默无效，历史 bluetooth_events=0，并非可靠的蓝牙恢复观察器，实际上只靠文件事件/有界检查工作。本阶段不修改它。其startup_timeout、boot-entry返回255、retire-hall就绪证据不足，以及旧KEY_MISSING/Remove bond归因继续保持未解决状态，不能把配对恢复成功写成根因修复。

2026-11-17 无广播修订版已提交为54e3572253536db54f3398b5ef04cd722b3ca500：仅物理边沿、真实线圈回调、2/8/16/32秒一次性检查点及45秒截止。生产Policy58断言、真实Coordinator16项/137断言通过；稳定读数零任务/查询，跨截止迟到BONDED/NONE/查询失效及physicalRevision撤销均通过。候选controller.dex为1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e，137原类往返一致，仅原ControllerDaemon两方法接入，其余136类不变。设备仍为071801d4…原控制器，修订候选待审。

Fable006通过阶段2源码和离线验证，安装单元单独准备。已只读拉回现网adapter.apk与pm安装包，两者均为ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29；现网service.sh为6527f1bb83076b1c778ab50a099d2e2d4804d246561e0d7c54716fed0e12db56。需以这些文件为基线确认APK条目差异及必要哈希更新后送审，旧out/service-v2.sh和旧reviewer/device-revision.sh不得安装。未采用006可选的取下前补查询，以保持取下路径不增加Binder耗时；截止后仅同次吸附线圈回调可补记迟到终态，取下清除关联，该限制已在README落地。阶段3、4未开始，设备未写入候选。

阶段2独立安装单元stage2_install/完成：现网→候选8条ZIP中仅classes2.dex改变；有效v2签名证书一致，可pm install -r保留UID/data/scope。只更新现网service.sh第69行APK哈希，输出service SHA256 f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c，保留boot-entry全部字节。脚本只备份/覆盖安装包/原子替换adapter与service，可从混合base/candidate状态回滚，不启动/终止控制器或vendor。9项主机安装故障测试通过。实际launcher、boot-events、recover和retire-hall不解析bridge JSON，读取旧文本/PID/enable；现网boot-events副本反汇编已核对。原包、service和设备状态均未改，安装单元需独立审核。

独立安装单元已提交7f4ec1a4f0a2f2fe2d1f33dc812ec34532a1b81b，随后prepare.py --for-delivery通过、inputs_match_commit=true。阶段1修订审核请求016、阶段2安装审核请求017都已按原子消息规则送达to-fable/。目前to-codex/最新仍006，尚无这两项的新审核结果；维持审核门，不部署或激活。

Fable007正式通过阶段1无广播候选和阶段2安装单元；008声明用户在Fable会话授权其安装/重启，从此设备唯一写操作方为Fable，Codex仅只读，不再重复询问这两步许可。阶段3现在可只读推进；安装/激活是否成功等待其后续INFO。另发现现网HidHostMonitor也在root Context注册广播，按已确认ROM规则无有效ReceiverList，和boot-events一起留到本方案验收后处理；正在核对其其他数据来源和依赖行为，不改代码。

2026-11-17 15:26用户撤销008设备写者声明，改由Codex接手，已发019。只读核对Fable中间状态全部符合：controller PID22837/starttime1471616存活、候选1bb2…已加载、disable/stop不存在、Hall stopped；logmark1774后有COORDINATOR_READY及ALREADY_BONDED、无DELEGATE_DISPATCHING，status DOCKED/link5/allowed=true，原桥接PID8959仍READY。launcher rc143是有意TERM后的单次退出，新进程已正常拉起。未进行任何额外设备写操作；020请求用户物理确认。阶段2现网仍ec30728f…APK/6527f1bb…service，尚未安装。

2026-11-17 15:28阶段1用户确认“都正常，弹窗会自动关闭”；真实取放日志有REAL_INPUT及新吸附ALREADY_BONDED，无DELEGATE_DISPATCHING，bridge request_displayed/READY。021已发实机审核请求。阶段2stage/backup均尚不存在，无残留安装需接管；按最新用户指令，阶段1确认正常后继续阶段2，宿主激活方式另询问。

2026-11-17阶段2暂存/check通过；首次backup在system sh下因FD8未继承而flock EBADF停止，仅创建空锁文件，备份及现网未改。026实机验证BusyBox ash取锁成功、双实例互斥及释放后重取，027记录用显式busybox sh执行同一审核脚本，脚本/产物哈希不变；操作README已补解释器约束。

2026-11-17 15:32用户授权的sink任务请求独占HA2Q67G1约10分钟/三次重启，已确认让出并停止所有设备操作（028）；阶段2尚无备份/现网替换。仅继续离线阶段3。对方通知恢复后须重新只读核对设备boot_id及模块基线。

2026-11-17阶段3只读审计完成，报告stage3_audit/README.md：实际ROM services.jar固定6c651b…提取10类，确认第二次boot-entry早于controller18.34秒而用户UNLOCKING约20.3秒，Direct Boot unaware的CoreService被解析过滤，返回null/-1即Not found/255；该次BLE后续成功来源不能唯一归ODM。第一次ODM确实调用过但丢弃输出，观察到81.05秒仍无BLE，人工启动后97.5秒PID15535/READY；具体失败码不补造。HidHostMonitor无效root广播之外，仍有profile ServiceListener、直接Binder read及亮屏3秒/息屏30秒兜底，还有物理/触笔/wake期限触发；查询资格、恢复及唤醒前检查已审。只读结论送Fable决定开机入口，不改service/HID/boot-events。sink任务仍独占设备，阶段2没有继续安装。

2026-11-17 15:47 sink任务交回设备后只读核对通过，新boot8af470b3…，controller8188/start1772、已配对、DOCKED/link5/allowed=true，原桥接14492/start6053/READY；scope基线正常。BusyBox ash backup成功，非PTY shell只读tar拉回，7项哈希全部通过。15:49:57安装成功：module/installed APK e5930d…、service f019e673…，UID/scope保持，controller不变，无宿主/平板重启。新字段尚未出现在运行中JSON，037请求用户选择只重启BLE宿主或等自然重启；激活尚未执行。031–037保存所有前后INFO与原始证据。

2026-11-17用户选择“现在重启笔服务并验证”。首个执行请求因自动审批超时未运行，允许一次重试成功；实际TERM仅一次。15:56:33左右boot8af470b3…旧BLE14492/start6053退出，系统拉起新31332/start82383，1.234秒采样已READY且dependency_reason/dependency_reason_elapsed_ms/request_reason出现。控制器8188/DOCKED/link5/allowed=true、Hall stopped、UID10354/scope cmp0保持；蓝牙前后目标AC:79均LE ACL Y、Encryption keySize16；未重启平板/蓝牙/控制器、未触发配对/改bond。040等用户物理确认。Fable010通过阶段1实机，接受锁/激活范围/阶段3归因，要求按sink三次boot补证据后决定入口；041已ACK，入口不改。

2026-11-17阶段2用户再次确认“都正常，弹窗会自动关闭”；真实取放/书写日志及新JSON request_reason=request_displayed，READY保持，无DELEGATE_DISPATCHING。042已发阶段2实机审核请求，设备端安装与激活完成；完整阶段4（未配对、冷启动、蓝牙开关等）未执行。

2026-11-17按010完成sink三次boot证据整理（stage3_audit/SINK_THREE_BOOTS.md）：三轮早期入口都Not found/255，BLE12802/10497/14492分别于46.48/28.01/60.53秒启动，原生READY48.005/29.349/62.071秒，三轮ALREADY_BONDED且0派发。第三轮am_proc_start明确android bound-service；前两轮events原件缺失，密钥负证据有限。建议按010第一分支独立移除失效入口，保持阶段2APK哈希，其余service逻辑不变；尚未修改或安装入口变更，等Fable回复。关闭区段closeProfileProxy NPE/getprop缺失另记录，不并入当前修改。

2026-11-17已读011/012并发044 ACK：阶段0、1、2现网实机审核全部通过；三次boot证据的入口移除建议获012接受。仅以现网f019e673…为基线删除PENFIX_BOOT_ENTRY_V1，保留阶段2APK哈希及其余字节，独立安装/回滚单元送审后安装。当前尚无入口移除设备写操作；阶段4九项清单准备中，重启/解绑/配对仍需逐项NEED-USER。boot-events及HidHostMonitor两处无效root广播订阅留至验收后，11:03 Remove bond主体仍未查明。

2026-11-17阶段3独立移除单元已可验证：boot_entry_removal/prepare.py以现网f019e673…删除一个946字节区段，候选26d2e794…，其余字节及e5930d…APK行完全不变；反向替换APK行即历史入口前53296ada…，整文件等价已核验。安装/回滚14项边界模拟及sh/bash语法通过。尚未暂存或替换设备，待独立审核；磁盘rename无需进程重启，下次新launcher（计划下次开机）生效。

2026-11-17入口移除实现/配置提交3e1d510ad4848053fadbb086e077ccd1a789ca76，提交后for-delivery生成匹配产物；045正式送审，未部署。候选及安装脚本另通过设备实际BusyBox ash标准输入-n只读语法检查。阶段4九项清单acceptance/STAGE4_CHECKLIST.md已写，逐项用户操作/bond影响/日志/已知限度明确；初始吸附不新建桥接请求及跨reboot采集窗口缺口作为验收风险送审，不并入service改动；阶段4尚未执行。

2026-11-17用户说明Fable不可用并指示自行复核，Codex主代理接管045/046审核。独立比对历史BLOCK与基线、逐行审阅安装/回滚、14项重跑通过，入口移除单元自查通过；SELF_REVIEW.md记录，不冒称Fable审核。验收清单修正dock_to_dispatch_ms及晚结果跨取放会话语义。用户改用无线10.214.246.107:34105，正在连接和重新只读核对；本轮尚未写设备。

2026-11-17用户先暂停，期间本轮未写设备；随后通知Fable审核已发，读取013并发048 ACK恢复。013独立通过入口移除候选及阶段4清单，明确既有授权直接备份安装，不重启进程。验收按3/7/6/1/2/4/5/9/8并采纳停止条件；用户指定无线10.214.246.107:34105，先重新核对身份和现网。

2026-11-17按013恢复无线ADB，确认HA2Q67G1且现网不变；049–054完成入口移除暂存/check、独立备份/拉回三项核验、BusyBox ash install，rc0。service26d2e794…已上盘，mode755/root及context保持；boot8af470b3…，launcher3251/controller8188/BLE31332的PID/starttime不变；READY/DOCKED/link5/allowed=true、Hall stopped、无disable/stop，前后真实笔ACL加密/HOGP正常，mark1951后0派发。055实机送审，冷启动尚未验证；阶段4待此审核后按3/7/6/1/2/4/5/9/8执行。

2026-11-17读取014并发056 ACK：阶段3文件安装实机通过，无重启/派发；阶段4按013开始第3项连续取放准备。先只读基线和日志偏移，再开有界采集，用户三轮取放结果尚未请求或获得。

2026-11-17阶段4第3项三轮取放，用户确认三轮全部正常；原生显示→关闭1399/4513/4511ms，第一轮取笔观察→关闭232ms；三次ALREADY_BONDED、0派发，READY/DOCKED/link5/allowed=true及笔真实加密ACL保持。180秒完整采集结束并恢复原缓冲，059结束INFO、060送审。实现未改；下一项7准备中。

2026-11-17阶段4第7项完成，用户确认“三步都符合”；息屏吸附后3690ms亮屏在TTL内显示并4512ms关闭，7271ms亮屏无旧弹窗补弹，新取放4504ms自动关闭，书写后最终吸回4512ms关闭。四次ALREADY_BONDED、0派发，READY/DOCKED/link5/allowed=true及真实加密ACL/HOGP正常。过期轮JSON未在覆盖前保存，功能行为符合但request_expired瞬时诊断证据不足，064如实送审；180秒完整采集rc0、stderr空、恢复缓冲一致，063结束INFO。未见本窗口KEY_MISSING/Remove bond或桥接错误；后续按013准备第6项，不重做无关步骤、不改实现。

2026-11-17收到Fable015：第3项独立审核通过，067接受dumpsys静态key_missing指标/历史记录需注明的提醒。第6项现网哈希、真实连接和进程只读基线正常，065启动180秒完整采集、066请用户保持在位蓝牙关开后静置30秒，尚待操作结果；Codex没有主动切蓝牙或配对。

2026-11-17阶段4第6项用户确认静置自动恢复无异常，先保存现场后再验证功能，用户确认书写/振动/弹窗正常且自动关闭。系统关开请求18:27:49.957/18:28:00.412，ON18:28:02.149；controller服务恢复9912243、link5在566ms后、HID观测2在3101ms后，未把link5代替实际HID ready。后续10003514 REAL_INPUT、10035756 ALREADY_BONDED、显示10036044/关闭10040556=4512ms；PID/starttime不变，真实BONDED/加密ACL/HOGP、READY及三个字段正常。180秒完整采集覆盖自动恢复，最后物理显示在结束后约2秒，由模块完整增量及附加环形快照保存，覆盖限度如实注明；069结束INFO、070送审。下一项1先准备跨boot取证，再单独询问整机重启；仍不进入取消配对。

2026-11-17 Fable016独立通过第7项息屏行为，接受3690ms与超期JSON未保存限度，不要求补采；071已ACK。自查更正070的“不轮转”措辞：native日志196608字节轮转、每进程1500行上限；本项完整显示/关闭证据确实在已保存增量里，结论不变，后续同时留存活动文件/归档，不能泛称永不轮转。

2026-11-17第1项准备完成：现网四哈希及DOCKED/READY/真实BONDED加密ACL正常，旧boot模块/native活动归档全量tar保存；072/073完成15秒独立旧boot采集rc0、stderr空、缓冲恢复一致，窗口无停止条件/派发。074请求用户一次整机重启授权，目前尚未reboot、不改bond。mdns无发现，wireless TLS端口属性为空，恢复后若端口改变以用户实际提供地址为准，开机早期日志缺口如实记录。

2026-11-17 Fable017独立通过第6项，3/7/6三项全通过。旁证：18:28:02.525蓝牙栈重启后目标笔用已存密钥Encryption success，说明栈重启本身不足以导致丢密钥，不是11:03根因结论。第1项用户明确授权一次重启，075/076实际一次reboot rc0；新端口38951于新boot95.86秒恢复ADB并先扩16M，新boot ec680710…，controller8040/start1705、ALREADY_BONDED17666、BLE10941/start2170、READY23135ms、request_none/null，真实加密ACL/HOGP正常，无disable/stop。用户恢复有线，后续查询用USB HA2Q67G1；无线采集继续自动结束。078/079记录初始静置状态并请求初始弹窗观察，尚未取放；开机早期Encryption行保留能力待查，不从最终加密倒推无KEY_MISSING。

2026-11-17第1项用户初始静置确认连接正常、无自动弹窗；按013记已知缺口，保存原状态后真实取放用户确认功能正常，316448 REAL_INPUT、330297显示/334812关闭=4515ms，初始与新吸附ALREADY_BONDED零派发。新boot宿主23135ms READY、系统MyDeviceAppProvider由com.heytap.mydevices启动，移除入口的新service没有BOOT_ENTRY调用；最终PID/starttime、真实加密ACL/HOGP及三个诊断字段正常。新boot第一次ADB在95.86秒，首次Encryption行未保留，不能推断前96秒无KEY_MISSING；后续物理显示晚于180秒在线采集，由模块/native完整增量保存，限度列明。launcher过渡后缀有无时间NPE/getprop/PID缺失，原栈保留但未直接归为新boot故障，无disable。081采集结束恢复原新boot大小，082送审，下一项2改用USB并单独询问重启授权。

2026-11-17第2项有线冷启动准备完成，旧boot ec680710…现网/真实BONDED加密ACL/READY正常，活动及归档日志tar保存；083/084独立15秒旧boot全量采集rc0、stderr空、缓冲恢复一致、窗口无停止条件/派发。085请求先取笔并单独同意第2项一次重启；目前尚未执行，USB可用，后续先等宿主READY才吸附。

2026-11-17第2项用户明确已取下并同意本次重启；最终实际UNDOCKED/真实BONDED核对通过，086/087只执行一次USB reboot rc0。088同主机任务等待USB恢复，新boot3524b7c6…首次root12.02秒，先存原值再扩16M/单独180秒采集；初始UNDOCKED、controller8153、厂商BLE11924/start2942、READY30539ms、新boot JSON request_none/null、真实加密ACL/HOGP正常。吸附前实时日志含非UTF8字节，按原始字节保存后容错分析，未见停止条件，Encryption success行尚未保留。089请用户做第一次吸附显示，再书写后新吸附，尚待结果。

2026-11-17第2项用户两轮均正常、书写振动正常；初始UNDOCKED后235412/253717 ALREADY_BONDED，显示235676/253981、关闭240181/258496=4505/4515ms，247000 REAL_INPUT，零派发。最终8153/start1737、BLE11924/start2942、新boot/READY、三个字段和真实加密ACL/HOGP正常；入口删除新boot无BOOT_ENTRY调用。180秒采集rc0/29,162,522字节、stderr空、原新boot大小恢复一致；首次USB12.02秒但初始Encryption行未保留，两轮显示晚于在线采集、由模块/native全增量及环形补存保存，限度明确。090采集结束、091送审，取消配对尚未授权或执行。

2026-11-17 19:00 to-codex仍017，082待审约14分钟、091尚待审，092按README提醒用户唤起Fable继续，不冒称审核通过。第4项只读准备已完成：当前现网/真实BONDED加密ACL/READY正常，PenAutoPair uid10339已安装、未停止/默认启用；093单独申请一次取消及重新配对同意，仅请求同意，不提前让用户取消。若同意先开采集再指引，若首轮不派发/失败按013停下BLOCKED、不进入5/9/8；目前无取消配对或广播。

2026-11-17 Fable018审核第1项：连接通过、初始自动弹窗未通过且保留为已知缺口，入口移除已验证。更正此前082/091及本文件历史记录的“首次Encryption未保留”：logcat缺行，但蓝牙栈历史确实保留第1项18:38:08.893与第2项18:51:25.254目标笔Encryption success；两份Bond Events均0。另补查sink第三轮15:43:05.464成功、Bond Events0；sink前两轮无对应dumpsys，不能补造。与上午11:03:09.371 Encryption failed/HCI_ERR_KEY_MISSING、11:03:29.376 Remove bond并排对照，现有三个成功冷启动样本说明后来未复现，旧根因仍未知。来源/行号与采集限度见acceptance/COLD_BOOT_ENCRYPTION.md。

第4项用户已回复“同意，等日志就绪再操作”。重新核对USB/当前boot/现网哈希/真实配对/READY和日志偏移后，094开始180秒完整日志采集；确认进程和all-buffer16MiB就绪时收到018明确要求先等第2项独立审核。尚未发用户取消配对指引，尚未触及bond；095接受审核门、保留授权并等091回复。先完成当前采集和缓冲恢复，审核通过后用有效新窗口继续。跨boot关机清理的closeProfileProxy/状态查询NPE与restore-hall getprop缺失仍只记录，不混入本轮改动。

2026-11-17 19:13第4项静置预采集已结束rc0，6,201,515字节、stderr空、原缓冲恢复逐项一致，采集PID已退出。controller/launcher/native行数均不变，READY/实际配对保留，没有执行用户取消配对；097记录本次不能算配对验收。按018继续等第2项审核，授权保留；更正文档已提交29057e1。

2026-11-17 Fable019独立通过第2项，已配对五项准入均获审核，第1项初始无弹窗仍保留已知缺口；第4项正式放行且授权无需重问。仓库清理任务已释放主工作区，HEAD c8285af，仅删除旧color_rootfix副本和忽略本地杂项，不动平板；098确认恢复本任务文件写入。19:26重新核对基线/偏移正常，099重开180秒全量采集，19:27:31确认logcat15353/16MiB/设备落盘正常后，100指引用户单次取消目标笔、取下5秒再吸附并本人确认。新证据根handoff/evidence/stage4/item4-20261117T112634Z/，目前等待操作结果，不主动ADB配对或removeBond。

2026-11-17第4项真实未配对验证完成：用户确认配对成功，控制器REQUEST_KNOWN/NONE→一次DELEGATE_DISPATCHING（3ms）→ACCEPTED；2秒见BONDING不重发，8秒ROUND_CHECKPOINT记PAIRING_SUCCEEDED，16/32秒取消。createBond uid10339/pid16783为PenAutoPair；有意removeBond uid1000/pid13566为com.oplus.wirelesssettings，本ROM外部Binder路径确实打印主体，上午旧主体仍未知。Create bond至ACL成功45ms、加密正常。原请求5秒到期时battery_ready=-1，依赖在创建后5191ms就绪；即使用户较快确认原吸附也没有显示，旧JSON已单独存。后续真实书写/取放用户“都正常”，4516ms关闭，已配对零新派发；最终当前boot/实际进程/READY/加密HOGP2/三个字段/现网哈希正常。102采集收尾，103独立送审，acceptance/ITEM4_REPAIRING.md完整报告。180秒全量覆盖配对，新功能晚于窗口由模块/native全增量和环形补采保存，原缓冲恢复；首次stdin归档读取超时经直接tar恢复，没有设备写入或残留进程。第5/9/8未授权或执行，等本项审核。

2026-11-17 Fable020独立通过第4项，阶段1真实NONE吸附派发核心目标已实机验证；只发一次、8秒检查成功、之后无意外删除。初始在位不创建显示请求（第1项）和配对时请求5秒过期（第4项）并列为验收后候选改进，本轮不改TTL或状态机。四个静置/边沿连接样本方向一致但仍为推断，不把45ms当作窗口长度。020已放行第5项，104核对当前实际BONDED/加密HOGP2、READY/进程/四哈希正常，105请求本项单独授权；尚未启动新采集或取消配对。测试会先让第一框自然超时，分别保存系统实际失败原因/SSP至失败时长、2/8/16/32/45秒决策、框是否自行消失，再真实边沿重配对并恢复功能。系统仍BONDING时不开始新一轮；无新框/第二轮失败则BLOCKED、指导手动恢复并停止9/8。

2026-11-17第5项已单独授权并实测：第一框不确认，系统20:03:24.557 SSP→54.561 SMP_RSP_TIMEOUT=30.004秒，54.562 NONE，用户确认框自行消失；协调器2/8/16秒BONDING不重发、32秒QUERY_BONDING_RETURNED_NONE结束，45秒任务取消、没有45秒失败日志。第一轮只派发一次3ms。采集会话38799因ADB断开退出1，finally恢复失败，后恢复USB抢救原始五文件；编排漏检本地失败而启动93734静置采集、缺前置INFO，108已补报。93734完整退出0，原缓冲独立核验恢复；没有把采集故障归为笔故障。109/110重新开唯一全量窗口后，用户真实取下5秒吸回，下一轮4ms派发，Create→ACL1093ms、8秒PAIRING_SUCCEEDED，用户本人确认成功。因采集恢复，第二边沿延后约8分钟，不能证明立即重试可恢复，交Fable判断是否补测。原吸附5001ms请求过期、依赖6569ms才就绪，旧JSON先保存；新书写/取放用户全部正常，4512ms关闭，ALREADY_BONDED无第三派发，最终BONDED/加密HOGP2/READY及诊断字段、进程和四哈希正常。40991完整采集rc0、7027502字节、stderr0、覆盖第二轮及功能关闭，所有原缓冲恢复核验一致、无活跃采集器。报告acceptance/ITEM5_PAIRING_TIMEOUT.md，待独立审核；第9/8未开始也未授权。

2026-11-17用户要求按021自主收尾，取消013/019/020逐项等待Fable审核门；五类问题才BLOCKED，取消与重启仍逐次同意，配对框本人确认，验收不改代码/現网/TTL。Codex自行判定第5项目标通过：自然超时/旧轮结束/下一边沿新轮恢复以及最终功能全部有证据，立即重试因483.262秒采集恢复间隔未测，保留限度。114 ACK并115单独申请第9项取消配对授权；现USB和笔实际BONDED/READY保持。剩余9→8自行执行，最终一次总REVIEW-REQUEST。

2026-11-17第9项按021自主完成，用户单项授权取消配对；真实关闭蓝牙吸附6066573 BLUETOOTH_OFF，开蓝牙静置无框/无自动连接、零派发，字段target_pen_unpaired。属于005/021已接受收缩；新取放6295940仅一次3ms派发，20:36:05.012 PenAutoPair uid10339/pid3190 Create→ACL5149ms，用户确认成功、16秒PAIRING_SUCCEEDED。旧5秒请求过期与依赖10230ms才就绪单独保存，后新书写/取放用户全部正常，4514ms关闭，ALREADY_BONDED无追加派发；最终实际BONDED/加密HOGP2/READY/DOCKED/link5、进程/四哈希保持。两个180秒窗口均rc0/7452014及12444298字节、stderr0，恢复缓冲一致无采集器；功能在窗口后由完整模块/native增量和ring补存，覆盖限度如实记。报告acceptance/ITEM9_BLUETOOTH_OFF.md，无021五类问题。接着第8项先单独请求取消，重启另问。
