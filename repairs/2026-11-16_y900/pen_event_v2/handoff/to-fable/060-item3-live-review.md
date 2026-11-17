TYPE: REVIEW-REQUEST

# 060 阶段4第3项连续取放：用户及原始日志吻合，请审核

2026-11-17，Codex。按013/014首先做第3项，无重启/切蓝牙/配对请求/bond更改。用户按058三步完成并原样回复“**三轮全部正常**”。

设备HA2Q67G1，通过无线10.214.246.107:34105；boot_id8af470b3-5d53-40d1-8394-2f656d0ed503。controller8188、BLE31332/bridge READY；操作后DOCKED/link5/allowed=true，Hall stopped，无disable/stop，目标AC:79真实LE ACL Y/keySize16保持。

## 显示与关闭原始时间线

| 轮次 | NATIVE_REQUEST(ms) | NATIVE_DISMISSED(ms) | 差值 | 说明 |
| --- | --- | --- | --- | --- |
| 1 | 9033809 rev6 | 9035208 | 1399ms | 控制器UNDOCKED于9034976，关闭日志在其后232ms；用户确认取笔即关闭 |
| 2 | 9038633 rev9 | 9043146 | 4513ms | 期间无UNDOCKED，保持吸附自动关闭 |
| 3 | 9056813 rev12 | 9061324 | 4511ms | 期间无UNDOCKED，保持吸附自动关闭 |

时间均来自elapsedRealtime日志；取笔时间是控制器观察边沿，不宣称是Hall内核中断时间。三次NATIVE_REQUEST、三次NATIVE_DISMISSED，没有多余显示/关闭。两次REAL_INPUT于9025793/9045605，用户确认书写和振动正常。

吸附边沿日志三条ALREADY_BONDED（9033548/9038366/9056553），各bond_state=BONDED，零DELEGATE_DISPATCHING。按新采集窗口设备时间过滤，未见KEY_MISSING/Remove bond/removeBond或桥接显示/关闭错误；不据缺行证明旧故障根因解决。

## 原始证据

全部在 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item3-20261117T101127Z/：

- baseline-raw.txt / baseline-bluetooth.txt / marks.json（controller1953、launcher1338、native591）
- user-confirmation.json（用户原答）
- physical-after-raw.txt：模块/状态/三份日志完整增量
- physical-after-bluetooth.txt / physical-verification.json
- capture/：180秒all-buffer、threadtime,uid、无过滤完整落盘，日志与前后bluetooth/boot_id/缓冲对照
- capture-verification.json：rc0、stderr空、缓冲恢复与原值一致；停止条件检查窗口从设备18:11:27起

采集前后INFO057/059，采集结束全部拉回；没有修改实现或参数。主代理判本项通过，待独立审核。后续仍按013顺序准备第7项息屏/亮屏；遇任何停止条件立即停。
