#!/bin/bash
# launch.sh [--dry-run] [--min-free-gb N] (--build-id ID | --build-id-file FILE) PACK: checks power, disk, model, settings
# and old run files, installs the pack, starts the bridge and the game, then waits for the build id in from_game.log.
# The run stops if the build id differs. --dry-run prints "DRY: ..." instead of acting.
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/config.sh"
DRY=0; BUILD_ID=""; BUILD_ID_FILE=""; PACK=""
USAGE="usage: launch.sh [--dry-run] [--min-free-gb N] (--build-id ID | --build-id-file FILE) PACK"
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1 ;;
    --min-free-gb) MIN_FREE_GB="$2"; shift ;;
    --build-id) BUILD_ID="$2"; shift ;;
    --build-id-file) BUILD_ID_FILE="$2"; shift ;;
    -*) echo "$USAGE"; exit 2 ;;
    *) PACK="$1" ;;
  esac
  shift
done
[ -z "$PACK" ] && { echo "$USAGE"; exit 2; }
[ -z "$BUILD_ID" ] && [ -n "$BUILD_ID_FILE" ] && [ -f "$BUILD_ID_FILE" ] && BUILD_ID="$(head -1 "$BUILD_ID_FILE" | tr -d ' \r')"
FAILS=0
fail() { echo "FAIL $*"; FAILS=$((FAILS + 1)); }
say() { echo "DRY: $*"; }
undo_pack() { [ -f "$PACK_RECORD" ] && rm -f "$(cat "$PACK_RECORD")" "$PACK_RECORD"; }

if [ "${REQUIRE_AC:-1}" = 1 ]; then
  PWR="$(pmset -g batt 2>/dev/null | head -1)"
  case "$PWR" in *"AC Power"*) ;; *) fail "power: not on AC power ($PWR)" ;; esac
fi

AVAIL_KB="$(df -k "$GAME_IO" 2>/dev/null | awk 'NR==2{print $4}')"
if [ -z "$AVAIL_KB" ]; then fail "free disk: df gave no answer for $GAME_IO"
elif [ "$AVAIL_KB" -lt $((MIN_FREE_GB * 1048576)) ]; then fail "free disk: $((AVAIL_KB / 1048576)) GB free, need at least $MIN_FREE_GB GB"; fi

if ! ollama ps 2>/dev/null | grep -qF "$MODEL"; then
  if [ "$DRY" = 1 ]; then say "model $MODEL not loaded: would make one warm call (curl $OLLAMA_URL/api/generate keep_alive -1) and re-check"
  else
    curl -s "$OLLAMA_URL/api/generate" -d "{\"model\":\"$MODEL\",\"prompt\":\"ok\",\"keep_alive\":-1}" >/dev/null 2>&1
    sleep 1
    ollama ps 2>/dev/null | grep -qF "$MODEL" || fail "model: $MODEL is not loaded (still missing after one warm call)"
  fi
fi

if [ ! -f "$SETTINGS_FILE" ]; then fail "settings: file not found: $SETTINGS_FILE"
else
  N_ON="$(grep -cF "$SETTINGS_LINE_ON" "$SETTINGS_FILE")"
  N_OFF="$(grep -cF "$SETTINGS_LINE_OFF" "$SETTINGS_FILE")"
  if [ "$N_ON" != 1 ] || [ "$N_OFF" != 0 ]; then fail "settings: line $SETTINGS_LINE_ON found $N_ON times (need exactly 1 and no 0 line; the 0 line is present $N_OFF times)"; fi
  D_ON="$(grep -cF "$DIALOG_LINE_ON" "$SETTINGS_FILE")"
  D_OFF="$(grep -cF "$DIALOG_LINE_OFF" "$SETTINGS_FILE")"
  if [ "$D_ON" != 1 ] || [ "$D_OFF" != 0 ]; then fail "settings: line $DIALOG_LINE_ON found $D_ON times (need exactly 1 and no 0 line; the 0 line is present $D_OFF times)"; fi
