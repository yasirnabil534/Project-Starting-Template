# Project Template — context-driven, stack-agnostic agent setup

A reusable project template that makes AI coding agents **consistent across IDEs
and people**, **stack-agnostic**, and **token-efficient** by keeping the project's
long-term memory in a hybrid context system — a generated code graph plus a small
curated vault — instead of re-scanning the codebase every session.

Works for **frontend, backend, or full-stack** projects (full-stack is the common
case) — any language and framework. The frontend tier targets **web**
(React/Next/Vue/Svelte/Angular), **mobile** (React Native/Expo), or **desktop**
(Electron/Tauri); the backend tier runs Node/Python/.NET/Rust/Go/…

## The four pillars

1. **`project.yml`** — a single, machine-readable declaration of your stack, with
   separate **`frontend:`** and **`backend:`** tiers (`project.type` picks which
   apply), plus architecture and UI mode. Everything is optional: leave a field as
   `auto`/empty and agents detect it; the `defaults:` block means the template
   works as a full-stack setup even with nothing filled in.
2. **Graphify (`graphify-out/`, gitignored)** — code-structure context, *derived
   from the actual code*, not authored. `setup-tooling` bootstraps it (Python →
   `uv` → `graphify`) automatically the first time the template is used; agents
   then read `graphify-out/GRAPH_REPORT.md` and query `graphify-out/graph.json`
   instead of globbing the whole tree. Regenerated on demand (`update-context`),
   never hand-edited — see [[0002-graphify-for-code-structure-context]] (or
   `Vault/Decisions/0002-…`) for why.
3. **`Vault/` (Obsidian)** — the project's *prescriptive* memory (conventions,
   domain glossary, API contracts, decision log) **plus `Changelog.md`**, a
   plain-language, newest-first log of what shipped — so a returning user can
   catch up without reading code or ADRs. **Agent-maintained and
   human-optional**: you don't have to touch it, but you *can* open it in
   Obsidian to browse it. The Obsidian app is only a viewer; agents work with the
   underlying markdown directly.
4. **`AGENTS.md`** — the shared, tool-agnostic source of truth for the protocol
   and conventions. `.cursor/`, `.claude/`, and `.continue/` are thin shims that
   defer to it, so every IDE and teammate behaves the same way.

## Layout

