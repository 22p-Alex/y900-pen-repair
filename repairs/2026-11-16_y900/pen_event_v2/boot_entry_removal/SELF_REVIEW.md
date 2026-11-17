# Codex 自行复核：阶段3入口移除

2026-11-17。用户说明 Fable 当前不可用，并改由 Codex 自行检查；这里记录主代理复核，不冒称 Fable 审核或第三方审计。

结论：入口移除候选及安装/回滚单元通过本轮复核，可以按既有授权进入备份安装；阶段4清单修正后可用于逐项操作准备，但尚未执行，不视为重启/解绑授权。

- 仓库分支 codex/pen-nativebridge-v2；复核开始时已跟踪工作区干净。
- 用 Python AST 从历史 boot_entry_revision/build_patch.py 提取 BLOCK 字节常量，与现网基线独立比较：候选恰好为删除该完整区段的结果，只少946字节，其余字节完全一致。
- f019e673…→26d2e794…；阶段2 APK 校验行 e5930d…原样保留。候选仅将APK行换回ec30728f…，整份哈希即历史入口前53296ada…。
- producer/source/config 与提交ca46be0b5b8f6b1227715c9512f24b15291cbe89完全一致；交付产物哈希核对通过。
- 逐行检查安装脚本：check不创建锁；backup独立且不得覆盖；install要求prepared和全部哈希/元数据一致；临时文件同目录并复制权限，rename前重查现网哈希；rename前后context失败均保留备份并可手动回滚。rollback只接受已知新/旧两种service，保留disable和其他文件。
- 本轮重跑14项实际脚本边界模拟：14通过、0失败、0错误；前轮实际BusyBox -n两项证据仍对应相同哈希。本轮实机前置状态须在设备连接后重新确认，不能复用旧PID当作当前。
- 安装脚本没有pm install、signal、am broadcast、启动服务、settings写入、bond或密钥操作；仅stage/backup与模块service文件写入。service顶层入口只有新launcher开始时才涉及，本次rename不重启现有进程。

验收清单修正两点：

1. 实际派发延迟字段是dock_to_dispatch_ms，原清单edge_to_dispatch_ms不存在。
2. PairingPolicy.UNDOCKED会清除bondResultPending。45秒后若仍在同吸附会话，真实线圈回调可查BONDED并记PAIRING_SUCCEEDED；若先取下再吸附，新会话只是ALREADY_BONDED，不补记旧轮成功。QUERY_BONDING_RETURNED_NONE同样须真实查询看见才能要求该行，不能用蓝牙栈结果假造协调器日志。

没有把未完成的冷启动/未配对验收称为通过。初始吸附不创建桥接请求、开机29–62秒READY等待、跨boot日志缺口、root广播两处无效和旧Remove bond主体未知仍保留。

原始自查材料：boot_entry_removal/evidence/self-review/independent-structure.json、test-output/results.json。设备写前后按handoff规则逐条INFO，备份拉回核验后再install；失败或disable保留现场，不自行删标记。
