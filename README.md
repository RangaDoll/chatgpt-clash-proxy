# ChatGPT Clash Proxy

让 macOS 上的 ChatGPT 桌面版及其 Codex 进程使用 ClashX Pro 的本地代理。适合直连不稳定、且已经在使用 ClashX Pro 的场景。

## 使用

1. 在 Mac 上安装 ChatGPT 桌面版到 `/Applications`，并启动 ClashX Pro。
2. 下载或克隆本项目，保持两个脚本在同一目录。
3. 双击 `ChatGPT-Clash代理.command`，或在项目目录运行 `./chatgpt-clash-proxy.sh setup`。脚本会重启 ChatGPT。

## 原理

脚本通过 `launchctl` 在当前登录会话设置代理环境变量。默认 HTTP/HTTPS 代理为 `127.0.0.1:7890`，SOCKS5 代理为 `127.0.0.1:7891`。ChatGPT 重启后，Codex 会继承这些变量。随后启动的其他应用也可能读取这些设置。

脚本会检查当前的 Codex TCP 连接，并输出匹配的 Clash 日志。即使暂时没有连接，检查也可能显示通过。

## 查看与恢复

```sh
./chatgpt-clash-proxy.sh status    # 查看代理配置
./chatgpt-clash-proxy.sh verify    # 检查连接和 Clash 日志
./chatgpt-clash-proxy.sh disable   # 移除代理环境变量
./chatgpt-clash-proxy.sh restart   # 重启 ChatGPT 以应用变更
```

许可证为 [MIT](LICENSE)。
