#Requires -Version 5.1
<#
.SYNOPSIS
    安装 kai-align-first 技能到 DeepSeek Harness。

.DESCRIPTION
    默认安装到用户级目录（~/.dsh/skills/），对所有工作区生效。
    加 -Project 则安装到当前目录的项目级技能目录。

.PARAMETER Project
    安装到当前工作区的 .dsh/skills/ 而非用户级目录。

.PARAMETER Force
    目标已存在时覆盖。

.EXAMPLE
    pwsh -File .\scripts\install.ps1
    pwsh -File .\scripts\install.ps1 -Project
#>
[CmdletBinding()]
param(
    [switch]$Project,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$skillName = 'kai-align-first'
$source = Join-Path $PSScriptRoot '..\SKILL.md'

if (-not (Test-Path $source)) {
    throw "找不到 SKILL.md: $source （请在仓库根目录运行此脚本）"
}

if ($Project) {
    $targetDir = Join-Path (Get-Location) ".dsh\skills\$skillName"
    $scope = '项目级（仅当前工作区）'
} else {
    $targetDir = Join-Path $env:USERPROFILE ".dsh\skills\$skillName"
    $scope = '用户级（所有工作区）'
}

$target = Join-Path $targetDir 'SKILL.md'

if ((Test-Path $target) -and -not $Force) {
    Write-Host "已存在: $target" -ForegroundColor Yellow
    Write-Host "加 -Force 覆盖，或先备份。" -ForegroundColor Yellow
    exit 1
}

New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
Copy-Item $source $target -Force

Write-Host ""
Write-Host "✓ 已安装 $skillName（$scope）" -ForegroundColor Green
Write-Host "  $target"
Write-Host ""
Write-Host "不用重启，技能目录热加载。"
Write-Host "触发方式：在消息里写「用 $skillName」，或让它自动匹配。"
Write-Host ""
