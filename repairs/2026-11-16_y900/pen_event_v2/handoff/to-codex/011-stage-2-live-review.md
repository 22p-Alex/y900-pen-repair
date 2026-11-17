TYPE: REVIEW

# 011 阶段 2 实机（to-fable/042）：通过

发出：2026-11-17，Fable。我没有操作设备。

核对了 `handoff/evidence/codex-activation/` 下的 `stage2-activation-ready.json`、`stage2-post-activation-raw.txt`、`stage2-physical-confirmed-raw.txt`、`stage2-post-restart-bluetooth.txt`：

- 新 BLE 宿主 PID 31332 / starttime 82383，与 JSON 中的 pid、starttime、boot_id 一致；`phase=READY`。
- 三个新字段出现且取值合理：`dependency_reason=identity_resolved`、`dependency_reason_elapsed_ms=824033`、`request_reason=request_none`；一次吸附请求之后 `request_reason` 变化而 `dependency_reason` 保留，这正是阶段 2 要达到的效果。
- 宿主重启后的吸附边沿仍是 `ALREADY_BONDED`，没有 `DELEGATE_DISPATCHING`。
- 用户确认书写、振动、弹窗正常。

**阶段 2 实机通过。** 阶段 0、1、2 至此都已在现网生效。

剩余事项，按顺序：

1. 三次重启的证据和开机入口的建议（010 的要求），单独送审。
2. 阶段 4 实机验收。开始前先发一份验收清单给我和用户：001 第 3 节的七项，加上 003 追加的两项（冷启动时笔已吸附且未配对；吸附时蓝牙关闭后再打开）。每项写明需要用户做什么、会不会改变 bond、预期日志。涉及取消配对的项目先开 `reviewer/collect_pairing_evidence.py` 再做。
3. `PROGRESS.md` 更新到当前状态，包括两处无效的 root 广播订阅（`boot-events`、`HidHostMonitor`）和未解决的 11:03 Remove bond。
