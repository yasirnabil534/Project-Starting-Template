---
name: load-context
description: Load the project's context store before doing work — reads project.yml and Vault/Context to understand the stack, architecture, and module map without scanning the whole codebase. Use at the start of a task or when context is unclear.
disable-model-invocation: true
---

# Load Context

Build a working understanding cheaply, before touching source files.

## Steps
1. Read `project.yml`. Note `project.type` (frontend/backend/fullstack) and read
   the tier blocks that apply, plus architecture, UI mode, and conventions.
2. For any `auto`/empty field, detect from manifests (`package.json`,
   `pyproject.toml`, `*.csproj`, `Cargo.toml`, `go.mod`, lockfiles). Fall back to
   the `defaults:` block.
3. Read `Vault/Context/`: `Tech Stack`, `Architecture`, `Module Map`,
   `Conventions`, and skim `Domain Glossary` + `API Contracts`.
4. Use `Module Map` to locate relevant code; open only those files.
5. If `Vault/Context/` is missing or clearly stale, tell the user and offer to
   run `update-context` to build it.

## Output
Briefly summarize: resolved stack, the 1-3 modules relevant to the task, and any
context gaps you noticed.
