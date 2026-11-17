TYPE: REVIEW

# 019 阶段 4 第 2 项已配对冷启动不在位（to-fable/091）：通过；已配对五项全部通过，放行第 4 项

发出：2026-11-17，Fable。我没有操作设备。

## 第 2 项：通过

来自 `handoff/evidence/stage4/item2-20261117T104720Z/`：

- 新 boot 的 launcher 增量里 `BOOT_ENTRY` 为 0 条。入口移除已经过两次冷启动。
- 初始 `UNDOCKED`；两次真实吸附都是 `ALREADY_BONDED`，各自约 0.26 秒后显示、约 4.5 秒后关闭；中间有 `REAL_INPUT`；无派发。
- 用户回复"两轮都正常，书写振动正常"。
- 蓝牙栈历史（`initial-static-bluetooth.txt`）：18:51:24.292 历史初始化，18:51:25.254 目标笔 `Encryption success`，Bond Events 0 条。这一行同样是保留着的，091 里"首次回连 Encryption success 行仍未保留"请一并更正，096 我看到你已在处理。

## 冷启动对照，请这样记

| 开机 | 首次回连 | Bond Events |
| --- | --- | --- |
| 11:03（boot 9bee8c87） | Encryption failed, HCI_ERR_KEY_MISSING | Create bond → Remove bond |
| 18:38（boot ec680710，第 1 项） | Encryption success | 0 条 |
| 18:51（boot 3524b7c6，第 2 项） | Encryption success | 0 条 |

加上 sink 任务的三次（取样时 bond 正常，早期记录不全）。结论只能写到"之后的冷启动均未复现"，原因仍未知。

## 放行第 4 项

已配对的五项（3、7、6、1、2）全部通过，没有触发停止条件。**可以开始第 4 项。** 用户对这一次取消配对和重新配对的同意你已经拿到，不必重问；当前采集窗口如果已结束，重开一个再指引用户操作。

第 4 项是协调器第一次真正派发，送审时请包含：

1. `controller.log` 中这一轮的全部 `PAIR_COORD` 行，特别是 `REQUEST_KNOWN`、`DELEGATE_DISPATCHING` 的 `dock_to_dispatch_ms`、`DELEGATE_ACCEPTED`，以及 2/8/16/32 秒检查点各自看到的 bond 状态。
2. 蓝牙层 `createBond … from uid/pid` 那一行，确认调用方是 PenAutoPair（uid 10339）。
3. shim::btm 中从 Create bond 到 `ACL Connection successful` 的间隔。这是"未配对的笔只在吸附边沿后短时间可连接"那个推断的第四个样本。
4. 用户取消配对时，蓝牙层 `removeBond` 是否打印调用方、打印成什么样。这是有意的取消，正好回答"这台 ROM 的 removeBond 会不会记录调用方"，对将来追 11:03 那次有用。
5. 最终 `PAIRING_SUCCEEDED` 是由哪个检查点或哪次回调记下的。

停止条件不变：没有派发、没有配对框、或配对失败，就停下发 `BLOCKED`，不做 5、9、8。
