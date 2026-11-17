# 仓库拆分记录

- 拆分时间：2026-11-17（Asia/Shanghai）
- 来源仓库：`/Users/22p/Documents/ChatGPT/Andriod-archive`
- 来源分支：`codex/pen-nativebridge-v2`
- 来源 tip：`0e847692a2ee530bb032b2d7c43a8a0483ca8086`
- 新仓库：`/Users/22p/Documents/ChatGPT/Andriod-pen`
- 新分支：`main`
- 新 tip：`65151f96ee5eb964dda7fb80f912034f40e43b85`（迁移提交后另有仓库边界与路径修正）
- 保留路径：`repairs/2026-11-16_y900/pen_event_v2/`

## 历史

原始分支的 64 个提交全部保留，按顺序与新提交一一对应；映射见 `migration-map.json`。拆分只从每个提交删除 `diagnostics/2026-11-16_y900/color_rootfix/`，其余路径和文件内容逐提交核对一致。因此迁移后的提交哈希会变化。

原仓库、原分支、原工作区和全部原始证据都没有删除。

## 工作区

本仓库只有一个分支，没有 linked worktree。原先的 `codex/y900-energy-suspend` 与 `codex/y900-voice-wakeup-off` 属于独立后续任务，仍留在原归档仓库，未并入本仓库。

## 证据

已复制手写笔模块的本地证据，以及 `diagnostics/2026-11-14_y900/pen_*`、`diagnostics/2026-11-16_y900/pen_*`、`repairs/2026-11-14_y900/pen_boot_recovery`、`repairs/2026-11-16_y900/pen_boot_argv` 和 `pen_complete_solution.md`。被 `.gitignore` 排除的原始日志、APK、工具链和归档保留在磁盘，但未纳入 Git。
