#!/bin/bash
TOOLS="$(cd "$(dirname "$0")/.." && pwd)"
STUBS="$TOOLS/tests/stubs"
ROOT="$(mktemp -d)"
PASS=0; FAILN=0
check() { if eval "$2"; then PASS=$((PASS + 1)); else FAILN=$((FAILN + 1)); echo "  FAIL $1   [$2]"; echo "$OUT" | sed 's/^/      | /'; fi; }
SETTINGS_TEXT='<?xml version="1.0"?>
<settings>
  <value name="Fullscreen" type="integer">1</value>
  <value name="PauseOnSuspend" type="integer">1</value>
  <value name="GameOptionsDialogShouldShow" type="integer">1</value>
</settings>'

newenv() {   # $1 = case name; creates a fresh tree and exports the config
  T="$ROOT/$1"; mkdir -p "$T/game_io" "$T/stub" "$T/game/data" "$T/prefs"
  GAME_IO="$T/game_io"; export TW_GAME_IO="$GAME_IO"
  export STUB_DIR="$T/stub" ROME2_DIR="$T/game" DATA_DIR="$T/game/data" SETTINGS_FILE="$T/prefs/Preferences Data"
  export REQUIRE_AC=0 GAME_PROC_NAME=fakegame BRIDGE_CMD="sleep 300" BRIDGE_MATCH="sleep 300"
  export START_WAIT_SECS=4 GAME_FIND_SECS=4 STOP_WAIT_SECS=3 BUILD_WAIT_SECS=3
  unset STUB_DF_KB STUB_WARM_FAILS STUB_NO_LOG STUB_NO_GAME MIN_FREE_GB STUB_NO_BUILD STUB_BUILD_ID
  mkdir -p "$T/built"; PACK="$T/built/tw_test.pack"; echo "pack bytes" > "$PACK"; BID=bid123
  export PATH="$STUBS:$ORIG_PATH"
  printf '%s\n' "$SETTINGS_TEXT" > "$SETTINGS_FILE"
  touch "$STUB_DIR/model_loaded"
  SET_MD5="$(md5sum "$SETTINGS_FILE" | cut -d' ' -f1)"
}
ORIG_PATH="$PATH"
runl() { OUT="$("$TOOLS/launch.sh" "$@" --build-id "$BID" "$PACK" 2>&1)"; RC=$?; }
cleanup() { "$TOOLS/stop.sh" >/dev/null 2>&1; }
pidalive() { [ -f "$1" ] && kill -0 "$(cat "$1")" 2>/dev/null; }
nothing_started() { [ ! -f "$GAME_IO/bridge.pid" ] && [ ! -d "$GAME_IO/run.lock" ] && [ ! -f "$STUB_DIR/game_pid" ] && [ "$(md5sum "$SETTINGS_FILE" | cut -d' ' -f1)" = "$SET_MD5" ]; }

newenv dry; runl --dry-run
check "dry run exits 0" '[ $RC -eq 0 ]'
check "dry run prints the actions" 'echo "$OUT" | grep -q "DRY: start bridge" && echo "$OUT" | grep -q "DRY: replace once" && echo "$OUT" | grep -q "DRY: start: nohup caffeinate -dimsu"'
check "dry run changed nothing" 'nothing_started && [ ! -d "$GAME_IO/prefs_backup" ]'
check "dry run prints pack copy and build id check" 'echo "$OUT" | grep -q "DRY: install pack: copy $PACK" && echo "$OUT" | grep -q "DRY: after the log grows: first BUILD_ID"'

