#!/usr/bin/env python3
"""Tests of the headquarters on made-up snapshots.

Usage: python3 test_hq.py
"""

import atexit
import json
import os
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import hq as HQM
import hq_general as HG
from fake_model import FakeModel
from hq_core import parse_snap, parse_units
from hq_general import (
    HORN_S,
    RIDER_MS,
    STILL_ASK_S,
    TAKE_IN_S,
    decision_schema,
    default_plan,
    parse_decision,
    parse_plan,
)
tempfile.tempdir = tempfile.mkdtemp(prefix="tw_test_")   # every temp folder of this run goes here and is removed at exit
atexit.register(shutil.rmtree, tempfile.tempdir, True)

FAILS = []
CHECKS = [0]


def check(cond, msg):
    CHECKS[0] += 1
    if not cond:
        print("FAIL " + msg)
        FAILS.append(msg)


class Clock:
    def __init__(self):
        self.t = 0.0

    def __call__(self):
        return self.t


def make_field(rome, mac, base_dir):
    units, ex = [], []
    for a, lst in ((1, rome), (2, mac)):
        for i, (cl, key, x, z, men) in enumerate(lst, 1):
            gen = "1" if key.endswith("_GEN") else "0"
            units.append(
                "D|a%d.1.%d|%d|1|%d|%d|%.1f|%.1f|0.0|%.1f|30.0" % (a, i, a, i, men, x, z, 90.0 if a == 1 else 270.0)
            )
            ex.append("X|a=%d|r=1|i=%d|cl=%s|gen=%s|nm=%s|key=%s" % (a, i, cl, gen, key, key))
    open(os.path.join(base_dir, "battle_units.txt"), "w").write(
        "UNITS n=%d build=t\n%s\nEND %d\n" % (len(units), "\n".join(units), len(units))
    )
    open(os.path.join(base_dir, "battle_expect.txt"), "w").write("\n".join(ex) + "\n")


SEQ = [0]


def snap(base_dir, t, ph, units, sides=None):
    SEQ[0] += 1
    lines = ["SNAP seq=%d t=%.1f clk=%.1f ph=%s calls=0 wrap=0 odd=0" % (SEQ[0], t, t, ph)]
    for a in (1, 2):
        s = (sides or {}).get(a, {"last": 0, "run": "x"})
        lines.append("A|%d|last=%d|seq=1|run=%s|ap=0|rej=0|exp=0|fb=0|q=0" % (a, s["last"], s["run"]))
    for uid, vals in units.items():
        x, z, men, st, o, vis = vals[:6]
        fm, pl = (vals[6], vals[7]) if len(vals) >= 8 else (0, 0)
        lines.append("U|%s|%.1f|%.1f|0.0|%d|%d|%d|%d|%d|%d" % (uid, x, z, men, st, o, vis, fm, pl))
    lines.append("END %d" % SEQ[0])
    open(os.path.join(base_dir, "battle_snap.txt"), "w").write("\n".join(lines) + "\n")


def new_hq(base_dir, clock):
    traits = {
        1: {"risk": 4, "patience": 6, "temper": 3, "stubborn": 9},
        2: {"risk": 9, "patience": 2, "temper": 8, "stubborn": 5},
    }
    return HQM.HQ(
        base_dir + "/", None, traits, {1: "Rome", 2: "Macedon"}, {1: "rom_rome", 2: "rom_macedon"}, seed=5, clock=clock
    )


def orders_of(base_dir, a):
    txt = open(os.path.join(base_dir, "battle_orders_a%d.txt" % a)).read().splitlines()
    return [dict(p.split("=", 1) for p in ln.split("|")[1:]) for ln in txt if ln.startswith("O|")]


def logs(base_dir, ev):
    return [json.loads(l) for l in open(os.path.join(base_dir, "hq_log.jsonl")) if json.loads(l)["ev"] == ev]


ROME = (
    [("inf", "Rom_GEN", -300, 0, 30)]
    + [("inf", "Rom_Hastati", -200, -90 + 60 * k, 120) for k in range(4)]
    + [("inf", "Rom_Principes", -240, -60 + 60 * k, 120) for k in range(3)]
    + [("inf", "Rom_Triarii", -280, -30 + 60 * k, 60) for k in range(2)]
)
MAC = (
    [("cav", "Gre_Companion_GEN", 300, 200, 60)]
    + [("inf", "Gre_Pike", 200, -60 + 40 * k, 160) for k in range(4)]
    + [("cav", "Gre_Thessalian_Cav", 220, 150, 60), ("cav", "Gre_Thessalian_Cav", 220, 190, 60)]
)


def base(base_dir):
    make_field(ROME, MAC, base_dir)
    u = {}
    for a, lst in ((1, ROME), (2, MAC)):
        for i, (cl, key, x, z, men) in enumerate(lst, 1):
            u["a%d.1.%d" % (a, i)] = [x, z, men, 0, 0, 1]
    return u


def tuples(u):
    return {k: tuple(v) for k, v in u.items()}


check(
    parse_snap("SNAP seq=3 t=1 clk=0 ph=deploy calls=0 wrap=0 odd=0\nU|a1.1.1|0|0|0|10|0|0|1\nEND 2\n") is None,
    "a torn snapshot (END not equal to seq) is refused",
)
check(
    parse_units("UNITS n=2 build=x\nD|a1.1.1|1|1|1|100|0|0|0|90|30\nEND 2\n") is None,
    "a units file with a missing line is refused",
)
p = parse_plan(
    '{"main_effort":"left","left":"attack","centre":"bogus","right":"hold","pace":"press","cavalry_left":"screen","cavalry_right":"flank","reserve":"follow","contingencies":["retreat_if_lost_half","nonsense"],"say":"Go"}',
    default_plan("rome", {"risk": 4}),
)
check(
    p["main_effort"] == "left"
    and p["left"] == "attack"
    and p["centre"] == "advance"
    and p["contingencies"] == ["retreat_if_lost_half"],
    "plan: bad fields defaulted, unknown orders dropped",
)
try:
    parse_plan("I will think on it", {})
    check(False, "plan: text with no JSON is refused")
except ValueError:
    check(True, "plan: text with no JSON is refused")
check(
    parse_decision('xx {"decision":"commit_reserve","where":"nowhere","say":"go"} yy')["where"] == "centre",
    "decision: an unknown 'where' becomes centre",
)

base_dir = tempfile.mkdtemp()
clk = Clock()
u = base(base_dir)
hq = new_hq(base_dir, clk)
snap(base_dir, 1, "deploy", tuples(u))
hq.step()
r = hq.staffs[1]
check(
    set(r.wings) >= {"left", "right", "reserve", "guard"},
    "Rome: foot wings, reserve and guard made: %s" % sorted(r.wings),
)
check(
    sorted(x.key for w in ("left", "right") for x in r.wings[w].front) == ["Rom_Hastati"] * 4,
    "Rome: the hastati are the front line",
)
check(
    sorted(x.key for w in ("left", "right") for x in r.wings[w].second) == ["Rom_Principes"] * 3,
    "Rome: principes form the second line",
)
check([x.key for x in r.wings["reserve"].units] == ["Rom_Triarii"] * 2, "Rome: the triarii are the reserve")
m = hq.staffs[2]
check(
    m.wings["guard"].place.startswith("lead_cavalry"),
    "Macedon: the king leads the cavalry (%s)" % m.wings["guard"].place,
)
tp = [o for o in orders_of(base_dir, 1) if o["v"] == "tp"]
check(len(tp) == len(ROME), "Rome: every unit placed before the battle (%d tp orders)" % len(tp))
fs = [r.form.slot[x.id] for x in r.wings["left"].front + r.wings["right"].front]
gaps = sorted(s for s, d in fs)
check(
    min(b - a for a, b in zip(gaps, gaps[1:])) >= 55,
    "Rome: maniple gap is a unit's width (%.0f m)" % min(b - a for a, b in zip(gaps, gaps[1:])),
)
fm = sorted(m.form.slot[x.id][0] for w in m.wings.values() if w.kind == "foot" for x in w.front)
check(
    max(b - a for a, b in zip(fm, fm[1:])) <= 34,
    "Macedon: the phalanx stands closed (spacing %.0f m)" % max(b - a for a, b in zip(fm, fm[1:])),
)

