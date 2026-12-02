"""The general of each side: asks the ruler's model for a plan and for decisions, and checks the answers."""

import json
import os
import queue
import threading
import time
import urllib.request

from hq_core import CAV, FOOT, MSL, dist

RIDER_MS = 6.0  # galloping messenger over 1-2 km [m/s]
TAKE_IN_S = 5.0  # to find the officer and give the message
HORN_S = 3.0
SIGHT_M = 1000.0  # formed bodies seen from horseback
DETAIL_M = 500.0  # close enough to see soldiers falling or fleeing
# the model is asked for a new decision when the army has stood still this long with no enemy near
STILL_ASK_S = 180.0
STILL_NEAR_M = 300.0  # no enemy seen within this distance of any of our standing units
STILL_MOVE_M = 10.0  # a unit that moved less than this is standing still
STILL_SHARE = 0.75  # share of our units, not counting the general's

PLAN_FIELDS = {
    "main_effort": ["left", "centre", "right"],
    "left": ["advance", "hold", "attack", "refuse"],
    "centre": ["advance", "hold", "attack", "refuse"],
    "right": ["advance", "hold", "attack", "refuse"],
    "pace": ["steady", "press", "cautious"],
    "cavalry_left": ["screen", "flank"],
    "cavalry_right": ["screen", "flank"],
    "cavalry_mass": ["split", "left", "right"],
    "reserve": ["follow", "hold"],
    "general_place": ["rear", "centre", "left", "right", "lead_cavalry_left", "lead_cavalry_right"],
}
CONTINGENCIES = {
    "reserve_to_breaking_wing": "if a wing of our foot is breaking, the reserve goes in there",
    "advance_all_if_enemy_breaks": "if the enemy line breaks in two places, the horn sounds the advance for all",
    "cavalry_hammer_when_fixed": "when our foot holds the enemy front, our horse rides round and strikes their side or rear",
    "refuse_flank_if_turned": "if enemy horse gets round one of our flanks, the reserve covers that flank",
    "retreat_if_lost_half": "if half our army is lost, the horn sounds the retreat",
}
DECISIONS = [
    "none",
    "commit_reserve",
    "horn_advance",
    "horn_halt",
    "horn_charge",
    "horn_retreat",
    "change_main_effort",
    "move_general",
    "join_fight",
    "cavalry_flank",
]
WHERE = ["left", "centre", "right", "rear"]
MOVE_GENERAL_WORDS = (
    "move_general (where: left, centre, right or rear; this moves only your own bodyguard, the one unit you ride with, "
    "to stand behind that wing; it sends no other troops anywhere%s)"
)
JOIN_FIGHT_WORDS = (
    "join_fight (your bodyguard unit, the one you ride with, rides into the nearest fight; no other troops move)"
)


def band(v):
    v = 5 if v is None else float(v)
    return 0 if v <= 3 else (1 if v <= 6 else 2)


def default_plan(culture, traits):
    risk = band(traits.get("risk"))
    p = {
        "main_effort": "centre",
        "left": "advance",
        "centre": "advance",
        "right": "advance",
        "pace": ["cautious", "steady", "press"][risk],
        "cavalry_left": "screen",
        "cavalry_right": "screen",
        "cavalry_mass": "split",
        "reserve": "follow",
        "general_place": "rear",
        "contingencies": [
            "reserve_to_breaking_wing",
            "refuse_flank_if_turned",
            "advance_all_if_enemy_breaks",
            "retreat_if_lost_half",
        ],
        "say": "By the doctrine of our fathers.",
    }
    if culture == "macedon":
        p.update(
            {
                "main_effort": "right",
                "cavalry_mass": "right",
                "general_place": "lead_cavalry_right" if risk == 2 else "right",
                "contingencies": [
                    "cavalry_hammer_when_fixed",
                    "reserve_to_breaking_wing",
                    "advance_all_if_enemy_breaks",
                    "retreat_if_lost_half",
                ],
            }
        )
    return p


