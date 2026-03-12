# Sync Protocol: Yjs + y-websocket

**Decision:** Use Yjs for document CRDT and the Awareness protocol for presence.

## Rationale

- Yjs awareness is an ephemeral, non-persisted CRDT specifically designed for cursor/presence data — exactly what we need for the "cursor as pronoun" feature
- It is the underlying sync layer tldraw already uses, so there is no additional dependency
- The awareness state is a simple key-value store per client, JSON-encodable, and subscribable via `awareness.on('change', ...)` — making it trivially bridgeable to an SSE endpoint

## Awareness State Shape (per client)

```json
{
  "user": { "name": "developer", "color": "#4a9eff" },
  "cursor": { "x": 420, "y": 310 },
  "selectedIds": ["shape-7", "shape-12"],
  "hoveredId": "shape-7",
  "focusedGroupId": null
}
```
