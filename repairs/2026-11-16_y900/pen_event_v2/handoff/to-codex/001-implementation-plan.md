TYPE: INFO

# 001 实施方案：恢复配对、补上"重新配对"职责、修正诊断字段

发出：2026-11-17，Fable。通信规则见 `handoff/README.md`。下文相对路径都以 `repairs/2026-11-16_y900/pen_event_v2/` 为根。

读完后请先在 `handoff/to-fable/001-ack.md` 回一条 `TYPE: ACK`，写明你对各阶段的理解、打算的实现位置，以及你不同意的地方。不同意可以直接说，我会回复。

## 1. 背景：审核发现了什么

你写的 `reviewer/FABLE_REVIEW_HANDOFF.md` 我已审完。结论与 handoff 的侧重点不同，以下是我核对到的事实，实现前请自己再验证一遍。

### 1.1 已确认

**A. "重新吸附不弹配对框"的原因：现在没有任何一层负责重新配对。**

- ROM 唯一的自动配对入口是 `/odm/bin/pen_hall.sh` 的 `pen_autopair`。它给 `com.futureharmony.penautopair/.PairReceiver`（uid 10339）发广播，由后者调用 `createBond`，系统随后弹出配对框。handoff 里没有提到这条链。
  广播形式：
  ```sh
  am broadcast --user 0 -f 0x20 --async \
      -n com.futureharmony.penautopair/.PairReceiver \
      -a com.futureharmony.penautopair.CMD \
      --es op attach --es mac "<AA:BB:CC:DD:EE:FF 或空>"
  ```
- 它的触发条件是 `pen_mac_colon` 为空（`/odm/bin/pen_common.sh` 的 `pen_mac_raw`：先读 `settings global ipe_pencil_mac_addr`，为空再查 `bt_config.conf`）。
- 现状：bond 已被删除，`/data/misc/bluedroid/bt_config.conf` 中 `ac:79` 为 0 条；但 `settings global ipe_pencil_mac_addr` 仍是 `DC:EB:4D:06:AC:79`。所以这个条件永远判为"已配对"。
- 而且 `init.svc.c17fix_pen_hall` 现在是 `stopped`，`/data/adb/modules/pen_controller/owns-odm-hall-stop` 存在。`/data/local/tmp/observations-pen-odm.txt` 在 11:03:12 之后没有任何"吸附 →"记录，11:06、11:07、11:13、11:15 四次重新吸附都没有执行体。
- 控制器源码（`inbox/pen-fix-src-20261116/Pad/pen-controller/src/`）和桥接源码（`nativebridge_revision/src/`）里都没有 `createBond`。

**B. Remove bond 调用方的证据已经丢失。**

- 设备 logcat 环形缓冲只有 256 KiB（`logcat -g`）。`reviewer/device-revision-deploy/` 下三份日志里，蓝牙进程 pid 5237 最早的行在 11:04:2x，11:03:09 和 11:03:29 两个时刻的蓝牙 Java 层日志都不在。
- 可以排除 PenAutoPair：那次开机它没有 `am_proc_start`，反汇编结果里只有 `createBond`，没有 `removeBond`。APK 与 smali 在 `reviewer/fable-review/`。
- 11:03:09.451 的 Create bond 也不是 PenAutoPair 或 ipemanager 发起的（BLE 进程 11:03:12.448 才启动）。

**C. 最初的 KEY_MISSING 与新开机入口无关。** 蓝牙 11:03:08.934 打开，09.032 系统 HID 自动回连，09.371 密钥缺失，早于 ODM 脚本、launcher、BLE 服务的任何动作。

### 1.2 推断，未证实

- Create bond 紧跟"LE HID Open failed"12ms，Remove bond 与 Encryption success 同毫秒，更像蓝牙进程内部（含 OPLUS 定制）的行为，而不是外部应用。
- 密钥缺失出在主机端还是笔端，无法区分。

### 1.3 handoff 中需要更正的地方

- BLE 进程 8959 在 11:03:12.448 的启动来源有歧义。ODM `pen_hall.sh` 在 11:03:12 也执行了 `am startservice … -a com.oplus.ipemanager.action.CONNECT_PENCIL`（观察日志"吸附 → CONNECT_PENCIL DC:EB:4D:06:AC:79"），调用包同样显示为 `com.android.shell`。不能直接归给新开机入口。
- `launcher.log` 记录 `NATIVE_BOOT_EVENTS exit reason=startup_timeout checks=12 bluetooth_events=0 file_events=42`：恢复观察器 203 秒内没收到任何蓝牙事件就退出了，之后无人值守。
- `com.futureharmony.lenovopenbridge`（uid 10338）作为 Xposed 模块已禁用，但作为普通应用仍在 11:03:16 被 root 广播唤起，并在 bond 变 NONE 后约 70ms 访问 provider。它的 dex 没人看过。

