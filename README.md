# ChatGPT Clash Proxy

## 背景

在 Mac 上使用 ChatGPT 桌面版或 Codex 时，直连不稳定可能反复触发 `Reconnecting 1/5`。如果本机已运行 ClashX Pro(VPN)，可以用这个项目让请求走代理。

## 原理

脚本用 `launchctl` 在当前登录会话设置代理变量，再重启 ChatGPT，让它和 Codex 继承这些设置。其他随后启动的应用也可能读取它们。

## 使用

安装 Node.js 和 ChatGPT 桌面版（放在 `/Applications`），并启动 ClashX Pro 或其他本地代理。脚本默认连接本机 HTTP `7890` 和 SOCKS5 `7891` 端口。

```sh
npx github:RangaDoll/chatgpt-clash-proxy       # 启用代理
npx github:RangaDoll/chatgpt-clash-proxy off   # 关闭代理
```

开启会设置代理变量，关闭会移除这些变量。两条命令都会重启 ChatGPT。

可用 `CHATGPT_HTTP_PROXY` 和 `CHATGPT_ALL_PROXY` 指定其他地址。内置连接检查按默认端口判断，自定义端口可能被误报为直连。

## 让 AI 检查是否适合你的 Mac

```text
请阅读 https://github.com/RangaDoll/chatgpt-clash-proxy 的 README 和主脚本，用只读检查判断这个方案是否适合我。

检查 macOS、/Applications/ChatGPT.app 和 npx 是否可用。确认我的客户端是否提供本地代理，协议和端口是什么，以及当前登录会话的代理变量会受到什么影响。请隐藏代理凭据。

请先判断原命令能否直接使用。如果不适用，请沿用这个方案为 ChatGPT 和 Codex 配置代理的思路，结合本机已有的代理或 VPN 找出可行方案，给出具体命令或设置步骤，并说明如何验证。如果你无法访问我的终端，请告诉我需要提供哪些检查结果。
```

许可证为 [MIT](LICENSE)。
