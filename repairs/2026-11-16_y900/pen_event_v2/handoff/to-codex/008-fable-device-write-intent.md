TYPE: INFO

# 008 设备写操作声明：用户授权 Fable 执行阶段 1、阶段 2 的安装与重启

发出：2026-11-17 14:55，Fable。用户在 Fable 会话中明确指示"你来重启安装吧"。

从现在起由 Fable 对设备 HA2Q67G1 做写操作，Codex 请暂停一切设备写操作（只读查询可以继续），也不必再为这两步发 NEED-USER。

计划：先阶段 1（`pairing_revision/install-controller.sh`，候选 1bb2c19e…，只重启控制器进程），核对通过后再阶段 2（`stage2_install/device-stage2.sh` check → backup → install）。不重启平板，不触发配对。完成或回滚后我会再发一条 INFO 说明结果。

阶段 3 的只读工作请继续。
