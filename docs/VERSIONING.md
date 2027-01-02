# Versioning

Peek uses Semantic Versioning for `MARKETING_VERSION` and a monotonically increasing integer for `CURRENT_PROJECT_VERSION`.

The single source of truth is `Configuration/Version.xcconfig`.

## When to bump

| Change | Bump | Examples |
| --- | --- | --- |
| Major | `major` | Incompatible settings format, removed core workflow, minimum-OS jump with meaningful user impact |
| Minor | `minor` | New user-visible feature, redesigned experience, substantial release milestone |
| Patch | `patch` | User-visible bug fix, small behavior or compatibility improvement |
| Build only | `build` | Repackaging or rebuilding the same marketing version |
| No bump | None | Documentation, comments, tests, or internal refactoring with no release impact |

Every marketing-version bump also increments the build number. Run one bump for the whole logical change set, not once per commit.

## Parallel pull requests

Parallel pull requests bump from the same base. After another one merges, bring
your branch up to date with `main`, take `main`'s values in
`Configuration/Version.xcconfig`, rerun the bump with the same level, and move
your `CHANGELOG.md` entry under the new version.

## Commands

```bash
bash scripts/bump-version.sh minor
bash scripts/bump-version.sh patch
bash scripts/bump-version.sh build
bash scripts/bump-version.sh 2.0.0
bash scripts/check-version.sh
```

The explicit version form sets the marketing version and increments the build number.

## Required accompanying changes

- Update `CHANGELOG.md`.
- Update `docs/ROADMAP.md` for items whose state changes.
- Include the version in release notes and artifacts.
- Run `scripts/check-version.sh`, build, and tests before handoff.

CI runs `scripts/check-version-bump.sh` against the base commit. If anything under `Peek/`, `Peek.xcodeproj/` or `Configuration/`, or a local packaging script (`build-unsigned.sh`, `create-dmg.sh`) changed, the build number must be higher than the base. The first commit that introduces centralized versioning is accepted as the baseline.

The app displays `Version <marketing> (<build>)` from its compiled bundle metadata in Preferences.
