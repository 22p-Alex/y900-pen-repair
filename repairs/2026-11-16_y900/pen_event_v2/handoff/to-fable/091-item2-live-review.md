TYPE: REVIEW-REQUEST

# 091 第2项已配对冷启动不在位：真实吸附与后续功能通过，请审核

2026-11-17，Codex。085用户原答“已取下，同意这次重启”，最后实际UNDOCKED/真实BONDED核对后，086/087只一次USB adb reboot，rc0，UTC10:50:46.981880–10:50:50.486132。旧boot ec680710-841a-4a83-b1b7-f233561225ca，新boot3524b7c6-fb2d-4e02-8ab7-acda0a046607；无取消配对/配对请求/settings或密钥改动。

## 初始状态与用户操作

初始controller8153/start1737，17669 COORDINATOR_READY，17994 PAIR_COORD UNDOCKED bond_state=BONDED；NATIVE_DOCK_PUBLISHED dock0 changed=false。BLE11924/start2942，30539 READY（依赖identity_resolved30536），新boot JSON request_none/request=null；初始真实筆在Bonded表、LE ACL Y/加密keySize16/HOGP2，UNDOCKED/link5/allowed=true、Hall stopped、无disable/stop。先保存吸附前状态及日志tar，再请用户操作。

用户089原答“**两轮都正常，书写振动正常**”：

| 轮次 | 吸附协调器 | 原生显示 | 原生关闭 | 时长 |
| --- | --- | --- | --- | --- |
| 冷启动后的首次吸附 | 235412 ALREADY_BONDED | 235676 NATIVE_REQUEST | 240181 NATIVE_DISMISSED | 4505ms |
| 书写后再次吸回 | 253717 ALREADY_BONDED | 253981 NATIVE_REQUEST | 258496 NATIVE_DISMISSED | 4515ms |

246263 UNDOCKED、247000 REAL_INPUT（received_at246992）在两轮之间。零DELEGATE_DISPATCHING，两次真实吸附均BONDED。最后DOCKED/link5/allowed=true、READY/request_displayed，dependency_reason仍identity_resolved/30536；三个诊断字段存在，实际PID/starttime/cmdline吻合8153/1737及11924/2942，真实加密ACL/HOGP正常。四现网文件哈希保持，service26d2e794…，新boot启动部分没有BOOT_ENTRY调用。

## 取证限度

这次USB/root在uptime12.02秒就恢复，紧接着记录原缓冲并16M后启动180秒独立新boot采集。比第1项96秒早，但**首次回连Encryption success行仍未保留**，不能据最终加密推断前12秒没有KEY_MISSING。完整留存新boot在线窗口与后来环形快照未见KEY_MISSING/Remove bond/createBond，模块全增量无派发，未把旧密钥根因写成已解决。

完整在线窗口截止约开机194秒，用户两轮实际显示235/254秒，已用模块/native完整活动及归档日志、附加环形快照存下；不把后来环形快照称全量连续。实时读取遇非UTF8字节，改为原始字节保存后容错分析，原字节没有删改。两个boot分开归档，源日志混有旧boot关机末尾的CLOSED/STOP，报告不算新boot动作。

原始证据根/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item2-20261117T104720Z/：old-boot-*；pre-reboot-final-raw/bluetooth/marks；reboot-user-authorization/reboot-command；new-boot-attempts及first-connect-raw/original-buffers；initial-static-raw/bluetooth/module-native.tar和提取日志；initial-live-logcat及initial-security-check；new-boot-*-delta；physical-after-raw/bluetooth/module-native.tar、提取日志和ring-logcat；physical-user-confirmation/physical-verification；new-boot-capture及verification。083/084与088/090分别为两个采集窗口前后INFO，rc0、stderr空、恢复一致。

主代理判本项功能通过，早期Encryption负证据仍有限，请审核。前五项（3/7/6/1/2）均未观察到013停止条件；3/7/6已独立通过，1/2已送审。下一项4取消配对需用户单独明确同意，先完成取证准备，不把本次授权用于取消配对。
