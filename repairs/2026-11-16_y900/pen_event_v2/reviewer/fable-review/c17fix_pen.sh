#!/system/bin/sh
# c17fix_pen —— 手写笔修复（**odm 镜像层**版；ksu 模块 c17fix_pen 的等价迁移）
#
# 谁调我：/odm/etc/init/c17fix_pen.rc 的 `service c17fix_pen_main`
#         （oneshot，on property:sys.boot_completed=1，seclabel u:r:shell:s0 / user root）
# 我做什么：对应模块 service.sh 的 ⑤⑥⑦ 三步 —— 那三步要 pm / settings / am，
#           所以只能住在「脚本」里，不能塞进 rc（rc 只能起进程）。
#           三个常驻守护（pen_hall / pen_state / pen_haptic）由 rc 各自单起，
#           因为它们是跟随循环、要 init 拉起；我不是它们的父亲。
#
# 与模块版的差异（只有这三处，其余逐字节同源）：
#   · conf 在 /odm/etc/c17fix_pen.conf（不叫 /odm/bin/c17fix.conf —— 那名字被 cpugov 占用）
#   · PenBridge 由 my_preload 镜像层交付 ⇒ 这里只**核对**，正常路径不再 pm install
#   · 多了 selfcheck 一节：把三条「shell 域能不能干这个」的不确定性变成开机就留痕的事实
#
# 全程不写分区、不写 persist；只写 /data 下的状态/日志文件与三个 Settings.Global 键。

PKG_DIR=${PKG_DIR:-/odm/bin}
CFG=${CFG:-/odm/etc/c17fix_pen.conf}
# shellcheck disable=SC1091
. "$PKG_DIR/pen_common.sh"

SC=/data/local/tmp/c17fix_pen.selfcheck
obs "odm c17fix_pen.sh 启动（PKG_DIR=$PKG_DIR，CFG=$CFG，PEN_ODM=$PEN_ODM）"

