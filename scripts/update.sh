#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="commands.txt"
MAX_LINES=100

WEIGHTS=(20 12 12 11 10 9 8 7 5 4 2)

pick_count() {
  local r=$((RANDOM % 100))
  local acc=0
  local i
  for i in "${!WEIGHTS[@]}"; do
    acc=$((acc + WEIGHTS[i]))
    if (( r < acc )); then
      echo "$i"
      return
    fi
  done
  echo 0
}

COUNT=$(pick_count)
echo "Today's update count: $COUNT"

if (( COUNT == 0 )); then
  echo "No updates today."
  exit 0
fi

touch "$LOG_FILE"

for ((i = 1; i <= COUNT; i++)); do
  TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
  echo "$TS tip $i/$COUNT" >> "$LOG_FILE"
  tail -n "$MAX_LINES" "$LOG_FILE" > "${LOG_FILE}.tmp"
  mv "${LOG_FILE}.tmp" "$LOG_FILE"
  git add "$LOG_FILE"
  git commit -m "feat: update cheatsheet $TS ($i/$COUNT)"
  echo "Created commit $i/$COUNT"
done
