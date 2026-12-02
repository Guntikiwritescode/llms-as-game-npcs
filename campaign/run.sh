#!/bin/bash
# run.sh TURNS [--mod DIR] [--min-free-gb N] [--max-minutes M] [--no-build] [--dry-run]
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
START_CMD="${START_CMD:-bash $(printf %q "$HERE/start_game.sh")}"
START_WAIT_SECS="${START_WAIT_SECS:-600}"   # Steam and the campaign take longer to start than a battle
. "$ROOT/tools/config.sh"
export START_CMD
USAGE="usage: run.sh TURNS [--mod DIR] [--min-free-gb N] [--max-minutes M] [--no-build] [--dry-run]"
TURNS="${1:?$USAGE}"; shift
MOD="$ROOT/mods/epirus"; MINS=""; BUILD=1; DRY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --mod) MOD="$2"; shift ;;
    --min-free-gb) MIN_FREE_GB="$2"; shift ;;
    --max-minutes) MINS="$2"; shift ;;
    --no-build) BUILD=0 ;;
    --dry-run) DRY="--dry-run" ;;
    *) echo "$USAGE"; exit 2 ;;
  esac
  shift
done
case "$TURNS" in ''|*[!0-9]*) echo "$USAGE"; exit 2 ;; esac
[ -n "$MINS" ] && case "$MINS" in *[!0-9]*) echo "$USAGE"; exit 2 ;; esac
MOD="$(cd "$MOD" && pwd)" || { echo "no such mod folder: $MOD"; exit 1; }
G="$GAME_IO"
MODBUILD="$MOD/build"
PACK="${PACK_OUT:-$HERE/tw_campaign.pack}"
export TW_GAME_IO="$G"
mkdir -p "$G"
[ -e "$G/run.lock" ] && { echo "run.lock exists: stop the last run first"; exit 1; }

if [ "$BUILD" = 1 ]; then
  python3 -B "$ROOT/mods/build.py" "$MOD" "$MODBUILD" || { echo "mod build failed"; exit 1; }
  bash "$HERE/build.sh" "$PACK" || { echo "pack build failed"; exit 1; }
fi
for f in "$MODBUILD/rulers.json" "$MODBUILD/rulers_on.txt" "$MODBUILD/seat.txt" "$PACK"; do
  [ -f "$f" ] || { echo "missing $f"; exit 1; }
done

BUILD_ID="$(md5f "$HERE/lua/frontend.lua")"
if [ -n "$DRY" ]; then
  echo "DRY: would copy rulers_on.txt, seat.txt, personality_on.txt and regions.txt into $G, write autoplay_on.txt ($TURNS) and fe_cmd.txt, start sea/pathd.py"
  echo "DRY: then tools/launch.sh (below), frontend_start.sh, freeze_watch.sh and autostop.sh${MINS:+ (limit $MINS minutes)}"
  bash "$ROOT/tools/launch.sh" --dry-run --min-free-gb "$MIN_FREE_GB" --build-id "$BUILD_ID" "$PACK"
  exit $?
fi

rm -f "$G"/pathd_stop.txt "$G"/path_req.txt "$G"/path_ans.txt "$G"/freeze_watch_stop.txt "$G"/freeze_watch.log \
  "$G"/sample_normal.txt "$G"/freeze_sample_1.txt "$G"/freeze_sample_2.txt
cp "$MODBUILD/rulers_on.txt" "$G/rulers_on.txt"
cp "$MODBUILD/seat.txt" "$G/seat.txt"
cat "$HERE/personality.txt" > "$G/personality_on.txt"
[ -f "$MODBUILD/personality_on.txt" ] && cat "$MODBUILD/personality_on.txt" >> "$G/personality_on.txt"
cp "$HERE/regions.txt" "$G/regions.txt"
echo "$TURNS" > "$G/autoplay_on.txt"
echo "" > "$G/fe_cmd.txt"

# resume mode keeps from_game.log: the watchers read only what this run adds
LOG_START=1; [ -f "$G/from_game.log" ] && LOG_START=$(( $(wc -c < "$G/from_game.log") + 1 ))
export LOG_START
PYTHONDONTWRITEBYTECODE=1 nohup python3 "$HERE/sea/pathd.py" serve "$G" > "$G/pathd_stdout.log" 2>&1 &
echo $! > "$G/pathd.pid"

export RULERS_JSON="$MODBUILD/rulers.json"
[ -d "$MODBUILD/cultures" ] && export CULTURE_DIR="$MODBUILD/cultures"
export MIN_FREE_GB START_WAIT_SECS
DEADLINE=""; [ -n "$MINS" ] && DEADLINE=$(( $(date +%s) + MINS * 60 ))
bash "$ROOT/tools/launch.sh" --min-free-gb "$MIN_FREE_GB" --build-id "$BUILD_ID" "$PACK" || {
  touch "$G/pathd_stop.txt"; [ -f "$G/pathd.pid" ] && kill "$(cat "$G/pathd.pid")" 2>/dev/null; rm -f "$G/pathd.pid"; exit 1
}

nohup bash "$HERE/frontend_start.sh" > "$G/fe_start.log" 2>&1 &
echo $! > "$G/fe_start.pid"
nohup bash "$HERE/freeze_watch.sh" > /dev/null 2>&1 &
echo $! > "$G/freeze_watch.pid"
nohup bash "$HERE/autostop.sh" $DEADLINE > "$G/autostop.log" 2>&1 &
echo $! > "$G/autostop.pid"
echo "run started: $TURNS turns, logs in $G"
