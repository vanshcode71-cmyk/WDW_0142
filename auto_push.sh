#!/usr/bin/env bash
set -euo pipefail

COUNT=${1:-45}     # number of pushes
DELAY=${2:-2}      # seconds between pushes
FILE="activity.log"
BRANCH=$(git branch --show-current)

for i in $(seq 1 "$COUNT"); do
    echo "Update $i - $(date '+%F %T')" >> "$FILE"
    git add "$FILE"
    git commit -m "chore: automated update $i/$COUNT" -- "$FILE"
    git push -u origin "$BRANCH"
    echo "Pushed $i/$COUNT"
    sleep "$DELAY"
done