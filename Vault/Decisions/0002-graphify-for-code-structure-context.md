---
created: 2026-07-27
type: decision
tags:
  - adr
status: accepted
---

# 0002 — Use Graphify for code-structure context; narrow the Vault to prescriptive knowledge

**Status:** accepted
**Date:** 2026-07-27

## Context

[[0001-context-as-source-of-truth]] made `Vault/Context/` — including a
hand-maintained `Module Map.md` and the structural parts of `Architecture.md`
— the source of truth agents read before scanning code. In practice, hand-
maintained structural notes drift: they're only as fresh as the last person
who remembered to run `update-context`, and describing code accurately in
prose is strictly harder than deriving it from the code itself.

Graphify (`graphifyy` on PyPI) turns a folder of code into a queryable
knowledge graph — nodes/edges via tree-sitter AST (no LLM/API key needed for
code), clustered into communities, with three outputs: `graph.html`
(interactive), `GRAPH_REPORT.md` (plain-language architecture summary), and
`graph.json` (persistent, queryable). It also ships its own agent skill
(`graphify install --platform cursor|claude`) with a battle-tested
query/`explain`/`path`/`--update` workflow, so agents don't need to hand-roll
graph queries.

## Decision

Split the context system by *nature*, not by tool:

- **Graphify** (`graphify-out/`, gitignored, regenerated locally per machine)
  owns everything **derived from the actual code**: architecture structure,
  module map, call graphs, communities. It is never hand-edited — only
  regenerated (`graphify .` / `graphify . --update`).
- **`Vault/`** (Obsidian, agent-maintained/human-optional, unchanged from
  0001) keeps everything **prescriptive/human**: `Conventions.md`, `Domain
  Glossary.md`, `API Contracts.md`, the architecture *pattern and rationale*
  (trimmed `Architecture.md`), and the ADR log.

`Vault/Context/Module Map.md` is retired to a pointer stub (old `[[Module
Map]]` links resolve to an explanation rather than 404ing) redirecting to
`graphify-out/GRAPH_REPORT.md`. A new `setup-tooling` skill bootstraps the
required tooling (Python → uv → Graphify, plus a best-effort Obsidian
install) automatically the first time the template is used on a machine.

Tooling is installed via `uv tool install graphifyy` (isolated) rather than a
bare `pip install`, per Graphify's own recommendation. The graph is queried
via CLI + reading its output files directly (`graphify-out/GRAPH_REPORT.md`,
`graph.json`) rather than wiring an MCP server — one less moving part, and the
files are already the artifact an agent would want to read anyway. Graph
regeneration is a skill agents run after meaningful changes (extending
`update-context`), not a git hook — keeps it explicit and reviewable rather
than firing on every commit.

## Consequences

- Structural context can't drift stale in the way prose could — it's
  regenerated from the code, not remembered.
- Lower maintenance burden: no more manually adding rows to a module map.
- New dependency: every machine needs `graphify` installed (handled by
  `setup-tooling`); the very first read on a fresh clone costs one full graph
  build instead of being instant.
- `graphify-out/` is gitignored (a local, disposable cache like `dist/`), so
  it does **not** participate in the prompt-list-style multi-person tracking
  that `.docs/*_prompt_list.md` and the Vault ADRs do — each contributor
  regenerates their own copy.
- The Vault is now smaller in scope (prescriptive only), which was the
  ambiguous part of 0001 in practice — this ADR narrows, not reverses, 0001.

## Alternatives considered
- Fully replace the Vault with Graphify (including Conventions/Glossary/API
  Contracts/ADRs) — rejected: those are authored rules and decisions, not
  something a code graph can discover; Graphify has no equivalent for them.
- Export Graphify's own `--obsidian` output into the same vault — rejected:
  reintroduces hundreds of auto-generated stubs into the human-facing vault,
  which contradicts "keep the Vault small and curated."
- Auto-rebuild the graph via a git hook — rejected in favor of an explicit
  skill call, so regeneration stays visible/reviewable rather than silent.
