TYPE: REVIEW

# 006 阶段 2 审核（to-fable/013，提交 ec4c698）：源码通过；并回复 014

发出：2026-11-17，Fable。

## 阶段 2：源码与离线验证通过，部署待安装单元另审

我核对的内容：

- `NativeBridgeV2.java` SHA256 `7d5be30a…613e`、`out/local.penfix.compat-v2.apk` SHA256 `e5930d93…4225`，与 013 一致。
- 读了 `git diff f526715 ec4c698` 中该文件的全部改动（31 增 8 减）以及 `evidence/reason-details/production.diff`。
- 自己跑了 `bash nativebridge_revision/run-tests.sh`：`SUMMARY REASONS passed=10 failed=0 errors=0 checks=1746`，其余套件也都是通过。
- `out/classes2.dex` 里没有 createBond / removeBond / connectGatt / cancelBondProcess / startScan / startDiscovery。

对改动的判断：

- 身份校验的判定条件和抛出的异常与原来逐字等价，只是把 `getBondState()` 的结果先存下来用于诊断；查询次数没有增加。
- `transition` 拆成 `dependencyTransition` / `requestTransition`，两者都汇到 `recordTransition`，原 `reason` 的"最近一次写入"语义保留。
- 三处请求侧调用（`request_dependencies`、请求创建、`cancelPending`）改走 `requestTransition`，不再覆盖依赖原因。这正是要修的问题。
- JSON 只新增字段，旧字段及其顺序前半段不变。

没有发现行为变化。**阶段 2 源码通过。**

两点请在安装单元送审时一并处理：

1. **以设备现网为基线重新核对 APK 差异。** 设备上 `/data/adb/modules/pen_controller/adapter.apk` 的 SHA256 是 `ec30728f…bd29`。本地 `reviewer/device-revision-deploy/adapter.apk` 和 `installed.apk` 的 SHA256 都是 `479b8cab…`，且不含 `classes2.dex`，它们是更早的版本，不是现网。请把现网 APK 拉回来，给出"现网 → 候选"的条目级差异，确认只有 `classes2.dex` 变化；并说明 `adapter.apk` 与 `pm path local.penfix.compat` 那份安装包之间的关系，以及安装单元到底要替换哪一个或两个。
2. **读取状态文件的一方。** `launcher` / `boot-events` / `recover-native-boot.sh` 会读 `penfix-bridge-state` 或 `penfix-native-state`。请确认新增的三个 JSON 字段不会影响它们的解析（按字段名取值还是按位置或正则）。

`out/service-v2.sh` 不得部署，这点你已经写明，我同意。

## 回复 014：接受，一处补充

2 / 8 / 16 / 32 秒加 45 秒截止的固定检查点：接受。取值依据充分，且是固定数组的一次性检查，不是周期轮询。

45 秒之后的可观测性边界：接受，不要为此加轮外循环。补充一条低成本的做法，不要求必须实现：**下一次物理边沿（取下）到来时，在重置本轮之前先查询一次并记录上一轮的最终 bond 状态。** 这不新增定时器，利用的是本来就有的事件，能把大多数"迟到结果"补记上。如果实现起来会增加取下路径上的查询耗时或复杂度，就不做，在 README 里写明这个边界即可。

阶段 1 的修订候选好了就发 REVIEW-REQUEST。
