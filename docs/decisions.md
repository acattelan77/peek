# Operating decisions and pending exceptions

Last checked against the repository on 2026-12-29. Accepted architecture,
privacy and interface decisions remain in the [ADR index](decisions/) and the
[design system](DESIGN_SYSTEM.md#deviations-from-the-peek-20-mockup).

These v1.2 deviations need an owner decision. The proposed review date is
2027-01-29 or before public release, whichever comes first.

| Guide rule and scope | Reason and existing control | Owner decision |
| --- | --- | --- |
| GitHub Issues and board as the only tracker | Peek uses the roadmap's stable IDs and workstream claims. The current tracker stays authoritative during review to avoid duplicate status. | Confirm the owner-approved board and cutover, or accept a dated roadmap exception. |
| Generic agent branch naming | Peek separates Codex and Claude branches so existing workstreams and contributor procedures remain traceable. | Retain the existing prefixes with an exception or approve a naming cutover. |
| Bot PR identity and independent required review | Current GitHub integration attributes draft PRs to the account owner. CODEOWNERS and the read-only merge review aid traceability. The review service and required check need separate credentials and admin configuration. | Choose and authorize a scoped bot identity and independent reviewer, or record interim limits. |
| Browser widths, throwaway database and credential fixture | Peek is native macOS. A clean user with a fictional calendar and a constricted menu bar exercises the equivalent controls. | Approve the native test criteria and screenshot baseline process. |
| Separate fast full check target | Linux static checks are fast. macOS build and test use Xcode and hosted CI. Record timings for the candidate and keep slow visual checks independently repeatable. | Approve a measured threshold for cold and warm Mac verification. |

Approval in chat is recorded with its date, scope, exact commit where
applicable, and any expiry. No standing authorization is inferred from this
record.