```
Template/
├── project.yml          # ← declare your stack here (or leave defaults)
├── AGENTS.md            # ← shared protocol + conventions (read by all agents)
├── README.md
├── .gitignore           # ignores graphify-out/ (regenerate locally, not source of truth)
├── .mcp.json            # MCP servers for Claude Code
├── tools/
│   ├── setup-tooling.ps1    # Windows: bootstrap python -> uv -> graphify (+Obsidian)
│   └── setup-tooling.sh     # macOS/Linux: same, POSIX
├── graphify-out/        # ← GENERATED, gitignored: graph.html, GRAPH_REPORT.md, graph.json
├── .cursor/
│   ├── rules/           # 00-core + per-language idioms (lang-*.mdc) + md style
│   ├── skills/          # 16 skills: setup-tooling, write-prompt-plan, load-context,
│   │                    #   update-context, bootstrap-project, scaffold-feature,
│   │                    #   run-tests, debug-issue, review-changes, refactor,
│   │                    #   add-dependency, db-migration, write-commit,
│   │                    #   generate-docs, record-decision, build-ui
│   │                    #   (+ graphify's own bundled skill, installed by setup-tooling)
│   ├── commands/        # /plan /context /sync-context /init /scaffold /test
│   │                    #   /debug /review /commit /adr
│   ├── hooks.json       # tidy markdown after edits
│   ├── hooks/           # hook scripts (Node, cross-platform)
│   └── mcp.json         # MCP servers for Cursor
├── .claude/
│   ├── CLAUDE.md        # thin shim → AGENTS.md + project.yml
│   ├── skills/          # same 16 skills (+ graphify's bundled skill)
│   ├── agents/          # context-keeper, feature-builder, reviewer
│   ├── commands/        # same commands
│   └── settings.json    # permissions + post-edit hook
├── .continue/           # Continue.dev shim (no auto-invoked skills; rules
│   │                    #   point at .cursor/skills/*/SKILL.md instead)
│   ├── config.yaml      # models (user-filled), context providers, prompts
│   ├── rules/           # 00-core.md (shim → AGENTS.md, always on) +
│   │                    #   lang-*.md / frontend.md / markdown-style.md —
│   │                    #   glob-scoped mirrors of .cursor/rules/*.mdc, so
│   │                    #   Continue auto-applies idioms per file type too
│   └── mcpServers/mcp.json  # same 3 servers as .mcp.json / .cursor/mcp.json
├── Vault/               # open THIS folder in Obsidian — PRESCRIPTIVE half only
│   ├── Home.md
│   ├── Changelog.md     # ← human-facing: what shipped, newest first
│   ├── Context/         # ← read-first memory (the human/authored half)
│   │   ├── Tech Stack.md
│   │   ├── Architecture.md     # pattern + rationale only (structure → graphify-out/)
│   │   ├── Module Map.md       # retired: pointer stub → graphify-out/GRAPH_REPORT.md
│   │   ├── Conventions.md      # canonical conventions (all languages)
│   │   ├── Domain Glossary.md
│   │   └── API Contracts.md
│   ├── Decisions/       # ADRs (0001 + 0002 explain the hybrid system)
│   ├── Knowledge/       # reusable, non-project-specific lessons
│   ├── Daily/           # optional dev log
│   ├── Inbox/           # scratch
│   └── Templates/       # ADR, Module Note, Feature Spec, Daily Dev Log, …
└── .docs/               # generated PER TARGET PROJECT by write-prompt-plan
    ├── frontend_prompt_list.md   # migration-style, trackable AI prompt plan
    ├── backend_prompt_list.md    # (only the files for tiers that apply)
    └── mobile_prompt_list.md
```

## Quick start

1. **First time on a machine**: agents run `setup-tooling` automatically (don't
   wait to be asked) — it bootstraps Python → `uv` → `graphify`, installs
   Graphify's own agent skill into `.cursor/skills/` and `.claude/skills/`, and
   best-effort installs Obsidian. Safe to re-run; idempotent.
2. **Declare your stack** (optional): edit `project.yml`. Or leave it — agents
   detect from manifests, and `defaults:` fills the rest.
3. **Open `Vault/` in Obsidian** to browse the prescriptive context; open
   `graphify-out/graph.html` in a browser to browse the code graph.
4. **Cursor**: open `Template/`. It loads rules, skills, commands, hooks, MCP.
5. **Claude Code**: run `claude` in `Template/`. It reads `CLAUDE.md`, `AGENTS.md`,
   skills, agents, commands, and `.mcp.json`.
6. **Continue**: open `Template/` in VS Code/JetBrains with the Continue
   extension installed. It reads `.continue/config.yaml` + `.continue/rules/`
   + `.continue/mcpServers/mcp.json`. Add your own model first (`config.yaml`
   leaves `models:` commented out — API keys are per-person).
7. Given requirements for a new project or a large feature, start with `/plan`
   to get a trackable prompt list before any code is written (see below).
8. Start a coding task with `/context` (or "use the load-context skill"); finish
   with `/sync-context` to regenerate the graph and keep the vault accurate.

## Planning before building (`/plan`)

When you hand over requirements for a new project, module, or large feature,
agents run the `write-prompt-plan` skill **before writing code**. It splits the
work by tier into `.docs/frontend_prompt_list.md` / `backend_prompt_list.md` /
`mobile_prompt_list.md` (only the files for tiers that apply), each containing:

- A **migration-style registry table** — sequential codes (`FE-0001`, …),
  grouped into scopes, with `[ ] PENDING` / `[x] DONE` status per row.
- One **boxed prompt block** per code: exact files to create, dependencies,
  what comes next, and a verify step — small enough to execute in one shot.

This makes multi-person work safe: everyone reads the same registry to see
what's done and what's next, claims the lowest pending code in their scope, and
commits status changes immediately — the same discipline as tracking database
migrations. Retrofit prompts get inserted with a letter suffix (`BE-0009A`)
without renumbering everything else.

