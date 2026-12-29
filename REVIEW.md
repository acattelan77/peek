# Peek review guide

Review the proposed outcome, the exact commit, and the affected paths from
[CODEOWNERS](.github/CODEOWNERS). Take rules from the base branch. If you wrote
the change, leave the independent review to another session.

- Look for a missed, repeated or misleading alert, stale or duplicate event,
  wrong calendar scope, and incorrect behavior after sleep or permission
  changes.
- Check privacy and the contracts in [Product](docs/PRODUCT.md#invariants).
  Confirm the named tests still exercise the expected failure and success paths.
- For workflow and release changes, trace permissions, credentials, the
  reviewed commit, the required checks, and which actions can publish.
- For app changes, check empty, loading, error and denial states where they
  apply. Inspect native appearance and assistive-technology evidence.
- Check the owner's plain-language summary against the evidence. Report
  release blockers, regressions and unverified claims with paths and the
  smallest demonstrable fix. Leave formatting to the repository checks.

For high risk, record the reviewer session, exact commit and outcome in the PR.
The owner decides whether to approve the change after independent review.
