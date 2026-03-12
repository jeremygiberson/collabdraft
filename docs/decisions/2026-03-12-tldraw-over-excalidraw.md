# Canvas Library: tldraw over Excalidraw

**Decision:** Use tldraw as the whiteboard library.

## Rationale

- tldraw's `TLInstancePresence` record natively carries cursor `{x, y}`, selected shape IDs, hovered element, and a `chatMessage` field — all in a first-class, queryable data model
- Claude can be injected as a full multiplayer peer (NPC pattern) by writing a presence record directly to the tldraw store — no special API, just the standard sync protocol
- tldraw's sync layer uses Yjs under the hood, meaning the awareness protocol (cursor coords, selection state, focus) is a separate ephemeral CRDT channel from document content, with well-defined read/write APIs
- The community `yctimlin/mcp_excalidraw` MCP provides good canvas write capability but the bidirectional awareness readback is weaker; tldraw gives us this natively

## Trade-offs Accepted

- tldraw requires more setup than the off-the-shelf Excalidraw MCP
- We build the canvas server ourselves rather than using an existing MCP
