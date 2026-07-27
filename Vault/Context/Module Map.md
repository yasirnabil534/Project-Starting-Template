---
created: 2026-06-17
updated: 2026-07-27
type: context
tags:
  - context
  - navigation
  - superseded
---

# Module Map (superseded by Graphify)

> **This note is no longer the navigation index.** Module/directory structure
> is now derived from the actual code by **Graphify**, not hand-maintained
> here — a generated graph can't drift stale the way this table used to.
> Kept only so old `[[Module Map]]` links resolve to an explanation instead
> of a 404.

## Where to look instead
- `graphify-out/GRAPH_REPORT.md` — architecture overview, communities, god
  nodes. This is the equivalent of what used to live in this table.
- `graphify-out/graph.json` — query it (via the Graphify agent skill's
  query/`explain`/`path` commands) for precise lookups.
- If `graphify-out/` doesn't exist yet, run the `load-context` or
  `update-context` skill to build it (`graphify .`).

Architecture *pattern and rationale* (the "why", not the "where") still lives
in `[[Architecture]]`.
