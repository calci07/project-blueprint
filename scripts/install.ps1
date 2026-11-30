# Install project-blueprint on Windows (PowerShell 5.1+ / PowerShell 7+).
#
# One-liner (from repo root after clone):
#   .\scripts\install.ps1
#
# Remote (inspect script first — recommended):
#   irm https://raw.githubusercontent.com/calci07/project-blueprint/main/scripts/install.ps1 | iex
#
# Examples:
#   .\scripts\install.ps1 -Target Antigravity -Scope Global
#   .\scripts\install.ps1 -Target Workspace -Scope Project -ProjectDir C:\dev\my-app

[CmdletBinding()]
param(
    [ValidateSet('Antigravity', 'Claude', 'Cursor', 'Codex', 'Workspace', 'AllGlobal', '')]
    [string] $Target = '',

    [ValidateSet('Global', 'Project', '')]
    [string] $Scope = '',

    [string] $ProjectDir = '',

    [string] $RepoUrl = 'https://github.com/calci07/project-blueprint.git',
    [string] $Branch = 'main'
)

$SkillName = 'project-blueprint'
$ErrorActionPreference = 'Stop'

function Write-Usage {
    @"

project-blueprint installer (Windows)

  .\scripts\install.ps1 [-Target Antigravity|Claude|Cursor|Codex|Workspace|AllGlobal] [-Scope Global|Project]

Global paths:
  Antigravity  $env:USERPROFILE\.gemini\config\skills\project-blueprint
  Claude       $env:USERPROFILE\.claude\skills\project-blueprint
  Cursor       $env:USERPROFILE\.cursor\skills\project-blueprint
  Codex        $env:USERPROFILE\.codex\skills\project-blueprint

Project path:
  Workspace    <repo>\.agents\skills\project-blueprint

"@
}

function Ensure-Git {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        throw "git is not on PATH. Install Git for Windows: https://git-scm.com/download/win"
    }
}

function Clone-OrUpdate {
    param([string] $Dest)

    $parent = Split-Path -Parent $Dest
    if (-not (Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    if (Test-Path (Join-Path $Dest '.git')) {
        Write-Host "Updating $Dest ..."
        Push-Location $Dest
        try {
            git fetch origin
            git checkout $Branch 2>$null
            git pull --ff-only origin $Branch 2>$null
            if ($LASTEXITCODE -ne 0) { git pull --ff-only }
        }
        finally {
            Pop-Location
        }
    }
    else {
        Write-Host "Cloning into $Dest ..."
        git clone --branch $Branch --depth 1 $RepoUrl $Dest
    }
}

function Install-One {
    param([string] $T, [string] $Sc, [string] $Proj)

    switch ($T) {
        'Antigravity' {
            if ($Sc -eq 'Project') {
                $base = if ($Proj) { $Proj } else { (Get-Location).Path }
                Clone-OrUpdate (Join-Path $base ".agents\skills\$SkillName")
            }
            else {
                Clone-OrUpdate (Join-Path $env:USERPROFILE ".gemini\config\skills\$SkillName")
            }
        }
        'Claude' {
            Clone-OrUpdate (Join-Path $env:USERPROFILE ".claude\skills\$SkillName")
        }
        'Cursor' {
            Clone-OrUpdate (Join-Path $env:USERPROFILE ".cursor\skills\$SkillName")
        }
        'Codex' {
            Clone-OrUpdate (Join-Path $env:USERPROFILE ".codex\skills\$SkillName")
        }
        'Workspace' {
            $base = if ($Proj) { $Proj } else { (Get-Location).Path }
            Clone-OrUpdate (Join-Path $base ".agents\skills\$SkillName")
        }
        default { throw "Unknown target: $T" }
    }
    Write-Host "OK: $T installed"
}

Ensure-Git

if (-not $Target) {
    Write-Host @"
Select install target:
  1) Antigravity (global)
  2) Claude (global)
  3) Cursor (global)
  4) Codex (global)
  5) This repo only (.agents\skills)
  6) All global targets
"@
    $choice = Read-Host 'Choice [1-6]'
    $Target = switch ($choice) {
        '1' { 'Antigravity' }
        '2' { 'Claude' }
        '3' { 'Cursor' }
        '4' { 'Codex' }
        '5' { 'Workspace' }
        '6' { 'AllGlobal' }
        default { throw 'Invalid choice.' }
    }
}

if (-not $Scope) {
    $Scope = if ($Target -eq 'Workspace') { 'Project' } else { 'Global' }
}

if ($Target -eq 'AllGlobal') {
    foreach ($t in @('Antigravity', 'Claude', 'Cursor', 'Codex')) {
        Install-One -T $t -Sc 'Global' -Proj $ProjectDir
    }
}
else {
    Install-One -T $Target -Sc $Scope -Proj $ProjectDir
}

Write-Host ""
Write-Host "Done. In your project, prompt: Use the project-blueprint skill to plan this repo."