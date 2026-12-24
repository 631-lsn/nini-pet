# 参与开发

先阅读[许可](LICENSE)与[第三方说明](NOTICE.md)。欢迎通过 Issue 提交可复现的问题，或通过 Pull Request 提交小范围修复。请只提交你有权提供的内容，并说明新增第三方材料的来源和许可。

## 代码导航

| 路径 | 内容 |
| --- | --- |
| `swift/` | AppKit 窗口、任务监听与通用应用构建 |
| `app/` | Electron 窗口、图集渲染和监听逻辑 |
| `app/pet/` | 两版共用的 WebP 图集及 Codex 配置 |
| `tests/` | 模拟事件和图集检查 |

## 本地检查

在 macOS 上安装 Xcode Command Line Tools 和 Node.js，从仓库根目录运行 `./tests/check.sh`。测试使用虚构事件，无需真实聊天记录或 Antigravity 账号。

只构建 Swift 版可执行 `./swift/build.sh`。构建 Electron 版可执行 `./build.sh arm64` 或 `./build.sh x64`，会下载并核对 Electron。产物在 dist 下。

修改交互后，请实测单击、拖动、隐藏、唤醒和重开后的窗口位置。在 PR 中列出系统、芯片、验证步骤和未测试部分。不要上传原始照片、真实会话、密钥、本机配置或编译产物。

## 发布检查

1. 用新版本号构建，解压并验证签名、架构和随包许可。
2. 同步安装脚本中的版本、下载地址与 SHA-256，重新打包安装器。
3. 更新 README 与 CHANGELOG，保留旧版固定链接。用临时目录验证公开下载与安装。
