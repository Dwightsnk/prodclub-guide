# 更新日志（Changelog）

本文件记录本仓库的参考价快照同步、工具脚本迭代与排错文档更新。所有价格均为核对当日的静态快照，实时金额以 ProdClub 结算页为准。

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
