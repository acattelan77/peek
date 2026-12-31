# Development

Process rules (claiming work, invariants, versioning, hand-off) are in
`AGENTS.md`. This page covers the tools.

## Requirements

* macOS with Xcode 26 or later. The project uses the macOS 26 SDK; the app's
  deployment target is macOS 13, and newer frameworks (FoundationModels) are
  weak-linked behind `#if canImport` and availability checks.
* Calendar access on the Mac for manual testing. Contacts and notifications are
  optional.
* Python 3 for the localization check.

The app has no third-party dependencies or package manager.

## Build and test

```bash
bash scripts/check.sh
bash scripts/check.sh --static  # Linux or a quick source-only pass
```

With a base ref, the same command checks new commit metadata, whitespace and
the version bump. For example, use `bash scripts/check.sh --static origin/main`
when that ref is available. If the cloud checkout lacks it, use the verified
base SHA. The full command needs Xcode and verifies the unsigned test host's app
bundle after XCTest.

The test action is pinned to en-US, so string assertions pass on a Mac set to
another language.

## Scripts

| Script | Purpose | Where it runs |
| --- | --- | --- |
| `check.sh [--static] [base [head]]` | Source checks, unsigned macOS build and tests, and bundle check | CI, locally, source checks on Linux |
| `check-version.sh` | Version metadata is valid and lives only in `Configuration/Version.xcconfig` | CI, locally, Linux |
| `check-version-bump.sh <base>` | Release-relevant changes raise the build number | CI |
| `bump-version.sh <level>` | Raise the version (`major`, `minor`, `patch`, `build`, or `X.Y.Z`) | Locally |
| `check-design-tokens.sh` | No hardcoded colors, fonts, spacing, radii or sizes outside the design system | CI, Linux |
| `check-localization.py` | Every string is in all five tables with matching format specifiers, and no table has unused keys | CI, Linux |
| `check-personal-data.py [--commits <base>]` | No email addresses outside example domains, home-directory paths, signing material, build outputs or terms on the hashed denylist, in tracked files and, with `--commits`, in new commits' authors and messages | CI, locally, Linux |
| `check-app-bundle.sh <app> [--distribution]` | A built app carries the privacy manifest, usage descriptions, export-compliance key and entitlements | CI, release scripts |
| `build-unsigned.sh [--install]` | Ad-hoc signed Release app with working entitlements; `--install` copies it to `/Applications` | Mac |
| `create-dmg.sh` | Ad-hoc signed Release app in `artifacts/Peek-Installer.dmg` | Mac |
| `release.sh` | Developer ID signed, notarized, stapled DMG (needs secrets; owner only) | `release.yml`, Mac |
| `app-store.sh` | Mac App Store archive, export and optional TestFlight upload (needs secrets; owner only) | `app-store.yml` |
| `generate-assets.swift <master>` | App-icon sizes and the menu-bar template glyph from the master PNG | Mac |

Local outputs go to `build/` and `artifacts/`, which are ignored.

## Continuous integration

| Workflow | Trigger | What it does |
| --- | --- | --- |
| `ci.yml` (`build-and-test`) | Every pull request and push to `main` | Runs `scripts/check.sh` with the event's base and head. Require this check in the `main` ruleset. |
| `ci.yml` (`secret-scan`) | Every pull request and push to `main` | Gitleaks scans the checked-out tree and its reachable Git history. Output is redacted. Require this check as well. |
| `test-installer.yml` | Push to `main`, manual, or a PR changing the installer workflow | Ad-hoc signed DMG as the `Peek-test-installer` artifact for 30 days. Not notarized; not a release. |
| `release.yml` | `v*` tag, or manual | Developer ID signing produces a notarized DMG. For a tag push, a separate job verifies the remote tag and creates the GitHub Release. Secrets are not configured yet. |
| `app-store.yml` | Manual only | App Store package and optional TestFlight upload. Secrets are not configured yet. |

