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
└────────────┬──────────────────────────┬────────────────-┘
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

---

## Component Decisions

### Canvas: tldraw (not Excalidraw)

**Decision:** Use tldraw as the whiteboard library.

**Rationale:**
- tldraw's `TLInstancePresence` record natively carries cursor `{x, y}`, selected shape IDs, hovered element, and a `chatMessage` field — all in a first-class, queryable data model
- Claude can be injected as a full multiplayer peer (NPC pattern) by writing a presence record directly to the tldraw store — no special API, just the standard sync protocol
- tldraw's sync layer uses Yjs under the hood, meaning the awareness protocol (cursor coords, selection state, focus) is a separate ephemeral CRDT channel from document content, with well-defined read/write APIs
- The community `yctimlin/mcp_excalidraw` MCP provides good canvas write capability but the bidirectional awareness readback is weaker; tldraw gives us this natively

**Trade-offs accepted:**
- tldraw requires more setup than the off-the-shelf Excalidraw MCP
- We build the canvas server ourselves rather than using an existing MCP

---

### Sync Protocol: Yjs + y-websocket

**Decision:** Use Yjs for document CRDT and the Awareness protocol for presence.

**Rationale:**
- Yjs awareness is an ephemeral, non-persisted CRDT specifically designed for cursor/presence data — exactly what we need for the "cursor as pronoun" feature
- It is the underlying sync layer tldraw already uses, so there is no additional dependency
- The awareness state is a simple key-value store per client, JSON-encodable, and subscribable via `awareness.on('change', ...)` — making it trivially bridgeable to an SSE endpoint

**Awareness state shape (per client):**
```json
{
  "user": { "name": "developer", "color": "#4a9eff" },
  "cursor": { "x": 420, "y": 310 },
  "selectedIds": ["shape-7", "shape-12"],
  "hoveredId": "shape-7",
  "focusedGroupId": null
}
```

---

### Canvas-to-Claude Bridge: SSE + Hook

**Decision:** Expose awareness state via a Server-Sent Events endpoint; consume via `UserPromptSubmit` hook.

**Rationale:**
- Yjs awareness is push-based (WebSocket). Claude Code's bash tool is request-response. We need a bridge.
- An SSE endpoint at `localhost:3001/awareness` streams awareness state changes. A lightweight polling fallback (HTTP GET returning latest snapshot) serves the hook's needs without requiring Claude to maintain a persistent WebSocket connection.
- The `UserPromptSubmit` hook fires before Claude processes each turn. It calls `curl localhost:3001/awareness/snapshot --json` and prepends the result as context. This makes cursor/selection state available on every turn without explicit developer action.

**Injected context format:**
```
[Canvas context — automatically injected]
Developer cursor: (420, 310)
Hovered element: "shipping-actor-3" (Rectangle, label: "Shipping Service")
Selected elements: ["flow-edge-7"] (Arrow, from: "api-gateway" → "shipping-actor-3")
Claude cursor: (280, 190) — currently annotating "api-gateway"
```

---

### CLI Harness: CLI-Anything Methodology

**Decision:** Build the canvas CLI harness using the CLI-Anything methodology (not the MCP server pattern).

**Rationale:**
- Claude Code's bash tool is the most natural interface for Claude to issue canvas commands — no MCP configuration per-project, no protocol overhead
- The CLI-Anything methodology produces a Click-based Python CLI with REPL mode, `--json` flag, and `--help` introspection — all of which Claude Code handles natively
- The harness wraps the canvas-server's REST API (`localhost:3000/api/*`), making it installable via `pip install -e .` with a single path-resolved binary: `canvas-ctl`

**Key commands:**
```bash
canvas-ctl shape add --type rectangle --label "Actor" --x 100 --y 200 --json
canvas-ctl shape update --id shape-7 --label "Shipping Service" --json
canvas-ctl shape delete --id shape-3 --json
canvas-ctl edge add --from shape-7 --to shape-12 --label "HTTP" --json
canvas-ctl awareness get --json          # current developer cursor/selection
canvas-ctl claude-cursor set --x 280 --y 190 --json   # move Claude's presence cursor
canvas-ctl scene export --format json --out ./scene.json
canvas-ctl scene import --file ./scene.json
canvas-ctl server start --port 3000      # launches canvas-server, opens browser
canvas-ctl server stop
```

