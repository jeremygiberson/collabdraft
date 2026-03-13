#!/usr/bin/env bash
# Stop a CollabDraft session in the user's working directory.
# Usage: bash session-stop.sh
#
# Updates session.json status to "completed" and records the end timestamp.
# Exits non-zero if no session is active.

set -euo pipefail

SESSION_DIR=".collabdraft"
SESSION_FILE="${SESSION_DIR}/session.json"

if [ ! -f "$SESSION_FILE" ]; then
  echo "Error: No active session found." >&2
  exit 1
fi

python3 -c "
import json, datetime, sys
with open(sys.argv[1], 'r') as f:
    data = json.load(f)
data['endTimestamp'] = datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
data['status'] = 'completed'
with open(sys.argv[1], 'w') as f:
    json.dump(data, f, indent=2)
print('Session ended: ' + data['topic'])
" "$SESSION_FILE"
