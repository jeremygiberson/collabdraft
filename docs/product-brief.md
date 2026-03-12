# Product Brief

## Problem Statement

### The Core Issue: The Invisible Mental Model

AI-assisted planning with tools like Claude Code follows a pattern that feels productive but conceals a structural deficiency. A developer describes a problem, Claude asks clarifying questions, gathers context, then eventually produces a plan artifact. The problem: **Claude's evolving understanding is entirely invisible until the plan is materialized**. By that point, both parties have traveled a significant distance together, and discovering misalignment requires expensive course correction — restarting from a revised prompt, re-running context gathering, re-generating the plan.

This is not a conversational quality problem. More rounds of clarifying questions don't fix it. They add latency before the same late-discovery moment.

### The Compounding Problems

**1. The invisible model problem**
There is no intermediate representation of Claude's understanding that the developer can inspect and correct during the session. The plan artifact is the first and only externalization. If the mental model drifted wrong early in the session, the entire plan is built on a flawed foundation.

**2. The visual fidelity problem**
Developers frequently think in graphs, not strings. Component relationships, data flows, sequencing, state machines — these are spatial and relational by nature. Expressing them in prose is a lossy encoding: the developer compresses a graph into a string, Claude reconstructs a (possibly different) graph from it, and the delta is invisible. The whiteboard is the natural medium for this category of thought, and it has been entirely absent from AI planning workflows.

**3. Compounding drift**
The two problems amplify each other. The developer cannot express their mental model at full fidelity (problem 2), and Claude's interpretation of the degraded input is not surfaced until the end (problem 1). Drift accumulates bidirectionally and is only measured at plan review.

### Observed Failure Mode

> "After a prolonged planning session, when reviewing the plan, it was working with an incomplete or flawed mental model and as a result the design/plan missed the mark in some aspects... It still feels very much like handing grenades over the wall."

The grenade metaphor is precise: a long-range throw with no trajectory correction until impact.

---

## Vision

**Turn planning sessions into a live design conversation, not a prompt-response cycle.**

The developer and Claude should feel like they are working on the same thing, in the same space, with shared visibility into each other's understanding. Misalignment should be catchable at the moment it forms — not after an hour of divergent reasoning.

Claude is not a junior who goes off and produces a deliverable. It is a design partner who thinks alongside you, externalizes its thinking continuously, and can be steered with a gesture rather than a paragraph.

---

## Goals

1. **Continuous model externalization** — Claude's current understanding of the design is always readable as a structured artifact, updated in real time throughout the session, not only at the end.

2. **Visual, bidirectional communication** — A shared whiteboard surface where the developer can express relational/spatial ideas, and Claude can draw, annotate, and place its own presence cursor to indicate intent.

3. **Cursor-as-pronoun** — Deictic references ("where does this go?", "what connects to that?") should resolve unambiguously using the developer's current cursor position and selected canvas elements, injected as context on every conversation turn.

4. **Orchestrated, not competitive** — CollabDraft must not become a new primary interface competing with Claude Code. Claude Code is the primary interface. CollabDraft is a skill Claude Code invokes: a set of subordinate tools it launches, orchestrates, and dismisses.

5. **Minimal new infrastructure** — Prefer existing capabilities (Agent Teams, hooks, MCP, CLI harnesses) over bespoke systems. Build only what genuinely cannot be assembled from existing parts.

6. **Claude Code native** — Everything should be expressible as Claude Code skills, subagents, hooks, and MCP servers. The developer activates this via a slash command, not a separate application launch.

---

## Non-Goals

- **Not a standalone product.** CollabDraft is not a consumer-facing application and should not become one. It lives entirely within Claude Code's skill/plugin ecosystem.
- **Not a general-purpose whiteboard.** The canvas is a planning aid during Claude Code sessions, not a standalone diagramming tool or documentation surface.
- **Not a replacement for the execution phase.** CollabDraft produces a plan artifact that hands off to Claude Code's existing plan→execute workflow. It does not execute implementations.
- **Not a cloud service.** All components run locally. No external servers, no accounts, no network dependencies beyond what Claude Code already requires.
- **Not a multi-user collaboration tool.** The "multiplayer" architecture (Yjs, tldraw presence) is used to give Claude a first-class participant presence on the canvas — not to enable collaboration between multiple human users.

---

## Target User

A senior software engineer using Claude Code for planning complex features, system designs, or architectural decisions. They:

- Think visually and find prose descriptions of component relationships lossy and frustrating
- Have experienced the "wrong-path reset" failure mode and want earlier correction signals
- Are comfortable with CLI tools and developer infrastructure
- Use Claude Code as a primary coding environment and do not want to introduce a competing interface
- Value the plan artifact as a genuine deliverable, not just a conversation transcript

---

## Success Criteria

A successful CollabDraft session produces:

1. A plan artifact that required **zero post-session major rewrites** due to fundamental misalignment — the developer was able to correct trajectory mid-session through minor steering
2. The developer could, at any point mid-session, **read Claude's current understanding** of the design without having to ask for it explicitly
3. At least one instance where a **deictic reference** (cursor/selection context) resolved unambiguously and avoided a disambiguation exchange
4. The session was initiated with a **single slash command** and required no manual tool configuration by the developer
