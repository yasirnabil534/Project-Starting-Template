# CLAUDE.md

Thin shim. The shared source of truth is **`AGENTS.md`** + **`project.yml`** +
**`graphify-out/`** + **`Vault/Context/`**. Read those; this file only highlights
the essentials.

## Protocol (token discipline)

The context system is hybrid: **Graphify** generates code-structure context
(architecture/module map, derived — never hand-edited); **Vault** holds
prescriptive/human content (conventions, glossary, API contracts, ADRs —
agent-maintained, human-optional).

1. Read `project.yml` for the stack/architecture/UI/conventions.
2. If `graphify`/`uv` are missing, run the `setup-tooling` skill first
   (automatically, don't wait to be asked).
3. Read `graphify-out/GRAPH_REPORT.md` and query `graphify-out/graph.json`
   before scanning code, instead of globbing the whole repo. If it's missing
   or stale, build/update it via `update-context`.
4. Read `Vault/Context/` (Conventions, Domain Glossary, API Contracts, Tech
   Stack) for the prescriptive rules.
5. Resolve `auto`/empty `project.yml` fields from manifests; fall back to its
   `defaults:` block. Never block on missing config.
6. Follow `Vault/Context/Conventions.md` (canonical). Match existing file style.
7. After meaningful changes, run the `update-context` skill so both engines
   stay accurate (regenerate the graph; update Tech Stack, API Contracts,
   Domain Glossary, ADRs in the vault; prepend a plain-language entry to
   `Vault/Changelog.md` if a feature/module just shipped, so a returning user
   can catch up).

**Given requirements for a new project/module/large feature, plan before
coding**: run `write-prompt-plan` first. It writes phased, dependency-tracked
prompt lists per tier to `.docs/` with a migration-style registry so multiple
people can track progress. Only start implementing once the user asks you to
execute the plan.

The vault is **agent-maintained, human-optional**: the user views it but does not
edit it, and the Obsidian app is not required. When creating a note from a
template, substitute real values for `{{title}}`/`{{date}}`/`{{time}}` — never
leave literal `{{...}}` tokens.

## UI

Honor `ui.mode` in `project.yml`: `none` (skip), `agent` (design it yourself),
`figma` (implement from `ui.figma` using Figma tooling). Use the `build-ui` skill.

## Tools

- **Skills** (`.claude/skills/`): `setup-tooling`, `write-prompt-plan`,
  `load-context`, `update-context`, `bootstrap-project`, `scaffold-feature`,
  `run-tests`, `debug-issue`, `review-changes`, `refactor`, `add-dependency`,
  `db-migration`, `write-commit`, `generate-docs`, `record-decision`, `build-ui`.
- **Subagents** (`.claude/agents/`): `context-keeper`, `feature-builder`, `reviewer`.
- **Commands** (`.claude/commands/`): `/plan`, `/context`, `/sync-context`,
  `/init`, `/scaffold`, `/test`, `/debug`, `/review`, `/commit`, `/adr`.
- **MCP** (`.mcp.json`): `filesystem` (Vault), `git`, `fetch`.

## Optional: Obsidian MCP

Install the **Local REST API** plugin, then add to `.mcp.json` (keep the key out
of version control):

```json
"obsidian": {
  "command": "uvx",
  "args": ["mcp-obsidian"],
  "env": { "OBSIDIAN_API_KEY": "<your-key>", "OBSIDIAN_HOST": "127.0.0.1", "OBSIDIAN_PORT": "27124" }
}
```

## Safety

Never commit secrets. Ask before deleting files or large/destructive changes.
