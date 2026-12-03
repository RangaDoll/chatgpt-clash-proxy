# ChatGPT Clash Proxy

## 背景

在 Mac 上使用 ChatGPT 桌面版或 Codex 时，直连不稳定可能表现为长时间停在重连界面，或短暂恢复后再次重连。回复可能生成到一半停住，任务进度也可能暂时停止更新。如果你已经在用 ClashX Pro，可以通过这个项目让支持代理设置的请求走本机代理。

## 原理

从 Finder 打开的 ChatGPT 由 macOS 启动。脚本用 `launchctl` 在当前登录会话设置代理环境变量，再重启 ChatGPT，让它和随后启动的 Codex 进程继承这些设置。默认使用本机的 HTTP 代理端口 `7890` 和 SOCKS5 代理端口 `7891`，转发方式由 Clash 规则决定。之后启动的其他应用也可能读取这些设置。

## 使用

安装 Node.js 和 ChatGPT 桌面版（放在 `/Applications`），并启动 ClashX Pro。

```sh
npx github:RangaDoll/chatgpt-clash-proxy       # 启用代理
npx github:RangaDoll/chatgpt-clash-proxy off   # 关闭代理
```

开启会设置代理变量，关闭会移除这些变量。两条命令都会重启 ChatGPT。

## 让 AI 检查是否适合你的 Mac

```text
请阅读 https://github.com/RangaDoll/chatgpt-clash-proxy 的 README 和主脚本，用只读检查判断这个方案是否适合我。

检查系统是否为 macOS、ChatGPT 是否在 /Applications/ChatGPT.app、是否有 npx，以及 ClashX Pro 的 HTTP 和 SOCKS5 代理端口是否分别为 7890 和 7891。也请确认当前登录会话是否已有代理环境变量，以及启用或关闭这个方案会对它们产生什么影响。代理变量里如果有凭据，请隐藏它们。

请给出「可直接使用」「需要调整」或「不适用」的结论和理由。如果你无法访问我的终端，请告诉我需要提供哪些检查结果。
```

许可证为 [MIT](LICENSE)。
