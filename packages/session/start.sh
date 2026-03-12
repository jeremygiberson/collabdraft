#!/usr/bin/env bash
# Start a CollabDraft session.
# Usage: bash packages/session/start.sh "topic name"
#
# Creates .collabdraft/ directory and writes session.json.
# Exits non-zero if a session is already active.

set -euo pipefail

TOPIC="${1:?Usage: start.sh <topic>}"
SESSION_DIR=".collabdraft"
SESSION_FILE="${SESSION_DIR}/session.json"

if [ -f "$SESSION_FILE" ]; then
  echo "Error: A session is already active. Run packages/session/stop.sh first." >&2
  exit 1
fi

mkdir -p "$SESSION_DIR"
mkdir -p "./session-artifacts"

python3 -c "
import json, datetime, sys
data = {
    'topic': sys.argv[1],
    'startTimestamp': datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'),
    'status': 'active'
}
with open(sys.argv[2], 'w') as f:
    json.dump(data, f, indent=2)
" "$TOPIC" "$SESSION_FILE"

echo "Session started: ${TOPIC}"
echo "Session file: ${SESSION_FILE}"
