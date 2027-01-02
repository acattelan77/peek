# Workstream: Independent review fixes

- Roadmap ID: PEEK-AUD-12
- Status: In review
- Owner: Claude Code
- Branch/worktree: `claude/review-fixes`
- Last updated: 2027-01-02

## Objective

Fix what the independent review of pull requests 20 to 23 (`f394fd7`) found,
except the calendar refresh error state.

## Scope

- Demo mode: no path opens the Calendar app.
- Weekly repository check: use only settings a read-only job can see.
- Stop hook: send Claude back at most once per turn.
- Agent rules: restore the external-system and parallel version bump rules.

## Out of scope

- The calendar refresh error state (PEEK-AUD-09). `EKEventStore` reports no
  query errors, so `.failed` is not reached with the live store. A proposal goes
  to the owner first.

## Claimed files and subsystems

- `Peek/Sources/Application/AppBehaviorSupport.swift` (`CalendarAppOpener`)
- `Peek/Sources/Presentation/MenuBar/MenuBarView.swift` (Calendar buttons)
- `.claude/settings.json`, `.claude/hooks/`, `scripts/audit-github.py`

## Dependencies

- None. Pull requests 20 to 23 are merged.

## Progress

- [x] Code, tests and docs

## Validation

- Recorded in the pull request.

## Decisions and open questions

- The weekly job still fails on the required approval count, as the owner chose.

## Exact next action

Owner approval and an independent review of the final commit, then merge.
