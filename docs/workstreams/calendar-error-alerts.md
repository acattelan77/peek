# Workstream: Menu bar and reminders during a calendar error

- Roadmap ID: PEEK-AUD-12
- Status: In review
- Owner: Claude Code
- Branch/worktree: `claude/calendar-error-alerts`, stacked on `claude/calendar-retry`
- Last updated: 2027-01-02

## Objective

While the calendar cannot be read, the menu bar says so and the reminders
already scheduled stay in place.

## Scope

- Menu bar title, reminder rescheduling, five translations, tests and docs.
- Reminder settings reach the scheduler with their new value. Without this,
  turning reminders off during the error would have kept them.

## Out of scope

- The heads-up card and start alert, which need the event list and do not show
  during the error.

## Claimed files and subsystems

- `Peek/Sources/App/PeekApp.swift` (menu bar content, reminder rescheduling)
- `Peek/Sources/Application/AppBehaviorSupport.swift` (`ReminderReschedulePolicy`)
- `Peek/Sources/Presentation/StatusBar/StatusBarContentBuilder.swift`

## Dependencies

- Merge `claude/review-fixes`, then `claude/calendar-retry`, first.

## Progress

- [x] Code, tests and docs

## Validation

- Recorded in the pull request.

## Decisions and open questions

- None.

## Exact next action

Independent review and owner approval of the final commit, then merge.
