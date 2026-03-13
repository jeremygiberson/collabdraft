#!/usr/bin/env bash
# Check CollabDraft session status in the user's working directory.
# Usage: bash session-status.sh
#
# Outputs session.json contents if a session exists, or reports no active session.

set -euo pipefail

SESSION_FILE=".collabdraft/session.json"

if [ ! -f "$SESSION_FILE" ]; then
  echo '{"active": false}'
  exit 0
fi

cat "$SESSION_FILE"
