#!/bin/bash

SCRIPT="$(dirname "$0")/chatgpt-clash-proxy.sh"

echo "正在配置 ChatGPT/Codex 使用 ClashX Pro 代理……"
echo

if [[ ! -x "$SCRIPT" ]]; then
  echo "错误：找不到可执行脚本：$SCRIPT"
  echo
  read -r -p "按回车键关闭窗口……"
  exit 1
fi

"$SCRIPT" setup
result=$?

echo
if [[ $result -eq 0 ]]; then
  echo "配置及验证完成。"
else
  echo "配置或验证失败，请查看上方信息。"
fi

read -r -p "按回车键关闭窗口……"
exit "$result"
