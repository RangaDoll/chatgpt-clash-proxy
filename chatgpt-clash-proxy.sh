#!/usr/bin/env bash

set -euo pipefail

HTTP_PROXY_URL="${CHATGPT_HTTP_PROXY:-http://127.0.0.1:7890}"
ALL_PROXY_URL="${CHATGPT_ALL_PROXY:-socks5h://127.0.0.1:7891}"
NO_PROXY_VALUE="${CHATGPT_NO_PROXY:-127.0.0.1,localhost,::1}"
CHATGPT_APP="/Applications/ChatGPT.app"
CLASH_LOG_DIR="$HOME/Library/Logs/ClashX Pro"

usage() {
  cat <<'EOF'
Usage: chatgpt-clash-proxy.sh <command>

Commands:
  setup    Set proxy variables, restart ChatGPT, and verify
  enable   Set proxy variables for GUI apps launched afterwards
  disable  Remove the proxy variables
  restart  Fully restart ChatGPT.app
  status   Show launchctl and running Codex proxy state
  verify   Verify Codex sockets and recent Clash WebSocket records

Optional environment overrides:
  CHATGPT_HTTP_PROXY=http://127.0.0.1:7890
  CHATGPT_ALL_PROXY=socks5h://127.0.0.1:7891
  CHATGPT_NO_PROXY=127.0.0.1,localhost,::1
EOF
}

set_proxy_env() {
  launchctl setenv HTTP_PROXY "$HTTP_PROXY_URL"
  launchctl setenv HTTPS_PROXY "$HTTP_PROXY_URL"
  launchctl setenv ALL_PROXY "$ALL_PROXY_URL"
  launchctl setenv NO_PROXY "$NO_PROXY_VALUE"
  launchctl setenv http_proxy "$HTTP_PROXY_URL"
  launchctl setenv https_proxy "$HTTP_PROXY_URL"
  launchctl setenv all_proxy "$ALL_PROXY_URL"
  launchctl setenv no_proxy "$NO_PROXY_VALUE"
  echo "Proxy environment enabled for newly launched GUI applications."
}

unset_proxy_env() {
  local key
  for key in HTTP_PROXY HTTPS_PROXY ALL_PROXY NO_PROXY \
             http_proxy https_proxy all_proxy no_proxy; do
    launchctl unsetenv "$key"
  done
  echo "Proxy environment removed. Restart ChatGPT to apply."
}

restart_chatgpt() {
  osascript -e 'tell application "ChatGPT" to quit' >/dev/null 2>&1 || true

  local i
  for i in {1..60}; do
    if ! ps ax -o command= | grep -F '/Applications/ChatGPT.app/Contents/MacOS/ChatGPT' | grep -v grep >/dev/null; then
      break
    fi
    sleep 0.25
  done

  open -na "$CHATGPT_APP"
  for i in {1..80}; do
    if find_app_server_pid >/dev/null; then
      echo "ChatGPT restarted."
      return 0
    fi
    sleep 0.25
  done

  echo "ChatGPT restarted, but Codex app-server was not detected in time." >&2
  return 1
}

find_app_server_pid() {
  ps ax -o pid=,command= \
    | awk 'index($0, "/Applications/ChatGPT.app/Contents/Resources/codex ") && index($0, " app-server") { print $1; exit }'
}

show_launchctl_env() {
  local key value
  for key in HTTP_PROXY HTTPS_PROXY ALL_PROXY NO_PROXY; do
    value="$(launchctl getenv "$key" || true)"
    printf '%-12s %s\n' "$key" "${value:-<unset>}"
  done
}

show_inherited_env() {
  local pid="$1"
  ps eww -p "$pid" 2>/dev/null \
    | grep -Eo '(HTTP_PROXY|HTTPS_PROXY|ALL_PROXY|NO_PROXY|http_proxy|https_proxy|all_proxy|no_proxy)=[^ ]+' \
    | sort -u || true
}

status() {
  echo "== launchctl proxy environment =="
  show_launchctl_env

  local pid
  pid="$(find_app_server_pid || true)"
  if [[ -z "$pid" ]]; then
    echo
    echo "Codex app-server is not running."
    return 1
  fi

  echo
  echo "== Codex app-server =="
  echo "PID: $pid"
  show_inherited_env "$pid"
}

verify() {
  local pid sockets direct_sockets
  pid="$(find_app_server_pid || true)"
  if [[ -z "$pid" ]]; then
    echo "FAIL: Codex app-server is not running." >&2
    return 1
  fi

  echo "== Codex app-server sockets (PID $pid) =="
  sockets="$(lsof -nP -a -p "$pid" -iTCP 2>/dev/null || true)"
  if [[ -n "$sockets" ]]; then
    printf '%s\n' "$sockets"
  else
    echo "No active TCP sockets observed."
  fi

  direct_sockets="$(printf '%s\n' "$sockets" \
    | awk 'NR > 1 && $9 ~ /->/ && $9 !~ /->127\.0\.0\.1:(7890|7891)/ { print }')"

  echo
  if [[ -n "$direct_sockets" ]]; then
    echo "FAIL: Codex has TCP connections bypassing Clash:" >&2
    printf '%s\n' "$direct_sockets" >&2
    return 1
  fi
  echo "PASS: No Codex TCP connection bypassing Clash was observed."

  echo
  echo "== Recent Clash ChatGPT/WebSocket records =="
  if [[ -d "$CLASH_LOG_DIR" ]]; then
    local latest_log
    latest_log="$(find "$CLASH_LOG_DIR" -type f -name '*.log' -print0 \
      | xargs -0 ls -t 2>/dev/null | head -n 1 || true)"
    if [[ -n "$latest_log" ]]; then
      grep -E 'lAddr=127\.0\.0\.1.*(ws\.chatgpt\.com|chatgpt\.com|openai\.com)' "$latest_log" \
        | tail -n 10 || echo "No recent matching record found."
    else
      echo "No Clash log file found."
    fi
  else
    echo "Clash log directory not found."
  fi
}

command="${1:-}"
case "$command" in
  setup)
    set_proxy_env
    restart_chatgpt
    status
    verify
    ;;
  enable)
    set_proxy_env
    ;;
  disable)
    unset_proxy_env
    ;;
  restart)
    restart_chatgpt
    ;;
  status)
    status
    ;;
  verify)
    verify
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac
