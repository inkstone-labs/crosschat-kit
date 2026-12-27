# AstrBot × Discord 一键安装（Windows）
# 用法：右键 → 使用 PowerShell 运行；或 powershell -ExecutionPolicy Bypass -File 一键安装.ps1
# 加 -Plan 只打印计划，不改任何东西。
param([switch]$Plan, [string]$Dir = '', [int]$Port = 6185)
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
function Say($m){ Write-Host $m -ForegroundColor Cyan }
function Warn($m){ Write-Host $m -ForegroundColor Yellow }
function Die($m){ Write-Host $m -ForegroundColor Red; exit 1 }

Say '===== AstrBot × Discord 安装向导 ====='
if (-not $Dir) {
  $Dir = Read-Host '装到哪个文件夹？（回车用 D:\AstrBotKit）'
  if (-not $Dir) { $Dir = 'D:\AstrBotKit' }
}
Say "安装目录：$Dir"
Say "后台端口：$Port"

# 端口占用检查
$busy = (Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue)
if ($busy) { Warn "端口 $Port 已被占用（PID $($busy[0].OwningProcess)），请换一个，例如 6285"; if(-not $Plan){ $Port = [int](Read-Host '换哪个端口'); } }

Say ''
Say '[1/4] 安装 AstrBot（uv + Python 全部装进这个文件夹）'
if ($Plan) { Say "  将执行：lib\install-astrbot.ps1 -Dir $Dir -Port $Port" }
else {
  & "$here\lib\install-astrbot.ps1" -Dir $Dir -Port $Port
  if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne $null) { Warn "安装脚本返回 $LASTEXITCODE，先不退出，继续看下一步" }
}

Say '[2/4] 接一个 AI 模型'
if ($Plan) { Say '  将执行：lib\astr_config.py set-model ...' }
else {
  $menu = @('DeepSeek（官方，最省事）','任意 OpenAI 兼容接口（中转/自建/其他厂商）','本地 Ollama（不联网，需要显卡）')
  for ($i=0; $i -lt $menu.Count; $i++) { Say "  $($i+1). $($menu[$i])" }
  $sel = Read-Host '选哪个？(1/2/3)'
  if (-not $sel) { $sel = '1' }
  switch ($sel) {
    '1' { $base='https://api.deepseek.com/v1'; $model='deepseek-chat'; $needKey=$true }
    '2' { $base=Read-Host '接口地址（形如 https://xxx/v1）'; $model=Read-Host '模型名（如 gpt-4o-mini / qwen-plus）'; $needKey=$true }
    '3' { $base='http://127.0.0.1:11434/v1'; $model=(Read-Host '模型名（如 qwen2.5:7b，回车用 qwen2.5:7b）'); if(-not $model){$model='qwen2.5:7b'}; $needKey=$false }
    default { $base='https://api.deepseek.com/v1'; $model='deepseek-chat'; $needKey=$true }
  }
  $priv = Join-Path $Dir 'private'; New-Item -ItemType Directory -Force $priv | Out-Null
  $keyFile = Join-Path $priv 'model-key.txt'
  if ($needKey) {
    if (-not (Test-Path $keyFile)) { New-Item -ItemType File -Force $keyFile | Out-Null }
    Warn '接下来会打开记事本：把 API key 粘进去，保存后关掉。不会显示、不会上传。'
    Start-Process notepad $keyFile -Wait
    if ((Get-Content $keyFile -Raw).Trim().Length -lt 8) { Die 'key 是空的，先填上再重跑' }
  } else { Set-Content $keyFile '' }
  $py = Join-Path $Dir 'uv\tools\astrbot\Scripts\python.exe'
  if (-not (Test-Path $py)) { $py = 'python' }
  $proxy = Read-Host '要不要给模型请求走代理？（不需要直接回车；需要就填 http://127.0.0.1:1081）'
  & $py -X utf8 "$here\lib\astr_config.py" set-model --dir $Dir --name '主模型' --base $base --model $model --key-file $keyFile --proxy $proxy --set-default
}

Say '[3/4] 接 Discord'
if ($Plan) { Say '  将执行：lib\astr_config.py add-discord ...' }
else {
  Warn '需要先在 Discord 开发者后台建 Bot 拿 Token（docs\02-Discord.md 有逐步说明）。'
  $yes = Read-Host '现在就接 Discord 吗？(y/n，n 表示只在本机测试)'
  if ($yes -eq 'y') {
    $priv = Join-Path $Dir 'private'; New-Item -ItemType Directory -Force $priv | Out-Null
    $tokFile = Join-Path $priv 'discord-token.txt'
    if (-not (Test-Path $tokFile)) { New-Item -ItemType File -Force $tokFile | Out-Null }
    Warn '接下来打开记事本：把 Bot Token 粘进去，保存后关掉。'
    Start-Process notepad $tokFile -Wait
    $proxy2 = Read-Host 'Discord 必须走代理，填代理地址（如 http://127.0.0.1:1081）'
    if (-not $proxy2) { Die '没代理连不上 Discord，请先准备好再重跑' }
    $py = Join-Path $Dir 'uv\tools\astrbot\Scripts\python.exe'
    if (-not (Test-Path $py)) { $py = 'python' }
    & $py -X utf8 "$here\lib\astr_config.py" add-discord --dir $Dir --token-file $tokFile --proxy $proxy2
  }
}

Say '[4/4] 启动并自检'
if ($Plan) { Say '  将启动 AstrBot 并探测端口/日志'; exit 0 }
$ab = Join-Path $Dir 'uv\bin\astrbot.exe'
if (Test-Path $ab) {
  Start-Process -FilePath $ab -ArgumentList @('-p', "$Port") -WorkingDirectory (Join-Path $Dir 'astrbot') -WindowStyle Minimized
  Start-Sleep -Seconds 25
} else { Warn "没找到 $ab，请手动启动" }
$listening = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if ($listening) { Say "✓ 后台在跑：http://127.0.0.1:$Port" } else { Warn '✗ 端口没有监听，看日志：' }
$log = Join-Path $Dir 'astrbot\run.log'
if (Test-Path $log) { Get-Content $log -Tail 15 }

Say ''
Say '===== 完成 ====='
Say "1) 浏览器打开 http://127.0.0.1:$Port 看后台"
Say "2) 模型/平台清单：python lib\astr_config.py list --dir $Dir"
Say '3) 出问题看 docs\04-排障.md（10 条最常见）'