#!/bin/sh
# Power on a TV over HDMI-CEC with retries.
# Uses playback device type because this TV responds to: on 0 with -t p.

set -u

MAX_TRIES="${MAX_TRIES:-8}"
SLEEP_BETWEEN="${SLEEP_BETWEEN:-4}"
INITIAL_DELAY="${INITIAL_DELAY:-12}"

sleep "$INITIAL_DELAY"

i=1
while [ "$i" -le "$MAX_TRIES" ]; do
  # Send wake command to logical address 0 (TV).
  if echo "on 0" | cec-client -t p -s -d 1 >/dev/null 2>&1; then
    exit 0
  fi

  sleep "$SLEEP_BETWEEN"
  i=$((i + 1))
done

exit 1
