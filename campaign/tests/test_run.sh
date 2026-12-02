#!/bin/bash
# Runs run.sh --dry-run against the stub commands in tools/tests/stubs.
HERE="$(cd "$(dirname "$0")" && pwd)"
CAMPAIGN="$(dirname "$HERE")"
ROOT="$(dirname "$CAMPAIGN")"
STUBS="$ROOT/tools/tests/stubs"
T="$(mktemp -d "${TMPDIR:-/tmp}/tw_run.XXXXXX")"
trap 'rm -rf "$T"' EXIT
PASS=0; FAILN=0
check() { if eval "$2"; then PASS=$((PASS + 1)); else FAILN=$((FAILN + 1)); echo "  FAIL $1   [$2]"; fi; }
mkdir -p "$T/game_io" "$T/stub" "$T/game/data" "$T/prefs"
cat > "$T/prefs/Preferences Data" <<'XML'
<settings>
  <value name="PauseOnSuspend" type="integer">1</value>
  <value name="GameOptionsDialogShouldShow" type="integer">1</value>
</settings>
XML
touch "$T/stub/model_loaded"
GAME_IO="$T/game_io"; export TW_GAME_IO="$GAME_IO"
export STUB_DIR="$T/stub" ROME2_DIR="$T/game" DATA_DIR="$T/game/data" SETTINGS_FILE="$T/prefs/Preferences Data"
export REQUIRE_AC=0 GAME_PROC_NAME=fakegame PACK_OUT="$T/tw_campaign.pack" LUA_OUT="$T/lua" PATH="$STUBS:$PATH" MIN_FREE_GB=0
OUT="$(bash "$CAMPAIGN/run.sh" 3 --dry-run 2>&1)"; RC=$?
check "dry run exits 0" '[ $RC -eq 0 ]'
check "the pack was built" '[ -s "$T/tw_campaign.pack" ]'
check "the mod was built (rulers.json, rulers_on.txt, seat.txt)" '[ -s "$ROOT/mods/epirus/build/rulers.json" ] && [ -s "$ROOT/mods/epirus/build/rulers_on.txt" ] && [ -s "$ROOT/mods/epirus/build/seat.txt" ]'
check "it prints what it would do" 'echo "$OUT" | grep -q "DRY: would copy rulers_on.txt" && echo "$OUT" | grep -q "DRY: start bridge" && echo "$OUT" | grep -q "DRY: start game"'
check "nothing was written into game_io" '[ -z "$(ls -A "$GAME_IO")" ]'
check "no game or bridge was started" '[ ! -f "$STUB_DIR/game_pid" ] && [ ! -d "$GAME_IO/run.lock" ]'
OUT2="$(bash "$CAMPAIGN/run.sh" 2>&1)"; RC2=$?
check "no turns given: usage, exit 1 or 2" '[ $RC2 -ne 0 ] && echo "$OUT2" | grep -q usage'
OUT3="$(cd "$ROOT" && bash campaign/run.sh 3 --mod mods/epirus --no-build --min-free-gb 99999 2>&1)"; RC3=$?
check "launch refused: run.sh fails after a relative --mod path resolves" '[ $RC3 -ne 0 ] && echo "$OUT3" | grep -q "^FAIL free disk"'
sleep 1
check "launch refused: pathd stopped and its pidfile removed" '[ ! -f "$GAME_IO/pathd.pid" ] && ! /usr/bin/pgrep -f "pathd.py serve $GAME_IO" >/dev/null'
[ "$FAILN" -eq 0 ] || echo "$OUT" | tail -25
echo "run tests: $PASS passed, $FAILN failed"
[ "$FAILN" -eq 0 ]
