<#
.SYNOPSIS
    Read-only local environment doctor for ChatGPT Plus / Pro & Codex CLI on Windows.

.DESCRIPTION
    Diagnoses common issues on Windows 10/11 (PowerShell 5.1 & 7+):
      1. System timezone check (and optional exit-IP timezone check via -IpCheck)
      2. Leftover third-party relay environment variables (OPENAI_BASE_URL / OPENAI_API_KEY)
      3. PowerShell proxy & virtual NIC (Wintun / WireGuard / TUN) detection for 'Reconnecting 5/5'
      4. Node.js, Codex CLI installation, and ~/.codex/config.toml overrides
      5. HTTPS TLS handshake & latency check for chatgpt.com, auth.openai.com, api.openai.com

    Privacy: Strictly read-only. Never reads, prints, or uploads passwords, API key values, or Sessions.
             Raw public IP is never displayed so output is safe to share in GitHub Issues.

.PARAMETER Offline
    Skip all network requests (strictly local checks).

.PARAMETER IpCheck
    Compare local timezone offset against exit IP timezone via ipinfo.io (raw IP stays hidden).

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\codex-doctor.ps1
    powershell -ExecutionPolicy Bypass -File tools\codex-doctor.ps1 -IpCheck
    powershell -ExecutionPolicy Bypass -File tools\codex-doctor.ps1 -Offline
#>

[CmdletBinding()]
param(
    [switch]$Offline,
    [switch]$IpCheck
)

$ErrorActionPreference = 'SilentlyContinue'
$Version = '2.0.0'

$script:PassCount = 0
$script:WarnCount = 0
$script:ActionCount = 0

function Write-Pass($msg)   { $script:PassCount++;   Write-Host '[PASS]   ' -ForegroundColor Green  -NoNewline; Write-Host $msg }
function Write-Warn($msg)   { $script:WarnCount++;   Write-Host '[WARN]   ' -ForegroundColor Yellow -NoNewline; Write-Host $msg }
function Write-Action($msg) { $script:ActionCount++; Write-Host '[ACTION] ' -ForegroundColor Red    -NoNewline; Write-Host $msg }
function Write-Info($msg)   { Write-Host '[INFO]   ' -ForegroundColor Cyan   -NoNewline; Write-Host $msg }
function Write-Title($msg)  { Write-Host "`n== $msg ==" -ForegroundColor White }

Write-Host "Codex CLI & ChatGPT Environment Doctor v$Version (Windows)" -ForegroundColor White
Write-Host 'Read-only local check · Never reads passwords, API key values, or Sessions' -ForegroundColor DarkGray

# 1. System & Timezone
Write-Title '1. System & Timezone (Anti-Downgrade Check)'
$tz = Get-TimeZone
$offsetHours = $tz.BaseUtcOffset.TotalHours
Write-Info "Windows Timezone: $($tz.Id) ($($tz.DisplayName))"

if ($IpCheck -and -not $Offline) {
    try {
        $resp = Invoke-RestMethod -Uri 'https://ipinfo.io/json' -TimeoutSec 5
        if ($resp.timezone) {
            Write-Info "Exit Node Region: $($resp.country) · Exit Timezone: $($resp.timezone) (raw IP hidden)"
            $chinaMismatch = ($tz.Id -eq 'China Standard Time') -and ($resp.timezone -notmatch 'Shanghai|Chongqing|Hong_Kong|Taipei|Singapore')
            if ($chinaMismatch) {
                Write-Warn "Local timezone is UTC+8 ($($tz.Id)) while exit node is $($resp.timezone). Align Windows timezone with your node in Settings -> Time & language -> Date & time."
            } else {
                Write-Pass "Double-check Windows timezone ($($tz.Id)) matches exit region ($($resp.timezone))."
            }
        }
    } catch {
        Write-Warn 'Could not fetch exit node timezone from ipinfo.io (timeout or blocked).'
    }
} elseif ($offsetHours -eq 8 -and $tz.Id -eq 'China Standard Time') {
    Write-Warn 'System timezone is UTC+8 (China Standard Time). If using US/JP/EU nodes and seeing ChatGPT downgrade, align timezone with your node (tip: run with -IpCheck).'
} else {
    Write-Pass "System timezone ($($tz.Id)) is non-UTC+8; run with -IpCheck to verify against your exit node."
}

# 2. Conflicting OpenAI / Relay Env Vars
Write-Title '2. OpenAI & Third-Party Relay Environment Variables'
$conflictVars = @('OPENAI_API_KEY', 'OPENAI_BASE_URL', 'OPENAI_API_BASE', 'OPENAI_ORG_ID', 'OPENAI_PROJECT_ID')
$foundEnv = $false

foreach ($scope in @('Process', 'User', 'Machine')) {
    foreach ($name in $conflictVars) {
        $val = [Environment]::GetEnvironmentVariable($name, $scope)
        if (-not [string]::IsNullOrWhiteSpace($val)) {
            $foundEnv = $true
            if ($name -match 'BASE') {
                Write-Action "Detected [$scope] $name=$val — overrides official ChatGPT subscription login in Codex CLI."
            } else {
                Write-Warn "Detected [$scope] $name is set (value hidden). Clear it if you intend to use Plus/Pro subscription login."
            }
        }
    }
}

if (-not $foundEnv) {
    Write-Pass 'No conflicting OPENAI_* relay environment variables found (Process / User / Machine).'
}

