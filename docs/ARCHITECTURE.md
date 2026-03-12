# Architecture

## System Overview

CollabDraft is a multi-process, multi-agent system orchestrated entirely by Claude Code. The developer never directly manages any of its components — Claude Code's skill layer launches, coordinates, and dismisses them.

```
┌─────────────────────────────────────────────────────────┐
│                   Developer                             │
│   (chat interface)         (browser: localhost:3000)    │
│         │                           │                   │
│    Text input                  Canvas (tldraw)          │
│    /brainstorm                 + cursor presence        │
└────────────┬──────────────────────────┬─────────────────┘
             │                          │
    ┌────────▼──────────┐    ┌──────────▼──────────┐
    │  Conversation     │◄──►│   Canvas Server      │
    │  Agent            │    │   (tldraw + Yjs)     │
    │  (Claude Code     │    │   localhost:3000      │
    │   main session)   │    └──────────────────────┘
    │                   │              ▲
    │  - reads awareness│    ┌─────────┴──────────┐
    │  - writes canvas  │    │  Awareness Bridge   │
    │  - coordinates    │    │  (SSE endpoint)     │
    │    teammates      │    │  localhost:3001      │
    └────────┬──────────┘    └─────────────────────┘
             │
    ┌────────▼──────────┐    ┌──────────────────────┐
    │  Working Draft    │───►│  Draft Renderer       │
    │  Agent            │    │  (live HTML)          │
    │  (Agent Teams     │    │  localhost:3002        │
    │   teammate)       │    └──────────────────────┘
    │                   │
    │  - owns spec file │
    │  - updates        │
    │    continuously   │
    └───────────────────┘
```

## Technology Stack

| Component | Technology | Rationale |
|---|---|---|
| Canvas library | tldraw SDK | Native presence/awareness, NPC pattern support |
| Canvas sync | Yjs + y-websocket | tldraw's existing sync layer |
| Canvas server | Node.js + Express | Thin REST wrapper over tldraw store |
| Awareness bridge | SSE endpoint (same server) | Bridges push-based Yjs to pull-based hook |
| Canvas CLI | Python + Click (CLI-Anything methodology) | Claude Code bash-native, `--json` flag |
| Working draft agent | Claude Code Agent Teams | Persistent peer, direct communication |
| Draft renderer | Node.js + chokidar + marked | Simple file-watching markdown renderer |
| Hooks | Claude Code hooks (bash + HTTP) | `UserPromptSubmit`, `PostToolUse`, `Stop` |
| Session orchestration | Claude Code skills (markdown) | `/brainstorm`, `/plan` slash commands |

## Architecture Decisions

See [decisions/](decisions/) for the full decision log. Key decisions:

- [tldraw over Excalidraw](decisions/2026-03-12-tldraw-over-excalidraw.md) — native presence/awareness support
- [Yjs sync protocol](decisions/2026-03-12-yjs-sync-protocol.md) — leverages tldraw's existing layer
- [SSE awareness bridge](decisions/2026-03-12-sse-awareness-bridge.md) — bridges push-based Yjs to pull-based hook
- [CLI-Anything methodology](decisions/2026-03-12-cli-anything-methodology.md) — bash-native over MCP
- [Agent Teams teammate](decisions/2026-03-12-agent-teams-teammate.md) — persistent peer communication
- [Draft renderer](decisions/2026-03-12-draft-renderer.md) — simple file watcher over reactive app
- [Skill-orchestrated lifecycle](decisions/2026-03-12-skill-orchestrated-lifecycle.md) — skill manages all processes

## Data Flow: A Single Conversation Turn

1. Developer types a message (potentially deictic: "where should *this* connect to?")
2. `UserPromptSubmit` hook fires → calls `canvas-ctl awareness get --json` → prepends context block
3. Conversation agent receives: developer's message + canvas context (cursor at shape-7, shape-7 selected)
4. Conversation agent resolves "this" → shape-7 ("Shipping Service")
5. Conversation agent reasons about the answer, updates its mental model
6. Conversation agent sends inline update to working-draft teammate
7. Working-draft teammate writes update to `working-spec.md`
8. `PostToolUse` hook fires → draft-renderer detects file change → browser refreshes
9. Conversation agent calls `canvas-ctl edge add --from shape-7 --to shape-payment --label "async queue" --json`
10. Canvas updates live in browser
11. Conversation agent moves its cursor near the new edge: `canvas-ctl claude-cursor set --x 340 --y 255`
12. Developer sees: spec updated, canvas updated, Claude's cursor indicating the new connection

## Key Constraints

- All servers bind to localhost only — no external network exposure
- Canvas server, awareness bridge, and draft renderer are managed as child processes by the skill, not as persistent daemons
- Agent Teams is experimental (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`) — the working-draft agent must degrade gracefully to a subagent pattern if unavailable
- Awareness bridge polling interval for the hook should be ≤ 100ms; the SSE stream is used for draft-renderer refresh
- The harness CLI (`canvas-ctl`) must be installable via `pip install -e packages/canvas-harness` and available on PATH
