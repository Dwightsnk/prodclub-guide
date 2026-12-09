# ChatGPT Plus / Pro 全档位参考价、5x/20x/50x 选购与 API 计费指南

> 核对日期：`2026-12-09`（参考价来自优惠码 `E6Q49F` 页面快照，平台服务费 `¥0`；实际金额与条款以 ProdClub 结算页实时显示为准）。
> 也可以直接访问 [**在线选型计算器 & 可充自检器**](https://prodclub.party/resources/plan-calculator/?utm_source=github&utm_medium=docs)（或双击打开离线源码 [`../tools/plan-calculator.html`](../tools/plan-calculator.html)）一键测算最适合你的档位。

---

## 一、最新全档位参考价格对照

| 档位 | 官方标价 | ProdClub 优惠参考价 | 折合日均 | 5 小时短窗口限额 | Codex 周额度 | 开通方式 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **ChatGPT Plus** | $20 / 月 | **¥126.88 / 月** | 约 ¥4.2 | 有（短窗口可能触发暂停） | 1x 基准 | 自有账号直充（免卡密） |
| **ChatGPT Pro 5x**（Pro 100） | $100 / 月 | **¥683.90 / 月** | 约 ¥22.8 | **无 5 小时限额** | 约 5 倍 Plus | 自有账号直充（免卡密） |
| **ChatGPT Pro 20x**（Pro 200） | $200 / 月 | **¥1,109 / 月** | 约 ¥37.0 | **无 5 小时限额** | 约 20 倍 Plus | 自有账号直充（免卡密） |
| **ChatGPT Pro 50x**（Pro 500） | $500 / 月 | **¥3,449 / 月** | 约 ¥115.0 | **无 5 小时限额** | 约 50 倍 Plus | 自有账号直充（免卡密） |
| **Codex 美国 +1 接码** | — | **¥16.50 / 份** | — | — | 有效期 21–30 天 | 仅收 OpenAI 短信验证码 |

> 查看实时报价入口：[ProdClub 优惠入口（`E6Q49F`）](https://prodclub.ai/r/E6Q49F)

---

## 二、Plus vs Pro 5x / 20x / 50x：到底该选哪一档？

**核心结论：三个 Pro 档位的功能底座几乎一致，真正拉开差距的是「取消 5 小时短窗口限制」和「周额度倍率（5x / 20x / 50x）」。**

### 什么时候没必要升 Pro，继续用 Plus 就够了？
- 每天以写作、翻译、查资料、轻中度代码问答为主；
- 偶尔周末赶大任务撞一次限额，等几小时重置可以接受。

### 出现以下任意 2 个信号时，升级 Pro 5x 才真正回本：
1. **每周触发 3 次以上 Plus 的 5 小时短窗口暂停**：哪怕周额度还剩一半，短窗口见底也会直接打断思路；
2. **把 Codex CLI 当作全天主力开发工具**：连续多文件重构、跑测试、代码审查，Plus 的 1x 基准通常撑不过 3 天；
3. **重度长上下文 / Deep Research 需求**：处理长篇论文、整份财报或复杂架构分析；
4. **高频加购重置或额外 Credits 已逼近月差价**（Plus 到 Pro 5x 月差价约 ¥557）。

### 三个 Pro 档位定位速查
- **Pro 5x（¥683.90/月）—— 个人重度用户的甜蜜点**：拿到完整 Pro 推理能力 + 无 5 小时限额 + 5 倍周额度，90% 从 Plus 升级上来的开发者和研究者都够用。
- **Pro 20x（¥1,109/月）—— 单位额度性价比最高**：从 5x 升到 20x，额度翻了 **4 倍**，而月费只贵了 **¥425.10**（约 1.6 倍）。如果你用 5x 经常在周四、周五就把周额度打空，直接上 20x 最省心。
- **Pro 50x（¥3,449/月）—— 极限高并发**：面向全天候多仓库并发 Agent 或大规模自动化迁移的极少数用户，普通个人建议先用 5x / 20x 跑满一周看 `/status` 真实消耗再决定。

---

## 三、自有账号直充 vs 成品号 vs 多人合租

| 对比维度 | 自有账号直充（免卡密） | 成品号 | 多人合租 / 镜像站 |
| :--- | :--- | :--- | :--- |
| **账号归属** | **直接充到你自己的账号** | 卖家提供的陌生新号 | 多人共用一个账号 |
| **聊天记录与配置** | 原有对话、Memory、自定义指令完整保留 | 每次换号都要重头来，且存在原注册人找回风险 | 隐私与记录可能互相可见 |
| **稳定性与风控** | 个人独享额度，正常使用稳定 | 依赖来源，黑卡注册易封号 | 一人违规易连坐整号，高峰期抢额度 |
| **续费方式** | 到期仍可用原号续费，无迁移成本 | 到期常需再换新号 | 换车频繁，稳定性差 |

---

## 四、常见误区：ChatGPT 订阅 ≠ OpenAI API 余额

- **ChatGPT Plus / Pro 订阅**：用于网页端、桌面/手机 App 以及支持 **`Sign in with ChatGPT`** 登录的 Codex CLI，消耗套餐内的周期额度（5 小时窗口 / 周额度）。
- **OpenAI API Key**：在 OpenAI Platform 单独按 Token 充值扣费，**ChatGPT Plus 不包含 API 余额**。
- 如果你是给自己的程序/后端接入 OpenAI API，请不要误买 ChatGPT 网页订阅；如果你是在终端用官方 Codex CLI 写代码，直接用 Plus / Pro 订阅登录即可，**不需要另充 API 余额**。

---

## 五、延伸阅读（在线深度指南）

- [ChatGPT Pro 5x、20x、50x 怎么选？官方 $100 / $200 / $500 档区别与升级时机](https://prodclub.party/guides/chatgpt-pro-tiers/?utm_source=github&utm_medium=docs)
- [ProdClub 代充多少钱？和成品号、合租差在哪](https://prodclub.party/guides/topup-price/?utm_source=github&utm_medium=docs)
- [ChatGPT 各套餐功能一览：Free、Go、Plus、Pro 与机构版](https://prodclub.party/guides/chatgpt-plus-pro/?utm_source=github&utm_medium=docs)
- [ChatGPT Plus 包含 API 额度吗？订阅与 API 区别](https://prodclub.party/guides/chatgpt-plus-api/?utm_source=github&utm_medium=docs)
