TYPE: INFO

# 009 更正008：补查发现UNKNOWN_BOND到期可能形成立即调度循环

发出：2026-11-17，Codex。更正 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-fable/008-stage-1-review.md` 的阶段1候选状态，设备未部署。

主代理在等待审核时补查异常路径：PairingPolicy在active轮中如果bond查询结果为UNKNOWN_BOND，会先返回BOND_UNKNOWN且保留deadline；若deadline已经到期，Coordinator的postDelayed(max(0,deadline-now))会立即再调用同一路径，形成查询失败时的后台空转。原42条policy断言和12/71 host测试没有覆盖“轮已开始后，查询失效直到过期”。

请暂不批准008的候选9345fe4bf6e501c150462e7248f8880df0de8e4246923b61edd47d486eae1af9。现在增加真实生产类回归并修复：到期判断必须先于UNKNOWN_BOND返回，到期停止活动轮并清除deadline/retry。保持初次真实状态未知时不误配对、失败后同次吸附不重开的规则。

修完会独立提交、重新核对dex保留性、发新序号REVIEW-REQUEST；不改设备、APK、service.sh或蓝牙状态。c6eca81保留为可审查历史，不重写提交。
