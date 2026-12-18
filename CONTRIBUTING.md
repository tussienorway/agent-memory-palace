# Contributing

Contributions that keep Agent Memory Palace small, portable, and dependency-free are welcome.

## Guidelines

1. **Zero external runtime dependencies:** Keep scripts in portable POSIX/Bash (`set -euo pipefail`) and plain Markdown.
2. **Preserve user data:** Any change to `install.sh` must be idempotent, support `--dry-run`, and never overwrite existing user memory without `--force` and a backup.
3. **Run the test suite:** Before opening a pull request, run:
   ```bash
   bash tests/test_suite.sh
   ```
4. **Validate SVG diagrams:** Ensure any modified files in `docs/diagrams/` parse as valid XML.
5. **No private data:** Never include personal names, hardcoded home paths, or credentials in templates, tests, or documentation.
