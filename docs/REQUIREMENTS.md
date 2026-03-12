# Requirements

Requirements are organized by component. Each requirement has a priority (P0 = must-have for MVP, P1 = high value, P2 = nice-to-have) and a phase reference from the roadmap.

---

## 1. Session Orchestration (Skills Layer)

### 1.1 `/brainstorm` Skill

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| SK-01 | The `/brainstorm [topic]` slash command starts a CollabDraft planning session. Topic is optional; if omitted, Claude asks for it. | P0 | 1 |
| SK-02 | On invocation, the skill starts canvas-server (`canvas-ctl server start`), draft-renderer, and arms all required hooks before yielding to the conversation agent. | P0 | 2 |
| SK-03 | The skill opens the canvas browser tab (`localhost:3000`) and spec browser tab (`localhost:3002`) automatically on session start. | P1 | 2 |
| SK-04 | The skill briefs the conversation agent with: current session topic, running tool inventory, canvas-ctl command reference, awareness context format, and working-draft agent communication protocol. | P0 | 2 |
| SK-05 | On session end (user types `/done` or session terminates), the skill: stops child processes, exports canvas scene to `./session-artifacts/[timestamp]-scene.json`, and triggers plan document finalization. | P1 | 3 |
| SK-06 | A `/plan` alias provides the same behavior as `/brainstorm` but with a plan-artifact-first framing in the agent briefing. | P2 | 3 |

### 1.2 Session State

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| SK-07 | Session state (running PIDs, port assignments, session topic, timestamp) is written to `./.collabdraft/session.json` on start and cleaned up on stop. | P0 | 2 |
| SK-08 | If a session is already running when `/brainstorm` is invoked, the skill detects this and offers to resume or restart. | P1 | 3 |
| SK-09 | Ports are configurable via `.collabdraft/config.json` with defaults: canvas=3000, awareness=3001, draft-renderer=3002. | P2 | 3 |

---

## 2. Canvas Server

### 2.1 Core Server

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| CV-01 | The canvas-server runs a tldraw-compatible Yjs document server on a configurable port (default: 3000). | P0 | 2 |
| CV-02 | The canvas-server serves a browser-accessible tldraw canvas UI at the root path (`/`). | P0 | 2 |
| CV-03 | The canvas-server exposes a REST API at `/api/` for shape CRUD, edge management, and scene import/export. All endpoints return JSON. | P0 | 2 |
| CV-04 | The canvas-server starts and stops cleanly via `canvas-ctl server start` and `canvas-ctl server stop`. It writes its PID to `./.collabdraft/canvas.pid`. | P0 | 2 |
| CV-05 | The canvas-server accepts a `--headless` flag to suppress auto-opening the browser tab (for testing). | P1 | 2 |

### 2.2 Multiplayer Presence (NPC Pattern)

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| CV-06 | The canvas-server maintains a "Claude" participant presence record in the tldraw Yjs store with a distinct color and name. | P0 | 2 |
| CV-07 | Claude's presence cursor is controllable via REST API: `POST /api/claude-presence` with `{x, y}` updates the Claude cursor position visible to the developer in the browser. | P0 | 2 |
| CV-08 | Claude's presence record includes a `chatMessage` field, settable via REST API, that displays an ephemeral annotation near Claude's cursor position in the tldraw canvas. | P1 | 3 |
| CV-09 | The developer's cursor position, selected shape IDs, and hovered shape ID are readable from the server as the developer's Yjs awareness state. | P0 | 2 |

### 2.3 Shape and Edge API

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| CV-10 | `POST /api/shapes` creates a shape. Accepts: `type` (rectangle, ellipse, arrow, text, note), `x`, `y`, `w`, `h`, `label`, `color`, `id` (optional, server-assigned if omitted). Returns shape with assigned ID. | P0 | 2 |
| CV-11 | `PATCH /api/shapes/:id` updates a shape's label, position, size, or color. | P0 | 2 |
| CV-12 | `DELETE /api/shapes/:id` removes a shape and any attached edges. | P0 | 2 |
| CV-13 | `GET /api/shapes` returns all current shapes as a JSON array. | P0 | 2 |
| CV-14 | `POST /api/edges` creates an arrow between two shapes. Accepts: `fromId`, `toId`, `label`, `style` (solid, dashed). | P0 | 2 |
| CV-15 | `GET /api/scene` returns full scene JSON (all shapes, edges, metadata). | P0 | 2 |
| CV-16 | `POST /api/scene/import` replaces the current scene with provided JSON. | P1 | 3 |

