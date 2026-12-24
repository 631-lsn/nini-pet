# 小妮妮 · Nini

戴黑框眼镜、穿柠檬黄外套的 Mac 桌宠。拖动时会抱着玩偶跑，等你时会坐下打盹。

**[下载 Swift 一键安装器](https://github.com/631-lsn/nini-pet/releases/download/v1.1.0/Nini-Swift-Install.zip)**　·　[直接下载 Swift 应用](https://github.com/631-lsn/nini-pet/releases/download/v1.1.0/Nini-Swift-Mac.zip)　·　[保留的 Electron 版](https://github.com/631-lsn/nini-pet/releases/tag/v1.0.0)　·　[Codex 图集](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Codex.zip)

![小妮妮的九组动作](./preview.gif)

## Mac 推荐使用 Swift 版

支持 macOS 13 及以上，Apple 芯片和 Intel 共用一份通用安装包。解压安装器后双击 **Install-Swift.command**。它会下载约 2.1 MiB 的应用、核对 SHA-256 和签名，安装到 `~/Applications/小妮妮 Swift.app` 并打开。无需 Node.js、Codex、管理员权限或密钥。也可以直接解压应用并拖入应用程序文件夹。

Swift 和 Electron 使用独立的应用名称和偏好设置，可以同时保留。若桌面出现两个角色，请从菜单栏退出其中一个。两版都只做了本地签名，未经 Apple 公证。请先核对[校验值](https://github.com/631-lsn/nini-pet/releases/download/v1.1.0/SHA256SUMS.txt)，仅在信任来源时按 [Apple 提示](https://support.apple.com/102445)确认打开。

### 发给 Antigravity 的安装指令

> 请按 https://github.com/631-lsn/nini-pet 的 README 安装小妮妮 Swift 原生版 v1.1.0。下载 https://raw.githubusercontent.com/631-lsn/nini-pet/v1.1.0/Install-Swift.command 到临时目录，检查后用 /bin/bash 执行。验证应用启动，保留已有 Electron 版和系统安全设置，告诉我如何手动开启联动。

### 使用

单击挥手或跳跃，按住拖动可移动，松手记住位置。右键或菜单栏头像可选动作、三档大小、隐藏、找回或退出。Swift 版使用原生 AppKit，沿用 9 组动作和 57 帧。要卸载，先退出再将“小妮妮 Swift.app”移到废纸篓。Swift 偏好由 macOS UserDefaults 单独保存。

默认离线。选择菜单栏头像 → **联动 Antigravity**，同意后才会在本机每 2.5 秒检查一次兼容日志。读取和搜索对应推眼镜，写代码对应抱紧玩偶，询问时打盹，完成时跳跃，出错时低头。可随时取消勾选。

日志路径为 `~/.gemini/antigravity/brain/<会话>/.system_generated/logs/transcript.jsonl`。新增记录可能含有对话或代码。应用只在本机判断状态，不上传或另存日志。菜单中的「已找到任务日志」仅表示找到兼容路径，实际联动取决于客户端是否生成相应事件。持续显示「等待任务日志」时仍可离线使用。

### Swift 源码与测试

在装有 Xcode Command Line Tools 的 Mac 上，从仓库根目录运行以下命令。无需下载 Electron。

```bash
./swift/build.sh
swiftc tests/native.swift swift/Watch.swift -o dist/native-test
dist/native-test
```

构建输出在 dist。安装器校验值只对应 GitHub 发布的二进制包。

### 性能实测

Apple M5、16 GB，启动后预热约 4 秒，各采样约 24 秒。内存按进程物理占用（phys_footprint）合计，CPU 按一个核心为 100%。Electron 取同机先前的测量，含子进程。

| 场景 | Swift 内存 | Electron 内存 | Swift CPU | Electron CPU |
|---|---:|---:|---:|---:|
| 离线待机 | 29.6 MiB | 154.6 MiB | 0.32% | 3.58% |
| 模拟任务 | 28.8 MiB | 160.6 MiB | 0.91% | 3.51% |

使用 20 个模拟会话，向其中一个每秒写入一条虚构任务。Swift 工作动画平均帧间隔约 168 毫秒。数值为短时观测，不代表长时间电量消耗。Intel 架构已编译，尚未实机运行。真实的联动效果取决于本机 Antigravity 的日志格式。

---

## Electron 版 v1.0.0

以下安装器和使用说明保留给原版用户。

**[下载一键安装器](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Install.zip)**　·　[Apple 芯片版](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Mac-arm64.zip)　·　[Intel 版](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Mac-x64.zip)　·　[Codex 素材包](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Codex.zip)

### 安装 Electron 版

需要 macOS 13 或以上。解压安装器，双击 **Install.command**。它会识别芯片、下载约 120 MB 的对应版本，核对 SHA-256 和应用签名，放进个人应用程序文件夹并打开。无需 Node.js、Codex、管理员权限或 API 密钥。也可以直接下载对应芯片的应用，解压后移到应用程序文件夹。

本版本采用本地临时签名，未经 Apple 公证。如果 macOS 阻止打开，请先核对来源和[校验值](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/SHA256SUMS.txt)，仅在信任此版本时按 [Apple 的提示](https://support.apple.com/102445)确认。请勿关闭系统安全保护。

### 交给 Antigravity 安装

把下段复制给 Mac 上的 Antigravity。

> 请将 https://github.com/631-lsn/nini-pet 的 v1.0.0 版小妮妮安装到我的 Mac。下载 https://raw.githubusercontent.com/631-lsn/nini-pet/v1.0.0/Install.command 到临时目录，先检查脚本内容，再用 /bin/bash 执行。确认应用能启动并告诉我在哪里开启任务联动。保留系统安全检查，不要覆盖其他应用，不要自动授权日志访问，不要改我的项目或开机启动设置。

### 陪伴与联动

- 左键单击会挥手或跳跃，拖动时会跑，松手后记住位置。右键、菜单栏头像都能调大小、换动作、找回桌宠或退出。放着不动时会抱着玩偶打盹。
- 默认离线陪伴。点击菜单栏头像，选 **联动 Antigravity**，阅读说明后选择允许。检测到任务记录时菜单会显示「已找到任务日志」。在 Antigravity 发起一次简单的阅读或搜索任务，观察小妮妮是否推眼镜。写代码时会抱紧玩偶，完成会跳起，出错会低下头。
- 联动依赖 Antigravity 在本机生成兼容的会话记录。若菜单一直显示「等待任务日志」，当前版本或配置可能没有提供兼容文件。普通动画照常工作。菜单里的动作演示不能证明联动成功。
- 开启后只在本地处理 `~/.gemini/antigravity/brain/<会话>/.system_generated/logs/transcript.jsonl` 新增行。记录可能含代码和聊天内容。应用提取事件类型、状态和工具名称来选择动作，不上传或另存日志。多会话时优先使用最新活动的会话。随时可取消勾选。应用将位置、大小和联动开关保存在 `~/Library/Application Support/NiniPet/settings.json`。
- 退出后把 `~/Applications/小妮妮.app` 移到废纸篓即可卸载。若要清空偏好，可再移走上述 NiniPet 文件夹。

### 项目说明

基于 [Avneesh-Pratihast/Pets 2.5.3](https://github.com/Avneesh-Pratihast/Pets/tree/6ae241836d97330c3c11b7c7333b921e0d0d1570) 的轻量 Mac 改版，保留图集渲染和任务状态映射，使用独立的窗口与本地日志读取逻辑。未包含上游的媒体监测、事件服务器、终端历史监听和商店，也无需修改编辑器。详见[上游署名](app/THIRD_PARTY.txt)。

源代码测试可用 `node tests/test.mjs`。在装有 Xcode Command Line Tools 的 Mac 上运行 `./build.sh arm64` 或 `./build.sh x64`，自动下载并验证 Electron 45.8.2。构建结果位于 dist。安装器校验值对应本次发布的二进制文件，本地重建的文件可能不同。
