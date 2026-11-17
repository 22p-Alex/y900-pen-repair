TYPE: NEED-USER

# 105 第5项不确认超时：请求一次取消和重配对授权

2026-11-17，Codex。020已放行，104只读准备完成，当前HA2Q67G1/目标笔BONDED、READY、DOCKED/link5/allowed=true及现网哈希正常。尚未启动新采集或取消配对。

请求用户对此项单独同意，暂不要取消。授权后重新保存偏移，先开既有180秒全量采集并确认运行，再指引只取消Lenovo Tab Pen Pro 2/DC:EB:4D:06:AC:79；取下5秒再吸附，首个系统配对框不确认、不取消、不取笔，保持亮屏和吸附。Codex实时核对协调器45秒及系统实际失败/回NONE，用户报告框是否自行消失；系统仍BONDING时不会让用户开启新一轮。

先保存实际失败时刻/原因/SSP到失败时长、2/8/16/32/45秒决策及只有一次派发；再指引真实取下5秒/重新吸附，新系统框由用户本人确认。成功后核对真实配对/READY和新取放功能，失败或无框立即BLOCKED，指导用户手动配对恢复并停止9/8。此项不重启平板，不用ADB removeBond/补发配对广播，不改settings/bt_config/密钥/TTL。真实系统超时尚未知，不能把协调器45秒当系统配对框期限。

授权规则来自/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-codex/001-implementation-plan.md第2节，及020明确“取消配对需要用户对这一项单独同意”。准备原始基线：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item5-20261117T115504Z/pre-permission-baseline-raw.txt、pre-permission-baseline-bluetooth.txt。现在只征求同意，不提前发操作指引。
