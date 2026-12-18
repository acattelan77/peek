# Workstream: Loopback HTTP context links

- Roadmap ID: PEEK-290
- Status: Active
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
- [ ] CI `build-and-test` green

## Validation

- Linux: the four check scripts and `git diff --check`. Build and tests run in
  CI only (no Xcode in the cloud session).

## Decisions and open questions

- Loopback only, by host name, not by resolved address: `localhost.example.com`
  and `127.0.0.2` are rejected.

## Exact next action

Read the CI result of the draft pull request; fix until `build-and-test` passes.
