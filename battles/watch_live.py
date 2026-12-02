#!/usr/bin/env python3
"""Print the last minute of a live battle from battle_pos.txt and hq_log.jsonl, optionally with a map.

Usage: python3 watch_live.py GAME_IO [--png OUT.png]
"""

import json
import math
import os
import sys
import time


def load_pos(gio):
    rows = []
    p = os.path.join(gio, "battle_pos.txt")
    if not os.path.exists(p):
        return rows
    for ln in open(p):
        f = ln.split()
        if len(f) < 2:
            continue
        us = {}
        for tok in f[1:]:
            uid, rest = tok.split(":", 1)
            v = rest.split(",")
            try:
                us[uid] = dict(x=float(v[0]), z=float(v[1]), men=int(v[2]), ok=v[3] == "o", grp=v[4], a=int(uid[1]))
            except (ValueError, IndexError):
                pass
        rows.append((float(f[0]), us))
    return rows


WATCH = {}


def main(argv):
    gio = argv[0]
    png = argv[argv.index("--png") + 1] if "--png" in argv else None
    rows = load_pos(gio)
    log = []
    lp = os.path.join(gio, "hq_log.jsonl")
    if os.path.exists(lp):
        for ln in open(lp):
            try:
                log.append(json.loads(ln))
            except ValueError:
                pass
    t_now = max([d["t"] for d in log] or [0])
    print("== headquarters: game time %.0f s; %d log lines" % (t_now, len(log)))
    keep = (
        "PLAN_TAKEN",
        "GO",
        "DECISION",
        "MODEL_FAIL",
        "RULE_MODE",
        "ORDER_SENT",
        "WING_TAKES",
        "HORN",
        "REPORT_IN",
        "RELIEF",
        "GAP",
        "HAMMER",
        "GENERAL_LOST",
        "GENERAL_MOVES",
        "GENERAL_JOINS",
        "WING_ERROR",
        "GAME_SIDE_BROKEN",
        "ASK",
        "DRILL_FORM",
        "DRILL_UNFORM",
        "DRILL_LEFT",
        "STALE_TARGET",
        "LET_GO",
        "ORDER_NOT_SENT",
        "PLAN_FIXED",
        "PA_FAILED",
        "PA_OFF",
        "LINE_FOLLOW",
        "STILL_ASK",
    )
    for d in log:
        if d["ev"] in keep and d["t"] >= t_now - 60:
            x = {k: v for k, v in d.items() if k not in ("ev", "t", "a", "plan", "prompt")}
            print("  %6.1f a=%s %-12s %s" % (d["t"], d["a"], d["ev"], json.dumps(x, default=str)[:170]))
    n_ord = [d for d in log if d["ev"] == "UNIT_ORDER" and d["t"] >= t_now - 60]
    src = {}
    for d in n_ord:
        k = "%d:%s" % (d["a"], d["src"].split("|")[-1])
        src[k] = src.get(k, 0) + 1
    print("  unit orders in the last minute: %d %s" % (len(n_ord), json.dumps(src)))
    gl = os.path.join(gio, "battle_log.txt")
    if os.path.exists(gl):
        lines = open(gl).read().splitlines()
        imp = [
            l
            for l in lines
            if any(
                k in l
                for k in (
                    "BREAK",
                    "ODD_READ",
                    "FALLBACK",
                    "REJECT",
                    "GO ",
                    "BATTLE started",
                    "RESULT",
                    "TIMER ERROR",
                    "ENTRY ERROR",
                    "PLANNER",
                    "ORDERS a=",
                    " FORM ",
                    "PA_DIRECT",
                    "RALLIED",
                )
            )
        ]
        mem = [l for l in lines if " MEM " in l]
        print("== game side: %d log lines; last: %s" % (len(lines), lines[-1][:120] if lines else "-"))
        print("  %s" % (mem[-1] if mem else "no MEM line yet"))
        for l in imp[-12:]:
            print("  " + l[:160])
    sp = os.path.join(gio, "battle_snap.txt")
    if os.path.exists(sp):
        age = time.time() - os.path.getmtime(sp)
        head = open(sp).readline().strip()
        print("== snapshot %.0f s old: %s" % (age, head[:150]))
        if age > 10:
            print("silent: no new snapshot for %.0f s" % age)
        fm, pl = {}, {}
        for ln in open(sp):
            f = ln.strip().split("|")
            if f[0] == "U" and len(f) == 11:
                fm[f[1]], pl[f[1]] = int(f[9]), int(f[10])
        drill = {}
        for d in log:
            if d["ev"] == "DRILL":
                drill.update(d.get("units") or {})
        for a in (1, 2):
            du = [k for k in drill if k[1] == str(a)]
            print(
                "  side %d: formed by our count %d of %d formation units; in their planners %d"
                % (
                    a,
                    sum(1 for k in du if fm.get(k, 0) % 2 == 1),
                    len(du),
                    sum(1 for k, v in pl.items() if k[1] == str(a) and v),
                )
            )
        WATCH["fm"], WATCH["drill"] = fm, drill
    if not rows:
        return 0
    t, us = rows[-1]
    print(
        "== units at battle clock %.0f: side 1 %d standing, side 2 %d standing"
        % (
            t,
            sum(1 for u in us.values() if u["ok"] and u["a"] == 1),
            sum(1 for u in us.values() if u["ok"] and u["a"] == 2),
        )
    )
    fighting = {
        a: any(
            u["ok"]
            and any(e["ok"] and e["a"] != a and math.hypot(u["x"] - e["x"], u["z"] - e["z"]) < 35 for e in us.values())
            for u in us.values()
            if u["a"] == a
        )
        for a in (1, 2)
    }
    old = [r for r in rows if r[0] <= t - 60]
    if old:
        t0, us0 = old[-1]
        for uid, u in us.items():
            u0 = us0.get(uid)
            if not u0 or not u["ok"] or not fighting.get(u["a"]):
                continue
            moved = math.hypot(u["x"] - u0["x"], u["z"] - u0["z"])
            near = min(
                [math.hypot(u["x"] - e["x"], u["z"] - e["z"]) for e in us.values() if e["ok"] and e["a"] != u["a"]]
                or [9e9]
            )
            if moved < 10 and near > 150 and u["grp"] not in ("guard", "reserve"):
                print(
                    "idle: %s (%s) has stood %.0f s with no enemy within 150 m while its side fights"
                    % (uid, u["grp"], t - t0)
                )
    old2 = [r for r in rows if r[0] <= t - 120]
    if old2:
        t0, us0 = old2[-1]
        for a in (1, 2):
            mine = [(k, u) for k, u in us.items() if u["a"] == a and u["ok"] and u["grp"] != "guard"]
            still = []
            for k, u in mine:
                u0 = us0.get(k)
                if not u0:
                    continue
                near = min(
                    [math.hypot(u["x"] - e["x"], u["z"] - e["z"]) for e in us.values() if e["ok"] and e["a"] != a]
                    or [9e9]
                )
                if math.hypot(u["x"] - u0["x"], u["z"] - u0["z"]) < 10 and near > 150:
                    still.append(k)
            if mine and len(still) >= 0.75 * len(mine):
                print(
                    "still: side %d: %d of %d standing units have moved under 10 m in %.0f s with no enemy within 150 m"
                    % (a, len(still), len(mine), t - t0)
                )
    fm, drill = WATCH.get("fm", {}), WATCH.get("drill", {})
    for k in drill:
        u = us.get(k)
        if u and u["ok"] and fm.get(k, 0) % 2 == 0:
            near = min(
                [math.hypot(u["x"] - e["x"], u["z"] - e["z"]) for e in us.values() if e["ok"] and e["a"] != u["a"]]
                or [9e9]
            )
            if near < 60:
                print(
                    "noform: %s (%s, %s) is %.0f m from the enemy and not formed by our count"
                    % (k, u["grp"], drill[k], near)
                )
    for a in (1, 2):
        mine = [(k, u) for k, u in us.items() if u["a"] == a and u["ok"]]
        for i, (k1, u1) in enumerate(mine):
            for k2, u2 in mine[i + 1 :]:
                if math.hypot(u1["x"] - u2["x"], u1["z"] - u2["z"]) < 8:
                    print(
                        "crowd: %s and %s are %.0f m apart"
                        % (k1, k2, math.hypot(u1["x"] - u2["x"], u1["z"] - u2["z"]))
                    )
        groups = {}
        for k, u in mine:
            groups.setdefault(u["grp"], []).append((k, u))
        for g, lst in groups.items():
            if len(lst) < 2 or g in ("guard", "skirmishers"):
                continue
            for k, u in lst:
                others = [v for kk, v in lst if kk != k]
                d = min(math.hypot(u["x"] - v["x"], u["z"] - v["z"]) for v in others)
                if d > 200:
                    print("stray: %s is %.0f m from the rest of %s" % (k, d, g))
    if png:
        try:
            import matplotlib

            matplotlib.use("Agg")
            import matplotlib.pyplot as plt
        except ImportError:
            print("(no matplotlib: no map)")
            return 0
        col = {
            "left": "tab:blue",
            "centre": "tab:green",
            "right": "tab:orange",
            "reserve": "tab:purple",
            "skirmishers": "tab:olive",
            "cav_left": "tab:cyan",
            "cav_right": "tab:pink",
            "guard": "black",
        }
        fig, ax = plt.subplots(figsize=(9, 9))
        for k, u in us.items():
            c = col.get(u["grp"], "gray") if u["ok"] else "lightgray"
            ax.scatter(
                u["x"],
                u["z"],
                c=c,
                marker="o" if u["a"] == 1 else "s",
                s=20 + u["men"] / 2,
                edgecolors="red" if u["a"] == 2 else "none",
            )
            ax.annotate(k.split(".")[-1], (u["x"], u["z"]), fontsize=7)
        ax.set_title("battle clock %.0f s (circles side 1, squares side 2)" % t)
        ax.set_aspect("equal")
        plt.tight_layout()
        plt.savefig(png, dpi=80)
        print("map: %s" % png)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
