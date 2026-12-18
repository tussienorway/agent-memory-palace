---
name: code-review
description: Perform a critical-first code review for bugs, security vulnerabilities, regressions, and maintainability without modifying files unless explicitly approved.
---

# Code Review

Review the target files or diff with a strict, factual checklist. **Do not modify any files during review unless the user explicitly approves edits.**

## Priority Order
1. **Critical Bugs & Security:** Logic errors, race conditions, injection risks, path traversal, credential/secret exposure, unvalidated inputs.
2. **Regressions & Edge Cases:** Broken contracts, missing error handling, silent failures, backwards-compatibility issues.
3. **Maintainability & Style:** Duplicated logic, overly complex functions, unclear naming, missing tests.

## Output Format
- Cite exact file paths, line numbers, and symbol names observed in the files.
- State the concrete failure mode or risk for each finding and a minimal fix direction.
- If no issues are found, state what was checked and any residual gaps (e.g., untested paths).
