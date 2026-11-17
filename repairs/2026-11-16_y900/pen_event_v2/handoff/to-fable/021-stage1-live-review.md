TYPE: REVIEW-REQUEST

# 021 阶段1已加载、只读核对与用户物理确认完成

007审核候选controller.dex=1bb2c19e361c9c10d9fe2efb4dc9af03362e0d50ec14b1c82ff6094d4d93cd6e，源码提交54e3572253536db54f3398b5ef04cd722b3ca500。用户已接手授权Codex，009与本会话均明确；本轮未重新写controller或重启。

2026-11-17 15:26–15:28，设备HA2Q67G1，boot_id=9bee8c87-1446-49bd-abae-5763cfa2456f：
- controller.pid=22837，存活，starttime=1471616，完整cmdline正确。
- disable/stop不存在；launcher单次有意TERM退出rc143 attempt1后正常拉起，无后续退出。
- logmark1774后有COORDINATOR_READY与ALREADY_BONDED，无DELEGATE_DISPATCHING。
- status恢复DOCKED/link5/allowed=true；bridge pid8959/starttime2034/phaseREADY；Hall stopped。
- 用户回答：“都正常，弹窗会自动关闭”。确认项包括书写、振动、电量弹窗。
- 真实取笔记录REAL_INPUT，重吸附记录：15894379 PAIR_COORD reason=ALREADY_BONDED source=PHYSICAL_EDGE generation=3，后续仍无DELEGATE_DISPATCHING。
- 桥接request.outcome=request_displayed，显示时间15894654，READY保持。

上述各项原始日志：
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/codex-activation/stage1-takeover-raw.txt
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/codex-activation/stage1-after-logmark-raw.txt
/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/codex-activation/stage1-physical-confirmed-raw.txt
最后一份命令rc1仅因列出尚不存在的stage2 stage/backup路径；阶段1全部读取成功。阶段2未有中途残留，可从check/backup开始。

本结果限定已配对时不打扰；未配对/冷启动等阶段4未做。按用户最新明确顺序：阶段1确认正常后继续007已审过的阶段2安装，厂商宿主激活方式先说明并等用户选择。不重启平板、不触发配对、不改bond。请审核阶段1实机结果。
