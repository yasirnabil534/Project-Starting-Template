---
name: load-context
description: Load the project's context store before doing work — reads project.yml, queries the Graphify knowledge graph for code structure, and reads Vault/Context for prescriptive rules, without scanning the whole codebase. Use at the start of a task or when context is unclear.
disable-model-invocation: true
---

# Load Context

Build a working understanding cheaply, before touching source files. The
context system is hybrid: **Graphify** for anything derived from the actual
code, **Vault** for anything prescriptive/human.

## Steps
1. Read `project.yml`. Note `project.type` (frontend/backend/fullstack) and read
   the tier blocks that apply, plus architecture, UI mode, and conventions.
2. For any `auto`/empty field, detect from manifests (`package.json`,
   `pyproject.toml`, `*.csproj`, `Cargo.toml`, `go.mod`, lockfiles). Fall back to
   the `defaults:` block.
3. **Code structure → Graphify:**
   - If `graphify` isn't installed, run the `setup-tooling` skill first.
   - If `graphify-out/graph.json` doesn't exist yet, build it: `graphify .`
     (full pipeline; AST-only, no LLM/API key required for code).
   - If it exists, read `graphify-out/GRAPH_REPORT.md` for the architecture
     overview and communities. For a specific question ("how does X work?",
     "what calls Y?"), don't hand-roll a search — use the **graphify skill**
     installed by `setup-tooling` (`graphify install --platform claude`
     already dropped it into this repo's skills); it knows the query/`explain`/
     `path` workflow against `graphify-out/graph.json` far better than a
     from-scratch grep would.
   - If the graph looks stale for the change at hand (new files not reflected),
     tell the user and offer to run `update-context` to refresh it.
4. **Prescriptive rules → Vault:** read `Vault/Context/Conventions.md`, and
   skim `Domain Glossary.md` + `API Contracts.md` + `Tech Stack.md`.
5. Use what the graph told you to locate relevant code; open only those files.

## Output
Briefly summarize: resolved stack, the 1-3 modules relevant to the task (from
the graph), and any context gaps you noticed.