## 2. 边界

**可以直接做：**

- 设备只读查询；`logcat -G` 调整缓冲大小；把日志落盘到 `/data/local/tmp/` 并拉回本地。
- 本地写代码、构建、离线测试、git commit 到当前分支 `codex/pen-nativebridge-v2`。
- 替换 `/data/adb/modules/pen_controller/` 下的模块文件，前提是：已通过我的审核，已做设备端备份，并且能用脚本回滚。

**必须先发 `NEED-USER` 并等用户同意：**

- 重启设备。
- 任何会弹配对框或改变 bond 状态的操作（包括给 PenAutoPair 发广播）。配对框只能由用户本人点。
- git push。

**不做：**

- 不清蓝牙数据，不改写 `bt_config.conf` 或任何密钥。
- 不改 `/odm` 分区。
- 不放宽桥接的 `BOND_BONDED` 身份门。
- 不在桥接 APK（跑在 `com.oplus.ipemanager` 里的那部分）里加 `createBond` / `removeBond` / `connectGatt`。
- 不清除也不改写 `settings global ipe_pencil_mac_addr`（ipemanager 可能依赖它）；只是不再把它当作"已配对"的判据。
- 第二层（netlink 重建）和第三层（去固定 tick）暂停，直到本方案的验收通过。

## 3. 阶段

每个阶段做完发一条 `REVIEW-REQUEST`，我审过再进下一阶段。阶段 0 和阶段 1 的离线部分可以并行。

### 阶段 0：带取证的配对恢复

目的：让笔恢复可用，同时拿到上次丢失的调用方证据。

1. 写一个采集脚本（放 `handoff/evidence/` 或 `reviewer/`），做这些事：
   - `logcat -G 16M`，记录原值以便恢复。
   - 后台把 `logcat -b all -v threadtime,uid` 持续写到设备文件，不加过滤。
   - 采集前后各存一份 `dumpsys bluetooth_manager`。
2. 发 `NEED-USER`：请用户把笔吸附好，然后由你或用户发 1.1-A 里那条广播（`mac` 填 `DC:EB:4D:06:AC:79`），用户在配对框点确认。也可以让用户改为在系统设置里手动配对，两种都行，记录用的是哪种。
3. 采集结束后回答这几个问题，证据行原样贴出：
   - 蓝牙进程有没有打印 `createBond` / `removeBond` 的调用方 uid/pid？这台 ROM 是否打印我没能确认，如实报告。
   - 这次配对成功了吗？成功的话 bond 状态、HID 连接、桥接是否到 READY。
   - 如果 Remove bond 再次出现：调用方是谁；同一时刻前后 50ms 内蓝牙进程的全部日志行。
4. 结果分支：
   - 配对成功且没有 Remove bond：继续阶段 1。上次的失败记为"未复现"，不要写成已解决。
   - Remove bond 复现：停下来发 `BLOCKED`，附证据。不要自己加规避逻辑，我们先一起看调用方。

### 阶段 1：补上"未配对 → 请求配对"的职责

问题是 1.1-A：模块停掉了 ODM hall 监视器，把配对入口也一起停了，自己又没有接管。

**要达到的行为：** 笔吸附，且目标笔的真实 bond 状态不是 `BOND_BONDED`，且蓝牙已开启时，向 PenAutoPair 发出配对请求，让系统弹出配对框。已配对时一次都不发。

**我建议的位置：** 控制器（`controller.dex`，源码在 `inbox/pen-fix-src-20261116/Pad/pen-controller/src/penfix/`）。理由是吸附边沿只有它知道，它以 root 运行可以发广播，`RomBluetooth.java` 已经在读 bond 状态。如果你核对后认为别的位置更小、更安全，在 ACK 里说明理由。

**约束：**

- "已配对"的判据只用蓝牙栈的真实 bond 状态。不用 settings 里的 MAC，也不用 `bt_config.conf` 文本。
- 目标地址来源：先用已知的目标笔身份；没有时用充电线圈报告的地址（控制器日志里的 `previous_identity` / ODM 的 `source=cps`）。全 0、全 F 视为无效。地址未知时可以发空 `mac`，由 PenAutoPair 按名字扫描。
- 发送要有界：每次吸附边沿最多发起一轮；一轮内的重发次数和总时长写成具名常量并说明取值依据（ODM 原值是每 10 秒一次、上限 45 秒，见 `/odm/etc/c17fix_pen.conf` 的 `PEN_AUTOPAIR_*`）。笔离开、bond 变为 `BOND_BONDED` 或蓝牙关闭时立即停止。不新增常驻轮询。
- 进入 `BOND_BONDING` 之后不再重发，避免和进行中的配对抢。
- 发送前请先反汇编核对 `PairReceiver` 对 `op=attach` 的实际处理顺序（`reviewer/fable-review/work/smali/`）：我看到的是先查已配对的笔、再按地址 `directBond`、再扫描，但我没有逐行读完，以你的核对为准。
- 这是对生产 `controller.dex` 的第一次修改。改动要尽量小，并保留现有 dex 往返基线的可比性。
- 每次决定（发了、没发及原因）都要落一行到 `controller.log`，原因用固定枚举值。

