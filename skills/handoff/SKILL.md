---
name: handoff
description: Write a concise, structured handoff summarizing completed work, remaining items, and actions requiring approval. Use when pausing work, switching agents, or wrapping up a session.
---

# Structured Handoff

Use this template when handing off work between sessions or agents. Keep each section factual, concise, and grounded in verified tool output.

## Done
- List completed changes with exact file paths and verified test or command results.
- Do not claim tests passed unless they were run after the final edit.

## Remaining
- List open tasks, blockers, or unverified items in priority order.

## Needs Approval
- Explicitly list any destructive action, config overwrite, external push, or irreversible step waiting for user confirmation.
- If none, state `None`.
