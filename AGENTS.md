# Agent Guidance (shared source of truth)

Instructions for **any** AI agent working in this repo — Cursor, Claude Code, or
anything else that reads `AGENTS.md`. Tool-specific files (`.cursor/rules/`,
`.claude/CLAUDE.md`) are thin shims that defer to this file. Everyone on the team
gets the same behavior because the rules live here, once.

## 0. The vault is yours to maintain

`Vault/` is **agent-maintained, human-optional**. The user does not edit it — you
do. They may open it in Obsidian to view the context, but never assume they will.
You read and write the notes as plain markdown files directly; the Obsidian app is
not required. Two consequences:

- **You** are responsible for keeping the context accurate (see §4). Don't wait to
  be asked — refresh it as part of finishing work.
- When you create a note from a template in `Vault/Templates/`, **substitute real
  values** for tokens like `{{title}}`, `{{date}}`, `{{time}}`. Those tokens are
  only auto-filled when a human inserts a template inside Obsidian; written by you,
  they would be left as literal text. Never leave `{{...}}` placeholders in a note.

## 1. Read context before code (token discipline)

This repo keeps its long-term memory in an Obsidian vault so you don't have to
re-scan the whole codebase every session. **Before exploring source files:**

1. Read `project.yml` — the stack/architecture/UI declaration.
2. Read the notes in `Vault/Context/`:
   - `Tech Stack.md` — resolved stack
   - `Architecture.md` — how the system is shaped
   - `Module Map.md` — what each directory/module does (use this to navigate
     instead of globbing the entire tree)
   - `Conventions.md` — the canonical coding conventions (all languages)
   - `Domain Glossary.md`, `API Contracts.md`
3. Only open source files you actually need for the task. Prefer the Module Map
   over broad searches.

If `Vault/Context/` is missing or stale, build/refresh it first (see §5).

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
  are in `.cursor/rules/lang-*.mdc` and frontend idioms in `frontend.mdc`.
- Match existing code style in a file over any global preference.
- Small, focused changes; no unrelated refactors.
- Tests use the `conventions.test_framework` from `project.yml`.
- Commits follow `conventions.commit_style` (default: Conventional Commits).
- Never commit secrets. Keep API keys/tokens out of version control.

## 5. Keep context in sync

After a meaningful change (new module, changed architecture, new API, key
decision), update the vault so the memory stays accurate:

- New/changed module → update `Vault/Context/Module Map.md`.
- Architectural change → update `Vault/Context/Architecture.md`.
- Significant decision → add an ADR in `Vault/Decisions/` (template in
  `Vault/Templates/ADR.md`).
- New domain term → add to `Vault/Context/Domain Glossary.md`.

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
