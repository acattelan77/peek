#!/bin/bash
# Run before loading any signing credentials.
set -euo pipefail

case "${GITHUB_REF:?GitHub ref is required}" in
    refs/heads/main) ;;
    refs/tags/v*)
        if [[ "${1:-}" != --allow-tag ]]; then
            echo "Run the App Store workflow from main." >&2
            exit 1
        fi
        git merge-base --is-ancestor HEAD origin/main
        version=$(awk -F ' = ' '/^MARKETING_VERSION = / { print $2 }' Configuration/Version.xcconfig)
        if [[ "$GITHUB_REF" != "refs/tags/v$version" ]]; then
            echo "The release tag must match the candidate version (v$version)." >&2
            exit 1
        fi
        ;;
    *)
        echo "Choose main or the authorized Developer ID release tag." >&2
        exit 1
        ;;
esac

commit=$(git rev-parse HEAD)
conclusion=$(gh run list --repo "${GITHUB_REPOSITORY:?GitHub repository is required}" \
    --workflow ci.yml --branch main --event push --commit "$commit" \
    --limit 1 --json conclusion --jq '.[0].conclusion')
if [[ "$conclusion" != success ]]; then
    echo "The candidate must have a successful CI push run on main. Commit: $commit." >&2
    exit 1
fi
