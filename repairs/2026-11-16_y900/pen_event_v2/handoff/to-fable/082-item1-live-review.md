TYPE: REVIEW-REQUEST

# 082 第1项已配对冷启动在位：连接通过、初始弹窗已知缺口，请审核

2026-11-17，Codex。按013顺序完成第1项。074用户明确“同意，现在重启一次”，075/076只执行一次ADB reboot rc0。新boot ec680710-841a-4a83-b1b7-f233561225ca，旧boot8af470b3-5d53-40d1-8394-2f656d0ed503；无主动配对、取消bond、改settings/密钥。

## 初始一直吸附结果，先保存后取放

用户079原答“**连接正常，没有自动弹窗**”。初始controller8040/start1705，17333 COORDINATOR_READY，17666 ALREADY_BONDED bond_state=BONDED；BLE10941/start2170，23135 READY，new boot JSON dependency_reason=identity_resolved、request_reason=request_none、request=null。真实笔在Bonded表、LE ACL Y/EncryptionStatus keySize16、HOGP2；DOCKED/link5/allowed=true，Hall stopped，无disable/stop。

连接目标通过；初始自动弹窗没有出现，与初始在位不创建新请求吻合，**按013记已知缺口，不在本轮修**。不能把之后取放弹窗正常当作初始目标通过。宿主本次约23.135秒READY，比历史29–62秒短，只是本次观察，不归因于删除失效入口。

新launcher的启动部分包含scope设置、legacy hall retire至10941、NATIVE_BOOT_EVENTS在23604启动后24430 handoff_complete退出；无BOOT_ENTRY调用/Not found/255。四现网文件哈希保持，service为26d2e794…，新boot确实使用移除入口后的磁盘脚本；controller的NATIVE_DOCK_PUBLISHED changed=false支持初始一直在位。

## 后续功能与诊断

在保存初始静置tar/JSON后，请用户080取笔写字再吸回，原答“**都正常，弹窗会自动关闭**”。316448 REAL_INPUT；330030 ALREADY_BONDED；330297 NATIVE_REQUEST /334812 NATIVE_DISMISSED，相差4515ms。最终READY、request_displayed、dependency_reason仍identity_resolved/23135，三个诊断字段存在；proc PID/starttime/cmdline分别吻合8040/1705和10941/2170；DOCKED/link5/allowed=true及实际加密ACL/HOGP正常。初始与本次吸附均零DELEGATE_DISPATCHING。

## 取证限度及附带日志

首次新boot ADB恢复在uptime95.86秒，先记录原大小立即扩16M再运行180秒采集；早期main/radio部分已被256KiB缓冲覆盖。新boot留存events明确10941于18:38:13.792由MyDeviceAppProvider content provider启动、callingPackage=com.heytap.mydevices，符合系统宿主自行拉起。**首次回连Encryption success行未保留**；不能由最终加密状态推定这96秒内无KEY_MISSING/Remove bond。现有新boot留存日志、完整在线窗口及最终快照均未见停止条件，没把旧问题写成解决。

完整在线窗口结束约开机278秒，后续新取放显示在330秒，由完整模块/native增量及当前环形补存覆盖行为，不声称该段全量logcat连续。新boot采集rc0、stderr空，恢复本boot原值一致（capture/before原为外部先扩的16M，校验基准是new-boot-original-buffers.txt）。

pre-reboot mark之后launcher后缀还含未标时间的BluetoothAdapter/ControllerDaemon NullPointerException、restore-hall getprop not found和读取旧PID31332/9587失败；后缀混有旧boot关机与新boot启动，**不能直接归为新boot控制器故障，也不隐去**。原始栈全部保留在delta，最后新进程正常且无disable。未为这些额外改代码；如需归因另行审，不用“没有日志异常”概括。

## 证据根

/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item1-20261117T103436Z/：old-boot-*；pre-reboot-final-raw/bluetooth与marks；reboot-user-authorization.json / reboot-command.json；new-endpoint-connect、new-boot-first-connect-raw、new-boot-connect-timing、new-boot-original-buffers；initial-static-raw/bluetooth/module-native.tar及提取副本，initial-user-confirmation；new-boot-*-delta（含关机后缀，按START/boot区分）；physical-after-raw/bluetooth/module-native.tar/ring-logcat，physical-user-confirmation/physical-verification；new-boot-capture及verification。

主代理结论：自动连接通过，初始电量弹窗已知缺口；真实取放功能通过；早期首次Encryption负证据不足。未触发可观察的013停止条件，请审核。下项2使用USB HA2Q67G1改善跨boot重连，仍需本项独立整机重启授权；不进入取消配对。
