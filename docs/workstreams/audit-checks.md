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
- CI is the macOS verification path.

## Validation

- Linux: shared static checks, missing-input and token-violation trials, workflow
  lint, shell and JSON parsing, and Gitleaks history scan passed.
- [macOS CI and Gitleaks](https://github.com/acattelan77/peek/actions/runs/52492102040)
  and the [draft test installer](https://github.com/acattelan77/peek/actions/runs/52492101924)
  passed. Signing and Claude deny behavior still need their configured environments.

## Exact next action

Run and review the draft PR checks. Require the passing checks in GitHub after approval.
