# Documentation Philosophy

This document governs how documentation is written and organized in this project. All contributors — human and agent — follow these rules.

## Core Axiom

There is no distinction between human developers and coding agents. README.md is the starting place for everyone.

Agent-specific instruction files (CLAUDE.md, AGENTS.md, etc.) must contain only a single directive pointing to README.md. The sole exception: skill, agent, command, and asset files that are part of a coding agent plugin.

## Writing Style

- Be concise and direct. Assume competence.
- Lead with the actionable information. Background and rationale follow, not the other way around.
- Avoid duplicating content across files. Link instead.

## Organization

### Separate by Domain

Each documentation need gets its own file: project description, product requirements, feature roadmap, coding conventions, decision records, implementation guides, etc. Do not combine unrelated domains into a single document.

### Progressive Disclosure

Cognitive overload is a real concern for both humans and agents.

- **Top-level documents** contain concise, globally applicable directives and summaries.
- **Subdirectories and linked files** hold extensive instructions, details, and background.
- Use inline links next to directives when a single reference suffices (e.g., "Follow the [pull request process](guides/pr-process.md)").
- Use a markdown table as a directory index when listing multiple documents by topic (e.g., a decision log with columns for topic, decision, date, and slug).

### File Naming

Use `kebab-case.md` for documentation file names. `SCREAMING_CASE.md` is reserved for root-level tool files where the convention is expected (README.md, CLAUDE.md, AGENTS.md, etc.).

### File Prefixes

Prefer date prefixes (`YYYY-MM-DD-slug.md`) over monotonic counters (`001-slug.md`) for sequenced documents like decision records. Counter prefixes are problematic when documents are created in parallel branches--what do multiple decision documents sharing the same numerical prefix mean? Are they correlated or just a merge conflict? Date prefixes carry real information and tolerate concurrent creation gracefully — multiple documents sharing a date have a simple interpretation: were simply created around the same time.
