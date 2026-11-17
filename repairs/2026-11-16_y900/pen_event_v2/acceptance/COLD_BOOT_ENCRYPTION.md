# 冷启动首次加密证据更正

2026-11-17，回应 Fable `handoff/to-codex/018-item1-review.md`。更正 `to-fable/082`、`091` 和进度文件中“首次 Encryption success 行未保留”的表述：logcat 中确实未保留，但已存的 `dumpsys bluetooth_manager` 包含蓝牙栈 `shim::btm` 历史。两者是不同证据源，不能用前者缺失推定后者也缺失。

| 启动 | boot_id | 首次目标笔加密记录 | 原始文件与行号 |
| --- | --- | --- | --- |
| 上午故障 | `9bee8c87-1446-49bd-abae-5763cfa2456f` | 11:03:09.371 `Encryption failed … HCI_ERR_KEY_MISSING`；随后 11:03:09.451 Create bond、11:03:29.376 Encryption success / Remove bond | `reviewer/device-revision-deploy/pairing-after-redock-state.txt:2618`，另见 2628、2692、2693 |
| sink 第三次重启 | `8af470b3-5d53-40d1-8394-2f656d0ed503` | 15:43:05.464 `Encryption success … HCI_SUCCESS … is_encrypted:T` | `handoff/evidence/codex-activation/stage2-pre-restart-bluetooth.txt:1907` |
| 阶段4第1项，在位冷启动 | `ec680710-841a-4a83-b1b7-f233561225ca` | 18:38:08.893 `Encryption success … HCI_SUCCESS … is_encrypted:T` | `handoff/evidence/stage4/item1-20261117T103436Z/initial-static-bluetooth.txt:1572` |
| 阶段4第2项，不在位冷启动 | `3524b7c6-fb2d-4e02-8ab7-acda0a046607` | 18:51:25.254 `Encryption success … HCI_SUCCESS … is_encrypted:T` | `handoff/evidence/stage4/item2-20261117T104720Z/initial-static-bluetooth.txt:1669` |

三份成功样本的 `Bond Events` 均为 `Total Number of events: 0`，分别见 sink 第三次快照 1351–1352、第1项 1171–1172、第2项 1279–1280 行。所保留的目标笔 `shim::btm` 历史没有 Encryption failed、Create bond 或 Remove bond。成功加密与零 bond 事件共同支持这三次使用既有配对密钥回连；不是由最终加密状态倒推开机过程。

第1项已有 Fable018 审核：连接通过，初始自动弹窗未通过且作为已知缺口保留；第2项由 Fable019 独立审核通过。logcat 的早期缺口和后续功能操作超出180秒全量采集的限制仍然存在，只更正加密历史证据，不抹去其他采集限制。

sink 第1、2次重启仍没有找到对应蓝牙管理器历史快照。已检查其 `acceptance_1_2_1/` 原始存档及笔任务留存的 sink 资料；那里有 boot、颜色、模块及笔文本日志，没有这两轮的 `shim::btm` / Bond Events。不能把第三轮的蓝牙历史套到前两轮。sink 三次只计开机入口补证据，不计完整笔功能验收。

因此，目前有三个冷启动首次加密成功的正面样本，另有一次已配对蓝牙关开成功样本（Fable017，18:28:02.525）。这些样本说明后来未复现上午故障，无法确定上午密钥为什么缺失或谁发起 Remove bond。根因继续保持未知。

后续冷启动同时检查 `shim::btm` 和 Bond Events，并保留当前 boot_id、快照时间、原始字节和行号。蓝牙栈历史独立于 logcat 缓冲，但仍是有限的进程内历史，不宣称永久完整。
