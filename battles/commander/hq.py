#!/usr/bin/env python3
"""Reads the game's battle snapshots, asks each ruler's model for a plan and decisions, and writes unit orders.

Usage: python3 hq.py GAME_IO MODEL TRAITS_JSON RULERS_DIR FACTION_SIDE1 FACTION_SIDE2 [--no-model] [--max-s=N] [--seed=N]

Reads battle_units.txt and battle_snap.txt (written by battle.lua) and battle_expect.txt (written by standalone/expect.py,
copied in by run.sh), and writes battle_orders_a1.txt and battle_orders_a2.txt. The model runs in a thread and never blocks the loop. Logs: hq_log.jsonl, hq_orders.txt, battle_pos.txt.
"""

import json
import os
import random
import sys
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from hq_core import (
    FOOT,
    Order,
    World,
    atomic_write,
    dist,
    parse_expect,
    parse_snap,
    parse_units,
    read_text,
)
from hq_wings import CULTURE, CavWing, Formation, FootWing, GuardWing, ReserveWing, SkirmishWing, Traits, culture_of
from hq_general import General, OllamaModel, default_plan
from hq_drill import FormDrill
import personas

ORDER_TTL_S = 12.0  # order lifetime, game time
WINDOW_MAX = 400
HEARTBEAT_WALL_S = 2.0
STALE_WALL_S = 10.0
PLAN_WAIT_WALL_S = 480.0  # both plans come from one model, one after the other
DECISION_WAIT_WALL_S = 300.0

PA_OFF_N = 3  # units of one side whose planner fight failed before the whole side attacks directly