g = r.general
w = r.wings["left"]
t0 = 100.0
g.receive_report(t0, w, "contact", "test")
arr = g.inbox[-1][0]
want = t0 + TAKE_IN_S + HQM.dist(g.pos(), w.centre()) / RIDER_MS
check(
    abs(arr - want) < 0.01 and arr - t0 > 20,
    "a report rides back at %.0f m/s (%.0f s for %.0f m)" % (RIDER_MS, arr - t0, HQM.dist(g.pos(), w.centre())),
)
g.outbox = []
g.horn(t0, "horn_halt", "test")
check(all(abs(a - (t0 + HORN_S)) < 0.01 for a, _, _ in g.outbox), "the horn reaches every wing in %.0f s" % HORN_S)
g.outbox = []
g.send(t0, "right", {"mode": "hold"})
check(g.outbox[0][0] - t0 > TAKE_IN_S, "an order by rider takes longer than the horn")

clk.t = 5
snap(base_dir, 5, "battle", tuples(u))
hq.step()
eid = "a2.1.3"
check(any(e.id == eid for e in hq.world.enemies(1)), "a visible enemy is known")
u[eid][5] = 0
snap(base_dir, 7, "battle", tuples(u))
hq.step()
check(not any(e.id == eid for e in hq.world.enemies(1)), "a fogged enemy 400 m off is not known")
u[eid][5] = 1

relief_dir = tempfile.mkdtemp()
relief_clock = Clock()
relief_units = base(relief_dir)
relief_hq = new_hq(relief_dir, relief_clock)
snap(relief_dir, 1, "deploy", tuples(relief_units))
relief_hq.step()
rome_relief = relief_hq.staffs[1]
fw = rome_relief.wings["right"]
front = fw.front[0]
foe = "a2.1.2"
relief_frame = rome_relief.form.frame
for x in rome_relief.world.units.values():
    if x.a == 1 and x.id in rome_relief.form.slot:
        relief_units[x.id][0:2] = list(rome_relief.form.point(x.id, 0.0))
for k in ("a2.1.3", "a2.1.4", "a2.1.5", "a2.1.6", "a2.1.7", "a2.1.1"):
    relief_units[k][0:2] = list(relief_frame.pt(600, 600))
fpos = rome_relief.form.point(front.id, 0.0)
for t in range(10, 120, 2):
    relief_clock.t = t
    relief_units[front.id][0:2] = list(fpos)
    relief_units[foe][0:2] = list(relief_frame.pt(rome_relief.form.slot[front.id][0], 20))
    relief_units[front.id][2] = max(70, 120 - (t - 10) * 0.6)
    snap(relief_dir, t, "battle", tuples(relief_units))
    relief_hq.step()
rel = logs(relief_dir, "RELIEF")
check(
    len(rel) >= 1 and rel[0]["tired"] == front.id,
    "Rome: line relief of the worn front maniple (%s)" % (rel[0] if rel else "none"),
)
if rel:
    fresh = rel[0]["fresh"]
    os_ = [o for o in orders_of(relief_dir, 1) if o.get("u") == fresh and o["v"] == "pa"]
    check(
        any(o.get("t") == foe for o in os_),
        "Rome: the fresh maniple attacks the same enemy",
    )

gap_dir = tempfile.mkdtemp()
gap_clock = Clock()
gap_units = base(gap_dir)
gap_hq = new_hq(gap_dir, gap_clock)
snap(gap_dir, 1, "deploy", tuples(gap_units))
gap_hq.step()
rome_gap = gap_hq.staffs[1]
fr = rome_gap.form.frame
for t in range(10, 60, 2):
    gap_clock.t = t
    for wname in ("left", "right"):
        for x in rome_gap.wings[wname].front:
            s, d = rome_gap.form.slot[x.id]
            p = fr.pt(s, 100)
            gap_units[x.id][0:2] = list(p)
    lf = rome_gap.wings["left"].front
    e1, e2 = "a2.1.2", "a2.1.3"
    s1 = rome_gap.form.slot[lf[0].id][0]
    gap_units[e1][0:2] = list(fr.pt(s1, 125))
    gap_units[e2][0:2] = list(fr.pt(s1 + 30 + 50 + 30, 125))
    gap_units[lf[0].id][0:2] = list(fr.pt(s1, 105))
    for k in ("a2.1.4", "a2.1.5"):
        gap_units[k][0:2] = list(fr.pt(400, 600))
    snap(gap_dir, t, "battle", tuples(gap_units))
    gap_hq.step()
gap = logs(gap_dir, "GAP")
check(
    len(gap) >= 1 and gap[0]["gap_m"] >= 40,
    "Rome: a maniple sent into a gap in the enemy line (%s)" % (gap[0] if gap else "none"),
)

check(
    rome_gap.doc["exploit"] and not gap_hq.staffs[2].doc["exploit"] and gap_hq.staffs[2].doc["keep_line"],
    "doctrine: Rome exploits gaps, phalanx holds",
)
pike_dir = tempfile.mkdtemp()
pike_clock = Clock()
MAC_PIKES = [("cav", "Gre_Companion_GEN", 300, 200, 60)] + [("inf", "Gre_Pike", 200, -100 + 35 * k, 160) for k in range(7)]
make_field(ROME, MAC_PIKES, pike_dir)
pike_units = {}
for a, lst in ((1, ROME), (2, MAC_PIKES)):
    for i, (cl, key, x, z, men) in enumerate(lst, 1):
        pike_units["a%d.1.%d" % (a, i)] = [x, z, men, 0, 0, 1]
pike_hq = new_hq(pike_dir, pike_clock)
snap(pike_dir, 1, "deploy", tuples(pike_units))
pike_hq.step()
mac_pikes = pike_hq.staffs[2]
pike_frame = mac_pikes.form.frame
for x in pike_hq.world.units.values():
    if x.a == 1:
        pike_units[x.id][0:2] = list(pike_frame.pt(0, 900))
mw = mac_pikes.wings["centre"] if "centre" in mac_pikes.wings else [w for w in mac_pikes.wings.values() if w.kind == "foot"][0]
ahead = mw.front[0]
for t in range(10, 40, 2):
    pike_clock.t = t
    for w in mac_pikes.wings.values():
        if w.kind == "foot":
            for x in w.front:
                pike_units[x.id][0:2] = list(mac_pikes.form.point(x.id, w.line_d + (60 if x is ahead else 0)))
    snap(pike_dir, t, "battle", tuples(pike_units))
    pike_hq.step()
back = [o for o in orders_of(pike_dir, 2) if o.get("u") == ahead.id and o["v"] == "mv"]
hl = [o for o in orders_of(pike_dir, 2) if o.get("u") == ahead.id and o["v"] == "hl"]
check(len(back) >= 1 and not hl, "Macedon: a pike unit 60 m ahead is sent back")
check(
    mw.line_d > 20,
    "Macedon: a unit ahead does not hold the line (%.0f m)" % mw.line_d,
)
fl = [n for n, w in mac_pikes.wings.items() if w.kind == "foot" and w.second]
check(
    not (mac_pikes.wings.get("centre") and mac_pikes.wings["centre"].second),
    "Macedon: spare foot goes to the end wings (%s)" % fl,
)

