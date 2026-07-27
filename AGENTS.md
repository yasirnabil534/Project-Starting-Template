# Agent Guidance (shared source of truth)

Instructions for **any** AI agent working in this repo — Cursor, Claude Code,
Continue, or anything else that reads `AGENTS.md`. Tool-specific files
(`.cursor/rules/`, `.claude/CLAUDE.md`, `.continue/rules/`) are thin shims that
defer to this file. Everyone on the team gets the same behavior because the
rules live here, once.

## 0. The context system is hybrid: Graphify + Vault

This repo's long-term memory has two engines with different jobs — don't blur
them:

- **Graphify** (`graphify-out/`) owns everything **derived from the actual
  code**: architecture, module map, call graphs, communities. It is generated
  by the `graphify` CLI, not hand-written, so it can't drift stale the way
  prose can — you regenerate it instead of editing it. It is a local, disposable
  cache (gitignored): every machine rebuilds its own copy.
- **`Vault/`** (Obsidian) owns everything **prescriptive/human**: coding
  conventions, the domain glossary, API contracts, and the decision log
  (ADRs). This is agent-maintained, human-optional — the user does not edit
  it, you do. They may open it in Obsidian to view it, but never assume they
  will; you read and write the notes as plain markdown directly, and the
  Obsidian app is not required. When you create a note from a template in
  `Vault/Templates/`, **substitute real values** for tokens like `{{title}}`,
  `{{date}}`, `{{time}}` — those are only auto-filled by the Obsidian app, so
  written by you they must not be left as literal `{{...}}` text.

**Tooling bootstrap:** if the `graphify` or `uv` command is missing, run the
`setup-tooling` skill automatically (don't wait to be asked) before relying on
the graph — it installs Python → uv → Graphify, and best-effort installs
Obsidian, idempotently.

You are responsible for keeping both engines accurate (see §5). Don't wait to
be asked — regenerate the graph and refresh the vault notes as part of
finishing work.

## 1. Read context before code (token discipline)

**Before exploring source files:**

1. Read `project.yml` — the stack/architecture/UI declaration.
2. If `graphify-out/` doesn't exist yet (or looks stale for the change you're
   about to make), build/update it first — see the `update-context` skill.
3. Read the **code-structure context from Graphify**:
   - `graphify-out/GRAPH_REPORT.md` — architecture overview, communities, god
     nodes; use this to navigate instead of globbing the entire tree.
   - `graphify-out/graph.json` — query it for precise lookups (a specific
     node's connections, a community's members) instead of opening files
     speculatively.
4. Read the **prescriptive context from the Vault**:
   - `Vault/Context/Tech Stack.md` — resolved stack
   - `Vault/Context/Conventions.md` — the canonical coding conventions (all languages)
   - `Vault/Context/Domain Glossary.md`, `API Contracts.md`
5. Only open source files you actually need for the task, guided by what the
   graph told you.

## 2. Plan before building: prompt lists

**Whenever the user hands you requirements for a new project, module, or large
feature — before writing any code — run the `write-prompt-plan` skill.** It
breaks the requirements into a phased, dependency-tracked list of small AI
prompts (one per file/feature-slice), split by tier, and writes them to a
`.docs/` folder at the target project's root:

- `.docs/frontend_prompt_list.md` — if a web frontend tier applies
- `.docs/backend_prompt_list.md` — if a backend tier applies
- `.docs/mobile_prompt_list.md` — if the frontend platform is mobile

Each file contains a **migration-style registry** (sequential codes, scopes,
titles, `[ ] PENDING` / `[x] DONE` status) plus one boxed prompt block per
code, mirroring how database migrations are tracked — so when **multiple
people** work on the same project, everyone reads the same registry to see
what's done, what's next, and what depends on what, instead of guessing or
colliding. Only start implementing prompts when the user asks you to execute
the plan; generating the plan and executing it are separate steps.

## 3. Resolve the stack from `project.yml`