fi

if [ ! -f "$PACK" ]; then fail "pack: built pack file missing: $PACK"
else case "$(basename "$PACK")" in tw_*.pack) ;; *) fail "pack: name must be tw_<name>.pack, got $(basename "$PACK")" ;; esac; fi
[ -z "$BUILD_ID" ] && fail "build id: none given (--build-id ID or --build-id-file FILE)"

[ -e "$GAME_IO/stop.txt" ] && fail "stop file: $GAME_IO/stop.txt exists (stale; remove it or move old run files out first)"
MODE=fresh
if [ -f "$GAME_LOG" ] && [ ! -f "$GAME_IO/bridge_state.json" ]; then fail "old run files: $GAME_LOG exists but bridge_state.json does not; move old run files out first"
elif [ -f "$GAME_LOG" ]; then MODE=resume; fi
if [ ! -f "$GAME_IO/bridge_state.json" ]; then   # fresh mode: no leftovers of an old run (a stale game_state.txt makes main.lua reload)
  OLD=""
  for pat in game_state.txt game_state_a.txt game_state_b.txt applied.txt game_status.txt game_status_a.txt game_status_b.txt bridge_status.txt 'orders_t*.txt' 'orders_t*.partial' hold.txt; do
    for f in "$GAME_IO"/$pat; do [ -e "$f" ] && OLD="$OLD $(basename "$f")"; done
  done
  [ -n "$OLD" ] && fail "old run files present:${OLD}; move them out first"
fi

if pgrep -x "$GAME_PROC_NAME" >/dev/null 2>&1; then
  fail "game: a process named $GAME_PROC_NAME is already running (PID $(pgrep -x "$GAME_PROC_NAME" | head -1))"
fi

if [ -d "$LOCK_DIR" ]; then
  LPID="$(cat "$LOCK_DIR/pid" 2>/dev/null)"
  if alive "$LPID"; then fail "lock: $LOCK_DIR is held by live PID $LPID (a second copy is running)"
  elif [ "$DRY" = 1 ]; then say "stale lock (PID '${LPID:-none}' is dead): would remove $LOCK_DIR"
  else echo "removed stale lock (PID '${LPID:-none}' is dead): $LOCK_DIR"; rm -f "$LOCK_DIR/pid"; rmdir "$LOCK_DIR" || fail "lock: cannot remove stale $LOCK_DIR"; fi
fi

if [ "$FAILS" -gt 0 ]; then echo "$FAILS check(s) failed; nothing started"; exit 1; fi

PACK_MD5="$(md5f "$PACK")"
if [ "$DRY" = 1 ]; then say "install pack: copy $PACK into $DATA_DIR (stop.sh removes it)"
else
  mkdir -p "$DATA_DIR" && cp "$PACK" "$DATA_DIR/" && [ "$(md5f "$DATA_DIR/$(basename "$PACK")")" = "$PACK_MD5" ] \
    || { echo "FAIL pack install: cannot copy $PACK into $DATA_DIR; nothing started"; exit 1; }
  echo "$DATA_DIR/$(basename "$PACK")" > "$PACK_RECORD"
fi

SET_MD5_BEFORE="$(md5f "$SETTINGS_FILE")"
LATEST="$BACKUP_DIR/latest.txt"
if ! { [ -f "$LATEST" ] && [ "$(awk '{print $1}' "$LATEST")" = "$SET_MD5_BEFORE" ] && [ -f "$(sed 's/^[^ ]*  //' "$LATEST")" ]; }; then
  if [ "$DRY" = 1 ]; then say "back up settings (md5 $SET_MD5_BEFORE) into $BACKUP_DIR/ and write $LATEST"
  else
    mkdir -p "$BACKUP_DIR" || { echo "FAIL cannot create $BACKUP_DIR"; undo_pack; exit 1; }
    BK="$BACKUP_DIR/Preferences_Data.$(date +%Y%m%d_%H%M%S).bak"
    cp "$SETTINGS_FILE" "$BK" && [ "$(md5f "$BK")" = "$SET_MD5_BEFORE" ] || { echo "FAIL settings backup did not verify"; undo_pack; exit 1; }
    echo "$SET_MD5_BEFORE  $BK" > "$LATEST"
  fi
