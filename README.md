<p align="center">
  <img src="assets/banner.png" alt="ProdClub Guide & Codex Toolkit — ChatGPT Plus/Pro 选型、Codex CLI 排错工具与自有号直充指南" width="100%" />
</p>

<h1 align="center">ProdClub Guide &amp; Codex Toolkit</h1>

<p align="center">
  面向国内开发者的 <strong>ChatGPT Plus / Pro 订阅选型工具箱</strong>、<strong>Codex CLI 环境排错脚本</strong>与 <strong>ProdClub 自有号免卡密直充中文百科</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/价格快照核对-2026--12--09-0f766e?style=flat-square" alt="价格核对日期" />
  <img src="https://img.shields.io/badge/ChatGPT_Plus-¥126.88%2F月-2563eb?style=flat-square" alt="ChatGPT Plus 参考价" />
  <img src="https://img.shields.io/badge/Codex_+1_接码-¥16.50%2F份-059669?style=flat-square" alt="Codex 接码参考价" />
  <img src="https://img.shields.io/badge/License-MIT-475569?style=flat-square" alt="MIT License" />
</p>

<p align="center">
  <a href="#一开箱工具箱开发者推荐收藏"><strong>开箱工具箱</strong></a> ·
  <a href="#二最新全档位参考价格核对于-2026-12-09"><strong>最新价格表</strong></a> ·
  <a href="#三3-秒判断我的账号能不能充"><strong>账号可充自检</strong></a> ·
  <a href="#四免卡密直充-5-步图解"><strong>5 步图解</strong></a> ·
  <a href="#五高频排错与答疑"><strong>降智/重连排错</strong></a> ·
  <a href="https://prodclub.party/?utm_source=github&utm_medium=readme"><strong>在线指南主站</strong></a> ·
  <a href="https://prodclub.ai/r/E6Q49F"><strong>实时报价入口（E6Q49F）</strong></a>
</p>

---

## 这个仓库提供什么？

