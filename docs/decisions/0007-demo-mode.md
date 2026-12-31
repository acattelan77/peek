# ADR 0007: Demo mode with fictional data, outside distribution builds

- Status: Superseded by ADR 0011
- Date: 2026-12-05
- Roadmap: PEEK-288

## Context

Most checks in `docs/MAC_CHECKS.md` need a meeting in a precise state: about
to start, in the amber range, in progress, declined, duplicated across
calendars, with people and a context file. The App Store screenshots must show
fictional calendars and people, never real meetings. Creating those events by
hand on the owner's calendars is slow and puts test data next to real data.

## Decision

* Demo mode replaces the calendar source with `DemoCalendarEventStore`, an
  in-memory store built from `DemoScenario`: fictional calendars, events
  relative to launch time, attendees with `example` addresses, and a matching
  `peek-context.json` held in memory. It never reads the user's calendars or
  context folder, and never writes to either.
* It starts only with the environment variable `PEEK_DEMO=1`. The command line
  stays as ADR 0003 defines it: no new argument, no change to `--export`.
* Demo settings (calendar selection, alerts, menu bar, mutes and hidden events)
  live in the `com.peek.app.demo-mode` defaults suite, apart from the user's.
  Settings outside `CalendarManager` (launch at login, discreet mode, briefs,
  Contacts, native-app preference) are shared with the normal app.
* Notifications are real, so reminders, the 2-minute card and start alerts can
  be checked. Their content is the fictional scenario's.
* The code is compiled only when `DEBUG` or `PEEK_DEMO` is set: Debug builds
  and the test installer (`test-installer.yml`). App Store and Developer ID
  builds never set either; `scripts/check-app-bundle.sh --distribution` fails
  when a binary contains the demo suite name.
* EventKit has no public way to set attendees or identifiers on an event.
  Demo events are plain `EKEvent` objects re-classed to `DemoEvent`, which adds
  no storage and overrides only read-only accessors; attendees are
  `DemoParticipant` subclasses. This is test scaffolding and must not spread to
  live code.

## Consequences

* The owner runs most Mac checks and captures screenshots from the test
  installer without touching real calendars.
* A brief with Claude, if the owner turned it on in the normal app, also runs
  for demo meetings: only fictional text is sent, under the owner's key.
* If a future macOS changes how `EKEvent` or `EKParticipant` behave when
  subclassed, `DemoModeTests` fail in CI before the test installer ships.