def plan_schema():
    props = {k: {"type": "string", "enum": v} for k, v in PLAN_FIELDS.items()}
    props["contingencies"] = {"type": "array", "maxItems": 4, "items": {"type": "string", "enum": list(CONTINGENCIES)}}
    props["say"] = {"type": "string", "maxLength": 120}
    return {"type": "object", "required": list(PLAN_FIELDS) + ["contingencies", "say"], "properties": props}


def decision_schema(drop=()):
    return {
        "type": "object",
        "required": ["decision", "where", "say"],
        "properties": {
            "decision": {"type": "string", "enum": [d for d in DECISIONS if d not in drop]},
            "where": {"type": "string", "enum": WHERE},
            "say": {"type": "string", "maxLength": 120},
        },
    }


def parse_json(text):
    if not isinstance(text, str):
        raise ValueError("not text")
    i, j = text.find("{"), text.rfind("}")
    if i < 0 or j <= i:
        raise ValueError("no JSON object")
    obj = json.loads(text[i : j + 1])
    if not isinstance(obj, dict):
        raise ValueError("not an object")
    return obj


def parse_plan(text, fallback):
    obj = parse_json(text)
    p, bad = dict(fallback), []
    for k, allowed in PLAN_FIELDS.items():
        v = obj.get(k)
        if v in allowed:
            p[k] = v
        else:
            bad.append(k)
    cs = [c for c in (obj.get("contingencies") or []) if c in CONTINGENCIES][:4]
    p["contingencies"] = cs
    p["say"] = str(obj.get("say") or "")[:120]
    if len(bad) > 4:
        raise ValueError("too few usable fields: %s" % ",".join(bad))
    p["_bad"] = bad
    return p


def parse_decision(text):
    obj = parse_json(text)
    d = obj.get("decision")
    if d not in DECISIONS:
        raise ValueError("unknown decision %r" % d)
    w = obj.get("where") if obj.get("where") in WHERE else "centre"
    return {"decision": d, "where": w, "say": str(obj.get("say") or "")[:120]}


SYSTEM = (
    "You are the commander of an army in a battle of the ancient world. Answer with one JSON object only, as asked."
)


class OllamaModel:
    def __init__(self, model, url=None, timeout=300):
        self.model, self.timeout = model, timeout
        self.url = url or (os.environ.get("OLLAMA_URL") or "http://localhost:11434").rstrip("/") + "/api/chat"
        self.q = queue.Queue()
        self.busy = False
        self.waiting = []

    def submit(self, req, now):
        self.waiting.append(req)
        self._next()

    def _next(self):
        if self.busy or not self.waiting:
            return
        req = self.waiting.pop(0)
        self.busy = True
        t0 = time.monotonic()

        def work():
            body = json.dumps(
                {
                    "model": self.model,
                    "stream": False,
                    "format": req["schema"],
                    "options": {"temperature": 0.7},
                    "messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": req["prompt"]}],
                }
            ).encode()
            try:
                r = urllib.request.urlopen(
                    urllib.request.Request(self.url, body, {"Content-Type": "application/json"}), timeout=self.timeout
                )
                self.q.put((req["id"], json.loads(r.read())["message"]["content"], time.monotonic() - t0))
            except Exception as e:
                self.q.put((req["id"], e, time.monotonic() - t0))

        threading.Thread(target=work, daemon=True).start()

    def poll(self, now):
        out = []
        while not self.q.empty():
            out.append(self.q.get())
            self.busy = False
        self._next()
        return out


