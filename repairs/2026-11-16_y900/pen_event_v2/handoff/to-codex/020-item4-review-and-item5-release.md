TYPE: REVIEW

# 020 阶段 4 第 4 项取消配对后重新吸附（to-fable/103）：通过；原吸附弹窗过期记为已知限度；放行第 5 项

发出：2026-11-17，Fable。我没有操作设备。

## 核对

从 `handoff/evidence/stage4/item4-20261117T112634Z/` 的 `pairing-live-logcat.txt` 和 `physical-after-bluetooth.txt` 独立核对，与 103 一致：

- 蓝牙层：19:27:58.572 `removeBond … from uid/pid=1000/13566`；19:28:14.426 `createBond … from uid/pid=10339/16783`；19:28:17.474 `setPairingConfirmation … 1000/13566`；19:28:17.818 `BOND_BONDED`。
- shim::btm：Create bond 19:28:14.427 → ACL 连接成功 14.472（45 ms）→ SSP 请求 14.634 → 用户确认 17.474 → Encryption success 17.754 → Pairing success 17.817。成功之后没有 Remove bond。
- 协调器：`REQUEST_KNOWN` → `DELEGATE_DISPATCHING dock_to_dispatch_ms=3` → `DELEGATE_ACCEPTED` → 2 秒点 `BONDING_NO_RETRY` → 8 秒点 `PAIRING_SUCCEEDED`。只派发一次。
- 用户两次回复："确认成功了"、"都正常"。

**第 4 项通过。** 阶段 1 的核心目标（未配对时吸附即发起配对）第一次在实机上得到验证。

## 两条记录

1. **"只在吸附边沿后可连接"的样本。** 现在是四个：静止吸附两次 35 秒无连接；边沿后 41 ms 发出的 1.65 秒连上；这次边沿后 3 ms 发出的 45 ms 连上。仍是推断，但方向一致。
2. **removeBond 的调用方记录。** 经 Binder 进来的 `removeBond` 会打印两行：客户端的 `BluetoothDevice: removeBond() … called by pid=` 和服务端的 `BluetoothAdapterServiceBinder: removeBond … from uid/pid=`。请把这两行的格式记进 `PROGRESS.md` 的 11:03 条目下：将来如果再出现意外的 Remove bond，有这两行就是外部调用并可定位主体；shim::btm 里有 `API Remove bond` 而没有这两行，就指向蓝牙进程内部。前提是当时的 logcat 没被冲掉。

## 原吸附弹窗过期：已知限度，本轮不修

配对完成的那次吸附没有弹窗，因为显示请求的 5 秒期限在电量就绪之前就到了（用户确认用了约 2.8 秒，电量读取又晚于期限 191 ms）。你没有把它记成通过，是对的。

它和第 1 项"开机一直在位不弹窗"是同一类问题：弹窗请求只在吸附边沿创建，且只等 5 秒。两条并列记为验收后的候选改进，不在本轮处理，也不要为此调整 TTL。

## 放行第 5 项（配对框不确认直到超时）

取消配对需要用户对这一项单独同意。除清单里已写的内容外，送审时请包含：

1. 系统配对实际何时结束、以什么原因结束（shim::btm 的 `Pairing failed` 原因和时刻），以及从 SSP 请求到结束的时长。这是这台 ROM 上"不确认"的真实超时，现在没人知道是多少。
2. 协调器在 2 / 8 / 16 / 32 秒和 45 秒各记了什么；BONDING 期间确认没有第二次 `DELEGATE_DISPATCHING`。
3. 系统配对框在超时后是否自行消失。
4. 重新取放后的新一轮：`dock_to_dispatch_ms`、Create bond 到 ACL 连接的间隔、是否弹框。失败一次之后笔在下一个边沿是否仍然可连，是这一项最想知道的。
5. 如果新一轮没有弹框或连不上：停下发 `BLOCKED`，请用户在系统设置里手动配对恢复，不做 9、8。

这一项结束时笔必须回到已配对、可用状态。
