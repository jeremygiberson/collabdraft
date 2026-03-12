# Draft Renderer: Simple File Watcher + HTTP Server

**Decision:** The live spec view is a simple file-watching HTTP server that serves rendered markdown, not a complex reactive application.

## Rationale

- The working-draft agent writes to `./working-spec.md` — a plain markdown file
- A lightweight Node process (`draft-renderer`) watches that file and serves it as rendered HTML at `localhost:3002`
- Browser auto-refresh via a `<script>` polling the `/changed` SSE endpoint provides "live" feel without websocket complexity
- The developer can keep this tab open alongside the canvas tab
