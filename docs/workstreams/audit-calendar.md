# Workstream: Calendar refresh and accessible popover

- Roadmap ID: PEEK-AUD-09
- Status: In review
- Owner: Codex
- Branch/worktree: `codex/audit-calendar`
- Last updated: 2026-12-29

## Objective

Distinguish a failed refresh from an empty agenda and make recovery available
from the popover. Align toolbar hit areas with the native verification target.

## Claimed files and subsystems

- Calendar manager, menu-bar popover, design metrics, translations and calendar integration tests.
- Version, changelog, ADR index, roadmap and Mac checks.

## Dependencies

- Shared CI checks in PEEK-AUD-08.
- Owner verification on a Mac.

## Validation

- Linux: shared static checks, all five translation tables, and version metadata.
- [macOS CI with XCTest](https://github.com/acattelan77/peek/actions/runs/52492617367) passed. Complete PEEK-AUD-09 in the Mac checklist
  using the installer built from the reviewed commit.

## Exact next action

Record the macOS CI run and complete the physical checks before closing.
