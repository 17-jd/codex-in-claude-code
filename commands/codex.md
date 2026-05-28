---
description: Delegate a task to OpenAI Codex (runs `codex exec`) and report the result
argument-hint: <task for Codex>   (append --write to allow file edits)
---

Delegate the task below to **OpenAI Codex** via its non-interactive CLI (`codex exec`), then report back what it did. You are the orchestrator; Codex is the worker.

## Task
$ARGUMENTS

## How to run it
1. **Pick a sandbox.** Default to safe **read-only** (questions, analysis, code review). Switch to **workspace-write** only if the task clearly needs to create/edit files OR the user appended `--write`. If `--write` is present, strip it from the task text before sending it to Codex.
2. **Run Codex.** On Windows use the PowerShell tool; on macOS/Linux use Bash. Pass the task on **stdin** to avoid quoting problems, and capture the final answer with `-o`:

   **PowerShell (Windows):**
   ```powershell
   $task = @'
   PASTE THE TASK TEXT HERE
   '@
   $task | codex exec --skip-git-repo-check --color never -s read-only -o "$env:TEMP\codex_last.md"
   Get-Content "$env:TEMP\codex_last.md" -Raw
   ```

   **Bash (macOS/Linux):**
   ```bash
   printf '%s' "PASTE THE TASK TEXT HERE" | codex exec --skip-git-repo-check --color never -s read-only -o /tmp/codex_last.md
   cat /tmp/codex_last.md
   ```

   Useful flags: `-C "<dir>"` to point Codex at a specific project directory, `-m <model>` to choose a model, `--json` for machine-readable events, `-s workspace-write` to let it edit files.
3. **Report.** Show Codex's final answer to the user and summarize any files it created or changed. If Codex says it is not authenticated, tell the user to run `codex login`.
