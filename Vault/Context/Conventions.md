---
created: 2026-06-17
type: context
tags:
  - context
  - conventions
---

# Conventions

> Canonical, language-agnostic conventions for this project. This is what makes
> everyone's output consistent across IDEs and people. Language-specific idioms
> live in `.cursor/rules/lang-*.mdc` and defer to this note.

## Code
- Keep changes small and focused; no drive-by refactors.
- Match the existing style of the file you're editing.
- Prefer clear names over comments; comment only non-obvious intent.
- Handle errors explicitly; never swallow exceptions silently.
- No secrets in code or config; use environment variables.

## Project layout
- Follow the structure surfaced by `graphify-out/GRAPH_REPORT.md` (regenerate
  via `update-context` if it's missing or stale — see `[[Module Map]]` for why
  this isn't hand-maintained anymore).
- New code goes in the module that owns its responsibility; create a new module
  only when none fits.

## Naming
- Files/dirs: follow the language's idiomatic case (see `lang-*` rules).
- Be consistent within a layer; don't mix conventions.

## Testing
- Use the `conventions.test_framework` from `project.yml`.
- Every behavior change ships with a test.
- Name tests after the behavior, not the function.

## Git
- Commit style: Conventional Commits (`feat:`, `fix:`, `refactor:`, `docs:`,
  `test:`, `chore:`) unless `project.yml` says `plain`.
- One logical change per commit.

## Reviews
- 🔴 Critical (must fix), 🟡 Suggestion, 🟢 Nice-to-have.
