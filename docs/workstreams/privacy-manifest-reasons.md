# Workstream: Privacy manifest required reasons

- Roadmap ID: PEEK-287
- Status: Active (draft pull request open; owner merges)
- Owner: Claude Code (cloud session)
- Branch/worktree: `claude/project-thread-guk81j`
- Last updated: 2026-12-05

## Objective

Every required-reason API Peek calls is declared in `PrivacyInfo.xcprivacy`,
and CI fails when a declared reason disappears.

## Scope

- Add file-timestamp reason `C617.1`: `MetricKitCollector` reads the creation
  date of its own diagnostics files in the app container to prune them.
- `scripts/check-app-bundle.sh` requires `CA92.1`, `3B52.1` and `C617.1`.
- Patch bump to 1.16.7 (61), changelog, roadmap, `docs/APP_STORE.md` line.

## Out of scope

- Privacy-label stance (owner decision) and the collected-data entries.
- Running the App Store workflow (needs the owner's secrets).

## Claimed files and subsystems

- `Peek/Resources/PrivacyInfo.xcprivacy`
- `scripts/check-app-bundle.sh` (privacy manifest block only)

## Dependencies

- PEEK-253: the first App Store upload is where Apple confirms the manifest.

## Progress

- [x] Audit of required-reason API calls in `Peek/Sources`: UserDefaults,
      `contentModificationDate` (context file), `creationDate` (diagnostics).
      No system boot time, disk space or active keyboard APIs.
- [x] Manifest entry, bundle check, version bump, docs
- [x] CI `build-and-test` green on the pull request

## Validation

- Linux: `plistlib` parses the manifest; `bash -n` on the script; the four
  check scripts; `git diff --check`. Build, tests and the bundle check ran in
  CI, not locally: https://github.com/acattelan77/peek/actions/runs/47532490418/job/145712560335

## Decisions and open questions

- None.

## Exact next action

Owner merges the pull request; then move this file to `docs/workstreams/archive/`.