class General:
    def __init__(self, staff, persona, traits, culture, model):
        self.staff = staff
        self.persona = persona
        self.traits = traits or {}
        self.culture = culture
        self.model = model
        self.plan = None
        self.plan_src = None
        self.inbox = []
        self.outbox = []
        self.known = {}
        self.status = {}
        self.lost_said = False
        self.history = []
        self.seen = {}
        self.asked = None
        self.n_asked = 0
        self.last_ask_t = -999.0
        self.fails = 0
        self.rule_mode = model is None
        self.fired = set()
        self.wanted = []
        self.decisions = []
        self.interval = [120.0, 180.0, 240.0][band(self.traits.get("patience"))]
        self.retreat_at = [0.40, 0.50, 0.65][band(self.traits.get("risk"))]
        self.still_since = None
        self.still_ref = {}
        self.plan_wings = None
        self.plan_notes = []

    def pos(self):
        g = self.staff.order_of_battle.general
        if g and g.standing:
            return g.pos
        return self.staff.form.frame.pt(0, self.staff.mean_line() - 150)

    def alive(self):
        g = self.staff.order_of_battle.general
        return g is None or g.standing

    def delay(self, p):
        return TAKE_IN_S + dist(self.pos(), p) / RIDER_MS if p else TAKE_IN_S

    def receive_report(self, t, wing, what, detail, men=None, men0=None):
        p = wing.centre()
        arrive = t + self.delay(p)
        self.inbox.append(
            (arrive, {"t": t, "wing": wing.name, "what": what, "detail": detail, "men": men, "men0": men0})
        )
        self.staff.log(t, "REPORT_SENT", wing=wing.name, what=what, detail=detail, arrives=round(arrive, 1))

    def send(self, t, wing_name, msg, horn=False, src="ruler"):
        wing = self.staff.wings.get(wing_name)
        if not wing:
            return
        if all(u.st == 2 for u in wing.units):
            self.staff.log(
                t, "ORDER_NOT_SENT", wing=wing_name, msg=dict(msg, src=src), why="every unit of that wing is gone"
            )
            return
        d = HORN_S if horn else self.delay(wing.centre())
        msg = dict(msg, src=src, sent=round(t, 1))
        self.outbox.append((t + d, wing_name, msg))
        self.staff.log(t, "ORDER_SENT", wing=wing_name, msg=msg, horn=horn, arrives=round(t + d, 1))

    def horn(self, t, signal, src):
        modes = {"horn_advance": "advance", "horn_halt": "hold", "horn_charge": "attack", "horn_retreat": "fall_back"}
        mode = modes[signal]
        for name, w in self.staff.wings.items():
            if w.kind == "foot":
                self.send(t, name, {"mode": mode}, horn=True, src=src)
            elif w.kind == "cav" and signal == "horn_charge":
                self.send(t, name, {"mode": "flank"}, horn=True, src=src)
            elif signal == "horn_retreat" and w.kind in ("cav", "reserve", "msl"):
                self.send(t, name, {"mode": "fall_back"}, horn=True, src=src)
        self.staff.log(t, "HORN", signal=signal, src=src)

    def deliver(self, t):
        keep = []
        for arrive, wing_name, msg in self.outbox:
            if arrive <= t:
                w = self.staff.wings.get(wing_name)
                if w:
                    w.take(msg, t)
            else:
                keep.append((arrive, wing_name, msg))
        self.outbox = keep
        keep = []
        for arrive, rep in self.inbox:
            if arrive <= t:
                self.known[rep["wing"]] = rep
                if rep.get("men0"):
                    self.status[rep["wing"]] = rep
                self.history.append(rep)
                self.history = self.history[-12:]
                self.staff.log(
                    t,
                    "REPORT_IN",
                    sent=rep["t"],
                    wing=rep["wing"],
                    what=rep["what"],
                    detail=rep["detail"],
                    general=self.alive(),
                )
                self.on_report(t, rep)
            else:
                keep.append((arrive, rep))
        self.inbox = keep

    def look(self, t):
        if not self.alive() and not self.lost_said:
            self.lost_said = True
            self.staff.log(
                t,
                "GENERAL_LOST",
                note="general fallen or fled, standing orders only",
            )
        me = self.pos()
        for e in self.staff.world.enemies(self.staff.a):
            if e.vis and dist(e.pos, me) <= SIGHT_M:
                self.seen[e.id] = (t, e.pos, None)
        for e in self.staff.world.units.values():
            if e.a != self.staff.a and e.st == 1 and dist(e.pos, me) <= DETAIL_M:
                self.seen[e.id] = (t, e.pos, True)

    def check_still(self, t):
        w = self.staff.world
        if w.ph != "battle" or not self.staff.planned:
            self.still_since = None
            return
        g = self.staff.order_of_battle.general
        mine = [u for u in w.side(self.staff.a, True) if u is not g]
        foes = w.enemies(self.staff.a)
        if not mine or any(dist(u.pos, e.pos) <= STILL_NEAR_M for u in mine for e in foes if e.standing):
            self.still_since = None
            return
        if self.still_since is None:
            self.still_since, self.still_ref = t, {u.id: u.pos for u in mine}
            return
        moved = sum(1 for u in mine if u.id not in self.still_ref or dist(u.pos, self.still_ref[u.id]) >= STILL_MOVE_M)
        if moved > (1.0 - STILL_SHARE) * len(mine):
            self.still_since, self.still_ref = t, {u.id: u.pos for u in mine}
            return
        if t - self.still_since >= STILL_ASK_S:
            near = min([dist(u.pos, e.pos) for u in mine for e in foes if e.standing] or [0.0])
            why = (
                "your army has stood still for %d minutes and no enemy is within %d m of it (the nearest is %d m away)"
                % (round((t - self.still_since) / 60.0), STILL_NEAR_M, round(near))
            )
            self.wanted.append(why)
            self.staff.log(
                t,
                "STILL_ASK",
                still_s=round(t - self.still_since),
                nearest_enemy_m=round(near),
                standing=len(mine) - moved,
                of=len(mine),
            )
            self.still_since, self.still_ref = t, {u.id: u.pos for u in mine}

    def on_report(self, t, rep):
        cs = (self.plan or {}).get("contingencies", [])
        what, wing = rep["what"], rep["wing"]
        res = self.staff.wings.get("reserve")
        if (
            what in ("breaking", "broken")
            and "reserve_to_breaking_wing" in cs
            and res
            and res.mode not in ("commit", "cover")
            and ("res", "commit") not in self.fired
        ):
            self.fired.add(("res", "commit"))
            self.send(
                t, "reserve", {"mode": "commit", "task": {"wing": wing}}, src="contingency:reserve_to_breaking_wing"
            )
        if (
            what in ("flank_threat", "cav_beaten")
            and "refuse_flank_if_turned" in cs
            and res
            and res.mode not in ("commit", "cover")
            and ("res", "cover") not in self.fired
        ):
            side = wing if wing in ("left", "right") else ("left" if "left" in rep.get("detail", "") else "right")
            self.fired.add(("res", "cover"))
            self.send(t, "reserve", {"mode": "cover", "task": {"side": side}}, src="contingency:refuse_flank_if_turned")
        if what == "enemy_broken" and "advance_all_if_enemy_breaks" in cs and "adv" not in self.fired:
            broken = [r for r in self.known.values() if r["what"] == "enemy_broken"]
            if len(broken) >= 2:
                self.fired.add("adv")
                self.horn(t, "horn_advance", "contingency:advance_all_if_enemy_breaks")
        if what == "contact" and "cavalry_hammer_when_fixed" in cs and "hammer" not in self.fired:
            fixed = [
                r
                for r in self.known.values()
                if r["what"] in ("contact", "status") and ("fighting" in r.get("detail", "") or r["what"] == "contact")
            ]
            if len(fixed) >= 2:
                self.fired.add("hammer")
                side = (self.plan or {}).get("main_effort", "right")
                for name in ("left", "right"):
                    if ("cav_" + name) in self.staff.wings and (side == name or side == "centre"):
                        self.send(t, "cav_" + name, {"mode": "flank"}, src="contingency:cavalry_hammer_when_fixed")
        if "retreat_if_lost_half" in cs and "retreat" not in self.fired and self.own_loss_estimate() >= self.retreat_at:
            self.fired.add("retreat")
            self.horn(t, "horn_retreat", "contingency:retreat_if_lost_half")
        if (
            self.alive()
            and what in ("contact", "breaking", "broken", "enemy_broken", "flank_threat", "cav_beaten")
            and ("ask", what, wing) not in self.fired
        ):
            self.fired.add(("ask", what, wing))
            self.wanted.append("%s reports %s" % (wing, what.replace("_", " ")))

    def reserve_spent(self):
        res = self.staff.wings.get("reserve")
        return res is None or res.mode == "commit" or not any(u.standing for u in res.units)

    def own_loss_estimate(self):
        men = sum(r["men"] for r in self.status.values())
        men0 = sum(r["men0"] for r in self.status.values())
        return 1.0 - men / men0 if men0 else 0.0

    def where_wing(self, where):
        if where in self.staff.wings:
            return where
        foot = [n for n, w in self.staff.wings.items() if w.kind == "foot"]
        if not foot:
            return None
        known = [(r["men"] / r["men0"], n) for n, r in self.status.items() if n in foot]
        return min(known)[1] if known else foot[len(foot) // 2]

    def ask_plan(self, t):
        req = {
            "id": "plan-%d" % self.staff.a,
            "side": self.staff.a,
            "kind": "plan",
            "culture": self.culture,
            "traits": self.traits,
            "schema": plan_schema(),
            "prompt": self.plan_prompt(),
            "n": 0,
        }
        self.asked = req
        self.asked_wall = self.staff.hq.clock()
        self.model.submit(req, t)
        self.staff.log(t, "ASK", kind="plan", prompt_words=len(req["prompt"].split()))

    def maybe_ask(self, t):
        if self.rule_mode or self.asked or not self.alive():
            return
        if t - self.last_ask_t < 60:
            return
        why = None
        if self.wanted:
            why = "; ".join(self.wanted[-3:])
            self.wanted = []
        elif t - self.last_ask_t >= self.interval and self.staff.world.clk > 60:
            why = "a moment to look over the field"
        if not why:
            return
        self.n_asked += 1
        req = {
            "id": "dec-%d-%d" % (self.staff.a, self.n_asked),
            "side": self.staff.a,
            "kind": "decision",
            "culture": self.culture,
            "traits": self.traits,
            "schema": decision_schema(("commit_reserve",) if self.reserve_spent() else ()),
            "prompt": self.decision_prompt(t, why),
            "n": self.n_asked,
        }
        self.asked = req
        self.asked_wall = self.staff.hq.clock()
        self.last_ask_t = t
        self.model.submit(req, t)
        self.staff.log(
            t,
            "ASK",
            kind="decision",
            why=why,
            n=self.n_asked,
            prompt_words=len(req["prompt"].split()),
            plan_changes_told=len(self.plan_notes),
        )

    def answer(self, t, rid, result, secs):
        if not self.asked or rid != self.asked["id"]:
            return
        kind = self.asked["kind"]
        self.asked = None
        if isinstance(result, Exception):
            return self.failed(t, kind, "model error: %s" % result, secs)
        try:
            if kind == "plan":
                p = parse_plan(result, default_plan(self.culture, self.traits))
                self.staff.log(t, "PLAN", src="model", plan=p, secs=round(secs, 1))
                self.staff.take_plan(t, p, "model")
            else:
                d = parse_decision(result)
                self.staff.log(t, "DECISION", src="model", decision=d, secs=round(secs, 1), n=self.n_asked)
                self.act(t, d, "ruler:decision")
            self.fails = 0
        except (ValueError, KeyError, TypeError) as e:
            self.failed(t, kind, "bad answer: %s" % e, secs, raw=str(result)[:300])

    def failed(self, t, kind, why, secs, raw=None):
        self.fails += 1
        self.staff.log(t, "MODEL_FAIL", kind=kind, why=why, secs=round(secs, 1), raw=raw, fails=self.fails)
        if kind == "plan":
            self.staff.take_plan(t, default_plan(self.culture, self.traits), "default (model failed)")
        if self.fails >= 2:
            self.rule_mode = True
            self.staff.log(t, "RULE_MODE", why="two model failures in a row")

    def timeout(self, t, wall_limit):
        if self.asked and self.staff.hq.clock() - self.asked_wall > wall_limit:
            kind = self.asked["kind"]
            self.asked = None
            self.failed(t, kind, "no answer in %.0f s" % wall_limit, wall_limit)

    def rule_decision(self, t):
        if not self.rule_mode:
            return
        for r in list(self.known.values()):
            if r["what"] in ("breaking", "broken") and ("res", "commit") not in self.fired:
                self.fired.add(("res", "commit"))
                self.act(t, {"decision": "commit_reserve", "where": r["wing"], "say": "(rules)"}, "ruler:rules")

    def act(self, t, d, src):
        self.decisions.append((t, d, src))
        dec, where = d["decision"], d["where"]
        if dec == "none":
            return
        if dec.startswith("horn_"):
            return self.horn(t, dec, src)
        if dec == "commit_reserve":
            if self.reserve_spent():
                res = self.staff.wings.get("reserve")
                self.staff.log(
                    t,
                    "DECISION_IGNORED",
                    decision=dec,
                    where=where,
                    src=src,
                    why="the reserve is already committed%s"
                    % ((" to the %s" % (res.task or {}).get("wing")) if res and res.task else " or gone"),
                )
                return
            target = self.where_wing(where)
            if target:
                self.send(t, "reserve", {"mode": "commit", "task": {"wing": target}}, src=src)
            return
        if dec == "change_main_effort":
            target = self.where_wing(where)
            for name, w in self.staff.wings.items():
                if w.kind == "foot":
                    self.send(
                        t,
                        name,
                        {
                            "mode": "attack" if name == target else "hold",
                            "pace": "press" if name == target else "steady",
                        },
                        src=src,
                    )
            return
        if dec == "cavalry_flank":
            for name in ("cav_left", "cav_right"):
                if name in self.staff.wings and (where in name or where == "centre"):
                    self.send(t, name, {"mode": "flank"}, src=src)
            return
        if dec == "move_general":
            g = self.staff.wings.get("guard")
            if g:
                g.place = where if where in self.staff.wings else ("centre" if where == "centre" else "rear")
                self.staff.log(
                    t,
                    "GENERAL_MOVES",
                    place=g.place,
                    src=src,
                    moves="the general's own bodyguard unit only; no other troops",
                )
            return
        if dec == "join_fight":
            g = self.staff.wings.get("guard")
            if g:
                g.mode = "join"
                self.staff.log(t, "GENERAL_JOINS", src=src)

    def army_words(self):
        st = self.staff
        parts = []
        for name, w in st.wings.items():
            us = [u for u in w.units if u.standing]
            if us:
                parts.append(
                    "%s: %d units (%s)"
                    % (name.replace("_", " "), len(us), ", ".join(sorted(set(u.nm for u in us)))[:120])
                )
        return "; ".join(parts)

    def enemy_words(self, t):
        st = self.staff
        fr = st.form.frame
        groups = {}
        for eid, (ts, pos, routing) in self.seen.items():
            e = st.world.units[eid]
            s, d = fr.sd(pos)
            side = "left" if s < -st.form.half / 3 else ("right" if s > st.form.half / 3 else "centre")
            kind = {FOOT: "foot", CAV: "horse", MSL: "light troops"}.get(e.cl, "foot")
            k = (side, kind)
            g = groups.setdefault(k, {"n": 0, "rout": 0, "age": 0.0, "d": []})
            g["n"] += 1
            g["rout"] += 1 if routing else 0
            g["age"] = max(g["age"], t - ts)
            g["d"].append(d - st.mean_line())
        out = []
        for (side, kind), g in sorted(groups.items()):
            dd = sum(g["d"]) / len(g["d"])
            where = "%d m ahead of our line" % max(0, dd) if dd > 0 else "level with or behind our line"
            age = "" if g["age"] < 10 else " (seen %d s ago)" % g["age"]
            rout = ", %d fleeing" % g["rout"] if g["rout"] else ""
            out.append("%d enemy %s opposite our %s, %s%s%s" % (g["n"], kind, side, where, rout, age))
        return "; ".join(out) or "no enemy in sight"

    def plan_prompt(self):
        fields = "\n".join("- %s: one of %s" % (k, ", ".join(v)) for k, v in PLAN_FIELDS.items())
        cons = "\n".join("- %s: %s" % (k, v) for k, v in CONTINGENCIES.items())
        return (
            "%s\n\nBefore the battle. Your army: %s.\nWhat your scouts report: %s.\n"
            "Your officers will carry out each wing's order by your army's custom. Your orders reach them by rider, slowly; "
            "the horn reaches all at once but only for advance, halt, charge and retreat. "
            "Your foot line moves as one body: every foot wing keeps level with the wing of your main effort and takes its "
            "order to advance or hold. If that wing advances or attacks, a wing you set to hold advances with it. If that wing holds, "
            "a wing you set to advance or attack holds with it. Refuse keeps a wing on hold 40 m behind the line. When your officers have to change a wing's order this way, they name the wing, your choice "
            "and what it became each time you are asked in the battle. "
            "Cavalry: screen keeps the horse at the end of your line, striking what comes close; flank rides round the enemy's end "
            "once the foot lines are close and strikes the side or rear of the foot your line holds. "
            "general_place and the general's moves are for your own bodyguard, the one unit you ride with; no other troops. Plan now.\n"
            "Give one JSON object with these fields:\n%s\n- contingencies: up to 4 standing orders from this list:\n%s\n"
            "- say: one sentence to your officers."
        ) % (self.persona, self.army_words(), self.enemy_words(self.staff.world.t), fields, cons)

    def decision_prompt(self, t, why):
        lines = []
        for r in self.history[-8:]:
            lines.append("- %s wing, %d s ago: %s" % (r["wing"].replace("_", " "), t - r["t"], r["detail"]))
        p = self.plan or {}
        pw = self.plan_wings or {}
        plan = "main effort %s; wings left %s, centre %s, right %s; standing orders: %s" % (
            p.get("main_effort"),
            pw.get("left", p.get("left")),
            pw.get("centre", p.get("centre")),
            pw.get("right", p.get("right")),
            ", ".join(p.get("contingencies", [])) or "none",
        )
        if self.plan_notes:
            plan += ". The wings above are what your officers ordered, not all you chose: " + " ".join(
                self.plan_notes
            ).rstrip(".")
        res = self.staff.wings.get("reserve")
        fought = any(r["what"] == "contact" for r in self.history) or any(
            "fighting" in r.get("detail", "") and " 0 fighting" not in r.get("detail", "") for r in self.status.values()
        )
        why = why + ("" if fought else "; none of your officers has reported fighting yet")
        if not res or not any(u.standing for u in res.units):
            res_words, commit = "none left", ""
        elif res.mode == "commit":
            res_words, commit = (
                "already committed to the %s wing and fighting there; it cannot be sent again"
                % ((res.task or {}).get("wing") or "line"),
                "",
            )
        else:
            res_words = {"follow": "following behind the line", "hold": "held back", "cover": "covering a flank"}.get(
                res.mode, res.mode
            )
            commit = "commit_reserve (where: %s), " % " or ".join(
                n for n in ("left", "centre", "right") if n in self.staff.wings
            )
        move = MOVE_GENERAL_WORDS % ("; to send the reserve use commit_reserve" if commit else "")
        return (
            "%s\n\nThe battle has gone on %d minutes. Why you are asked now: %s.\nWhat you see from where you stand: %s.\n"
            "Reports from your officers:\n%s\nYour plan: %s. Your reserve: %s.\n"
            "Choose one decision: none, %shorn_advance, horn_halt, horn_charge, "
            "horn_retreat, change_main_effort (where), %s, %s, cavalry_flank (where: left or right).\n"
            "Give one JSON object: decision, where, say (one sentence)."
        ) % (
            self.persona,
            max(0, self.staff.world.clk) // 60,
            why,
            self.enemy_words(t),
            "\n".join(lines) or "- none yet",
            plan,
            res_words,
            commit,
            move,
            JOIN_FIGHT_WORDS,
        )
