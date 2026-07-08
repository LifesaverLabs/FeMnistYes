# CLAUDE.md

This repository is a multi-app workspace for Lifesaver Labs Public Benefit
Corporation mobile applications.

## Repository Layout

| Folder | Contents |
|--------|----------|
| `safeword-mobile/` | The Safeword Flutter app (iOS + Android). **All app-specific guidance lives in `safeword-mobile/CLAUDE.md` — read it before working on the app.** |
| `saferyes-mobile/` | The Safer Yes Flutter app (iOS + Android) — consent management and personal safety for couples. **All app-specific guidance lives in `saferyes-mobile/CLAUDE.md` — read it before working on the app.** |
| `.github/` | Shared GitHub Actions workflows (they run inside `safeword-mobile/` via `working-directory`) and issue/PR templates |

Root-level documents (`README.md`, `LICENSE.md`, `INTELLECTUAL_PROPERTY.md`,
`SECURITY.md`) apply to the whole repository.

## Repo-Wide Conventions

- **Shell**: Use `zsh` rather than `bash` for shell commands.
- **Commits**: ALWAYS ask for a Jira task code (e.g., "APP-61") before
  committing and prefix the first line with it, conventional-commit style
  (`APP-61: feat: ...`). Do NOT include Claude Code attribution or
  co-authoring in commit messages. Run the app's tests before any commit
  that touches that app.
- **Working directory**: Flutter commands (`flutter`, `dart`, `mise`) must
  run from inside the app folder (e.g., `safeword-mobile/`), not the repo
  root.
- **Copyright header for new source files**:
  ```dart
  // Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.
  ```
