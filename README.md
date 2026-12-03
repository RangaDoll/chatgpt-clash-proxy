# ChatGPT Clash Proxy

让 macOS 上的 ChatGPT 桌面版和 Codex 使用 ClashX Pro 的本地代理。

## 使用

安装 Node.js 和 ChatGPT 桌面版（放在 `/Applications`），并启动 ClashX Pro。

```sh
npx github:RangaDoll/chatgpt-clash-proxy       # 启用代理
npx github:RangaDoll/chatgpt-clash-proxy off   # 关闭代理
```

两个命令都会重启 ChatGPT。下载源码后，也可以双击 `ChatGPT-Clash代理.command` 启用代理。

脚本通过 `launchctl` 设置当前登录会话的代理环境变量，默认使用本机 HTTP 端口 `7890` 和 SOCKS5 端口 `7891`。随后启动的其他应用也可能读取这些设置。

许可证为 [MIT](LICENSE)。