##########################################################################################
# ⓐ 自检：把「shell 域能不能做这件事」写成开机事实，而不是等人去猜
#    三条各自独立，任一失败**不阻断**后面的步骤（霍尔/电量互相不连坐），
#    但结论必须落盘并进日志 —— 静默失败是这个功能历史上最大的坑。
##########################################################################################
selfcheck() {
    _sc_r1=fail
    _sc_r2=fail
    _sc_r3=fail
    _sc_r4=fail
    _sc_tmp=/data/local/tmp/.c17fix_pen.sc

    # R1 = netlink NETLINK_KOBJECT_UEVENT（电量/充电的唯一来源）
    #   判据用**二进制自己的话**：pen_uevent 起来第一行就是 listening。
    #   输出落临时文件再读 —— 用命令替换 + `&` 会挂在管道上（子 shell 等不到 EOF）。
    _sc_u=$PEN_RUNDIR/pen_uevent.bin
    [ -x "$_sc_u" ] || _sc_u=$PKG_DIR/pen_uevent.bin
    if [ -x "$_sc_u" ]; then
        rm -f "$_sc_tmp" 2>/dev/null
        "$_sc_u" >"$_sc_tmp" 2>&1 &
        _sc_p=$!
        sleep 3
        kill "$_sc_p" 2>/dev/null
        wait "$_sc_p" 2>/dev/null
        _sc_out=$(cat "$_sc_tmp" 2>/dev/null)
        case "$_sc_out" in
            *listening*NETLINK_KOBJECT_UEVENT*) _sc_r1=ok ;;
        esac
        obs "selfcheck R1(netlink)=$_sc_r1 原文=$(printf '%s' "$_sc_out" | tr '\n' ' ' | cut -c1-160)"
        rm -f "$_sc_tmp" 2>/dev/null
    else
        obs "selfcheck R1=skip（缺 $_sc_u）"
    fi

    # R2 = 能不能读 /dev/input/event*（书写震动的触发源）
    #   直接 open 一次：SELinux 拒就在这一步 EACCES，不必等真人写一笔才发现。
    #   ⚠ 判的是「input_device 这类 chr_file 可读」，不是「笔的节点在」。
    _sc_r2n=none
    for _sc_d in /dev/input/event*; do
        [ -e "$_sc_d" ] || continue
        if ( : <"$_sc_d" ) 2>/dev/null; then _sc_r2=ok; _sc_r2n=$_sc_d; break; fi
    done
    obs "selfcheck R2(evdev)=$_sc_r2 节点=$_sc_r2n"

    # R3 = 能不能 exec shell_data_file（两个静态二进制走的就是这条路）
    _sc_w=$PEN_RUNDIR/pen_watch.bin
    if [ -x "$_sc_w" ]; then
        "$_sc_w" --name __c17_probe__ >/dev/null 2>&1 &
        _sc_p=$!
        sleep 1
        if kill -0 "$_sc_p" 2>/dev/null; then _sc_r3=ok; fi
        kill "$_sc_p" 2>/dev/null
        wait "$_sc_p" 2>/dev/null
        # 126/127 = 根本没执行起来（exec 被拒 / 解释器缺）；有 --name 就够它跑起来
        case "$_sc_r3" in
            ok) ;;
            *) "$_sc_w" --name __c17_probe__ >/dev/null 2>&1
               _sc_rc=$?
               [ "$_sc_rc" -ne 126 ] && [ "$_sc_rc" -ne 127 ] && _sc_r3=ok ;;
        esac
    fi
    obs "selfcheck R3(exec)=$_sc_r3 件=$_sc_w"

    # R4 = conf 真被读到（判据是 conf 里那两个只在 odm 那份才有的值非空）
    #   读不到 conf ⇒ HALL_NODE/INPUT_NAME 都是空 ⇒ 霍尔与触发源同时哑，且不报错。
    [ -n "${HALL_NODE:-}" ] && [ -n "${INPUT_NAME:-}" ] && [ -n "${PEN_ID:-}" ] && _sc_r4=ok
    obs "selfcheck R4(conf)=$_sc_r4 HALL_NODE=${HALL_NODE:-<空>} INPUT_NAME=${INPUT_NAME:-<空>} PEN_ID=${PEN_ID:-<空>}"

    # R5 = 能不能读配对记录（bt_config.conf）。SELinux+DAC 双关：
    #   CIL = shell→bluetooth_data_file 只读 allow（gen_pen_cil.py 7/8 两行），
    #   DAC = 本 rc 服务 `group bluetooth`（文件 0660 bluetooth:bluetooth，other 位 0）。
    #   清盘+重配对后守护靠它找回 MAC ⇒ 这步打不开 = CONNECT_PENCIL/present 全断，
    #   而 dontaudit 不留 avc，只能像 R2 一样**直接 open 一次**才有信号。
    _sc_r5=FAIL
    for _sc_bt in "${BT_CONFIG:-/data/misc/bluedroid/bt_config.conf}" /data/misc/bluedroid/bt_config.conf; do
        if ( : <"$_sc_bt" ) 2>/dev/null; then _sc_r5=ok; break; fi
    done
    obs "selfcheck R5(bt_config)=$_sc_r5 件=${BT_CONFIG:-/data/misc/bluedroid/bt_config.conf}"

    {
        printf 'ts=%s\n' "$(date +%s 2>/dev/null)"
        printf 'domain=%s\n' "$(cat /proc/self/attr/current 2>/dev/null)"
        printf 'R1_netlink=%s\n' "$_sc_r1"
        printf 'R2_evdev=%s\n' "$_sc_r2"
        printf 'R2_node=%s\n' "$_sc_r2n"
        printf 'R3_exec=%s\n' "$_sc_r3"
        printf 'R4_conf=%s\n' "$_sc_r4"
        printf 'R5_bt_config=%s\n' "$_sc_r5"
        printf 'PKG_DIR=%s\nCFG=%s\nPEN_RUNDIR=%s\n' "$PKG_DIR" "$CFG" "$PEN_RUNDIR"
    } >"$SC" 2>/dev/null
    chmod 644 "$SC" 2>/dev/null
    obs "selfcheck 已落盘 $SC"
}

selfcheck

##########################################################################################
# ⓑ 等 CE 解锁（/data/user 与 settings 的写入口都要它；同模块 service.sh ④）
##########################################################################################
wait_prop sys.user.0.ce_available true 120 ||
    obs "WARN: CE 120 s 未解锁 ⇒ 继续（权限/安装可能失败，下个开机自愈）"

