# 圆桌会议（advisor-debate）安装脚本 - Windows / PowerShell
# 用法：在仓库根目录执行 .\install.ps1
$ErrorActionPreference = 'Stop'

$root   = Split-Path -Parent $MyInvocation.MyCommand.Path
$zcode  = Join-Path $env:USERPROFILE '.zcode'
$stamp  = Get-Date -Format 'yyyyMMdd-HHmmss'

Write-Host "安装到 $zcode" -ForegroundColor Cyan

function Install-Item {
    param([string]$Source, [string]$Target)

    $dir = Split-Path -Parent $Target
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    if (Test-Path $Target) {
        Copy-Item $Target "$Target.bak-$stamp"
        Write-Host "  已备份: $Target.bak-$stamp"
    }
    Copy-Item $Source $Target -Force
    Write-Host "  已安装: $Target"
}

Install-Item (Join-Path $root 'skills\advisor-debate\SKILL.md') (Join-Path $zcode 'skills\advisor-debate\SKILL.md')

Get-ChildItem (Join-Path $root 'agents') -Filter *.md | ForEach-Object {
    Install-Item $_.FullName (Join-Path $zcode ('agents\' + $_.Name))
}

Install-Item (Join-Path $root 'commands\debate.md') (Join-Path $zcode 'commands\debate.md')

Write-Host ""
Write-Host "完成。重启 CLI 后可用 /debate 触发。" -ForegroundColor Green
