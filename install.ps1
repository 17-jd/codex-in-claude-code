#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Install the "codex-in-claude-code" integration on Windows.
.DESCRIPTION
    - Verifies the Codex CLI and Claude Code CLI are installed.
    - Installs the /codex slash command into ~/.claude/commands.
    - Registers Codex as an MCP server for Claude Code (user scope).
.PARAMETER Force
    Re-register the MCP server even if it already exists.
#>
[CmdletBinding()]
param([switch]$Force)

$ErrorActionPreference = 'Stop'

function Test-HasCommand($name) { return [bool](Get-Command $name -ErrorAction Ignore) }

Write-Host "==> Checking prerequisites..." -ForegroundColor Cyan
if (-not (Test-HasCommand 'codex'))  { Write-Error "Codex CLI not found. Install with: npm install -g @openai/codex" }
if (-not (Test-HasCommand 'claude')) { Write-Error "Claude Code CLI not found. Install Claude Code first." }
Write-Host ("    codex : " + (Get-Command codex).Source)
Write-Host ("    claude: " + (Get-Command claude).Source)

# 1) Slash command
$cmdDir = Join-Path $env:USERPROFILE ".claude\commands"
if (-not (Test-Path $cmdDir)) { New-Item -ItemType Directory -Path $cmdDir -Force | Out-Null }
$src = Join-Path $PSScriptRoot "commands\codex.md"
$dst = Join-Path $cmdDir "codex.md"
Copy-Item $src $dst -Force
Write-Host "==> Installed slash command -> $dst" -ForegroundColor Green

# 2) MCP server (user scope), idempotent.
#    Use cmd.exe for the existence check so PowerShell never wraps native stderr.
cmd /c "claude mcp get codex >NUL 2>NUL"
$exists = ($LASTEXITCODE -eq 0)
if ($exists -and -not $Force) {
    Write-Host "==> MCP server 'codex' already registered (use -Force to re-add)." -ForegroundColor Yellow
} else {
    if ($exists) { cmd /c "claude mcp remove codex -s user >NUL 2>NUL" }
    claude mcp add --scope user codex -- cmd /c codex mcp-server
    if ($LASTEXITCODE -ne 0) { Write-Error "Failed to register the Codex MCP server (exit $LASTEXITCODE)." }
    Write-Host "==> Registered Codex MCP server (user scope)." -ForegroundColor Green
}

Write-Host ""
Write-Host "Done. Restart Claude Code, then run:  /codex <task>" -ForegroundColor Cyan
