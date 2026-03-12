# Roadmap

## Phasing Philosophy

CollabDraft is built in three phases, each delivering standalone value. Each phase is a complete, usable system — not a partial build waiting for the next phase to be useful. Earlier phases establish patterns and infrastructure that later phases extend rather than replace.

**Phase 1** — Value with no new infrastructure. The working-draft agent pattern delivers immediate improvement to planning sessions using only existing Claude Code capabilities.

**Phase 2** — The canvas surface. Adds the visual substrate, awareness bridge, and full bidirectional communication. This is the core architectural phase.

**Phase 3** — Polish, power features, and handoff quality. Refines the experience and produces a production-quality handoff artifact.

---

## Phase 1: Working Draft Agent

**Goal:** Eliminate the invisible mental model problem for the spec artifact, using only Claude Code features that exist today (Agent Teams, subagents, skills).

**What the developer gets:** A planning session where the spec is always readable mid-session. No canvas yet. No cursor context. But Claude's understanding is externalizable at any point, and a working-draft teammate is continuously maintaining it.

### Deliverables

**1.1 — Working Draft Agent Definition**
- Create `.claude/agents/working-draft.md` with the teammate configuration
- System prompt: expertise in spec writing, structured document schemas, inline update protocol
- Tool restrictions: Read, Write, Edit only
- Section schema for `working-spec.md`: Overview, Components, Data Flows, Interfaces, Open Questions, Decision Log

**1.2 — `/brainstorm` Skill (Phase 1 version)**
- Skill that initiates a planning session in conversation-only mode (no canvas yet)
- On invocation: creates `working-spec.md`, starts working-draft teammate, briefs conversation agent with session context and communication protocol
- Conversation agent behavior: after each substantive exchange, sends inline spec update to working-draft teammate
- Teammate behavior: updates spec, echoes one-line diff back to conversation agent

**1.3 — Basic Session Lifecycle**
- Session start: create `.collabdraft/` directory, write `session.json`
- Session end: via `/done` command — working-draft teammate produces final `[topic]-plan.md`
- No subprocess management needed in Phase 1 (no canvas server)

**1.4 — Subagent Fallback**
- If `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` is not set, skill detects this and falls back to periodic subagent invocations for spec updates

### Acceptance Criteria
- [ ] Developer can initiate a planning session with `/brainstorm "topic"`
- [ ] `working-spec.md` exists and has content within 2 conversation turns
- [ ] After any substantive exchange, the spec reflects the latest discussed design decisions
- [ ] `/done` produces a clean `[topic]-plan.md` handoff document
- [ ] Works without Agent Teams if the env var is not set (subagent fallback)

### Dependencies
- Claude Code Agent Teams (experimental) OR subagent support
- No new infrastructure

---

## Phase 2: Canvas Surface + Awareness Bridge

**Goal:** Add the visual substrate. Developer and Claude share a live whiteboard. Claude reads cursor/selection context on every turn. The "cursor as pronoun" feature is live.

**What the developer gets:** The full bidirectional design session. Deictic references resolve. Claude can draw its understanding on the canvas. The spec and canvas stay in sync.

### Deliverables

**2.1 — Canvas Server (`packages/canvas-server/`)**
- Node.js + Express server embedding tldraw sync infrastructure
- Yjs document for canvas state; y-websocket for browser sync
- REST API for shape CRUD, edge management, Claude presence, awareness snapshot
- Claude NPC presence record injected into the Yjs store on startup
- Browser-served tldraw UI at root

**2.2 — Canvas CLI Harness (`packages/canvas-harness/`)**
- Python + Click CLI following CLI-Anything methodology
- All P0 commands from Requirements §3.2
- `--json` flag on all commands
- Unit tests + E2E tests against live canvas-server
- Installable via `pip install -e packages/canvas-harness`

**2.3 — Awareness Bridge**
- `GET /api/awareness/snapshot` on canvas-server: returns developer's current cursor, selection, hovered element as JSON
- Response includes resolved element labels (not just IDs) for human-readable context injection
- `canvas-ctl awareness get --json` wraps this endpoint

**2.4 — `UserPromptSubmit` Hook**
- Bash hook that calls `canvas-ctl awareness get --json`
- Formats result as `[Canvas context]` block (see Architecture doc)
- No-ops cleanly when session not active or server not running
- Installed via `.claude/settings.json` hooks configuration

**2.5 — `/brainstorm` Skill (Phase 2 version)**
- Extends Phase 1 skill with subprocess management
- Starts canvas-server and draft-renderer as background processes
- Arms `UserPromptSubmit` hook
- Briefs conversation agent with canvas-ctl command reference
- Stores PIDs in `session.json`

**2.6 — Draft Renderer (`packages/draft-renderer/`)**
- Node.js process, chokidar file watcher on `working-spec.md`
- Serves rendered HTML at `localhost:3002`
- Auto-refresh via polling `/changed` endpoint
- `PostToolUse` hook writes a sentinel to trigger immediate refresh

