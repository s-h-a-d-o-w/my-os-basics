#!/bin/bash
THRESHOLD=90
STATE_DIR="$HOME/.cache/disk-space-alerts"
mkdir -p "$STATE_DIR"

df -P -l | awk 'NR > 1 {print $5, $6}' |
while read -r percent mount; do
    used=${percent%\%}
    # Skip pseudo-filesystems and check only filesystems at or above the threshold.
    case "$mount" in /proc*|/sys*|/run*|/dev*|/tmp|/tmp/*) continue ;; esac

    # Use a stable filename for each mount point.
    key=$(printf '%s' "$mount" | tr '/ ' '__')
    state="$STATE_DIR/$key"

    if [ "$used" -ge "$THRESHOLD" ] && [ ! -e "$state" ]; then
        notify-send "Low disk space" "$mount is ${used}% full."
        touch "$state"
    elif [ "$used" -lt "$THRESHOLD" ]; then
        rm -f "$state"
    fi
done
