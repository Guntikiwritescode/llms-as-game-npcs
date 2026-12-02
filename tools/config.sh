ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROME2_DIR="${ROME2_DIR:-$HOME/Library/Application Support/Steam/steamapps/common/Total War Rome II}"
SETTINGS_FILE="${SETTINGS_FILE:-$HOME/Library/Application Support/Feral Interactive/Total War ROME II/Preferences Data}"
SETTINGS_LINE_ON='<value name="PauseOnSuspend" type="integer">1</value>'
SETTINGS_LINE_OFF='<value name="PauseOnSuspend" type="integer">0</value>'
# Feral's launcher waits for Play unless this is 0
DIALOG_LINE_ON='<value name="GameOptionsDialogShouldShow" type="integer">1</value>'
DIALOG_LINE_OFF='<value name="GameOptionsDialogShouldShow" type="integer">0</value>'
START_CMD="${START_CMD:-open steam://rungameid/214950}"
DATA_DIR="${DATA_DIR:-$ROME2_DIR/TotalWarRome2Data/data}"
GAME_IO="${TW_GAME_IO:-$ROOT/game_io}"
case "$GAME_IO" in /*) ;; *) GAME_IO="$PWD/$GAME_IO" ;; esac
MODEL="${MODEL:-gemma4:e4b-it-q4_K_M}"
MODEL_ID="${MODEL_ID:-dc35e8d9c606}"   # digest of MODEL
OLLAMA_URL="${OLLAMA_URL:-http://localhost:11434}"
GAME_PROC_NAME="${GAME_PROC_NAME:-Total War ROME II}"   # exact process name (has spaces)
BRIDGE_SCRIPT="${BRIDGE_SCRIPT:-$ROOT/campaign/bridge.py}"
BRIDGE_CMD="${BRIDGE_CMD:-python3 $(printf %q "$BRIDGE_SCRIPT") run $OLLAMA_URL $(printf %q "$GAME_IO/from_game.log") $(printf %q "$GAME_IO/orders.txt") $(printf %q "$GAME_IO") $MODEL $MODEL_ID}"
BRIDGE_MATCH="${BRIDGE_MATCH:-bridge.py}"
MIN_FREE_GB="${MIN_FREE_GB:-10}"
START_WAIT_SECS="${START_WAIT_SECS:-120}"
GAME_FIND_SECS="${GAME_FIND_SECS:-60}"
STOP_WAIT_SECS="${STOP_WAIT_SECS:-20}"
BUILD_WAIT_SECS="${BUILD_WAIT_SECS:-30}"
LOCK_DIR="$GAME_IO/run.lock"
BRIDGE_PID_FILE="$GAME_IO/bridge.pid"
BRIDGE_MATCH_FILE="$GAME_IO/bridge_match.txt"   # BRIDGE_MATCH of the running bridge, for stop.sh
GAME_PID_FILE="$GAME_IO/game.pid"
CAFF_PID_FILE="$GAME_IO/caffeinate.pid"
# campaign helpers started by campaign/run.sh; battle runs have none of these
PATHD_PID_FILE="$GAME_IO/pathd.pid"
FE_START_PID_FILE="$GAME_IO/fe_start.pid"
FREEZE_PID_FILE="$GAME_IO/freeze_watch.pid"
AUTOSTOP_PID_FILE="$GAME_IO/autostop.pid"
PACK_RECORD="$GAME_IO/installed_pack.txt"
RUN_HEADER="$GAME_IO/run_header.txt"
BACKUP_DIR="$GAME_IO/prefs_backup"
GAME_LOG="$GAME_IO/from_game.log"

now() { date '+%Y-%m-%d %H:%M:%S'; }
md5f() { if command -v md5 >/dev/null 2>&1; then md5 -q "$1"; else md5sum "$1" | cut -d' ' -f1; fi; }
alive() { [ -n "$1" ] && kill -0 "$1" 2>/dev/null; }
