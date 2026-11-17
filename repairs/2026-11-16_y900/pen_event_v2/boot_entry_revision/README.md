# CoreService 开机入口局部补丁

该目录只补 launcher 的正常 Android Service 启动入口。第一层 NativeBridge 返工及设备吸附/TX0/关闭验收已经通过，但冷启动时没有 com.oplus.ipemanager:ble，因此需要这次独立入口修改。方案来自主代理本次明确指令与实机 `am start-service` 成功记录；本代理没有执行设备、adb、git、APK 构建或控制器修改。

按用户指定，继续使用已核实的 ccs-ag/gpt-6.1-sol。已读 `/Users/22p/.codex/skills/cc-switch-subagent-routing/SKILL.md`；用户当次指定优先于默认分级，不新建或改派子代理。

## 输入和产物

唯一基准：`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/nativebridge_revision/out/service-v2.sh`。

- 基准 SHA-256：`53296adaeb1b725a9ef7265bf99db1b6ad56b0016cf1010a098d2e251fa3c455`。
- 目标：`/Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_revision/out/service-boot-entry.sh`。
- 目标 SHA-256：`6527f1bb83076b1c778ab50a099d2e2d4804d246561e0d7c54716fed0e12db56`。

`build_patch.py` 先校验基准内容与相邻 manifest.env 的 NEW_SERVICE_SHA256，拒绝不符输入或重复入口。只有一个明确插入区段，位于 Vector enable/scope 和完整 enable flag 循环之后、child/recovery 初始化及 Controller 启动循环之前。以字节拼接完成，原脚本的换行、内容和顺序完全保留。精确 diff 是 `evidence/service.diff`；插入偏移、长度和哈希在 build_manifest.json。生成 `out/manifest.env` 仅含 BASE_SERVICE_SHA256 与 NEW_SERVICE_SHA256，供主代理独立局部更新/回滚读取，无秘密。

## 新区段行为

执行一次：

```sh
/system/bin/am start-service --user 0 -n com.oplus.ipemanager/.btadsorb.CoreService 9>&- </dev/null 2>&1
```

直接请求 Android 正常启动用户0的 CoreService，不用猜测 PID 或进程名来跳过。服务已经存在时走正常 Service 请求，不执行 kill、清应用或重新制造 onCreate。命令成功表示 Android 接受此启动请求，`BOOT_ENTRY started` 不等同于桥接 READY；实机仍需核对当前 PID/starttime 与 structured state。

BLOCK 使用 raw bytes literal，使生成脚本三个 printf 格式都明确只有一个反斜杠的 `\n`。命令输出先保存在变量再完整写入既有 launcher.log，fd9 仅在命令子进程关闭，launcher 原有 flock 和父 fd9 保留。stdin 为 /dev/null，不把 launcher 标准输入传给 Android 命令。没有后台启动、额外 ticker/daemon/retry/timeout，也没有打开蓝牙或新增 GATT 客户端。

非零返回码记录 `BOOT_ENTRY failure ... rc=N`；若命令包装器返回0却打印 `Error:` 或 `Exception`，也记录 failure，并保留原始错误输出。正常成功记录 `BOOT_ENTRY started ... rc=0`。失败后仍继续原 Controller 生命周期，保留原恢复设施，追加区段不重试。

继承基准已有 sun/SDK37/hall/模块前置检查及 APK 哈希检查，不新增或替代 ROM 指纹判断。整个入口在原 Controller 的 while 循环外，因此每次 launcher 生命周期只有一次调用；Controller 自身的重启循环不会重复调用它。

## 验证范围与结果

运行（写入只在本目录）：

```bash
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_revision/build_patch.py
python3 /Users/22p/Documents/ChatGPT/Andriod-pen/repairs/2026-11-16_y900/pen_event_v2/boot_entry_revision/verify_patch.py
```

验证器不执行完整 launcher。只抽取新插入区段，将 `/system/bin/am` 的可执行路径换成本地 mock，其余参数、重定向和判断保持原样。

- 结构验证：一个插入区段；删除它后逐字节等于基准；位置正确；现有 flock、父 fd9 与全部 Controller payload 不变；一次调用；无 hash() 或 $(hash ...) 别名冲突；不压制错误。
- `/bin/bash -n`、`/bin/dash -n`、`/bin/ksh -n` 全脚本通过。
- 三种本地 shell 的12个模拟场景通过：正常成功；非零返回码17且 stdout/stderr 保留；打印 Android Error 但退出0；打印 SecurityException 但退出0。模拟实际检查子进程 fd9=EBADF、stdin 指向 /dev/null 并为EOF，父 fd9前后可写，每次调用一次，失败后到达 Controller 后续路径。所有12场景精确断言实际 stdout 行数与完整 BOOT_ENTRY started/failure 独立行，禁止字面量反斜杠n；并验证 manifest 在三种 shell 中可读取且值匹配基准/目标哈希。
- 模拟 shell 显式设置 `alias hash='alias -t'`，新区段没有同名函数或调用，因此不触发此前 Android mksh hash alias 问题。
- 连续两次构建的目标脚本、out/manifest.env、build_manifest、SHA256SUMS 与精确 diff 哈希全部一致。

本机没有 mksh，也没有 KSU BusyBox ash；实际 `/bin/ksh` 是 AJM ksh93，不把它称为 mksh。基准会按原实现 reexec KSU BusyBox sh，该逻辑不变。新增区段只使用 POSIX shell 结构、显式 /system/bin/am 和普通重定向，避免已知 mksh alias 冲突，但本机语法/mock检查不能替代 Android mksh/BusyBox 真运行。实机入口成功/失败、SELinux、boot时序及 READY 由主代理审计和部署验证，本代理不接触设备。

证据：`evidence/verification.json`、`verification-output.txt`、`reproducibility.json`、`reproducibility-output.txt`。`.checks/` 与 `__pycache__/` 只是本地模拟缓存，排除提交。无 NativeBridge 类变更，无 APK 重建；当前 APK 的 service 期望哈希以基准原字节保留。

## 提交、部署与两级回滚

由主代理精选提交源码与配置，不由本代理操作 git。建议本次提交 `build_patch.py`、`verify_patch.py`、`README.md`；插入配置有唯一来源 BLOCK 常量。`out/`、`.checks/`、`__pycache__/` 排除产物/缓存提交；验证证据按主代理审计需要选择。不要提交密钥，不复制旧部署模板。

主代理在源码配置提交后只替换模块 service.sh，校验完整目标哈希及权限/context。原 APK、controller.dex 与回滚设施保持现状。本目录没有设备部署脚本。

两个回滚阶段由主代理保留：第一阶段 pre-revision 原包/数据/Vector范围备份用于整个第一层回滚；第二阶段这次入口部署前的局部 service.sh（本次基准哈希53296ada...）用于仅撤销开机入口。局部回滚只恢复旧 script，不卸载已通过验收的桥接 APK。
