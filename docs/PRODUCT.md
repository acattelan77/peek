# Product

Last checked against the repository on 2026-12-29. The owner still needs to
confirm the profile, tier and release targets.

## Profile

Peek helps people who depend on the macOS Calendar app notice meetings and
arrive prepared, from the menu bar. Calendar remains the source of truth.

- **Audience:** people who use macOS Calendar for a meeting-heavy workday and
  local tools that need a read-only agenda. Validate these audiences with the
  owner before public release.
- **Critical journeys:** grant Calendar access and get one useful reminder;
  open the next meeting and understand or join it; export selected calendar
  data to a local consumer with predictable scope and failure behavior.
- **Tier:** proposed T3 for public release. The app reads personal calendar
  and optional Contacts data and can handle a user-supplied cloud credential.
  The public release reaches real users even though there is no Peek service.
- **Scale:** one local process per account. Public adoption, calendar/event
  volumes and native performance objectives are unknown. See the [release
  assessment](assessments/2026-12-29-readiness.md).
- **Constraints:** macOS 13+ with English, German, Spanish, French and Italian.
  On-device generation requires the supported newer macOS and hardware. Native
  accessibility is covered by the [verify procedure](../.claude/skills/verify/SKILL.md).
  Owner decisions on store metadata, legal/privacy statements and distribution
  are in the [release path](ROADMAP.md#release-path).
- **Authority:** the owner approves release and credential/access changes.
  Users control their OS grants, selected calendars, context folder and cloud
  consent. Peek has no migrations against a shared service.

## Priorities

1. Preserve confidentiality, permission boundaries and the user's calendar.
2. Keep alerts timely and predictable, including after clock and sleep changes.
3. Make the next action and available meeting context easy to find.

When convenience conflicts with a permission or consent boundary, preserve the
boundary and show the user how to recover. The [roadmap](ROADMAP.md#out-of-scope)
has the product non-goals.

## How we know it works

Proposed measured outcome: a representative user notices and joins a fictional
scheduled meeting from Peek without opening Calendar. Record completion, time
to join, a meaningful failure, and how the user recovered. The owner confirms
the threshold before the release walkthrough.

## Invariants

| Must always hold | Existing evidence |
| --- | --- |
| Headless export requires Calendar authorization and emits no partial payload on failure. Schema v1 keeps stable ordering and fields. | `CalendarExportTests.testServiceDoesNotProducePayloadWhenAccessIsMissingOrEventKitFails`, `testPayloadEventsUseStableSortAndSchemaJSON` |
| The cloud brief is off by default and requires current consent. Its payload is limited to the agreed fields. | `MeetingBriefServiceSettingsTests.testOffByDefaultAndOnDeviceFirst`, `testOlderConsentVersionIsNotEnough`, `MeetingBriefTests.testPromptHoldsOnlyTheAllowedFields` |
| Logs and exported diagnostics omit meeting content. | `DiagnosticsTests.testMessagesCarryNoEventContent` and `testReportHoldsNoMeetingContent` |
| A recurring occurrence has a separate identifier and duplicate calendar copies yield one reminder candidate. | `AlertTimingTests.testRecurringOccurrencesGetTheirOwnIdentifiers`, `testIdenticalEventsOnTwoCalendarsBecomeOne` |
| Demo cannot choose Claude or read the live Contacts preference. The distribution bundle has no demo mode. | `DemoModeTests.testDemoBriefsNeverSelectCloudEvenWithPreviouslyStoredConsent`, `testDemoCalendarIgnoresSavedContactsPreference`, `scripts/check-app-bundle.sh --distribution` |
| Reading the chosen context folder is read-only and links use the approved allowlist. | `MeetingContextFileTests` and `ContextLinkPolicyTests.testAllowlistIsFixed`, plus `scripts/check-app-bundle.sh`. Mac folder/bookmark verification is pending in [Checks on a Mac](MAC_CHECKS.md). |

The [security policy](../SECURITY.md) and [ADRs](decisions/) define the boundaries.
A PR that changes an invariant cites the exact passing test and remaining Mac
evidence. The tests run as part of `build-and-test`.
