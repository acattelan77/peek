# ADR 0010: Isolate demo verification from live services

- Status: Accepted
- Date: 2026-12-29
- Roadmap: PEEK-AUD-10

## Context

ADR 0007 introduced fictional calendars and context. The app still shared its
brief cache, saved cloud credentials and some preferences with live sessions.
Demo reminders could also replace pending notifications for the app's bundle ID.

## Decision

Keep the fictional EventKit store and context file, separate defaults, and the
Debug/test-installer-only compilation described in ADR 0007. Use those defaults
for briefs and discreet mode. Keep demo briefs in memory and provide only the
on-device engine. Disable live Contacts, context-folder changes, login-item changes
and routing links to external apps while in demo. Demo alert visuals run without
touching the system notification queue. System notification delivery is available
when explicitly enabled on a clean test account.

## Consequences

The native verify procedure can exercise the user interface without live calendar
content or service credentials. Launching the regular app on a clean account
remains necessary for OS permission, integration and signed-artifact checks.
The export command and distribution app continue to use their existing paths.
