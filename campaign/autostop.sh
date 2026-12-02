#!/bin/bash
# autostop.sh [DEADLINE_EPOCH]: stops the run when the turns are played, the game freezes or exits, or the deadline passes.
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
. "$ROOT/tools/config.sh"
G="$GAME_IO"
DL="$1"
seen=0
while true; do
  why=""
  stopped="$(tail -c +"${LOG_START:-1}" "$G/from_game.log" 2>/dev/null | grep -m1 'AUTOPLAY stopped:')"
  if [ -n "$stopped" ]; then why="AUTOPLAY stopped seen: $stopped"
  elif grep -q "^FREEZE" "$G/freeze_watch.log" 2>/dev/null; then why="FREEZE seen: $(grep -m1 '^FREEZE' "$G/freeze_watch.log")"
  elif [ -n "$DL" ] && [ "$(date +%s)" -ge "$DL" ]; then why="time limit reached (deadline $DL)"
  elif pgrep -x "$GAME_PROC_NAME" >/dev/null 2>&1; then seen=1
  elif [ "$seen" = 1 ]; then why="game process gone"
  fi
  if [ -n "$why" ]; then
    echo "$(date '+%H:%M:%S') $why"
    [ "$(cat "$G/autostop.pid" 2>/dev/null)" = "$$" ] && rm -f "$G/autostop.pid"
    bash "$ROOT/tools/stop.sh"; exit 0
  fi
  sleep 3
done
