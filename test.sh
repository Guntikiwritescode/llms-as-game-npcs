#!/bin/bash
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
LUA=""
for c in lua5.1 luajit; do command -v "$c" > /dev/null && { LUA="$c"; break; }; done
[ -n "$LUA" ] || { echo "LuaJIT not found; install with: brew install luajit"; exit 1; }
export LUA
T=$(mktemp -d)
BAD=0
run() {
  "$@" > "$T/out" 2>&1 || { echo "FAIL  $*"; tail -20 "$T/out"; BAD=1; }
}
run python3 characters/generator/tests/test_generator.py
run python3 characters/generator/tests/test_checks.py
run python3 characters/rulers/check.py
run python3 characters/rulers/check.py --selftest
run python3 brain/tests/test_memory.py
run python3 brain/tests/test_news.py
run python3 brain/tests/test_scrub.py
run python3 knowledge_tests/run.py prepare "$T/knowledge"
run python3 knowledge_tests/run.py count "$T/knowledge"
run python3 learning_tests/stubbornness.py dry
run python3 learning_tests/brief_effect.py dry
run python3 learning_tests/battle_learning.py dry
run python3 learning_tests/battle_learning_probs.py dry
run python3 learning_tests/battle_learning_set.py dry learning_tests/battle_set.json
run python3 game/tests/test_esf.py
run python3 game/tests/test_data.py
run python3 research/commands/build_commands.py game/files/lua "$T/commands.json"
run cmp "$T/commands.json" research/commands/commands.json
run sh -c 'cd research/personality && "$LUA" tests/test_personality.lua personality.lua'
run python3 campaign/tests/test_bridge.py
run python3 campaign/tests/test_replay.py
run python3 campaign/tests/test_check_run.py
run python3 campaign/tests/test_order_reach.py
run python3 campaign/tests/test_pathd.py
run python3 campaign/tests/test_build.py
run bash campaign/tests/run_lua.sh
run bash campaign/tests/test_run.sh
run python3 mods/tests/test_epirus.py
run bash tools/tests/test_launch.sh
run bash battles/commander/tests/run_all.sh "$LUA" "$T/commander"
run "$LUA" battles/standalone/tests/test_start.lua battles/standalone/start_template.lua
run "$LUA" battles/standalone/tests/test_frontend.lua battles/standalone/frontend.lua "$T/frontend/"
run python3 battles/standalone/tests/test_armies.py
run python3 battles/tests/test_cultures.py
run python3 battles/tests/test_terrain.py
rm -rf "$T"
[ "$BAD" = 0 ] && echo "all tests passed" || { echo "some tests failed"; exit 1; }
