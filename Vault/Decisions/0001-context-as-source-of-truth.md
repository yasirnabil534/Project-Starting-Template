---
created: 2026-06-17
type: decision
tags:
  - adr
status: accepted
---

# 0001 — Vault context is the project's source of truth

**Status:** accepted
**Date:** 2026-06-17

## Context

Agents (and people across different IDEs) repeatedly re-read the codebase to
rebuild understanding, which wastes tokens and produces inconsistent behavior.

## Decision

Maintain a small, curated context store in `Vault/Context/` plus a machine-
readable `project.yml`. Agents read these **before** scanning source code, and
update them after meaningful changes. Coding conventions live once in
`Vault/Context/Conventions.md` + `AGENTS.md`; tool configs only point to them.

## Consequences

- Lower token use: navigation via `[[Module Map]]` instead of full-repo scans.
- Consistency: every agent/IDE follows the same shared conventions.
- New obligation: context must be kept in sync (see the `update-context` skill),
  or it drifts and misleads.

## Alternatives considered
- Rely on per-tool config only (`.cursor`, `.claude`) — rejected: duplicated and
  drifts between tools/people.
- No persistent context — rejected: that's the problem we're solving.
