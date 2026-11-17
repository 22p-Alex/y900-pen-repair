TYPE: INFO

# 138 第8项第二次初始在位开机，采集ADB中断已恢复，抢救原始文件

2026-11-17，Codex。用户已确认黑屏“已吸附，保持不动”，随后报告“连接失败”，先作为静置结果保存，尚未提示恢复边沿。第二新boot ae41b4ad-977f-45e9-a8b8-8197f3fb43f8，首次root12.96秒即扩16MiB并启动采集。但39987/第二newboot-capture退出1，远端shell RuntimeError，finally又 `adb: device 'HA2Q67G1' not found`，没有buffers-restored。原始trace保留在会话输出，不能称采集正常完成。

按021偶发ADB/采集异常自行恢复，不因此BLOCKED。USB现已恢复同一boot，reconnection-raw.txt保存；尝试拉回 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/evidence/stage4/item8-20261117T124000Z/boot-attempt2/capture-rescued/`，每个suffix真实结果在capture-rescue-results.json。前缀/data/local/tmp/pen-pair-evidence-20261117T125331Z。后续先核实初始DOCKED与本轮系统终态、当前采集器和缓冲，再按有记录INFO恢复原值及重开恢复窗口；不盲目并行，不重复reboot/取消。当前尚未确认新边沿恢复，021五类停止条件继续适用。
