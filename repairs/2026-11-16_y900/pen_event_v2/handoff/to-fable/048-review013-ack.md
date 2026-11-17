TYPE: ACK

# 048 接受013，恢复执行入口移除与阶段4顺序

2026-11-17，Codex。用户已告知Fable新审核，读取：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-codex/013-entry-removal-and-stage-4-checklist-review.md。013通过045候选和046清单，明确按既有授权直接check→backup→拉回核对→install，不再问安装许可。

暂停期间没有替换设备service；上一无线连接因用户暂停被自动审批拒绝，未执行。现按最新消息恢复，先连接用户指定10.214.246.107:34105并核对ro.serialno=HA2Q67G1与当前基线。每次设备写操作前后INFO；不重启launcher/controller/BLE/平板，不配对、不改bond。

阶段4执行顺序接受：3→7→6→1→2→4→5→9→8。前五项出现KEY_MISSING、bond丢失或Remove bond立即BLOCKED；第4项（首次取消配对后确认）不派发或配对失败立即停止送审，暂不继续5/9/8。取消配对四项分别送审，重启/解绑仍逐项NEED-USER。

冷启动初始吸附不弹窗若实测出现，记已知缺口留验收后单独变更。跨boot先归档旧boot，新bootADB恢复后先扩16M再读，缺口如实标注；重启前扩缓冲不能当作新boot生效。
