# FoxOS v2（Fox_os）

本仓库是个人维护的 **FoxOS v2**，复刻自 [jiaxinchen-max/termux-app](https://github.com/jiaxinchen-max/termux-app)，基于 Termux 定制，**不是 Termux 官方仓库**。在 Termux 的基础上集成了 Android Linux 终端与桌面、X11、Wine、PRoot Linux 桌面、文件浏览、IDE 和 AI 面板等，当前发布版本为 **0.118-Foxos**。

> 私有 A4K / FoxOS 扩展模块（`com.a4k.integrated.*`，任务管理器、AI 工具链、界面背景等）没有放在公开源码里。要使用完整功能请安装下方发布的 APK，并导入最新 Release 中的数据包；只用公开分支重新编译会丢失这些模块。

## 最新版本

| 文件 | 说明 |
| --- | --- |
| [终端.apk](终端.apk) | 0.118-Foxos，versionCode 118257，54,534,630 字节<br>SHA-256 `283fbd04d31aea4274488bddc069d7a485bf8946a903e18b61faf55e19d78c84` |
| [修改说明.md](修改说明.md) | 版本说明、安装方法、权限、离线使用及逐项改动 |
| [更新记录与源码.md](更新记录与源码.md) | 2026-12-28 至 2026-12-29 更新记录与源码对照 |
| [源码.zip](源码.zip) | 相对原始 APK 的修改/新增 smali、diff 和打包脚本（不是完整反编译源码） |
| [数据包说明.md](数据包说明.md) | 数据包列表、SHA-256、安装步骤与更新说明 |

安装：直接覆盖安装即可（版本号 118257）。如果系统不允许覆盖，请先备份 `/data/data/com.termux` 下的数据（至少 `home`、`usr`），卸载重装会清空数据。

本版替换了有问题的 `0.118-Foxos_v2`：APK 版本名恢复为 `0.118-Foxos`，versionCode 保持 118257，并取消 APK 体积压缩；此前的功能修复全部保留。

## 数据包（FoxOS 完整环境）

FoxOS 不只是一个终端 APK。完整的 FoxOS 由 `终端.apk` 加上三个数据包组成：Termux 基础备份、Kali 容器和 glibc 核心组件。数据包约 2.16 GiB，超过 Git 单文件限制，因此放在 [FoxOS Kali 数据包 Release](https://github.com/Foxos-v2/Fox_os/releases/tag/v3) 中：

| 文件 | 说明 |
| --- | --- |
| `termux.tar.xz` | Termux 完整备份 |
| `kali.tar.xz` | Kali / proot-distro 容器 |
| `glibc.tar.xz` | glibc 核心组件 |
| `fox.sh` | 一键安装脚本 |

把三个压缩包和 `fox.sh` 放到 `/sdcard/`，然后在 FoxOS 终端运行 `bash /sdcard/fox.sh`。完整 SHA-256、安装步骤和注意事项见 [数据包说明.md](数据包说明.md)。

旧版 v2 的 Debian 数据包仍保留在 [v2 Release](https://github.com/Foxos-v2/Fox_os/releases/tag/v2)。

## Box64 / Box86（glibc）

来自 [box86-box64](https://github.com/Foxos-v2/box86-box64) 的最新 glibc 构建：

| 文件 | 说明 |
| --- | --- |
| [box64](box64) | Box64 0.4.5，AArch64 glibc，已启用 Dynarec + Box32 |
| [box86](box86) | Box86 0.3.9，armhf glibc，已启用 Dynarec |
| [SHA256SUMS](SHA256SUMS) | 两个二进制的校验和 |
| [BUILD-INFO.md](BUILD-INFO.md) | 构建环境、编译标志与校验信息 |

Box64 采用官方 Android glibc 目标（`WINLATOR_GLIBC=1`）；在 FoxOS 中由启动脚本自动把解释器和 rpath 指向 `$PREFIX/glibc/lib`。Box86 需要 32 位 ARM 的 glibc 运行环境；只有 aarch64 glibc 时请使用 Box64 的 Box32。

## 2026-12-31 数据包更新

- 采用 Kali 容器，替换原 Debian 容器。
- 支持全特效。
- glibc 数据包新增 wrapper 驱动（Bionic）。
- 修复 Vortek 运行。
- 修复旧数据包的部分问题。
- Termux 环境全新打包。
- 修复 Mesa 加速问题。
- 数据包与 `fox.sh` 已更新；APK 仍为 0.118-Foxos。

## APK 0.118-Foxos 版本重点

- 任务管理器缩放统一到 AI 面板的 `DialogDrag`，标题栏加减按钮读取窗口实际尺寸。
- 自定义按钮长按菜单改为居中可滚动列表；图标选择请求码与终端背景选择隔离（104 → 19104）。
- Termux API 组件下载/重试 60 秒超时，失败显示“重试 / 继续使用终端”双按钮。
- X11 附加键盘修复：纯 Overlay、不顶起 X11 视口、透明度只作用于黑色背景板、焦点不再被抢、画中画逻辑修正。
- AI 窗口和任务管理器在窄宽度下保留关闭按钮；AI 历史会话支持后台运行进度与重新挂载。
- AI 面板“＋”旁齿轮：模型与推理等级选择、智能体团队协作开关；修复登录状态、模型刷新、推理等级和面板闪退问题。
- 历史页“余额充值”在未登录付费模型下禁用。
- 悬浮球恢复原版实现；AI 仍是 Termux 内的非全屏 Dialog。
- 按反馈修正版本：恢复 `0.118-Foxos` 版本名，versionCode 保持 118257；取消体积压缩，APK 为 54.53 MB，功能改动全部保留。

更详细的说明见 [修改说明.md](修改说明.md)。

## 源码与分支

- 当前公开源码的开发分支是 `master-x11-submodule-tmp`；模块结构、构建方式和测试要求以该分支的 README 为准。
- `main` 分支保存发布 APK、修改说明和源码差异包。本次补丁涉及 `classes2/7/8/21`，`classes19` 未改动。
- 完整反编译源码（classes2/7/8/19/21）体积较大，没有放入 `源码.zip`。
- 公开仓库不包含私有 A4K / FoxOS 模块源码；这些模块只存在于发布 APK 所基于的私有构建中。

## 许可

Termux 原始代码及相关库仍遵循 [LICENSE.md](LICENSE.md) 中的 GPLv3 及相关例外条款；本仓库是在其基础上的修改版。
