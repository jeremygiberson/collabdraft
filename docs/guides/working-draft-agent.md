# Working Draft Agent Implementation Guide

The teammate's system prompt must include:

1. **Structured spec schema** — the sections it owns and their purposes (Overview, Components, Data Flows, Interfaces, Open Questions, Decision Log)
2. **Inline update protocol** — conversation agent sends structured diffs, teammate echoes one-line summaries
3. **Decision log format** — timestamp, decision, rationale, alternatives considered
4. **Edit discipline** — never rewrite sections wholesale; only targeted edits to preserve diff legibility

## Degraded Mode

If Agent Teams is unavailable (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` not set), the working-draft agent degrades to a subagent invoked periodically by the conversation agent.