if ($PROFILE -and (Test-Path $PROFILE)) {
    $profileHits = Select-String -Path $PROFILE -Pattern 'OPENAI_(BASE_URL|API_BASE|API_KEY)'
    if ($profileHits) {
        Write-Warn "Found OPENAI_* references in PowerShell profile: $PROFILE"
    } else {
        Write-Pass 'No persisted OPENAI_* exports detected in PowerShell profile.'
    }
}

# 3. Proxy & Virtual NIC (TUN)
Write-Title '3. Proxy & Virtual Network Interface (Reconnecting 5/5 Check)'
$proxyFound = $false
foreach ($pv in @('HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY')) {
    $pval = [Environment]::GetEnvironmentVariable($pv, 'Process')
    if (-not $pval) { $pval = [Environment]::GetEnvironmentVariable($pv, 'User') }
    if ($pval) {
        $proxyFound = $true
        Write-Info "Shell proxy set: $pv=$pval"
    }
}

$winProxy = (Get-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings').ProxyEnable
if ($winProxy -eq 1) {
    $proxyServer = (Get-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings').ProxyServer
    Write-Info "Windows System Proxy enabled: $proxyServer"
    $proxyFound = $true
}

$tunAdapters = Get-NetAdapter | Where-Object {
    $_.Status -eq 'Up' -and ($_.InterfaceDescription -match 'Wintun|WireGuard|TAP|TUN|sing-box|Clash|Meta|Mihomo' -or $_.Name -match 'Meta|Clash|Mihomo|sing-box|TUN|utun')
}

if ($tunAdapters) {
    $names = ($tunAdapters | ForEach-Object { $_.Name }) -join ', '
    Write-Pass "Virtual network adapter (TUN) active: $names — helps prevent 'Reconnecting 5/5'."
} elseif ($proxyFound) {
    Write-Warn "System/Shell proxy detected without an active TUN adapter. If Codex hits 'Reconnecting 5/5', enable TUN mode in your client."
} else {
    Write-Warn 'No proxy or active TUN adapter detected. Verify PowerShell traffic can reach OpenAI endpoints.'
}

# 4. Node.js, Codex CLI & Local Config
Write-Title '4. Node.js, Codex CLI & Local Config'
$nodeCmd = Get-Command node
if ($nodeCmd) {
    $nodeVer = & node -v
    Write-Pass "Node.js found: $nodeVer"
} else {
    Write-Warn 'Node.js not found in PATH (only needed if installing Codex via npm).'
}

$codexCmd = Get-Command codex
if ($codexCmd) {
    $codexVer = (& codex --version | Select-Object -First 1)
    Write-Pass "Codex CLI found: $codexVer"
} else {
    Write-Warn 'Codex CLI not found. Install: powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 | iex"'
}

$codexCfg = Join-Path $env:USERPROFILE '.codex\config.toml'
if (Test-Path $codexCfg) {
    $cfgOverride = Select-String -Path $codexCfg -Pattern '^\s*(base_url|model_provider)\s*='
    if ($cfgOverride) {
        Write-Warn "$codexCfg defines custom 'base_url' or 'model_provider'. Verify it is not pointing to an old relay."
    } else {
        Write-Pass "$codexCfg present with no relay override detected."
    }
} else {
    Write-Info "$codexCfg not present yet (see codex-starter\config.example.toml)."
}

# 5. Three-Endpoint HTTPS Reachability & Latency
Write-Title '5. OpenAI Endpoint Reachability & Latency'
if ($Offline) {
    Write-Info 'Skipped network checks (-Offline mode).'
} else {
    foreach ($url in @('https://chatgpt.com', 'https://auth.openai.com', 'https://api.openai.com')) {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        try {
            $req = Invoke-WebRequest -Uri $url -Method Head -TimeoutSec 6 -UseBasicParsing
            $sw.Stop()
            Write-Pass "Reached $url (HTTP $([int]$req.StatusCode), ~$($sw.ElapsedMilliseconds) ms)."
        } catch {
            $sw.Stop()
            $statusCode = $_.Exception.Response.StatusCode.value__
            if ($statusCode) {
                Write-Pass "Reached $url (HTTP $statusCode, ~$($sw.ElapsedMilliseconds) ms — TLS handshake succeeded)."
            } else {
                Write-Action "Cannot reach $url from PowerShell (timeout / DNS / TLS blocked). Check proxy or TUN mode."
            }
        }
    }
}

# Summary
Write-Title 'Summary'
Write-Host "PASS: $($script:PassCount)  |  WARN: $($script:WarnCount)  |  ACTION: $($script:ActionCount)" -ForegroundColor White

if ($script:ActionCount -gt 0) {
    Write-Host "`nRecommended Next Steps:" -ForegroundColor Yellow
    Write-Host '  1. Remove leftover OPENAI_BASE_URL / relay variables in System Environment Variables or ~/.codex/config.toml.'
    Write-Host '  2. Enable TUN mode if endpoints time out or Codex hits Reconnecting 5/5.'
    Write-Host "  3. Re-authenticate: codex logout; codex  (select 'Sign in with ChatGPT')."
    Write-Host '  4. Full guide: docs\troubleshooting.md'
} else {
    Write-Host "`nEnvironment looks clean! See docs\codex-cli.md for subscription login & /status checks." -ForegroundColor Green
}
