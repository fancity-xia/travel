<#
  部署脚本：把本站点静态文件同步上传到 腾讯云 CloudBase 静态托管。
  适用：纯静态文件、无构建流程（本项目正是如此）。文件上传到静态托管根目录，默认首页 index.html。
  前置：
    1. 已注册腾讯云账号并实名认证
    2. 已在 云开发 CloudBase 创建环境（推荐按量计费，有免费额度），记下 <环境ID>
    3. 本机已安装 Node.js ≥ 16 与 npm（可通过  node -v 查看）
  用法：
    npm i -g @cloudbase/cli
    tcb login                 # 首次登录（支持微信扫码）
    .\deploy-cloudbase.ps1 -EnvId <你的环境ID>
  之后更新内容，重跑本脚本即可。
#>
param(
  [Parameter(Mandatory=$true)][string]$EnvId,
  [string]$Source = $PSScriptRoot
)
$ErrorActionPreference = "Stop"

# 1) 检查 tcb 命令
if (-not (Get-Command tcb -ErrorAction SilentlyContinue)) {
  Write-Host "未找到 tcb（CloudBase CLI）。请先执行：" -ForegroundColor Yellow
  Write-Host "   npm i -g @cloudbase/cli"
  Write-Host "然后重新运行本脚本。"
  exit 1
}

# 2) 构建干净的暂存目录（排除 .git、脚本、readme、vercel 配置等非站点内容）
$stage = Join-Path $env:TEMP "trip-cloudbase-stage"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage -Force | Out-Null
$srcFull = (Resolve-Path $Source).Path

& robocopy $srcFull $stage /E `
  /XD .git $env:TEMP `
  /XF deploy-obs.ps1 deploy-cloudbase.ps1 .gitignore README.md vercel.json 2>$null | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy 复制失败（退出码 $LASTEXITCODE）" }

# 3) 上传到静态托管根目录
Write-Host "==> 上传到 CloudBase 静态托管，环境：$EnvId"
tcb hosting deploy $stage -e $EnvId
if ($LASTEXITCODE -ne 0) { throw "tcb hosting deploy 失败" }

Write-Host ""
Write-Host "部署完成。访问地址见下方（或登录 云开发控制台 > 静态网站托管 查看）："
Write-Host "   https://$EnvId.tcloudbaseapp.com"