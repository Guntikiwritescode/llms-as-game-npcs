#!/bin/bash
# freeze_watch.sh: writes FREEZE to freeze_watch.log when from_game.log and atk.log stop growing for QUIET seconds (default 120).
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$(dirname "$HERE")/tools/config.sh"
G="$GAME_IO"
QUIET=${QUIET:-120}
L="$G/freeze_watch.log"
echo "start $(date +%H:%M:%S) quiet=$QUIET" >> "$L"
new_log() { tail -c +"${LOG_START:-1}" "$G/from_game.log" 2>/dev/null; }
base=0; last=""; since=$(date +%s)
while true; do
  [ -e "$G/freeze_watch_stop.txt" ] && { echo "stop file $(date +%H:%M:%S)" >> "$L"; exit 0; }
  P=$(cat "$G/game.pid" 2>/dev/null)
  if [ -z "$P" ] || ! kill -0 "$P" 2>/dev/null; then sleep 5; continue; fi
  if ! new_log | grep -q "STATE turn="; then since=$(date +%s); sleep 5; continue; fi
  now="$(stat -f %z "$G/from_game.log" 2>/dev/null)/$(stat -f %z "$G/atk.log" 2>/dev/null)"
  t=$(date +%s)
  if [ "$now" != "$last" ]; then last="$now"; since=$t; fi
  if [ $base = 0 ] && new_log | grep -q "STATE turn=4"; then
    sample "$P" 3 -file "$G/sample_normal.txt" >/dev/null 2>&1; base=1; echo "baseline sample $(date +%H:%M:%S) pid=$P" >> "$L"
  fi
  if [ $((t - since)) -ge $QUIET ]; then
    # the samples come first: autostop.sh stops the run as soon as it sees the FREEZE line
    line="FREEZE $(date +%H:%M:%S) pid=$P logs quiet for $((t - since)) s sizes=$now"
    sample "$P" 3 -file "$G/freeze_sample_1.txt" >/dev/null 2>&1
    sleep 20
    sample "$P" 3 -file "$G/freeze_sample_2.txt" >/dev/null 2>&1
    echo "samples taken $(date +%H:%M:%S)" >> "$L"
    echo "$line" >> "$L"
    exit 0
  fi
  sleep 5
done