### 2.4 Awareness Bridge

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| CV-17 | `GET /api/awareness/snapshot` returns the current developer awareness state as JSON (cursor coords, selected IDs, hovered ID). Responds within 100ms. | P0 | 2 |
| CV-18 | `GET /api/awareness/stream` is a Server-Sent Events endpoint that pushes awareness state changes as they occur. Used by draft-renderer for refresh events. | P1 | 3 |
| CV-19 | If no developer client is connected, `GET /api/awareness/snapshot` returns `{"connected": false}` rather than erroring. | P0 | 2 |

---

## 3. Canvas CLI Harness (`canvas-ctl`)

### 3.1 General

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| CH-01 | The harness is a Python package installable via `pip install -e packages/canvas-harness`. The binary `canvas-ctl` is placed on PATH. | P0 | 2 |
| CH-02 | Every command supports a `--json` flag that outputs machine-readable JSON instead of human-readable tables. Claude Code always uses `--json`. | P0 | 2 |
| CH-03 | `canvas-ctl --help` and `canvas-ctl <command> --help` provide full documentation discoverable by Claude at runtime. | P0 | 2 |
| CH-04 | The harness reads server base URL from the environment variable `CANVAS_SERVER_URL` (default: `http://localhost:3000`). | P0 | 2 |
| CH-05 | All commands return a non-zero exit code on error, with a JSON error body `{"error": "...", "code": "..."}` when `--json` is set. | P0 | 2 |

### 3.2 Commands

| ID | Command | Priority | Phase |
|---|---|---|---|
| CH-10 | `canvas-ctl server start [--port N] [--headless]` | P0 | 2 |
| CH-11 | `canvas-ctl server stop` | P0 | 2 |
| CH-12 | `canvas-ctl server status` | P0 | 2 |
| CH-13 | `canvas-ctl shape add --type <type> --label <text> --x N --y N [--w N --h N --color <hex>]` | P0 | 2 |
| CH-14 | `canvas-ctl shape update --id <id> [--label <text>] [--x N] [--y N] [--color <hex>]` | P0 | 2 |
| CH-15 | `canvas-ctl shape delete --id <id>` | P0 | 2 |
| CH-16 | `canvas-ctl shape list` | P0 | 2 |
| CH-17 | `canvas-ctl edge add --from <id> --to <id> [--label <text>] [--style solid\|dashed]` | P0 | 2 |
| CH-18 | `canvas-ctl edge delete --id <id>` | P1 | 2 |
| CH-19 | `canvas-ctl awareness get` | P0 | 2 |
| CH-20 | `canvas-ctl claude-cursor set --x N --y N` | P0 | 2 |
| CH-21 | `canvas-ctl claude-cursor annotate --message <text>` | P1 | 3 |
| CH-22 | `canvas-ctl scene export [--format json\|svg] [--out <path>]` | P1 | 3 |
| CH-23 | `canvas-ctl scene import --file <path>` | P1 | 3 |

---

## 4. Working Draft Agent

