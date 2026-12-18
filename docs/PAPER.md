# Tiered Plain-Text Memory for Local CLI Agents: Bounded Wake-Up Context, Deterministic Retrieval, and Cross-Harness Skills

**Date:** 2026-12-18  
**Project:** Agent Memory Palace (`v0.1.0`)

## Abstract

Local CLI and IDE coding agents lose state between sessions. Loading full conversation logs into every prompt degrades reasoning quality, increases latency, and wastes context budget, while external vector databases introduce background services, embedding drift, and opacity. We describe **Agent Memory Palace**, a zero-dependency, plain-text memory architecture built on Markdown files and POSIX search tools (`rg`/`grep`). The system separates agent state into four explicit tiers (`L0`–`L3`): global behavioral invariants (`L0`), a compact ~200-token wake-up snapshot (`L1`), active daily Wing/Hall/Room logs and task queues (`L2`), and an on-demand archive (`L3`) queried only when older history is needed. Paired with a canonical `$HOME/.agents/skills/` directory symlinked across harnesses, the design keeps wake-up context bounded, makes every memory artifact human-editable and Git-diffable, and eliminates cloud uploads by default.

---

## 1. Problem Statement

Interactive coding agents operate across short-lived terminal sessions and multiple harnesses (IDE assistants, standalone CLI agents, and scheduled background runners). Without externalized state, each session starts cold and repeats earlier discovery. Conversely, naive append-only memory files grow unboundedly. As Liu et al. (2023) demonstrate, language model performance degrades significantly when relevant facts are buried in the middle of long contexts rather than placed near the start or end.

Practical local memory for CLI agents therefore requires four properties:

1. **Bounded wake-up cost:** Session startup must read a small, predictable set of files regardless of how many months of history exist.
2. **Deterministic retrieval:** When older facts are needed, lookup should be exact, fast, and inspectable—returning line numbers and file paths rather than opaque similarity scores.
3. **Human auditability:** Users must be able to read, edit, and version-control every memory file with standard text editors and `git`.
4. **Cross-harness portability:** Rules and reusable workflows (`SKILL.md`) should work across multiple agent CLIs without duplicating files.

---

## 2. Related Work

Several lines of research address long-horizon agent state:

- **Interleaved reasoning and acting:** Yao et al. (2022) established the ReAct pattern, showing how external tool calls allow language models to retrieve facts on demand rather than relying solely on parametric memory or static prompts.
- **Episodic memory streams:** Park et al. (2023) introduced a memory stream with reflection and retrieval scoring for generative agents, while Zhong et al. (2023) proposed MemoryBank with temporal decay inspired by forgetting curves.
- **Context-window management:** Liu et al. (2023) documented the "lost in the middle" phenomenon, motivating strict curation of what enters the active prompt. Packer et al. (2023) framed the LLM context window as an operating-system memory hierarchy in MemGPT, paging data between fast main context and external storage.
- **Agentic memory organization:** Xu et al. (2025) explored structured, interconnected memory notes (A-MEM) where new entries link dynamically to existing knowledge.

Agent Memory Palace adapts the hierarchical paging insight of MemGPT and on-demand tool retrieval of ReAct to a **zero-daemon, plain-text local filesystem** tailored for software engineering workflows.

---

## 3. Four-Tier Architecture (L0–L3)

The memory hierarchy separates always-loaded invariants from on-demand history:

![Memory Tiers](diagrams/memory-tiers.svg)

### L0 — Identity and Invariants
`L0` consists of global harness instructions (`GEMINI.md` or `SOUL.md`). It defines non-negotiable operational rules: backup-before-edit policies, secret-handling prohibitions, output formatting preferences, and the startup routine telling the agent which `L1`/`L2` files to read. `L0` changes rarely and is loaded by the harness at session start.

### L1 — Bounded Wake-Up State (`critical.md`)
`L1` is a single file (`$HOME/memory/critical.md`) kept around ~200 tokens using a dense key-value notation (**AAAK**: `TEAM`, `PROJ`, `DECISIONS`, `BLOCKERS`, `UPDATED: YYYY-MM-DD`). Because `L1` is read on every wake-up, strict brevity prevents context bloat and keeps high-signal constraints at the top of the prompt.

### L2 — Active Daily Logs and Task Queue (`YYYY-MM-DD.md`, `TASKS.md`)
`L2` captures active work using a spatial metaphor:
- **Wing:** Project or domain (`## Wing: <project>`)
- **Hall:** Subsystem or workstream (`### Hall: <area>`)
- **Room:** Specific decision, bug, or change (`#### Room: <topic>`)

At startup, an agent reads only `TASKS.md` and today's (and optionally yesterday's) daily log. Completed or stale items are pruned from `TASKS.md` and remain in dated logs.

