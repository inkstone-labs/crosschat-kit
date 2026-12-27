# CrossChat Kit · AstrBot 多平台接入套件

把同一个 AstrBot AI 助手接到 **Discord** 和 **个人微信** 的开源安装与适配代码。

> 这个仓库只保存可公开的安装脚本、适配器源码和文档，不包含任何人的账号、Token、聊天记录、记忆库、联系人、二维码、日志或个人配置。

## 包含什么

| 目录 | 内容 | 上游/来源 |
|---|---|---|
| [`discord-kit/`](discord-kit/) | Windows 下的 AstrBot × Discord 安装向导：安装 AstrBot、配置模型、接入 Discord、启动自检。直接运行 `一键安装.ps1`，无需激活码。 | 本项目原创脚本，使用开源 [AstrBot](https://github.com/AstrBotDevs/AstrBot) |
| [`wechat-native/`](wechat-native/) | AstrBot 个人微信适配器的修改版，接入 upstream 的 `agent-wechat-native` `/v1` API。 | Fork 自 [neozhu/astrbot-plugin-wechat-native](https://github.com/neozhu/astrbot-plugin-wechat-native) v0.4.25，MIT |

底层运行时、模型、AstrBot 和 `agent-wechat-native` 不在此仓库中；安装脚本会从它们各自的官方来源获取。

## ⚠️ 微信版本先读这一段

个人微信适配器依赖非官方的 `agent-wechat-native`。上游在 **2026-12-27** 发布紧急公告：有用户报告微信账号被封，维护者也确认自己的小号在相近时段被风控，原因尚未确认；**上游要求暂停安装、扫码登录并停止底层服务，等待新版确认风险解除，且严禁使用主力或重要微信号。** 小号同样有风险，只关闭 AstrBot 插件不会停止底层服务。

因此 `wechat-native/` 在此作为**可审计的代码存档/fork**保留，不应当作“现在可以安全上线”的承诺。恢复部署前先读上游最新 README 和 [Issue #50](https://github.com/neozhu/astrbot-plugin-wechat-native/issues/50)。本仓库不会代为扫码登录或保存登录状态。

## Discord 快速开始（Windows 10/11）

1. 在 [Discord Developer Portal](https://discord.com/developers/applications) 建一个自己的 Bot，取得 Bot Token；不要用个人账号 Token，不要提交 Token。
2. 打开 PowerShell，进入本仓库的 `discord-kit`：

   ```powershell
   cd discord-kit
   powershell -NoProfile -ExecutionPolicy Bypass -File .\一键安装.ps1
   ```

3. 按向导选择安装目录、模型（DeepSeek／任意 OpenAI 兼容接口／本地 Ollama）并填自己的 API Key。
4. 向导会问是否接 Discord；填你的 Bot Token 和能访问 Discord 的本机代理地址（例如 `http://127.0.0.1:1081`）。
5. 装完打开 `http://127.0.0.1:6185` 看后台（端口可在启动时改）。

安装脚本把密钥写到你选的安装目录 `private/` 下，不写入本仓库。先看 [`discord-kit/docs/01-安装.md`](discord-kit/docs/01-安装.md)、[`02-Discord.md`](discord-kit/docs/02-Discord.md)、[`04-排障.md`](discord-kit/docs/04-排障.md)。

## 微信适配器：Fork 说明

`wechat-native/` 是上游 v0.4.25 的小修改版，保留原 MIT 许可和作者署名。相较上游 v0.4.25，本 fork 的原创改动：

- 群聊自动 @ 回复只在该消息真的 @ 了机器人或引用了机器人时启用，普通接话不再自动 @ 对方。
- 微信附件库固定放在 AstrBot 的插件数据目录，不再允许通过旧 `attachments_dir` 指向任意路径；旧绑定与新路径不一致时暂停读写，不静默建新库。
- 个性化签名生成的题材、提示词与超时调整。
- 对应的文档、测试与 `AGENTS.md` 规则更新。

详细改动见 [`wechat-native/FORK_NOTES.md`](wechat-native/FORK_NOTES.md)。上游更新早已超过 v0.4.25，本 fork 不包含上游后续修复；请优先查看上游仓库的最新状态。

## 安全与隐私

- 仓库不含真实 Token、Cookie、API Key、QQ/微信/Discord ID、邮箱、真人姓名、个人路径、聊天正文、数据库、登录二维码或截图。
- 不要把 `private/`、`data/`、`config/`、`.env`、`*.db`、日志、Cookie、二维码或任何密钥提交进 Git；[`.gitignore`](.gitignore) 已覆盖常见文件。
- 需要登录凭证时，在本机单独输入或放入未跟踪的私有文件；不要通过 Issue、PR、截图或聊天把它发给别人。
- 只使用你有权操作的账号与部署环境；不要用大号绑定第三方协议适配器。Discord Token、模型 API Key 和微信登录态都按敏感凭证保管。

## 许可与归属

- 本仓库原创脚本、文档与 fork 中的新增修改：MIT，见 [`LICENSE`](LICENSE)。
- `wechat-native/` 来自 neozhu/astrbot-plugin-wechat-native，MIT，原许可见 [`wechat-native/LICENSE`](wechat-native/LICENSE)；版权归原作者及贡献者。
- AstrBot、agent-wechat-native 及其他第三方组件归各自作者；本仓库只提供安装配置与适配器修改，不打包它们或重新授权它们。详见 [`NOTICE.md`](NOTICE.md)。