fi
if [ "$DRY" = 1 ]; then say "replace once: $SETTINGS_LINE_ON -> $SETTINGS_LINE_OFF in $SETTINGS_FILE"; say "replace once: $DIALOG_LINE_ON -> $DIALOG_LINE_OFF in $SETTINGS_FILE"; SET_MD5_AFTER="(dry run)"
else
  TMPS="$SETTINGS_FILE.launch_tmp"
  sed -e "s|$SETTINGS_LINE_ON|$SETTINGS_LINE_OFF|" -e "s|$DIALOG_LINE_ON|$DIALOG_LINE_OFF|" "$SETTINGS_FILE" > "$TMPS" \
    && [ "$(grep -cF "$SETTINGS_LINE_OFF" "$TMPS")" = 1 ] && [ "$(grep -cF "$SETTINGS_LINE_ON" "$TMPS")" = 0 ] \
    && [ "$(grep -cF "$DIALOG_LINE_OFF" "$TMPS")" = 1 ] && [ "$(grep -cF "$DIALOG_LINE_ON" "$TMPS")" = 0 ] \
    && cat "$TMPS" > "$SETTINGS_FILE" && rm -f "$TMPS" || { rm -f "$TMPS"; echo "FAIL settings edit did not verify; settings left as they were"; undo_pack; exit 1; }
  SET_MD5_AFTER="$(md5f "$SETTINGS_FILE")"
fi

LOG_SIZE_BEFORE=0; [ -f "$GAME_LOG" ] && LOG_SIZE_BEFORE="$(wc -c < "$GAME_LOG" | tr -d ' ')"
if [ "$DRY" = 1 ]; then
  say "after the log grows: first BUILD_ID (or build_id=) line of this run must equal $BUILD_ID, else run stop.sh (waits up to $BUILD_WAIT_SECS s for it)"
  say "start bridge: nohup sh -c 'exec $BRIDGE_CMD' >> $GAME_IO/bridge_stdout.log 2>&1 &; write $BRIDGE_PID_FILE"
  say "take lock: mkdir $LOCK_DIR; write the bridge PID into $LOCK_DIR/pid"
  say "start game: $START_CMD"
  say "find the game PID by exact name: pgrep -x '$GAME_PROC_NAME' (up to $GAME_FIND_SECS s); write $GAME_PID_FILE"
  say "start: nohup caffeinate -dimsu -w <game pid> &; write $CAFF_PID_FILE"
  say "write $RUN_HEADER (time, md5s, settings values set)"
  say "wait up to $START_WAIT_SECS s for $GAME_LOG to grow beyond $LOG_SIZE_BEFORE bytes; else run stop.sh"
  exit 0
fi

( cd "$GAME_IO" || exit 1; nohup sh -c "exec $BRIDGE_CMD" </dev/null >> "$GAME_IO/bridge_stdout.log" 2>&1 & echo $! > "$BRIDGE_PID_FILE" )
echo "$BRIDGE_MATCH" > "$BRIDGE_MATCH_FILE"
BPID="$(cat "$BRIDGE_PID_FILE")"
sleep 1
if ! alive "$BPID"; then echo "FAIL bridge died at once (command: $BRIDGE_CMD); see $GAME_IO/bridge_stdout.log"; rm -f "$BRIDGE_PID_FILE"; "$HERE/stop.sh"; exit 1; fi
if ! mkdir "$LOCK_DIR" 2>/dev/null; then
  echo "FAIL lock: $LOCK_DIR was taken by another copy meanwhile; stopping my bridge PID $BPID"
  kill -TERM "$BPID" 2>/dev/null; rm -f "$BRIDGE_PID_FILE"; exit 1
