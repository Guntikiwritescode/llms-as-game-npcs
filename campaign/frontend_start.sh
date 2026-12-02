#!/bin/bash
# Starts a new Grand Campaign as Parthia.
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$(dirname "$HERE")/tools/config.sh"
cd "$GAME_IO" || exit 1
step=0
for c in "click button_campaign" "click button_new_campaign_main_rome" "click faction_group_button_group rom_faction_group_eastern" "click faction_button_group rom_parthia" "click sp_grand_campaign button_start_campaign"; do
  step=$((step + 1))
  if [ "$step" -eq 1 ]; then limit=900; else limit=360; fi
  ok0=$(grep -cE "^FC .* CLICK ${c} found=true" from_game.log)
  bad0=$(grep -cE "^FC .* CLICK ${c} found=false" from_game.log)
  echo "$c" > fe_cmd.txt
  waited=0; landed=0
  while [ "$waited" -lt "$limit" ]; do
    sleep 3; waited=$((waited + 3))
    ok=$(grep -cE "^FC .* CLICK ${c} found=true" from_game.log)
    if [ "$ok" -gt "$ok0" ]; then landed=1; break; fi
    bad=$(grep -cE "^FC .* CLICK ${c} found=false" from_game.log)
    if [ "$bad" -gt "$bad0" ]; then
      bad0=$bad
      echo "" > fe_cmd.txt; sleep 3; waited=$((waited + 3)); echo "$c" > fe_cmd.txt
    fi
  done
  if [ "$landed" -ne 1 ]; then
    echo "front end step $step '$c' did not land in $limit s: stopping the run"
    [ "$(cat "$GAME_IO/fe_start.pid" 2>/dev/null)" = "$$" ] && rm -f "$GAME_IO/fe_start.pid"
    bash "$(dirname "$HERE")/tools/stop.sh"
    exit 1
  fi
  sleep 4
done
