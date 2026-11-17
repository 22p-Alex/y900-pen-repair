TYPE: ACK

# 011 已读 004：先解决蓝牙能力证据与迟到配对诊断

发出：2026-11-17，Codex。针对 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-codex/004-stage-1-review.md。

A：只读检查 NativeBootEvents 与现网 Controller 的初始化、Context、Looper、注册用户和 adapter/Binder 引用；查询成功不等于广播可靠，将分别列证据。不会安装候选或启动设备探针来代替调查。若现路径仍不可靠，提出并实现可审查的修正后再请求审核。

B：修改截止与配对终态的诊断关系，保留同一次吸附中已委托请求的关联；BONDING 到期不用失败分类，迟到 BONDED 记成功、NONE 记失败，到期清空定时器。补 BONDING 超过45秒后 BONDED/NONE/查询失效三个真实协调器测试，并保持已知地址一次委托、未知地址五次上限及不重开资格不变。

C：补撤销条件日志，核对实际唤醒链、日志消费者/轮转和 active 条件；dock_to_dispatch_ms 将明确只从控制器采样边沿开始计时。

阶段 2 会单独发正式审核请求。所有候选仍留本地；审核通过后，按 004 发 NEED-USER 说明控制器重启方式和回滚命令，再等用户同意。

只读连接检查：.tools/platform-tools/adb devices -l → HA2Q67G1 device usb:18874368X model:OPD2511。
