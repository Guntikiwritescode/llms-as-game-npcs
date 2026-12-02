#!/usr/bin/env python3
"""Feed recorded positions to the headquarters as snapshots and check its orders; no game, no model.

Usage: python3 replay.py BATTLE_POS.txt BATTLE_EXPECT.txt
"""

import atexit
import json
import os
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, os.path.dirname(HERE))
import hq as HQM
tempfile.tempdir = tempfile.mkdtemp(prefix="tw_test_")   # every temp folder of this run goes here and is removed at exit
atexit.register(shutil.rmtree, tempfile.tempdir, True)


def main(pos_path, expect_path):
    rows = []
    for ln in open(pos_path):
        p = ln.split()
        if len(p) < 3:
            continue
        us = {}
        for tok in p[1:]:
            uid, rest = tok.split(":")
            f = rest.split(",")
            us[uid] = (float(f[0]), float(f[1]), int(f[2]), f[3], float(f[6]) if len(f) > 6 else 0.0)
        rows.append((float(p[0]), us))
    tmp = tempfile.mkdtemp(prefix="replay_")
    first = rows[0][1]
    lines = [
        "D|%s|%s|1|%s|%d|%.1f|%.1f|%.1f|0.0|30.0" % (uid, uid[1], uid.split(".")[-1], max(m, 1), x, z, y)
        for uid, (x, z, m, st, y) in first.items()
    ]
    open(os.path.join(tmp, "battle_units.txt"), "w").write(
        "UNITS n=%d build=replay\n%s\nEND %d\n" % (len(lines), "\n".join(lines), len(lines))
    )
    open(os.path.join(tmp, "battle_expect.txt"), "w").write(open(expect_path).read())
    clock = {"t": 0.0}
    pydna_traits = json.load(open(os.path.join(ROOT, "battles", "standalone", "pydna", "traits.json")))
    traits = {1: pydna_traits["rom_rome"], 2: pydna_traits["rom_macedon"]}
    hq = HQM.HQ(
        tmp + "/",
        None,
        traits,
        {1: "Rome", 2: "Macedon"},
        {1: "rom_rome", 2: "rom_macedon"},
        seed=3,
        clock=lambda: clock["t"],
    )
    seq = 0
    for k, (t, us) in enumerate(rows):
        seq += 1
        ph = "deploy" if k == 0 else "battle"
        out = ["SNAP seq=%d t=%.1f clk=%.1f ph=%s calls=0 wrap=0 odd=0" % (seq, t, t, ph)]
        for a in (1, 2):
            out.append("A|%d|last=0|seq=1|run=-|ap=0|rej=0|exp=0|fb=0|q=0" % a)
        for uid, (x, z, m, st, y) in us.items():
            out.append("U|%s|%.1f|%.1f|%.1f|%d|%d|0|1|0|0" % (uid, x, z, y, m, 0 if st == "o" else 2 if m == 0 else 1))
        out.append("END %d" % seq)
        open(os.path.join(tmp, "battle_snap.txt"), "w").write("\n".join(out) + "\n")
        clock["t"] = t
        hq.step()
    log = [json.loads(l) for l in open(os.path.join(tmp, "hq_log.jsonl"))]
    errs = [d for d in log if d["ev"] == "WING_ERROR"]
    orders = [d for d in log if d["ev"] == "UNIT_ORDER"]
    ids = set(first)
    bad = []
    for ln in open(os.path.join(tmp, "hq_orders.txt")):
        parts = ln.split(" ", 5)
        o = json.loads(parts[5].split(" | ")[0])
        if "x" in o and (abs(o["x"]) > 3000 or abs(o["z"]) > 3000):
            bad.append(ln.strip()[:120])
        if "t" in o and o["t"] not in ids:
            bad.append(ln.strip()[:120])
    ev = {}
    for d in log:
        ev[d["ev"]] = ev.get(d["ev"], 0) + 1
    print(
        json.dumps(
            {
                "file": pos_path,
                "snapshots": len(rows),
                "wing_errors": len(errs),
                "first_error": errs[0] if errs else None,
                "orders": len(orders),
                "bad_orders": bad[:5],
                "events": {
                    k: ev[k]
                    for k in ev
                    if k in ("RELIEF", "GAP", "HAMMER", "HORN", "ORDER_SENT", "REPORT_IN", "GENERAL_LOST")
                },
            }
        )
    )
    return 1 if errs or bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2]))
