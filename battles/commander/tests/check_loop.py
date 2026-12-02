#!/usr/bin/env python3
"""Summarise a battle's command chain from hq_log.jsonl, hq_orders.txt and battle_log.txt.

Usage: python3 check_loop.py GAME_IO
"""

import collections
import json
import os
import sys


def main(gio):
    log = [json.loads(l) for l in open(os.path.join(gio, "hq_log.jsonl"))]
    ev = collections.Counter((d.get("a"), d["ev"]) for d in log)
    out = {"events": {"%s:%s" % k: n for k, n in sorted(ev.items(), key=lambda x: (str(x[0][0]), x[0][1]))}}
    first_contact = {}
    for d in log:
        if d["ev"] == "WING_STATE" and d.get("fighting") and (d["a"], d["wing"]) not in first_contact:
            first_contact[(d["a"], d["wing"])] = d["t"]
    out["first_fight_t"] = {"%d:%s" % k: v for k, v in sorted(first_contact.items())}
    never = sorted({(d["a"], d["wing"]) for d in log if d["ev"] == "WING_STATE"} - set(first_contact))
    out["wings_never_fighting"] = ["%d:%s" % k for k in never]
    per_min, per_unit_min = collections.Counter(), collections.Counter()
    for d in log:
        if d["ev"] == "UNIT_ORDER" and d["v"] != "tp":
            m = int(d["t"] // 60)
            per_min[(d["a"], m)] += 1
            per_unit_min[(d["u"], m)] += 1
    out["orders_per_min_max"] = {a: max([n for (s, m), n in per_min.items() if s == a] or [0]) for a in (1, 2)}
    out["orders_per_unit_per_min_max"] = max(per_unit_min.values() or [0])
    chain = []
    for d in log:
        if d["ev"] in (
            "ORDER_SENT",
            "HORN",
            "DECISION",
            "PLAN_TAKEN",
            "RELIEF",
            "GAP",
            "HAMMER",
            "GENERAL_LOST",
            "MODEL_FAIL",
            "RULE_MODE",
            "WING_ERROR",
            "GO",
            "GAME_SIDE_BROKEN",
            "PLAN_FIXED",
            "GENERAL_MOVES",
            "GENERAL_JOINS",
        ):
            x = {k: v for k, v in d.items() if k not in ("ev", "plan", "prompt")}
            chain.append("%s %s" % (d["ev"], json.dumps(x, default=str)[:200]))
    out["chain"] = chain
    out["plan_changes_told"] = [
        {"side": d["a"], "t": d["t"], "told": d.get("told_to_ruler")}
        for d in log
        if d["ev"] == "PLAN_FIXED" and d.get("told_to_ruler")
    ]
    out["decision_questions_with_changes_told"] = sum(
        1 for d in log if d["ev"] == "ASK" and d.get("kind") == "decision" and d.get("plan_changes_told")
    )
    gl = open(os.path.join(gio, "battle_log.txt")).read()
    out["game_log"] = {
        k: gl.count(k)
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
            "MEM",
        )
    }
    mem = [l for l in gl.splitlines() if " MEM " in l]
    out["game_calls_rate_last"] = mem[-1] if mem else None
    print(json.dumps(out, indent=1, default=str))


if __name__ == "__main__":
    main(sys.argv[1])
