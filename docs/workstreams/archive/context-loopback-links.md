# Workstream: Loopback HTTP context links

- Roadmap ID: PEEK-290
- Status: Done (merged in PR 18; Mac checks pending in `docs/MAC_CHECKS.md`)
- Owner: Claude Code
- Branch/worktree: `claude/context-loopback-links`
- Last updated: 2026-12-18

## Objective

A context-file link to a local web app (`http://localhost:<port>/…`) shows on
the meeting page and in the day block and opens in the browser on click.

## Scope

- `ContextLinkPolicy` accepts `http` to `localhost` and `127.0.0.1`, without
  credentials.
- Tests, ADR 0008, pointers in ADR 0004, `SECURITY.md` and `docs/ARCHITECTURE.md`.

## Out of scope

- Any other host or scheme, `::1`, links opened without a click.
- Context-file format changes: `schemaVersion` stays `1`.

## Claimed files and subsystems

- `Peek/Sources/Domain/Context/MeetingContextFile.swift` (`ContextLinkPolicy`)
- `PeekTests/MeetingContextTests.swift` (`ContextLinkPolicyTests`)

## Dependencies

- None. The writer that adds such links lives outside this repository.

## Progress

- [x] Policy change and tests
- [x] ADR 0008, docs, changelog, version 1.17.0 (build 63), Mac checks
- [x] CI `build-and-test` green

## Validation

- Linux: the four check scripts and `git diff --check`. Build and tests ran in
  CI only (no Xcode in the cloud session):
  https://github.com/acattelan77/peek/actions/runs/50395001996/job/155492295890

## Decisions and open questions

- Loopback only, by host name, not by resolved address: `localhost.example.com`
  and `127.0.0.2` are rejected.

## Exact next action

Owner: run the PEEK-290 checks in `docs/MAC_CHECKS.md` on a Mac.
