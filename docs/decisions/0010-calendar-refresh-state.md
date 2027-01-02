# ADR 0010: Distinguish calendar refresh failure from an empty agenda

- Status: Accepted, amended 2027-01-02
- Date: 2026-12-29
- Roadmap: PEEK-AUD-09

## Context

The calendar manager returned an empty set after a store error. The popover
and its refresh control could show a healthy empty calendar or a success
check mark even when the query failed.

## Decision

Publish refresh state from the calendar manager on the main queue. A successful
empty result and a failed fetch remain distinct. The popover gives failed fetches
a local retry action. Permission denial takes precedence over refresh status.
The failure state carries no calendar content or raw error details.

## Consequences

The UI stays informative during startup and recovery. Calendar export retains its
independent schema and failure behavior. An integration test covers the failure
and successful empty retry with a fictional event store.

## Amendment, 2027-01-02 (1.17.6)

`EKEventStore.events(matching:)` has no error result, so the live store never
reached the failed state. The fake store in the tests did. With access granted,
an empty calendar list now counts as a failed refresh.

Known limits:

* If EventKit returns the calendars but not their events, Peek cannot tell that
  from an empty agenda and shows the empty agenda.
* If every calendar the user selected is gone while others remain, Peek also
  shows the empty agenda. The owner chose to cover only the empty list.
* An account that really has no calendars sees the retry message.

From 1.17.7 the menu bar names the failure too, and scheduled reminders are
replaced only after a successful refresh. A kept reminder can be out of date if
its meeting changed while the calendar could not be read.
