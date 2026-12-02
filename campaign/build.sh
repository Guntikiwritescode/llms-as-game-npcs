#!/bin/bash
# build.sh [OUT_PACK]: joins the Lua sources into the campaign pack (default campaign/tw_campaign.pack).
set -e
set -o pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
OUT="${1:-$HERE/tw_campaign.pack}"
LUA="$LUA_OUT"
if [ -z "$LUA" ]; then LUA="$(mktemp -d)"; trap 'rm -rf "$LUA"' EXIT; fi
FE="$ROOT/game/files/lua/data.pack/lua_scripts/frontend_scripted.lua"
GS="$ROOT/game/files/lua/data_rome2.pack/campaigns/main_rome/scripting.lua"
mkdir -p "$LUA"
python3 -B - "$HERE/lua" "$LUA" <<'PY'
import hashlib, sys
src, out = sys.argv[1:3]
PH = b'BUILD_ID_PLACEHOLDER'
def stamped(name):
    data = open(f'{src}/{name}.lua', 'rb').read()
    return data.replace(PH, hashlib.md5(data).hexdigest().encode())
game = stamped('main') + stamped('world') + b'\n' + stamped('attack_orders') + b'\n' + stamped('join_war')
open(f'{out}/add_game.lua', 'wb').write(game)
open(f'{out}/add_frontend.lua', 'wb').write(stamped('frontend'))
PY
if command -v luac5.1 >/dev/null 2>&1; then
  luac5.1 -p "$LUA/add_game.lua" "$LUA/add_frontend.lua" || { echo "luac5.1 -p: syntax error, no pack built"; exit 1; }
elif command -v luajit >/dev/null 2>&1; then
  for f in "$LUA/add_game.lua" "$LUA/add_frontend.lua"; do
    luajit -b "$f" /dev/null || { echo "luajit -b: syntax error in $f, no pack built"; exit 1; }
  done
else
  echo "no luac5.1 or luajit: Lua syntax check skipped" >&2
fi
[ -f "$FE" ] && [ -f "$GS" ] || { echo "the game's Lua files are missing under game/files/lua"; exit 1; }
python3 -B "$ROOT/tools/pack.py" "$OUT" 4 "lua_scripts\\frontend_scripted.lua=$FE+$LUA/add_frontend.lua" \
  "campaigns\\main_rome\\scripting.lua=$GS+$LUA/add_game.lua"
