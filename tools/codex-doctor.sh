#!/usr/bin/env bash
# codex-doctor.sh v2.0 — Read-only local diagnostic tool for Codex CLI & ChatGPT (macOS / Linux)
# License: MIT | Repo: https://github.com/Dwightsnk/prodclub-guide
# Privacy: Strictly read-only. Never reads, prints, or uploads passwords, API keys, or Sessions.
#          Output hides your raw public IP so logs are safe to share in Issues.

set -u

VERSION="2.0.0"
OFFLINE=0
IP_CHECK=0
NO_COLOR=0

for arg in "$@"; do
  case "$arg" in
    --offline)   OFFLINE=1 ;;
    --ip-check)  IP_CHECK=1 ;;
    --no-color)  NO_COLOR=1 ;;
    -v|--version)
      echo "codex-doctor.sh v${VERSION}"
      exit 0
      ;;
    -h|--help)
      cat <<'EOF'
Usage: bash tools/codex-doctor.sh [OPTIONS]

Read-only local environment doctor for ChatGPT Plus / Pro & Codex CLI (macOS / Linux).
Checks:
  1. Local system timezone (and optional exit-IP timezone alignment with --ip-check)
  2. Conflicting third-party relay env vars (OPENAI_BASE_URL / OPENAI_API_KEY)
  3. Shell proxy & virtual NIC (TUN / utun) status for 'Reconnecting 5/5'
  4. Node.js, Codex CLI, ~/.codex/config.toml overrides, and auth file permissions
  5. HTTPS TLS handshake & latency check for chatgpt.com, auth.openai.com, api.openai.com

Options:
  --ip-check   Compare local timezone against exit IP timezone via ipinfo.io (raw IP stays hidden)
  --offline    Skip all network requests (strictly local checks only)
  --no-color   Disable ANSI terminal colors
  -v,--version Show script version
  -h, --help   Show this help message
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $arg (use --help)" >&2
      exit 1
      ;;
  esac
done

if [ "$NO_COLOR" -eq 0 ] && [ -t 1 ]; then
  C_RESET='\033[0m'
  C_BOLD='\033[1m'
  C_DIM='\033[2m'
  C_GREEN='\033[32m'
  C_YELLOW='\033[33m'
  C_RED='\033[31m'
  C_BLUE='\033[34m'
else
  C_RESET='' C_BOLD='' C_DIM='' C_GREEN='' C_YELLOW='' C_RED='' C_BLUE=''
fi

PASS_COUNT=0
WARN_COUNT=0
ACTION_COUNT=0

pass()   { PASS_COUNT=$((PASS_COUNT + 1));   printf "${C_GREEN}[PASS]${C_RESET}   %s\n" "$1"; }
warn()   { WARN_COUNT=$((WARN_COUNT + 1));   printf "${C_YELLOW}[WARN]${C_RESET}   %s\n" "$1"; }
action() { ACTION_COUNT=$((ACTION_COUNT + 1)); printf "${C_RED}[ACTION]${C_RESET} %s\n" "$1"; }
info()   { printf "${C_BLUE}[INFO]${C_RESET}   %s\n" "$1"; }
title()  { printf "\n${C_BOLD}== %s ==${C_RESET}\n" "$1"; }

printf "${C_BOLD}Codex CLI & ChatGPT Environment Doctor v%s${C_RESET}\n" "$VERSION"
printf "${C_DIM}Read-only local check · Never reads passwords, API key values, or Sessions${C_RESET}\n"

# 1. OS & Timezone Check (+ optional exit-IP timezone alignment)
title "1. System & Timezone (Anti-Downgrade Check)"
OS_NAME="$(uname -s)"
TZ_ABBR="$(date +%Z)"
TZ_OFFSET="$(date +%z)"
TZ_IANA="unknown"

if [ -L /etc/localtime ]; then
  TZ_IANA="$(readlink /etc/localtime | sed 's|.*/zoneinfo/||')"
elif [ -f /etc/timezone ]; then
  TZ_IANA="$(cat /etc/timezone)"
fi

info "OS: ${OS_NAME} · Local Timezone: ${TZ_IANA} (${TZ_ABBR} ${TZ_OFFSET})"