##########################################################################################
# ⓒ PenBridge：镜像层交付 ⇒ 只核对。缺了才回退到 pm install（模块那条老路）
#    ★ 安装通道只能是 `pm install -r -d -i com.heytap.market`（AGENTS §四 纪律 42）
#    ★ 源件必须先转搬 /data/local/tmp（/odm 是 vendor_file，system_server 打不开）
##########################################################################################
PEN_PKG=${PEN_PKG:-com.futureharmony.lenovopenbridge}
if pm path "$PEN_PKG" </dev/null >/dev/null 2>&1; then
    _pp=$(pm path "$PEN_PKG" </dev/null 2>/dev/null | head -n1)
    obs "PenBridge 在位：$_pp"
    case "$_pp" in
        *my_preload*) obs "  交付层 = my_preload（镜像层，清盘也能回来）" ;;
        *) obs "  交付层 = /data（用户区安装；清盘后要靠镜像层那份接上）" ;;
    esac
elif [ -f "$PKG_DIR/penbridge.apk" ]; then
    _st=/data/local/tmp/c17fix_pen.apk
    rm -f "$_st" 2>/dev/null
    if cp "$PKG_DIR/penbridge.apk" "$_st" 2>/dev/null; then
        chmod 644 "$_st" 2>/dev/null
        _out=$(pm install -r -d -i "${INSTALLER:-com.heytap.market}" "$_st" </dev/null 2>&1)
    else
        _out="cp 到 $_st 失败"
    fi
    case "$_out" in
        *Success*) obs "已装回 ${PEN_PKG}" ;;
        *) obs "WARN: pm install 失败 ⇒ 书写震动无执行方（霍尔通道不受影响）out=$(printf '%s' "$_out" | tr '\n' ' ' | cut -c1-200)" ;;
    esac
    rm -f "$_st" 2>/dev/null
else
    obs "WARN: ${PEN_PKG} 未安装且 /odm/bin 没有 penbridge.apk ⇒ 书写震动无执行方"
fi

# 蓝牙两权限是 connectGatt 的硬前提（缺了 SecurityException 被吞 ⇒「广播发了、笔不震」零日志）
pm grant "$PEN_PKG" android.permission.BLUETOOTH_CONNECT </dev/null >/dev/null 2>&1
pm grant "$PEN_PKG" android.permission.BLUETOOTH_SCAN </dev/null >/dev/null 2>&1

##########################################################################################
# ⓒ2 PenAutoPair：吸附即配对的执行者（普通 app）
#
# 与 PenBridge 的差别只有一点：**没有镜像层**。/my_preload 已满（17M/17M），
# 所以本件只能从 /data 侧交付，清盘后必然消失 ⇒ 每次开机都要核对并重装。
# 这也正是本脚本存在的意义（oneshot + boot_completed 之后）。
#
# 安装通道同上（AGENTS §四 纪律 42）：`pm install -r -d -i com.heytap.market`，
# 源件先转搬 /data/local/tmp（/odm 是 vendor_file，system_server 打不开）。
##########################################################################################
AUTOPAIR_PKG=${AUTOPAIR_PKG:-com.futureharmony.penautopair}
if pm path "$AUTOPAIR_PKG" </dev/null >/dev/null 2>&1; then
    obs "PenAutoPair 在位：$(pm path "$AUTOPAIR_PKG" </dev/null 2>/dev/null | head -n1)"
elif [ -f "$PKG_DIR/penautopair.apk" ]; then
    _ap_st=/data/local/tmp/c17fix_penautopair.apk
    rm -f "$_ap_st" 2>/dev/null
    if cp "$PKG_DIR/penautopair.apk" "$_ap_st" 2>/dev/null; then
        chmod 644 "$_ap_st" 2>/dev/null
        _ap_out=$(pm install -r -d -i "${INSTALLER:-com.heytap.market}" "$_ap_st" </dev/null 2>&1)
    else
        _ap_out="cp 到 $_ap_st 失败"
    fi
    case "$_ap_out" in
        *Success*) obs "已装 ${AUTOPAIR_PKG}" ;;
        *) obs "WARN: PenAutoPair 安装失败 ⇒ 首次配对仍需手动 out=$(printf '%s' "$_ap_out" | tr '\n' ' ' | cut -c1-200)" ;;
    esac
    rm -f "$_ap_st" 2>/dev/null
else
    obs "WARN: ${AUTOPAIR_PKG} 未安装且 /odm/bin 没有 penautopair.apk ⇒ 首次配对仍需手动"
fi

