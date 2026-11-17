# 第一层返工独立验收

2026-11-17，生产源码 SHA-256 为 `43cfa8a3329c37e900748f4b1d2409fb903db764416566cd4dda7cd597e2e6bd`；对应安装 APK 为 `ec30728fcea4e5138c4cfd3195b0d6503e0c9e1e8e11b5a24152f829df94bd29`。本记录描述原生弹窗桥接第一层；控制器与固定 tick 尚未重构。

主代理独立执行 `run-revision-acceptance.sh nativebridge_revision`，14 项全部通过。覆盖满电/TX=0 显示、TX 后自动关闭/取笔关闭、同/不同 Service 的 manager 重新握手、跨真实 card revision 的注销/死亡、同 Binder 后续登记、旧 owner 登记和清理、四次 owner 切换的单套监听、TX 后息屏关闭。首版在这些检查中 13 项失败，失败原件保留在本地。

源码复核确认应用 Context 承担监听，真实 CoreService 承担 manager 字段读取；owner/epoch 与 card revision 的职责分开；清理以登记 token 身份为准。厂商逆向元数据证明 k0→g→Object 全链无 Binder 接口，故去除无效的 manager death watch；CoreService 的 onCreate/onDestroy 均声明为 public final 无参 void，使用实际生命周期 hook。callback Binder 的死亡只清理相应资源，不代表整个 manager 死亡。

独立包审计通过：SDK37 签名和 ZIP 对齐有效；仅增加 classes2.dex、替换 xposed_init 一行，所有其他解压条目逐字节一致。已核对生成时间：原补充测试和返工补充测试均晚于当前源码，未使用首版旧输出。Sol 的性质套件 45 用例/1424 断言、原补测 17 项/50 检查、返工补测 15 项/49 检查均通过；两次构建七个产物哈希一致。

设备备份与部署由 `device-revision.sh` 分步执行。先备份旧 APK、旧 service、CE/DE、作用域并拉回本地核验，再安装。Android mksh 的 hash alias 与 SELinux 对 adb_data_file 的限制均在设备阶段发现；最终使用无别名冲突的 file_sha256 函数，并沿用现网 service 的 /data/local/tmp+restorecon 安装方式。安装已成功，旧 UID 10345 对应的新 UID 为 10354；数据内容、普通组/缓存组、四项 scope 及其他模块状态已独立核对。原 controller.dex 哈希保持基线。

安装开始后用户补充了 Git 提交规则。已启动的安装完成并核对检查点后，后续重启和交付等待本版源码、配置与脚本提交；密钥、APK/JAR、运行缓存、设备备份和原始日志均不进入提交。

离线通过仅允许进入实机验收，不能代替真实渲染、连接、振动和取笔/吸附确认。5 秒请求 TTL 仍是暂定参数；不续租和默认/配置来源已经验证，其设备延迟适用性尚未验证。第二层事件通道和第三层去掉固定 tick 尚未实施，不能据此宣称功耗改善。

Git 并发记录：本工作区另一任务在主代理审查暂存 diff 期间创建了 f526715（color profile 提交），其中同时纳入本次已暂存的109个笔桥接源码/测试文件。没有重写或重置该提交。主代理后续用独立 index 和精确路径提交本验收报告、可回滚部署脚本与 CRLF 基线属性；交付时核对提交树中的生产源码与已装 APK 源码哈希对应。

实机热启动验收通过：用户确认连接、弹窗、振动、自动关闭均正常。TX=0的4次真实吸附显示成功，两次取笔提前关闭1395/754ms，两次保持吸附自动关闭4511/4518ms；最近请求耗时19ms。当前boot/PID/starttime三项匹配READY，首刷request=null。冷启动原生BLE服务未运行，主代理一次正常start-service后恢复，故开机链路尚不算通过；正在补一次性启动入口，旧恢复观察设施暂保留。
