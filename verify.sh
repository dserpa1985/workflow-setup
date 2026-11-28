#!/usr/bin/env bash
set -Eeuo pipefail

FAIL=0

echo
echo "========== DEVI VERIFICATION =========="

ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"

echo "Branch: $(git branch --show-current)"
echo "Commit: $(git rev-parse HEAD)"

# Working tree integrity
if [[ -z "$(git status --porcelain=v1 --untracked-files=all)" ]]; then
    echo "PASS: Working tree clean"
else
    echo "FAIL: Working tree contains changes"
    git status --short
    FAIL=1
fi

# Whitespace integrity
if git diff --check HEAD; then
    echo "PASS: Whitespace validation"
else
    echo "FAIL: Whitespace errors"
    FAIL=1
fi

# Remote synchronization
UPSTREAM="$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)"

if [[ -z "$UPSTREAM" ]]; then
    echo "WARN: No upstream configured"
    FAIL=1
else
    REMOTE="${UPSTREAM%%/*}"

    if git fetch --quiet "$REMOTE"; then
        COUNTS="$(git rev-list --left-right --count "HEAD...$UPSTREAM")"
        read -r AHEAD BEHIND <<< "$COUNTS"

        echo "Local ahead: $AHEAD"
        echo "Remote ahead: $BEHIND"

        if [[ "$AHEAD" -eq 0 && "$BEHIND" -eq 0 ]]; then
            echo "PASS: Remote synchronized"
        else
            echo "FAIL: Repository drift detected"
            FAIL=1
        fi
    else
        echo "FAIL: Remote fetch failed"
        FAIL=1
    fi
fi

echo
if [[ "$FAIL" -eq 0 ]]; then
    echo "DEVI RESULT: PASS"
else
    echo "DEVI RESULT: FAIL"
fi

exit "$FAIL"
