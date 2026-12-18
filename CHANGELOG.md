# Changelog

All notable changes to Agent Memory Palace are documented in this file.

## [v0.1.0] - 2026-12-18

### Added
- Four-tier plain-text memory templates (`L0`–`L3`): `GEMINI.md`, `critical.md` (AAAK), `TASKS.md`, `graph.md`, `YYYY-MM-DD.md`, `closets/`, and `episodic/`.
- `bin/memory-search` for deterministic `L1` -> `L3` lexical lookup using `rg` or `grep`.
- Cross-harness skills (`skills/handoff/SKILL.md`, `skills/code-review/SKILL.md`) installed to `$HOME/.agents/skills/` with safe symlinking.
- `install.sh` with `--dry-run`, `--memory-dir`, `--skills-dir`, `--no-symlinks`, and `--force` (with timestamped backups).
- `docs/PAPER.md` architecture paper and SVG diagrams (`docs/diagrams/memory-tiers.svg`, `docs/diagrams/retrieval-flow.svg`).
- Automated test suite (`tests/test_suite.sh`) and GitHub Actions CI workflow.
