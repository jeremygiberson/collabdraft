# Hooks Implementation Guide

## UserPromptSubmit Hook

The hook script must:

1. Check for `.collabdraft/session.json` existence — exit 0 immediately if not present
2. Call `canvas-ctl awareness get --json 2>/dev/null` — exit 0 if this fails (server may not be running in Phase 1)
3. Format the awareness state as the `[Canvas context]` block (see [SSE awareness bridge decision](../decisions/2026-03-12-sse-awareness-bridge.md) for format)
4. Output the block to stdout — Claude Code's `UserPromptSubmit` hook prepends stdout to the user's prompt

## PostToolUse Hook

Fires after the `Write` tool to detect updates to `working-spec.md`. Triggers the draft-renderer's refresh mechanism (touch a sentinel file or call a local endpoint) to force immediate re-render.
