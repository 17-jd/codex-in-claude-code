#!/usr/bin/env pwsh
# Remove the "codex-in-claude-code" integration on Windows.
$ErrorActionPreference = 'SilentlyContinue'

$cmdFile = Join-Path $env:USERPROFILE ".claude\commands\codex.md"
if (Test-Path $cmdFile) { Remove-Item $cmdFile -Force; Write-Host "Removed slash command: $cmdFile" }
else { Write-Host "Slash command not present." }

cmd /c "claude mcp remove codex -s user >NUL 2>NUL"
Write-Host "Removed Codex MCP server (if it was registered)."
Write-Host "Done. Restart Claude Code to fully unload."
