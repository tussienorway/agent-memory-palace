#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MEMORY_DIR="$HOME/memory"
SKILLS_DIR="$HOME/.agents/skills"
BIN_DIR="$HOME/.local/bin"
DRY_RUN=0
NO_SYMLINKS=0
FORCE=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Install Agent Memory Palace templates, memory-search, and cross-harness skills.

Options:
  --dry-run             Print planned actions without modifying files
  --memory-dir <dir>    Target memory directory (default: $HOME/memory)
  --skills-dir <dir>    Target skills directory (default: $HOME/.agents/skills)
  --no-symlinks         Do not symlink skills into ~/.gemini/skills or ~/.hermes/skills/productivity
  --force               Overwrite existing files (creates timestamped backup first)
  -h, --help            Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --memory-dir)
      if [[ $# -lt 2 ]]; then
        echo "Error: --memory-dir requires a directory path." >&2
        exit 2
      fi
      MEMORY_DIR="$2"
      shift 2
      ;;
    --skills-dir)
      if [[ $# -lt 2 ]]; then
        echo "Error: --skills-dir requires a directory path." >&2
        exit 2
      fi
      SKILLS_DIR="$2"
      shift 2
      ;;
    --no-symlinks)
      NO_SYMLINKS=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'." >&2
      usage >&2
      exit 2
      ;;
  esac
done

STAMP="$(date +%Y%m%d%H%M%S)"

log() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] $*"
  else
    echo "$*"
  fi
}

ensure_dir() {
  local dir="$1"
  if [[ ! -d "$dir" ]]; then
    log "mkdir -p $dir"
    if [[ "$DRY_RUN" -eq 0 ]]; then
      mkdir -p "$dir"
    fi
  fi
}

install_file() {
  local src="$1"
  local dst="$2"
  local mode="${3:-0644}"

  ensure_dir "$(dirname "$dst")"

  if [[ -e "$dst" ]]; then
    if [[ "$FORCE" -eq 0 ]]; then
      log "skip (exists): $dst"
      return 0
    fi
    local backup="${dst}.bak.${STAMP}"
    log "backup: $dst -> $backup"
    if [[ "$DRY_RUN" -eq 0 ]]; then
      cp -p "$dst" "$backup"
    fi
  fi

  log "install ($mode): $src -> $dst"
  if [[ "$DRY_RUN" -eq 0 ]]; then
    cp "$src" "$dst"
    chmod "$mode" "$dst"
  fi
}

link_skill() {
  local skill_name="$1"
  local target_dir="$2"
  local src="$SKILLS_DIR/$skill_name"
  local dst="$target_dir/$skill_name"

  if [[ -L "$dst" || -e "$dst" ]]; then
    if [[ "$FORCE" -eq 0 ]]; then
      log "skip symlink (exists): $dst"
      return 0
    fi
    local backup="${dst}.bak.${STAMP}"
    log "backup: $dst -> $backup"
    if [[ "$DRY_RUN" -eq 0 ]]; then
      mv "$dst" "$backup"
    fi
  fi

  log "symlink: $dst -> $src"
  if [[ "$DRY_RUN" -eq 0 ]]; then
    ln -s "$src" "$dst"
  fi
}

# 1. Install memory templates
ensure_dir "$MEMORY_DIR"
ensure_dir "$MEMORY_DIR/closets"
ensure_dir "$MEMORY_DIR/episodic"

for rel in \
  "critical.md" \
  "TASKS.md" \
  "graph.md" \
  "YYYY-MM-DD.md" \
  "closets/README.md" \
  "episodic/README.md"
do
  install_file "$SCRIPT_DIR/templates/memory/$rel" "$MEMORY_DIR/$rel" 0644
done

# 2. Install memory-search binary
install_file "$SCRIPT_DIR/bin/memory-search" "$BIN_DIR/memory-search" 0755
install_file "$SCRIPT_DIR/bin/memory-search" "$MEMORY_DIR/search.sh" 0755

# 3. Install cross-harness skills
for skill in handoff code-review; do
  install_file "$SCRIPT_DIR/skills/$skill/SKILL.md" "$SKILLS_DIR/$skill/SKILL.md" 0644
done

# 4. Optional symlinks for detected agent harnesses
if [[ "$NO_SYMLINKS" -eq 0 ]]; then
  if [[ -d "$HOME/.gemini/skills" ]]; then
    for skill in handoff code-review; do
      link_skill "$skill" "$HOME/.gemini/skills"
    done
  fi
  if [[ -d "$HOME/.hermes/skills/productivity" ]]; then
    for skill in handoff code-review; do
      link_skill "$skill" "$HOME/.hermes/skills/productivity"
    done
  fi
fi

log "Done. Memory dir: $MEMORY_DIR | Skills dir: $SKILLS_DIR | Binary: $BIN_DIR/memory-search"
