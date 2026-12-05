# Workstream: Demo mode

- Roadmap ID: PEEK-288
- Status: Active (draft pull request open; stacked on PEEK-287; owner merges)
- Owner: Claude Code (cloud session)
- Branch/worktree: `claude/demo-mode`
- Last updated: 2026-12-05

## Objective

The owner can run most checks in `docs/MAC_CHECKS.md` and capture the App
Store screenshots from the test installer with fictional data, without
creating test events on real calendars.

## Scope

- `DemoScenario` (Application): fictional calendars, events relative to
  launch, attendees, context entry and day block; `contextFileJSON`.
- `DemoCalendarEventStore` (Infrastructure/Calendar): in-memory EventKit
  objects; `DemoEvent` and `DemoParticipant` for attendees and identifiers.
- `DemoMode` and `AppEnvironment.demo()`: `PEEK_DEMO=1`, own defaults suite.
- `ContextFolderStore`: optional in-memory file, replaceable shared instance.
- Test installer builds with `PEEK_DEMO`; `check-app-bundle.sh --distribution`
  rejects a build that contains demo mode.
- ADR 0007, changelog, roadmap, Mac checks, App Store screenshots pointer.

## Out of scope

- Any user-visible string or setting for demo mode (no localization needed).
- Demo settings outside `CalendarManager` (briefs, discreet mode, launch at
  login): shared with the normal app, see ADR 0007.
- Screenshots themselves (owner, after the checks).

## Claimed files and subsystems

- `Peek/Sources/Application/DemoMode.swift`, `DemoScenario.swift`
- `Peek/Sources/Infrastructure/Calendar/DemoCalendarEventStore.swift`
- `Peek/Sources/Infrastructure/Context/ContextFolderStore.swift` (fixed file only)
- `Peek/Sources/Application/AppEnvironment.swift` (demo factory only)
- `PeekTests/DemoModeTests.swift`, `.github/workflows/test-installer.yml`
- `scripts/check-app-bundle.sh` (demo guard only)

## Dependencies

- PEEK-287 (pull request 11): this branch is stacked on it for the version.

## Progress

- [x] Scenario, store, wiring, tests
- [x] Distribution guard and test installer flag
- [x] ADR 0007 and docs
- [ ] CI `build-and-test` and `test-installer` green

## Validation

- Linux: the four check scripts, `git diff --check`, `bash -n`, YAML parse.
  Build and tests run in CI only.

## Decisions and open questions

- Activation is an environment variable, not an argument, so the export
  command line (ADR 0003) is unchanged.

## Exact next action

Merge pull request 11, then this one; run the PEEK-288 checks with the next
test installer from `main`.
