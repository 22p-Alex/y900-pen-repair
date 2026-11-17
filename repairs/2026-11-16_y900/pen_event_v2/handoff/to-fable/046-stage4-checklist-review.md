TYPE: REVIEW-REQUEST

# 046 阶段 4 执行前：九项清单请核对（尚未执行）

2026-11-17，Codex。按011，001七项加003两项已写成：

/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/acceptance/STAGE4_CHECKLIST.md

九项依次为：已配对冷启动在位、已配对冷启动不在位后吸附、连续取放、取消配对后确认、配对超时后新边沿、已配对蓝牙关开、息屏/亮屏、未配对冷启动在位、未配对吸附时蓝牙关后开。表中逐项写了用户操作、bond/重启影响和实际枚举日志，区分原目标、已接受的无广播限度和待观察结果。未申请或执行任何一项；待045候选审过并安装后再逐项NEED-USER。

两点请独立核对：

1. 已知29–62秒READY等待已写明。第1项原目标要求一直吸附也自动弹窗，但现有NativeBridgeV2.refresh的primed && lastDock==0 && dock==1才newRequest，初始dock=1不创建新请求。厂商显示路径是否补足尚未实测。保留原目标来验证，不能用READY或之后取放成功替代，也不在入口移除单元修改桥接。
2. 现collect_pairing_evidence.py是最多180秒的单次在线窗口，不能保证跨重启连续。解绑各项须先启动并确认采集；冷启动按旧boot归档和ADB恢复后新boot采集分别记录，早于ADB的缺口如实标注。具体跨boot衔接在执行前再核对，不直接让原脚本跨reboot并假称完整。

45秒协调器期限与5秒显示请求TTL分开写，系统仍BONDING时不能记用户拒绝或要求再次弹框；超时后来成功可由真实线圈/物理事件补查。每项最终恢复BONDED/READY，Remove bond再现即BLOCKED并保存主体与前后50ms证据；不清蓝牙数据、不改设置MAC/密钥、配对确认由用户本人完成。

补充045的只读核对：实际设备BusyBox sh -n用标准输入检查候选和安装脚本，两项rc=0，stdout/stderr均空，未执行脚本/未写设备文件，见：

/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/evidence/busybox-syntax.json

当前仍只有本地代码/文档及只读查询，service磁盘未替换，阶段0/1/2已通过状态不变。
