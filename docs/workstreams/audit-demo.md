# Workstream: Isolated Mac verification

- Roadmap ID: PEEK-AUD-10
- Status: In review
- Owner: Codex
- Branch/worktree: `codex/audit-demo`
- Last updated: 2026-12-29

## Objective

Verify Peek's real UI with fictional events and no live cloud account, API key,
Contacts, context folder, or login-item changes.

## Claimed files and subsystems

- Demo composition and preferences, brief settings and cache wiring, demo tests.
- Verify procedure, the Mac checklist, and the demo ADR.

## Dependencies

- PEEK-AUD-08 CI and PEEK-AUD-09 app build.
- Owner screenshots and test results on a Mac.

## Validation

- Linux: shared static checks, translation tables and shell/whitespace checks passed.
- [GitHub CI](https://github.com/acattelan77/peek/actions/runs/52493277076) supplies evidence for the demo and live code paths. The owner still
  needs to record the Mac display, accessibility, and notification checks.

## Exact next action

Review the draft PR checks and use the native verify procedure on a Mac.
