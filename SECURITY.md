# Security policy

## Supported version

Security fixes target the latest version on `main`.

## Reporting

Report vulnerabilities privately with GitHub's
[private vulnerability reporting](https://github.com/acattelan77/peek/security/advisories/new)
("Report a vulnerability" in the repository's Security tab), never in a public
issue. Only the maintainer can read the report. Do not include real calendar
content, meeting credentials, API keys or signing material.

## Security and privacy model

* **Calendar data stays local.** Events are read through EventKit with the
  user's Full Access grant. Peek has no account, backend, analytics or
  telemetry.
* **One optional network connection.** When the user picks "Claude" as the
  brief engine and accepts the consent screen, Peek sends the fields listed
  there for one meeting to `https://api.anthropic.com` with the user's own API
  key. The key is kept in the keychain. Briefs are off by default; the on-device
  engine (Apple Foundation Models) sends nothing. See ADR 0005.
* **Optional Contacts.** Contacts access is requested only when the user turns
  on "Show who you're meeting", and lookups stay on the Mac.
* **Read-only context folder.** Peek reads `peek-context.json` from a folder the
  user picks, through a read-only, app-scoped security bookmark, and never
  writes there. Context links are limited to an allowlist (`https`, `obsidian`,
  and `http` only to `localhost` or `127.0.0.1`) and opened only on click
  (ADR 0004, ADR 0008).
* **Meeting links.** Join links must use HTTPS and match the trusted provider
  patterns, with length limits on the input text.
* **Diagnostics.** Logs, the local journal and the diagnostics export carry
  counts, outcomes and opaque references, never titles, notes, attendees,
  locations, links or paths. Nothing is uploaded (ADR 0006).
* **Calendar export.** The headless `--export` command writes calendar content
  only to stdout. Treat its JSON as personal data.
* **Sandbox.** The app is sandboxed. Entitlements: calendars, address book,
  outgoing network (Claude brief only), user-selected read-only files and
  app-scoped bookmarks. The privacy manifest is
  `Peek/Resources/PrivacyInfo.xcprivacy`.

## Distribution

Public builds are Developer ID signed and notarized (DMG) or distributed through
the Mac App Store. `scripts/release.sh` fails closed unless strict signing,
entitlements, stapling, Gatekeeper and DMG checks pass. Ad-hoc builds, including
the test installer, are not production artifacts.

## Trust boundaries and controls

Last checked against the repository on 2026-12-29. See [Product](docs/PRODUCT.md)
for the named invariant tests and [Operations](docs/OPERATIONS.md) for private
incident response, credential revocation and release recovery.

| Boundary | Who can do what | Main threat and control |
| --- | --- | --- |
| EventKit and Contacts | The macOS user grants or revokes access. Peek reads the selected calendar scope and requests Contacts only as an opt-in. | Unintended disclosure or scope expansion. Full Access is checked before export, Contacts are voluntary, and diagnostics omit records. |
| Context folder and links | The user selects a folder or opens a link. The sandbox grants a read-only bookmark. | Malformed files or untrusted destinations. Validate the schema and allowlist and recheck links on click. |
| On-device and cloud briefs | The user chooses an engine. The optional credential lives in the macOS keychain. | Sending meeting data outside the consent boundary. Limit context fields, require versioned consent and keep the cache short-lived. Demo has no cloud engine. |
| Development and distribution | The owner grants GitHub access and approves release. Agents use scoped work branches and read-only review jobs. | Untrusted changes, secrets exposure, or agent authority misuse. Use restricted credentials, PR gates, independent review and protected release jobs. |

The key holder can revoke the Anthropic key at its provider, then remove or
replace it in Peek Preferences. The maintainer handles signing credentials and
replaces affected secrets in the approved GitHub environments. Keep credentials,
real exports and raw incident evidence outside issues, commits and CI output.

| Control | Kind | Evidence and state |
| --- | --- | --- |
| macOS permissions, sandbox, read-only context, brief consent | Enforced | App checks and bundle configuration, with named tests in [Product](docs/PRODUCT.md#invariants). Signed-candidate confirmation is pending. |
| GitHub PR, no force-push and no deletion | Enforced with bypass | Ruleset 28172439 returned active rules on 2026-12-29. It also exposed an always-bypass repository role. Owner verification is pending after changes. |
| Required CI and independent review | Pending | CI runs on PR and main pushes. Required status checks and conversation resolution were absent in the audited ruleset. An independent review provider and required check need owner setup. |
| Personal-data, secret, token, localization and invariant checks | Enforced in the CI jobs | Each job can fail. The GitHub ruleset must require the agreed checks to enforce them at merge. |
| High-risk approval evidence | Procedural and monitored | The owner approves in chat. Repository review reports an absent record on the merged PR. The monitor cannot authenticate a chat approval. |
| Secret scanning with push protection and Dependabot alerts | Unknown | The audit's GitHub connection could not read alert settings. Dependabot Actions updates and private vulnerability reporting were visible. |
| Signing and release | Procedural until configured | The owner restricts environments and credentials. Workflows require a successful push CI result for the candidate and an enabled environment. |
| Deny rules and connector limits | Enforced per tool when configured | Versioned Claude rules and the Linux checkout sandbox have different scopes. Verify each tool's effective policy in a disposable checkout. |

The high-risk repository path inventory is [CODEOWNERS](.github/CODEOWNERS).
Any additional app network call needs owner approval, an ADR, a review of
`PrivacyInfo.xcprivacy`, and corresponding security and App Store documentation.
There are no new accepted risks recorded here. Proposed departures from v1.2
and their compensating controls are in [Decisions](docs/decisions.md).