class Staff:

    def __init__(self, hq, a, faction, traits, persona, model, rng):
        self.hq, self.a, self.faction = hq, a, faction
        self.world = hq.world
        self.culture = culture_of(faction)
        self.doc = CULTURE[self.culture]
        self.traits = traits or {}
        self.order_of_battle = Order(self.world, a)
        self.plan = default_plan(self.culture, self.traits)
        self.form = Formation(self.order_of_battle, self.doc, self.plan)
        self.rng = rng
        self.wings = {}
        ob = self.order_of_battle
        risk = self.traits.get("risk", 5)
        if (
            self.doc["second"] == "flanks"
            and "centre" in ob.wings
            and ob.wings["centre"]["second"]
            and "left" in ob.wings
            and "right" in ob.wings
        ):
            for k, u in enumerate(ob.wings["centre"]["second"]):
                ob.wings["left" if k % 2 == 0 else "right"]["second"].append(u)
            ob.wings["centre"]["second"] = []
            self.form = Formation(ob, self.doc, self.plan)
        for name, w in ob.wings.items():
            self.wings[name] = FootWing(self, name, w["front"], w["second"], Traits(self.culture, rng, risk))
        for side, us in ob.cav.items():
            if us:
                self.wings["cav_" + side] = CavWing(self, side, us, Traits(self.culture, rng, risk))
        if ob.msl:
            self.wings["skirmishers"] = SkirmishWing(self, ob.msl, Traits(self.culture, rng, risk))
        if ob.reserve:
            self.wings["reserve"] = ReserveWing(self, ob.reserve, Traits(self.culture, rng, risk))
        if ob.general:
            self.wings["guard"] = GuardWing(self, ob.general, Traits(self.culture, rng, risk))
        k = 0
        for w in self.wings.values():
            w.next_t = 0.7 * k
            k += 1
        self.general = General(self, persona, self.traits, self.culture, model)
        self.n = 0
        self.drill = FormDrill(self)
        self.window = []
        self.last_sent = {}
        self.counts = {}
        self.placed_n = None
        self.go_sent = False
        self.planned = False
        self.pa_failed = set()
        self.pa_off = False
        self.last_pa = {}
        self.last_direct = {}
        self.line_main = self.plan.get("main_effort", "centre")
        self.log(
            0,
            "STAFF",
            faction=faction,
            culture=self.culture,
            traits=self.traits,
            wings={
                n: {"units": [u.id for u in w.units], "traits": w.traits.as_dict(), "kind": w.kind}
                for n, w in self.wings.items()
            },
            general=ob.general.id if ob.general else None,
        )

    def log(self, t, ev, **kw):
        self.hq.log(t, self.a, ev, **kw)

    def report(self, t, wing, what, **kw):
        self.general.receive_report(t, wing, what, kw.get("detail", ""), kw.get("men"), kw.get("men0"))

    def order_names(self):
        f = self.form.frame
        foot = [n for n, w in self.wings.items() if w.kind == "foot"]
        return sorted(
            foot, key=lambda n: min(f.sd(u.pos)[0] for u in self.wings[n].front) if self.wings[n].front else 0
        )

    def foot_names_in_order(self):
        return [n for n in ("left", "centre", "right") if n in self.wings]

    def wline(self, wing):
        if wing.kind == "foot":
            return wing.line_d
        if wing.kind == "msl":
            ls = [w.line_d for w in self.wings.values() if w.kind == "foot"]
            return max(ls) if ls else 0.0
        if wing.kind == "cav":
            names = self.foot_names_in_order()
            if names:
                return self.wings[names[0] if wing.name == "left" else names[-1]].line_d
        return self.mean_line()

    MOVING = ("advance", "attack", "pursue")

    def line_leader(self):
        w = self.wings.get(self.line_main)
        if w and w.kind == "foot" and any(u.standing for u in w.front):
            return w
        foot = [x for x in self.wings.values() if x.kind == "foot" and any(u.standing for u in x.front)]
        return max(foot, key=lambda x: sum(1 for u in x.front if u.standing)) if foot else None

    def follows(self, w, lw):
        if lw is None or w is lw or w.kind != "foot" or lw.mode == "fall_back" or w.mode == "fall_back":
            return False
        if any(u.contact for u in lw.front if u.standing) or any(u.contact for u in w.front if u.standing):
            return False
        if w.refused:
            return lw.mode in self.MOVING or lw.mode == "hold"
        return (w.mode in self.MOVING) == (lw.mode in self.MOVING) and (w.mode in self.MOVING or w.mode == "hold")

    def line_lag(self, w):
        if w is not self.line_leader():
            return w.lag()
        return max([w.lag()] + [x.lag() for x in self.wings.values() if x.kind == "foot" and self.follows(x, w)])

    def mean_line(self):
        ls = [w.line_d for w in self.wings.values() if w.kind == "foot"]
        return sum(ls) / len(ls) if ls else 0.0

    def foot_fixed(self):
        f = [u for w in self.wings.values() if w.kind == "foot" for u in w.front if u.standing]
        return len(f) > 0 and sum(1 for u in f if u.contact) >= max(2, len(f) // 2)

    def any_contact(self):
        return any(u.contact for u in self.world.side(self.a, True) if u.cl == FOOT)

    def take_plan(self, t, plan, src):
        self.plan = plan
        self.general.plan = plan
        self.general.plan_src = src
        self.form = Formation(self.order_of_battle, self.doc, plan)
        g = self.wings.get("guard")
        if g:
            g.place = plan.get("general_place", "rear")
            if g.place.startswith("lead_cavalry"):
                side = g.place.split("_")[-1]
                cw = self.wings.get("cav_" + side)
                if cw and g.units[0] not in cw.units:
                    cw.units.append(g.units[0])
        main = plan.get("main_effort", "centre")
        if main not in self.wings:
            main = next((n for n in ("centre", "left", "right") if n in self.wings), main)
        lm = plan.get(main, "advance")
        if lm == "refuse":
            lm = "hold"
        moving = lm in ("advance", "attack")
        fixed = {}
        for name in ("left", "centre", "right"):
            w = self.wings.get(name)
            if w:
                m = plan.get(name, "advance")
                if name == main and m == "refuse":
                    fixed[name] = (m, "hold")
                    m = "hold"
                elif name != main and m == "hold" and moving:
                    fixed[name] = (m, "advance")
                    m = "advance"
                elif name != main and m in ("advance", "attack") and not moving:
                    fixed[name] = (m, "hold")
                    m = "hold"
                w.refused = m == "refuse"
                w.mode = "hold" if m == "refuse" else m
                w.pace = (
                    plan.get("pace", "steady")
                    if name == main
                    else ("steady" if plan.get("pace") != "cautious" else "cautious")
                )
                if m == "refuse":
                    w.line_d = -40.0
                w.order_from = {"src": "ruler:plan"}
        self.line_main = main
        self.general.plan_wings = {
            name: ("refuse" if self.wings[name].refused else self.wings[name].mode)
            for name in ("left", "centre", "right")
            if name in self.wings
        }
        self.general.plan_notes = [self.fixed_words(name, ch, became, main, lm) for name, (ch, became) in fixed.items()]
        if fixed:
            self.log(
                t,
                "PLAN_FIXED",
                main_effort=main,
                line=lm,
                changed={k: "%s -> %s" % v for k, v in fixed.items()},
                why="the foot line moves with the main effort",
                told_to_ruler=self.general.plan_notes,
            )
        for side in ("left", "right"):
            w = self.wings.get("cav_" + side)
            if w:
                w.mode = plan.get("cavalry_" + side, "screen")
                w.order_from = {"src": "ruler:plan"}
        r = self.wings.get("reserve")
        if r:
            r.mode = "follow"
            r.order_from = {"src": "ruler:plan"}
        self.planned = True
        self.log(t, "PLAN_TAKEN", src=src, plan={k: v for k, v in plan.items() if not k.startswith("_")})

    @staticmethod
    def fixed_words(name, chosen, became, main, line):
        if name == main:
            return "Your %s wing is your main effort and cannot refuse; it holds, and so does the whole line." % name
        return "Your %s wing, which you set to %s, %s with the line, because your main effort (%s) %s." % (
            name,
            chosen,
            "advances" if became == "advance" else "holds",
            main,
            "advances" if line in ("advance", "attack") else "holds",
        )

    def pa_failed_mark(self, t, uid, why):
        if uid in self.pa_failed:
            return
        self.pa_failed.add(uid)
        self.log(t, "PA_FAILED", unit=uid, why=why, failed=len(self.pa_failed))
        if len(self.pa_failed) >= PA_OFF_N and not self.pa_off:
            self.pa_off = True
            self.log(
                t,
                "PA_OFF",
                units=sorted(self.pa_failed),
                why="%d planner fights failed" % PA_OFF_N,
            )

    def check_pa(self, t):
        for uid, (n, tg, ts) in list(self.last_pa.items()):
            if uid in self.pa_failed or self.last_direct.get(uid, 0) > n:
                continue
            u = self.world.units.get(uid)
            if u and u.standing and u.o >= n and not u.inpl:
                self.pa_failed_mark(t, uid, "the game took order %d (pa) and the unit is not in its planner" % n)

    # verbs: mv move, at attack, pa attack through the unit's own engine planner, hl halt, wd withdraw,
    # bh behaviour, fm formation ability, tp place during deployment
    def order(self, u, verb, why="", force=False, **kw):
        if verb == "pa" and (self.pa_off or u.id in self.pa_failed or u.fm % 2 == 1):
            verb = "at"
            why = why + " [direct: %s]" % (
                "pa off for this side"
                if self.pa_off
                else ("planner failed" if u.id in self.pa_failed else "in formation")
            )
        key = (verb, kw.get("t"), kw.get("b"), kw.get("on"))
        last = self.last_sent.get(u.id)
        if not force and last and last[1] == verb and last[2] == key and self.world.t - last[3] < 15:
            return False
        ok = self._emit(u, verb, key, why, kw)
        if ok and verb == "pa":
            self.last_pa[u.id] = (self.n, kw.get("t"), self.world.t)
        elif ok and verb in ("at", "hl", "wd"):
            self.last_direct[u.id] = self.n
        return ok

    def move(self, u, p, deg, run, why="", force=False, slack=0.0):
        p = (round(p[0], 1), round(p[1], 1))
        if run and u.fm % 2 == 1:
            run = False
        last = self.last_sent.get(u.id)
        if not force and last and last[1] == "mv":
            lp, ld, lr = last[2][1], last[2][2], last[2][3]
            turn = abs(((ld - deg + 180) % 360) - 180)
            age = self.world.t - last[3]
            if dist(lp, p) < max(6.0, slack) and turn < 8 + slack / 2 and lr == run and age < 20 + slack:
                return False
            if dist(lp, p) < 20.0 and dist(u.pos, lp) > 10.0 and turn < 15 and lr == run and age < 25:
                return False
        if not force and not run and dist(u.pos, p) < 4.0 and last and last[1] == "mv":
            return False
        ok = self._emit(
            u,
            "mv",
            ("mv", p, round(deg % 360, 1), bool(run)),
            why,
            {"x": p[0], "z": p[1], "d": round(deg % 360, 1), "w": round(u.w, 1), "r": 1 if run else 0},
        )
        if ok:
            self.last_direct[u.id] = self.n
        return ok

    def _emit(self, u, verb, key, why, kw):
        if self.world.ph != "battle" and verb != "tp":
            return False
        if not u.standing or self.hq.quiet:
            return False
        self.n += 1
        o = {"n": self.n, "v": verb, "u": u.id, "e": round(self.world.t + ORDER_TTL_S, 1)}
        o.update(kw)
        self.window.append(o)
        self.last_sent[u.id] = (self.n, verb, key, self.world.t)
        src = self.current_src(u)
        self.counts[src] = self.counts.get(src, 0) + 1
        self.hq.order_log(self.world.t, self.a, o, why, src)
        return True

    def current_src(self, u):
        for w in self.wings.values():
            if u in w.units:
                of = (w.order_from or {}).get("src", "doctrine")
                return "%s:%s|%s" % (w.kind, w.name, of)
        return "other"

    def place_army(self, t):
        n0 = self.n
        fr = self.form.frame
        for uid, (s, d) in self.form.slot.items():
            u = self.world.units[uid]
            p = fr.pt(s, d)
            self.n += 1
            o = {
                "n": self.n,
                "v": "tp",
                "u": uid,
                "x": round(p[0], 1),
                "z": round(p[1], 1),
                "d": round(fr.deg(), 1),
                "w": round(u.w, 1),
            }
            self.window.append(o)
            self.hq.order_log(t, self.a, o, "placed by the plan (%s)" % self.plan.get("say", ""), "ruler:plan")
            self.counts["ruler:plan(placing)"] = self.counts.get("ruler:plan(placing)", 0) + 1
        self.placed_n = self.n
        self.log(t, "PLACED", units=self.n - n0)

    def acked(self, last):
        self.window = [o for o in self.window if o["n"] > last]
        if len(self.window) > WINDOW_MAX:
            self.window = self.window[-WINDOW_MAX:]
        for uid, (n, verb, key, ts) in list(self.last_sent.items()):
            u = self.world.units.get(uid)
            if u and last >= n and u.o < n:
                self.last_sent.pop(uid, None)

    def tick(self, t):
        g = self.general
        self.check_pa(t)
        g.deliver(t)
        g.look(t)
        g.check_still(t)
        g.timeout(t, DECISION_WAIT_WALL_S)
        g.maybe_ask(t)
        g.rule_decision(t)
        for name, w in self.wings.items():
            if t >= w.next_t:
                w.next_t = t + w.every
                try:
                    w.tick(t)
                except Exception as e:
                    self.log(t, "WING_ERROR", wing=name, error=repr(e), where=traceback.format_exc().splitlines()[-3:])
        try:
            self.drill.tick(t)
        except Exception as e:
            self.log(t, "WING_ERROR", wing="drill", error=repr(e), where=traceback.format_exc().splitlines()[-3:])


class HQ:
    def __init__(
        self, gio, model, traits, personas, factions, seed=None, clock=time.monotonic
    ):
        self.gio = gio
        self.model = model
        self.traits = traits
        self.personas = personas
        self.factions = factions
        self.clock = clock
        self.seed = seed if seed is not None else int(time.time()) % 100000
        self.run_no = str(1000 + (self.seed * 7919) % 899000)
        self.rng = random.Random(self.seed)
        self.logf = open(os.path.join(gio, "hq_log.jsonl"), "a", encoding="utf-8")
        self.ordf = open(os.path.join(gio, "hq_orders.txt"), "a", encoding="utf-8")
        self.posf = open(os.path.join(gio, "battle_pos.txt"), "a", encoding="utf-8")
        self.world = None
        self.staffs = {}
        self.seq = {1: 0, 2: 0}
        self.last_write = {1: -99.0, 2: -99.0}
        self.last_seq = None
        self.last_snap_wall = None
        self.quiet = False
        self.ended_wall = None
        self.broken_said = False
        self.pos_t = -99.0
        self.log(0, 0, "HQ_START", run=self.run_no, seed=self.seed, factions=factions, traits=traits)

    def log(self, t, a, ev, **kw):
        d = {"t": round(t, 1), "a": a, "ev": ev}
        d.update(kw)
        self.logf.write(json.dumps(d, default=str) + "\n")
        self.logf.flush()

    def order_log(self, t, a, o, why, src):
        self.ordf.write(
            "%.1f a=%d n=%d %s %s %s | %s | %s\n"
            % (
                t,
                a,
                o["n"],
                o["v"],
                o["u"],
                json.dumps({k: v for k, v in o.items() if k not in ("n", "v", "u")}),
                src,
                why,
            )
        )
        self.ordf.flush()
        self.log(t, a, "UNIT_ORDER", n=o["n"], v=o["v"], u=o["u"], src=src, why=why)

    def write_orders(self, a, force=False):
        st = self.staffs.get(a)
        now = self.clock()
        if not force and now - self.last_write[a] < 0.4:
            return
        self.seq[a] += 1
        lines = ["ORDERS a=%d run=%s seq=%d" % (a, self.run_no, self.seq[a])]
        for o in (st.window if st else []):
            lines.append(
                "O|"
                + "|".join(
                    "%s=%s" % (k, o[k]) for k in ("n", "v", "u", "e", "x", "z", "d", "w", "r", "t", "b", "on") if k in o
                )
            )
        lines.append("END %d" % self.seq[a])
        atomic_write(os.path.join(self.gio, "battle_orders_a%d.txt" % a), "\n".join(lines) + "\n")
        self.last_write[a] = now

    def setup(self, snap):
        units = parse_units(read_text(os.path.join(self.gio, "battle_units.txt")))
        if not units:
            return False
        expect = parse_expect(read_text(os.path.join(self.gio, "battle_expect.txt")))
        self.world = World(units, expect)
        self.world.update(snap)
        for a in (1, 2):
            if self.world.side(a):
                self.staffs[a] = Staff(
                    self, a, self.factions[a], self.traits.get(a), self.personas.get(a, ""), self.model, self.rng
                )
        self.log(snap["t"], 0, "SETUP", units=len(units), sides=list(self.staffs))
        for a, st in self.staffs.items():
            if self.model is None:
                st.take_plan(snap["t"], default_plan(st.culture, st.traits), "default (no model)")
            else:
                st.general.ask_plan(snap["t"])
        return True

    def step(self):
        now = self.clock()
        snap = parse_snap(read_text(os.path.join(self.gio, "battle_snap.txt")))
        fresh = snap is not None and snap["seq"] != self.last_seq
        if fresh:
            self.last_seq = snap["seq"]
            self.last_snap_wall = now
        if self.model is not None:
            for rid, result, secs in self.model.poll(self.world.t if self.world else 0.0):
                for st in self.staffs.values():
                    st.general.answer(self.world.t if self.world else 0.0, rid, result, secs)
        if fresh:
            if self.world is None:
                if not self.setup(snap):
                    return True
            else:
                self.world.update(snap)
            t = snap["t"]
            for a, st in self.staffs.items():
                side = snap["sides"].get(a)
                if side and side.get("run") == self.run_no:
                    st.acked(side["last"])
            if snap["ph"] == "broken":
                if not self.broken_said:
                    self.broken_said = True
                    self.quiet = True
                    self.log(
                        t,
                        0,
                        "GAME_SIDE_BROKEN",
                        note="game side stopped",
                    )
            elif snap["ph"] == "deploy":
                self.deploy_step(t)
            elif snap["ph"] == "battle":
                for st in self.staffs.values():
                    if not st.planned:
                        st.take_plan(
                            t, default_plan(st.culture, st.traits), "default (the battle began before the plan came)"
                        )
                    if not snap["sides"].get(st.a, {}).get("fb"):
                        st.tick(t)
                if t - self.pos_t >= 4.0:
                    self.pos_t = t
                    self.write_pos(t)
            elif snap["ph"] == "end":
                if self.ended_wall is None:
                    self.ended_wall = now
                    self.summary(t, "battle ended")
        stale = self.last_snap_wall is not None and now - self.last_snap_wall > STALE_WALL_S
        for a in (1, 2):
            if fresh or now - self.last_write[a] >= HEARTBEAT_WALL_S:
                if not stale or now - self.last_write[a] >= HEARTBEAT_WALL_S:
                    self.write_orders(a, force=True)
        if self.ended_wall is not None and now - self.ended_wall > 15:
            return False
        return True

    def deploy_step(self, t):
        for a, st in self.staffs.items():
            g = st.general
            if not st.planned and g.asked and self.clock() - g.asked_wall > PLAN_WAIT_WALL_S:
                g.asked = None
                g.failed(t, "plan", "no plan in %.0f s" % PLAN_WAIT_WALL_S, PLAN_WAIT_WALL_S)
            if st.planned and st.placed_n is None:
                st.place_army(t)
        if all(st.placed_n is not None for st in self.staffs.values()) and 1 in self.staffs:
            snap = self.world.snap
            done = all(
                snap["sides"].get(a, {}).get("run") == self.run_no and snap["sides"][a]["last"] >= st.placed_n
                for a, st in self.staffs.items()
            )
            st1 = self.staffs[1]
            if done and not st1.go_sent:
                st1.go_sent = True
                st1.n += 1
                st1.window.append({"n": st1.n, "v": "go"})
                self.log(t, 1, "GO", note="both armies placed")

    def write_pos(self, t):
        parts = []
        for u in self.world.units.values():
            grp = "-"
            st = self.staffs.get(u.a)
            if st:
                for n, w in st.wings.items():
                    if u in w.units:
                        grp = n
            parts.append(
                "%s:%.0f,%.0f,%d,%s,%s,%.0f,%.1f"
                % (u.id, u.pos[0], u.pos[1], u.men, "o" if u.st == 0 else "x", grp, u.face, u.y)
            )
        self.posf.write("%.0f %s\n" % (self.world.clk, " ".join(parts)))
        self.posf.flush()

    def summary(self, t, why):
        out = {"why": why, "t": t, "run": self.run_no, "seed": self.seed, "sides": {}}
        for a, st in self.staffs.items():
            g = st.general
            out["sides"][a] = {
                "faction": st.faction,
                "plan_src": g.plan_src,
                "plan": {k: v for k, v in (st.plan or {}).items() if not k.startswith("_")},
                "decisions": [(round(x, 1), d, s) for x, d, s in g.decisions],
                "asked": g.n_asked,
                "rule_mode": g.rule_mode,
                "orders_by_source": st.counts,
                "men_left": sum(u.men for u in self.world.side(a, True)),
                "men0": sum(u.men0 for u in self.world.units.values() if u.a == a),
            }
        self.log(t, 0, "SUMMARY", summary=out)


def load_personas(rulers_dir, f1, f2):
    try:
        return {1: personas.persona(rulers_dir, f1, f2), 2: personas.persona(rulers_dir, f2, f1)}
    except Exception as e:
        print("personas: %s (plain ones used)" % e, file=sys.stderr)
        return {1: "You command the army of %s." % f1, 2: "You command the army of %s." % f2}


def main(argv):
    if len(argv) < 6:
        print(__doc__)
        return 2
    gio, model_name, traits_json, rulers_dir, f1, f2 = argv[:6]
    opts = dict(a.split("=", 1) if "=" in a else (a, "1") for a in argv[6:])
    t = json.load(open(traits_json))
    traits = {1: t.get(f1, {}), 2: t.get(f2, {})}
    persona_texts = load_personas(rulers_dir, f1, f2)
    model = None if "--no-model" in opts else OllamaModel(model_name)
    seed = int(opts["--seed"]) if "--seed" in opts else None
    hq = HQ(gio, model, traits, persona_texts, {1: f1, 2: f2}, seed=seed)
    print(
        json.dumps(
            {"run": hq.run_no, "seed": hq.seed, "model": None if model is None else model_name, "pid": os.getpid()}
        ),
        flush=True,
    )
    max_s = float(opts.get("--max-s", "7200"))
    t0 = time.monotonic()
    while time.monotonic() - t0 < max_s:
        if not hq.step():
            break
        time.sleep(0.25)
    if hq.world and hq.ended_wall is None:
        hq.summary(hq.world.t, "headquarters stopped")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
