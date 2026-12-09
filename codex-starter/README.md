# Codex CLI Starter Templates

开箱即用的 Codex CLI 配置文件与项目协作规范模板，配合 ChatGPT Plus / Pro 订阅直连使用（无需额外充 API 余额）。

## 文件说明

| 文件 | 用途 | 放置位置 |
| :--- | :--- | :--- |
| [`config.example.toml`](config.example.toml) | 干净的官方订阅直连配置，避免第三方中转站残留冲突 | `~/.codex/config.toml` |
| [`AGENTS.example.md`](AGENTS.example.md) | 高质量项目指令模板，让 Codex 在改代码前先读规范、跑测试 | 项目根目录 `AGENTS.md` |

## 3 分钟快速上手

### 1. 安装 Codex CLI

```bash
# macOS / Linux 官方脚本
curl -fsSL https://chatgpt.com/codex/install.sh | sh

# 或使用 npm（需 Node.js）
npm install -g @openai/codex

# 或 macOS Homebrew
brew install --cask codex
```

验证安装：

```bash
codex --version
```

### 2. 登录前先跑一遍环境自检

```bash
bash ../tools/codex-doctor.sh
```

如果之前用过第三方中转站，先清理掉 shell 中的 `OPENAI_API_KEY` 与 `OPENAI_BASE_URL`，再执行：

```bash
codex logout
codex
```

首次启动时选择 **`Sign in with ChatGPT`**，浏览器完成授权后，在交互界面输入 `/status` 即可查看当前套餐与 5 小时 / 周剩余额度。

### 3. SSH 远程服务器（无图形界面）登录

```bash
codex login --device-auth
```

终端会给出一个短链与一次性设备码，在本地电脑浏览器打开并确认授权即可。

> 更多安装报错、美国 `+1` 接码与限额说明见 [`../docs/codex-cli.md`](../docs/codex-cli.md)。
