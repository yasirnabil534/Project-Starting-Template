---
name: Markdown Style (vault notes)
description: Markdown conventions for vault notes
globs: "Vault/**/*.md"
alwaysApply: false
---

<!-- Mirrors .cursor/rules/markdown-style.mdc -- keep both in sync. -->

# Markdown Style (vault notes)

- One `#` H1 per note matching its title; ATX headings only.
- YAML frontmatter at the top with at least `created`, `type`, `tags`.
- Link related notes with `[[wiki-links]]` (title only, no path).
- No trailing whitespace; end with a single newline.
- Keep `Context/` notes short — they are read every session.
