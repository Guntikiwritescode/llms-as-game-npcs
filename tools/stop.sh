#!/bin/bash
# Stops the bridge, game, caffeinate and any campaign helpers, restores the settings, removes the pack.
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/config.sh"
SUMMARY="stop $(now)"
RC=0

stop_pid() {   # name pidfile expected-name-or-empty [text the command line must hold]
  local name="$1" pf="$2" want="$3" cmd="$4" pid how comm i
  if [ ! -f "$pf" ]; then SUMMARY="$SUMMARY $name=no_pidfile"; return; fi
  pid="$(cat "$pf")"
  if ! alive "$pid"; then SUMMARY="$SUMMARY $name=$pid:already_gone"; rm -f "$pf"; return; fi
  if [ -n "$want" ]; then
    comm="$(ps -p "$pid" -o comm= 2>/dev/null | sed 's|.*/||')"
    case "$comm" in *"$want"*) ;; *) echo "$name: PID $pid is now '$comm', not '$want': not killed"; SUMMARY="$SUMMARY $name=$pid:name_mismatch"; RC=1; rm -f "$pf"; return ;; esac
  fi
  if [ -n "$cmd" ] && ! ps -p "$pid" -o command= 2>/dev/null | grep -qF -- "$cmd"; then
    echo "$name: PID $pid is not running '$cmd': not killed"; SUMMARY="$SUMMARY $name=$pid:name_mismatch"; RC=1; rm -f "$pf"; return
  fi
  kill -TERM "$pid" 2>/dev/null; how=TERM; i=0
  while alive "$pid" && [ "$i" -lt "$STOP_WAIT_SECS" ]; do sleep 1; i=$((i + 1)); done
  if alive "$pid"; then kill -KILL "$pid" 2>/dev/null; how=KILL; sleep 1; fi
  if alive "$pid"; then echo "$name: PID $pid still alive after KILL"; SUMMARY="$SUMMARY $name=$pid:still_alive"; RC=1; return; fi
  SUMMARY="$SUMMARY $name=$pid:$how"; rm -f "$pf"
}

[ -f "$PATHD_PID_FILE" ] && touch "$GAME_IO/pathd_stop.txt"
[ -f "$FREEZE_PID_FILE" ] && touch "$GAME_IO/freeze_watch_stop.txt"
[ -f "$AUTOSTOP_PID_FILE" ] && stop_pid autostop "$AUTOSTOP_PID_FILE" bash
[ -f "$FE_START_PID_FILE" ] && stop_pid fe_start "$FE_START_PID_FILE" bash
stop_pid game "$GAME_PID_FILE" "$GAME_PROC_NAME"
stop_pid caffeinate "$CAFF_PID_FILE" caffeinate
[ -f "$BRIDGE_MATCH_FILE" ] && BRIDGE_MATCH="$(cat "$BRIDGE_MATCH_FILE")"
stop_pid bridge "$BRIDGE_PID_FILE" "" "$BRIDGE_MATCH"
[ -f "$BRIDGE_PID_FILE" ] || rm -f "$BRIDGE_MATCH_FILE"
[ -f "$FREEZE_PID_FILE" ] && stop_pid freeze_watch "$FREEZE_PID_FILE" bash
[ -f "$PATHD_PID_FILE" ] && stop_pid pathd "$PATHD_PID_FILE" "" pathd.py

LATEST="$BACKUP_DIR/latest.txt"
if [ ! -f "$LATEST" ]; then echo "settings: no backup record $LATEST; not restored"; SUMMARY="$SUMMARY settings=no_backup"; RC=1
else
  WANT="$(awk '{print $1}' "$LATEST")"; BK="$(sed 's/^[^ ]*  //' "$LATEST")"
  if [ ! -f "$BK" ] || [ "$(md5f "$BK")" != "$WANT" ]; then echo "settings: backup $BK missing or changed; not restored"; SUMMARY="$SUMMARY settings=bad_backup"; RC=1
  else
    cat "$BK" > "$SETTINGS_FILE"
    GOT="$(md5f "$SETTINGS_FILE")"
    if [ "$GOT" = "$WANT" ]; then SUMMARY="$SUMMARY settings_restored_md5=$GOT"
    else echo "settings restore md5 $GOT differs from $WANT"; SUMMARY="$SUMMARY settings=restore_failed"; RC=1; fi
  fi
fi

if [ -f "$PACK_RECORD" ]; then
  INSTALLED="$(cat "$PACK_RECORD")"
  rm -f "$INSTALLED" "$PACK_RECORD" && SUMMARY="$SUMMARY pack_removed"
fi

if [ -d "$LOCK_DIR" ]; then rm -f "$LOCK_DIR/pid"; rmdir "$LOCK_DIR" || { echo "lock: could not remove $LOCK_DIR"; RC=1; }; fi
echo "$SUMMARY" >> "$RUN_HEADER"
[ "$RC" -eq 0 ] && echo stopped || echo "stopped, with problems"
exit $RC
