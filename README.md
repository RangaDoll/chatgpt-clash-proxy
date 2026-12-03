# ChatGPT Clash Proxy

## 背景

在 macOS 上，如果 ChatGPT 桌面版或 Codex 直连不稳定，可以让请求经过本机的 ClashX Pro。终端里设置的代理变量只会传给它启动的进程。从 Finder 打开的 ChatGPT 由 macOS 启动，因此脚本用 `launchctl` 在当前登录会话设置代理，再重启 ChatGPT 让配置生效。

## 使用

安装 Node.js 和 ChatGPT 桌面版（放在 `/Applications`），并启动 ClashX Pro。

```sh
npx github:RangaDoll/chatgpt-clash-proxy       # 启用代理
npx github:RangaDoll/chatgpt-clash-proxy off   # 关闭代理
```

两个命令都会重启 ChatGPT。代理默认使用本机 HTTP 端口 `7890` 和 SOCKS5 端口 `7891`。之后启动的其他应用也可能读取这些设置。

许可证为 [MIT](LICENSE)。
