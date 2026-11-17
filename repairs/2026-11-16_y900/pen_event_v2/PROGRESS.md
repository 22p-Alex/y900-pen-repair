# 重构进度

更新：2026-11-17；用户已授权按审阅意见返工。AG Sol 继续实现，主代理负责设计、独立验收及设备检查。

| 层 | 范围 | 当前状态 | 还需完成 |
| --- | --- | --- | --- |
| 第一层 | 原生弹窗桥接：订阅、身份握手、请求保留、生命周期 | 返工已提交安装；独立14项与热启动物理验收通过 | 一次性CoreService开机入口已构建验收；提交、部署并冷启动验收 |
| 第二层 | 事件通道：重建、溢出对账、可靠接收 | 设计与现网 dex 往返基线已完成；尚未修改现网控制器 | smali 局部补丁、非目标方法零差异、通道失效/恢复验收 |
| 第三层 | 去掉固定 tick：屏幕、hall 存活、一次性 deadline | 设计已完成；尚未实施 | 核验唤醒/通知能力，选择 hall 服务事件机制，再改等待策略并测后台与功耗 |

第一层失败证据固定保留在 nativebridge/ 与 reviewer/FIRST_LAYER_REVIEW.md。返工产物单独放在 nativebridge_revision/，避免覆盖旧版对照。

主代理已修正独立测试台的两处契约问题：TX 只作为充电数据；P4 区分 LINK_STATE 和 RESOURCE_REGISTRATION 任务。修正后的参考实现 45 用例/1378 断言全绿，缺陷模型 26 条预期失败，12 个定向负控制通过核对。另加真实 card revision、同 binder 再登记、owner 切换等 7 项独立验收，首版在其中 6 项失败。

设备现已通过有线 ADB 连通：HA2Q67G1。只读基线核对确认 controller、adapter、service 哈希与设计基线相同；现网状态键为 dock=1、tx=0、link=1。返工 APK 已安装，数据和作用域恢复已核验；本版已提交baa98d6并观察到新boot。正常启动CoreService后READY，用户已确认连接/弹窗/振动/自动关闭；发现开机时CoreService无自启，正在补启动入口。原始读数保存在 reviewer/device-before-readonly/baseline.txt。

5 秒请求期限保留为可配置的暂定值并增加单调时间线；实际合理性待设备数据核对，不作为已验证的硬件恢复上限。

第一层本版离线独立报告见 reviewer/REVISION_REVIEW.md。45 项性质测试、14 项主代理回归、原/返工补测及产物核验通过。设备与本机保留完整回滚备份；安装使用现网 /data/local/tmp+restorecon 方式。源码、配置与脚本提交后再继续重启和交付。

物理验收已确认，日志显示TX=0吸附弹窗正常；取笔提前关闭，保持吸附自动关闭4511/4518ms。最新请求19ms完成；不据单次样本证明5秒TTL对慢恢复适用。新开机发现BLE服务缺席，AG Sol正实现既有launcher的一次性start-service入口（单独boot_entry_revision目录），不改控制器dex。