A project may be **frontend, backend, or full-stack** (full-stack is the common
case). `project.type` says which tiers apply: read the `frontend:` block, the
`backend:` block, or both. For library/cli projects the `backend:` block
describes the (non-UI) stack.

For any field set to `auto` or empty:

1. Detect from the repo per tier:
   - Frontend: `package.json` + framework deps and the platform —
     web (react/next/vue/svelte/angular + `vite.config`/`next.config`),
     mobile (`react-native`/`expo`, `app.json`, Metro), or
     desktop (`electron`/`@tauri-apps`, `src-tauri/`).
   - Backend: `package.json`/`pyproject.toml`/`*.csproj`/`Cargo.toml`/`go.mod`,
     framework imports, ORM config, CI files.
   - Monorepo: workspaces (`pnpm-workspace.yaml`, `turbo.json`, `nx.json`).
2. If detection finds nothing, use the matching `defaults:` sub-block.
3. When you resolve something meaningful, offer to write it back into
   `project.yml` and `Vault/Context/Tech Stack.md` so it's cached next time.

**Develop-with-nothing rule:** if `project.yml` is untouched, `defaults:` defines
a working full-stack setup. Never block waiting for the user to fill it in.

**Full-stack rule:** keep the frontend↔backend contract in sync. When you change
an API, update both the server and its callers, and reflect it in
`Vault/Context/API Contracts.md`.

## 4. Conventions (apply regardless of tier or language)

- Follow `Vault/Context/Conventions.md` as the canonical guide; language idioms
  are in `.cursor/rules/lang-*.mdc`, frontend idioms in `frontend.mdc`, and
  vault markdown style in `markdown-style.mdc`. Cursor auto-applies these by
  file-glob natively. Continue gets the same auto-apply-by-glob behavior via
  mirrored copies in `.continue/rules/lang-*.md` / `frontend.md` /
  `markdown-style.md` (Continue can only load rules from its own
  `.continue/rules/` folder, not arbitrary paths) -- if you edit one side,
  mirror the change to the other so they don't drift. Claude Code has no
  glob-scoped rule loader, so it relies on `CLAUDE.md` pointing here and the
  agent applying idioms manually.
- Match existing code style in a file over any global preference.
- Small, focused changes; no unrelated refactors.
- Tests use the `conventions.test_framework` from `project.yml`.
- Commits follow `conventions.commit_style` (default: Conventional Commits).
- Never commit secrets. Keep API keys/tokens out of version control.

## 5. Keep context in sync

After a meaningful change (new module, changed architecture, new API, key
decision), refresh **both** engines so the memory stays accurate:

- New/changed module or architecture change → **regenerate the graph**
  (`graphify . --update`, or a full rebuild if it's the first run) rather than
  hand-editing anything — the graph is derived, not authored.
- New/changed API → update `Vault/Context/API Contracts.md`.
- Significant decision → add an ADR in `Vault/Decisions/` (template in
  `Vault/Templates/ADR.md`).
- New domain term → add to `Vault/Context/Domain Glossary.md`.
- Stack change → update `Vault/Context/Tech Stack.md` and `project.yml`.
- **Finished a feature/module/meaningful chunk of work** → prepend a short,
  plain-language entry to `Vault/Changelog.md` (newest first) so a user
  returning to the project can see what shipped without reading code or
  ADRs. This is for the human, not for agent-to-agent handoff — keep it to
  1-3 sentences, no file lists or diffs.

Use the `update-context` skill to do this consistently.

## 6. UI work

Honor `ui.mode` in `project.yml`:

- `none` → do not build UI.
- `agent` → design and implement the UI yourself, following conventions.
- `figma` → implement from the Figma source in `ui.figma` (use the Figma MCP /
  Code Connect tooling when available).

## 7. Safety

- Ask before deleting files or making large/destructive changes.
- Treat `project.yml` and `Vault/Context/` as authoritative; if code and context
  disagree, reconcile and flag it rather than silently trusting one.
