# Session Lifecycle: Skill-Orchestrated

**Decision:** The entire system is launched and torn down by a Claude Code skill, not managed manually.

## Rationale

- Consistent with the non-goal of CollabDraft not being a primary interface
- The developer types `/brainstorm "I want to add rate limiting to the API"` or `/plan` and everything starts
- The skill: starts canvas-server, starts draft-renderer, opens browser tabs, configures Agent Teams, arms hooks, and briefs the conversation agent on what's running
- On session end, the skill: tears down subprocesses, exports the final canvas scene, finalizes `working-spec.md`, and generates the handoff plan document
