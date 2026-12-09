#!/usr/bin/env bash
# codex-doctor.sh — Local read-only diagnostic tool for Codex CLI & ChatGPT environments
# License: MIT | Repo: https://github.com/Dwightsnk/prodclub-guide
# Privacy: Read-only local checks. Never reads, prints, or uploads passwords, API key values, or Sessions.

set -u

OFFLINE=0
NO_COLOR=0

for arg in "$@"; do
  case "$arg" in
    --offline) OFFLINE=1 ;;
    --no-color) NO_COLOR=1 ;;
    -h|--help)
      cat <<'EOF'
Usage: bash tools/codex-doctor.sh [OPTIONS]

Read-only local environment checker for ChatGPT Plus / Pro & Codex CLI.
Helps diagnose:
  1. Timezone mismatch (common trigger for ChatGPT risk control / downgrade)
  2. Leftover third-party relay env vars (OPENAI_BASE_URL / OPENAI_API_KEY)
  3. Proxy / TUN virtual network interface status (Reconnecting 5/5 issues)
  4. Node.js, Codex CLI installation, and ~/.codex/config.toml overrides
  5. Optional HTTPS reachability check to chatgpt.com (skip with --offline)

Options:
  --offline    Skip network reachability checks
  --no-color   Disable ANSI colors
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

printf "${C_BOLD}Codex CLI & ChatGPT Environment Doctor${C_RESET}\n"
printf "${C_DIM}Read-only local check · No credentials or Sessions are ever read or uploaded${C_RESET}\n"

# 1. OS & Timezone Check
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
if [ "$TZ_OFFSET" = "+0800" ] || [ "$TZ_IANA" = "Asia/Shanghai" ] || [ "$TZ_IANA" = "Asia/Chongqing" ]; then
  warn "System timezone is UTC+8 (${TZ_IANA}). If you use US/JP/SG/EU nodes and experience ChatGPT downgrade, align system timezone with your node region or use a consistent region."
else
  pass "System timezone (${TZ_IANA} ${TZ_OFFSET}) is non-UTC+8; verify it matches your active node region."
fi

# 2. Conflicting OpenAI / Relay Env Vars
title "2. OpenAI & Relay Environment Variables"
CONFLICT_VARS=(OPENAI_API_KEY OPENAI_BASE_URL OPENAI_API_BASE OPENAI_ORG_ID OPENAI_PROJECT_ID)
FOUND_ENV=0

for v in "${CONFLICT_VARS[@]}"; do
  val="$(printenv "$v" 2>/dev/null || true)"
  if [ -n "$val" ]; then
    FOUND_ENV=1
    if [ "$v" = "OPENAI_BASE_URL" ] || [ "$v" = "OPENAI_API_BASE" ]; then
      action "Detected ${v}=${val} — relay URL overrides official ChatGPT subscription login in Codex CLI."
    else
      warn "Detected ${v} is set (value hidden). If you want Plus/Pro subscription login, unset it before running 'codex'."
    fi
  fi
done

if [ "$FOUND_ENV" -eq 0 ]; then
  pass "No conflicting OPENAI_* relay environment variables found in current shell."
fi

RC_HITS=()
for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.profile"; do
  if [ -f "$rc" ]; then
    if grep -Eq '^[[:space:]]*export[[:space:]]+(OPENAI_BASE_URL|OPENAI_API_BASE|OPENAI_API_KEY)=' "$rc" 2>/dev/null; then
      RC_HITS+=("$rc")
    fi
  fi
done

if [ "${#RC_HITS[@]}" -gt 0 ]; then
  warn "Found exported OPENAI_* lines in shell profile(s): ${RC_HITS[*]}"
  info "Tip: comment out old relay exports, reload your shell, then run 'codex logout && codex'."
else
  pass "No persisted OPENAI_BASE_URL / OPENAI_API_KEY exports detected in common shell profiles."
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
  if ip link show 2>/dev/null | grep -Eq 'tun[0-9]+|utun[0-9]+|Meta|singbox|clash'; then
    TUN_ACTIVE=1
  fi
fi

if [ "$TUN_ACTIVE" -eq 1 ]; then
  pass "Virtual network interface (TUN/utun) detected — helps CLI WebSocket/SSE traffic avoid 'Reconnecting 5/5'."
elif [ "$PROXY_FOUND" -eq 1 ]; then
  warn "Only shell HTTP(S)_PROXY detected without an obvious TUN interface. If Codex hits 'Reconnecting 5/5', enable TUN mode in your client."
else
  warn "No shell proxy or obvious TUN interface detected. Verify your terminal traffic can reach OpenAI endpoints."
fi

# 4. Node.js, Codex CLI & Local Config Check
title "4. Node.js, Codex CLI & ~/.codex/config.toml"
if command -v node >/dev/null 2>&1; then
  NODE_VER="$(node -v 2>/dev/null || echo unknown)"
  pass "Node.js found: ${NODE_VER}"
else
  warn "Node.js not found in PATH (only required if installing Codex via npm)."
fi

if command -v codex >/dev/null 2>&1; then
  CODEX_VER="$(codex --version 2>/dev/null | head -n 1 || echo installed)"
  pass "Codex CLI found: ${CODEX_VER}"
else
  warn "Codex CLI not found in PATH. Install via: curl -fsSL https://chatgpt.com/codex/install.sh | sh (or npm install -g @openai/codex)"
fi

CODEX_CFG="$HOME/.codex/config.toml"
if [ -f "$CODEX_CFG" ]; then
  if grep -Eq '^[[:space:]]*(base_url|model_provider)[[:space:]]*=' "$CODEX_CFG" 2>/dev/null; then
    warn "~/.codex/config.toml contains custom 'base_url' or 'model_provider'. Confirm it isn't pointing to an old third-party relay."
  else
    pass "~/.codex/config.toml exists with no suspicious relay override detected."
  fi
else
  info "~/.codex/config.toml not present yet (normal before first Codex run; see codex-starter/config.example.toml)."
fi

# 5. Optional Network Reachability Check
title "5. Endpoint Reachability"
if [ "$OFFLINE" -eq 1 ]; then
  info "Skipped network checks (--offline mode)."
elif command -v curl >/dev/null 2>&1; then
  for endpoint in "https://chatgpt.com" "https://api.openai.com"; do
    HTTP_CODE="$(curl -sS -o /dev/null -w '%{http_code}' --connect-timeout 5 --max-time 8 "$endpoint" 2>/dev/null || echo "000")"
    if [ "$HTTP_CODE" = "000" ]; then
      action "Cannot reach ${endpoint} from terminal (timeout/DNS/TLS blocked). Check terminal proxy or enable TUN mode."
    else
      pass "Reached ${endpoint} (HTTP ${HTTP_CODE} — TLS handshake succeeded)."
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
  printf "  1. Clear any leftover OPENAI_BASE_URL / relay overrides.\n"
  printf "  2. Enable TUN mode if terminal cannot reach chatgpt.com or hits Reconnecting 5/5.\n"
  printf "  3. Run: codex logout && codex  (choose 'Sign in with ChatGPT').\n"
  printf "  4. Full troubleshooting guide: docs/troubleshooting.md\n"
else
  printf "\n${C_GREEN}Environment looks clean!${C_RESET} See docs/codex-cli.md for subscription login & /status checks.\n"
fi