| 模块 | 解决什么问题 | 直达文件 |
| :--- | :--- | :--- |
| **Codex 环境自检脚本** | 一条命令排查**系统时区偏差（防降智）**、**残留中转站 `OPENAI_BASE_URL` 变量**、**TUN 虚拟网卡（5 次重连）**与 CLI 状态 | [`tools/codex-doctor.sh`](tools/codex-doctor.sh) |
| **离线选型 & 可充自检工作台** | 零依赖单文件网页（浏览器打开即用）：测算 **Plus vs Pro 5x/20x/50x** 成本账 + 3 秒判断当前账号能否直充 | [`tools/plan-calculator.html`](tools/plan-calculator.html) |
| **Codex CLI 开箱配置包** | 官方订阅直连 `config.toml` 与项目级 `AGENTS.md` 规范模板，外加 SSH `--device-auth` 登录速查 | [`codex-starter/`](codex-starter/) |
| **全生命周期中文百科** | 覆盖档位对比、免卡密 5 步图文、新号养号防降智、5 次重连排错、Codex 接码与取消自动续费 6 篇长文 | [`docs/`](#六完整文档目录与深度阅读) |

---

## 一、开箱工具箱（开发者推荐收藏）

### 1. 一键排查 Codex CLI 报错 / ChatGPT 降智隐患

脚本纯本地只读运行，**绝不读取或上传任何密码、API Key 原文或 Session**：

```bash
git clone https://github.com/Dwightsnk/prodclub-guide.git
cd prodclub-guide
bash tools/codex-doctor.sh
```

> 仅检查本地环境（不发任何网络请求）可加 `--offline`：`bash tools/codex-doctor.sh --offline`

### 2. 离线打开「档位计算器 + 账号能否开通自检器」

直接双击打开 [`tools/plan-calculator.html`](tools/plan-calculator.html)（macOS 可运行 `open tools/plan-calculator.html`）：
- **档位计算器**：根据每日使用时长、是否跑 Codex CLI、是否高频撞 5 小时限额，实时对比 Plus 与 Pro 5x / 20x / 50x 的日均成本与回本区间；
- **账号自检器**：一键判定免费号、菲区 Plus 升 Pro、非菲区 Plus、iOS 72 小时宽限期、刚注册新号等不同状态的最佳操作。

---

## 二、最新全档位参考价格（核对于 2026-12-09）

以下为优惠码 **`E6Q49F`** 对应的参考价快照，平台服务费 `¥0`，支持**支付宝人民币付款**（部分档位支持 USDT）。实际结算金额与售后条款以 [ProdClub 结算页（E6Q49F）](https://prodclub.ai/r/E6Q49F) 实时显示为准；历史调价记录见 [`CHANGELOG.md`](CHANGELOG.md)。

| 服务档位 | 官方标价 | 优惠参考价 | 折合日均 | 5 小时短窗口限额 | 典型适用人群 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ChatGPT Plus** | $20 / 月 | **¥126.88 / 月** | 约 ¥4.2 | 有（密集使用可能暂停） | 日常问答、写作学习、轻中度 Codex 辅助 |
| **ChatGPT Pro 5x** | $100 / 月 | **¥683.90 / 月** | 约 ¥22.8 | **无 5 小时限额** | 90% 重度个人开发者与研究者的甜蜜点（5x 周额度） |
| **ChatGPT Pro 20x** | $200 / 月 | **¥1,109 / 月** | 约 ¥37.0 | **无 5 小时限额** | 全天候多仓库 Codex 主力（**单位额度性价比最高**） |
| **ChatGPT Pro 50x** | $500 / 月 | **¥3,449 / 月** | 约 ¥115.0 | **无 5 小时限额** | 极限高并发个人生产力与大规模自动化任务 |
| **Codex 美国 +1 接码** | — | **¥16.50 / 份** | 21–30 天 | — | 仅用于 Codex 登录触发美国手机短信验证（不含订阅） |

> 详细对比（含代充 vs 成品号 vs 合租、订阅 vs OpenAI API 余额区别）见 [`docs/plans.md`](docs/plans.md)。

---

## 三、3 秒判断：我的账号能不能充？

下单前先对照下方决策树，避免因旧订阅未取消、iOS 宽限期或新号未养号踩坑：

```mermaid
flowchart TD
    A["开始：核对你的 ChatGPT 账号"] --> B{"是个人账号吗？"}
    B -- "否（Team / Business / Enterprise）" --> X1["暂不支持直充，请改用个人账号"]
    B -- "是（个人账号）" --> C{"当前是否有有效付费订阅？"}
    C -- "无（免费版 Free）" --> D{"是否为刚注册 < 3 天的新号？"}
    D -- "是" --> W1["技术可充，但强烈建议先绑 2FA、对齐时区、免费用 3–7 天防降智"]
    D -- "否（成熟个人号）" --> OK1["可直接开通 Plus 或 Pro（支付宝 / USDT 均可）"]
    C -- "有：菲区 Plus 想升 Pro" --> E{"选择支付宝还是 USDT？"}
    E -- "支付宝" --> OK2["可直接覆盖升级 Pro，开通后联系客服退 Plus 差价"]
    E -- "USDT" --> W2["USDT 不支持覆盖升级，请改用支付宝或等 Plus 到期"]
    C -- "有：非菲区 Plus / iOS 刚过期 < 72h" --> W3["先在原渠道取消自动续费，等彻底变回 Free（iOS 等满约 72h）后再充"]
```

---

## 四、免卡密直充 5 步图解

自有账号直充**无需购买卡密（CDK）去外部兑换站操作**，也**不需要交出账号密码**，在同一个订单页提交一次一次性 Session，通常 **1–2 分钟** 自动开通完成。

> 想体验动态交互演示，可在在线主站点击「看看怎么买」：[prodclub.party 1:1 交互演示](https://prodclub.party/?utm_source=github&utm_medium=readme)

### 第 1 步：核对优惠码 `E6Q49F` 与实时报价，选择档位
![Step 1 选择档位与核对优惠码](assets/step-1-plans.png)

### 第 2 步：核对买家须知与 30 天售后条款，填写常用邮箱（免注册）
![Step 2 核对售后条款并填邮箱下单](assets/step-2-order.png)

### 第 3 步：使用支付宝或 USDT 扫码付款（服务费 ¥0）
![Step 3 扫码付款](assets/step-3-pay.png)

### 第 4 步：获取并粘贴一次性 Session（不交密码 · 未开通可点「申请退款」）
在浏览器登录自己的 ChatGPT 账号后，打开 `https://chatgpt.com/api/auth/session`，按 `Ctrl + A`（macOS 为 `⌘ + A`）全选整页 JSON 复制，粘贴回订单页提交：
![Step 4 提交一次性 Session 或申请退款](assets/step-4-session.png)

### 第 5 步：约 1–2 分钟自动完成，原账号聊天记录与设置全部保留
![Step 5 自动开通完成](assets/step-5-done.png)

### 为什么不交密码也能安全直充？（Session 一次性边界）

```mermaid
sequenceDiagram
    participant U as 你（本人浏览器）
    participant C as chatgpt.com（官方）
    participant P as ProdClub 订单页
    U->>P: 1. 留常用邮箱并扫码付款（不提供密码）
    U->>C: 2. 自行登录 ChatGPT 并打开 /api/auth/session
    C-->>U: 3. 返回临时 Session JSON
    U->>P: 4. 仅粘贴到已付款订单页（未开通前可一键退款）
    P->>C: 5. 自动完成订阅开通并销毁 Session
    P-->>U: 6. 约 1–2 分钟显示完成，刷新原号即可使用
    Note over U,C: 可选加固：开通后可在 ChatGPT 设置里「退出全部设备」并重登
```

> 完整图文细节、退款与 5% 税点开票规则见 [`docs/step-by-step.md`](docs/step-by-step.md)。

---

## 五、高频排错与答疑

<details>
<summary><strong>1. 新号防降智、ChatGPT 突然变笨或 Codex 报错 Reconnecting 5/5 怎么办？</strong></summary>

1. 先运行本仓库自检脚本 `bash tools/codex-doctor.sh`，检查**系统时区是否与节点一致**、**是否残留中转站 `OPENAI_BASE_URL` / `OPENAI_API_KEY`**、**代理客户端是否开启了虚拟网卡（TUN）模式**；
2. 务必给账号绑定 **2FA 双重验证**，新注册账号建议先免费版正常使用 3–7 天再开订阅；
3. 调整环境后静置 2–5 天，若仍异常可通过 OpenAI 官方帮助中心转接人工客服（Human Agent）说明正常使用情况。

完整排查清单见 [`docs/troubleshooting.md`](docs/troubleshooting.md)。
</details>

<details>
<summary><strong>2. 自有账号代充会封号或掉订阅吗？聊天记录会丢吗？</strong></summary>

**正常个人独享使用一般不会封号，也不会掉订阅，原有历史对话和设置全部保留。** 真正容易触发风控的是多人共用合租号、第三方反代中转或自动化脚本滥用。售后期内若订阅异常，凭订单号联系平台官方客服按报价「售后条款」处理。详见 [`docs/safety-and-renew.md`](docs/safety-and-renew.md)。
</details>

<details>
<summary><strong>3. 「菲区」是什么意思？以后用 ChatGPT 要挂菲律宾节点吗？</strong></summary>

「菲区」仅指充值结算渠道所在地区，开通后的订阅权益与官网直充一致，**日常使用时不需要挂菲律宾节点**，正常干净地区节点均可。且菲区 Plus 用支付宝可直接覆盖升级 Pro 并联系客服退差价。
</details>

<details>
<summary><strong>4. 买了 ChatGPT Plus / Pro，用 Codex CLI 还需要另充 OpenAI API 余额吗？</strong></summary>

**不需要。** 在官方 Codex CLI 中选择 `Sign in with ChatGPT` 登录，直接消耗 Plus / Pro 订阅内自带的 Codex 额度；只有你自己开发程序调用 API Key 时才走独立的按 Token 计费账单。安装、清中转站配置与美国 `+1` 接码（`¥16.50`）详见 [`docs/codex-cli.md`](docs/codex-cli.md)。
</details>

<details>
<summary><strong>5. 没开通成功或不想要了能退款吗？可以开发票吗？</strong></summary>

- **未开通退款**：付款后尚未开通前，可在订单页直接点击「申请退款」，原路退回付款账户（一般 24 小时内到账）；
- **开发票**：带「可开发票」标记的报价，开通成功后联系平台客服即可开票（另收 5% 税点）。
</details>

> 全部 20 条高频 QA 见 [`docs/faq.md`](docs/faq.md)。

---

## 六、完整文档目录与深度阅读

### 本仓库文档（`docs/`）
- [`docs/plans.md`](docs/plans.md) — Plus 与 Pro 5x / 20x / 50x 深度选购、代充 vs 成品号 vs 合租、订阅与 API 计费区别
- [`docs/step-by-step.md`](docs/step-by-step.md) — 免卡密直充 5 步保姆级教程、可充账号边界、退款与开票说明
- [`docs/troubleshooting.md`](docs/troubleshooting.md) — 新号养号防降智、Codex `Reconnecting 5/5` 排错与信用卡被拒原因
- [`docs/codex-cli.md`](docs/codex-cli.md) — Codex CLI 全平台安装、订阅直连、`¥16.50` 美国接码、限额机制与 vs Claude Code 对比
- [`docs/safety-and-renew.md`](docs/safety-and-renew.md) — 封号真相、Session 安全加固、网页 / App Store / Google Play 取消自动续费指南
- [`docs/faq.md`](docs/faq.md) — 20 条全量高频答疑速查
- [`CHANGELOG.md`](CHANGELOG.md) — 价格快照变动与工具迭代日志

### 在线深度专题（AI PASS · `prodclub.party`）
- [首页与 1:1 交互购买演示](https://prodclub.party/?utm_source=github&utm_medium=readme)
- [ChatGPT Pro 5x、20x、50x 怎么选](https://prodclub.party/guides/chatgpt-pro-tiers/?utm_source=github&utm_medium=readme) · [Codex CLI vs Claude Code 对比](https://prodclub.party/guides/codex-cli-vs-claude-code/?utm_source=github&utm_medium=readme)
- [到期续费与取消自动续费](https://prodclub.party/guides/chatgpt-renew/?utm_source=github&utm_medium=readme) · [Codex CLI 安装与登录](https://prodclub.party/guides/codex-cli-setup/?utm_source=github&utm_medium=readme)
- [Awesome Codex CLI 中文导览](https://prodclub.party/resources/awesome-codex-cli/?utm_source=github&utm_medium=readme) · [更多 AI 技术笔记与资料库](https://prodclub.party/blog/?utm_source=github&utm_medium=readme)

---

## 咨询与透明披露

- **实时报价与下单入口**：[ProdClub 优惠入口（`E6Q49F`）](https://prodclub.ai/r/E6Q49F)
- **选购前咨询**（档位区别、流程核对）：QQ `2079651488`（**请勿向任何聊天窗口发送账号密码、Session 或订单链接**；已下单订单的交付、退款与售后请直接通过 ProdClub 订单页联系平台官方客服）
- **透明披露**：本仓库为独立的开源排错工具与使用指南整理，并非 OpenAI 或 ProdClub 官方仓库。文中部分入口包含邀请参数（`E6Q49F`），通过入口下单可能产生推广收益；所有价格、交付规则与售后服务均以 ProdClub 实时订单页为准。
