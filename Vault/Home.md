---
created: 2026-06-17
type: context
tags:
  - moc
  - home
---

# 🏠 Project Context Vault

This vault is **half** of the project's long-term memory — the prescriptive,
human-curated half. The other half, code structure, lives outside the vault
in Graphify's generated graph (`graphify-out/`). See
[[0002-graphify-for-code-structure-context]] for why it's split this way.
Open this folder as a vault in Obsidian if you want to browse it; agents read
it directly either way.

## 👋 Catching up? Start here

- [[Changelog]] — plain-language log of what shipped, newest first. Read this
  first if you're returning to the project after time away.

## Read-first context (the prescriptive half — this vault)

- [[Tech Stack]] — resolved stack (mirrors `project.yml`)
- [[Architecture]] — architecture *pattern and rationale* only (not structure)
- [[Conventions]] — canonical coding conventions
- [[Domain Glossary]] — shared vocabulary
- [[API Contracts]] — exposed/consumed interfaces

## Read-first context (the derived half — outside this vault)

- `graphify-out/GRAPH_REPORT.md` — architecture overview, communities, god
  nodes (what [[Module Map]] used to be, but always fresh)
- `graphify-out/graph.json` — query it via the Graphify agent skill for
  precise lookups
- Missing or stale? Run the `update-context` skill (`graphify .` / `graphify
  . --update`) — never hand-edit it.

## Decisions

- [[0001-context-as-source-of-truth]] — why this vault exists
- [[0002-graphify-for-code-structure-context]] — why structure moved to Graphify
- New decisions → `Decisions/` (template: `Templates/ADR`)

Decisions explain **why**; [[Changelog]] explains **what shipped**. Don't
conflate the two — an ADR can outlive many changelog entries.

## Other spaces

- `Knowledge/` — reusable lessons (not project-specific)
- `Daily/` — optional dev log
- `Inbox/` — scratch captures to file later

## How it works

1. `project.yml` (repo root) declares the stack; empty/`auto` fields are detected,
   and `defaults:` make it work with nothing filled in.
2. `AGENTS.md` tells every agent to read `project.yml` + Graphify's output +
   this vault's `Context/` notes, in that order, first.
3. If `graphify`/`uv` aren't installed yet, the `setup-tooling` skill
   bootstraps them automatically.
4. After meaningful changes, agents run the `update-context` skill to keep
   the graph and these notes accurate.

## Optional Dataview dashboards

Install the **Dataview** plugin to make these live.

```dataview
TABLE status, created
FROM "Decisions"
SORT created DESC
```
