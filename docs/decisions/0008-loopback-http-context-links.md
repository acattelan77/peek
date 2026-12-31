# ADR 0008: Loopback HTTP links in the context file

- Status: Accepted
- Day display superseded by [ADR 0009](0009-remove-day-priorities.md).
- Date: 2026-12-18
- Roadmap: PEEK-290
- Amends: ADR 0004 ("Links")

## Context

ADR 0004 limits context-file links to `https` and `obsidian`. A writer can
now pair Peek with a local web app that runs on the same Mac and serves a page
per meeting at an address such as `http://localhost:4242/#event:<id>`. Local
web apps rarely have a certificate, so the link is plain `http`, and today
Peek drops it when it reads the file.

## Decision

* `ContextLinkPolicy` accepts `http` only when the host is `localhost` or
  `127.0.0.1` and the URL carries no user or password. Any port and path are
  allowed. Every other `http` URL is still dropped, as are `file`,
  `javascript`, `x-apple…` and app schemes.
* `https` and `obsidian` are unchanged. The allowlist stays fixed in code and
  is not configurable.
* The rule applies to `events[].links` and `day.links`, when the file is read
  and again before a click opens the link (`ContextLinkOpener`). Peek never
  opens a link on its own.
* The format is unchanged, so `schemaVersion` stays `1`. A file that Peek 1.16
  read keeps the same meaning; a file with loopback links simply shows more
  links in 1.17.

## Consequences

* Peek makes no network call: Launch Services hands the URL to the user's
  default browser, which needs no new entitlement in the sandbox. The privacy
  posture, `PrivacyInfo.xcprivacy` and `docs/APP_STORE.md` are unchanged.
* Another process on the Mac could listen on the same port. The risk is the
  same as any local page the user opens by hand, and the link opens only on a
  click, in the browser, never inside Peek.
* `::1` and other loopback addresses are not accepted. Adding them is a future
  change to this ADR.
