# CollabDraft — Claude Code Instructions

## What This Project Is

CollabDraft is a Claude Code skill system that enables bidirectional, visually-grounded planning sessions. Read `docs/PRODUCT_BRIEF.md` for context before starting any implementation work.

## Where to Start

**Always begin with the roadmap.** Read `docs/ROADMAP.md` first. Implement phases in order. Do not start Phase 2 until Phase 1 acceptance criteria are met.

**Understand the architecture before writing code.** Read `docs/ARCHITECTURE.md`. The component decisions section explains *why* specific technology choices were made — don't substitute alternatives without strong reason.

**Requirements are the specification.** `docs/REQUIREMENTS.md` is the authoritative list of what to build. Each requirement has a priority (P0/P1/P2) and phase. P0 requirements in the current phase are non-negotiable.

## Project Structure

```
packages/
  canvas-server/      Node.js + Express + tldraw sync server
  canvas-harness/     Python + Click CLI harness (canvas-ctl binary)
  draft-renderer/     Node.js file-watching markdown renderer
  skills/
    brainstorm.md     /brainstorm slash command skill
    plan.md           /plan alias skill
    agents/
      working-draft.md  Agent Teams teammate definition
    hooks/
      user-prompt-submit.sh    Awareness context injection
      post-tool-use.sh         Spec change detection
```

## Key Implementation Notes

### canvas-server

- Uses tldraw's sync packages: `@tldraw/sync` for the Yjs document server, not a custom Yjs setup
- Claude's NPC presence is injected as a `TLInstancePresence` record on server startup with a fixed user ID (`claude-npc`) and distinct color
- The REST API wraps tldraw store mutations — use `editor.store.put()` and `editor.store.delete()` patterns
- Awareness data comes from the Yjs awareness CRDT (`provider.awareness.getStates()`), not the tldraw document

### canvas-harness

- Follow the CLI-Anything methodology exactly: Click CLI, `--json` flag on every command, `--help` fully populated, REPL mode via `canvas-ctl` with no subcommand
- Base URL from `CANVAS_SERVER_URL` env var; default `http://localhost:3000`
- All HTTP errors surface as non-zero exit codes with JSON error bodies when `--json` is set
- Test structure: `tests/test_core.py` (unit, no live server), `tests/test_e2e.py` (requires live canvas-server)
- Run E2E tests with `CANVAS_TEST_LIVE=1 pytest tests/test_e2e.py`

### working-draft.md (Agent Teams teammate)

The teammate's system prompt must include:
1. The structured spec schema it owns (sections and their purposes)
2. The inline update protocol: conversation agent sends structured diffs, teammate echoes one-line summaries
3. The decision log format (timestamp, decision, rationale, alternatives)
4. Instruction to never rewrite sections wholesale — only targeted edits to preserve diff legibility

### UserPromptSubmit Hook

The hook script must:
1. Check for `.collabdraft/session.json` existence — exit 0 immediately if not present
2. Call `canvas-ctl awareness get --json 2>/dev/null` — exit 0 if this fails (server may not be running in Phase 1)
3. Format the awareness state as the `[Canvas context]` block (see Architecture doc)
4. Output the block to stdout — Claude Code's `UserPromptSubmit` hook prepends stdout to the user's prompt

### Brainstorm Skill

The skill file (`skills/brainstorm.md`) must:
1. Check for Agent Teams availability (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS`)
2. Start canvas-server and draft-renderer as background processes (Phase 2+), capturing PIDs
3. Include the complete agent briefing as a multi-line section: topic, active tools, canvas-ctl reference, awareness format, working-draft communication protocol
4. Be written so the conversation agent, after reading it, knows exactly what tools are available and how to use them without additional explanation

## Testing Standards

- All P0 canvas-harness commands must have both unit and E2E tests before the phase is considered complete
- Unit tests must not require a live canvas-server (mock HTTP responses)
- E2E tests must verify actual round-trips: create shape → verify it exists via list command → update → verify update → delete → verify gone
- Test the hook by verifying the stdout format with a mock awareness endpoint

## Coding Conventions

- TypeScript for canvas-server and draft-renderer (strict mode, ESM)
- Python 3.10+ for canvas-harness, typed with `typing` module
- No magic numbers — ports, timeouts, and paths come from config or constants files
- All child processes managed with explicit PID tracking and SIGTERM cleanup
- Log to stderr in development; write structured JSON logs to `.collabdraft/logs/` in session mode

## Common Pitfalls

- **tldraw store mutations must happen via `editor.store.put()` inside a transaction** — direct document manipulation bypasses the sync layer and won't propagate to clients
- **Yjs awareness is ephemeral** — it does not persist across server restarts; Claude's presence record must be re-injected on every server start
- **UserPromptSubmit hook stdout goes to Claude's context** — keep the context block concise; verbose output wastes context window
- **Agent Teams teammate has no awareness of the canvas** — the conversation agent must relay canvas state to the teammate explicitly when it's relevant to a spec update
- **Port conflicts** — always check if the port is in use before starting; fail fast with a clear error rather than binding to a random port silently
