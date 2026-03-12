# CLI Harness: CLI-Anything Methodology

**Decision:** Build the canvas CLI harness using the CLI-Anything methodology, not the MCP server pattern.

## Rationale

- Claude Code's bash tool is the most natural interface for Claude to issue canvas commands — no MCP configuration per-project, no protocol overhead
- The CLI-Anything methodology produces a Click-based Python CLI with REPL mode, `--json` flag, and `--help` introspection — all of which Claude Code handles natively
- The harness wraps the canvas-server's REST API (`localhost:3000/api/*`), making it installable via `pip install -e .` with a single path-resolved binary: `canvas-ctl`

## Key Commands

```bash
canvas-ctl shape add --type rectangle --label "Actor" --x 100 --y 200 --json
canvas-ctl shape update --id shape-7 --label "Shipping Service" --json
canvas-ctl shape delete --id shape-3 --json
canvas-ctl edge add --from shape-7 --to shape-12 --label "HTTP" --json
canvas-ctl awareness get --json
canvas-ctl claude-cursor set --x 280 --y 190 --json
canvas-ctl scene export --format json --out ./scene.json
canvas-ctl scene import --file ./scene.json
canvas-ctl server start --port 3000
canvas-ctl server stop
```