reserve_dir = tempfile.mkdtemp()
reserve_clock = Clock()
reserve_units = base(reserve_dir)
reserve_hq = new_hq(reserve_dir, reserve_clock)
snap(reserve_dir, 1, "deploy", tuples(reserve_units))
reserve_hq.step()
rome_reserve = reserve_hq.staffs[1]
rome_reserve.plan["contingencies"] = ["reserve_to_breaking_wing"]
rome_reserve.general.plan = rome_reserve.plan
reserve_clock.t = 10
snap(reserve_dir, 10, "battle", tuples(reserve_units))
reserve_hq.step()
rome_reserve.general.receive_report(10, rome_reserve.wings["left"], "breaking", "2 of 2 lost")
rome_reserve.general.receive_report(11, rome_reserve.wings["right"], "breaking", "2 of 2 lost")
for t in range(12, 200, 2):
    reserve_clock.t = t
    snap(reserve_dir, t, "battle", tuples(reserve_units))
    reserve_hq.step()
sent = [d for d in logs(reserve_dir, "ORDER_SENT") if d["wing"] == "reserve"]
check(
    len(sent) == 1 and sent[0]["msg"]["task"]["wing"] == "left",
    "the standing order sends the reserve once (%d sent)" % len(sent),
)
taken = [d for d in logs(reserve_dir, "WING_TAKES") if d["wing"] == "reserve"]
check(len(taken) == 1 and taken[0]["t"] >= sent[0]["arrives"] - 2.1, "the reserve acts only when the rider has arrived")

o1 = orders_of(reserve_dir, 1)
head = open(os.path.join(reserve_dir, "battle_orders_a1.txt")).read().splitlines()[0]
check(head.startswith("ORDERS a=1 run=%s seq=" % reserve_hq.run_no), "orders file head carries the run number")
last = max(int(o["n"]) for o in o1)
uu = dict(tuples(reserve_units))
snap(reserve_dir, 202, "battle", uu, sides={1: {"last": last, "run": reserve_hq.run_no}, 2: {"last": 0, "run": reserve_hq.run_no}})
reserve_clock.t = 202
reserve_hq.step()
check(all(int(o["n"]) > last for o in orders_of(reserve_dir, 1)), "orders the game has taken leave the window")
check(
    len(rome_reserve.last_sent) == 0 or all(n > last for (n, _, _, _) in rome_reserve.last_sent.values()),
    "orders passed over by the game may be sent again",
)

ROME6 = ROME + [("cav", "Rom_Equites", -300, 600, 60)]
HAST, EQ = "a1.1.2", "a1.1.%d" % len(ROME6)


class Field:
    def __init__(self, rome=None, mac=None):
        rome, mac = rome or ROME6, mac or MAC
        self.tmp = tempfile.mkdtemp()
        self.clk = Clock()
        make_field(rome, mac, self.tmp)
        self.u = {}
        for a, lst in ((1, rome), (2, mac)):
            for i, (cl, key, x, z, men) in enumerate(lst, 1):
                self.u["a%d.1.%d" % (a, i)] = [x, z, men, 0, 0, 1, 0, 0]
        self.hq = new_hq(self.tmp, self.clk)
        snap(self.tmp, 1, "deploy", tuples(self.u))
        self.hq.step()
        self.m, self.r = self.hq.staffs[2], self.hq.staffs[1]
        self.fr = self.m.form.frame
        self.pikes = sorted(self.m.drill.ab)
        self.rome_far()

    def rome_far(self):
        far = self.fr.pt(0, 3000)
        for x in self.hq.world.units.values():
            if x.a == 1:
                self.u[x.id][0:2] = list(far)

    def put(self, uid, near, metres_ahead):
        b = self.hq.world.units[near].pos
        self.u[uid][0:2] = [b[0] + self.fr.f[0] * metres_ahead, b[1] + self.fr.f[1] * metres_ahead]

    def step(self, t):
        self.clk.t = t
        snap(self.tmp, t, "battle", tuples(self.u))
        self.hq.step()

    def logs(self, ev, uid=None):
        return [d for d in logs(self.tmp, ev) if uid is None or d.get("unit") == uid]

    def fm(self, uid):
        return [o for o in orders_of(self.tmp, 2) if o.get("u") == uid and o["v"] == "fm"]


F = Field()
check(
    len(F.pikes) == 4 and all(F.m.drill.ab[x] == "form_pike_wall" for x in F.pikes),
    "drill: the 4 Gre_Pike units have form_pike_wall: %s" % F.m.drill.ab,
)
check(F.r.drill.ab == {}, "drill: no Roman unit has a formation we use")
P = F.pikes[0]
for t in range(10, 20, 2):
    F.step(t)
check(not F.fm(P), "drill: no formation while the enemy is far")
F.put(HAST, P, 150)
F.step(20)
check(not F.fm(P), "drill: not at 150 m")
F.put(HAST, P, 110)
F.step(22)
f1 = F.fm(P)
check(
    len(f1) == 1 and f1[0]["on"] == "1" and f1[0]["b"] == "form_pike_wall",
    "drill: forms at 110 m (fm on=1, form_pike_wall)",
)
df = F.logs("DRILL_FORM", P)
check(
    df and df[0]["sure"] is True and 100 <= df[0]["enemy_m"] <= 120,
    "drill: logged as sure, with the distance: %s" % (df[0] if df else None),
)
F.step(24)
F.step(26)
check(len(F.fm(P)) == 1, "drill: no second order while the first is in flight")
F.u[P][6] = 1
for t in range(28, 60, 2):
    F.step(t)
check(len(F.fm(P)) == 1, "drill: formed by the game's count: no further order")
near2 = sorted(set(d["unit"] for d in F.logs("DRILL_FORM")))
check(
    near2 == sorted(F.pikes[:2]),
    "drill: hastati and the neighbour beside them form: %s" % near2,
)

F = Field()
Q = F.pikes[0]
F.put(HAST, Q, 110)
F.step(10)
for t in range(12, 40, 2):
    F.step(t)
check(
    len(F.logs("DRILL_FORM", Q)) >= 2,
    "drill: an unexecuted order is resent after 10 s",
)

F = Field()
R = F.pikes[0]
F.put(EQ, R, 240)
F.hq.world.units[EQ].trail = []
F.step(10)
F.step(12)
F.step(14)
check(not F.logs("DRILL_FORM", R), "drill: enemy horse standing 240 m off: no formation")
F = Field()
R = F.pikes[0]
F.put(EQ, R, 256)
F.step(10)
F.put(EQ, R, 240)
F.step(12)
check(F.logs("DRILL_FORM", R), "drill: charging enemy horse 240 m off: pike unit forms")
F = Field()
R = F.pikes[0]
F.put(EQ, R, 140)
F.step(10)
check(F.logs("DRILL_FORM", R), "drill: enemy horse 140 m off: the pike unit forms")

F = Field()
S4 = F.pikes[0]
F.put(HAST, S4, 40)
F.step(10)
du = F.logs("DRILL_FORM", S4)
check(du and du[0]["sure"] is False, "drill: a call made 40 m from the enemy is unsure (%s)" % du)
F.u[S4][6] = 1
F.rome_far()
for t in range(12, 60, 2):
    F.m.last_sent[S4] = (
        999,
        "mv",
        ("mv", (F.hq.world.units[S4].pos[0] + 400, F.hq.world.units[S4].pos[1]), 0.0, False),
        t,
    )
    F.step(t)