if [ "$IP_CHECK" -eq 1 ] && [ "$OFFLINE" -eq 0 ] && command -v curl >/dev/null 2>&1; then
  IP_JSON="$(curl -sS --connect-timeout 4 --max-time 6 "https://ipinfo.io/json" 2>/dev/null || true)"
  REMOTE_TZ="$(printf '%s' "$IP_JSON" | sed -n 's/.*"timezone"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  REMOTE_CC="$(printf '%s' "$IP_JSON" | sed -n 's/.*"country"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  if [ -n "$REMOTE_TZ" ]; then
    info "Exit Node Region: ${REMOTE_CC:-unknown} · Exit Timezone: ${REMOTE_TZ} (raw IP hidden)"
    if [ "$REMOTE_TZ" = "$TZ_IANA" ]; then
      pass "Local timezone exactly matches your exit node timezone (${REMOTE_TZ})."
    else
      warn "Timezone mismatch: local is '${TZ_IANA}', exit node is '${REMOTE_TZ}'."
      if [ "$OS_NAME" = "Darwin" ]; then
        info "macOS fix: System Settings -> General -> Date & Time, or run: sudo systemsetup -settimezone ${REMOTE_TZ}"
      else
        info "Linux fix: sudo timedatectl set-timezone ${REMOTE_TZ}"
      fi
    fi
  else
    warn "Could not fetch exit node timezone (ipinfo.io unreachable or timed out)."
  fi
elif [ "$TZ_OFFSET" = "+0800" ] || [ "$TZ_IANA" = "Asia/Shanghai" ] || [ "$TZ_IANA" = "Asia/Chongqing" ]; then
  warn "System timezone is UTC+8 (${TZ_IANA}). If you use US/JP/EU nodes and see ChatGPT downgrade, align timezone with your node (tip: run with --ip-check)."
else
  pass "System timezone (${TZ_IANA} ${TZ_OFFSET}) is non-UTC+8; run with --ip-check to verify exact match with your exit node."
fi

# 2. Conflicting OpenAI / Relay Env Vars
title "2. OpenAI & Third-Party Relay Environment Variables"
CONFLICT_VARS=(OPENAI_API_KEY OPENAI_BASE_URL OPENAI_API_BASE OPENAI_ORG_ID OPENAI_PROJECT_ID)
FOUND_ENV=0

for v in "${CONFLICT_VARS[@]}"; do
  val="$(printenv "$v" 2>/dev/null || true)"
  if [ -n "$val" ]; then
    FOUND_ENV=1
    if [ "$v" = "OPENAI_BASE_URL" ] || [ "$v" = "OPENAI_API_BASE" ]; then
      action "Detected ${v}=${val} — overrides official ChatGPT subscription login in Codex CLI."
    else
      warn "Detected ${v} is set (value hidden). Unset it if you intend to use Plus/Pro subscription login."
    fi
  fi
done

if [ "$FOUND_ENV" -eq 0 ]; then
  pass "No conflicting OPENAI_* relay environment variables found in current shell."
fi

RC_HITS=()
for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.profile" "$HOME/.zprofile"; do
  if [ -f "$rc" ]; then
    if grep -Eq '^[[:space:]]*export[[:space:]]+(OPENAI_BASE_URL|OPENAI_API_BASE|OPENAI_API_KEY)=' "$rc" 2>/dev/null; then
      RC_HITS+=("$rc")
    fi
  fi
done

if [ "${#RC_HITS[@]}" -gt 0 ]; then
  warn "Found persisted OPENAI_* exports in: ${RC_HITS[*]}"
  info "Tip: comment out old relay exports, reload your shell, then run: codex logout && codex"
else
  pass "No persisted OPENAI_BASE_URL / OPENAI_API_KEY exports in common shell profiles."
fi

# 3. Proxy & Virtual NIC (TUN) Check
title "3. Proxy & Virtual Network Interface (Reconnecting 5/5 Check)"
PROXY_FOUND=0
for pv in http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY; do
  pval="$(printenv "$pv" 2>/dev/null || true)"
  if [ -n "$pval" ]; then
    PROXY_FOUND=1
    info "Shell proxy set: ${pv}=${pval}"
  fi
done

TUN_ACTIVE=0
if [ "$OS_NAME" = "Darwin" ] && command -v ifconfig >/dev/null 2>&1; then
  if ifconfig 2>/dev/null | grep -Eq '^utun[0-9]+:'; then
    TUN_ACTIVE=1
  fi
elif command -v ip >/dev/null 2>&1; then
  if ip link show 2>/dev/null | grep -Eq 'tun[0-9]+|utun[0-9]+|Meta|singbox|clash|wg[0-9]+'; then
    TUN_ACTIVE=1
  fi
fi

if [ "$TUN_ACTIVE" -eq 1 ]; then
  pass "Virtual network interface (TUN/utun) detected — reduces SSE/WebSocket drops ('Reconnecting 5/5')."
elif [ "$PROXY_FOUND" -eq 1 ]; then
  warn "Shell HTTP(S)_PROXY set without an obvious TUN interface. If Codex hits 'Reconnecting 5/5', enable TUN mode."
else
  warn "No shell proxy or obvious TUN interface detected. Verify terminal traffic routes cleanly to OpenAI."
fi

# 4. Node.js, Codex CLI, Config & Auth File Permissions
title "4. Node.js, Codex CLI & Local Config Safety"
if command -v node >/dev/null 2>&1; then
  NODE_VER="$(node -v 2>/dev/null || echo unknown)"
  pass "Node.js found: ${NODE_VER}"
else
  warn "Node.js not found in PATH (only needed if installing Codex via npm)."
fi

if command -v codex >/dev/null 2>&1; then
  CODEX_VER="$(codex --version 2>/dev/null | head -n 1 || echo installed)"
  pass "Codex CLI found: ${CODEX_VER}"
else
  warn "Codex CLI not found in PATH. Install: curl -fsSL https://chatgpt.com/codex/install.sh | sh"
fi

CODEX_CFG="$HOME/.codex/config.toml"
if [ -f "$CODEX_CFG" ]; then
  if grep -Eq '^[[:space:]]*(base_url|model_provider)[[:space:]]*=' "$CODEX_CFG" 2>/dev/null; then
    warn "~/.codex/config.toml defines custom 'base_url' or 'model_provider'. Confirm it isn't an old relay."
  else
    pass "~/.codex/config.toml present with no relay override detected."
  fi
else
  info "~/.codex/config.toml not present yet (see codex-starter/config.example.toml for a clean template)."
fi

CODEX_AUTH="$HOME/.codex/auth.json"
if [ -f "$CODEX_AUTH" ]; then
  if [ "$OS_NAME" = "Darwin" ]; then
    PERM="$(stat -f '%Lp' "$CODEX_AUTH" 2>/dev/null || echo unknown)"
  else
    PERM="$(stat -c '%a' "$CODEX_AUTH" 2>/dev/null || echo unknown)"
  fi
  if [ "$PERM" = "600" ] || [ "$PERM" = "400" ]; then
    pass "~/.codex/auth.json permissions are locked down (${PERM})."
  elif [ "$PERM" != "unknown" ]; then
    warn "~/.codex/auth.json has broad permissions (${PERM}). Restrict with: chmod 600 ~/.codex/auth.json"
  fi
fi

# 5. Three-Endpoint HTTPS TLS & Latency Check
title "5. OpenAI Endpoint Reachability & Latency"
if [ "$OFFLINE" -eq 1 ]; then
  info "Skipped network checks (--offline mode)."
elif command -v curl >/dev/null 2>&1; then
  for endpoint in "https://chatgpt.com" "https://auth.openai.com" "https://api.openai.com"; do
    RESULT="$(curl -sS -o /dev/null -w '%{http_code} %{time_starttransfer}' --connect-timeout 5 --max-time 8 "$endpoint" 2>/dev/null || echo "000 0")"
    HTTP_CODE="${RESULT%% *}"
    TTFB_SEC="${RESULT#* }"
    TTFB_MS="$(awk -v s="$TTFB_SEC" 'BEGIN { printf "%.0f", s * 1000 }' 2>/dev/null || echo "?")"
    if [ "$HTTP_CODE" = "000" ]; then
      action "Cannot reach ${endpoint} from terminal (timeout / DNS / TLS blocked). Check proxy or TUN mode."
    else
      pass "Reached ${endpoint} (HTTP ${HTTP_CODE}, TTFB ~${TTFB_MS} ms)."
    fi
  done
else
  warn "curl not installed; skipped reachability check."
fi

# Summary
title "Summary"
printf "PASS: ${C_GREEN}%d${C_RESET}  |  WARN: ${C_YELLOW}%d${C_RESET}  |  ACTION: ${C_RED}%d${C_RESET}\n" "$PASS_COUNT" "$WARN_COUNT" "$ACTION_COUNT"

if [ "$ACTION_COUNT" -gt 0 ]; then
  printf "\n${C_YELLOW}Recommended Next Steps:${C_RESET}\n"
  printf "  1. Remove leftover OPENAI_BASE_URL / relay overrides in your shell or ~/.codex/config.toml.\n"
  printf "  2. Enable TUN mode if terminal endpoints time out or Codex hits Reconnecting 5/5.\n"
  printf "  3. Re-authenticate: codex logout && codex  (select 'Sign in with ChatGPT').\n"
  printf "  4. Full guide: docs/troubleshooting.md\n"
else
  printf "\n${C_GREEN}Environment looks clean!${C_RESET} See docs/codex-cli.md for subscription login & /status checks.\n"
fi