### 4.1 Agent Configuration

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| WD-01 | The working-draft agent is defined as a Claude Code Agent Teams teammate in `.claude/agents/working-draft.md`. | P0 | 1 |
| WD-02 | The agent has write access only to `./working-spec.md` and `./session-artifacts/`. Tool access is restricted to `Read`, `Write`, `Edit`. | P0 | 1 |
| WD-03 | The agent runs on `claude-sonnet-4-6` to conserve cost; the conversation agent may run on Opus if configured. | P1 | 1 |
| WD-04 | If Agent Teams is unavailable (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` not set), the working-draft agent degrades to a subagent invoked periodically by the conversation agent. | P1 | 2 |

### 4.2 Spec Document Behavior

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| WD-05 | On session start, the working-draft agent creates `./working-spec.md` with a structured template: Overview, Components, Data Flows, Open Questions, Decisions. | P0 | 1 |
| WD-06 | When the conversation agent sends an inline update (e.g., "Add component: Shipping Service connects to Payment Service via async queue"), the working-draft agent updates the relevant spec section and echoes back a one-line diff summary. | P0 | 1 |
| WD-07 | The spec document uses a consistent heading/section schema so the draft-renderer can produce stable HTML structure across updates. | P1 | 2 |
| WD-08 | The working-draft agent appends all decisions to a `## Decision Log` section with timestamp and brief rationale when the conversation agent signals a decision has been made. | P1 | 2 |
| WD-09 | On `/done`, the working-draft agent produces a final `./[session-topic]-plan.md` that is a clean, handoff-ready version of the working spec (removes Open Questions still unresolved, adds implementation notes). | P1 | 3 |

---

## 5. Draft Renderer

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| DR-01 | The draft-renderer is a Node.js process that watches `./working-spec.md` and serves rendered HTML at `localhost:3002`. | P0 | 2 |
| DR-02 | The rendered page auto-refreshes when `working-spec.md` changes, without requiring a manual browser reload. | P0 | 2 |
| DR-03 | The rendered page visually highlights sections that were modified in the most recent update (e.g., 10-second yellow highlight fade). | P1 | 3 |
| DR-04 | The rendered page displays session metadata in a header: topic, elapsed time, number of updates, last update timestamp. | P1 | 3 |
| DR-05 | The draft-renderer starts and stops cleanly as a child process managed by the skill. | P0 | 2 |

---

## 6. Hooks

### 6.1 UserPromptSubmit Hook

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| HK-01 | A `UserPromptSubmit` hook fires before every conversation turn in a CollabDraft session. | P0 | 2 |
| HK-02 | The hook calls `canvas-ctl awareness get --json`. On success, it prepends a `[Canvas context]` block to Claude's prompt. On failure (server not running), it prepends nothing and exits 0. | P0 | 2 |
| HK-03 | The context block format is human-readable and concise, structured as labeled key-value pairs (see Architecture doc). | P0 | 2 |
| HK-04 | The hook only fires when a CollabDraft session is active (`.collabdraft/session.json` exists). Outside sessions, the hook is a no-op. | P0 | 2 |

### 6.2 PostToolUse Hook

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| HK-05 | A `PostToolUse` hook fires after the `Write` tool to detect updates to `working-spec.md`. | P1 | 2 |
| HK-06 | The hook triggers the draft-renderer's refresh mechanism (touch a sentinel file or call a local endpoint) to force immediate re-render. | P1 | 2 |

### 6.3 Stop Hook

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| HK-07 | A `Stop` hook fires when the Claude Code session ends. If a CollabDraft session is active, it logs a warning but does not auto-teardown (to preserve state for potential resume). | P2 | 3 |

---

## 7. Non-Functional Requirements

| ID | Requirement | Priority |
|---|---|---|
| NF-01 | Canvas server startup time (from `canvas-ctl server start` to browser-ready) must be under 5 seconds on a modern MacBook. | P0 |
| NF-02 | Awareness snapshot endpoint must respond within 100ms (p99) under normal load. | P0 |
| NF-03 | All components must handle port conflicts gracefully (clear error message, exit with non-zero code). | P0 |
| NF-04 | The canvas-ctl harness must have unit tests covering all P0 commands and E2E tests verifying round-trips against a live canvas-server. | P1 |
| NF-05 | No component may bind to a non-localhost interface without explicit configuration. | P0 |
| NF-06 | The project must include a `packages/canvas-harness/tests/` suite following the CLI-Anything methodology (unit + E2E, `pytest`). | P1 |
| NF-07 | All components must produce structured logs to `./.collabdraft/logs/` during sessions. | P2 |
