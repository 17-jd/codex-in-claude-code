#!/usr/bin/env bash
# Install the "codex-in-claude-code" integration on macOS / Linux.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Checking prerequisites..."
command -v codex  >/dev/null 2>&1 || { echo "ERROR: Codex CLI not found. Install with: npm install -g @openai/codex"; exit 1; }
command -v claude >/dev/null 2>&1 || { echo "ERROR: Claude Code CLI not found. Install Claude Code first."; exit 1; }
echo "    codex : $(command -v codex)"
echo "    claude: $(command -v claude)"

# 1) Slash command
CMD_DIR="$HOME/.claude/commands"
mkdir -p "$CMD_DIR"
cp "$SCRIPT_DIR/commands/codex.md" "$CMD_DIR/codex.md"
echo "==> Installed slash command -> $CMD_DIR/codex.md"

# 2) MCP server (user scope), idempotent
FORCE="${1:-}"
if claude mcp get codex >/dev/null 2>&1 && [ "$FORCE" != "--force" ]; then
    echo "==> MCP server 'codex' already registered (pass --force to re-add)."
else
    claude mcp get codex >/dev/null 2>&1 && claude mcp remove codex -s user >/dev/null 2>&1 || true
    claude mcp add --scope user codex -- codex mcp-server
    echo "==> Registered Codex MCP server (user scope)."
fi

echo ""
echo "Done. Restart Claude Code, then run:  /codex <task>"
