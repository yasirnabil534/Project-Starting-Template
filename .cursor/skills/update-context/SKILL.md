---
name: update-context
description: Refresh the project context store after changes so the vault stays an accurate, token-saving memory. Updates Tech Stack, Module Map, Architecture, API Contracts, and records decisions. Use after adding modules, changing architecture, or finishing a feature.
disable-model-invocation: true
---

# Update Context

Keep `Vault/Context/` truthful. Stale context is worse than none.

## Steps
1. Diff what changed in this session against the context notes.
2. Update the affected notes only:
   - New/renamed/removed module → `Vault/Context/Module Map.md`.
   - Architecture or data-flow change → `Vault/Context/Architecture.md`.
   - New/changed endpoint → `Vault/Context/API Contracts.md`.
   - Resolved stack detail → `Vault/Context/Tech Stack.md` (and `project.yml`).
   - New domain term → `Vault/Context/Domain Glossary.md`.
3. If a significant choice was made, create an ADR (use `record-decision`).
4. Keep notes short; prune anything no longer true.

## Quality bar
- Every new module appears in the Module Map with a one-line responsibility.
- `Tech Stack.md` matches `project.yml`.
- Don't duplicate code into notes — describe and link, don't paste.
