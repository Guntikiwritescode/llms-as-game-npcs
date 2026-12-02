#!/bin/bash
# collect.sh NAME [MOD_DIR]: moves the run's files from game_io to runs/NAME_<time>/.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
. "$ROOT/tools/config.sh"
NAME="${1:?usage: collect.sh NAME [MOD_DIR]}"
B="$(cd "${2:-$ROOT/mods/epirus}" && pwd)/build"
RUNS="$(mkdir -p "${RUNS_DIR:-$ROOT/runs}" && cd "${RUNS_DIR:-$ROOT/runs}" && pwd)"
cd "$GAME_IO"
[ -e run.lock ] && { echo "run.lock still there: run tools/stop.sh first"; exit 1; }
D="$RUNS/${NAME}_$(date +%Y%m%d_%H%M)"
mkdir -p "$D"
for f in applied.txt atk.log bridge_log.jsonl bridge_state.json bridge_status.txt bridge_stdout.log diplo.log diplo_state.json fe_cmd.txt \
  from_game.log game_state.txt game_status.txt game_status_a.txt game_status_b.txt game_state_a.txt game_state_b.txt walk_tiles.txt walk_tiles_a.txt walk_tiles_b.txt camp_cmd.txt probe.log world_dump_done.txt run_header.txt twprobe.log twprobe_watch.txt \
  path_req.txt path_ans.txt pathd.log pathd_stdout.log pathd.pid pathd_stop.txt fe_start.log orders_t*.txt orders_t*.partial hold.txt stop.txt \
  freeze_watch.log freeze_watch_stop.txt freeze_sample_*.txt sample_normal.txt \
  rulers_on.txt regions.txt demo_log.md autostop.log late stale; do
  for g in $f; do [ -e "$g" ] && mv "$g" "$D/"; done
done
cp autoplay_on.txt "$D/autoplay_on.txt"
cp personality_on.txt "$D/personality_on.txt"
cp "$B/rulers.json" "$D/rulers.json"
cp "$B/seat.txt" "$D/seat.txt"
echo "$D"
