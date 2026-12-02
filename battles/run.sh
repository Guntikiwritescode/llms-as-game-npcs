#!/bin/bash
# run.sh [MAX_MINUTES] [--min-free-gb N] [--dry-run]: plays the Pydna battle (Rome v Macedon, default 45 minutes)
# and collects the logs in runs/battle_<time>/. Needs the game, Ollama and an empty game_io folder.
# REQUIRE_AC=0 skips the check that the Mac is on AC power. --dry-run builds the pack and prints what launch.sh would do.
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
B="$ROOT/battles"
. "$ROOT/tools/config.sh"
USAGE="usage: run.sh [MAX_MINUTES] [--min-free-gb N] [--dry-run]"
MAX_MIN=45; DRY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --min-free-gb) MIN_FREE_GB="$2"; shift ;;
    --dry-run) DRY="--dry-run" ;;
    ''|*[!0-9]*) echo "$USAGE"; exit 2 ;;
    *) MAX_MIN="$1" ;;
  esac
  shift
done
q() { printf '%q' "$1"; }
export BRIDGE_MATCH="hq.py"
export BRIDGE_CMD="python3 $(q "$B/commander/hq.py") $(q "$GAME_IO") $MODEL $(q "$B/standalone/pydna/traits.json") $(q "$ROOT/characters/rulers") rom_rome rom_macedon"
PACK_DIR="$ROOT/runs/standalone_build"
"$B/build.sh" "$PACK_DIR"
mkdir -p "$GAME_IO"
if [ -n "$DRY" ]; then
  echo "DRY: would copy frontend_mode.txt and battle_expect.txt into $GAME_IO, start hq.py, wait up to $MAX_MIN minutes, then stop and collect"
  "$ROOT/tools/launch.sh" --dry-run --min-free-gb "$MIN_FREE_GB" --build-id-file "$PACK_DIR/build_id.txt" "$PACK_DIR/tw_standalone_pydna.pack"
  exit $?
fi
[ -e "$GAME_IO/run.lock" ] && { echo "run.lock exists: stop the last run first"; exit 1; }
cp "$B/standalone/pydna/frontend_mode.txt" "$GAME_IO/frontend_mode.txt"
cp "$PACK_DIR/battle_expect.txt" "$GAME_IO/battle_expect.txt"
hsize() { [ -f "$RUN_HEADER" ] && wc -c < "$RUN_HEADER" || echo 0; }
H0="$(hsize)"; RC=0
"$ROOT/tools/launch.sh" --min-free-gb "$MIN_FREE_GB" --build-id-file "$PACK_DIR/build_id.txt" "$PACK_DIR/tw_standalone_pydna.pack" || RC=$?
if [ "$RC" != 0 ] && [ "$(hsize)" = "$H0" ]; then   # refused before starting anything
  rm -f "$GAME_IO/frontend_mode.txt" "$GAME_IO/battle_expect.txt"; exit "$RC"
fi
if [ "$RC" = 0 ]; then   # a failed start has already run stop.sh
  PID="$(cat "$BRIDGE_PID_FILE")"
  END=$(( $(date +%s) + MAX_MIN * 60 ))
  while alive "$PID" && [ "$(date +%s)" -lt "$END" ]; do sleep 5; done
  "$ROOT/tools/stop.sh" || RC=1
fi

D="$ROOT/runs/battle_$(date +%Y%m%d_%H%M)"
mkdir -p "$D"
cp "$PACK_DIR/py_battle.xml" "$D/"
for f in "$GAME_IO"/*; do
  case "$(basename "$f")" in prefs_backup|run.lock) ;; *) [ -e "$f" ] && mv "$f" "$D/" ;; esac
done
echo "$D"
exit "$RC"
