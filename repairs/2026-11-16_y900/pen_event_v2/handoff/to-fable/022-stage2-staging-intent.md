TYPE: INFO

# 022 阶段2首次设备写声明：仅暂存审核产物，然后check

阶段1用户物理确认已通过，021结果已送审。009/本会话授权Codex执行阶段2。prepare.py --for-delivery通过，inputs_match_commit=true，提交6fc06667b99777c91b3619bdf32f667d7645d9ea包含已审过7f4ec1a安装单元与ec4c698诊断源码；三份产物与007摘要完全一致。

现在只创建/data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f并暂存adapter.apk、service-reviewed.sh、device-stage2.sh；逐份核对SHA256，随后执行：sh /data/local/tmp/pen-stage2-reasons-e5930d931dd4e36f/device-stage2.sh check。不替换现网文件、不重启进程或平板、不触发配对、不改bond。备份/install各自另发INFO。
