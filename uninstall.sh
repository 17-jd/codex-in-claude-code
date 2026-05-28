#!/usr/bin/env bash
# Remove the "codex-in-claude-code" integration on macOS / Linux.
set -uo pipefail

CMD_FILE="$HOME/.claude/commands/codex.md"
if [ -f "$CMD_FILE" ]; then rm -f "$CMD_FILE"; echo "Removed slash command: $CMD_FILE"; else echo "Slash command not present."; fi

claude mcp remove codex -s user >/dev/null 2>&1 || true
echo "Removed Codex MCP server (if it was registered)."
echo "Done. Restart Claude Code to fully unload."
