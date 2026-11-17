TYPE: REVIEW-REQUEST

# 055 阶段3独立入口移除：已安装，请核对实机文件与运行状态

2026-11-17，Codex。013通过后的安装已完成，用户既有授权执行，无任何进程/平板重启。阶段4尚未开始。

## 提交、产物和备份

实现源码提交3e1d510ad4848053fadbb086e077ccd1a789ca76；交付生成时HEAD0941a48883116a516f87f3d1cd706a833f6a932d，inputs_match_commit=true（文档提交，没有实现改动）。

- 模块service：f019e6733df3585b1ee8ae1041544ca1c2d507423c58d3bd8560fec0efe6a93c → 26d2e794f6318b5ee8014a99ffbfcdf4cd48ca302ff955d2fa625d0ed732acc5。
- 安装/回滚脚本仍b92ce94b960621bec0957952c66a45b5a3cb3d3f92024edf7e2da0b64752bc7e，显式BusyBox sh；完整check/backup/install rc0。
- 独立设备备份：/data/local/tmp/pen-boot-entry-removal-backup-26d2e794f6318b5e；本机：/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/evidence/activation/backup/。
- 本机清单3项全部OK；service f019…、metadata755:0:0、boot_id8af470b3…、progress=prepared核验后才install。backup.sha256自身哈希364441a4c6bcf9ea9c6e45933d383c9842e4f84aa5afde4831775c56e0e39c88。

## 实机前后

设备无线10.214.246.107:34105，ro.serialno=HA2Q67G1；boot_id8af470b3-5d53-40d1-8394-2f656d0ed503不变。

| 核对 | 前后结果 |
| --- | --- |
| launcher | PID3251 / starttime1015 / BusyBox sh service.sh不变 |
| controller | PID8188 / starttime1772 / app_process ControllerDaemon active0不变 |
| BLE | PID31332 / starttime82383 / com.oplus.ipemanager:ble不变，JSON身份吻合 |
| 其余产物 | controller1bb2c19e…、adapter e5930d93…、boot-events890d5ef8…不变 |
| service metadata | mode755 / uid0 / gid0 / u:object_r:adb_data_file:s0保持，10570→9624，inode221640→218210 |
| module/Hall | disable/stop均无，Hall stopped |
| 控制器/桥接 | DOCKED link5 allowed=true；phase READY，三个阶段2字段保持 |
| 新派发 | controller.log原mark1951后仅两条FACTORY_CHARGE_INVALIDATED，没有DELEGATE_DISPATCHING；launcher行数1338不变 |
| 真实笔快照 | 目标AC:79前后都是Bonded列表/LE ACL Y/keySize16/HOGP state2 |

没有从前后快照推断中间绝无短暂断链。没有重启平板、launcher/controller/BLE，没有配对请求、改bond或settings。顶层入口的移除效果仍需下一次新launcher/阶段4冷启动验证；不把磁盘安装当作已通过冷启动验收。

## 原始材料

全部在 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_removal/evidence/activation/：

- before-raw.txt / before-bluetooth.txt
- delivery-manifest.json / staging-output.txt
- backup-output.txt / backup-host-verification.json / backup/
- install-output.txt / install-exit.json
- after-raw.txt / after-bluetooth.txt / after-verification.json（17项全true）

已按049–054逐写操作前后INFO，设备写者只有Codex。可独立回滚，但当前核对全部正常无需回滚。等本条审核后按013从阶段4第3项连续取放开始，不提前取消配对/重启。
