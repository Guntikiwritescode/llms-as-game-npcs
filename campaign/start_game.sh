#!/bin/bash
# Starts Rome II, with the probe library if it is built.
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
. "$ROOT/tools/config.sh"
APP="$ROME2_DIR/Total War ROME II.app"
DY="$ROOT/research/probe/twprobe.dylib"
INSERT=()
[ -f "$DY" ] && INSERT=(--env DYLD_INSERT_LIBRARIES="$DY")
open "${INSERT[@]}" --env TW_GAME_IO="$GAME_IO" --env SteamAppId=214950 --env SteamGameId=214950 -a "$APP"
