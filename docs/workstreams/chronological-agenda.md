# Workstream: Agenda in time order

- Roadmap ID: PEEK-292
- Status: In review
- Owner: Claude Code (cloud session)
- Branch/worktree: `claude/chronological-agenda`, stacked on `codex/remove-day-priorities` (PR 24)
- Last updated: 2026-12-31

## Objective

The popover lists meetings in time order, with the next one highlighted in its own
place, and opens with the two meetings before it in view.

## Claimed files

- `Peek/Sources/Domain/Events/EventPipeline.swift` (`AgendaTimeline`)
- The agenda list in `Peek/Sources/Presentation/MenuBar/MenuBarView.swift`
- `PeekTests/EventPipelineTests.swift`, `PeekTests/MenuBarAndPreferencesIntegrationTests.swift`
- Version, changelog, design system, roadmap and Mac checks

## Dependencies

- PR 24 (PEEK-291) merges first.
- PRs 21 to 23 also change `MenuBarView.swift` and use version 1.17.2. Whichever
  merges later rebases, keeps `AgendaList`, and bumps again.

## Decisions

- Earlier meetings are today's only; one in progress counts as earlier once another
  meeting is next.
- Today's all-day events stay out of the list, as before.
- Arrow keys still move through the next and later meetings only (PEEK-277 covers
  keyboard work).

## Validation

- Linux: version, design tokens, localization, personal-data and diff checks passed.
- macOS build and tests run in CI, not locally: CIURL
- Physical checks are listed under PEEK-292 in [Mac checks](../MAC_CHECKS.md).

## Exact next action

After PR 24 merges, retarget this pull request to `main`, review and merge it, set
PEEK-292 to Shipped, archive this file and run the physical checks on a Mac.