Generating the plan and executing it are separate steps — nothing gets built
until you ask the agent to execute a specific prompt or the whole plan.

## How the token saving works

Without this, an agent re-derives the architecture by reading many files every
session. Here, it reads `graphify-out/GRAPH_REPORT.md` (a few KB, generated
straight from the code — architecture overview, communities, god nodes) plus a
handful of short `Vault/Context/` notes, then opens only the files the graph
pointed at. The `update-context` skill regenerates the graph and keeps the
vault notes truthful after each change, so the savings compound — and because
the graph is generated rather than hand-written, it can't silently go stale the
way prose notes could.

## Graphify: how the code-structure half works

- **First read on a fresh clone**: `graphify .` does a full build (tree-sitter
  AST — no LLM/API key needed for code) and writes `graphify-out/{graph.html,
  GRAPH_REPORT.md, graph.json}`.
- **After that**: `graphify . --update` re-extracts only new/changed files —
  fast, incremental, still no key required.
- **Querying**: don't grep the graph by hand — Graphify installs its own agent
  skill (`graphify install --platform cursor|claude`, done by `setup-tooling`)
  with a real `query`/`explain`/`path` workflow against `graphify-out/graph.json`.
- **Not committed**: `graphify-out/` is gitignored, like a build artifact —
  it's fully derived from the code, so every contributor regenerates their own.

## UI workflows

`project.yml` → `ui.mode`:

- `none` — backend only, no UI.
- `agent` — the agent designs and builds the UI from conventions.
- `figma` — the agent implements the design at `ui.figma` (uses Figma MCP /
  Code Connect when available).

## MCP servers

Configured identically for all three agents (need `npx` for Node-based and
`uvx` for Python-based servers on your `PATH`):

| Server       | Runner | Purpose                              |
|--------------|--------|--------------------------------------|
| `filesystem` | npx    | Read/write the `Vault/`              |
| `git`        | uvx    | Inspect repo history                 |
| `fetch`      | uvx    | Fetch web pages                      |

Defined three times, once per tool (`.mcp.json`, `.cursor/mcp.json`,
`.continue/mcpServers/mcp.json`), because each tool expects its own file —
Continue happens to accept the same JSON shape Cursor/Claude use, so it's a
straight copy, not a re-derivation.

Optional **Obsidian** MCP (read/write the vault via the Local REST API plugin) is
documented in `.claude/CLAUDE.md` — add your API key locally; never commit it.

## Rules across the three tools

Cursor natively auto-applies `.cursor/rules/*.mdc` by file glob (a `.py` file
pulls in `lang-python.mdc`, a `.tsx` file pulls in `frontend.mdc`, etc.).
Continue has the identical mechanism, but can only load rules from its own
`.continue/rules/` folder, so the language/frontend/markdown-style rules are
mirrored there (`lang-*.md`, `frontend.md`, `markdown-style.md`) — same
globs, same content, just Continue's frontmatter shape. **`.cursor/rules/*.mdc`
is canonical; if you edit one, mirror the change into the matching
`.continue/rules/*.md` file.** Claude Code has no glob-scoped rule loader at
all, so `CLAUDE.md` just points at `AGENTS.md` and the agent is expected to
apply the right idioms from context. Skills (`write-prompt-plan`, `refactor`,
etc.) are the opposite: those stay single-source in `.cursor/skills/` /
`.claude/skills/` and Continue's `00-core.md` just tells the model to open
them directly, because they're long playbooks read on demand rather than
short idioms injected into every request.

## Reusing across projects

Copy this folder into a new repo and reset `project.yml`. That's it — the three
MCP files (`.mcp.json`, `.cursor/mcp.json`, `.continue/mcpServers/mcp.json`) use
**paths relative to the project root**, so they work wherever the folder lands
and need no editing. (They used to hardcode one machine's absolute path, which
silently broke MCP for everyone else; keep them relative.)

Because conventions live in `AGENTS.md` + `Vault/Context/Conventions.md`, every
project, tool, and teammate inherits the same behavior.
