# Brainstorm Skill Implementation Guide

The skill file (`skills/brainstorm.md`) must:

1. Check for Agent Teams availability (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS`)
2. Start canvas-server and draft-renderer as background processes (Phase 2+), capturing PIDs
3. Include the complete agent briefing as a multi-line section: topic, active tools, canvas-ctl reference, awareness format, working-draft communication protocol
4. Be self-contained — after reading it, the conversation agent knows exactly what tools are available and how to use them without additional explanation
