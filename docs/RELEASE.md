# Release process

## Prerequisites

- Clean `main` branch and passing CI.
- Updated `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION`.
- Developer ID Application certificate and notarization credentials.
- Release notes derived from the changelog.

## Verification

1. Run unit tests and a Release build.
2. Run `scripts/release.sh`; it fails closed unless the built app passes strict
   nested-signature verification, uses a Developer ID Application identity for
   the configured team, has the Hardened Runtime, contains the calendar-access
   entitlement, and does not enable `get-task-allow`.
3. The same script verifies the final DMG checksum structure, stapled ticket,
   Gatekeeper assessment, mounted app signature, and `/Applications` link. Keep
   the GitHub Actions job log and uploaded DMG as release evidence.
4. Test first launch on a clean user account: calendar prompt, notification opt-in, denied access, and recovery.
5. Test event refresh, filters, join links, snooze, launch at login, hotkey, and quit.
6. Verify app and status icons in light and dark menu bars.
7. Test VoiceOver navigation and keyboard-only operation.

## Distribution

Mac App Store builds use `scripts/app-store.sh` and the manual
`.github/workflows/app-store.yml`; secrets, Apple-side steps, metadata and the
TestFlight plan are in `docs/APP_STORE.md`. The rest of this section covers the
Developer ID DMG.

The owner configures the GitHub environment `developer-id-release` with a
required reviewer and deployment rules for `main` and authorized `v*` tags.
Store the signing credentials as environment secrets and set the environment
variable `PEEK_RELEASE_ENABLED=true` after the protections are in place.
Before enabling signing, activate a tag ruleset for `v*` that restricts updates
and deletions. The tag needs to stay on the signed commit from verification
through publication.
A manual run from `main` produces a verification artifact. A tag that matches
the app version and points to a commit on `main` also creates a GitHub Release.
Both require successful push CI for the exact commit.

Required environment secrets:

- `APPLE_DEVELOPER_ID_CERTIFICATE` — base64-encoded Developer ID Application `.p12`.
- `APPLE_DEVELOPER_ID_CERTIFICATE_PASSWORD` — password for the `.p12`.
- `APPLE_DEVELOPER_IDENTITY` — exact identity string, e.g. `Developer ID Application: Your Name (TEAM_ID)`.
- `APPLE_ID` — Apple ID for `notarytool`.
- `APPLE_APP_SPECIFIC_PASSWORD` — app-specific password for `notarytool`.
- `APPLE_TEAM_ID` — Apple Developer Team ID.
- `KEYCHAIN_PASSWORD` — temporary keychain password used during the runner job.

The workflow performs the following steps:

1. Checks the candidate commit against CI and validates version metadata with `scripts/check-version.sh`.
2. Imports the Developer ID certificate into a temporary keychain.
3. Runs `scripts/release.sh` to build a signed Release app, verify its strict
   signature and entitlements, package a DMG, submit it for notarization,
   staple the ticket, and verify the final mounted DMG with Gatekeeper.
4. Uploads the verified DMG as a workflow artifact; the job log is the
   accompanying signature/notarization/Gatekeeper evidence.
5. For an authorized tag, a separate publish job downloads the signed artifact
   by ID from this run. It verifies the current remote tag resolves to the
   signed commit and passes `--verify-tag` when creating the GitHub Release.
   The build job has read-only repository access. Only the publish job has
   repository write access.

To create a release locally, ensure the secrets above are exported as environment variables and run:

```bash
./scripts/release.sh
```

The output is written to `artifacts/Peek-<version>.<build>.dmg`.

### Update policy

Peek does not include an automatic updater. New versions are published as GitHub Releases, and users are notified through release notes. A Sparkle-based automatic updater may be added in a future release if it is justified by the project scope and privacy design.

Do not describe an ad-hoc-signed DMG as a public production release.

## Test installer (not a release)

`.github/workflows/test-installer.yml` builds an ad-hoc signed DMG on every push
to `main` (and on demand) and uploads it as the `Peek-test-installer` workflow
artifact for 30 days. It is for the owner's own testing: it is not Developer ID
signed or notarized, so macOS asks for confirmation on first launch (Control-click
Peek in Applications, choose Open, then Open). Never publish it as a release.

As of 2026-11-23 the Developer ID secrets used by `release.yml` are not set in the
repository (`Install Apple signing certificate` fails with "signing certificate
secrets are not configured"), so a signed, notarized DMG needs either those
secrets or `scripts/release.sh` run on the owner's Mac.

## Rollback

Keep the previous notarized artifact and release notes until the new build has completed a clean-install smoke test. If permission, launch, or data-loss regressions appear, remove the new artifact and publish the known-good version.
