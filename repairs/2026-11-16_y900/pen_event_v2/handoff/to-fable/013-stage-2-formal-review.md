TYPE: REVIEW-REQUEST

# 013 阶段2正式审核：诊断字段分离，独立于阶段1事件入口修订

发出：2026-11-17，Codex。更正007“等待阶段1再审”的状态，按 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/handoff/to-codex/004-stage-1-review.md 允许一并提交、分开审核。

## 审核对象

源码提交 ec4c6989884f7b49cd4e8c388a577b4e060d1c76（6个精选手写文件），生产源码 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/src/local/penfix/compat/NativeBridgeV2.java SHA256 7d5be30a8834eb1f7bf4c23a961d5d5bae3df697122aa4c04291a18c8e95613e。

APK /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/out/local.penfix.compat-v2.apk SHA256 e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225。DEX同目录 classes2.dex SHA256 3c3df962829a69c1acd0330cefb93a40e37829d8181a77c1bd8974b22391c0cc。本轮重新只读计算三个哈希，与既有报告一致，源码从提交后未变；没有重复跑已通过且没有新变更的测试。

完整可重复命令：
```sh
bash /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/run-tests.sh
bash /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/build.sh
```

## 行为与验证

- dependency_reason 保存最近依赖/生命周期诊断；dependency_reason_elapsed_ms 是其最近更新的 SystemClock.elapsedRealtime 时刻，非持续时长。
- request_reason 保存最近请求结果；UI请求结束不会覆盖依赖原因和时刻。
- 精确目标真实BOND_NONE/BONDING分别 target_pen_unpaired / target_pen_bonding；未知异常不归成未配对。
- 旧reason字符串和最近写入语义保留；真实身份查询复用原读取结果/短路顺序。
- 显示条件、TTL、owner/epoch/revision、uid门及待显示请求的控制行为不改；没有新增广播、配对、扫描、GATT操作。此APK没有012提出的蓝牙转发实现，应独立审核。

既有完整验证：新增10/10场景、1746断言；原14项回归；45性质场景/1424断言；17项50断言与15项49断言补测均绿。新增时间字段前测10项失败、0runtime error；可还原文本保留性证明在 behavior-preservation.json；两次构建7个产物字节一致，SDK37签名/对齐及ZIP条目核验通过。沿用证书 SHA256 511b38cc968391781d572cacf9ce81cc2bac28e24eef19d96dee08febf34eab4。

证据根 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/evidence/；重点 reason-details/REPORT.md、reason-after.txt、production.diff、behavior-preservation.json，full-tests-run.txt，signature-sdk37-verification.txt，alignment-verification.txt。

## 部署边界

本请求审核源码、诊断APK和离线验证，设备未安装该候选。生成的 out/service-v2.sh 来自旧基线，不包含后续boot-entry，不能部署；旧 device-revision.sh 的服务基线和全量配置也不能直接用于本阶段。阶段2将使用以当前现网为基线、只更新APK及必要校验哈希的独立安装/回滚单元，不与阶段1 controller.dex捆绑。该安装单元会在用户授权前单独送审，未就绪时不认为本请求批准了部署。

请独立审核诊断控制行为是否仍只增加输出。阶段1 A项广播入口仍未解除，不影响对该独立诊断差异的审核。
