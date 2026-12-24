# 小妮妮 · Nini

一个戴黑框眼镜、穿柠檬黄外套，走到哪儿都抱着两只玩偶的 Mac 桌宠。

![小妮妮的九组动作](./preview.gif)

**[下载一键安装器](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Install.zip)**　·　[Apple 芯片版](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Mac-arm64.zip)　·　[Intel 版](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Mac-x64.zip)　·　[Codex 素材包](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/Nini-Codex.zip)

## 在 Mac 上安装

需要 macOS 13 或以上。解压安装器，双击 **Install.command**。它会识别芯片、下载约 120 MB 的对应版本，核对 SHA-256 和应用签名，放进个人应用程序文件夹并打开。无需 Node.js、Codex、管理员权限或 API 密钥。也可以直接下载对应芯片的应用，解压后移到应用程序文件夹。

本版本采用本地临时签名，未经 Apple 公证。如果 macOS 阻止打开，请先核对来源和[校验值](https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/SHA256SUMS.txt)，仅在信任此版本时按 [Apple 的提示](https://support.apple.com/102445)确认。请勿关闭系统安全保护。

### 交给 Antigravity 安装

把下段复制给 Mac 上的 Antigravity。

> 请将 https://github.com/631-lsn/nini-pet 的 v1.0.0 版小妮妮安装到我的 Mac。下载 https://raw.githubusercontent.com/631-lsn/nini-pet/v1.0.0/Install.command 到临时目录，先检查脚本内容，再用 /bin/bash 执行。确认应用能启动并告诉我在哪里开启任务联动。保留系统安全检查，不要覆盖其他应用，不要自动授权日志访问，不要改我的项目或开机启动设置。

## 陪伴与联动

- 左键单击会挥手或跳跃，拖动时会跑，松手后记住位置。右键、菜单栏头像都能调大小、换动作、找回桌宠或退出。放着不动时会抱着玩偶打盹。
- 默认离线陪伴。点击菜单栏头像，选 **联动 Antigravity**，阅读说明后选择允许。检测到任务记录时菜单会显示「已找到任务日志」。在 Antigravity 发起一次简单的阅读或搜索任务，观察小妮妮是否推眼镜。写代码时会抱紧玩偶，完成会跳起，出错会低下头。
- 联动依赖 Antigravity 在本机生成兼容的会话记录。若菜单一直显示「等待任务日志」，当前版本或配置可能没有提供兼容文件。普通动画照常工作。菜单里的动作演示不能证明联动成功。
- 开启后只在本地处理 `~/.gemini/antigravity/brain/<会话>/.system_generated/logs/transcript.jsonl` 新增行。记录可能含代码和聊天内容。应用提取事件类型、状态和工具名称来选择动作，不上传或另存日志。多会话时优先使用最新活动的会话。随时可取消勾选。应用将位置、大小和联动开关保存在 `~/Library/Application Support/NiniPet/settings.json`。
- 退出后把 `~/Applications/小妮妮.app` 移到废纸篓即可卸载。若要清空偏好，可再移走上述 NiniPet 文件夹。

## 项目说明

基于 [Avneesh-Pratihast/Pets 2.5.3](https://github.com/Avneesh-Pratihast/Pets/tree/6ae241836d97330c3c11b7c7333b921e0d0d1570) 的轻量 Mac 改版，保留图集渲染和任务状态映射，使用独立的窗口与本地日志读取逻辑。未包含上游的媒体监测、事件服务器、终端历史监听和商店，也无需修改编辑器。详见[上游署名](app/THIRD_PARTY.txt)。

源代码测试可用 `node tests/test.mjs`。在装有 Xcode Command Line Tools 的 Mac 上运行 `./build.sh arm64` 或 `./build.sh x64`，自动下载并验证 Electron 45.8.2。构建结果位于 dist。安装器校验值对应本次发布的二进制文件，本地重建的文件可能不同。
