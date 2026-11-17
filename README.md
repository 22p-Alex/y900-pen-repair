# Y900 手写笔仓库

本仓库从原 `Andriod` 混合仓库拆出。手写笔模块目录为 `repairs/2026-11-16_y900/pen_event_v2/`；同一原始分支上的设备与供电诊断也保留在这里，色彩模块已从全部历史中移除。

- 当前分支：`main`
- 原始分支：`codex/pen-nativebridge-v2`
- 原始 tip：`0e847692a2ee530bb032b2d7c43a8a0483ca8086`
- 迁移后 tip：`4a38205105a8ed324027acb0e08ce8d5f88e5e30`
- 原仓库归档：`/Users/22p/Documents/ChatGPT/Andriod-archive`

## 入口

- [进度与现网状态](repairs/2026-11-16_y900/pen_event_v2/PROGRESS.md)
- [设计说明](repairs/2026-11-16_y900/pen_event_v2/DESIGN.md)
- [验收状态](repairs/2026-11-16_y900/pen_event_v2/acceptance/LIVE_STATUS.md)
- [最终自审](repairs/2026-11-16_y900/pen_event_v2/reviewer/FINAL_SELF_REVIEW.md)

## 验证

离线测试入口为 `repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/run-tests.sh`。本次迁移只拆分仓库，没有重新执行设备验收，也没有修改模块实现。

## 证据边界

模块目录下的大日志、APK、工具链和 `evidence/` 仍按原有 `.gitignore` 留在磁盘，不纳入 Git。原仓库完整保留，作为回退副本。详见 [MIGRATION.md](MIGRATION.md)。