# 扫（BLUETOOTH_SCAN）+ 配（BLUETOOTH_CONNECT）都是运行时权限，且不授就会被吞成零日志：
# 少了 SCAN ⇒ 扫描回调一条不回来；少了 CONNECT ⇒ createBond 抛 SecurityException。
pm grant "$AUTOPAIR_PKG" android.permission.BLUETOOTH_CONNECT </dev/null >/dev/null 2>&1
pm grant "$AUTOPAIR_PKG" android.permission.BLUETOOTH_SCAN </dev/null >/dev/null 2>&1

# ★ pm unstop（2026-10-29 判负修复）：本 app 没有 launcher，pm install 完永远停在
#   stopped 态；stopped 包**不接收广播** ⇒ hall 守护的触发广播被静默丢弃（「已请求
#   自动配对」打在日志里、配对框永远不弹）。pen_hall.sh 侧已加 -f 0x20
#   （FLAG_INCLUDE_STOPPED_PACKAGES），这里是第二道：unstop 之后连普通广播都收得到
#   （同族先例 = penpot 模块 unstop_bridge 对 hook APK）。
pm unstop --user 0 "$AUTOPAIR_PKG" </dev/null >/dev/null 2>&1

##########################################################################################
# ⓓ 震动通道选路：必须关掉 OEM 转发（那个接收方只存在于兄弟项目的 LSPosed hook 里）
##########################################################################################
_forward_key=${HAPTIC_FORWARD_KEY:-lenovo_pen_oem_haptic_forward}
if ! pm path "$PEN_PKG" </dev/null >/dev/null 2>&1; then
    obs "WARN: ${PEN_PKG} 未安装 ⇒ 不碰 ${_forward_key}（没有执行方）"
else
    _prev=$(settings get global "$_forward_key" </dev/null 2>/dev/null | tr -d ' \r')
    case "$_prev" in
        0 | 1) ;;
        null | '') _prev="" ;;
        *) _prev="<不可读>" ;;
    esac
    if [ "$_prev" = "0" ]; then
        obs "震动通道 = 直连 GATT（${_forward_key}=0，已是目标值）"
    else
        settings put global "$_forward_key" 0 </dev/null >/dev/null 2>&1
        _forward=$(settings get global "$_forward_key" </dev/null 2>/dev/null | tr -d ' \r')
        if [ "$_forward" = "0" ]; then
            obs "震动通道 = 直连 GATT（${_forward_key} 原值 ${_prev:-<未设置>} → 0，回读一致）"
        else
            obs "WARN: ${_forward_key}=${_forward:-<空>}（期望 0，原值 ${_prev:-<未设置>}）"
        fi
    fi
fi

##########################################################################################
# ⓔ 预热 PenPot 进程（op=stop 无连接时是空操作，只为把 app 拉起来，别让冷启动落在第一笔）
##########################################################################################
haptic_send stop

##########################################################################################
# ⓕ 自检：PenAutoPair 的三个前提（在位 / SCAN 已授 / CONNECT 已授）
#
# 三者任一缺失都是**静默失败**：吸附照样发生、日志照样「已请求自动配对」，
# 但扫描回调一条不回来、配对框永不出现。没有这一条就只能靠用户报「怎么没弹」。
##########################################################################################
if pm path "$AUTOPAIR_PKG" </dev/null >/dev/null 2>&1; then
    _ap_dump=$(dumpsys package "$AUTOPAIR_PKG" </dev/null 2>/dev/null)
    _ap_scan=0
    _ap_conn=0
    case "$_ap_dump" in
        *"BLUETOOTH_SCAN: granted=true"*) _ap_scan=1 ;;
    esac
    case "$_ap_dump" in
        *"BLUETOOTH_CONNECT: granted=true"*) _ap_conn=1 ;;
    esac
    if [ "$_ap_scan" = "1" ] && [ "$_ap_conn" = "1" ]; then
        obs "自检 PenAutoPair：在位且两权限已授（吸附即弹配对框）"
    else
        obs "WARN: 自检 PenAutoPair：scan=${_ap_scan} connect=${_ap_conn}（期望 1/1）⇒ 吸附不会弹配对框"
    fi
else
    obs "WARN: 自检 PenAutoPair：未安装 ⇒ 首次配对只能手动"
fi

obs "odm c17fix_pen.sh 完成（三个守护由 init 各自托管：c17fix_pen_{hall,state,haptic}）"
exit 0
