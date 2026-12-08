#!/bin/bash
# Find targets that a base revision managed and the working tree no longer does.
# chezmoi never deletes a file just because it left the source state, so such a
# file stays on every machine that was set up earlier. That is how a stale
# ~/.wezterm.lua kept shadowing the config that had moved to ~/.config/wezterm.
#
# Every such target has to be either removed on purpose (.chezmoiremove) or
# listed in tests/allowed-orphans.txt with the reason it may stay.
#
# Usage: tests/check_orphans.sh <base-revision>
# The result depends on the OS it runs on, because .chezmoiignore does.
set -euo pipefail

base_ref="${1:?usage: $0 <base-revision>}"
repo="$(git rev-parse --show-toplevel)"
work="$(mktemp -d)"
cleanup() {
    git -C "$repo" worktree remove --force "$work/base" > /dev/null 2>&1 || true
    rm -rf "$work"
}
trap cleanup EXIT

git -C "$repo" worktree add --quiet --detach "$work/base" "$base_ref"
mkdir -p "$work/home"
printf '[data]\n    dotfiles_profile = "desktop"\n' > "$work/chezmoi.toml"

chezmoi_at() {
    local source_dir="$1"
    shift
    chezmoi --source "$source_dir" --destination "$work/home" --config "$work/chezmoi.toml" \
        --persistent-state "$work/state.boltdb" "$@"
}

managed() {
    chezmoi_at "$1" managed --include=files,symlinks --exclude=externals --path-style=relative | LC_ALL=C sort
}

# Patterns, one per line, with comments and blank lines dropped
patterns() {
    sed -e 's/[[:space:]]*$//' -e '/^[[:space:]]*#/d' -e '/^$/d'
}

managed "$work/base" > "$work/base.txt"
managed "$repo" > "$work/head.txt"

{
    if [ -f "$repo/.chezmoiremove" ]; then
        chezmoi_at "$repo" execute-template < "$repo/.chezmoiremove" | patterns
    fi
    patterns < "$repo/tests/allowed-orphans.txt"
} > "$work/handled.txt"

status=0
while IFS= read -r target; do
    handled=no
    while IFS= read -r pattern; do
        # A pattern covers the target itself and everything below it
        # shellcheck disable=SC2053
        if [[ "$target" == $pattern || "$target" == $pattern/* ]]; then
            handled=yes
            break
        fi
    done < "$work/handled.txt"

    if [ "$handled" = no ]; then
        echo "orphan: $target"
        status=1
    fi
done < <(LC_ALL=C comm -23 "$work/base.txt" "$work/head.txt")

if [ "$status" -ne 0 ]; then
    echo ""
    echo "These targets were managed at $base_ref and no longer are, so they stay behind"
    echo "on machines that are already set up. Add each one to .chezmoiremove to delete"
    echo "it, or to tests/allowed-orphans.txt with the reason it may stay."
else
    echo "No unhandled orphans relative to $base_ref."
fi
exit "$status"
