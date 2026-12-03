#!/usr/bin/env bash

set -euo pipefail

HTTP_PROXY_URL="${CHATGPT_HTTP_PROXY:-http://127.0.0.1:7890}"
ALL_PROXY_URL="${CHATGPT_ALL_PROXY:-socks5h://127.0.0.1:7891}"
NO_PROXY_VALUE="${CHATGPT_NO_PROXY:-127.0.0.1,localhost,::1}"
CHATGPT_APP="/Applications/ChatGPT.app"
CLASH_LOG_DIR="$HOME/Library/Logs/ClashX Pro"

usage() {
  cat <<'EOF'
Usage: chatgpt-clash-proxy [off]

  No arguments   Enable the proxy and restart ChatGPT
  off            Remove the proxy settings and restart ChatGPT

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
  echo "Proxy environment removed."
}

restart_chatgpt() {
  osascript -e 'tell application "ChatGPT" to quit' >/dev/null 2>&1 || true

  local i
  for i in {1..60}; do
    if ! ps ax -o comm= | grep -Fx "$CHATGPT_APP/Contents/MacOS/ChatGPT" >/dev/null; then
      open -a "$CHATGPT_APP"
      echo "ChatGPT reopened."
      return 0
    fi
    sleep 0.25
  done

  echo "ChatGPT did not quit. Close it and run the command again." >&2
  return 1
}

find_app_server_pid() {
  ps ax -o pid=,command= \
    | awk '
      $2 ~ /^\/Applications\/ChatGPT\.app\/Contents\/Resources\/([^ ]*\/)?codex$/ &&
      / app-server( |$)/ { if (!pid) pid = $1 }
      END { if (pid) print pid }
    '
}

verify() {
  local i pid sockets direct_sockets
  for i in {1..40}; do
    pid="$(find_app_server_pid)"
    if [[ -n "$pid" ]]; then
      break
    fi
    sleep 0.25
  done
  if [[ -z "$pid" ]]; then
    echo "Codex app-server was not detected. Skipping the TCP check."
    return 0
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

if [[ $# -gt 1 ]]; then
  usage >&2
  exit 2
fi

case "${1:-}" in
  -h|--help)
    usage
    exit 0
    ;;
  ""|off)
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac

if [[ "$(uname -s)" != Darwin || ! -d "$CHATGPT_APP" ]]; then
  echo "This command requires macOS with ChatGPT installed in /Applications." >&2
  exit 1
fi

if [[ "${1:-}" == off ]]; then
  unset_proxy_env
  restart_chatgpt
else
  set_proxy_env
  restart_chatgpt
  verify
fi
