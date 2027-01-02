#!/bin/bash
# Stop hook: run the source checks before Claude ends a turn. A failure sends
# Claude back once. The second stop always goes through, so a problem Claude
# should not fix (someone else's edit) or a question cannot trap the session.
set -uo pipefail

if python3 -c 'import json, sys; sys.exit(0 if json.load(sys.stdin).get("stop_hook_active") else 1)' 2>/dev/null; then
    exit 0
fi

cd "$(dirname "$0")/../.." || exit 0
bash scripts/check.sh --static >&2 || exit 2