newenv real; runl
check "real run exits 0" '[ $RC -eq 0 ]'
check "says STARTED" 'echo "$OUT" | grep -q "^STARTED"'
check "PauseOnSuspend is now 0" 'grep -qF "<value name=\"PauseOnSuspend\" type=\"integer\">0</value>" "$SETTINGS_FILE" && ! grep -qF "integer\">1</value>" <(grep PauseOnSuspend "$SETTINGS_FILE")'
check "GameOptionsDialogShouldShow set to 0 once" '[ "$(grep -cF "<value name=\"GameOptionsDialogShouldShow\" type=\"integer\">0</value>" "$SETTINGS_FILE")" = 1 ] && ! grep -qF "GameOptionsDialogShouldShow\" type=\"integer\">1<" "$SETTINGS_FILE"'
check "only those two lines differ from the original" '[ "$(diff <(printf "%s\n" "$SETTINGS_TEXT") "$SETTINGS_FILE" | grep -c "^>")" = 2 ]'
check "other settings lines unchanged" 'grep -qF "<value name=\"Fullscreen\" type=\"integer\">1</value>" "$SETTINGS_FILE"'
check "backup exists with the original md5" 'bk=$(sed "s/^[^ ]*  //" "$GAME_IO/prefs_backup/latest.txt"); [ "$(md5sum "$bk" | cut -d" " -f1)" = "$SET_MD5" ] && [ "$(cut -d" " -f1 "$GAME_IO/prefs_backup/latest.txt")" = "$SET_MD5" ]'
check "bridge.pid alive" 'pidalive "$GAME_IO/bridge.pid"'
check "bridge_match.txt records BRIDGE_MATCH" '[ "$(cat "$GAME_IO/bridge_match.txt")" = "sleep 300" ]'
check "lock holds the bridge PID" '[ "$(cat "$GAME_IO/run.lock/pid")" = "$(cat "$GAME_IO/bridge.pid")" ]'
check "game.pid is the game" '[ "$(cat "$GAME_IO/game.pid")" = "$(cat "$STUB_DIR/game_pid")" ]'
check "caffeinate got -dimsu -w <game pid>" '[ "$(cat "$STUB_DIR/caff_args")" = "-dimsu -w $(cat "$GAME_IO/game.pid")" ]'
check "pack copied into DATA_DIR" 'cmp -s "$PACK" "$DATA_DIR/tw_test.pack"'
check "build id matched and is in run_header" 'echo "$OUT" | grep -q "STARTED: build_id bid123 matches" && grep -q "^build_id_expected bid123" "$GAME_IO/run_header.txt" && grep -q "^mode fresh" "$GAME_IO/run_header.txt"'
check "game start command used" 'grep -q "steam://rungameid/214950" "$STUB_DIR/open.log"'
check "run_header has md5s and settings values" 'grep -q "^pack_md5 $(md5sum "$PACK" | cut -d" " -f1) " "$GAME_IO/run_header.txt" && grep -q "^settings_md5_before $SET_MD5" "$GAME_IO/run_header.txt" && grep -q "^settings_set PauseOnSuspend=0 GameOptionsDialogShouldShow=0" "$GAME_IO/run_header.txt" && grep -q "^run_start " "$GAME_IO/run_header.txt"'
BP="$(cat "$GAME_IO/bridge.pid")"; GP="$(cat "$GAME_IO/game.pid")"; CP="$(cat "$GAME_IO/caffeinate.pid")"
OUT="$(env -u BRIDGE_MATCH "$TOOLS/stop.sh" 2>&1)"; RC=$?
check "stop.sh exits 0" '[ $RC -eq 0 ]'
check "bridge, game, caffeinate are dead" '! kill -0 $BP 2>/dev/null && ! kill -0 $GP 2>/dev/null && ! kill -0 $CP 2>/dev/null'
check "settings restored to the original md5" '[ "$(md5sum "$SETTINGS_FILE" | cut -d" " -f1)" = "$SET_MD5" ]'
check "stop.sh used the recorded match even with BRIDGE_MATCH unset" '[ ! -f "$GAME_IO/bridge_match.txt" ]'
check "lock and pid files removed" '[ ! -d "$GAME_IO/run.lock" ] && [ ! -f "$GAME_IO/bridge.pid" ] && [ ! -f "$GAME_IO/game.pid" ]'
check "stop line written to run_header.txt" 'tail -1 "$GAME_IO/run_header.txt" | grep -q "^stop .*settings_restored_md5=$SET_MD5"'
check "no campaign helper pidfiles: stop line names none" '! tail -1 "$GAME_IO/run_header.txt" | grep -qE "pathd|fe_start|freeze_watch|autostop" && [ ! -e "$GAME_IO/pathd_stop.txt" ] && [ ! -e "$GAME_IO/freeze_watch_stop.txt" ]'

newenv low_disk; export STUB_DF_KB=$((5 * 1048576)); runl
check "default MIN_FREE_GB is 10" '[ "$(unset MIN_FREE_GB; . "$TOOLS/config.sh"; echo "$MIN_FREE_GB")" = 10 ]'
check "refuses (exit 1)" '[ $RC -eq 1 ]'
check "one clear line" 'echo "$OUT" | grep -q "^FAIL free disk: 5 GB free, need at least 10 GB"'
check "nothing started or changed" 'nothing_started'
export STUB_DF_KB=$((30 * 1048576)); runl --min-free-gb 40
check "--min-free-gb 40 refuses with 30 GB" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "need at least 40 GB"'
check "default 10 accepts 30 GB (dry)" 'runl --dry-run >/dev/null; [ $RC -eq 0 ]'

