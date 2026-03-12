# CollabDraft

> A Claude Code skill system that turns planning sessions into a bidirectional, visually-grounded design conversation.

CollabDraft solves the invisible mental model problem in AI-assisted planning: Claude's evolving understanding of your design is hidden until it materializes as a finished artifact — by which point misalignment is expensive to correct. This project builds the infrastructure for **continuous, bidirectional mental model synchronization** between developer and agent during planning, using Claude Code's native capabilities and a small set of orchestrated subordinate tools.

## What It Is

A set of Claude Code skills, subagents, MCP configurations, and hooks that — when a planning session starts — launch a collaborative workspace consisting of:

- A **live whiteboard** (tldraw) where both you and Claude are first-class multiplayer participants with cursors, selections, and annotations
- A **continuously-updated spec artifact** that surfaces Claude's current mental model in real time, not just at the end
- A **conversation agent** (main Claude Code session) that orchestrates everything, reads your cursor context, and keeps its internal model synchronized with both surfaces
- A **working-draft agent** (Agent Teams teammate) responsible solely for maintaining the live spec document

## Why It Exists

See [docs/PRODUCT_BRIEF.md](docs/PRODUCT_BRIEF.md) for full context.

## Repository Structure

```
collabdraft/
├── README.md
├── CLAUDE.md                    # Claude Code project instructions
├── docs/
│   ├── PRODUCT_BRIEF.md         # Problem, vision, goals, non-goals
│   ├── ARCHITECTURE.md          # Technical decisions and rationale
│   ├── REQUIREMENTS.md          # Detailed functional requirements
│   └── ROADMAP.md               # Phased implementation plan
└── packages/
    ├── canvas-server/           # tldraw local server + awareness bridge
    ├── canvas-harness/          # CLI harness for canvas-server
    ├── draft-renderer/          # Spec artifact live renderer
    └── skills/                  # Claude Code skills + subagent definitions
        ├── brainstorm.md
        ├── plan.md
        ├── agents/
        │   └── working-draft.md
        └── hooks/
```

## Getting Started

See [docs/ROADMAP.md](docs/ROADMAP.md) for the implementation sequence. Phase 1 is self-contained and delivers immediate value without the canvas infrastructure.
