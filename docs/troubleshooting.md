# ChatGPT 防降智、Codex 5 次重连与信用卡被拒排错手册

> 遇到问题先运行本仓库自带的一键本地自检脚本（纯只读，不碰密码和 Session，默认隐藏真实公网 IP）：
> ```bash
> # macOS / Linux（带出口 IP 时区自动比对）
> bash tools/codex-doctor.sh --ip-check
> ```
> ```powershell
> # Windows PowerShell 5.1 / 7+
> powershell -ExecutionPolicy Bypass -File tools\codex-doctor.ps1 -IpCheck
> ```

---

## 一、新号防风控养号清单（订阅前必看）

很多用户刚注册完 ChatGPT 账号立刻开 Plus / Pro，结果很快遇到响应变笨（降智）或高频验证码。按下面 4 条准备，能大幅降低风控概率：

1. **避免不稳定的第三方登录方式**：如果 Google 账号本身登录环境不稳定，优先使用稳定可控的独立邮箱注册 ChatGPT。
2. **先绑定 2FA（双重验证）**：在 ChatGPT 安全设置里开启基于 Authenticator App 的 MFA/2FA，显著提升账号可信度。
3. **对齐系统时区与出口节点地区**：避免「电脑系统是北京时间 UTC+8，但浏览器 IP 在美西/欧洲」这种明显指纹矛盾；使用 `bash tools/codex-doctor.sh` 可一键检查当前时区状态。
4. **先免费版正常使用 3–7 天再订阅**：新号先日常问答用几天，保持固定干净的节点环境，不要刚注册完 5 分钟就立刻大额订阅 Pro。

---

## 二、ChatGPT 降智自测与解决顺序

当你感觉模型突然回答极短、拒绝调用工具/搜索、代码能力明显下滑或频繁跳出验证挑战时，按以下顺序逐项排查：

### 第 1 步：检查网络与指纹一致性
- 开启代理客户端的 **虚拟网卡模式（TUN）**，避免浏览器 WebRTC / DNS 泄露本地真实 IP；
- 尽量使用**相对固定的住宅/干净原生节点**，避免免费公共万人骑节点，也不要一小时内跨 4–5 个国家频繁切换；
- 调整电脑系统时区与常用节点所在地区一致。

### 第 2 步：账号安全加固与静置观察
- 如果还没开 **2FA**，立刻绑定；
- 排查是否有浏览器插件在后台高频轮询接口或注入脚本，尝试用**无痕窗口（禁用扩展）**对比测试；
- 完成上述调整后，保持稳定节点**静置 2–5 天**，多数轻度 IP 信任分下降会自动恢复。

### 第 3 步：如果仍未恢复——联系 OpenAI 官方人工客服
- 在 `help.openai.com` 右下角发起工单时，先明确说明你遇到的是账号访问/降级异常，耐心按流程转接**人工支持（Human Agent）**，客观描述自己的正常使用场景与已开启 2FA 的情况，通常比反复折腾本地环境更有效。

---

## 三、Codex CLI 报错 `Reconnecting 5/5` 排查顺序

在终端运行 Codex CLI 时，如果卡在 `Reconnecting 1/5 ... 5/5` 或反复断连，90% 是终端网络链路或残留配置导致：

1. **先跑自检脚本定位元凶**：
   ```bash
   bash tools/codex-doctor.sh
   ```
2. **清理残留的中转站环境变量（最常见！）**：
   之前配过第三方 API 中转站时，`~/.zshrc` 或 `~/.bashrc` 里往往残留了 `OPENAI_BASE_URL` / `OPENAI_API_KEY`，或者 `~/.codex/config.toml` 里写死了 `base_url`。清理掉之后执行：
   ```bash
   unset OPENAI_BASE_URL OPENAI_API_BASE OPENAI_API_KEY
   codex logout
   codex
   ```
3. **开启虚拟网卡（TUN）模式**：
   很多代理软件的「系统代理」只接管浏览器 HTTP 流量，不接管终端的流式长连接（SSE / WebSocket）。开启 **TUN 模式** 或在终端显式配置 `HTTPS_PROXY` 后通常立刻恢复。
4. **切换节点协议与地区**：
   部分节点的流式连接会被中间链路中断或触发 Cloudflare 拦截，更换一条延迟稳、支持长连接的节点重试。
5. **检查 OpenAI 官方服务状态**：
   如果同一时间网页端也在报错，先去 [status.openai.com](https://status.openai.com/) 确认是否是 OpenAI 官方接口抖动。

---

## 四、国内开通 ChatGPT Plus 信用卡被拒常见原因

如果你曾尝试自己在官网绑卡但一直提示 *Your card has been declined*，常见原因分为三类：

| 报错诱因 | 具体表现 | 解决思路 |
| :--- | :--- | :--- |
| **发卡行限制** | 国内双币/全币卡或部分虚拟卡被 OpenAI / Stripe 直接拒付 | 换用支持 Stripe 定期扣款的境外实体卡，或改用支持支付宝的自有账号直充 |
| **账单地址与节点不匹配** | 填了免税州账单地址，但当前 IP / 浏览器语言 / 时区高度冲突 | 保持干净节点与一致的账单地区信息 |
| **同卡/同设备触发上限** | 同一张卡或同一设备短时间多次失败重试，被 Stripe 临时拉黑 | 停止连续狂点重试（越试越锁），冷却或切换开通途径 |

> 延伸阅读：[国内开通 ChatGPT Plus 信用卡被拒怎么办？主流开通方式对比](https://prodclub.party/guides/chatgpt-payment-declined/?utm_source=github&utm_medium=docs)
