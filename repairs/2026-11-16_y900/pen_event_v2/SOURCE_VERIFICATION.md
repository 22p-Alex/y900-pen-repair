# 源码与现网产物一致性核对（主代理实测）

源码包：`/Users/22p/Desktop/pen-fix-src-20261116.zip`（168 项，GBK 文件名已修正）
落地：`inbox/pen-fix-src-20261116/Pad/`

## 工具链

源码 `Pad/tools/prepare_android_build.py` 明确锁定 `platforms;android-35` 与 `build-tools;35.0.0`。已按官方 URL 下载并校验 SHA1：

- `toolchain/android-35.jar` ← platform-35_r02.zip，sha1 `0bb560a90a7a2cbd0dd8348224d518b638fe7949`
- `toolchain/d8-35.jar`、`apksigner-35.jar`、`aapt2`、`zipalign` ← build-tools_r35_macosx.zip，sha1 `93ab8ce91230e067b5add4bfa79919c52b27f072`
- Xposed API 82 复用本地 `repairs/2026-11-13_y900/build_tools/reference/api-82.jar`

旧 d8 30.0.3 处理 android-35 会 NPE，必须用 35。

## 核对结果

用源码原样重建（javac + d8，排除 SdkMapping）：

| 对象 | 大小 | sha256 前缀 |
| --- | --- | --- |
| 本次重建 classes.dex | 89780 | `4a0a0c4668dafe27` |
| 旧包 adapter.apk 内 classes.dex | 89780 | `4a0a0c4668dafe27` |
| 现网 adapter.apk 内 classes.dex | 104252 | `79a1f9388679d9ea` |

1. **重建结果与旧包字节完全一致** —— 构建可复现，源码忠实。
2. **`NativeBridge` 全部 52 个方法**（指令数、源码行号区间、字符串常量）在重建产物与现网产物之间**逐项相同**。适配层桥接部分源码即现网版本。
3. 现网 APK 另有源码中不存在的类：`DeviceInfoPolicy`、`DouyinNavigation`、`VideoNavigationPolicy`。**整包重建会丢这些功能，禁止整包重建。**
4. 现网 DEX 中**没有任何其他类引用 `NativeBridge`**（method/field/type 引用均为 0）。

## 由此确定的部署方式

只替换桥接类，其余字节保持不变：新类改名（如 `NativeBridgeV2`）编译进 `classes2.dex`，`assets/xposed_init` 中把 `local.penfix.compat.NativeBridge` 换成新名，其余条目与 `classes.dex` 原样保留。旧类仍在包内但不再被加载。

## 控制器源码落后

`pen-controller/src/penfix/ControllerDaemon.java` 内写 `START version=1.0.5`，源码目录只有 7 个 core 类；现网 dex 有 137 个类，含 `HidHostMonitor`、`OrderedDockPublisher`、`FactoryChargeState`、`FactoryCommonLifecycle` 等源码中不存在的类。**第二、三层不能在现有控制器源码上做**，需要现网 1.0.14 对应的控制器源码。

## 签名

源码 `build.py` 用 `pen-app-compat.jks`（alias `compat`，口令 `penfix-local`），该密钥文件不在包内。缺密钥则重签后签名变更，首次部署必须卸载重装。已向用户索取该 .jks。
