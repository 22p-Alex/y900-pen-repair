#!/system/bin/sh
# c17fix_pen —— 霍尔监视器：吸附/离开 → IPeManager 的库存语义
#
# 为什么要做：本机是 C17 上层 + C35 硬件层的移植，Lenovo 原厂那套「笔霍尔 →
# 手写笔服务」的用户态在这一层不存在；`com.oplus.ipemanager` 只认 CoreService
# 的 startService 动作（实测广播无人接收）。于是吸附笔时「手写笔设置」页不动，
# 因为从来没人告诉它笔回来了。
#
# 通道（2026-10-23 真机实测）：
#   吸附（hall3=0）→ CONNECT_PENCIL（device_mac_info=AA:BB:…，走 HID 连接）
#                  → PENCIL_STATUS_CHANGE present=1（macAddr=12hex，pencilId=Ivy）
#   离开（hall3=1）→ PENCIL_STATUS_CHANGE present=0
# ★ 离开时**不**发 DISCONNECT_PENCIL / 不断蓝牙：present 是「在磁吸位/充电」，
#   不是「蓝牙已连」。取笔书写要的就是蓝牙保持连接，断开反而把书写震动一起弄没。
# ★ 顺序是判据（2026-10-23 静态定案）：present=1 触发的 connectPencilInMainThread
#   只做**一次** HID profile 状态查询（f2.d.b → getConnectionState，不注册监听）。
#   若 HID 还没连上，它只再发一次 HID 连接就返回，GATT（g.b/connectGatt）永远
#   不会打开 ⇒ 设置页 getConnectState() 恒为「未连接」。所以必须先等 HID 输入
#   节点出现再报 present=1；HID 迟到时补一次 present 0→1（重发 present=1 是
#   空操作：k0.h0 在 present 未变时提前 return）。

