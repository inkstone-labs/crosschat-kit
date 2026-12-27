# 02 · 接 Discord

## 一、拿 Bot Token（5 分钟）

```
1. 打开 https://discord.com/developers/applications
2. New Application → 起个名字 → Create
3. 左侧 Bot → Add Bot → Reset Token → 复制（只显示一次）
4. 同一页往下：Privileged Gateway Intents 三个开关全部打开
   · Presence Intent
   · Server Members Intent
   · Message Content Intent   ← 这个不开，机器人「在线但听不见」
5. 左侧 OAuth2 → URL Generator：
   Scopes 勾 bot；Bot Permissions 勾 Send Messages / Read Message History / Attach Files
6. 复制生成的 URL，浏览器打开，把 Bot 邀请进你的服务器
```

## 二、填进配置

跑 `一键安装.ps1` 时选「接 Discord」，把 token 粘进记事本；或者手动：

```powershell
$py = "D:\AstrBotKit\uv\tools\astrbot\Scripts\python.exe"
& $py -X utf8 lib\astr_config.py add-discord `
    --dir D:\AstrBotKit --token-file D:\AstrBotKit\private\discord-token.txt `
    --proxy http://127.0.0.1:1081
```

## 三、Discord 必须走代理

国内直连 Discord 的网关是不通的，**不填代理会一直卡在登录**。日志里表现为：

```
logging in using static token
（然后没有下文）
```

填上 `discord_proxy` 之后正常会看到：

```
Loading IM platform adapter discord(...) ...
logging in using static token
Shard ID None has sent the IDENTIFY payload.
```

## 四、频道里怎么让它回话

| 情况 | 做法 |
|---|---|
| 想让它只认你 | 后台 → 配置 → 白名单，填你的 Discord 用户 ID |
| 想让它只在某个频道回 | Discord 频道权限里只给这个频道发消息权限 |
| @ 它没反应 | 先看 Message Content Intent 开没开；再看日志有没有收到事件 |
| 它一直不说话 | 后台 → 平台 → 确认平台是 enable 状态 |
