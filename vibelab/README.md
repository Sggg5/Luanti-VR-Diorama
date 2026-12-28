# PICO VibeLab 提交资料与合规自查

本目录按 PICO 官方文档为 **Luanti-VR-Diorama** 准备的提交物料与自查清单：

- [Android Spatial 与 Unity 应用的提交要求（中国大陆）](https://developer-cn.picoxr.com/document/distribute/pico-vibelab-requirements/)（下称《提交要求》）
- [PICO Vibe Lab 平台作品发布指南](https://developer-cn.picoxr.com/document/distribute/upload-to-vibelab/)（下称《发布指南》）
- 参考：[应用信息审核标准](https://developer-cn.picoxr.com/document/distribute/app-information-review/)、[应用发布前准备](https://developer-cn.picoxr.com/document/distribute/app-publish-prepare)

> 信息整理时间：2026-12-27。平台规则可能更新，提交前请以官方页面为准。

## 1. 发布表单字段（草稿）

| 字段 | 必填 | 规则 | 建议填写 |
|---|---|---|---|
| GitHub 仓库地址 | 是 | `https://github.com/{用户名}/{仓库名}` | `https://github.com/Sggg5/Luanti-VR-Diorama` |
| GitHub Commit ID | 是 | 完整 40 位 commit id，平台据此拉源码 | 提交后在仓库执行 `git rev-parse HEAD` 复制 |
| 仓库可见性 | 是 | 公开 / 私有（私有需在 Settings → Deploy keys 添加平台公钥） | 公开 |
| 技术栈 | 是 | 单选：Android Spatial / Unity / UE / Godot / 其他（≤10 字符） | **其他 → `OpenXR`**（见 §2 说明） |
| 内容分类 | 是 | 应用 / 游戏 | 游戏 |
| 特性标签 | 是 | 至少 1 项 | 体感追踪、支持手柄 |
| 版本名称 | 是 | ≤50 字符 | `V1.0.0` |
| 版本说明 | 是 | ≤1000 字符 | 见下方草稿 |
| AI IDE / 创作工具 | 是 | 单选列表或「其他」 | 其他 → `WorkBuddy`（或按实际使用的工具填写） |
| 主要 AI 模型 | 是 | 可搜索选择或自定义 | 按实际填写 |
| 队友 | 否 | 最多 3 个，每个 ≤20 字符 | – |

**版本说明草稿（≤1000 字符）**

```
V1.0.0 首个公开版本
- 沙盘（第三人称）视角：固定机位，转头环视沙盘、右摇杆转身，角色朝向不跟着头显转
- 固定悬浮 HUD：血量 / 饥饿 / 快捷栏放在沙盘上方，不跟头走；右摇杆上下切换快捷栏（带震动）
- VR 指针射线：任何手持物品都从角色头部沿右手控制器射出射线，挖 / 放 / 交互沿射线生效
- 弓箭：沿控制器射线瞄准飞行，右扳机可蓄力拉弓、松手放箭
- 渲染：按 PICO OpenXR 运行时推荐分辨率超采样（Space Pro 约 3240×3000 / 眼，MSAA 4），UI 纹理 3840×2400
- 修复 VR 内设置页字体重叠
- 新增配套 mod third_person_vr（mods/third_person_vr/）
```

### §2 关于「技术栈」的重要说明

《提交要求》写明：Vibe Lab 支持上传 Android Spatial、Unity、Unreal、Godot 及其他类型应用，但**只有 Android Spatial 和 Unity 应用使用云端打包器打包**。本项目实际情况：

- 不是 Unity 导出工程，也不是基于 PICO Spatial SDK 的 Android Spatial 工程；而是 Luanti（C++/OpenGL）的 OpenXR Android 原生工程，Gradle 工程位于 `android/`，C++ 层用 CMake + NDK 构建（另需 gettext `msgfmt` 处理翻译）。
- 因此按现有代码形态，技术栈只能选「其他」，**云端打包器不会构建它**；按《发布指南》，「其他」类型不支持 Vibe Lab 用户直接体验，建议将安装包获取方式上传至 GitHub（例如 GitHub Releases 放签名的 APK，仓库内不要提交 APK 与签名密钥）。
- 若以后要走云端打包器校验，需要把仓库重排为「仓库根即 Gradle 工程」并确认其构建环境具备本项目的 NDK / CMake / gettext 依赖与 OpenXR 构建参数，属于额外工程改造，本文不展开。

## 3. 源码仓库合规自查（对应《提交要求》中通用条款）

| 要求 | 本仓库现状 | 状态 |
|---|---|---|
| APK 由平台统一签名，**keystore、签名密码不得进入仓库** | 已从跟踪列表移除上游自带的 `android/keystore-minetest.jks`，并在 `.gitignore` 增加 `*.jks`、`*.keystore`；GitHub Releases 的 APK 使用本地自生成 keystore 签名（仅存于工作目录 `.tmp-sdk/`，不入仓库），签名证书 SHA-256：`4cbdd08dffecd22fb8544555c2ffd8fc6652c837d36104fa3554bae57ba4c3ee` | ✅ |
| 仓库不得包含 `local.properties` | `android/local.properties` 仅本地存在，已由 `android/.gitignore` 忽略 | ✅ |
| 仓库不得包含任何 token / 密码 | 仓库内无 token；提交前请再自查 `git grep -nIi "token\|password\|secret"` | ✅ |
| `gradle.properties` 不写 `org.gradle.java.home` | `android/gradle.properties` 未设置该项 | ✅ |
| 包名不得沿用模板默认值、不得与其他应用重复，首次提交后不再更改 | 已改为自有包名 `com.sggg5.luanti.diorama`（同步 `applicationId`、`namespace`、Java 源码包路径、`AndroidManifest.xml` 的两个 provider authority、`proguard-rules.pro` 与启动器名称 `Luanti-VR Diorama` / `沙盘 Luanti`）。**首次提交后不要更换** | ✅ |
| 依赖仓库只允许 google() / mavenCentral() / gradlePluginPortal() / 工程内 flatDir | `android/build.gradle` 只使用 `google()`、`mavenCentral()` | ✅ |
| Gradle 发行包只从 services.gradle.org 下载 | `android/gradle/wrapper/gradle-wrapper.properties` → `gradle-8.14.5-bin.zip`（services.gradle.org） | ✅ |
| 只有一个 Application module | `android/app` 为唯一 App；`android/native` 为原生构建子工程 | ✅ |
| 不保留 APK 产物，`.gitignore` 覆盖构建输出并含 `*.apk` | 根 `.gitignore` 含 `*.apk`；`android/.gitignore` 等忽略 `build/`、`.gradle/`、`.cxx/` 等 | ✅ |
| 单文件大小：>50 MB 警告、>100 MB 拒绝推送 | 已跟踪文件中无大文件；`libluanti.so`（约 169 MB）等产物位于被忽略的 `build/` 目录，不入库 | ✅ |
| targetSdk 35/36、minSdk ≥26、仅 `arm64-v8a` | `targetSdkVersion 35`、`minSdkVersion 29`、ABI splits 仅 `arm64-v8a` | ✅ |
| 16 KB 页对齐：每个 `.so` 全部 LOAD 段对齐 ≥ `0x4000` | 已验证：NDK 29.0.14206865 构建，`libc++_shared.so`、`libluanti.so`、`libopenxr_loader.so` 所有 LOAD 段 `Align=0x4000`，`zipalign -c -P 16 -v 4` 通过，`apksigner verify` 通过（v3 scheme） | ✅ |
| Unity / IL2CPP / `.vibelab-prebuilt.json` 等条款 | 非 Unity 工程，不适用 | – |

## 4. 素材物料

| 素材 | 必填 | 规格（《发布指南》） | 本仓库文件 / 状态 |
|---|---|---|---|
| 作品名称 | 是 | ≤50 字符 | `Luanti-VR-Diorama`（中文展示名备选：`沙盘 Luanti`） |
| 一句话简介 | 是 | ≤80 字符 | 把方块世界缩小成桌上的立体沙盘，在 PICO 里俯看并伸手操作自己的小世界 |
| 应用简介 | 是 | ≤1000 字符；Markdown 仅支持 H1/H2/H3、加粗、有序/无序列表、超链接、代码块 | 见下方草稿 |
| 内容标签 | 多选 | 最多 10 个 | 休闲益智、角色扮演 |
| 作品图标 | 选填 | JPG/JPEG/PNG，≤4 MB，1024×1024 px | `vibelab/app-icon-1024.png` ✅ |
| 宣传海报 | 是 | JPG/JPEG/PNG，≤5 MB，16:9，2560×1440 px | `vibelab/poster-2560x1440.png` ✅ |
| 详情页截图 | 是 | JPG/JPEG/PNG，1–7 张，单张 ≤5 MB，16:9，2560×1440 px（PICO 商店审核另要求至少 4 张不同内容） | `vibelab/screenshots/` 共 4 张 ✅（见 §6） |
| 详情页视频 | 否 | 最多 3 个，MP4 ≤500 MB，1080p/1440p，封面 2560×1440 px | 待补 |

**应用简介草稿（约 500 字符，符合 ≤1000 限制）**

```markdown
**Luanti-VR-Diorama** 把 Luanti（原 Minetest）/《我的世界》风格的方块世界，变成摆在桌上的一座立体沙盘。

- **沙盘视角**：镜头固定在角色后上方，像站在桌子前俯看自己的小世界；转头只环视沙盘，右摇杆左右转身。
- **固定 HUD**：血量、饥饿、快捷栏悬浮在沙盘上方，不跟着头显移动。
- **控制器指针**：任何手持物品都会从角色头部沿右手控制器射出一条蓝色射线，挖方块、放方块、交互都看得见落点。
- **弓箭**：手持弓时箭矢沿控制器射线飞出，右扳机蓄力、松手放箭。
- **高分辨率渲染**：按 PICO OpenXR 运行时推荐分辨率超采样（PICO Space Pro 上约 3240×3000 / 眼，MSAA 4）。

基于开源 Luanti 与 SgtBilko76/Luanti-VR 修改，遵循 LGPL-2.1-or-later 许可；具体游戏内容由所安装的 Luanti 游戏（如 Mineclonia）提供。
```

## 5. 应用图标

![Luanti-VR-Diorama 应用图标](app-icon-1024.png)

- 母版：`vibelab/app-icon-1024.png`（1024×1024 PNG，同时用于 VibeLab「作品图标」与 PICO 商店「应用图标」）。
- 同款图标已替换到 App 与 fastlane：`android/app/src/main/res/mipmap-*/ic_launcher.png`、`fastlane/metadata/android/en-US/images/icon.png`。
- 设计：深蓝紫星空背景 + 圆木桌面上的等距体素小岛（草方块、方块树、红顶小屋、石块），右下角一道青色控制器指针射线指向模型，对应「桌上看沙盘 + 射线操作」的核心体验。
- 若之后上架 PICO Space Pro 的 PICO 商店：审核标准还要求 **分层图标**（2–3 层 1024×1024 PNG，内置包体或手动上传），VibeLab 不要求；届时可用 `app-icon-1024.png` 的 SVG 源（见提交记录）拆出背景 / 桌面模型 / 射线三层。

## 6. 宣传海报与详情页截图

### 6.1 宣传海报

![Luanti-VR-Diorama 宣传海报](poster-2560x1440.png)

- 规格：2560×1440 PNG（16:9），约 2.7 MB（≤5 MB）。
- 文件：`vibelab/poster-2560x1440.png`。
- 设计：深蓝紫星空背景；左侧为图标、`LUANTI-VR DIORAMA` 标题、中文标语「把方块世界，摆到面前的桌上。」、四条核心特性与 GitHub 地址；右侧为 16:9 实机画面窗口（河畔采集）与 3 张玩法缩略图（洞穴挖矿 / 背包与合成 / 草地遭遇战），风格与 `app-icon-1024.png` 统一。
- 母版：渲染用 HTML 位于工作目录 `.tmp-sdk/poster/poster.html`（headless Chrome 以 2560×1440 截图），改文案可直接编辑后重渲染。

### 6.2 详情页截图

| 文件 | 画面内容 | 来源头显截图 |
|---|---|---|
| `vibelab/screenshots/01-river-woodcutting.jpg` | 河畔采集：沙盘第三人称、蓝色射线选中「橡木原木」并显示名称提示 | `luanti-shot9.jpeg` |
| `vibelab/screenshots/02-cave-mining.jpg` | 洞穴挖矿：悬浮 HUD 居顶，射线指向矿石方块 | `luanti-shot13.jpeg` |
| `vibelab/screenshots/03-inventory-crafting.jpg` | 背包与合成：VR 悬浮面板 | `luanti-shot3.jpeg` |
| `vibelab/screenshots/04-forest-fight.jpg` | 草地遭遇战：骷髅、火焰与瞄准射线 | `luanti-shot8.jpeg` |

- 规格：4 张，均为 2560×1440 JPG（16:9），单张 0.14–0.37 MB（≤5 MB），满足 VibeLab「1–7 张」与 PICO 商店「至少 4 张不同内容」的要求。
- 制作方式：头显原始截图（`pico-cli capture screenshot`）为单眼 2592×2400；按 16:9 裁切为 2592×1458（同时裁掉 PICO 系统浮层），再用 Lanczos 缩放到 2560×1440。
- 版本说明：`02` 为 HUD 位于视野上方的当前构建；`01`、`03`、`04` 截取于 HUD 仍在底部的早期构建（其余玩法画面与当前版本一致）。若希望 4 张全部为顶部 HUD，可在头显内重新截取明亮户外场景后按同样参数裁切替换。

## 7. 安装包获取方式（GitHub Releases）

VibeLab 技术栈选「其他 → `OpenXR`」时不支持平台云端打包与直接体验，需在作品信息中给出安装包获取方式：

- Release 页：[V1.0.0](https://github.com/Sggg5/Luanti-VR-Diorama/releases/tag/V1.0.0)
- APK 直链：[Luanti-VR-Diorama-V1.0.0-arm64-v8a.apk](https://github.com/Sggg5/Luanti-VR-Diorama/releases/download/V1.0.0/Luanti-VR-Diorama-V1.0.0-arm64-v8a.apk)
- 规格：约 34.8 MB；`arm64-v8a`；minSdk 29 / targetSdk 35；`versionName=1.0.0`；已包含新应用图标、自有包名与 16 KB 页对齐；签名证书 SHA-256：`4cbdd08dffecd22fb8544555c2ffd8fc6652c837d36104fa3554bae57ba4c3ee`。
- 注意：包名改变后是从旧版 `net.minetest.minetest` 换到新包名的**全新安装**，世界与设置数据不会自动迁移；首次进入会重新释放内置资源，游戏内容（如 Mineclonia）与配套 mod 需单独安装。

## 8. 若之后再上 PICO 商店（非 VibeLab）还需准备

按 [应用发布前准备](https://developer-cn.picoxr.com/document/distribute/app-publish-prepare) 与 [应用信息审核标准](https://developer-cn.picoxr.com/document/distribute/app-information-review)：软件著作权证书（大陆商店）、应用备案号与主体（大陆商店）、隐私政策链接（必填）、IARC 分级（全球商店）、游戏版号（仅游戏且有内购时）、宣传海报（16:9 2560×1440 必填 + 1:1 1024×1024）、详情页图片 4–7 张（2560×1440）、一句话简介 ≤60 字符等。这些不在 VibeLab 的《发布指南》物料表内，但正式商店上架需要。