newenv warm_fail; rm -f "$STUB_DIR/model_loaded"; export STUB_WARM_FAILS=1; runl
check "refuses when the warm call does not help" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL model: .*still missing after one warm call"'
check "exactly one warm call was made" '[ "$(grep -c api/generate "$STUB_DIR/curl.log")" = 1 ]'
check "nothing started" 'nothing_started'
unset STUB_WARM_FAILS; rm -f "$STUB_DIR/curl.log"; runl --dry-run
check "dry run: would warm, does not call curl" '[ $RC -eq 0 ] && echo "$OUT" | grep -q "would make one warm call" && [ ! -f "$STUB_DIR/curl.log" ]'
runl
check "warm call that works lets the run start" '[ $RC -eq 0 ] && echo "$OUT" | grep -q "^STARTED"'
cleanup

newenv second_copy; runl
check "first copy starts" '[ $RC -eq 0 ]'
BP="$(cat "$GAME_IO/bridge.pid")"; GP="$(cat "$GAME_IO/game.pid")"; SET_AFTER="$(md5sum "$SETTINGS_FILE" | cut -d' ' -f1)"
runl
check "second copy refuses" '[ $RC -eq 1 ]'
check "names the live lock PID" 'echo "$OUT" | grep -q "^FAIL lock: .* held by live PID $BP"'
check "also names the running game" 'echo "$OUT" | grep -q "^FAIL game: a process named fakegame is already running (PID $GP)"'
check "first copy untouched" 'kill -0 $BP && kill -0 $GP && [ "$(md5sum "$SETTINGS_FILE" | cut -d" " -f1)" = "$SET_AFTER" ]'
cleanup

newenv stale_lock; mkdir "$GAME_IO/run.lock"; echo 999999 > "$GAME_IO/run.lock/pid"
runl
check "starts" '[ $RC -eq 0 ]'
check "says the stale lock was removed" 'echo "$OUT" | grep -q "^removed stale lock (PID .999999. is dead)"'
check "new lock holds the new bridge PID" '[ "$(cat "$GAME_IO/run.lock/pid")" = "$(cat "$GAME_IO/bridge.pid")" ]'
cleanup

newenv no_pause_line; grep -v PauseOnSuspend "$SETTINGS_FILE" > "$T/x" && cat "$T/x" > "$SETTINGS_FILE"; SET_MD5="$(md5sum "$SETTINGS_FILE" | cut -d' ' -f1)"
runl
check "refuses" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL settings: line .* found 0 times"'
check "nothing started or changed" 'nothing_started'

newenv no_dialog_line; grep -v GameOptionsDialogShouldShow "$SETTINGS_FILE" > "$T/x" && cat "$T/x" > "$SETTINGS_FILE"; SET_MD5="$(md5sum "$SETTINGS_FILE" | cut -d' ' -f1)"
runl
check "refuses when the dialog line is missing" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL settings: line .*GameOptionsDialogShouldShow.* found 0 times" && nothing_started'
newenv two_dialog_lines; python3 -c 'import sys; p = sys.argv[1]; s = open(p).read(); open(p, "w").write(s.replace("</settings>", "  <value name=\"GameOptionsDialogShouldShow\" type=\"integer\">1</value>\n</settings>"))' "$SETTINGS_FILE"; SET_MD5="$(md5sum "$SETTINGS_FILE" | cut -d' ' -f1)"
runl
check "refuses when the dialog line is there twice" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL settings: line .*GameOptionsDialogShouldShow.* found 2 times" && nothing_started'
newenv pause_on_and_off; printf '%s\n' '<settings>' '<value name="PauseOnSuspend" type="integer">1</value>' '<value name="PauseOnSuspend" type="integer">0</value>' '<value name="GameOptionsDialogShouldShow" type="integer">1</value>' '</settings>' > "$SETTINGS_FILE"; SET_MD5="$(md5sum "$SETTINGS_FILE" | cut -d' ' -f1)"
runl
check "refuses when a 0 line is already there, and no pack is left installed" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "the 0 line is present 1 times" && nothing_started && [ ! -e "$DATA_DIR/tw_test.pack" ]'
newenv dry_dialog; runl --dry-run
check "dry run prints the dialog replacement" '[ $RC -eq 0 ] && echo "$OUT" | grep -q "DRY: replace once: .*GameOptionsDialogShouldShow" && nothing_started'

