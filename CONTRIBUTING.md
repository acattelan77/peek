# Contributing

Thanks for your interest in Peek. Small, focused changes are preferred. For an
architectural or product-scope change, open an issue first so the scope can be
agreed. Everyone taking part follows the [Code of Conduct](CODE_OF_CONDUCT.md).

## Your first contribution

1. Fork the repository and create a branch from `main`.
2. Make one logical change. Add a test for any behavior change, put every
   user-visible string through `NSLocalizedString` in all five languages, and
   take colors, fonts and spacing from the design system.
3. Run the checks and the build on a Mac with Xcode 26 or later:

   ```bash
   bash scripts/check-version.sh
   bash scripts/check-design-tokens.sh
   python3 scripts/check-localization.py
   python3 scripts/check-personal-data.py
   xcodebuild -scheme Peek -destination "platform=macOS" -derivedDataPath ./build \
     CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" test
   ```

4. Open a pull request and fill in its template. CI runs the same checks. If
   your change touches the app, CI also asks for a version bump; the maintainer
   can do that for you.

For screenshots, launch Peek with fictional demo data:
`PEEK_DEMO=1 /Applications/Peek.app/Contents/MacOS/Peek`. Never commit calendar data, screenshots with real events, real
names or email addresses, signing material, API keys, `build/` or `artifacts/`.
Commit with your GitHub noreply email. Maintainers merging on GitHub: the merge or
squash commit is written with your account email, so keep "Keep my email
addresses private" enabled in your GitHub email settings.

## Larger changes and agents

Regular contributors and coding agents follow the full process in
[`AGENTS.md`](AGENTS.md): where each fact lives, how to claim work in
`docs/workstreams/`, the invariants that must not break, versioning and handoff.
Build and test details are in [`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md).

## License

By contributing, you agree that your contributions are licensed under the
project's [MIT License](LICENSE).

Security issues: see [`SECURITY.md`](SECURITY.md).
