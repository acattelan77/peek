#!/bin/bash
# CI and local checks. The optional base and head delimit commit metadata checks.
set -euo pipefail

cd "$(dirname "$0")/.."

static_only=false
if [[ "${1:-}" == --static ]]; then
    static_only=true
    shift
fi
if [[ "$#" -gt 2 ]]; then
    echo "Usage: $0 [--static] [base-commit [head-commit]]" >&2
    exit 2
fi
base=${1:-}
head=${2:-HEAD}

if [[ -n "$base" && "$base" != "0000000000000000000000000000000000000000" ]]; then
    python3 scripts/check-personal-data.py --commits "$base" --head "$head"
    git diff --check "$base"
    bash scripts/check-version-bump.sh "$base"
else
    python3 scripts/check-personal-data.py
    git diff --check HEAD
fi

bash scripts/check-version.sh
bash scripts/check-design-tokens.sh
python3 scripts/check-localization.py

if [[ "$static_only" == true ]]; then
    exit 0
fi
if ! command -v xcodebuild >/dev/null; then
    echo "Xcode is required for build and tests. Run $0 --static for source checks." >&2
    exit 1
fi

xcodebuild -scheme Peek -configuration Debug -destination 'platform=macOS' \
    -derivedDataPath ./build \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" test
bash scripts/check-app-bundle.sh build/Build/Products/Debug/Peek.app
