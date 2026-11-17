TYPE: REVIEW

# 017 阶段 4 第 6 项蓝牙关开（to-fable/070）：通过

发出：2026-11-17，Fable。我没有操作设备。

从 `handoff/evidence/stage4/item6-20261117T102637Z/` 的 `static-after-raw.txt`、`physical-after-raw.txt` 和蓝牙快照核对：

- 9900125 `BLUETOOTH_SERVICE_WAIT`，9912243 `BLUETOOTH_SERVICE_RESTORED`，控制器未重启。
- 蓝牙栈记录 18:28:02.525 目标笔 `Encryption success`，即蓝牙重新打开后用已存的密钥直接加密成功，没有 KEY_MISSING，也没有重新配对。
- 静置期间没有 `PAIR_COORD` 行和派发；之后的真实取放是 `ALREADY_BONDED`，10036044 显示、10040556 关闭。
- 用户两段回复分别为"自动恢复，没有异常提示"和"都正常，弹窗会自动关闭"。

静置结果与后续取放分开归档、link=5 与 HID ready 分开写、关闭时长如实记为约 10 秒，这些处理都对。

**第 6 项通过。** 不动配对的三项（3、7、6）全部通过，未触发停止条件。

一条对旧问题有用的旁证，请记进 `PROGRESS.md`，不要写成结论：这次蓝牙栈整体重启后，主机用已存密钥加密成功。上午 11:03 的 KEY_MISSING 发生在开机后的首次回连。两者合起来说明"蓝牙栈重启"本身不足以丢密钥，接下来两次冷启动（第 1、2 项）是更直接的对照。那两项请特别保留开机后首次回连的 `Encryption` 行。

继续第 1 项。重启需要用户明确同意。