### Acceptance Criteria
- [ ] `/brainstorm` starts canvas-server, draft-renderer, and arms hooks in one command
- [ ] Browser opens to tldraw canvas with Claude's cursor visible as a distinct presence
- [ ] `canvas-ctl awareness get --json` returns developer cursor/selection within 100ms
- [ ] Every conversation turn has `[Canvas context]` prepended when session is active
- [ ] "Where should this connect?" resolves correctly when a shape is selected
- [ ] Claude can draw shapes and edges on the canvas via `canvas-ctl` commands
- [ ] `working-spec.md` renders live in browser at `localhost:3002`
- [ ] All canvas-ctl P0 commands pass unit and E2E tests

### Dependencies
- Phase 1 complete
- tldraw SDK (`@tldraw/tldraw`, `@tldraw/sync`)
- Yjs + y-websocket
- Python 3.10+, Click
- Node.js 18+, chokidar, marked

---

## Phase 3: Polish, Power Features, Handoff Quality

**Goal:** Refine the experience, add the features that make sessions feel fluid rather than merely functional, and raise the quality of the final handoff artifact.

**What the developer gets:** A polished, session-resumable workflow with rich canvas annotation, intelligent session history, and a handoff plan that is genuinely ready to hand to an execution agent.

### Deliverables

**3.1 — Claude Cursor Annotation**
- `canvas-ctl claude-cursor annotate --message "I think this is the coupling point"` sets the `chatMessage` on Claude's presence record
- Displays as an ephemeral speech bubble near Claude's cursor in the tldraw UI
- Conversation agent uses this proactively when discussing specific canvas elements

**3.2 — Session Resume**
- On `/brainstorm` when a session is already running, offer resume or restart
- Resume: reattach to running processes, reload `session.json`, restore working-draft agent context from `working-spec.md`

**3.3 — Highlighted Spec Updates**
- Draft-renderer tracks which sections changed in the last N seconds
- Changed sections render with a yellow highlight that fades over 10 seconds
- Gives the developer immediate visual feedback on what the working-draft agent just updated

**3.4 — Decision Log**
- Conversation agent signals decisions explicitly to working-draft teammate
- Teammate appends to `## Decision Log` section with: timestamp, decision text, brief rationale, alternatives considered
- Survives to the final handoff plan

**3.5 — Handoff Plan Generator**
- `/done` invokes a finalization routine in the working-draft agent
- Produces `./[topic]-plan.md`: clean spec without unresolved open questions, with implementation notes, phase breakdown, and dependency ordering
- Formatted as a Claude Code execution-ready plan (compatible with existing plan→execute workflow)

**3.6 — Scene Export on Session End**
- On `/done`, `canvas-ctl scene export --format svg --out ./session-artifacts/[timestamp]-scene.svg`
- SVG is embedded in the handoff plan as a visual appendix

**3.7 — `/plan` Alias**
- Same as `/brainstorm` but framing emphasizes plan artifact production over exploratory design
- Conversation agent briefing adjusted accordingly

**3.8 — Port Configuration**
- `.collabdraft/config.json` for port overrides
- All components read from config; skill writes defaults on first run

**3.9 — Session Logs**
- All components log structured JSON to `.collabdraft/logs/[component]-[timestamp].jsonl`
- `canvas-ctl server status` includes log path in output

### Acceptance Criteria
- [ ] Claude uses cursor annotations proactively at least once per session on significant canvas operations
- [ ] Session resume works: `/brainstorm` on an active session detects and offers resume
- [ ] Spec sections highlight for 10 seconds after update
- [ ] `/done` produces a handoff plan with embedded scene SVG and decision log
- [ ] Handoff plan is compatible with Claude Code's plan→execute workflow without modification

---

## Out of Scope (Explicitly)

These items are identified and explicitly excluded from all phases:

- **Multi-user collaboration** — The presence system is developer + Claude only
- **Cloud hosting** — All servers are local; no Vercel/Railway/etc deployments
- **Persistent canvas history** — Sessions are ephemeral; only the exported artifacts persist
- **Mermaid/structured diagram types** — tldraw freeform canvas only; no Mermaid MCP
- **Integration with external project management tools** — No Linear, Jira, Notion, etc. in scope
- **Mobile or non-desktop support** — localhost-only; desktop browser required

---

## Implementation Guidance for Claude Code

When implementing this project, work through phases in order. Each phase has a natural end-to-end testable state — don't begin Phase 2 until Phase 1's acceptance criteria are met.

Within each phase, the recommended implementation order is:

**Phase 1:** Agent definition → Session lifecycle → Skill (minimal) → Test the full turn loop

**Phase 2:** Canvas server core → REST API → Awareness snapshot → CLI harness → Hook → Skill extension → Draft renderer → Integration test

**Phase 3:** Pick items by value; 3.1, 3.3, 3.5 are highest leverage

Prefer small, testable units. The CLI harness tests are the executable specification for the canvas API — write them before the server implementation where possible.
