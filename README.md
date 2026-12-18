# Agent Memory Palace

Zero-dependency, tiered Markdown memory (`L0`–`L3`) and cross-harness skills for local CLI and IDE coding agents.

Built on plain-text files, POSIX search (`rg` / `grep`), and Git—with no background daemons, no vector databases, and no cloud uploads by default.

![Memory Tiers](docs/diagrams/memory-tiers.svg)

## Why Tiered Plain-Text Memory?

Long, unstructured context dumps degrade LLM recall: Liu et al. ([arXiv:2307.03172](https://arxiv.org/abs/2307.03172)) showed that models struggle to retrieve facts buried in the middle of large prompts, while Packer et al. ([arXiv:2310.08560](https://arxiv.org/abs/2310.08560)) demonstrated the value of explicit memory hierarchies that page context in and out.

Agent Memory Palace applies this principle to local developer tooling:
- **Bounded wake-up:** Agents read only `L0` (rules), `L1` (`critical.md`, ~200 tokens in AAAK format), and `L2` (`TASKS.md` + today's `YYYY-MM-DD.md`).
- **Deterministic lookup:** Older logs (`L3`: `graph.md`, `closets/`, `episodic/`, past daily logs) stay out of the prompt until queried via `bin/memory-search`.
- **Single source of truth for skills:** `skills/` installs to `$HOME/.agents/skills/` and symlinks safely into existing agent directories.

![Retrieval Flow](docs/diagrams/retrieval-flow.svg)

For the full design rationale, threat model, and literature comparison, read [docs/PAPER.md](docs/PAPER.md).

---

## 30-Second Install

Preview all changes first with `--dry-run`, then install:

```bash
git clone https://github.com/tussienorway/agent-memory-palace.git
cd agent-memory-palace
./install.sh --dry-run
./install.sh
```

`install.sh` creates `$HOME/memory/` from `templates/memory/` without overwriting existing user files (unless `--force` is passed, which takes a timestamped backup first), installs `bin/memory-search`, and links `skills/` into `$HOME/.agents/skills/`.

### Searching Memory (`bin/memory-search`)

```bash
# Search across L1 -> L3 in deterministic tier order
memory-search "auth-token"

# Search a custom memory directory
./bin/memory-search --dir /path/to/memory "migration"
```

---

## Supported Tools & Harnesses

| Harness | Global Rules (`L0`) | Skills Integration |
|---|---|---|
| **Antigravity** | `GEMINI.md` | `$HOME/.agents/skills/` |
| **Gemini CLI** | `GEMINI.md` | `$HOME/.gemini/skills/` (symlinked) |
| **Hermes Agent** | `SOUL.md` / `MEMORY.md` | `$HOME/.hermes/skills/productivity/` (symlinked) |
| **Codex** | `AGENTS.md` | `$HOME/.agents/skills/` |

---

## Security & Privacy Principles

- **Local-first by default:** All memory stays on disk in plain Markdown. Nothing is sent to external embedding APIs or hosted memory services.
- **No secrets in memory:** `L0` templates forbid storing credentials or tokens in memory files, and `.gitignore` excludes `.env`, `.env.*`, backups, and private logs.
- **Safe, idempotent installs:** `install.sh` never clobbers existing memory files without `--force` and a backup.

See [SECURITY.md](SECURITY.md) for reporting guidelines.

---

## Project Files

- [docs/PAPER.md](docs/PAPER.md) — Architecture paper and arXiv references
- [CONTRIBUTING.md](CONTRIBUTING.md) — Contribution guidelines and test suite instructions
- [CHANGELOG.md](CHANGELOG.md) — Release history (`v0.1.0`)
- [LICENSE](LICENSE) — MIT License
