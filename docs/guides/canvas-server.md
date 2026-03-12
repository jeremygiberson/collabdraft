# Canvas Server Implementation Guide

## Sync Layer

Use tldraw's sync packages (`@tldraw/sync`) for the Yjs document server. Do not build a custom Yjs setup.

## Claude NPC Presence

Claude's presence is injected as a `TLInstancePresence` record on server startup with a fixed user ID (`claude-npc`) and a distinct color. This record must be re-injected on every server start since Yjs awareness is ephemeral.

## REST API

The REST API wraps tldraw store mutations. Use `editor.store.put()` and `editor.store.delete()` patterns. All mutations must happen inside a transaction — direct document manipulation bypasses the sync layer and won't propagate to clients.

## Awareness Data

Awareness data comes from the Yjs awareness CRDT (`provider.awareness.getStates()`), not the tldraw document. The awareness snapshot endpoint must respond within 100ms.
