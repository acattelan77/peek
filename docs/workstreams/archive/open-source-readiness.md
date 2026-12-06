# Workstream: open-source readiness

- Roadmap ID: PEEK-289
- Status: Done (merged to main 2026-12-06; owner steps on GitHub stay listed under PEEK-289 in docs/ROADMAP.md)
- Owner: Claude Code
- Branch/worktree: claude/project-thread-7x6gwj
- Last updated: 2026-12-06

## Objective

Bring the repository's community files to what an outside contributor expects
from an open-source project.

## Scope

- `CODE_OF_CONDUCT.md` (Contributor Covenant 2.1).
- Issue templates and `config.yml` in `.github/ISSUE_TEMPLATE/`.
- A first-contribution path in `CONTRIBUTING.md`.
- `SECURITY.md` pointing at GitHub private vulnerability reporting.
- `.github/dependabot.yml` for GitHub Actions.

## Out of scope

- App code, version bump, releases and tags.
- Repository settings (the cloud session cannot write them): left to the owner.

## Claimed files and subsystems

- `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, `SECURITY.md`
- `.github/ISSUE_TEMPLATE/`, `.github/dependabot.yml`

## Dependencies

- Owner enables private vulnerability reporting; until then the SECURITY.md
  and code-of-conduct report links have no form behind them.

## Progress

- [x] Community files added.
- [ ] Owner settings: private vulnerability reporting, topics, Wiki off.
- [ ] README screenshots in demo mode (owner).

## Validation

- Linux: check-version, check-design-tokens, check-localization,
  check-personal-data (`--commits origin/main`), `git diff --check`, YAML parse.
- Build and tests ran in CI, not locally: `build-and-test` passed on c8dcd8d,
  https://github.com/acattelan77/peek/actions/runs/47542760231

## Decisions and open questions

- Conduct reports reuse the private vulnerability form (title prefix
  "Conduct:"), because the project publishes no contact email.

## Exact next action

Owner enables private vulnerability reporting, then reviews and merges the pull
request locally.