newenv no_log; export STUB_NO_LOG=1; runl
check "exits non-zero" '[ $RC -ne 0 ]'
check "START_FAILED line in run_header" 'grep -q "^START_FAILED" "$GAME_IO/run_header.txt"'
GP="$(cat "$STUB_DIR/game_pid")"
check "everything stopped, settings restored, lock gone" '! kill -0 $GP 2>/dev/null && [ ! -f "$GAME_IO/bridge.pid" ] && [ ! -d "$GAME_IO/run.lock" ] && [ "$(md5sum "$SETTINGS_FILE" | cut -d" " -f1)" = "$SET_MD5" ]'

newenv pack_checks
check "default GAME_PROC_NAME is Total War ROME II" '[ "$(unset GAME_PROC_NAME; . "$TOOLS/config.sh"; echo "$GAME_PROC_NAME")" = "Total War ROME II" ]'
export GAME_PROC_NAME=fakegame; rm -f "$PACK"; runl
check "built pack missing" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL pack: built pack file missing"'
echo x > "$T/built/brain.pack"; PACK="$T/built/brain.pack"; runl
check "pack must be named tw_<name>.pack" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL pack: name must be tw_<name>.pack"'
PACK="$T/built/tw_test.pack"; echo pack > "$PACK"
OUT="$("$TOOLS/launch.sh" "$PACK" 2>&1)"; RC=$?
check "no build id given: refuses" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL build id: none given"'
echo "bid123" > "$T/build_id.txt"; OUT="$("$TOOLS/launch.sh" --dry-run --build-id-file "$T/build_id.txt" "$PACK" 2>&1)"; RC=$?
check "--build-id-file is accepted" '[ $RC -eq 0 ] && echo "$OUT" | grep -q "must equal bid123"'

newenv stop_file; touch "$GAME_IO/stop.txt"; runl
check "stale stop.txt refused" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL stop file: .*stop.txt exists" && nothing_started'
rm -f "$GAME_IO/stop.txt"; echo "old line build_id=old999" > "$GAME_IO/from_game.log"; runl
check "from_game.log without bridge_state.json refused" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL old run files: .* move old run files out first" && nothing_started'
echo "{}" > "$GAME_IO/bridge_state.json"; runl
check "both exist: starts in resume mode" '[ $RC -eq 0 ] && grep -q "^mode resume" "$GAME_IO/run_header.txt"'
check "build id ignores old log lines" 'echo "$OUT" | grep -q "STARTED: build_id bid123 matches"'
cleanup

for nm in game_state.txt applied.txt game_status.txt game_status_a.txt game_status_b.txt bridge_status.txt orders_t3.txt orders_t12.partial hold.txt; do
  newenv "old_$nm"; touch "$GAME_IO/$nm"; runl
  check "fresh mode refuses $nm" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL old run files present: $nm; move them out first" && nothing_started'
done
newenv old_files_fresh; touch "$GAME_IO/game_state.txt" "$GAME_IO/orders_t1.txt" "$GAME_IO/orders_t2.partial" "$GAME_IO/hold.txt"; runl
check "fresh mode lists every old file in one line" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^FAIL old run files present: game_state.txt orders_t1.txt orders_t2.partial hold.txt; move them out first"'
newenv old_files_resume; touch "$GAME_IO/game_state.txt" "$GAME_IO/applied.txt" "$GAME_IO/orders_t1.txt" "$GAME_IO/hold.txt"; echo "old" > "$GAME_IO/from_game.log"; echo "{}" > "$GAME_IO/bridge_state.json"; runl
check "resume mode allows them" '[ $RC -eq 0 ] && grep -q "^mode resume" "$GAME_IO/run_header.txt" && ! echo "$OUT" | grep -q "old run files present"'
cleanup

newenv build_mismatch; export STUB_BUILD_ID=wrong77; runl
check "BUILD_MISMATCH: exit 1, header line" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^BUILD_MISMATCH: log says .wrong77., expected bid123" && grep -q "^BUILD_MISMATCH" "$GAME_IO/run_header.txt"'
GP="$(cat "$STUB_DIR/game_pid")"
check "stop.sh cleans up after mismatch" '! kill -0 $GP 2>/dev/null && [ ! -d "$GAME_IO/run.lock" ] && [ "$(md5sum "$SETTINGS_FILE" | cut -d" " -f1)" = "$SET_MD5" ]'
newenv no_build_id; export STUB_NO_BUILD=1; runl
check "no build_id line is a mismatch" '[ $RC -eq 1 ] && echo "$OUT" | grep -q "^BUILD_MISMATCH: log says .none within 3 s."'