The repository was recreated on 2026-11-25 with a cleaned history. CI rejects
any branch that still contains the old history, so work from an older clone must
be re-applied on a fresh clone.

Apple builds and tests run on `macos-latest`. Gitleaks runs on Linux. GitHub's hosted `macos-13` runner was retired,
so macOS 13 compatibility needs real hardware (PEEK-AUD-07).

## Adding code

* Domain policies go in `Domain` and receive time and configuration as
  parameters.
* macOS APIs go in `Infrastructure` behind a protocol, unless they are lifecycle
  or rendering APIs.
* Observable state and use-case coordination go in `Application`.
* Views and user-facing formatting go in `Presentation`, using only design-system
  tokens and components.
* Live dependencies are wired only in `AppEnvironment`.

`Peek.xcodeproj` is maintained by hand: add every new file to
`project.pbxproj` (file reference, group and the target's build phase). The
tests run with the app as test host and use `@testable import Peek`, so a new
source file belongs to the app target only; a new test file belongs to
`PeekTests`.

## Tests

Each behavior change includes a focused test. Use the fakes in
`PeekTests/Fakes` (event store, notification scheduler, launch at login) and
inject `now`. Priorities:

* boundary values for urgency, dates, filters and persisted preferences;
* malicious or malformed meeting URLs and context-file links;
* ordering and dedupe of ongoing, recurring and duplicated events;
* notification scheduling and rescheduling after time changes;
* export payload compatibility (schema v1);
* contrast of design tokens in every appearance.

Fixtures use fictional people, companies and `example.com` addresses.

## Localization

Strings live in `Peek/Resources/<lang>.lproj/Localizable.strings` for en, it, de,
fr and es; permission prompts are in `InfoPlist.strings`. Add every new key to
all five tables in the same change. The project keeps `.strings` tables rather
than a String Catalog so diffs stay reviewable.

## Brand assets

The app-icon master is `design/brand/peek-app-icon-master.png`. After changing it,
regenerate the asset catalog:

```bash
xcrun swift scripts/generate-assets.swift design/brand/peek-app-icon-master.png
```

This writes every app-icon size and the 1x, 2x and 3x template status icon. Do
not resize these assets by hand. Check the result at 16, 32, 128 and 1024 px.

## Pull-request checklist

The pull-request template lists it. In short: checks, build and tests pass;
the version is bumped when required, with a changelog entry; no secrets,
personal data, derived data or artifacts are committed; strings are localized;
new side effects have a protocol boundary; roadmap, Mac checks and ADRs are
updated when scope changes.


For a GitHub merge, enable **Keep my email addresses private** under the
merger's GitHub email settings. The PR check inspects the branch commits. The
check on `main` also sees the merge commit GitHub creates. If it reports a
non-noreply address, correct the GitHub setting and run CI on the next approved
merge. Keep the existing check and handle any historical exposure privately.


## Cloud work and handoff

Open a draft PR for the workstream branch using the GitHub REST API. GraphQL
may be unavailable in the cloud. Use the PR template for its description.
For a dependent branch, set the parent workstream branch as the draft base so
each diff stays reviewable. After it merges, confirm the successor's base and
version before merging. For example:

```bash
gh api repos/acattelan77/peek/pulls -f title="Title" -f head=codex/slug   -f base=main -f body=@pr-description.md -F draft=true
gh api repos/acattelan77/peek/commits/SHA/check-runs
gh api repos/acattelan77/peek/actions/jobs/JOB_ID/logs
```

Record whether the check ran locally or in CI and include the run URL. Syntax
check modified shell scripts with `bash -n` and parse modified plist and JSON
files. For a merge into `main`, cover the exact final commit in the approval.
The repository monitor looks for `Owner approval: "quoted words"` and
`Approved commit: FULL_SHA` on separate lines in the PR body. An approval from
a different commit or a claim by a tool is not authorization.

For the contributor workflow, keep one workstream per branch. Hand off with
the relevant validation, blockers, and exact next action. When merged, archive
the workstream and retain its pending owner checks in the Mac checklist.