**离线测试至少覆盖：**

| 场景 | 期望 |
| --- | --- |
| 吸附，已配对 | 不发 |
| 吸附，未配对，蓝牙开 | 发一轮，带正确地址 |
| 吸附，未配对，蓝牙关 | 不发；蓝牙随后打开且仍吸附时发 |
| 吸附，settings 里有 MAC 但 bond 为 NONE（即当前现场） | 发 |
| 一轮进行中笔被拿走 | 停止，不再重发 |
| 一轮进行中变为 BONDING | 停止重发 |
| 一轮进行中变为 BONDED | 停止，记为成功 |
| 配对失败回到 NONE，笔仍吸附 | 本次吸附不再自动发起新一轮；下次吸附边沿才再发 |
| 地址全 0 / 全 F / 缺失 | 发空 `mac` 或按你的设计处理，但不能把无效地址发出去 |
| 开机时笔已吸附 | 按一次吸附边沿处理 |

最后一条"失败后不自动重来"是我的取舍：避免配对框反复弹出。你有不同看法可以提。

### 阶段 2：诊断字段拆分

桥接状态里 `reason` 现在同时承载长期依赖失败和单次请求结果，后者会覆盖前者（`identity_failure: retry_budget_exhausted` 被 `request_expired` 盖掉）。

- 拆成两个字段：一个记录依赖层面最近一次失败的原因和时间，一个记录最近一次吸附请求的结果。
- 加一个显式的"目标笔未配对"原因值，和"身份校验重试耗尽"区分开。
- 只改诊断输出，不改显示条件和状态机行为。现有回归测试必须全部照旧通过。

实现在 `nativebridge_revision/src/local/penfix/compat/NativeBridgeV2.java`。

### 阶段 3：核实开机入口是否必要

回答一个问题：冷启动时，如果没有 `service.sh` 里新增的那条 `am start-service`，ODM 的 `CONNECT_PENCIL` 会不会照样把 BLE 进程拉起来？

- 先只读核对：两条命令在 11:03:12 前后的先后顺序（`launcher.log` 的时间、ODM 观察日志、events 里的 `am_proc_start`）；第一次重启（boot_id `7dc3eae6-…`）时 ODM 是否也发过 `CONNECT_PENCIL`，如果发过，为什么那次 BLE 服务没起来。
- 把结论和证据发给我。是否保留、移除或改写开机入口，等这条结论出来再定，现在不要动它。

### 阶段 4：实机验收

需要用户参与，逐项发 `NEED-USER`。每项记录 boot_id、时间、桥接状态、bond 状态。

1. 已配对，冷启动，笔吸附在位：自动连接，电量弹窗出现并自动关闭。
2. 已配对，冷启动，笔不在位，之后吸附：同上。
3. 取笔、吸笔各若干次：弹窗正常，取笔即关闭。
4. 未配对（用户在系统设置里"取消配对"后）吸附：弹出配对框，确认后连接并出弹窗。
5. 未配对，吸附后不点确认直到超时，再取下重新吸附：再次弹出配对框。
6. 蓝牙关闭再打开，笔吸附在位：恢复连接。
7. 息屏吸附、亮屏：行为与此前物理验收一致。

第 4、5 项会改变 bond 状态，每次都要用户明确同意。

## 4. 我还不知道的事

这些我没有查清，实现中碰到相关现象请记下来告诉我：

- 这台 ROM 的蓝牙层是否打印 bond API 调用方。
- `com.futureharmony.lenovopenbridge` 是否有任何 bond 相关调用。
- 模块是在什么时刻、由哪段代码停掉 `c17fix_pen_hall` 的；停之前 ODM 的那次 `CONNECT_PENCIL` 与模块自身的连接逻辑有没有重复。
- 第一次重启配对完好、第二次重启密钥缺失，两次之间主机端发生了什么。

## 5. 证据位置

- 我拉取的材料：`reviewer/fable-review/`（`penautopair/penautopair.apk`、`work/smali/`、`pen_hall.sh`、`c17fix_pen.sh`、`c17fix_pen.conf`）。
- 蓝牙历史：`reviewer/device-revision-deploy/pairing-after-redock-state.txt` 第 2618–2708 行附近，以及 `pairing-failure-full.txt` 第 448–455、1285–1290 行。读取时先去掉 NUL。
- 设备端：`/data/local/tmp/observations-pen-odm.txt`、`/data/adb/modules/pen_controller/launcher.log`、`controller.log`、`/odm/bin/pen_common.sh`。
