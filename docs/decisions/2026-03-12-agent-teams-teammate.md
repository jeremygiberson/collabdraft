# Working Draft Agent: Agent Teams Teammate

**Decision:** Use Claude Code's Agent Teams (experimental) for the working-draft agent.

## Rationale

- The working-draft agent needs to maintain continuous awareness of the conversation agent's evolving model and update the spec document accordingly — this is exactly the "direct peer communication" use case Agent Teams was designed for
- Unlike subagents (which are one-shot and return results), an Agent Teams teammate persists for the session duration and can receive inline updates from the conversation agent without the orchestrator acting as intermediary
- The teammate's sole responsibility is writing to `./working-spec.md` and communicating spec changes back to the conversation agent as inline diffs

## Teammate Configuration

```yaml
name: working-draft
description: >
  Maintains the live specification document during a planning session.
  Receives mental model updates from the conversation agent and translates
  them into structured spec content. Communicates inline spec changes back
  so the conversation agent can update its understanding.
tools: [Read, Write, Edit]
model: claude-sonnet-4-6
```