---

### Working Draft Agent: Agent Teams Teammate

**Decision:** Use Claude Code's Agent Teams (experimental) for the working-draft agent.

**Rationale:**
- The working-draft agent needs to maintain continuous awareness of the conversation agent's evolving model and update the spec document accordingly — this is exactly the "direct peer communication" use case Agent Teams was designed for
- Unlike subagents (which are one-shot and return results), an Agent Teams teammate persists for the session duration and can receive inline updates from the conversation agent without the orchestrator acting as intermediary
- The teammate's sole responsibility is writing to `./working-spec.md` and communicating spec changes back to the conversation agent as inline diffs

**Teammate configuration:**
```yaml
# .claude/agents/working-draft.md
name: working-draft
description: >
  Maintains the live specification document during a planning session.
  Receives mental model updates from the conversation agent and translates
  them into structured spec content. Communicates inline spec changes back
  so the conversation agent can update its understanding.
tools: [Read, Write, Edit]
model: claude-sonnet-4-6
```

---

### Draft Renderer: Simple File Watcher + HTTP Server

**Decision:** The live spec view is a simple file-watching HTTP server that serves the rendered markdown, not a complex reactive application.

**Rationale:**
- The working-draft agent writes to `./working-spec.md` — a plain markdown file
- A lightweight Node process (`draft-renderer`) watches that file and serves it as rendered HTML at `localhost:3002`
- Browser auto-refresh via a `<script>` polling the `/changed` SSE endpoint provides "live" feel without websocket complexity
- The developer can keep this tab open alongside the canvas tab

---

### Session Lifecycle: Skill-Orchestrated

**Decision:** The entire system is launched and teardown by a Claude Code skill, not managed manually.

**Rationale:**
- Consistent with the non-goal of CollabDraft not being a primary interface
- The developer types `/brainstorm "I want to add rate limiting to the API"` or `/plan` and everything starts
- The skill: starts canvas-server, starts draft-renderer, opens browser tabs, configures Agent Teams, arms hooks, and briefs the conversation agent on what's running
- On session end, the skill: teardowns subprocesses, exports the final canvas scene, finalizes `working-spec.md`, and generates the handoff plan document

---

## Data Flow: A Single Conversation Turn

1. Developer types a message (potentially deictic: "where should *this* connect to?")
2. `UserPromptSubmit` hook fires → calls `canvas-ctl awareness get --json` → prepends context block to prompt
3. Conversation agent receives: developer's message + canvas context (cursor at shape-7, shape-7 selected)
4. Conversation agent resolves "this" → shape-7 ("Shipping Service")
5. Conversation agent reasons about the answer, updates its mental model
6. Conversation agent sends inline update to working-draft teammate: "Add to the spec: Shipping Service connects to Payment Service via async queue"
7. Working-draft teammate writes update to `working-spec.md`
8. `PostToolUse` hook (Write tool) fires → draft-renderer detects file change → browser tab refreshes
9. Conversation agent calls `canvas-ctl edge add --from shape-7 --to shape-payment --label "async queue" --json`
10. `PostToolUse` hook fires → canvas-server applies change → tldraw canvas in browser updates live
11. Conversation agent moves its presence cursor near the new edge: `canvas-ctl claude-cursor set --x 340 --y 255`
12. Developer sees: the spec updated, the canvas updated, Claude's cursor indicating the new connection

---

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

---

## Key Constraints

- All servers bind to localhost only. No external network exposure.
- Canvas server, awareness bridge, and draft renderer are managed as child processes by the skill, not as persistent daemons.
- Agent Teams is currently experimental (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`). The working-draft agent must degrade gracefully to a subagent pattern if Agent Teams is unavailable.
- The awareness bridge polling interval for the hook should be ≤ 100ms to feel responsive; the SSE stream should be used for the draft-renderer refresh.
- The harness CLI (`canvas-ctl`) must be installable via `pip install -e packages/canvas-harness` and available on PATH within the project's virtual environment.
