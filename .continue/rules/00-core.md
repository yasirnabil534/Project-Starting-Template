---
name: Core Protocol
alwaysApply: true
description: Read project context before code, defer to shared conventions (AGENTS.md)
---

Thin shim. The shared source of truth is **`AGENTS.md`** + **`project.yml`** +
**`graphify-out/`** + **`Vault/Context/`**. Read those; this file only
highlights the essentials for Continue specifically.

## The context system is hybrid: Graphify + Vault

- **Graphify** (`graphify-out/`, gitignored) owns everything derived from the
  actual code -- architecture, module map, call graphs, communities. It is
  generated (`graphify .` / `graphify . --update`), never hand-edited.
- **`Vault/`** (Obsidian) owns everything prescriptive/human -- conventions,
  domain glossary, API contracts, ADRs, and `Vault/Changelog.md` (a
  plain-language, newest-first log of what shipped, for the human returning
  to the project -- not for agent-to-agent handoff).
- If `graphify` or `uv` aren't installed yet, read and follow
  `.cursor/skills/setup-tooling/SKILL.md` first (don't wait to be asked).

## Before working

1. Read `project.yml` (stack, architecture, UI, conventions).
2. Read `graphify-out/GRAPH_REPORT.md` and query `graphify-out/graph.json`
   instead of scanning the whole repo. If missing/stale, read and follow
   `.cursor/skills/update-context/SKILL.md` to build/refresh it.
3. Read `Vault/Context/Conventions.md`, `Domain Glossary.md`,
   `API Contracts.md`, `Tech Stack.md` for the prescriptive rules.
4. Resolve any `auto`/empty `project.yml` field from manifests; fall back to
   its `defaults:` block. Never block on missing config.

## Given requirements for a new project/module/large feature

Plan before coding: read and follow
`.cursor/skills/write-prompt-plan/SKILL.md` first (or type `/plan`). It writes
phased, dependency-tracked prompt lists per tier to `.docs/` with a
migration-style registry so multiple people can track progress without
colliding. Only start implementing once asked to execute the plan.

## While working

- Follow `Vault/Context/Conventions.md` (canonical) and `AGENTS.md`.
- Language/frontend/markdown idioms auto-apply by file type from the other
  files in this `.continue/rules/` folder (`lang-*.md`, `frontend.md`,
  `markdown-style.md`) — same glob-scoped mechanism Cursor uses, mirrored
  here so Continue gets it too, not just this one always-on file.
- Match existing code style in the file you're editing.
- Keep changes small and focused; no drive-by refactors.

## No auto-invoked skills here -- read the file yourself

Continue doesn't have Cursor/Claude's model-invoked skill system, so the deep,
multi-step playbooks are not duplicated -- they live once, in
`.cursor/skills/<name>/SKILL.md` (identical copy in
`.claude/skills/<name>/SKILL.md`). When a task matches one of these, open and
follow that file directly instead of improvising:

`setup-tooling`, `write-prompt-plan`, `load-context`, `update-context`,
`bootstrap-project`, `scaffold-feature`, `run-tests`, `debug-issue`,
`review-changes`, `refactor`, `add-dependency`, `db-migration`,
`write-commit`, `generate-docs`, `record-decision`, `build-ui`.

The `/plan /context /sync-context /init /scaffold /test /debug /review /commit
/adr` prompts in `.continue/config.yaml` are shortcuts to the ones that also
have a slash command in Cursor/Claude Code.

## The context system is agent-maintained

- `Vault/` is yours to keep accurate; the user views it but does not edit it.
- Write notes as plain markdown; the Obsidian app is not required.
- Substitute real values for `{{title}}`/`{{date}}`/`{{time}}` template tokens
  -- never leave literal `{{...}}` tokens in a note.

## After meaningful changes

Read and follow `.cursor/skills/update-context/SKILL.md` (or type
`/sync-context`): regenerate the graph, update the drifted `Vault/Context/`
notes, add an ADR for any significant decision, and prepend a
`Vault/Changelog.md` entry if a feature/module just shipped.

## Never

Commit secrets. Overwrite a file without need. Trust code over context
without reconciling the two.
