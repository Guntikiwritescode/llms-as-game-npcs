#!/bin/bash
# Runs every Lua test on campaign/lua in a temp dir. LUA picks the interpreter (default lua5.1, else luajit, else lua).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$(dirname "$HERE")/lua"
if [ -z "${LUA:-}" ]; then
  for c in lua5.1 luajit lua; do command -v "$c" >/dev/null 2>&1 && { LUA="$c"; break; }; done
fi
[ -n "${LUA:-}" ] && command -v "$LUA" >/dev/null 2>&1 || { echo "no Lua found: install with brew install luajit"; exit 1; }
T="$(mktemp -d "${TMPDIR:-/tmp}/tw_lua.XXXXXX")"
trap 'rm -rf "$T"' EXIT
python3 -B - "$SRC" "$T" <<'PY'
import sys
src, out = sys.argv[1:3]
def part(name):
    return open(f'{src}/{name}.lua', 'rb').read()
open(f'{out}/main.lua', 'wb').write(part('main'))
open(f'{out}/game.lua', 'wb').write(part('main') + part('world') + b'\n' + part('attack_orders') + b'\n' + part('join_war'))
open(f'{out}/attack_orders.lua', 'wb').write(part('attack_orders') + b'\n')
open(f'{out}/join_war.lua', 'wb').write(part('join_war'))
open(f'{out}/frontend.lua', 'wb').write(part('frontend'))
PY
SCRIPT="$T/main.lua"; GAME="$T/game.lua"; ATK="$T/attack_orders.lua"; JW="$T/join_war.lua"; FE="$T/frontend.lua"
fail=0
run() {
  local name="$1"; shift
  local out; out="$("$LUA" "$HERE/$name.lua" "$@" 2>&1)"
  local rc=$?
  [ "$rc" -eq 0 ] && return
  echo "$out" | grep -E "FAIL|stopped|^lua" | head -40
  echo "$name: rc=$rc"
  fail=1
}
run test_main "$SCRIPT" "$T/w_main/"
run test_army_gone "$SCRIPT" "$ATK" "$T/w_armygone/"
run test_attack_orders "$ATK" "$T/w_attack/"
run test_game_io "$GAME" "$FE" "$T/w_gameio/"
run test_mismatch "$SCRIPT" "$ATK" "$T/w_mismatch/"
run test_named_orders "$SCRIPT" "$ATK" "$GAME" "$T/w_named/"
run test_rulers "$GAME" "$T/w_rulers/"
run test_same_turn "$SCRIPT" "$T/w_sameturn/" "$ATK"
[ "$fail" -eq 0 ] && echo "Lua tests: all passed" || echo "Lua tests: FAILED"
exit "$fail"
