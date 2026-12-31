# Workstream: Audit checks and workflow controls

- Roadmap ID: PEEK-AUD-08
- Status: In review
- Owner: Codex
- Branch/worktree: `codex/audit-checks`
- Last updated: 2026-12-29

## Objective

Use the same fail-closed checks locally and in GitHub Actions, with explicit workflow permissions and verifiable release inputs.

## Claimed files and subsystems

- `.github/workflows/`, `scripts/check*`, `.github/CODEOWNERS`, `.claude/settings.json`, `docs/DEVELOPMENT.md`, `docs/ROADMAP.md`, `docs/APP_STORE.md`, `docs/RELEASE.md`, and this workstream.

## Dependencies

- GitHub settings, bot identity, and signing environment arrangement require the owner.
- The fresh review of `d746f20` identified missing required checks on `main`
  and missing release tag and environment protections. The workflow follow-up
  scopes write access to tag publication and checks the remote tag against the
  signed commit. The owner applies the GitHub settings.
- CI is the macOS verification path.

## Validation

- Linux: shared static checks, missing-input and token-violation trials, workflow
  lint, shell and JSON parsing, and Gitleaks history scan passed.
- Release publication tests used a local fixture repository and a stub publisher.
  Matching lightweight and annotated tags passed. A moved or missing tag
  stopped before publication. Workflow lint and the permission checks passed.
- [macOS CI and Gitleaks](https://github.com/acattelan77/peek/actions/runs/52492102040)
  and the [draft test installer](https://github.com/acattelan77/peek/actions/runs/52492101924)
  passed. Signing and Claude deny behavior still need their configured environments.

## Exact next action

Require `build-and-test` and `secret-scan` in the active `main` ruleset.
Review the updated workflow and its CI results before approval.
