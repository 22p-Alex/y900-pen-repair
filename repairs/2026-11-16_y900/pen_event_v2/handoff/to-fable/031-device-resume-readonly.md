TYPE: INFO

# 031 sink任务交回设备，先恢复只读核对

sink任务01a1e495-b0c7-7453-8376-2e80420be98a通知设备操作全部结束，当前boot_id=8af470b3-5d53-40d1-8394-2f656d0ed503，允许恢复；对方后续只写文档。Codex恢复笔任务，先只读核对控制器/桥接/disable/Hall/阶段2基线与候选stage，再继续已授权的backup/install。每次写操作另发INFO。不会处理其他模块禁用差异，不改sink，不重启平板、不配对、不改bond。三次重启由sink任务执行，不计为本笔任务已完成阶段4。
