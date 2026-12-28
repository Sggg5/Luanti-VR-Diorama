<div align="center">
    <img src="textures/base/pack/logo.png" width="22%">
    <h1>Luanti-VR-Diorama</h1>
    <p>把方块世界缩小成桌上的立体沙盘，坐在世界外面看它、伸手操作它。</p>
    <a href="https://www.gnu.org/licenses/old-licenses/lgpl-2.1.en.html"><img src="https://img.shields.io/badge/license-LGPLv2.1%2B-blue.svg" alt="License"></a>
</div>
<br>

**Luanti-VR-Diorama** 是 [SgtBilko76/Luanti-VR](https://github.com/SgtBilko76/Luanti-VR)（`quest-vr` 分支）的衍生版本：在 OpenXR 头显（PICO / Meta Quest）里把 Luanti / 我的世界式世界渲染成第三人称「沙盘模型」，像站在桌子前俯看自己控制的小人。已在 **PICO Space Pro（swan）** 实机验证，配套游戏为 Mineclonia。

> A third-person tabletop "diorama" fork of Luanti-VR for OpenXR headsets. Look at the voxel world like a miniature model on a table, point at it with the controller ray, and play the character inside it. Tested on PICO Space Pro with Mineclonia.

## 特性

- **沙盘相机**：镜头固定在角色后上方约 1.05 m、俯角 32°，角色始终在视野中央；头显只用来环视沙盘，角色朝向不跟着头转，用右摇杆左右转身。
- **固定悬浮 HUD**：血量 / 饥饿 / 快捷栏固定在沙盘模型上方（`vr_sandbox_hud_mode=top`），不随头显移动。
- **指针射线**：沙盘视角下，任何手持物品都会从角色头部沿右手控制器方向出一条蓝色射线；挖方块、放方块、交互、射箭都沿这条线生效——看到射线落在哪，操作就作用在哪。第一人称保持原版行为。
- **弓箭**：手持弓时箭矢沿右手控制器射线飞出（引擎提供 `core.get_vr_aim()`）；右扳机（LMB）也能蓄力拉弓、松手放箭，左扳机 / 右握把保持原版。
- **快捷栏切换**：右摇杆上下拨（带轻微震动反馈），不用放下手里的东西去点 HUD。
- **高分辨率渲染**：按头显 OpenXR 运行时推荐的每眼分辨率渲染，再按 `vr_resolution_scale` 超采样，仅受运行时上限约束（PICO Space Pro 上约 **3240×3000 / 眼**，MSAA 4）；菜单 / HUD 的 UI 纹理 3840×2400。
- **VR 内界面排版**：GUI 使用独立于物理屏幕 DPI 的密度（`getGuiDensity()`），设置页的标签、下拉框、按钮不再挤成一团；HUD 部件保持原来的缩放与位置。
- **强制第三人称**：VR 会话运行且 `vr_sandbox=true` 时由客户端强制第三人称相机，并锁定角色朝向为沙盘朝向，不再依赖服务端 mod 的时序。

## 配套 mod：`third_person_vr`

源码在本仓库 [`mods/third_person_vr/`](mods/third_person_vr/)，安装到游戏的 `mods/` 目录（例如 Mineclonia 的 `mods/third_person_vr/`）：

- `init.lua`：加入 / 重生时用相机控制 API 锁定第三人称，并每秒自检；加载 `bow_aim.lua`。
- `bow_aim.lua`：覆盖 `mcl_bows.player_shoot`，让箭沿 `core.get_vr_aim()` 的射线飞行（保留原版的蓄力、暴击、附魔、耐久、无限附魔与创造模式逻辑）；监听 `controls` 的 `LMB` 按住 / 松开，支持右扳机蓄力与放箭。

联机时只有自己开的世界 / 服务端会加载该 mod：加入公共服务器时是普通 VR 第一人称视角，引擎层的控制器指针射线仍然存在。

## 操作（沙盘模式）

| 输入 | 作用 |
|---|---|
| 左摇杆 | 移动 |
| 右摇杆 左右 | 转身（角色朝向 = 沙盘朝向） |
| 右摇杆 上下 | 切换快捷栏物品（带震动） |
| 右扳机（按住 / 松开） | 手持弓：蓄力 / 放箭；其他物品：挖 / 攻击 |
| 左扳机 / 右握把 | 放置 / 使用（原版行为，手持弓时也可拉弓） |
| A / B | 跳跃 / 潜行 |
| X / Y | 疾跑 / 打开背包 |
| 转头 | 环视沙盘（角色朝向不变） |

## 构建

环境：JDK 21、Android SDK、NDK 26.1、`msgfmt`（gettext，用于翻译）。OpenXR 由 `android/native/build.gradle` 中的 `-DENABLE_OPENXR=1` 开启。

```bash
cd android
./gradlew assembleRelease
# 产物：android/app/build/outputs/apk/release/app-arm64-v8a-release-unsigned.apk
```

## 安装到头显（以 PICO 为例，包名 `com.sggg5.luanti.diorama`）

```bash
# 1) 对齐、签名、安装（未签名产物不能直接安装）
zipalign -f -p 4 app-arm64-v8a-release-unsigned.apk app-aligned.apk
apksigner sign --ks my.keystore --out app-signed.apk app-aligned.apk
adb install -r app-signed.apk

# 2) 把 mod 推到设备的 Mineclonia 目录（假设 Mineclonia 已装在设备上）
adb push mods/third_person_vr /sdcard/Android/data/com.sggg5.luanti.diorama/files/Minetest/games/mineclonia/mods/

# 3) 启动并直接进入世界
adb shell am start -n com.sggg5.luanti.diorama/.MainActivity --esa args --go,--worldname,world1
```

## 配置（`minetest.conf`）

| 键 | 默认值 | 说明 |
|---|---|---|
| `vr_sandbox` | `true` | 开启沙盘（第三人称）视图 |
| `vr_sandbox_scale` | `6` | 世界 → 沙盘的缩放倍率 |
| `vr_sandbox_distance` | `1.05` | 相机离角色头部的距离（米） |
| `vr_sandbox_pitch` | `32` | 相机俯角（度） |
| `vr_sandbox_hud_mode` | `top` | HUD 位置：`top`（沙盘上方）/ `console` / `float` |
| `vr_sandbox_hud_top_width` | `1.3` | `top` 模式面板宽度（米） |
| `vr_sandbox_hud_top_distance` | `1.4` | `top` 模式下面板距眼睛的水平距离（米） |
| `vr_sandbox_hud_top_elev` | `7` | `top` 模式面板抬升角度（度） |
| `vr_resolution_scale` | `1.25` | 在运行时推荐分辨率上的超采样倍率（掉帧可降到 `1.0`） |
| `vr_max_eye_width` | `0` | 额外宽度上限，`0` = 只受运行时上限约束 |
| `vr_msaa` | `4` | 抗锯齿采样数（掉帧可降到 `2`） |
| `vr_ui_width` / `vr_ui_height` | `3840` / `2400` | 菜单与 HUD 的 UI 纹理尺寸 |

## 改动地图

| 文件 | 内容 |
|---|---|
| `src/client/vr/vr.h`, `vr.cpp` | 沙盘相机状态（`setSandbox` / `isSandbox` / `getSandboxYaw`）、`top` 固定 HUD、右摇杆切换快捷栏 + 震动、瞄准射线存储（`setSandboxAimRay` / `getSandboxAimRay`）、按运行时推荐值决定眼部交换链尺寸 |
| `src/client/vr/vr_pipeline.cpp` | 沙盘渲染步：以角色头部为锚点、按 `vr_sandbox_scale` 缩放世界，固定视角渲染 |
| `src/client/game.cpp` | 沙盘模式下锁定相机 yaw / pitch 与角色朝向；强制第三人称；沙盘下为任意手持物品发出指针射线并写入 `setSandboxAimRay` |
| `src/script/lua_api/l_env.cpp`, `l_env.h` | 新增 Lua API `core.get_vr_aim()` → `{origin, dir}` 或 `nil` |
| `src/client/renderingengine.cpp/.h`, `fontengine.cpp`, `hud.cpp`, `clientlauncher.cpp`, `gui/modalMenu.cpp`, `gui/guiFormSpecMenu.cpp`, `clientdynamicinfo.cpp` | `getGuiDensity()` / `getHudDensityFactor()`：VR 内 GUI 与物理 DPI 解耦，修复设置页字体重叠；HUD 缩放保持不变 |
| `src/defaultsettings.cpp` | 上述 `vr_*` 默认值 |
| `src/log_internal.h`, `irr/src/COpenGLCoreTexture.h` | 日志级别与纹理创建失败日志的小修复 |
| `mods/third_person_vr/` | 第三人称锁定 + 箭矢沿 VR 射线 + 右扳机拉弓 |

## 已知取舍

- 沙盘镜头是**固定距离**的，不做动态拉近：走到树下或钻进矿洞时，前景偶尔会被树叶 / 方块挡一下（自动拉近会让视角忽大忽小，体验更差，已移除）。
- 方块贴图本身是 16 px 像素画风格，近看仍有颗粒感；高分辨率渲染改善的是边缘、文字与远景清晰度。
- 启动较慢时首次进入世界可能短暂停留在第一人称，随后会被引擎强制切回沙盘。

## PICO VibeLab 提交资料

<img src="vibelab/app-icon-1024.png" width="96" align="right" alt="Luanti-VR-Diorama 应用图标">

- 提交要求摘要、发布表单草稿、素材规格与源码合规自查见 [`vibelab/README.md`](vibelab/README.md)。
- 应用图标：`vibelab/app-icon-1024.png`（1024×1024 PNG），已同步到 `android/app/src/main/res/mipmap-*/ic_launcher.png` 与 `fastlane/metadata/android/en-US/images/icon.png`。
- 当前仓库是 OpenXR Android 原生工程，VibeLab 技术栈应选「其他」（云端打包器只打包 Android Spatial / Unity，不构建本项目）；建议用 GitHub Releases 提供签名 APK。

## 致谢与许可

- 上游：[SgtBilko76/Luanti-VR](https://github.com/SgtBilko76/Luanti-VR)（`quest-vr` 分支），介绍页 [portroyale.online/luanti.html](https://portroyale.online/luanti.html)
- 再上游：[Luanti](https://github.com/luanti-org/luanti)（原 Minetest），LGPL-2.1-or-later，详见 `LICENSE.txt` 与 `COPYING.LESSER`
- 本仓库的修改部分同样以 LGPL-2.1-or-later 发布

---

Luanti is a free open-source voxel game engine with easy modding and game creation.

Copyright (C) 2010-2026 Perttu Ahola <celeron55@gmail.com>
and contributors (see source file comments and the version control log)

Table of Contents
------------------

1. [Further Documentation](#further-documentation)
2. [Default Controls](#default-controls)
3. [Paths](#paths)
4. [Configuration File](#configuration-file)
5. [Command-line Options](#command-line-options)
6. [Compiling](#compiling)
7. [Docker](#docker)
8. [Version Scheme](#version-scheme)


Further documentation
----------------------
- Website: https://www.luanti.org/
- Luanti Documentation: https://docs.luanti.org/
- Forum: https://forum.luanti.org/
- GitHub: https://github.com/luanti-org/luanti/
- [Developer documentation](doc/developing/)
- [doc/](doc/) directory of source distribution

Default controls
----------------
All controls are re-bindable using settings.
Some can be changed in the key config dialog in the settings tab.

| Button                        | Action                                                         |
|-------------------------------|----------------------------------------------------------------|
| Move mouse                    | Look around                                                    |
| W, A, S, D                    | Move                                                           |
| Space                         | Jump/move up                                                   |
| Shift                         | Sneak/move down                                                |
| Q                             | Drop itemstack                                                 |
| Shift + Q                     | Drop single item                                               |
| Left mouse button             | Dig/punch/use                                                  |
| Right mouse button            | Place/use                                                      |
| Shift + right mouse button    | Build (without using)                                          |
| I                             | Inventory menu                                                 |
| Mouse wheel                   | Select item                                                    |
| 0-9                           | Select item                                                    |
| Z                             | Zoom (needs zoom privilege)                                    |
| T                             | Chat                                                           |
| /                             | Command                                                        |
| Esc                           | Pause menu/abort/exit (pauses only singleplayer game)          |
| +                             | Increase view range                                            |
| -                             | Decrease view range                                            |
| K                             | Enable/disable fly mode (needs fly privilege)                  |
| J                             | Enable/disable fast mode (needs fast privilege)                |
| H                             | Enable/disable noclip mode (needs noclip privilege)            |
| E                             | Aux1 (Move fast in fast mode. Games may add special features)  |
| C                             | Cycle through camera modes                                     |
| V                             | Cycle through minimap modes                                    |
| Shift + V                     | Change minimap orientation                                     |
| F1                            | Hide/show HUD                                                  |
| F2                            | Hide/show chat                                                 |
| F3                            | Disable/enable fog                                             |
| F4                            | Disable/enable camera update (Mapblocks are not updated anymore when disabled, disabled in release builds)  |
| F5                            | Cycle through debug information screens                        |
| F6                            | Cycle through profiler info screens                            |
| F10                           | Show/hide console                                              |
| F12                           | Take screenshot                                                |

Paths
-----
Locations:

* `bin`   - Compiled binaries
* `share` - Distributed read-only data
* `user`  - User-created modifiable data

Where each location is on each platform:

* Windows .zip / RUN_IN_PLACE source:
    * `bin`   = `bin`
    * `share` = `.`
    * `user`  = `.`
* Windows installed:
    * `bin`   = `C:\Program Files\Minetest\bin (Depends on the install location)`
    * `share` = `C:\Program Files\Minetest (Depends on the install location)`
    * `user`  = `%APPDATA%\Minetest` or `%MINETEST_USER_PATH%`
* Linux installed:
    * `bin`   = `/usr/bin`
    * `share` = `/usr/share/minetest`
    * `user`  = `~/.minetest` or `$MINETEST_USER_PATH`
* macOS:
    * `bin`   = `Contents/MacOS`
    * `share` = `Contents/Resources`
    * `user`  = `Contents/User` or `~/Library/Application Support/minetest` or `$MINETEST_USER_PATH`

Worlds can be found as separate folders in: `user/worlds/`

Configuration file
------------------
- Default location:
    `user/minetest.conf`
- This file is created by closing Luanti for the first time.
- A specific file can be specified on the command line:
    `--config <path-to-file>`
- A run-in-place build will look for the configuration file in
    `location_of_exe/../minetest.conf` and also `location_of_exe/../../minetest.conf`

Command-line options
--------------------
- Use `--help`

Compiling
---------

- [Compiling - common information](doc/compiling/README.md)
- [Compiling on GNU/Linux](doc/compiling/linux.md)
- [Compiling on Windows](doc/compiling/windows.md)
- [Compiling on MacOS](doc/compiling/macos.md)

Docker
------

- [Developing minetestserver with Docker](doc/developing/docker.md)
- [Running a server with Docker](doc/docker_server.md)

Version scheme
--------------
We use `major.minor.patch` since 5.0.0-dev. Prior to that we used `0.major.minor`.

- Major is incremented when the release contains breaking changes, all other
numbers are set to 0.
- Minor is incremented when the release contains new non-breaking features,
patch is set to 0.
- Patch is incremented when the release only contains bugfixes and very
minor/trivial features considered necessary.

Since 5.0.0-dev and 0.4.17-dev, the dev notation refers to the next release,
i.e.: 5.0.0-dev is the development version leading to 5.0.0.
Prior to that we used `previous_version-dev`.
