<#
  部署脚本：把本站点同步上传到 华为云 OBS，用于静态网站托管。
  用法（首次）：
      .\deploy-obs.ps1 -AK <AccessKey> -SK <SecretKey> [-Bucket trip-archive-2026] [-Endpoint obs.cn-south-1.myhuaweicloud.com]
  之后更新再上传，同一行命令即可（重复执行会增量同步，并从桶中删除本地已移除的文件）。
  建议：先加 -DryRun 试跑，确认无误再去掉。
#>
param(
  [Parameter(Mandatory=$true)][string]$AK,
  [Parameter(Mandatory=$true)][string]$SK,
  [string]$Bucket   = "trip-archive-2026",
  [string]$Endpoint = "obs.cn-south-1.myhuaweicloud.com",   # 华南-广州；深圳用户推荐。北京四为 obs.cn-north-4.myhuaweicloud.com
  [string]$Obsutil  = "obsutil",                             # obsutil 可执行文件；若已加入 PATH 保持默认即可
  [string]$Source   = $PSScriptRoot,
  [switch]$DryRun                                           # 试运行（不真正删除/上传差异），先跑一次核对
)
$ErrorActionPreference = "Stop"

# 1) 检查 obsutil
if (-not (Get-Command $Obsutil -ErrorAction SilentlyContinue)) {
  Write-Host "未找到 obsutil（$Obsutil）。" -ForegroundColor Yellow
  Write-Host "请先下载并解压：华为云官方 对象存储服务OBS -> 工具 -> obsutil（Windows x64 压缩包）。"
  Write-Host "参考：https://support.huaweicloud.com/utiltg-obs/obs_11_0003.html"
  Write-Host "然后把 obsutil.exe 所在目录加入 PATH，或把可执行文件完整路径传给 -Obsutil 参数。"
  exit 1
}

# 2) 配置 obsutil 对接参数
Write-Host "==> 配置 obsutil（AK 将写入本机 ~/.obsutilconfig，请注意保管）"
obsutil config -i=$AK -k=$SK -e=$Endpoint
if ($LASTEXITCODE -ne 0) { throw "obsutil config 失败" }

# 3) 构建干净的暂存目录（排除 .git、脚本、readme 等非站点文件）
$stage = Join-Path $env:TEMP "trip-archive-stage"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage -Force | Out-Null
$srcFull = (Resolve-Path $Source).Path

& robocopy $srcFull $stage /E `
  /XD .git $env:TEMP `
  /XF deploy-obs.ps1 .gitignore README.md vercel.json 2>$null | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy 复制失败（退出码 $LASTEXITCODE）" }

# 4) 列出将在桶中变化的内容（试运行）
Write-Host "==> 同步预览（DryRun=$DryRun）"
$srcUrl = ($stage -replace '\\','/')
$argsList = @("sync", "$srcUrl", "obs://$Bucket/", "-delete", "-f")
if ($DryRun) { $argsList += "-dryRun" }
obsutil @argsList
if ($LASTEXITCODE -ne 0) { throw "obsutil sync 失败" }

Write-Host ""
Write-Host "完成。访问静态网站（自动首页 index.html）："
$webEp = $Endpoint -replace '^obs\.','obs-website.'
Write-Host ("   https://{0}.{1}/" -f $Bucket, $webEp)