#!/usr/bin/env bash
# One-time setup: pull the Google Apps Script project into apps-script/ with clasp,
# then commit and push it so it can be edited in the repo.
#
# Run from the repo root on your own computer (macOS/Linux terminal, or Git Bash on Windows):
#   bash tools/clasp-setup.sh
#
# Before running: turn on "Google Apps Script API" at
#   https://script.google.com/home/usersettings
#
# Your Google sign-in is saved by clasp in ~/.clasprc.json (your home folder),
# never inside this repo.
#
# Day-to-day after setup:
#   git pull && (cd apps-script && clasp push)
set -euo pipefail

SCRIPT_ID="1VVgz5LRdB2tE_PUeat08spzbpcav8Qmw04Ef2UHevOHxqrbvFBJG2xih"
DIR="apps-script"

cd "$(git rev-parse --show-toplevel)"

if ! command -v npm >/dev/null 2>&1; then
  echo "Node.js is not installed. Install it from https://nodejs.org, then run this again." >&2
  exit 1
fi

if ! command -v clasp >/dev/null 2>&1; then
  echo "Installing clasp..."
  npm install -g @google/clasp
fi

if [ ! -f "$HOME/.clasprc.json" ]; then
  echo "Opening your browser to sign in to Google. Use the account that owns the script."
  clasp login
fi

git pull --ff-only

if [ -f "$DIR/.clasp.json" ]; then
  echo "$DIR/ is already set up. Pulling the latest code from Google instead."
  (cd "$DIR" && clasp pull)
else
  mkdir -p "$DIR"
  (cd "$DIR" && clasp clone "$SCRIPT_ID")
fi

git add "$DIR"
if git diff --cached --quiet; then
  echo "Nothing new to commit."
else
  git commit -m "Add Apps Script project via clasp"
fi

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
git push -u origin "$BRANCH"
echo
echo "Done. The script is in $DIR/ on branch '$BRANCH'."
