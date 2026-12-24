# 小妮妮 · Nini

**macOS 13+**　·　**Swift / Electron**　·　**默认离线**　·　[仅限个人使用](LICENSE)

戴黑框眼镜、穿柠檬黄外套的桌面伙伴。拖动时会抱着玩偶跑，等你时会坐下打盹。

![小妮妮的九组动作](preview.gif)

**[下载 Swift 一键安装器](https://github.com/631-lsn/nini-pet/releases/download/v1.2.0/Nini-Swift-Install.zip)**　·　[直接下载 Swift 应用](https://github.com/631-lsn/nini-pet/releases/download/v1.2.0/Nini-Swift-Mac.zip)　·　[保留的 Electron 版](https://github.com/631-lsn/nini-pet/releases/tag/v1.0.0)　·　[Codex 图集](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Codex.zip)

## 一起玩 · Swift 1.2

![小妮妮双人模式](duo/preview.gif)

默认显示单人。右键角色或点菜单栏头像，勾选 **双人模式**，再次点击即可切回。下次打开会记住选择。切入双人时两人会相视、拥抱、亲脸颊、比耶。双人菜单中选择 **亲亲抱抱** 可随时重播，空闲时也会偶尔出现。

单击仍是挥手或跳跃，拖动时两人一起跑，等你时相互依靠着打盹。两种模式共用位置、大小和联动开关。

从 Swift 1.1.0 升级时，请先在菜单栏退出旧版，再运行新版安装器。安装器会把原应用备份到个人应用程序目录中的 Nini-Backup 文件夹，偏好设置保持不变。[旧版下载](https://github.com/631-lsn/nini-pet/releases/tag/v1.1.0)

## 选择版本

| 版本 | 适合谁 | 安装方式 |
| --- | --- | --- |
| **Swift 1.2.0** | 希望减少内存占用的 Mac 用户 | [一键安装器](https://github.com/631-lsn/nini-pet/releases/download/v1.2.0/Nini-Swift-Install.zip) · Apple 芯片与 Intel 通用 |
| Electron 1.0.0 | 想继续使用旧版的用户 | [一键安装器](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Install.zip) · 自动识别芯片 |
| Codex 图集 | 已有 Codex 桌宠功能的用户 | [下载图集](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Codex.zip) · 仅角色配置与动画 |

两款 Mac 应用均可独立运行，无需安装 Node.js 或 Codex。Swift 应用压缩包约 4.8 MiB，原单人版 Apple M5 短测待机内存约 30 MiB。[查看测试条件与两版对比](docs/Performance.md)

## Mac 推荐使用 Swift 版

支持 macOS 13 及以上，Apple 芯片和 Intel 共用一份通用安装包。解压安装器后双击 **Install-Swift.command**。它会下载约 4.8 MiB 的应用、核对 SHA-256 和签名，安装到 `~/Applications/小妮妮 Swift.app` 并打开。无需 Node.js、Codex、管理员权限或密钥。也可以直接解压应用并拖入应用程序文件夹。

Swift 和 Electron 使用独立的应用名称和偏好设置，可以同时保留。若桌面出现两个角色，请从菜单栏退出其中一个。两版都只做了本地签名，未经 Apple 公证。请先核对[校验值](https://github.com/631-lsn/nini-pet/releases/download/v1.2.0/SHA256SUMS.txt)，仅在信任来源时按 [Apple 提示](https://support.apple.com/102445)确认打开。

### 发给 Antigravity 的安装指令

> 请按 https://github.com/631-lsn/nini-pet 的 README 安装小妮妮 Swift 原生版 v1.2.0。下载 https://raw.githubusercontent.com/631-lsn/nini-pet/v1.2.0/Install-Swift.command 到临时目录，检查后用 /bin/bash 执行。验证应用启动，保留已有 Electron 版和系统安全设置，告诉我如何手动开启联动。

### 使用

单击挥手或跳跃，按住拖动可移动，松手记住位置。右键或菜单栏头像可选动作、三档大小、隐藏、找回或退出。Swift 版使用原生 AppKit，沿用 9 组动作和 57 帧。要卸载，先退出再将“小妮妮 Swift.app”移到废纸篓。Swift 偏好由 macOS UserDefaults 单独保存。

默认离线。选择菜单栏头像 → **联动 Antigravity**，同意后才会在本机每 2.5 秒检查一次兼容日志。读取和搜索对应推眼镜，写代码对应抱紧玩偶，询问时打盹，完成时跳跃，出错时低头。可随时取消勾选。

日志路径为 `~/.gemini/antigravity/brain/<会话>/.system_generated/logs/transcript.jsonl`。新增记录可能含有对话或代码。应用只在本机判断状态，不上传或另存日志。菜单中的「已找到任务日志」仅表示找到兼容路径，实际联动取决于客户端是否生成相应事件。持续显示「等待任务日志」时仍可离线使用。

<details>
<summary>Electron 旧版安装与卸载</summary>

**[下载一键安装器](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Install.zip)**　·　[Apple 芯片版](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Mac-arm64.zip)　·　[Intel 版](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Mac-x64.zip)　·　[Codex 素材包](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Codex.zip)

解压后双击 `Install.command`。安装器会下载约 120 MB 的对应版本。[核对旧版校验值](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/SHA256SUMS.txt)

退出后将 `~/Applications/小妮妮.app` 移到废纸篓。旧版偏好保存在 `~/Library/Application Support/NiniPet/settings.json`。

</details>

## 许可与分享

**仅限个人、非商业使用。** 可以自己安装、学习和私下修改。欢迎把[仓库链接](https://github.com/631-lsn/nini-pet)发给朋友。商业使用、组织内部部署、另行发布安装包或提取角色素材再分发，需要另获授权。详情以[个人使用许可](LICENSE)为准。

本项目基于 [Avneesh-Pratihast/Pets](https://github.com/Avneesh-Pratihast/Pets) 的部分逻辑改编。第三方组件沿用其各自许可，详见[来源与署名](NOTICE.md)及[上游 MIT 声明](app/THIRD_PARTY.txt)。

## 项目文档

[版本记录](CHANGELOG.md) · [构建、测试与贡献](CONTRIBUTING.md) · [安全与隐私](SECURITY.md) · [反馈问题](https://github.com/631-lsn/nini-pet/issues/new/choose)
