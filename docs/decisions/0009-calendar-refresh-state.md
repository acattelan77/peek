# ADR 0009: Distinguish calendar refresh failure from an empty agenda

- Status: Accepted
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
