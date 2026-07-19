# Project Template — context-driven, stack-agnostic agent setup

A reusable project template that makes AI coding agents **consistent across IDEs
and people**, **stack-agnostic**, and **token-efficient** by keeping the project's
long-term memory in an Obsidian vault instead of re-scanning the codebase every
session.

Works for **frontend, backend, or full-stack** projects (full-stack is the common
case) — any language and framework. The frontend tier targets **web**
(React/Next/Vue/Svelte/Angular), **mobile** (React Native/Expo), or **desktop**
(Electron/Tauri); the backend tier runs Node/Python/.NET/Rust/Go/…

## The three pillars

1. **`project.yml`** — a single, machine-readable declaration of your stack, with
   separate **`frontend:`** and **`backend:`** tiers (`project.type` picks which
   apply), plus architecture and UI mode. Everything is optional: leave a field as
   `auto`/empty and agents detect it; the `defaults:` block means the template
   works as a full-stack setup even with nothing filled in.
2. **`Vault/` (Obsidian)** — the project's memory, **agent-maintained and
   human-optional**. Agents read `Vault/Context/` **before** opening source files,
   navigating via the `Module Map` instead of globbing the whole tree, and keep it
   updated themselves. You don't have to touch it — but you *can* open it in
   Obsidian to browse the context. The Obsidian app is only a viewer; agents work
   with the underlying markdown directly. This is the token saver.
3. **`AGENTS.md`** — the shared, tool-agnostic source of truth for the protocol
   and conventions. `.cursor/` and `.claude/` are thin shims that defer to it, so
   every IDE and teammate behaves the same way.

## Layout

```
Template/
├── project.yml          # ← declare your stack here (or leave defaults)
├── AGENTS.md            # ← shared protocol + conventions (read by all agents)
├── README.md
├── .gitignore
├── .mcp.json            # MCP servers for Claude Code
├── .cursor/
│   ├── rules/           # 00-core + per-language idioms (lang-*.mdc) + md style
│   ├── skills/          # 15 skills: write-prompt-plan, load-context,
│   │                    #   update-context, bootstrap-project, scaffold-feature,
│   │                    #   run-tests, debug-issue, review-changes, refactor,
│   │                    #   add-dependency, db-migration, write-commit,
│   │                    #   generate-docs, record-decision, build-ui
│   ├── commands/        # /plan /context /sync-context /init /scaffold /test
│   │                    #   /debug /review /commit /adr
│   ├── hooks.json       # tidy markdown after edits
│   ├── hooks/           # hook scripts (Node, cross-platform)
│   └── mcp.json         # MCP servers for Cursor
├── .claude/
│   ├── CLAUDE.md        # thin shim → AGENTS.md + project.yml
│   ├── skills/          # same 15 skills
│   ├── agents/          # context-keeper, feature-builder, reviewer
│   ├── commands/        # same commands
│   └── settings.json    # permissions + post-edit hook
├── Vault/               # open THIS folder in Obsidian
│   ├── Home.md
│   ├── Context/         # ← read-first memory
│   │   ├── Tech Stack.md
│   │   ├── Architecture.md
│   │   ├── Module Map.md
│   │   ├── Conventions.md      # canonical conventions (all languages)
│   │   ├── Domain Glossary.md
│   │   └── API Contracts.md
│   ├── Decisions/       # ADRs (0001 explains the system)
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

1. **Declare your stack** (optional): edit `project.yml`. Or leave it — agents
   detect from manifests, and `defaults:` fills the rest.
2. **Open `Vault/` in Obsidian** to view/edit the context as a graph.
3. **Cursor**: open `Template/`. It loads rules, skills, commands, hooks, MCP.
4. **Claude Code**: run `claude` in `Template/`. It reads `CLAUDE.md`, `AGENTS.md`,
   skills, agents, commands, and `.mcp.json`.
5. Given requirements for a new project or a large feature, start with `/plan`
   to get a trackable prompt list before any code is written (see below).
6. Start a coding task with `/context` (or "use the load-context skill"); finish
   with `/sync-context` to keep the memory accurate.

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
session. Here, it reads a handful of short `Vault/Context/` notes and uses the
`Module Map` to open only the files it needs. The `update-context` skill keeps
those notes truthful after each change, so the savings compound.

## UI workflows

`project.yml` → `ui.mode`:

- `none` — backend only, no UI.
- `agent` — the agent designs and builds the UI from conventions.
- `figma` — the agent implements the design at `ui.figma` (uses Figma MCP /
  Code Connect when available).

## MCP servers

Configured for both agents (need `npx` for Node-based and `uvx` for Python-based
servers on your `PATH`):

| Server       | Runner | Purpose                              |
|--------------|--------|--------------------------------------|
| `filesystem` | npx    | Read/write the `Vault/`              |
| `git`        | uvx    | Inspect repo history                 |
| `fetch`      | uvx    | Fetch web pages                      |

Optional **Obsidian** MCP (read/write the vault via the Local REST API plugin) is
documented in `.claude/CLAUDE.md` — add your API key locally; never commit it.

## Reusing across projects

Copy this folder into a new repo, then update the hardcoded vault paths in
`.mcp.json` and `.cursor/mcp.json`, and reset `project.yml`. Because conventions
live in `AGENTS.md` + `Vault/Context/Conventions.md`, every project and teammate
inherits the same behavior.
