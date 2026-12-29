# Workstream: Audit governance and release evidence

- Roadmap ID: PEEK-AUD-11
- Status: In review
- Owner: Codex
- Branch/worktree: `codex/audit-governance`
- Last updated: 2026-12-29

## Objective

Record the product and control decisions, set up read-only monitoring, and
give the owner a release baseline and verification procedure.

## Claimed files and subsystems

- Agent entry point, product, security, operations, decisions, assessment,
  PR and Issue templates, and GitHub monitoring workflow.

## Dependencies

- Shared CI and the native verification workstreams.
- Owner review of tier, thresholds, tracker choices and GitHub settings.

## Validation

- Linux: shared static checks, workflow lint, Python parsing and synthetic
  monitor tests. Read-only GitHub queries correctly found missing main checks.
- Shortening provenance: command details and cloud handoff moved to Development,
  app boundaries to Product and Security, release procedures to Operations,
  and review and approval details to the PR template and review guide.
  Existing tests and ADRs remain authoritative.

## Exact next action

Review the draft and confirm the owner’s first setup step before reviewing merge eligibility.
