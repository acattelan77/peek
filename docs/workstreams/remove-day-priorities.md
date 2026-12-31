# Workstream: Remove Today’s Priorities

- Roadmap ID: PEEK-291
- Status: In review
- Owner: Codex
- Branch/worktree: `codex/remove-day-priorities`
- Last updated: 2026-12-31

## Objective

Remove Today’s Priorities and the day-only context data from Peek.

## Claimed files

- Popover and Preferences views, the day block’s design token and localized copy.
- Context decoder and store, CalendarManager, demo scenario, discreet mode copy and diagnostics.
- Meeting context and demo tests, version and changelog, context ADRs, README, architecture, roadmap and Mac checks.

## Changes

Removed the popover block, its switch and translations, the day data model, demo
data and diagnostics setting. Added compatibility coverage for schema v1 context
files with a legacy `day` field. See [ADR 0009](../decisions/0009-remove-day-priorities.md).

## Validation

- Linux: version, design tokens, localization, personal-data and diff checks passed.
- macOS build and tests run in [CI](https://github.com/acattelan77/peek/actions/runs/52982993810).
  See [PR checks](https://github.com/acattelan77/peek/pull/24/checks) for the latest run.
- Physical upgrade check is listed under PEEK-291 in [Mac checks](../MAC_CHECKS.md).

## Exact next action

Review the draft after CI passes. Move the item to Shipped on merge and run the physical upgrade check on a Mac.
