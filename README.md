# CollabDraft

A Claude Code skill system that turns planning sessions into bidirectional, visually-grounded design conversations.

CollabDraft solves the invisible mental model problem in AI-assisted planning: Claude's evolving understanding of your design is hidden until it materializes as a finished artifact — by which point misalignment is expensive to correct. This project builds infrastructure for continuous, bidirectional mental model synchronization between developer and agent during planning.

When a planning session starts, CollabDraft launches a collaborative workspace:

- A **live whiteboard** (tldraw) where both you and Claude are first-class multiplayer participants
- A **continuously-updated spec artifact** that surfaces Claude's current mental model in real time
- A **conversation agent** (main Claude Code session) that orchestrates everything and reads your cursor context
- A **working-draft agent** (Agent Teams teammate) that maintains the live spec document

## Getting Started

Read the [roadmap](docs/roadmap.md) for the implementation sequence. Implement phases in order — each phase delivers standalone value.

Read the [architecture](docs/architecture.md) overview before writing code. The [decision records](docs/decisions/) explain *why* specific technology choices were made.

## Documentation

| Document | Purpose |
|---|---|
| [Product Brief](docs/product-brief.md) | Problem statement, vision, goals, non-goals |
| [Architecture](docs/architecture.md) | System overview, tech stack, links to decision records |
| [Requirements](docs/requirements.md) | Authoritative list of what to build (P0/P1/P2 by phase) |
| [Roadmap](docs/roadmap.md) | Phased implementation plan with acceptance criteria |
| [Conventions](docs/conventions.md) | Coding standards, testing standards, common pitfalls |
| [Documentation Philosophy](docs/documentation-philosophy.md) | How to write and organize docs in this project |
| [Decision Records](docs/decisions/) | Architecture decision log |
| [Implementation Guides](docs/guides/) | Component-specific implementation details |

## Project Structure

```
packages/
  canvas-server/      Node.js + Express + tldraw sync server
  canvas-harness/     Python + Click CLI harness (canvas-ctl binary)
  draft-renderer/     Node.js file-watching markdown renderer
  skills/
    brainstorm.md     /brainstorm slash command skill
    plan.md           /plan alias skill
    agents/
      working-draft.md  Agent Teams teammate definition
    hooks/
      user-prompt-submit.sh    Awareness context injection
      post-tool-use.sh         Spec change detection
```
