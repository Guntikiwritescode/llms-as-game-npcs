#!/bin/bash
# build.sh [OUT_DIR]: builds the Pydna battle pack (Rome v Macedon) in OUT_DIR (default runs/standalone_build).
# The game_io folder (TW_GAME_IO, else game_io/) is built into the pack, so run it with the same TW_GAME_IO.
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
B="$ROOT/battles"
OUT="${1:-$ROOT/runs/standalone_build}"
mkdir -p "$OUT"
python3 "$B/standalone/armies.py" --slot pydna --a rome --b macedon --out "$OUT"
python3 "$B/standalone/expect.py" "$OUT/py_battle.xml" rome macedon "$OUT/battle_expect.txt"
python3 "$B/standalone/make_start.py" "$B/commander/battle.lua" "$B/standalone/start_template.lua" "$B/standalone/frontend.lua" "$OUT"
python3 "$ROOT/tools/pack.py" "$OUT/tw_standalone_pydna.pack" 4 \
  "lua_scripts\\frontend_scripted.lua=$ROOT/game/files/lua/data.pack/lua_scripts/frontend_scripted.lua+$OUT/frontend.lua" \
  'script\py_pydna\py_battle.xml=@'"$OUT/py_battle.xml" \
  "script\\py_pydna\\py_start.lua=-+$OUT/py_start.lua"
