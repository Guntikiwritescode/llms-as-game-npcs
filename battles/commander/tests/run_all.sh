#!/bin/bash
# Offline tests of the commander. Usage: run_all.sh [LUA] [OUT_DIR]
# LUA defaults to lua5.1, else luajit, else lua; OUT_DIR to a temp folder.
set -u
LUA=${1:-}
if [ -z "$LUA" ]; then
  for c in lua5.1 luajit lua; do command -v "$c" >/dev/null 2>&1 && { LUA="$c"; break; }; done
fi
command -v "$LUA" >/dev/null 2>&1 || { echo "no Lua found: install with brew install luajit"; exit 1; }
TIMEOUT=""
if command -v timeout >/dev/null 2>&1; then TIMEOUT="timeout 900"
elif command -v gtimeout >/dev/null 2>&1; then TIMEOUT="gtimeout 900"; fi
if [ -n "${2:-}" ]; then OUT="$2"; else OUT="$(mktemp -d)"; trap 'rm -rf "$OUT"' EXIT; fi
H=$(cd "$(dirname "$0")" && pwd)
C=$(dirname "$H")
ROOT=$(cd "$C/../.." && pwd)
REC=$H/records
BAD=0
mkdir -p "$OUT"
fail() { BAD=1; echo "FAILED: $1"; }

d="$OUT/battle"; mkdir -p "$d"
r=$("$LUA" "$H/test_battle.lua" "$C/battle.lua" "$d/" 2>&1)
echo "$r" | tail -1 | grep -q ' scenarios pass$' || { fail "battle scenarios"; echo "$r" | tail -15; }
r=$("$LUA" "$H/test_timers.lua" "$ROOT/game/files/lua/data.pack/script/_lib/lib_timer_manager.lua" "$C/battle.lua" 2>&1)
echo "$r" | tail -1 | grep -q ' 0 fail' || { fail "timers"; echo "$r" | tail -15; }
r=$(python3 "$H/test_static.py" "$C/battle.lua")
echo "$r" | tail -1 | grep -q 'all pass' || { fail "static"; echo "$r"; }
r=$(python3 "$H/test_hq.py" 2>&1)
echo "$r" | tail -1 | grep -q 'all pass' || { fail "headquarters tests"; echo "$r" | grep '^FAIL' | head -15; }

for run in pydna1 pydna2 pydna3 pydna4 pydna5 pydna6; do
  r=$(python3 "$H/replay.py" "$REC/${run}_battle_pos.txt" "$REC/battle_expect.txt" 2>&1 | tail -1)
  s=$(echo "$r" | python3 -c 'import sys,json; d=json.loads(sys.stdin.read()); print("snapshots %d, wing errors %d, orders %d, bad orders %d" % (d["snapshots"], d["wing_errors"], d["orders"], len(d["bad_orders"])))' 2>&1)
  echo "replay $run: $s"
  echo "$s" | grep -q 'wing errors 0, orders [1-9][0-9]*, bad orders 0' || fail "replay $run"
done

for fault in none hq_dies model_silent model_garbage killgen break torn pa_inert pa_create recorded_plans; do
  main=$($TIMEOUT python3 "$H/loop.py" --lua="$LUA" --fault="$fault" --seed=11 --secs=700 --out="$OUT/loop_$fault" 2>&1 | tail -1)
  s=$(echo "$main" | python3 -c '
import sys,json
d=json.loads(sys.stdin.read()); f=d["final"]; g=d["game_log"]; e=d["events"]
print("started %s broken %s; alive %s v %s; game errors %s; REJECT %d FALLBACK %d BREAK %d; plans %s; relief %d gap %d hammer %d decisions %d wing errors %d; form %d unform %d; PA_DIRECT %d PA_FAILED %d PA_OFF %d PLAN_FIXED %d STILL_ASK %d" % (
  f["started"], f["broken"], f["alive1"], f["alive2"], f["errors"], g["REJECT"], g["FALLBACK"], g["BREAK"], "/".join(str(v) for v in d["plan_src"].values()),
  e.get("RELIEF", 0), e.get("GAP", 0), e.get("HAMMER", 0), e.get("DECISION", 0), e.get("WING_ERROR", 0), e.get("DRILL_FORM", 0), e.get("DRILL_UNFORM", 0),
  g.get("PA_DIRECT", 0), e.get("PA_FAILED", 0), e.get("PA_OFF", 0), e.get("PLAN_FIXED", 0), e.get("STILL_ASK", 0)))' 2>&1)
  echo "loop $fault: $s"
  echo "$s" | grep -q 'started 1 broken [01];.*game errors 0;' || fail "loop $fault"
  p=$(echo "$main" | python3 -c '
import sys,json
f=json.loads(sys.stdin.read())["prompt_facts"]
bad=[]
if f["decision_prompts_with_bodyguard_words"] != f["decision_prompts"]: bad.append("a decision prompt lacks the bodyguard words")
print("; ".join(bad))' 2>&1)
  [ -z "$p" ] || fail "loop $fault prompts: $p"
  if [ "$fault" = recorded_plans ]; then
    p=$(python3 "$H/check_loop.py" "$OUT/loop_$fault" 2>&1 | python3 -c '
import sys,json
d=json.loads(sys.stdin.read())
f=json.loads(sys.argv[1])["prompt_facts"]
bad=[]
if not d["plan_changes_told"] or not d["decision_questions_with_changes_told"] or not f["decision_prompts_with_change_note"]:
    bad.append("no plan change was told to the rulers")
print("; ".join(bad))' "$main" "$fault" 2>&1)
    [ -z "$p" ] || fail "loop $fault: $p"
  fi
done
[ "$BAD" = 0 ] && echo "commander: all pass" || exit 1
