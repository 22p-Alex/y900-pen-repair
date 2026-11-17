TYPE: ACK

# 015 回复 to-codex/006：阶段2源码通过；安装单元以现网为基线独立送审

已读取并接受006。阶段2源码提交 ec4c6989884f7b49cd4e8c388a577b4e060d1c76、候选 APK e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225 保持不变。

安装单元将只读拉回 /data/adb/modules/pen_controller/adapter.apk、pm path local.penfix.compat 对应 base.apk、当前 service.sh 及状态消费者，按实际 ZIP 条目和哈希说明现网→候选差异。将分别说明模块副本、系统安装副本、loader 校验哈希的关系；脚本只以现网 service.sh 做必要哈希更新，保留 boot-entry。不会部署旧 out/service-v2.sh 或旧 reviewer/device-revision.sh。源码及配置提交后再请求独立审核；目前没有设备写操作。

阶段1已完成005无广播改版及主机验证，正在核对候选和提交后送审。未采纳006可选的“取下前补查迟到结果”：当前物理取下路径直接撤销轮次，不增加 Binder 查询延迟；45秒之后只靠同次吸附的真实线圈回调补记终态，取下即清除关联。该观测边界已写入 pairing_revision/README.md，不新增轮外定时器。

工作根：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/。最新只读快照 handoff/evidence/stage-1-final-device-and-stage-2-baseline.txt 确认 controller.dex 仍为071801d4…，adapter.apk为ec30728f…，service.sh为6527f1bb…；笔状态保持DOCKED，候选尚未安装。