check(not F.logs("DRILL_UNFORM", S4), "drill: an unsure unit is never unformed")

F = Field()
P = F.pikes[0]
F.put(HAST, P, 110)
F.step(10)
F.u[P][6] = 1
F.rome_far()
for t in range(12, 50, 2):
    F.m.last_sent[P] = (
        999,
        "mv",
        ("mv", (F.hq.world.units[P].pos[0] + 400, F.hq.world.units[P].pos[1]), 0.0, False),
        t,
    )
    F.step(t)
off = F.logs("DRILL_UNFORM", P)
check(
    len(off) == 1 and [o for o in F.fm(P) if o["on"] == "0"],
    "drill: a formed unit unforms for a 400 m march",
)
F.u[P][6] = 2
F.step(52)
F.m.last_sent[P] = (999, "mv", ("mv", (F.hq.world.units[P].pos[0] + 60, F.hq.world.units[P].pos[1]), 0.0, False), 52)
F.put(HAST, P, 110)
for t in range(54, 70, 2):
    F.step(t)
again = [d for d in F.logs("DRILL_FORM", P) if d["t"] >= 52]
check(again and again[0]["enemy_m"] <= 120, "drill: it forms again on the next approach (call 3)")
F.u[P][6] = 4
n4 = len(F.logs("DRILL_FORM", P))
F.rome_far()
for t in range(70, 110, 2):
    F.m.last_sent[P] = (
        999,
        "mv",
        ("mv", (F.hq.world.units[P].pos[0] + 400, F.hq.world.units[P].pos[1]), 0.0, False),
        t,
    )
    F.step(t)
F.put(HAST, P, 100)
for t in range(110, 130, 2):
    F.step(t)
check(
    len(F.logs("DRILL_FORM", P)) == n4 and not [d for d in F.logs("DRILL_UNFORM", P) if d["t"] >= 70],
    "drill: no more calls after 4",
)

F = Field()
Q = F.pikes[0]
F.u[Q][3] = 1
F.step(10)
check(F.logs("DRILL_LEFT", Q), "drill: a routed unit is left alone")
F.u[Q][3] = 0
F.put(HAST, Q, 80)
for t in range(12, 40, 2):
    F.step(t)
check(not F.logs("DRILL_FORM", Q), "drill: no formation call after it rallies")

F = Field()
P = F.pikes[0]
for t in range(10, 30, 2):
    F.put(HAST, P, 25)
    F.step(t)
vs = [o["v"] for o in orders_of(F.tmp, 2) if o.get("t") == HAST]
check(
    "pa" in vs and "at" not in vs,
    "a Macedonian foot unit near hastati gets pa, not at: %s" % sorted(set(vs)),
)
fw = next((w for w in F.m.wings.values() if w.kind == "foot" and w.target), None)
check(fw is not None, "a foot wing holds a fight")
if fw:
    fw.mode = "fall_back"
    held = list(fw.target)
    for t in range(30, 40, 2):
        F.put(HAST, P, 25)
        F.step(t)
    check(F.logs("LET_GO") and not fw.target, "fall back: the wing lets go of its fights (LET_GO)")
    mv_back = [o for o in orders_of(F.tmp, 2) if o.get("u") in held and o["v"] == "mv"]
    check(
        len(mv_back) >= 1,
        "fall back: fighting units are moved back",
    )
field_cav = Field()
for t in range(10, 40, 2):
    field_cav.u[EQ][0:2] = list(field_cav.hq.world.units["a2.1.6"].pos)
    field_cav.u[EQ][0] += 30
    field_cav.step(t)
cav_v = sorted(
    set(o["v"] for o in orders_of(field_cav.tmp, 2) if o.get("t") == EQ and o.get("u") in ("a2.1.6", "a2.1.7", "a2.1.1"))
)
check("pa" not in cav_v, "cavalry against cavalry stays a direct order (%s)" % cav_v)
field_flank = Field()
cw = next(n for n, w in field_flank.m.wings.items() if w.kind == "cav")
for x in field_flank.m.wings[cw].units:
    field_flank.u[x.id][3] = 2
field_flank.step(10)
field_flank.m.general.send(10, cw, {"mode": "flank"}, src="test")
check(
    any(d["wing"] == cw for d in logs(field_flank.tmp, "ORDER_NOT_SENT"))
    and not any(d["wing"] == cw for d in logs(field_flank.tmp, "ORDER_SENT")),
    "no rider is sent to a wing with no standing unit (%s)" % cw,
)
field_stale = Field()
mcw = next(w for w in field_stale.m.wings.values() if w.kind == "cav" and w.alive())
cu = mcw.alive()[0]
field_stale.u[EQ][0:2] = [cu.pos[0] + field_stale.fr.f[0] * 150, cu.pos[1] + field_stale.fr.f[1] * 150]
for t in range(10, 50, 2):
    for x in mcw.units:
        field_stale.u[x.id][0:2] = list(field_stale.hq.world.units[x.id].pos)
    field_stale.step(t)
sl = [d for d in logs(field_stale.tmp, "STALE_TARGET") if d["target"] == EQ]
check(
    len(sl) >= 1 and all(16 <= d["t"] - 10 for d in sl),
    "a target with no fight for 15 s is dropped (%d drops)" % len(sl),
)
at_again = [o for o in orders_of(field_stale.tmp, 2) if o.get("t") == EQ and o["v"] == "at"]
check(len(at_again) >= 2, "the unit is tasked again (%d attack orders)" % len(at_again))
field_reserve = Field()
rw = field_reserve.r.wings["reserve"]
rw.take({"mode": "commit", "task": {"wing": "right"}}, 10)
field_reserve.step(10)
field_reserve.step(12)
mv = {}
for o in orders_of(field_reserve.tmp, 1):
    if o["v"] == "mv" and o.get("u") in [x.id for x in rw.units]:
        mv[o["u"]] = (float(o["x"]), float(o["z"]))
