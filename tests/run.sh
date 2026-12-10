#!/usr/bin/env bash
# Render harness: sources the segments and compares plain text output.
set -u

ROOT=$(cd "$(dirname "$0")/.." && pwd)
ESC=$(printf '\033')
PASS=0
FAIL=0

# shellcheck source=/dev/null
. "$ROOT/prompt/core.sh"
# shellcheck source=/dev/null
. "$ROOT/prompt/git.sh"
# shellcheck source=/dev/null
. "$ROOT/prompt/exit.sh"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

strip() {
    sed "s/${ESC}\[[0-9;]*m//g"
}

check() {
    local name=$1 want=$2 got=$3
    if [ "$want" = "$got" ]; then
        PASS=$((PASS + 1))
        printf 'ok   %s\n' "$name"
    else
        FAIL=$((FAIL + 1))
        printf 'fail %s\n  want: [%s]\n  got:  [%s]\n' "$name" "$want" "$got"
    fi
}

check "exit is silent on success" "" "$(prompt_exit_segment 0 | strip)"
check "exit reports the failure code" "x7" "$(prompt_exit_segment 7 | strip)"

mkdir -p "$TMP/alpha/beta/gamma"
check "path keeps the trailing components" ".../alpha/beta/gamma" \
    "$(cd "$TMP/alpha/beta/gamma" && PROMPT_PATH_DEPTH=3 prompt_path_segment | strip)"
check "path collapses the home directory" "~" \
    "$(cd "$HOME" && prompt_path_segment | strip)"

if command -v git >/dev/null 2>&1; then
    git init -q "$TMP/repo"
    touch "$TMP/repo/untracked"
    dirty=$(cd "$TMP/repo" && prompt_git_segment | strip)
    case $dirty in
        *"*") check "git segment marks a dirty tree" "dirty" "dirty" ;;
        *) check "git segment marks a dirty tree" "dirty" "clean" ;;
    esac
    clean=$(cd "$TMP/repo" && rm -f untracked && prompt_git_segment | strip)
    case $clean in
        *"*") check "git segment is quiet on a clean tree" "clean" "dirty" ;;
        *) check "git segment is quiet on a clean tree" "clean" "clean" ;;
    esac
else
    printf 'skip git segment checks, git not on PATH\n'
fi

PROMPT_SEGMENTS=(exit)
prompt_render >/dev/null
case $PS1 in
    *'$ ') check "render ends with the prompt marker" "1" "1" ;;
    *) check "render ends with the prompt marker" "1" "0" ;;
esac

printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
