# Coding Conventions

## Languages and Configuration

- TypeScript for canvas-server and draft-renderer (strict mode, ESM)
- Python 3.10+ for canvas-harness, typed with `typing` module

## General Rules

- No magic numbers — ports, timeouts, and paths come from config or constants files
- All child processes managed with explicit PID tracking and SIGTERM cleanup
- Log to stderr in development; write structured JSON logs to `.collabdraft/logs/` in session mode
- All servers bind to localhost only — no external network exposure

## Testing Standards

- All P0 canvas-harness commands must have both unit and E2E tests before a phase is considered complete
- Unit tests must not require a live canvas-server (mock HTTP responses)
- E2E tests must verify actual round-trips: create shape → verify exists via list → update → verify update → delete → verify gone
- Test hooks by verifying stdout format with a mock awareness endpoint
- Run E2E tests with `CANVAS_TEST_LIVE=1 pytest tests/test_e2e.py`

## Common Pitfalls

- **tldraw store mutations must use `editor.store.put()` inside a transaction** — direct document manipulation bypasses sync and won't propagate to clients
- **Yjs awareness is ephemeral** — does not persist across server restarts; Claude's presence record must be re-injected on every start
- **UserPromptSubmit hook stdout goes to Claude's context** — keep the context block concise to avoid wasting context window
- **Agent Teams teammate has no canvas awareness** — the conversation agent must relay canvas state to the teammate explicitly
- **Port conflicts** — check if the port is in use before starting; fail fast with a clear error rather than binding to a random port
