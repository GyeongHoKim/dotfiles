#!/bin/bash
# GitHub Actions Linux jobs: install with dotfiles_profile=server and run verify_install.sh.
# A fresh install alone does not show whether the scripts can run a second time,
# so two more applies follow it:
#   1. a plain second apply, as on any machine that is already set up, and
#   2. an apply after the script state is cleared, which runs every script again
#      on top of a finished installation (the documented recovery procedure).
set -e
EXIT_CODE=0
SOURCE_DIR=/home/testuser/dotfiles
OVERRIDE_DATA='{"dotfiles_profile":"server"}'

sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply --source "$SOURCE_DIR" \
  --override-data "$OVERRIDE_DATA" || EXIT_CODE=$?
export DOTFILES_PROFILE=server
"$SOURCE_DIR/tests/verify_install.sh" || EXIT_CODE=$?

if [ "$EXIT_CODE" -eq 0 ]; then
  export PATH="$HOME/bin:$HOME/.local/bin:$PATH"

  echo "=== Second apply ==="
  chezmoi apply --source "$SOURCE_DIR" --override-data "$OVERRIDE_DATA" || EXIT_CODE=$?

  echo "=== Apply after clearing the script state ==="
  chezmoi state delete-bucket --bucket=scriptState
  chezmoi state delete-bucket --bucket=entryState
  chezmoi apply --source "$SOURCE_DIR" --override-data "$OVERRIDE_DATA" || EXIT_CODE=$?
  "$SOURCE_DIR/tests/verify_install.sh" || EXIT_CODE=$?
fi

/home/testuser/collect_debug.sh || true
exit "$EXIT_CODE"
