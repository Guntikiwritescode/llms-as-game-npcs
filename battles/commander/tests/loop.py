#!/usr/bin/env python3
"""Run the fake game (serve.lua) with battle.lua and the real headquarters offline, alternating every 0.5 s of game time.

Usage: python3 loop.py [--lua=PATH] [--secs=N] [--latency=S] [--seed=N] [--fault=NAME] [--out=DIR]

--fault is one of none, hq_dies, model_silent, model_garbage, killgen, break, torn, pa_inert, pa_create, recorded_plans.
"""

import json
import os
import random
import shutil
import signal
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
WALL_S = 900   # wall-clock limit for one run
sys.path.insert(0, os.path.dirname(HERE))
import hq as HQM
from fake_model import FakeModel, default_fake_reply


def main(argv):
    opts = dict(a.split("=", 1) if "=" in a else (a, "1") for a in argv)
    lua = opts.get("--lua") or next((c for c in ("lua5.1", "luajit", "lua") if shutil.which(c)), "lua5.1")
    secs = float(opts.get("--secs", "900"))
    lat = float(opts.get("--latency", "100"))
    seed = int(opts.get("--seed", "11"))
    fault = opts.get("--fault", "none")
    out = opts.get("--out") or tempfile.mkdtemp(prefix="loop_")
    if os.path.isdir(out):
        for n in os.listdir(out):
            p = os.path.join(out, n)
            if os.path.isfile(p):
                os.remove(p)
    os.makedirs(out, exist_ok=True)
    gio = out.rstrip("/") + "/"
    proc = subprocess.Popen(
        [
            lua,
            os.path.join(HERE, "serve.lua"),
            os.path.join(os.path.dirname(HERE), "battle.lua"),
            gio,
            os.path.join(HERE, "pydna_field.lua"),
            str(seed),
        ],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        text=True,
        bufsize=1,
    )

    def give_up(signum, frame):   # no `timeout` on macOS: a hung fake game must not hang the tests
        proc.kill()
        sys.exit("loop.py: no answer from serve.lua within %d s" % WALL_S)

    signal.signal(signal.SIGALRM, give_up)
    signal.alarm(WALL_S)

    def cmd(c):
        proc.stdin.write(c + "\n")
        proc.stdin.flush()
        line = proc.stdout.readline().strip()
        if not line.startswith("OK"):
            raise RuntimeError("serve: %s -> %s" % (c, line))
        return dict(p.split("=", 1) for p in line[3:].split() if "=" in p)

    reply = None
    if fault == "model_garbage":
        reply = lambda req: "I shall think on it, my lord."
    if fault == "recorded_plans":
        RECORDED_PLANS = {
            1: {
                "main_effort": "centre",
                "left": "hold",
                "centre": "hold",
                "right": "hold",
                "pace": "cautious",
                "cavalry_left": "screen",
                "cavalry_right": "screen",
                "cavalry_mass": "split",
                "reserve": "follow",
                "general_place": "centre",
                "contingencies": [
                    "cavalry_hammer_when_fixed",
                    "reserve_to_breaking_wing",
                    "advance_all_if_enemy_breaks",
                    "refuse_flank_if_turned",
                ],
                "say": "Maintain your formation.",
            },
            2: {
                "main_effort": "centre",
                "left": "hold",
                "centre": "advance",
                "right": "hold",
                "pace": "steady",
                "cavalry_left": "screen",
                "cavalry_right": "screen",
                "cavalry_mass": "split",
                "reserve": "follow",
                "general_place": "centre",
                "contingencies": [
                    "cavalry_hammer_when_fixed",
                    "refuse_flank_if_turned",
                    "reserve_to_breaking_wing",
                    "advance_all_if_enemy_breaks",
                ],
                "say": "We press forward as one iron wall.",
            },
        }
        reply = lambda req: json.dumps(RECORDED_PLANS[req["side"]]) if req["kind"] == "plan" else default_fake_reply(req)
    prompts = []
    inner = reply or default_fake_reply

    def reply_seen(req):
        prompts.append((req["kind"], req["prompt"]))
        return inner(req)

    model = FakeModel(latency=lat if fault != "model_silent" else 1e9, reply=reply_seen)
    gt = {"t": 0.0}
    pydna_traits = json.load(open(os.path.join(ROOT, "battles", "standalone", "pydna", "traits.json")))
    traits = {1: pydna_traits["rom_rome"], 2: pydna_traits["rom_macedon"]}
    personas = HQM.load_personas(os.path.join(ROOT, "characters", "rulers"), "rom_rome", "rom_macedon")
    hq = HQM.HQ(gio, model, traits, personas, {1: "rom_rome", 2: "rom_macedon"}, seed=seed, clock=lambda: gt["t"])
    hq_alive = True
    st = cmd("STATE")
    if fault == "pa_inert":
        cmd("PLANNER inert")
    if fault == "pa_create":
        cmd("PLANNER create")
    torn_rng = random.Random(seed)
    done = {}
    while float(st["t"]) < secs + 60:
        st = cmd("RUN 0.5")
        gt["t"] = float(st["t"])
        if fault == "hq_dies" and hq.world and hq.world.clk > 300:
            hq_alive = False
        if fault == "killgen" and hq.world and hq.world.clk >= 240 and not done.get("kg"):
            done["kg"] = True
            cmd("KILLGEN 1")
        if fault == "break" and hq.world and hq.world.clk >= 400 and not done.get("br"):
            done["br"] = True
            cmd("BREAK")
        if fault == "torn" and torn_rng.random() < 0.2:
            p = os.path.join(gio, "battle_snap.txt")
            txt = open(p).read()
            open(p, "w").write(txt[: len(txt) // 2])
        if hq_alive:
            if not hq.step():
                hq_alive = False
        if st.get("ended") == "1":
            break
        if hq.world and hq.world.clk > secs:
            break
    errs = cmd("ERRORS")
    final = cmd("STATE")
    cmd("QUIT")
    proc.wait(timeout=10)
    if hq.ended_wall is None and hq.world:
        hq.summary(hq.world.t, "loop stopped")
    log = [json.loads(l) for l in open(os.path.join(gio, "hq_log.jsonl"))]
    summ = next((d["summary"] for d in reversed(log) if d["ev"] == "SUMMARY"), {})
    evs = {}
    for d in log:
        evs[d["ev"]] = evs.get(d["ev"], 0) + 1
    glog = open(os.path.join(gio, "battle_log.txt")).read()
    res = {
        "lua": lua,
        "fault": fault,
        "seed": seed,
        "final": final,
        "game_errors": errs,
        "events": evs,
        "game_log": {
            k: glog.count(k)
            for k in (
                "REJECT",
                "FALLBACK",
                "BREAK",
                "ODD_READ",
                "TIMER ERROR",
                "ENTRY ERROR",
                "GO click",
                "BATTLE started",
                "RESULT",
                "END 30",
                "PA_DIRECT",
                "RALLIED",
                "PLANNER remove failed",
                " FORM ",
            )
        },
        "orders_by_source": {a: s.get("orders_by_source") for a, s in summ.get("sides", {}).items()},
        "decisions": {a: s.get("decisions") for a, s in summ.get("sides", {}).items()},
        "plan_src": {a: s.get("plan_src") for a, s in summ.get("sides", {}).items()},
        "out": gio,
        "prompt_facts": {
            "plan_prompts": sum(1 for k, p in prompts if k == "plan"),
            "decision_prompts": sum(1 for k, p in prompts if k == "decision"),
            "decision_prompts_with_change_note": sum(
                1 for k, p in prompts if k == "decision" and "which you set to" in p
            ),
            "decision_prompts_with_bodyguard_words": sum(
                1 for k, p in prompts if k == "decision" and "only your own bodyguard" in p
            ),
        },
        "plan_changes_told": [
            d.get("plan_changes_told") for d in log if d["ev"] == "ASK" and d.get("kind") == "decision"
        ],
    }
    print(json.dumps(res, default=str))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