fi
echo "$BPID" > "$LOCK_DIR/pid"

eval "$START_CMD" >/dev/null 2>&1
GPID=""; i=0
while [ "$i" -lt "$GAME_FIND_SECS" ]; do
  GPID="$(pgrep -x "$GAME_PROC_NAME" 2>/dev/null | head -1)"; [ -n "$GPID" ] && break
  sleep 1; i=$((i + 1))
done
if [ -z "$GPID" ]; then
  echo "FAIL game process $GAME_PROC_NAME did not appear within $GAME_FIND_SECS s"
  echo "START_FAILED $(now) no game process" >> "$RUN_HEADER"
  "$HERE/stop.sh"; exit 1
fi
echo "$GPID" > "$GAME_PID_FILE"
( nohup caffeinate -dimsu -w "$GPID" </dev/null >/dev/null 2>&1 & echo $! > "$CAFF_PID_FILE" )

{
  echo "run_start $(now)"
  echo "model $MODEL"
  echo "bridge_cmd $BRIDGE_CMD"
  echo "bridge_pid $BPID"
  echo "game_proc $GAME_PROC_NAME pid $GPID"
  echo "caffeinate_pid $(cat "$CAFF_PID_FILE") args -dimsu -w $GPID"
  echo "free_gb $((AVAIL_KB / 1048576)) min_free_gb $MIN_FREE_GB"
  echo "settings_md5_before $SET_MD5_BEFORE"
  echo "settings_md5_after $SET_MD5_AFTER"
  echo "settings_set PauseOnSuspend=0 GameOptionsDialogShouldShow=0"
  echo "settings_backup $(cat "$LATEST")"
  echo "mode $MODE"
  echo "pack_md5 $PACK_MD5 file $PACK"
  echo "build_id_expected $BUILD_ID"
} >> "$RUN_HEADER"

i=0
while [ "$i" -lt "$START_WAIT_SECS" ]; do
  SZ=0; [ -f "$GAME_LOG" ] && SZ="$(wc -c < "$GAME_LOG" | tr -d ' ')"
  if [ "$SZ" -gt "$LOG_SIZE_BEFORE" ]; then
    echo "log_grew $(now) log_bytes $SZ" >> "$RUN_HEADER"
    j=0; GOT_ID=""
    while [ "$j" -le "$BUILD_WAIT_SECS" ]; do   # only bytes written by this run count (matters in resume mode)
      # the front end writes "BUILD_ID <id>", battle.lua "LOADED build_id=<id>"
      GOT_ID="$(tail -c +$((LOG_SIZE_BEFORE + 1)) "$GAME_LOG" | grep -m1 -E 'BUILD_ID [0-9A-Za-z_.-]+|build_id=[0-9A-Za-z_.-]+' | sed -E 's/.*(BUILD_ID |build_id=)([0-9A-Za-z_.-]*).*/\2/')"
      [ -n "$GOT_ID" ] && break
      sleep 1; j=$((j + 1))
    done
    if [ "$GOT_ID" = "$BUILD_ID" ]; then echo "STARTED: build_id $GOT_ID matches"; echo "started_ok $(now) build_id $GOT_ID" >> "$RUN_HEADER"; exit 0; fi
    echo "BUILD_MISMATCH: log says '${GOT_ID:-none within $BUILD_WAIT_SECS s}', expected $BUILD_ID"
    echo "BUILD_MISMATCH $(now) log '${GOT_ID:-none}' expected $BUILD_ID" >> "$RUN_HEADER"
    "$HERE/stop.sh"; exit 1
  fi
  sleep 1; i=$((i + 1))
done
echo "START_FAILED: $GAME_LOG did not grow in $START_WAIT_SECS s"
echo "START_FAILED $(now) no game log in $START_WAIT_SECS s" >> "$RUN_HEADER"
"$HERE/stop.sh"
exit 1
