# codex-in-claude-code

Use **[OpenAI Codex](https://github.com/openai/codex)** from inside **[Claude Code](https://www.anthropic.com/claude-code)**.

This is a tiny integration kit that lets Claude Code delegate coding tasks to the Codex CLI. It wires Codex in **three** complementary ways:

1. **`/codex <task>`** — a slash command that runs Codex non-interactively and reports back. Works in every project.
2. **Codex as an MCP server** — registers `codex mcp-server` so Claude Code can call Codex as a native tool.
3. **Direct** — just ask Claude *"use Codex to …"* and it shells out to `codex exec`.

> Tested on Windows 11 with `codex-cli 0.128.0` and Claude Code `2.1.x`. macOS/Linux scripts included.

---

## Prerequisites

| Tool | Check | Install |
|------|-------|---------|
| OpenAI Codex CLI | `codex --version` | `npm install -g @openai/codex` |
| Claude Code CLI | `claude --version` | [Install Claude Code](https://docs.claude.com/en/docs/claude-code) |
| Codex auth | `codex login` | Sign in with ChatGPT or set an API key |

Node.js 18+ is required for the Codex npm package.

---

## Install

Clone the repo and run the installer for your OS.

**Windows (PowerShell):**
```powershell
git clone https://github.com/17-jd/codex-in-claude-code.git
cd codex-in-claude-code
./install.ps1
```

**macOS / Linux (bash):**
```bash
git clone https://github.com/17-jd/codex-in-claude-code.git
cd codex-in-claude-code
chmod +x install.sh && ./install.sh
```

The installer:
- copies `commands/codex.md` → `~/.claude/commands/codex.md` (user scope), and
- registers the Codex MCP server: `claude mcp add --scope user codex -- <codex mcp-server>`.

**Restart Claude Code** afterward so the new slash command and MCP tools load.

---

## Usage

### 1) `/codex` slash command
```
/codex review this repo for missing error handling
/codex write a Python script that renames files by modified date --write
```
- Defaults to a **read-only** Codex run (safe: analysis, Q&A, review).
- Append **`--write`** to allow Codex to create/edit files (`--sandbox workspace-write`).

### 2) MCP server
After restarting Claude Code, `claude mcp get codex` shows `✓ Connected` and Claude can call Codex as a tool automatically.

### 3) Direct (no setup beyond the CLIs)
Tell Claude *"use Codex to refactor X"*. Under the hood it runs:
```powershell
"<your task>" | codex exec --skip-git-repo-check --color never -s read-only -o "$env:TEMP\codex_last.md"
Get-Content "$env:TEMP\codex_last.md" -Raw
```

---

## Flags & options cheat-sheet

| Need | Flag |
|------|------|
| Non-interactive run | `codex exec` (alias `codex e`) |
| Run outside a git repo | `--skip-git-repo-check` |
| Sandbox level | `-s read-only` \| `-s workspace-write` \| `-s danger-full-access` |
| Capture only the final answer | `-o <file>` |
| Target a directory | `-C "<dir>"` |
| Choose a model | `-m <model>` |
| Machine-readable events | `--json` |
| Don't persist a session | `--ephemeral` |
| MCP **server** mode (stdio) | `codex mcp-server` |

> ⚠️ **Pass the prompt on stdin, not as an argument.** If you give the prompt as an argument while stdin is an open pipe (as automation harnesses do), `codex exec` hangs on *"Reading additional input from stdin..."*. Pipe the prompt instead.
>
> ℹ️ `codex mcp-server` is the server. `codex mcp` is unrelated — it manages Codex's *own* external MCP servers.

---

## How it works

```
You ──▶ Claude Code ──▶ /codex command ─┐
                                        ├─▶  codex exec  ──▶  Codex model ──▶ result
        Claude Code ──(MCP)──▶ codex mcp-server ─┘
```

Both paths use your existing, authenticated Codex CLI. Nothing here stores credentials.

---

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `codex exec` hangs on "Reading additional input from stdin..." | Pipe the prompt on stdin; don't pass it as an argument with an open stdin pipe. |
| "not inside a trusted directory / git repo" | Add `--skip-git-repo-check`. |
| Codex says it's not authenticated | Run `codex login`. |
| MCP shows not connected on Windows | Ensure it was added as `cmd /c codex mcp-server` (the installer does this). |
| `/codex` not in the menu | Restart Claude Code so it reloads `~/.claude/commands`. |

---

## Uninstall

**Windows:** `./uninstall.ps1`  **macOS/Linux:** `./uninstall.sh`

Or manually:
```bash
claude mcp remove codex -s user
rm ~/.claude/commands/codex.md
```

---

## License

MIT — see [LICENSE](LICENSE).
