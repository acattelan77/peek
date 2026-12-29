# Peek readiness assessment

Date: 2026-12-29

Audited public branch: `main`, `c862ead179d09bc17fe491ba12198a3149015231`,
Peek 1.17.0 (63).

Candidate tier: T3 for public release, pending owner confirmation.

**Decision: DO NOT SHIP.** The audited main run failed before XCTest and the
release lacks signed artifact, OS-permission, and independent-review evidence.

| Area | Result | Evidence and closure |
| --- | --- | --- |
| Product and user journeys | GAP | [Mac checks](../MAC_CHECKS.md) and [Product](../PRODUCT.md) define journeys, themes, accessibility and languages. Run with a representative user on a reviewed candidate. Record the outcome and missing hardware or languages. |
| Correctness | GAP | Main [CI 50401214923](https://github.com/acattelan77/peek/actions/runs/50401214923) stopped at commit metadata. Use a noreply merge identity and verify a successful push run on main. The calendar error fix and demo isolation need release-candidate confirmation. |
| Security | GAP | [Security](../../SECURITY.md) records trust boundaries, tests and platform findings. Enforce required checks, inspect privileged settings, and have an independent reviewer assess relevant native and workflow requirements using a declared ASVS scope. |
| Performance | UNKNOWN | Alert caps and time behavior have unit tests. Define expected and twice-expected calendar volumes and acceptable refresh delay, reminder deviation and idle energy before measuring. Retain the workload, build, OS and observed results. |
| Reliability and operations | GAP | [Operations](../OPERATIONS.md) defines first response and rollback. Validate alert routing and rehearse a clean-account restore from a verified artifact. The app has no hosted datastore or service to restore. |
| Delivery | GAP | The [test installer](https://github.com/acattelan77/peek/actions/runs/50401214952) succeeded. Confirm the protected environments, run the signed Developer ID and App Store export, and record TestFlight and clean-account checks. |
| Backend migration, server capacity and Lovable sync | NOT APPLICABLE | Peek is a native read-only Calendar companion with no Peek account service, database migration or Lovable connection. |

## Evidence from remediation branches

- PEEK-AUD-08: [unsigned macOS CI and Gitleaks](https://github.com/acattelan77/peek/actions/runs/52492102040) and [test installer build](https://github.com/acattelan77/peek/actions/runs/52492101924) passed.
- PEEK-AUD-09: [calendar-state and accessibility changes passed macOS CI](https://github.com/acattelan77/peek/actions/runs/52492617367). Physical target and permission checks are pending.
- PEEK-AUD-10: [demo verification branch](https://github.com/acattelan77/peek/pull/22) supplies a clean-account procedure. Owner-side screen and notification checks remain open.

## Release and rollback record

Rollout: owner-approved Developer ID verification artifact and TestFlight first.
Release owner and first responder: the repository maintainer. Rollback triggers
include failure to launch or recover Calendar access, incorrect or duplicate
alerts, data disclosure, and broken export. [Operations](../OPERATIONS.md)
describes the exact recovery paths for each channel. Repeat the assessment on
the actual signed commit, retaining CI, artifact, visual and recovery evidence.
