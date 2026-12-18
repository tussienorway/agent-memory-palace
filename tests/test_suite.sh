#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "=== 1. Bash syntax checks ==="
bash -n "$REPO_ROOT/install.sh"
bash -n "$REPO_ROOT/bin/memory-search"
bash -n "$REPO_ROOT/tests/test_suite.sh"
echo "Syntax checks passed."

echo "=== 2. Dry-run installer check ==="
DRY_OUT="$("$REPO_ROOT/install.sh" --dry-run)"
echo "$DRY_OUT" | grep -q "\[dry-run\]"
echo "Dry-run check passed."

echo "=== 3. Isolated installation test ==="
TMP_HOME="$(mktemp -d)"
trap 'rm -rf "$TMP_HOME"' EXIT

mkdir -p "$TMP_HOME/.gemini/skills" "$TMP_HOME/.hermes/skills/productivity"
HOME="$TMP_HOME" "$REPO_ROOT/install.sh"

for f in \
  "$TMP_HOME/memory/critical.md" \
  "$TMP_HOME/memory/TASKS.md" \
  "$TMP_HOME/memory/graph.md" \
  "$TMP_HOME/memory/YYYY-MM-DD.md" \
  "$TMP_HOME/memory/closets/README.md" \
  "$TMP_HOME/memory/episodic/README.md" \
  "$TMP_HOME/memory/search.sh" \
  "$TMP_HOME/.local/bin/memory-search" \
  "$TMP_HOME/.agents/skills/handoff/SKILL.md" \
  "$TMP_HOME/.agents/skills/code-review/SKILL.md"
do
  if [[ ! -f "$f" ]]; then
    echo "FAIL: Missing installed file: $f" >&2
    exit 1
  fi
done

if [[ ! -L "$TMP_HOME/.gemini/skills/handoff" ]] || [[ ! -L "$TMP_HOME/.hermes/skills/productivity/code-review" ]]; then
  echo "FAIL: Expected skill symlinks were not created." >&2
  exit 1
fi
echo "Isolated installation and symlinks passed."

echo "=== 4. memory-search L1/L3 & no-match tests ==="
if ! "$TMP_HOME/.local/bin/memory-search" --dir "$TMP_HOME/memory" "example-project" >/dev/null; then
  echo "FAIL: memory-search did not find L1 keyword 'example-project'." >&2
  exit 1
fi

echo "archived-decision-token" >> "$TMP_HOME/memory/closets/notes.md"
if ! "$TMP_HOME/.local/bin/memory-search" --dir "$TMP_HOME/memory" "archived-decision-token" >/dev/null; then
  echo "FAIL: memory-search did not find L3 keyword 'archived-decision-token'." >&2
  exit 1
fi

set +e
"$TMP_HOME/.local/bin/memory-search" --dir "$TMP_HOME/memory" "nonexistent-xyz-999" >/dev/null 2>&1
RC=$?
set -e
if [[ "$RC" -ne 1 ]]; then
  echo "FAIL: Expected exit code 1 for missing keyword, got $RC." >&2
  exit 1
fi
echo "memory-search tests passed."

echo "=== 5. Non-destructive re-install test ==="
CUSTOM_MARKER="USER_CUSTOM_STATE_DO_NOT_OVERWRITE"
echo "$CUSTOM_MARKER" >> "$TMP_HOME/memory/critical.md"
HOME="$TMP_HOME" "$REPO_ROOT/install.sh"
if ! grep -q "$CUSTOM_MARKER" "$TMP_HOME/memory/critical.md"; then
  echo "FAIL: Re-running install.sh overwrote user critical.md!" >&2
  exit 1
fi
echo "Non-destructive re-install test passed."

echo "ALL TESTS PASSED."
