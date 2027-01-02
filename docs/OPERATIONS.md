# Operations

Last checked against the repository on 2026-12-29.

## Publish and verify

- The owner approves the exact green `main` commit. Keep CI, version/build,
  signature evidence, known limitations and the artifact identifier together.
- Follow the protected [Developer ID workflow](RELEASE.md#distribution) or the
  [App Store workflow](APP_STORE.md#running-the-pipelines). The first store
  export runs with Upload off. The owner controls TestFlight and publishing.
- On a clean account, verify launch, Calendar access and recovery, reminder
  delivery, join behavior, and headless export. Use the [Mac checks](MAC_CHECKS.md)
  and record the installed version and build alongside the tested commit.
- For public distribution, keep the previous verified version and release
  notes available. Use a staged TestFlight group before wider distribution.

## Monitor and respond

The maintainer (`@acattelan77`) is the first responder. Backup responder is
unassigned. Use [private vulnerability reporting](https://github.com/acattelan77/peek/security/advisories/new)
for sensitive reports. Use GitHub Actions notifications for missing evidence,
failed CI, and failed release runs. The owner verifies that the notifications
reach them. Peek diagnostics are local and content-free. For a missed meeting,
ask for a redacted diagnostics export and the app version. Check permission,
last refresh, and schedule outcome first.

For a suspected privacy exposure or a serious release regression:

1. Record the affected version, channel and symptoms privately. Preserve
   redacted evidence and the last known-good artifact.
2. Pause the rollout or TestFlight build and disable the affected GitHub
   release environment. The owner revokes a suspected exposed credential at
   its provider and rotates the affected secret through the approved path.
3. Developer ID: withdraw the bad artifact and point users to the prior
   notarized version. App Store: stop further rollout where available and
   submit a corrected higher build. A user with the bad App Store version
   needs the corrected build.
4. Verify recovery with a clean install and the exact affected journey.
   Tell affected users what happened and how to recover through the
   distribution channel. Record the resulting regression test and close the
   incident after the owner accepts the evidence.

## Source and local state recovery

Keep GitHub source and tags in an authorized backup clone and retain verified
release artifacts in owner-controlled storage. Calendar and Contacts live in
macOS and their configured accounts. Peek owns preferences, bookmarks and
short-lived local cache/diagnostics. Reauthorize and reselect the context
folder after a clean install if needed. Re-enter a revoked or unavailable API
key through Preferences. For the drill, check reinstall and recovery with a
fictional calendar and a clean account, and record the date, artifact and
outcome. Last tested restore: pending.

## Review and scheduled jobs

- [Repository review](../.github/workflows/repository-review.yml) checks merged
  commits for an associated PR and missing high-risk approval records. A Monday
  run checks the current `main` CI results and core rules. Both jobs use
  read-only access. GitHub hides the automatic branch deletion setting from
  that access, so the job prints a notice and the maintainer checks it by hand. A missing record fails the monitoring job. A recorded
  approval is still verified against the owner's chat message by the reviewer.
- Dependabot refreshes GitHub Actions references. The maintainer checks failed
  and missing monitoring runs, direct pushes, bypass changes, stale findings,
  and drift between reviewed and shipped builds once a week. Disable a
  repository schedule in Actions when a replacement is active.
- Monthly: review agent settings and dependency updates. Quarterly for T3:
  review access and the threat model, repeat the restore drill, and record a
  readiness assessment. Review before each major release.
- Include spec-to-verification time, change failures, time to recover, time
  awaiting owner decisions, open security findings, and the user outcome in
  [Product](PRODUCT.md#how-we-know-it-works) in the private summary. The
  portfolio schedule and missing-run notification still need owner confirmation.
