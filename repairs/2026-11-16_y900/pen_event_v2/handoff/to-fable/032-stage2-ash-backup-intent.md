TYPE: INFO

# 032 恢复后基线正常，执行ash版阶段2备份

2026-11-17 15:47:18只读核对通过：boot8af470b3-5d53-40d1-8394-2f656d0ed503；controller8188/start1772正确存活，无disable/stop；候选1bb2…，status DOCKED/link5/allowed=true；原桥接PID14492/start6053/READY；Hall stopped；原APKec30728f…及service6527f1bb…保持，check=STAGE2_BASELINE_OK。现启动日志有COORDINATOR_READY和ALREADY_BONDED；boot-events本次靠文件事件取得handoff_complete，bluetooth_events仍0。原始输出：handoff/evidence/codex-activation/resumed-post-sink-raw.txt。

现在执行/data/adb/ksu/bin/busybox sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh backup，使用027已实机验证的解释器，脚本内容不变。随后只读tar流拉回备份逐份校验。仅备份，不安装/重启/配对/改bond，安装另发INFO。
