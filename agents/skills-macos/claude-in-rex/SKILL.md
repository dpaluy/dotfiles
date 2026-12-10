---
name: claude-in-rex
description: Start and supervise an interactive Claude Code session in a new Rex window when the user asks to implement a task "with claude".
---

# Claude in Rex

## Start

1. Create the task worktree with `wt switch --create <branch>`.
2. Pick a session ID with `uuidgen | tr A-Z a-z`.
3. Use the rex skill to open a new Rex window in that worktree running interactive `cly --session-id <id> "<task prompt>"`. `cly` is `claude --dangerously-skip-permissions`.
4. Never substitute headless `claude --print` or a subagent.

## Watch

- Track completion through that session's transcript under `~/.claude/projects/`.
- In Pi, watch each session with its own command call started from your main session with the `subagents` tool (`subagents({ command: [...] })`): one call per task, never a combined `tasks` run, never an LLM agent. Its exit wakes your session. The CLI `pi-durable-subagents run` does not send your session a completion notice.
- When woken, act in the same turn: review the result, start the next step (CI, merge, next task), and keep the planned number of implementation sessions running.

## CI

- Do not wait for a low load average. Run the full suite under the machine lease, which serializes heavy commands across parallel sessions: `~/.pi/durable-subagents/bin/pi-durable-subagents hold machine -- <ci command>`.
- Retry the full run up to 3 times.