### L3 — On-Demand Archive (`graph.md`, `closets/`, `episodic/`)
`L3` holds everything too old or specialized for wake-up:
- `graph.md`: A structured Markdown relation table (`| Date | Subject | Relation | Object | Status |`) tracking dependencies, ownership, and state transitions.
- `closets/`: Topic-specific reference files.
- `episodic/`: Consolidated postmortems or milestone summaries.
- Older `YYYY-MM-DD.md` logs beyond the active window.

`L3` is **never** loaded automatically. Instead, the agent invokes `bin/memory-search` only when historical context is required:

![Retrieval Flow](diagrams/retrieval-flow.svg)

`bin/memory-search` scans tiers in deterministic order (`critical.md` → `TASKS.md` → `graph.md` → `20*.md` → `closets/` → `episodic/`) using `rg` (or `grep -rnEi` as a POSIX fallback), printing exact file paths and line numbers so the agent can read only the matched slice.

---

## 4. Cross-Harness Skills and Local Versioning

Developers frequently switch between CLI agents (such as Gemini CLI, Antigravity, Hermes Agent, or Codex). Copying `SKILL.md` playbooks across harness-specific directories leads to drift.

Agent Memory Palace establishes `$HOME/.agents/skills/` as the single source of truth and uses `install.sh` to create safe directory symlinks into detected harness skill folders (such as `$HOME/.gemini/skills/` and `$HOME/.hermes/skills/productivity/`). Existing user files are never overwritten unless `--force` is explicitly passed, in which case `install.sh` creates a timestamped backup first.

---

## 5. Privacy and Threat Model

Plain-text local memory has a deliberately narrow threat model:

- **No cloud vector store by default:** Memory never leaves the local machine to third-party embedding APIs or hosted memory clouds unless the user explicitly configures a remote git repository.
- **Secret exclusion:** `.gitignore` blocks `.env`, `.env.*`, backup files, and private overrides. `L0` rules instruct agents never to copy credentials or secrets into memory files.
- **Local auditability:** Every write to `L1`–`L3` is standard Markdown, inspectable with `git diff` and reversible with `git checkout`.

---

## 6. Limitations and When to Use a Vector Database

Lexical search (`rg`/`grep`) is exact, fast, and dependency-free, but it has clear boundaries:

1. **Synonym mismatch:** If a user searches for "authentication" while the log only says "OAuth token refresh," lexical search misses the match unless the query is broadened.
2. **Scale above tens of megabytes:** For repositories of thousands of long documents or multi-gigabyte knowledge bases, full-directory scans become slower than indexed retrieval.
3. **Unstructured prose:** Semantic similarity excels when queries are vague and documents lack consistent terminology.

**Recommendation:** Use tiered plain-text memory when your working history fits within hundreds of Markdown files, exactness and Git auditability matter, and you want zero background services. Adopt a vector database or hybrid BM25 + embedding index only when corpus size or semantic recall requirements outgrow deterministic lexical lookup.

---

## 7. References

1. Yao, S., Zhao, J., Yu, D., Du, N., Shafran, I., Narasimhan, K., & Cao, Y. (2022). *ReAct: Synergizing Reasoning and Acting in Language Models*. `arXiv:2210.03629` — <https://arxiv.org/abs/2210.03629>
2. Park, J. S., O'Brien, J. C., Cai, C. J., Morris, M. R., Liang, P., & Bernstein, M. S. (2023). *Generative Agents: Interactive Simulacra of Human Behavior*. `arXiv:2304.03442` — <https://arxiv.org/abs/2304.03442>
3. Zhong, W., Guo, L., Gao, Q., Ye, H., & Wang, Y. (2023). *MemoryBank: Enhancing Large Language Models with Long-Term Memory*. `arXiv:2305.10250` — <https://arxiv.org/abs/2305.10250>
4. Liu, N. F., Lin, K., Hewitt, J., Paranjape, A., Bevilacqua, M., Petroni, F., & Liang, P. (2023). *Lost in the Middle: How Language Models Use Long Contexts*. `arXiv:2307.03172` — <https://arxiv.org/abs/2307.03172>
5. Packer, C., Wooders, S., Lin, K., Fang, V., Patil, S. G., Stoica, I., & Gonzalez, J. E. (2023). *MemGPT: Towards LLMs as Operating Systems*. `arXiv:2310.08560` — <https://arxiv.org/abs/2310.08560>
6. Xu, W., Liang, Z., Mei, K., Gao, H., Tan, J., & Zhang, Y. (2025). *A-MEM: Agentic Memory for LLM Agents*. `arXiv:2502.12110` — <https://arxiv.org/abs/2502.12110>
