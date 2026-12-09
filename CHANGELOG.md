# 更新日志（Changelog）

本文件记录本仓库的参考价快照同步、工具脚本迭代与排错文档更新。所有价格均为核对当日的静态快照，实时金额以 ProdClub 结算页为准。

## [2026-12-09 v2026.12.1] 跨平台排错 v2、循环动图与在线计算器联动

### 新增与升级
- 新增 Windows 原生自检脚本 [`tools/codex-doctor.ps1`](tools/codex-doctor.ps1)（支持 PowerShell 5.1 / 7+、`-IpCheck`、`-Offline`）。
- 升级 [`tools/codex-doctor.sh`](tools/codex-doctor.sh) 至 `v2.0.0`：新增 `--ip-check`（只读比对出口节点真实时区与本机时区，默认隐藏原始公网 IP）、三端点（`chatgpt.com` / `auth.openai.com` / `api.openai.com`）TLS 延迟测速与 `~/.codex/auth.json` 权限检查。
- 新增 13 秒循环流程动图 [`assets/walkthrough.gif`](assets/walkthrough.gif)（415 KB）与 [`assets/session-check.png`](assets/session-check.png)（Session 复制正误 3 秒对照卡）。
- 优化 `README.md` 阅读与转化顺序：前置 TL;DR 速览与价格表、补充 `Pro 100 / Pro 200 / Pro 500` 常见口语别名与微信支付诚实说明、折叠 5 张高清分步静图减少手机端滑动，并修复 Mermaid 流程图中的 `<` 字符兼容性。
- 联动主站在线工具 [`prodclub.party/resources/plan-calculator/`](https://prodclub.party/resources/plan-calculator/?utm_source=github&utm_medium=changelog)，无需 `git clone` 即可直接使用档位计算器与账号自检器。

## [2026-12-09] 工具箱升级 & 全线价格同步

### 新增工具与模板
- 新增 [`tools/codex-doctor.sh`](tools/codex-doctor.sh)：纯本地只读的 ChatGPT / Codex CLI 环境自检脚本，支持排查时区偏差、残留中转站环境变量（`OPENAI_BASE_URL` / `OPENAI_API_KEY`）、TUN 虚拟网卡状态与终端连通性。
- 新增 [`tools/plan-calculator.html`](tools/plan-calculator.html)：离线可用的交互式「ChatGPT 档位成本计算器」与「3 秒账号能否开通自检器」。
- 新增 [`codex-starter/`](codex-starter/)：Codex CLI 官方订阅直连 `config.example.toml` 与项目 `AGENTS.example.md` 模板。

### 价格快照同步（优惠码 `E6Q49F`，服务费 ¥0）
- **ChatGPT Plus**：`¥128.88` → **`¥126.88 / 月`**（下调 ¥2.00）
- **ChatGPT Pro 5x**：`¥688.50` → **`¥683.90 / 月`**（下调 ¥4.60）
- **ChatGPT Pro 20x**：`¥1,159` → **`¥1,109 / 月`**（下调 ¥50.00）
- **ChatGPT Pro 50x**：`¥3,619` → **`¥3,449 / 月`**（下调 ¥170.00）
- **Codex 美国 +1 接码**：`¥27.88` → **`¥16.50 / 份`**（下调 ¥11.38）

### 文档与图解
- 新增 5 步脱敏实景演示图（[`assets/`](assets/)）与 Mermaid 账号可充决策树 / Session 安全时序图。
- 扩充 `docs/` 为 6 篇完整中文指南，重点补齐 **新号养号 3–7 天防降智**、**Codex 5 次重连排查**、**菲区 Plus 升 Pro 退差价**、**iOS 72 小时宽限期**与 **Pro 5x / 20x / 50x 深度选购**。

## [2026-11-23] 初始版本
- 建立仓库基础结构，整理初版 `README.md`、`docs/plans.md` 与 `docs/faq.md`。
