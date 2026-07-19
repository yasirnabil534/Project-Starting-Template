---
created: 2026-06-17
type: context
tags:
  - moc
  - home
---

# 🏠 Project Context Vault

This vault is the project's **long-term memory**. Agents read it before scanning
code, which keeps behavior consistent and saves tokens. Open this folder as a
vault in Obsidian.

## Read-first context (the memory)

- [[Tech Stack]] — resolved stack (mirrors `project.yml`)
- [[Architecture]] — how the system is shaped
- [[Module Map]] — where everything lives (navigate from here)
- [[Conventions]] — canonical coding conventions
- [[Domain Glossary]] — shared vocabulary
- [[API Contracts]] — exposed/consumed interfaces

## Decisions

- [[0001-context-as-source-of-truth]] — why this vault exists
- New decisions → `Decisions/` (template: `Templates/ADR`)

## Other spaces

- `Knowledge/` — reusable lessons (not project-specific)
- `Daily/` — optional dev log
- `Inbox/` — scratch captures to file later

## How it works

1. `project.yml` (repo root) declares the stack; empty/`auto` fields are detected,
   and `defaults:` make it work with nothing filled in.
2. `AGENTS.md` tells every agent to read `project.yml` + `Context/` first.
3. After meaningful changes, agents run the `update-context` skill to keep these
   notes accurate.

## Optional Dataview dashboards

Install the **Dataview** plugin to make these live.

```dataview
TABLE status, created
FROM "Decisions"
SORT created DESC
```