MODDIR=${0%/*}
# shellcheck disable=SC1091
. "$MODDIR/pen_common.sh"

HALL_NODE=${HALL_NODE:-/sys/devices/virtual/hall/och1909/hall3}
HALL_POLL_SEC=${HALL_POLL_SEC:-1}
HALL_DEBOUNCE_SEC=${HALL_DEBOUNCE_SEC:-0.6}

obs "hall 监视器启动（${HALL_NODE}，0=吸附 / 1=离开）"

##########################################################################################
# 吸附即配对（首次配对免进设置翻列表）
#
# 为什么挂在这里：清盘之后 `pen_mac_colon` 的两条来源（settings 的
# ipe_pencil_mac_addr、bluetooth:bluetooth 的 bt_config.conf）**都是空的**，
# 所以吸附是唯一能自动补上配对的机会，而吸附边沿只有本脚本知道。
#
# 谁去配：PenAutoPair（/odm/bin/penautopair.apk，普通 app）。
# 它按「名字」或「地址」匹配 BLE 广播，再 createBond。
# 配完由系统弹 com.oplus.wirelesssettings/…BluetoothPairingDialog，用户点
# 「允许配对」；这是本项目选定的体验（2026-10-28 用户确认）。
#
# 判据：MAC 出现 = 配对成功（bt_config.conf 里有了这条记录）。
#
# ★★ 2026-10-30 真机判负后的两处重写（r114 上「吸附不弹框」的根因链）：
#   ① **地址提示**：未配对时也能知道笔的地址 —— 无线充电带内 ASK 包里就有
#      （STATE_FILE `mac=DC:EB:4D:06:77:DD source=cps`）。原实现只按名字匹配，
#      而 `BluetoothDevice.getName()` 对刚扫到的设备常返回空，名字匹配整条失效。
#   ② **重发而不是只发一次**：`am broadcast` 默认**阻塞到接收器跑完**，于是
#      goAsync 的 8 s 扫描期间 hall 监视器既不看霍尔也不重发（真机时间线：
#      09:22:53 发广播 → 09:23:01 才打出「已请求自动配对」，其间霍尔判据失效）。
#      改成 `--async` + 每 PEN_AUTOPAIR_RESCAN_SEC 秒重发一轮。
# ★ 用户 2026-10-30 裁定：**只在吸附窗口配对**。吸附/充电时笔会停广播、窗口
#   内可能一条都收不到——这条代价由窗口内周期重发扛，**不在离开边沿补发**
#   （拿开笔不触发自动配对；离开边沿补发那一条已整条删除）。
##########################################################################################
pen_autopair_enabled() {
    case "${PEN_AUTOPAIR:-1}" in
        0 | off | false | no) return 1 ;;
    esac
    return 0
}

# 发一条配对广播。#1 = 地址提示（可为空）。
# ★ -f 0x20 = FLAG_INCLUDE_STOPPED_PACKAGES，**不能省**：apk 刚被 pm install
#   完处于 stopped 状态（它没有 launcher，永远不会自己启动），显式广播默认
#   **不投递给 stopped 包** = 静默丢弃 = 「已请求自动配对」打在日志里、配对框
#   却永远不弹（r101 真机判负原文，2026-10-29）。单变量判正：同一台设备同一
#   条广播加 0x20 后接收器立即执行（logcat PenAutoPair: scan_begin）。
#   同族先例 = pen_common.sh 发 PenBridgeReceiver 的 -f 0x20。
# ★ --async 的理由见上面 ②：不加就等于把 hall 监视器锁 8 s。
pen_autopair_broadcast() { # [$1=AA:BB:…]  空串 = 不带地址提示
    am broadcast --user 0 -f 0x20 --async \
        -n "${AUTOPAIR_RECEIVER:-com.futureharmony.penautopair/.PairReceiver}" \
        -a com.futureharmony.penautopair.CMD \
        --es op attach --es mac "${1:-}" \
        </dev/null >/dev/null 2>&1
}

# apk 就绪门。★ 为什么需要：rc 里 c17fix_pen_main（pm install 本 apk）与
#   c17fix_pen_hall 由**同一个** `on property:sys.boot_completed=1` 触发、
#   init 不保证先后 ⇒ 开机时笔若吸附在位（常态），hall 主循环 `_last=""`
#   首次轮询即视为吸附边沿，广播可能赶在 pm install 完成之前 ⇒ 发到不存在
#   的组件、静默失败，且本轮不重发。pm path 打出 `package:` = 至少装上了
#   （stopped 没关系，广播带 -f 0x20）。
pen_autopair_ready() {
    _ap_i=0
    while [ "$_ap_i" -lt "${PEN_AUTOPAIR_READY_SEC:-15}" ]; do
        if pm path "$AUTOPAIR_PKG" </dev/null 2>/dev/null | grep -q '^package:'; then
            return 0
        fi
        sleep 2
        _ap_i=$((_ap_i + 2))
    done
    obs "WARN: PenAutoPair ${PEN_AUTOPAIR_READY_SEC:-15}s 内未就绪（pm install 失败或更慢）⇒ 跳过本轮自动配对"
    return 1
}

pen_autopair() {
    pen_autopair_ready || return 1
    _ap_waited=0
    _ap_limit=${PEN_AUTOPAIR_WAIT_SEC:-45}
    _ap_round=${PEN_AUTOPAIR_RESCAN_SEC:-8}
    # 地址提示：吸附时 CPS 已经从充电线圈的 ASK 包里解出来了（没有则只按名字）
    _ap_hint=$(pen_mac_charger 2>/dev/null)
    _ap_next=-1
    while [ "$_ap_waited" -lt "$_ap_limit" ]; do
        if [ "$_ap_waited" -ge "$_ap_next" ]; then
            pen_autopair_broadcast "$_ap_hint"
            obs "吸附 → 未配对，已请求自动配对（上限 ${_ap_limit}s，地址提示=${_ap_hint:-无}）"
            _ap_next=$((_ap_waited + _ap_round))
        fi
        sleep 2
        _ap_waited=$((_ap_waited + 2))
        # 等待期间可能被拿走：那样配不配都无所谓，别在这儿耗到超时
        if ! pen_hall_docked; then
            obs "自动配对等待期间笔离开 ⇒ 放弃本轮（已等 ${_ap_waited}s）"
            return 1
        fi
        _ap_mac=$(pen_mac_colon)
        if [ -n "$_ap_mac" ]; then
            obs "自动配对完成（${_ap_waited}s）mac=${_ap_mac}"
            return 0
        fi
    done
    obs "WARN: ${_ap_limit}s 内未完成配对（可能没点确认框，或笔没在广播）"
    return 1
}

# 吸附完成：HID 在位 → present=1；否则先报、等 HID 迟到再补 0→1。
# 每次上报 present=1 前复核霍尔：等待期间笔可能已被拿走（等待最长几十秒），
# 那种情况不能报「在磁吸位」，交给离开边沿收敛。
attach_pen() { # $1=12hex  $2=AA:BB:…
    _a_mac=$1
    _a_colon=$2
    # 电量/充电与连接链无关：吸附边沿先把缓存/CPS 兜底落到 provider，
    # 这样待会儿 present=1 时 CoreService.d() 读得到电量（胶囊用它）。
    pen_apply_cached "$_a_mac"
    if [ -n "$_a_colon" ]; then
        send_connect_pencil "$_a_colon"
        obs "吸附 → CONNECT_PENCIL ${_a_colon}"
    else
        obs "吸附 → 未找到笔 MAC（settings/bt_config 都没有，跳过连接与 present）"
        return 0
    fi
    [ -n "$_a_mac" ] || return 0

    if pen_hid_wait "${HID_WAIT_SEC:-15}"; then
        if pen_hall_docked; then
            pen_apply_cached "$_a_mac"
            send_pen_status 1 "$_a_mac"
            obs "吸附 → HID 已在位，present=1 mac=${_a_mac}"
        else
            obs "HID 已到位但笔已离开磁吸位 ⇒ 不报 present=1（交给离开边沿）"
        fi
        return 0
    fi

    pen_apply_cached "$_a_mac"
    send_pen_status 1 "$_a_mac"
    obs "吸附 → HID ${HID_WAIT_SEC:-15}s 未到位，先报 present=1（库存链会自己发起 HID 连接）"
    if ! pen_hid_wait "${HID_LATE_SEC:-20}"; then
        obs "WARN: HID ${HID_LATE_SEC:-20}s 内仍未连上 ⇒ 本次吸附没有 GATT（页面会显示未连接）"
        return 0
    fi
    if ! pen_hall_docked; then
        obs "HID 迟到但笔已离开磁吸位 ⇒ 不补 present=1"
        return 0
    fi
    if pen_present_rearm "$_a_mac"; then
        pen_apply_cached "$_a_mac"
        obs "吸附 → HID 迟到，已补 present 0→1 mac=${_a_mac}"
    else
        obs "补报前复核：笔已离开磁吸位 ⇒ 不发 present=1（交给离开边沿）"
    fi
}

_last=""

while :; do
    hall_raw=$(cat "$HALL_NODE" 2>/dev/null)
    hall_val=${hall_raw##* }
    case "$hall_val" in
        0 | 1) ;;
        *)
            sleep 5
            continue
            ;;
    esac

    if [ "$hall_val" != "$_last" ]; then
        # 边沿：先复查一次，抖动不当作边沿（吸附时线圈会把霍尔拉出毛刺）
        sleep "$HALL_DEBOUNCE_SEC"
        hall_raw2=$(cat "$HALL_NODE" 2>/dev/null)
        hall_val2=${hall_raw2##* }
        if [ "$hall_val2" != "$hall_val" ]; then
            sleep "$HALL_POLL_SEC"
            continue
        fi
        _last=$hall_val

        if [ "$hall_val" = "0" ]; then
            hall_colon=$(pen_mac_colon)
            # 空 MAC = 这支笔还没配对过（两条来源都没有记录）⇒ 先让 PenAutoPair
            # 扫出来配对；配完后 MAC 落进 bt_config，下面照原路走 CONNECT_PENCIL。
            if [ -z "$hall_colon" ] && pen_autopair_enabled; then
                pen_autopair
                hall_colon=$(pen_mac_colon)
            fi
            hall_mac=""
            [ -n "$hall_colon" ] && hall_mac=$(printf '%s' "$hall_colon" | tr -d ':')
            attach_pen "$hall_mac" "$hall_colon"
        else
            hall_mac=$(pen_mac_compact)
            if [ -n "$hall_mac" ]; then
                send_pen_status 0 "$hall_mac"
                obs "离开 → PENCIL_STATUS_CHANGE present=0 mac=${hall_mac}"
            fi
            # 自动配对只在**吸附窗口**触发（用户 2026-10-30 裁定：拿开笔不配对）。
            #   吸附/充电时笔确实会停广播，窗口内可能一条都收不到——这条代价由
            #   吸附窗口的周期重发（PEN_AUTOPAIR_RESCAN_SEC）扛，不在离开边沿补。
            # 霍尔离开是充电状态的硬边沿：CPS 的 ATTACHED/充电字节可能滞后。
            # 先改缓存（下次吸附的瞬时读数不会带旧值），再写两个存储并刷新页面。
            pen_state_set charging 0
            pen_state_set attached 0
            pen_publish_charging 0
        fi
    fi

    sleep "$HALL_POLL_SEC"
done
