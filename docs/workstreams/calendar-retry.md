# Workstream: Reachable calendar retry

- Roadmap ID: PEEK-AUD-12
- Status: In review
- Owner: Claude Code
- Branch/worktree: `claude/calendar-retry`, stacked on `claude/review-fixes`
- Last updated: 2027-01-02

## Objective

Show the calendar error and its retry button when Peek has access but macOS
returns no calendars.

## Scope

- An empty calendar list is a failed refresh. Changelog and ADR 0010 corrected.

## Out of scope

- Selected calendars that have all disappeared (owner decision, 2027-01-02).
- Empty event results, which EventKit does not distinguish from a failure.

## Claimed files and subsystems

- `Peek/Sources/Application/Calendar/CalendarManager.swift` (refresh)
- `PeekTests/CalendarManagerIntegrationTests.swift`

## Dependencies

- Merge `claude/review-fixes` first: it holds version 1.17.5.

## Progress

- [x] Code, tests and docs

## Validation

- Recorded in the pull request.

## Decisions and open questions

- None.

## Exact next action

Independent review and owner approval of the final commit, then merge.
