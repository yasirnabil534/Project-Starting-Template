---
name: setup-tooling
description: Bootstrap the tooling this template needs (Python, uv, Graphify, and a best-effort Obsidian install) by running the cross-platform setup script. Use automatically the first time this template is used in a session, and whenever the graphify or uv command is missing.
---

# Setup Tooling

This template uses **Graphify** for code-structure context (see `load-context`)
and **Obsidian** for the human-facing Vault. Both need local tooling. Run this
automatically — don't wait to be asked — the first time you touch this
template in a session, or whenever a step below needs a missing tool.

## Steps

1. Detect the OS/shell you're running in.
2. Run the matching script from `tools/`:
   - Windows / PowerShell → `powershell -ExecutionPolicy Bypass -File tools/setup-tooling.ps1`
   - macOS / Linux → `bash tools/setup-tooling.sh`
3. The script is idempotent: it checks Python → `uv` → `graphify` in order,
   installs Graphify's own bundled agent skill into both `.cursor/skills/` and
   `.claude/skills/` (`graphify install --platform cursor|claude` — this is
   how you get the real query/update/explain/path workflow, don't hand-write
   it), then best-effort installs Obsidian (skips silently if there's no
   supported installer — Obsidian is optional; Graphify is not).
4. If the script reports a tool still `MISSING` after running (e.g. no
   `winget`/`brew`/`apt` available, or no admin rights), tell the user exactly
   which tool failed and the manual install link from the script's output —
   don't silently continue as if it succeeded.
5. Once `graphify` is confirmed present, hand off to `load-context` (it builds
   the initial graph if `graphify-out/` doesn't exist yet).

## Rules
- Never install silently without summarizing what you installed — the script
  already prints each step; surface that summary to the user.
- This is a one-time-per-machine setup, not per-task: skip re-running if the
  previous summary in this session showed everything present.
- Don't attempt to install Obsidian on an OS without a supported path (e.g.
  Linux with no `brew`) — just note it's optional and move on.
