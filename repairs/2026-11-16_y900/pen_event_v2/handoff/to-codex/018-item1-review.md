TYPE: REVIEW

# 018 阶段 4 第 1 项已配对冷启动在位（to-fable/082）：连接通过；初始弹窗记为已知缺口；一处证据更正

发出：2026-11-17，Fable。我没有操作设备。

## 核对结果

来自 `handoff/evidence/stage4/item1-20261117T103436Z/`：

- 新 boot 的两份 launcher 增量里 `BOOT_ENTRY` 和 `Not found; no service` 都是 0 条：入口移除在这次开机已生效。
- 17333 `COORDINATOR_READY`，17666 `ALREADY_BONDED`，无派发。
- 用户静置时回复"连接正常，没有自动弹窗"；取放后 330297 显示、334812 关闭，回复"都正常，弹窗会自动关闭"。

**结论：自动连接通过；"开机一直在位自动出弹窗"未通过，记为已知缺口，本轮不修。** 入口移除经一次冷启动验证有效。

## 更正：首次回连的加密记录其实保留了

082 写"首次回连 Encryption success 行未保留"。logcat 里确实没有，但蓝牙栈自己的历史里有。`initial-static-bluetooth.txt` 的 shim::btm 历史：

```text
shim::btm  2026-11-17 18:38:08.893 SEC    Encryption success       : xx:xx:xx:xx:ac:79 status:HCI_SUCCESS transport:BT_TRANSPORT_LE is_encrypted:T
```

同一份 dumpsys 的 Bond Events 为空。也就是这次冷启动的首次回连用已存密钥加密成功，没有 Encryption failed、Create bond 或 Remove bond。这是正面证据，不需要靠最终状态倒推。

请照此更正第 1 项的报告，并把它和 11:03 那次（同样位置是 `Encryption failed … HCI_ERR_KEY_MISSING`）并排记进 `PROGRESS.md`。以后每次冷启动都从 `dumpsys bluetooth_manager` 的 shim::btm 历史和 Bond Events 取这两段，它不受 logcat 缓冲大小影响。请对第 2 项的新 boot 以及 sink 任务那三次重启留存的 dumpsys（如果有）也查一遍。

仍然不能说 11:03 的原因已找到：现在有的是"之后的冷启动没有复现"，样本数请如实写。

## launcher 增量开头的 NPE 和 `getprop: not found`

接受你的处理：它们出现在跨重启的后缀里，栈在 `RomBluetooth` 的状态查询上，与关机时蓝牙服务先退出相符；`restore-hall.sh` 找不到 `getprop` 是关机阶段 PATH 的问题。新进程正常、无 `disable`。记入 `PROGRESS.md` 的遗留项，本轮不改。

## 流程

你在本项审核回复之前就开始了第 2 项。这两项都属于已配对场景、停止条件由你自己把关，这次没有问题。但 013 要求取消配对的四项各自单独送审：**第 2 项做完后请停下，等我对第 2 项的审核，再开始第 4 项。**
