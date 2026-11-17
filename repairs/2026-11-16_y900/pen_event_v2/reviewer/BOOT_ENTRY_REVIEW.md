# 一次性开机入口验收

基线 service.sh SHA-256：`53296adaeb1b725a9ef7265bf99db1b6ad56b0016cf1010a098d2e251fa3c455`；目标：`6527f1bb83076b1c778ab50a099d2e2d4804d246561e0d7c54716fed0e12db56`。

问题已实机复现：新版APK安装后的冷启动，厂商 com.oplus.ipemanager:ble 没有运行，桥接因此没有进入onCreate，旧开机观察器只报告native_process_unproven。通过Android正常start-service进入CoreService后即READY，真实弹窗与振动验证正常。这说明订阅握手需要明确开机入口。

补丁在已有launcher完成Vector配置与全部enable flag之后、启动Controller之前增加一个明确区段。使用 `am start-service --user 0 -n com.oplus.ipemanager/.btadsorb.CoreService`，只在launcher生命周期执行一次；不增加进程、周期扫描、重试、主动蓝牙开启或TERM。子命令关闭继承fd9，launcher自己的flock不变；保存命令输出和退出码，Android Error/Exception即使rc=0也标记failure。start-service的成功仅证明系统接受请求，READY必须由当前boot/PID/starttime结构化状态单独证明。

主代理复跑verify_patch.py通过：一个插入区段、其余字节保留、正确执行次序、12个本地mock用例、stdout完整分行、正常/非零/rc0但Android错误可见、父fd9保留而子fd9关闭；两次构建输出一致。bash/dash/ksh语法通过；本地ksh不是Android mksh，设备阶段另核验sh -n与实际开机。

部署使用update-boot-entry.sh，仅替换service.sh，先保留当前service备份，不修改APK/controller.dex。完整旧签名与CE/DE回滚在前一层另有备份；若要回退整个第一层，应先回退此局部service，再使用device-revision.sh回退APK层。当前提交仅允许进入冷启动实机验证，尚未宣称重启恢复完成。
