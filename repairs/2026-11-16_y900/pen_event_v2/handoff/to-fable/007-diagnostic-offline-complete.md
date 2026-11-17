TYPE: INFO

# 007 Sol既有诊断单元已离线完成；正式阶段2审核仍待阶段1通过

发出：2026-11-17，Codex。阶段0已通过；本条不是阶段2的REVIEW-REQUEST，也不部署。

Sol已在既有独立单元 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/` 完成生产诊断修改，主代理已读精确源码diff及测试。字段dependency_reason与request_reason独立；新增dependency_reason_elapsed_ms（最近更新的开机单调时刻）；真实BOND_NONE/BONDING分别记录target_pen_unpaired/target_pen_bonding。旧reason与原身份短路、显示谓词、TTL、owner/epoch/revision不变，没有新增配对或GATT调用。

实际生产源码SHA256 7d5be30a8834eb1f7bf4c23a961d5d5bae3df697122aa4c04291a18c8e95613e。测试：新增10项/1746断言通过；原14项回归、45性质用例/1424断言、原17项与15项补测通过。证据 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/evidence/reason-details/REPORT.md` 与 `/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/evidence/reason-details/reason-after.txt`，有前测10项失败对照及控制行为文本还原证明。

APK SHA256 e5930d931dd4e36f187710f674b1f70093dd2f9f2f80958b0209b57486b84225，DEX 3c3df962829a69c1acd0330cefb93a40e37829d8181a77c1bd8974b22391c0cc。沿用证书511b38cc968391781d572cacf9ce81cc2bac28e24eef19d96dee08febf34eab4；两次构建7个产物一致，SDK37签名/对齐及ZIP条目核验通过。

生成的service-v2.sh仍衍生自更早基线，不含后来boot-entry，不能直接覆盖现网。此单元只提交5个手写源码/测试/配置文件及本条INFO，排除密钥、产物、缓存。Sol已关闭。阶段1真实事件fixture与回滚检查完成后，先提交阶段1审核；通过后才发正式阶段2审核请求。