pts = list(mv.values())
own = [field_reserve.r.form.point(x.id, field_reserve.r.wline(field_reserve.r.wings["right"])) for x in field_reserve.r.wings["right"].units]
ok_apart = len(pts) == 2 and ((pts[0][0] - pts[1][0]) ** 2 + (pts[0][1] - pts[1][1]) ** 2) ** 0.5 >= 25
ok_clear = all(min(((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2) ** 0.5 for q in own) >= 20 for p in pts)
check(
    ok_apart and ok_clear,
    "committed reserve: two spots 25 m apart, 20 m clear (%s)" % pts,
)
check(not logs(F.tmp, "WING_ERROR") and not logs(field_cav.tmp, "WING_ERROR"), "no wing errors in the drill and planner tests")


def walk(F, a):
    last = {}
    for o in orders_of(F.tmp, a):
        if o["v"] == "mv":
            last[o["u"]] = (int(o["n"]), float(o["x"]), float(o["z"]))
    for uid, (n, x, z) in last.items():
        F.u[uid][0:2] = [x, z]


G = Field()
P = G.pikes[0]
for t in range(10, 40, 2):
    G.put(HAST, P, 40)
    G.step(t)
pf = G.logs("PA_FAILED", P)
check(pf and "not closing" in pf[0]["why"], "pa stale: PA_FAILED for the unit (%s)" % (pf[0] if pf else None))
after = (
    [o["v"] for o in orders_of(G.tmp, 2) if o.get("u") == P and o.get("t") == HAST and float(o["e"]) - 12 >= pf[0]["t"]]
    if pf
    else []
)
check(after and set(after) == {"at"}, "pa stale: its later fights are direct attacks (%s)" % after)
check(
    len(G.logs("PA_FAILED")) == 2 + len([d for d in G.logs("PA_FAILED") if d["a"] == 1])
    and not [d for d in G.logs("PA_OFF") if d["a"] == 2],
    "two stale pikes: each attacks directly, side stays on",
)
G = Field()
P1, P2 = G.pikes[0], G.pikes[2]
for t in range(10, 16, 2):
    G.put(HAST, P1, 30)
    G.put(EQ, P2, 200)
    G.step(t)
n1 = max((int(o["n"]) for o in orders_of(G.tmp, 2) if o.get("u") == P1 and o["v"] == "pa"), default=0)
G.u[P1][4], G.u[P1][7] = n1, 0
G.step(16)
check(
    G.logs("PA_FAILED", P1) and "not in its planner" in G.logs("PA_FAILED", P1)[0]["why"],
    "pa taken but pl=0: PA_FAILED",
)
check(not G.logs("PA_OFF"), "one failed unit does not switch the side off")
G.u[P1][7] = 1
mvn = G.m.n + 1
G.m.move(G.hq.world.units[P2], G.fr.pt(0, 80), G.fr.deg(), False, why="test", force=True)
G.m.last_pa[P2] = (mvn - 1, HAST, 16.0)
G.u[P2][4], G.u[P2][7] = mvn, 0
G.step(17)
check(not G.logs("PA_FAILED", P2), "a unit taken out of its planner is not marked")
G.u[P2][4], G.u[P2][7] = 0, 0
G.m.last_pa[P2] = (n1 + 50, HAST, 16.0)
G.u[P2][4] = n1 + 50
G.step(18)
check(not G.logs("PA_OFF"), "two failed units: not yet")
P4 = G.pikes[1]
G.m.last_pa[P4] = (n1 + 60, HAST, 18.0)
G.u[P4][4], G.u[P4][7] = n1 + 60, 0
G.step(19)
check(G.logs("PA_OFF"), "three failed units: PA_OFF for the side")
P3 = G.pikes[3]
G.m.order(G.hq.world.units[P3], "pa", t=HAST, why="test", force=True)
check(
    G.m.window[-1]["u"] == P3 and G.m.window[-1]["v"] == "at",
    "after PA_OFF a pa order goes out as at (%s)" % G.m.window[-1],
)
check(G.u[P1][4] == n1 and not G.r.pa_off, "the other side is not touched")

G = Field()
plan = dict(G.m.plan, main_effort="right", left="hold", right="advance", pace="steady")
G.m.take_plan(5, plan, "test")
pf = logs(G.tmp, "PLAN_FIXED")
check(
    pf and pf[-1]["a"] == 2 and pf[-1]["changed"] == {"left": "hold -> advance"},
    "PLAN_FIXED: left hold becomes advance (%s)" % (pf[-1] if pf else None),
)
check(G.m.wings["left"].mode == "advance" and G.m.wings["right"].mode == "advance", "both foot wings advance")
for t in range(10, 80, 2):
    walk(G, 2)
    G.step(t)
L, R = G.m.wings["left"], G.m.wings["right"]
check(
    R.line_d > 60 and abs(L.line_d - R.line_d) <= 6,
    "the wings keep level (left %.0f m, right %.0f m)" % (L.line_d, R.line_d),
)
check(
    [d for d in logs(G.tmp, "LINE_FOLLOW") if d["a"] == 2 and d["wing"] == "left" and d["follow"]],
    "LINE_FOLLOW logged for the left wing",
)
lag_u = L.front[0].id
d0 = R.line_d
for t in range(80, 100, 2):
    walk(G, 2)
    G.u[lag_u][0:2] = list(G.fr.pt(G.m.form.slot[lag_u][0], d0 - 60))
    G.step(t)
check(
    R.line_d - d0 <= 12,
    "the main effort waits for a unit 60 m behind (moved %.0f m)" % (R.line_d - d0),
)
G = Field()
plan = dict(G.m.plan, main_effort="right", left="refuse", right="advance")
G.m.take_plan(5, plan, "test")
L, R = G.m.wings["left"], G.m.wings["right"]
check(L.mode == "hold" and getattr(L, "refused", False), "refuse: the wing holds and is marked refused")
for t in range(10, 80, 2):
    walk(G, 2)
    G.step(t)
check(
    R.line_d > 60 and abs((R.line_d - 40) - L.line_d) <= 6,
    "refuse: 40 m behind the line (left %.0f m, right %.0f m)" % (L.line_d, R.line_d),
)
G = Field()
plan = dict(G.m.plan, main_effort="right", left="advance", right="hold")
G.m.take_plan(5, plan, "test")
check(
    G.m.wings["left"].mode == "hold" and logs(G.tmp, "PLAN_FIXED")[-1]["changed"] == {"left": "advance -> hold"},
    "advance beside a hold holds (PLAN_FIXED)",
)
G = Field()
plan = dict(G.m.plan, main_effort="right", left="advance", right="advance")
G.m.take_plan(5, plan, "test")
for t in range(10, 40, 2):
    walk(G, 2)
    G.step(t)
lead = G.m.wings["right"].front[0]
G.u[HAST][0:2] = [lead.pos[0] + G.fr.f[0] * 20, lead.pos[1] + G.fr.f[1] * 20]
for t in range(40, 50, 2):
    walk(G, 2)
    G.u[HAST][0:2] = [
        G.hq.world.units[lead.id].pos[0] + G.fr.f[0] * 20,
        G.hq.world.units[lead.id].pos[1] + G.fr.f[1] * 20,
    ]
    G.step(t)
check(
    [d for d in logs(G.tmp, "LINE_FOLLOW") if d["a"] == 2 and d["wing"] == "left" and d["follow"] is False],
    "the other wing goes on alone (LINE_FOLLOW false)",
)
check("keeps level" in G.m.general.plan_prompt(), "the plan prompt says the line moves as one body")

G = Field()
P = G.pikes[0]
G.u[P][6] = 1
G.step(10)
G.m.move(G.hq.world.units[P], G.fr.pt(0, 50), G.fr.deg(), True, why="test", force=True)
check(
    G.m.window[-1]["u"] == P and G.m.window[-1]["r"] == 0,
    "a formed unit gets r=0 on a run move (%s)" % G.m.window[-1],
)
G.u[P][6] = 2
G.step(12)
G.m.move(G.hq.world.units[P], G.fr.pt(0, 90), G.fr.deg(), True, why="test", force=True)
check(G.m.window[-1]["u"] == P and G.m.window[-1]["r"] == 1, "unformed (fm even): it may run (%s)" % G.m.window[-1])

G = Field()
P = G.pikes[0]
for t in range(10, 24, 2):
    G.put(EQ, P, 40)
    G.step(t)
vs = [o for o in orders_of(G.tmp, 2) if o.get("t") == EQ and o.get("u") in G.pikes]
check(not vs, "pikes are not sent at enemy horse 40 m off (%d orders)" % len(vs))
for t in range(24, 34, 2):
    G.put(EQ, P, 20)
    G.step(t)
vs = [o for o in orders_of(G.tmp, 2) if o.get("t") == EQ and o.get("u") == P]
check(vs, "horse 20 m off (on them): the pike unit defends itself")
G = Field()
tri = G.r.wings["reserve"].units[0]
for t in range(10, 24, 2):
    G.u["a2.1.6"][0:2] = [G.hq.world.units[tri.id].pos[0] + 40, G.hq.world.units[tri.id].pos[1]]
    G.step(t)
vs = [o for o in orders_of(G.tmp, 1) if o.get("t") == "a2.1.6"]
check(not vs, "reserve triarii are not sent at horse 40 m off (%d orders)" % len(vs))

G = Field()
P = G.pikes[0]
for t in range(10, 16, 2):
    G.put(HAST, P, 30)
    G.step(t)
fw = next(w for w in G.m.wings.values() if w.kind == "foot" and P in w.target)
G.u[P][3] = 1
G.step(16)
G.step(20)
check(P not in fw.target, "a routing unit's target is dropped")

G = Field()
cw = next(n for n, w in G.m.wings.items() if w.kind == "cav")
for x in G.m.wings[cw].units:
    G.u[x.id][3] = 1
G.step(10)
G.m.general.send(10, cw, {"mode": "flank"}, src="test")
check(any(d["wing"] == cw for d in logs(G.tmp, "ORDER_SENT")), "a routing wing still gets the order (it may rally)")

G = Field()
P = G.pikes[0]
G.put(HAST, P, 110)
G.step(10)
G.u[P][6] = 1
G.rome_far()
for w in G.m.wings.values():
    if w.kind == "foot":
        w.mode = "hold"
for t in range(12, 50, 2):
    G.step(t)
check(not G.logs("DRILL_UNFORM", P), "formed, no enemy near, wing on hold: stays formed")
for w in G.m.wings.values():
    if w.kind == "foot":
        w.mode = "pursue"
for t in range(50, 80, 2):
    G.step(t)
check(
    len(G.logs("DRILL_UNFORM", P)) == 1 and G.logs("DRILL_UNFORM", P)[0]["wing_mode"] == "pursue",
    "formed unit unforms once, no enemy within 300 m",
)
check(not logs(G.tmp, "WING_ERROR"), "no wing errors so far")

still_dir = tempfile.mkdtemp()
still_clock = Clock()
make_field(ROME6, MAC, still_dir)
still_units = {}
for a, lst in ((1, ROME6), (2, MAC)):
    for i, (cl, key, x, z, men) in enumerate(lst, 1):
        still_units["a%d.1.%d" % (a, i)] = [x, z, men, 0, 0, 1, 0, 0]
still_traits = {
    1: {"risk": 4, "patience": 9, "temper": 3, "stubborn": 9},
    2: {"risk": 9, "patience": 9, "temper": 8, "stubborn": 5},
}
still_hq = HQM.HQ(
    still_dir + "/",
    FakeModel(latency=5.0),
    still_traits,
    {1: "Rome", 2: "Macedon"},
    {1: "rom_rome", 2: "rom_macedon"},
    seed=5,
    clock=still_clock,
)
snap(still_dir, 1, "deploy", tuples(still_units))
still_hq.step()
frS = still_hq.staffs[1].form.frame
for x in still_hq.world.units.values():
    if x.a == 2:
        still_units[x.id][0:2] = list(frS.pt(0, 1500))
for t in range(2, 30, 2):
    still_clock.t = t
    snap(still_dir, t, "deploy", tuples(still_units))
    still_hq.step()
for t in range(30, 30 + int(STILL_ASK_S) + 40, 2):
    still_clock.t = t
    snap(still_dir, t, "battle", tuples(still_units))
    still_hq.step()
sa = [d for d in logs(still_dir, "STILL_ASK") if d["a"] == 1]
asks = [d for d in logs(still_dir, "ASK") if d["a"] == 1 and "stood still" in (d.get("why") or "")]
check(
    sa and STILL_ASK_S <= sa[0]["t"] - 30 <= STILL_ASK_S + 12,
    "a still army is noted after 3 minutes (%s)" % (sa[0] if sa else None),
)
check(asks, "the ruler is asked again, with the reason (%s)" % (asks[0]["why"] if asks else None))
for x in still_hq.world.units.values():
    if x.a == 2:
        still_units[x.id][0:2] = list(frS.pt(0, 250))
t0 = t
for t in range(t0 + 2, t0 + int(STILL_ASK_S) + 40, 2):
    still_clock.t = t
    snap(still_dir, t, "battle", tuples(still_units))
    still_hq.step()
check(
    len([d for d in logs(still_dir, "STILL_ASK") if d["a"] == 1 and d["t"] > t0]) == 0,
    "no such question while an enemy is within 300 m",
)
check(not logs(still_dir, "WING_ERROR"), "no wing errors in the still-army test")

MAC2 = MAC + [("inf", "Gre_Hoplites", 200, -100, 120), ("inf", "Gre_Hoplites", 200, 100, 120)]
ROME7 = ROME6 + [("msl", "Rom_Velites", -170, -30, 80), ("msl", "Rom_Velites", -170, 30, 80)]

G = Field()
P = G.pikes[0]
G.u[P][6] = 1
for t in range(10, 20, 2):
    G.put(HAST, P, 30)
    G.step(t)
vs = sorted(set(o["v"] for o in orders_of(G.tmp, 2) if o.get("u") == P and o.get("t") == HAST))
check(vs == ["at"], "a formed pike unit gets a direct attack, not pa (%s)" % vs)
G = Field()
P = G.pikes[0]
for t in range(10, 20, 2):
    G.put(HAST, P, 30)
    G.step(t)
vs = sorted(set(o["v"] for o in orders_of(G.tmp, 2) if o.get("u") == P and o.get("t") == HAST))
check(vs == ["pa"], "an unformed unit still fights through its planner (%s)" % vs)

G = Field()
G.m.take_plan(5, dict(G.m.plan, main_effort="right", left="advance", right="advance"), "test")
for t in range(10, 30, 2):
    walk(G, 2)
    G.step(t)
R = G.m.wings["right"]
lead = R.front[0]
hp = G.fr.pt(G.m.form.slot[lead.id][0], R.line_d + 90)
G.u[EQ][0:2] = list(hp)
G.hq.world.units[EQ].trail = []
d_horse = G.fr.sd(hp)[1]
front_max = 0.0
for t in range(30, 110, 2):
    walk(G, 2)
    G.u[EQ][0:2] = list(hp)
    G.step(t)
    front_max = max(front_max, R.line_d + R.lead)
check(
    front_max > d_horse - G.m.doc["stop_m"] + 10,
    "line marches toward horse (front %.0f m, horse %.0f m, stop %.0f m)"
    % (front_max, d_horse, d_horse - G.m.doc["stop_m"]),
)

G = Field(rome=ROME7)
sk = G.r.wings["skirmishers"]
a, b = sk.units[0].id, sk.units[1].id
far = G.r.form.frame
for t in range(10, 16, 2):
    G.u[HAST][0:2] = list(G.hq.world.units[HAST].pos)
    G.u["a2.1.2"][0:2] = [G.hq.world.units[HAST].pos[0] + 20, G.hq.world.units[HAST].pos[1]]
    G.step(t)
for x in (a, b):
    G.u[x][0:2] = list(G.hq.world.units[x].pos)
lo = G.r.form.left_end
endp = far.pt(lo - 25, G.r.wline(sk) - 30)
G.u[a][0:2] = list(endp)
free = "a2.1.5"
G.u[free][0:2] = list(far.pt(lo - 25, G.r.wline(sk) + 200))
for t in range(16, 30, 2):
    G.u["a2.1.2"][0:2] = [G.hq.world.units[HAST].pos[0] + 20, G.hq.world.units[HAST].pos[1]]
    G.step(t)
so = [d for d in logs(G.tmp, "SKIRM_OUT") if d["unit"] == a]
mv = [o for o in G.m.window + G.r.window if o.get("u") == a and o["v"] == "mv"]
lastmv = mv[-1] if mv else None
dd = (
    ((lastmv["x"] - G.hq.world.units[free].pos[0]) ** 2 + (lastmv["z"] - G.hq.world.units[free].pos[1]) ** 2) ** 0.5
    if lastmv
    else -1
)
check(
    so and so[0]["target"] == free and 60 <= dd <= 80,
    "a skirmisher shoots a free enemy from about 70 m (%s, %.0f m)" % (so[:1], dd),
)
G.u["a2.1.6"][0:2] = [G.hq.world.units[a].pos[0] + 60, G.hq.world.units[a].pos[1]]
for t in range(30, 36, 2):
    G.step(t)
uo = [d for d in logs(G.tmp, "UNIT_ORDER") if d.get("u") == a and d["t"] >= 30]
check(
    uo and "enemy horse near" in uo[-1]["why"],
    "enemy horse within 120 m: unit falls back (%s)" % (uo[-1]["why"] if uo else None),
)

G = Field()
rw = G.r.wings["reserve"]
rw.mode, rw.task = "commit", {"wing": "left"}
gen = G.r.general
check(
    gen.reserve_spent()
    and "already committed to the left wing" in gen.decision_prompt(50, "test")
    and "commit_reserve (where" not in gen.decision_prompt(50, "test"),
    "the prompt does not offer a committed reserve",
)
check(
    "commit_reserve" not in decision_schema(("commit_reserve",))["properties"]["decision"]["enum"],
    "and the answer schema leaves it out",
)
gen.act(50, {"decision": "commit_reserve", "where": "right", "say": "x"}, "test")
check(
    logs(G.tmp, "DECISION_IGNORED") and rw.task == {"wing": "left"},
    "a repeat commit is ignored and logged",
)
rw.mode, rw.task = "cover", {"side": "left"}
gen.act(52, {"decision": "commit_reserve", "where": "right", "say": "x"}, "test")
check(
    any(d["wing"] == "reserve" and d["msg"].get("mode") == "commit" for d in logs(G.tmp, "ORDER_SENT")),
    "a reserve covering a flank can still be committed",
)

G = Field(mac=MAC2)
L = G.m.wings["left"]
guard = L.second[0]
busy_e = "a1.1.3"
Rw = G.m.wings["right"]
sL = sum(G.fr.sd(x.pos)[0] for x in L.front) / len(L.front)
endu = max(Rw.front, key=lambda x: abs(G.fr.sd(x.pos)[0] - sL))
s_e, d_e = G.fr.sd(endu.pos)
sign = 1 if s_e > sL else -1
for t in range(10, 30, 2):
    G.rome_far()
    G.u[busy_e][0:2] = list(G.fr.pt(s_e + sign * 25, d_e + 10))
    G.step(t)
vs = [o for o in orders_of(G.tmp, 2) if o.get("u") == guard.id and o.get("t") == busy_e]
check(
    vs,
    "phalanx flank guard turns on the enemy beside it (%s)"
    % [o["v"] for o in vs][:3],
)
pk = [o for o in orders_of(G.tmp, 2) if o.get("u") in [x.id for x in L.front] and o.get("t") == busy_e]
check(not pk, "the pikes of that wing keep their line")

G = Field()
cw = next(w for w in G.m.wings.values() if w.kind == "cav")
cw.mode = "flank"
for t in range(10, 20, 2):
    G.step(t)
check(
    logs(G.tmp, "HAMMER_WAIT") and not [d for d in logs(G.tmp, "HAMMER") if d["a"] == 2],
    "far lines: the horse waits (HAMMER_WAIT)",
)
for x in G.hq.world.units.values():
    if x.a == 1 and x.cl == "inf":
        G.u[x.id][0:2] = list(G.fr.pt(G.m.form.slot.get(x.id, (0, 0))[0] if x.id in G.m.form.slot else 0, 200))
P0 = G.m.wings["left"].front[0].id
G.u[HAST][0:2] = list(G.fr.pt(G.m.form.slot[P0][0], 200))
for t in range(20, 60, 2):
    G.step(t)
check([d for d in logs(G.tmp, "HAMMER") if d["a"] == 2], "foot lines within 250 m: the horse rides round")
att = [
    o
    for o in orders_of(G.tmp, 2)
    if o.get("u") in [x.id for x in cw.units]
    and o["v"] == "at"
    and G.hq.world.units.get(o.get("t")) is not None
    and G.hq.world.units[o["t"]].cl == "inf"
]
check(not att, "no charge at enemy foot our foot does not hold (%d)" % len(att))
G = Field(mac=MAC2)
L = G.m.wings["left"]
guard = L.second[0]
pk0 = L.front[0]
for t in range(10, 30, 2):
    G.rome_far()
    G.u[HAST][0:2] = list(G.fr.pt(G.fr.sd(pk0.pos)[0], G.fr.sd(pk0.pos)[1] + 25))
    G.step(t)
vs = [o for o in orders_of(G.tmp, 2) if o.get("u") == guard.id and o.get("t") == HAST]
check(
    vs,
    "phalanx flank guard takes the side its pikes fight (%s)"
    % [o["v"] for o in vs][:2],
)
check(not logs(G.tmp, "WING_ERROR"), "no wing errors in the plan and decision tests")

check(
    HG.PLAN_FIELDS["cavalry_left"] == ["screen", "flank"] and HG.PLAN_FIELDS["cavalry_right"] == ["screen", "flank"],
    "plan choices: screen and flank offered (%s)" % HG.PLAN_FIELDS["cavalry_left"],
)
G = Field()
pp = G.m.general.plan_prompt()
check(
    "flank rides round the enemy's end" in pp and "screen keeps the horse" in pp,
    "plan choices: prompt explains screen and flank",
)
G = Field()
side = next(n for n in G.m.wings if n.startswith("cav_"))[4:]
cw = G.m.wings["cav_" + side]
G.m.take_plan(5, dict(G.m.plan, **{"cavalry_" + side: "flank"}), "test")
check(cw.mode == "flank", "plan choices: a flank order gives flank mode")

G = Field()
gen = G.r.general
dp = gen.decision_prompt(50, "test")
check(
    "move_general (where: left, centre, right or rear; this moves only your own bodyguard, the one unit you ride with"
    in dp
    and "it sends no other troops anywhere" in dp,
    "general moves: move_general moves only the bodyguard",
)
check(
    "to send the reserve use commit_reserve" in dp and "commit_reserve (where" in dp,
    "general moves: commit_reserve named with a reserve left",
)
check(
    "join_fight (your bodyguard unit, the one you ride with, rides into the nearest fight; no other troops move)" in dp,
    "general moves: join_fight is a bodyguard move",
)
check(
    "your own bodyguard" in gen.plan_prompt(),
    "general moves: plan prompt limits moves to the bodyguard",
)
rw = G.r.wings["reserve"]
rw.mode, rw.task = "commit", {"wing": "left"}
dp2 = gen.decision_prompt(60, "test")
check(
    "only your own bodyguard" in dp2 and "use commit_reserve" not in dp2 and "commit_reserve (where" not in dp2,
    "general moves: bodyguard only after the reserve is committed",
)
G = Field()
gen = G.r.general
before = {n: (w.mode, w.task) for n, w in G.r.wings.items()}
n_out = len(gen.outbox)
gen.act(50, {"decision": "move_general", "where": "left", "say": "x"}, "test")
after = {n: (w.mode, w.task) for n, w in G.r.wings.items()}
check(
    G.r.wings["guard"].place == "left" and len(gen.outbox) == n_out and before == after,
    "general moves: move_general changes no wing",
)
gm = logs(G.tmp, "GENERAL_MOVES")
check(
    gm and "bodyguard" in str(gm[-1].get("moves", "")),
    "general moves: GENERAL_MOVES says bodyguard only (%s)"
    % (gm[-1].get("moves") if gm else None),
)
gen.act(52, {"decision": "commit_reserve", "where": "left", "say": "x"}, "test")
check(
    any(d["wing"] == "reserve" and d["msg"].get("mode") == "commit" for d in logs(G.tmp, "ORDER_SENT")),
    "general moves: commit_reserve is what sends the reserve",
)

G = Field()
gen = G.m.general
G.m.take_plan(5, dict(G.m.plan, main_effort="right", left="hold", right="advance", pace="steady"), "test")
check(
    G.m.wings["left"].mode == "advance",
    "plan notes: a hold beside an advance advances",
)
notes = gen.plan_notes
check(
    notes
    == ["Your left wing, which you set to hold, advances with the line, because your main effort (right) advances."],
    "plan notes: one sentence names wing, choice, result (%s)" % notes,
)
dp = gen.decision_prompt(60, "test")
check(
    "Your left wing, which you set to hold, advances with the line, because your main effort (right) advances. Your reserve"
    in dp,
    "plan notes: decision prompt names the changed choice",
)
check(
    "wings left advance," in dp and "wings left hold," not in dp,
    "plan notes: plan line shows what the wings were ordered",
)
check(
    "Your left wing" in gen.decision_prompt(400, "test again"),
    "plan notes: the note is in every later prompt",
)
pf = logs(G.tmp, "PLAN_FIXED")
check(
    pf and pf[-1].get("told_to_ruler") == notes and notes,
    "plan notes: PLAN_FIXED carries the note text",
)
gen.rule_mode, gen.model, gen.wanted = False, FakeModel(latency=1.0), ["test"]
gen.maybe_ask(100.0)
ask = [d for d in logs(G.tmp, "ASK") if d.get("kind") == "decision"]
check(
    gen.asked
    and "which you set to hold, advances with the line" in gen.asked["prompt"]
    and ask
    and ask[-1].get("plan_changes_told") == 1,
    "plan notes: question holds the note, log counts one (%s)"
    % (ask[-1].get("plan_changes_told") if ask else None),
)
G = Field()
gen = G.m.general
G.m.take_plan(5, dict(G.m.plan, main_effort="right", left="advance", right="hold"), "test")
notes = gen.plan_notes
check(
    G.m.wings["left"].mode == "hold"
    and notes
    == ["Your left wing, which you set to advance, holds with the line, because your main effort (right) holds."],
    "plan notes: advance beside a hold: note says holds (%s)" % notes,
)
G = Field()
gen = G.m.general
G.m.take_plan(5, dict(G.m.plan, main_effort="right", left="attack", right="hold"), "test")
notes = gen.plan_notes
check(
    notes and "which you set to attack, holds with the line" in notes[0],
    "plan notes: attack beside a hold: note says holds (%s)" % notes,
)
G = Field()
gen = G.m.general
G.m.take_plan(5, dict(G.m.plan, main_effort="right", left="advance", right="refuse"), "test")
notes = gen.plan_notes
check(
    any("Your right wing is your main effort and cannot refuse; it holds" in x for x in notes),
    "plan notes: main effort refuse: note says holds (%s)" % notes,
)
G = Field()
gen = G.m.general
G.m.take_plan(5, dict(G.m.plan, main_effort="right", left="refuse", right="advance"), "test")
check(
    gen.plan_notes == [] and gen.plan_wings["left"] == "refuse",
    "plan notes: a kept refuse adds no note",
)
G = Field()
gen = G.m.general
G.m.take_plan(5, dict(G.m.plan, main_effort="right", left="advance", right="advance"), "test")
check(
    gen.plan_notes == [] and "not all you chose" not in gen.decision_prompt(60, "test"),
    "plan notes: no change adds nothing to the prompt",
)
G.m.take_plan(7, dict(G.m.plan, main_effort="right", left="hold", right="advance"), "test")
check(len(gen.plan_notes) == 1, "plan notes: a changed wing gives one note")
G.m.take_plan(9, dict(G.m.plan, main_effort="right", left="advance", right="advance"), "test")
check(gen.plan_notes == [], "plan notes: a later unchanged plan clears notes")
G = Field()
pw = G.m.general.plan_prompt()
check(
    "a wing you set to hold advances with it" in pw
    and "a wing you set to advance or attack holds with it" in pw
    and "name the wing, your choice and what it became" in pw,
    "plan notes: plan prompt spells out the rule",
)

G = Field()
gen = G.m.general
gen.outbox = []
gen.horn(10, "horn_charge", "test")
cavs = [n for n, w in G.m.wings.items() if w.kind == "cav"]
foots = [n for n, w in G.m.wings.items() if w.kind == "foot"]
sent = {n: m.get("mode") for _, n, m in gen.outbox}
check(
    cavs and all(sent.get(n) == "flank" for n in cavs),
    "charge horn: horse wings get hammer or flank (%s)" % sent,
)
check(
    foots and all(sent.get(n) == "attack" for n in foots),
    "charge horn: the foot wings are still sent attack (%s)" % sent,
)
check(
    all(m.get("mode") in ("flank", "attack") for _, n, m in gen.outbox),
    "charge horn: only modes the wing code knows (%s)"
    % sorted(set(m.get("mode") for _, n, m in gen.outbox)),
)
G = Field()
gen = G.m.general
cw = next(w for w in G.m.wings.values() if w.kind == "cav")
for t in range(2, 10, 2):
    G.step(t)
gen.horn(10, "horn_charge", "test")
for t in range(10, 20, 2):
    G.step(t)
check(
    cw.mode == "flank" and logs(G.tmp, "HAMMER_WAIT") and not [d for d in logs(G.tmp, "HAMMER") if d["a"] == 2],
    "charge horn, far lines: horse waits (mode %s)" % cw.mode,
)
for x in G.hq.world.units.values():
    if x.a == 1 and x.cl == "inf":
        G.u[x.id][0:2] = list(G.fr.pt(G.m.form.slot.get(x.id, (0, 0))[0] if x.id in G.m.form.slot else 0, 200))
P0 = G.m.wings["left"].front[0].id
G.u[HAST][0:2] = list(G.fr.pt(G.m.form.slot[P0][0], 200))
for t in range(20, 60, 2):
    G.step(t)
check(
    [d for d in logs(G.tmp, "HAMMER") if d["a"] == 2],
    "charge horn, lines within 250 m: horse rides round",
)
att = [
    o
    for o in orders_of(G.tmp, 2)
    if o.get("u") in [x.id for x in cw.units]
    and o["v"] == "at"
    and G.hq.world.units.get(o.get("t")) is not None
    and G.hq.world.units[o["t"]].cl == "inf"
]
check(not att, "charge horn: no charge at unheld enemy foot (%d)" % len(att))
G = Field()
rgen = G.r.general
rgen.outbox = []
rgen.horn(10, "horn_charge", "test")
rc = [n for n, w in G.r.wings.items() if w.kind == "cav"]
rs = {n: m.get("mode") for _, n, m in rgen.outbox}
check(
    rc and all(rs.get(n) == "flank" for n in rc),
    "charge horn, Rome: horse wings get flank (%s, %s)" % (rs, rc),
)
check(not logs(G.tmp, "WING_ERROR"), "no wing errors in the commander tests")

print("%d of %d checks failed" % (len(FAILS), CHECKS[0]) if FAILS else "%d checks, all pass" % CHECKS[0])
sys.exit(1 if FAILS else 0)