newenv pack_copy; runl
check "starts, pack copied into DATA_DIR" '[ $RC -eq 0 ] && cmp -s "$PACK" "$DATA_DIR/tw_test.pack"'
OUT="$("$TOOLS/stop.sh" 2>&1)"; RC=$?
check "stop.sh removes the copied pack" '[ $RC -eq 0 ] && [ ! -e "$DATA_DIR/tw_test.pack" ] && [ ! -e "$GAME_IO/installed_pack.txt" ]'

newenv helpers; runl
check "helpers: run starts" '[ $RC -eq 0 ]'
loop() { nohup bash -c 'while sleep 1; do :; done' >/dev/null 2>&1 & echo $! > "$GAME_IO/$1.pid"; disown; }
loop fe_start; loop freeze_watch; loop autostop
printf 'import time\ntime.sleep(300)\n' > "$T/pathd.py"
nohup python3 "$T/pathd.py" serve >/dev/null 2>&1 & echo $! > "$GAME_IO/pathd.pid"; disown
HP="$(cat "$GAME_IO"/fe_start.pid "$GAME_IO"/freeze_watch.pid "$GAME_IO"/autostop.pid "$GAME_IO"/pathd.pid)"
OUT="$("$TOOLS/stop.sh" 2>&1)"; RC=$?
check "helpers: stop.sh exits 0" '[ $RC -eq 0 ]'
check "helpers: pathd, fe_start, freeze_watch, autostop are dead" '( for p in $HP; do ! kill -0 $p 2>/dev/null || exit 1; done )'
check "helpers: their pidfiles are removed" '[ ! -f "$GAME_IO/pathd.pid" ] && [ ! -f "$GAME_IO/fe_start.pid" ] && [ ! -f "$GAME_IO/freeze_watch.pid" ] && [ ! -f "$GAME_IO/autostop.pid" ]'
check "helpers: pathd and freeze_watch got their stop files" '[ -e "$GAME_IO/pathd_stop.txt" ] && [ -e "$GAME_IO/freeze_watch_stop.txt" ]'
check "helpers: stop line names all four" 'tail -1 "$GAME_IO/run_header.txt" | grep -q "autostop=.*fe_start=.*freeze_watch=.*pathd="'

newenv stale_pid; runl
sleep 300 & OTHER=$!; disown; echo $OTHER > "$GAME_IO/pathd.pid"
OUT="$("$TOOLS/stop.sh" 2>&1)"
check "stale pathd.pid naming another process: not killed" 'kill -0 $OTHER 2>/dev/null && echo "$OUT" | grep -q "pathd: PID $OTHER is not running .pathd.py.: not killed"'
kill $OTHER 2>/dev/null

newenv resume_autostop; runl
check "resume autostop: run starts" '[ $RC -eq 0 ]'
echo "AUTOPLAY stopped: turn 4 is past the last turn 3" > "$GAME_IO/from_game.log"
LOG_START=$(( $(wc -c < "$GAME_IO/from_game.log") + 1 )) bash "$TOOLS/../campaign/autostop.sh" > "$T/autostop.log" 2>&1 & AP=$!
sleep 5
check "resume autostop: an old AUTOPLAY line does not stop the new run" 'kill -0 $AP 2>/dev/null && [ -f "$GAME_IO/bridge.pid" ]'
kill $AP 2>/dev/null; wait $AP 2>/dev/null
cleanup

newenv autostop_self; runl
check "autostop: run starts" '[ $RC -eq 0 ]'
echo "AUTOPLAY stopped: turns done" > "$GAME_IO/from_game.log"
bash "$TOOLS/../campaign/autostop.sh" > "$T/autostop.log" 2>&1 & AP=$!
echo $AP > "$GAME_IO/autostop.pid"
i=0; while kill -0 $AP 2>/dev/null && [ $i -lt 30 ]; do sleep 1; i=$((i + 1)); done
kill $AP 2>/dev/null
wait $AP; ARC=$?
check "autostop: exits 0 after running stop.sh itself" '[ $ARC -eq 0 ] && grep -q "AUTOPLAY stopped seen" "$T/autostop.log" && grep -q "^stopped$" "$T/autostop.log"'
check "autostop: its own pidfile is gone and the run is stopped" '[ ! -f "$GAME_IO/autostop.pid" ] && [ ! -f "$GAME_IO/bridge.pid" ] && [ ! -d "$GAME_IO/run.lock" ]'

# kill leftover stub processes
for d in "$ROOT"/*/; do for f in "$d"stub/game_pid "$d"game_io/*.pid; do [ -f "$f" ] && kill "$(cat "$f")" 2>/dev/null; done; done
rm -rf "$ROOT"
echo "launch tests: $PASS passed, $FAILN failed"
[ "$FAILN" -eq 0 ]
