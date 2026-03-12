# Canvas-to-Claude Bridge: SSE + Hook

**Decision:** Expose awareness state via a Server-Sent Events endpoint; consume via `UserPromptSubmit` hook.

## Rationale

- Yjs awareness is push-based (WebSocket). Claude Code's bash tool is request-response. We need a bridge.
- An SSE endpoint at `localhost:3001/awareness` streams awareness state changes. A lightweight polling fallback (HTTP GET returning latest snapshot) serves the hook's needs without requiring Claude to maintain a persistent WebSocket connection.
- The `UserPromptSubmit` hook fires before Claude processes each turn. It calls `curl localhost:3001/awareness/snapshot --json` and prepends the result as context. This makes cursor/selection state available on every turn without explicit developer action.

## Injected Context Format

```
[Canvas context — automatically injected]
Developer cursor: (420, 310)
Hovered element: "shipping-actor-3" (Rectangle, label: "Shipping Service")
Selected elements: ["flow-edge-7"] (Arrow, from: "api-gateway" → "shipping-actor-3")
Claude cursor: (280, 190) — currently annotating "api-gateway"
```
