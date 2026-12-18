# Security Policy

## Local-First Threat Model

Agent Memory Palace stores all memory artifacts (`L0`–`L3`) as plain-text Markdown files on the local filesystem. It does not run a network daemon or transmit data to external services.

Users are responsible for keeping secrets, API keys, and personal credentials out of memory files. Never commit `.env` files, personal logs, or private overrides to public repositories.

## Reporting a Vulnerability

If you discover a security issue in `install.sh`, `bin/memory-search`, or the skill templates (such as unsafe path handling, symlink traversal, or unintended file overwrites), please report it privately via GitHub Security Advisories on `tussienorway/agent-memory-palace` rather than opening a public issue with exploit details.
