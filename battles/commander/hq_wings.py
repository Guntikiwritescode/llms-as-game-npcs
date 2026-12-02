"""The wing commanders: foot, cavalry, skirmisher, reserve and guard wings, and the line formation."""

from hq_core import CAV, FOOT, MSL, add, centroid, deg_of, dist

CULTURE = {
    "rome": dict(
        gap_k=1.0,
        d2=40.0,
        d3=90.0,
        second="behind",
        lag_max=25.0,
        stop_m=70.0,
        engage_m=55.0,
        relief=True,
        exploit=True,
        keep_line=False,
        close_gap=0.0,
        hammer=False,
        skirm_ahead=50.0,
    ),
    "macedon": dict(
        gap_k=0.08,
        d2=35.0,
        d3=70.0,
        second="flanks",
        lag_max=12.0,
        stop_m=45.0,
        engage_m=45.0,
        relief=False,
        exploit=False,
        keep_line=True,
        close_gap=12.0,
        hammer=True,
        skirm_ahead=45.0,
    ),
}
CULTURE["carthage"] = dict(CULTURE["rome"], relief=False, exploit=True, second="behind")
PACE = {"cautious": 2.2, "steady": 3.0, "press": 3.6}


def culture_of(faction):
    f = (faction or "").lower()
    for k in CULTURE:
        if k in f:
            return k
    return "rome"


class Traits:
    MEAN = {
        "rome": dict(initiative=0.65, boldness=0.55, discipline=0.6),
        "macedon": dict(initiative=0.3, boldness=0.6, discipline=0.8),
        "carthage": dict(initiative=0.6, boldness=0.6, discipline=0.5),
    }

    def __init__(self, culture, rng, ruler_risk=5):
        m = self.MEAN.get(culture, self.MEAN["rome"])
        tilt = (ruler_risk - 5) / 20.0
        self.initiative = min(1, max(0, rng.gauss(m["initiative"], 0.12)))
        self.boldness = min(1, max(0, rng.gauss(m["boldness"] + tilt, 0.12)))
        self.discipline = min(1, max(0, rng.gauss(m["discipline"], 0.1)))

    def as_dict(self):
        return {
            "initiative": round(self.initiative, 2),
            "boldness": round(self.boldness, 2),
            "discipline": round(self.discipline, 2),
        }


class Formation:
    def __init__(self, order, doc, plan=None):
        self.doc = doc
        f = order.frame
        self.frame = f
        plan = plan or {}
        self.slot = {}
        front = []
        for name in ("left", "centre", "right"):
            if name in order.wings:
                front.extend(order.wings[name]["front"])
        widths = [u.w for u in front] or [30.0]
        gap = doc["gap_k"] * (sum(widths) / len(widths))
        total = sum(u.w for u in front) + gap * max(len(front) - 1, 0)
        s = -total / 2.0
        for u in front:
            self.slot[u.id] = (s + u.w / 2.0, 0.0)
            s += u.w + gap
        self.half = total / 2.0
        side_n = {-1: 0, 1: 0}
        self.left_ext, self.right_ext = -self.half, self.half
        for name in ("left", "centre", "right"):
            w = order.wings.get(name)
            if not w or not w["second"]:
                continue
            sec = w["second"]
            if doc["second"] == "behind":
                fs = sorted(self.slot[u.id][0] for u in w["front"])
                spots = [(fs[k] + fs[k + 1]) / 2.0 for k in range(len(fs) - 1)] or fs[:]
                extra = [fs[-1] + (fs[-1] - fs[0]) / max(len(fs) - 1, 1) / 2.0 if len(fs) > 1 else fs[0]]
                spots = (spots + extra + fs) if len(sec) > len(spots) else spots
                for k, u in enumerate(sorted(sec, key=lambda x: f.sd(x.pos)[0])):
                    self.slot[u.id] = (spots[k % len(spots)], -doc["d2"] * (1 + k // max(len(spots), 1)))
            else:
                for k, u in enumerate(sec):
                    side = {"left": -1, "right": 1}.get(name) or (-1 if side_n[-1] <= side_n[1] else 1)
                    edge = self.left_ext if side < 0 else self.right_ext
                    s_u = edge + side * (8.0 + u.w / 2.0)
                    self.slot[u.id] = (s_u, -5.0)
                    side_n[side] += 1
                    if side < 0:
                        self.left_ext = s_u - u.w / 2.0
                    else:
                        self.right_ext = s_u + u.w / 2.0
        self.left_end = self.left_ext
        self.right_end = self.right_ext
        res = list(order.reserve)
        for k, u in enumerate(res):
            self.slot[u.id] = ((k - (len(res) - 1) / 2.0) * (u.w + 10.0), -doc["d3"])
        mass = plan.get("cavalry_mass", "split")
        for side, us in order.cav.items():
            for k, u in enumerate(us):
                wing = side if mass == "split" else mass
                sign = -1 if wing == "left" else 1
                end = self.left_end if sign < 0 else self.right_end
                self.slot[u.id] = (end + sign * (30.0 + u.w / 2.0 + k * (u.w + 8.0)), -15.0)
        ms = order.msl
        for k, u in enumerate(ms):
            span = max(self.half * 1.6, 60.0)
            s = -span / 2.0 + span * (k + 0.5) / max(len(ms), 1)
            self.slot[u.id] = (s, doc["skirm_ahead"])
        if order.general:
            self.slot[order.general.id] = (0.0, -doc["d3"] - 40.0)

    def point(self, uid, line_d, shift_s=0.0):
        s, d = self.slot[uid]
        return self.frame.pt(s + shift_s, line_d + d)


class Wing:
    kind = "wing"

    def __init__(self, staff, name, units, traits):
        self.staff = staff
        self.name = name
        self.units = list(units)
        self.traits = traits
        self.mode = "form"
        self.pace = "steady"
        self.task = None
        self.order_from = None
        self.next_t = 0.0
        self.every = 4.0
        self.last_report = -999.0
        self._prog = {}

    @property
    def doc(self):
        return self.staff.doc

    def alive(self):
        return [u for u in self.units if u.standing]

    def centre(self):
        return centroid([u.pos for u in self.alive()]) or centroid([u.pos for u in self.units])

    def take(self, msg, t):
        self.order_from = msg
        if msg.get("mode"):
            self.mode = msg["mode"]
        if msg.get("pace"):
            self.pace = msg["pace"]
        if "task" in msg:
            self.task = msg["task"]
        self.staff.log(t, "WING_TAKES", wing=("cav_" + self.name) if self.kind == "cav" else self.name, order=msg)

    def report(self, t, what, **kw):
        self.staff.report(t, self, what, **kw)

    STALE_S = 15.0

    def prune_stale(self, t, targets):
        w = self.staff.world
        prog = self._prog
        for uid, tg in list(targets.items()):
            u, e = w.units.get(uid), w.units.get(tg)
            if not u or not u.standing:
                targets.pop(uid, None)
                prog.pop(uid, None)
                continue
            if not e or not e.standing:
                prog.pop(uid, None)
                continue
            d = dist(u.pos, e.pos)
            last = prog.get(uid)
            if u.contact or last is None or last[2] != tg or d < last[1] - 5.0:
                prog[uid] = (t, d, tg)
                continue
            if t - last[0] > self.STALE_S:
                targets.pop(uid, None)
                prog.pop(uid, None)
                lp = self.staff.last_pa.get(uid)
                if lp and lp[1] == tg and self.staff.last_direct.get(uid, 0) < lp[0]:
                    self.staff.pa_failed_mark(
                        t, uid, "pa at %s: no fight and not closing for %.0f s" % (tg, self.STALE_S)
                    )
                self.staff.log(
                    t,
                    "STALE_TARGET",
                    wing=("cav_" + self.name) if self.kind == "cav" else self.name,
                    unit=uid,
                    target=tg,
                    dist_m=round(d),
                    why="no fight and not closing for %.0f s" % self.STALE_S,
                )


CONTACT_M = 25.0
HAMMER_GO_M = 250.0  # a flank ride starts when the foot lines are this close
HAMMER_WAIT_S = 60.0  # wait past the enemy's end for our foot to engage
FLANK_GUARD_M = 200.0  # a phalanx flank guard takes the side of an enemy our units fight within this distance
SKIRM_STAND_M = 70.0  # skirmishers shoot at a free enemy from this far
SKIRM_REACH_M = 350.0  # they look for such an enemy within this distance


def foot_may_fight(u, e):
    if u.cl != FOOT or e.cl == FOOT:
        return True
    return dist(u.pos, e.pos) <= CONTACT_M


def nearest(units, p, pred=None):
    best, bd = None, 9e9
    for u in units:
        if pred and not pred(u):
            continue
        d = dist(u.pos, p)
        if d < bd:
            best, bd = u, d
    return best, bd


class FootWing(Wing):
    kind = "foot"

    def __init__(self, staff, name, front, second, traits):
        super().__init__(staff, name, front + second, traits)
        self.front = list(front)
        self.second = list(second)
        self.target = {}
        self.relief_t = -999.0
        self.gap_task = {}
        self.broken_said = False
        self.won_said = False
        self.contact_said = False
        self.flank_said = -999.0
        self.line_d = 0.0
        self.reached_t = None
        self.lead = 0.0
        self.last_t = None
        self.fall_to = None
        self.turned = False
        self.refused = False
        self._follow_said = None
        self.state_t = -99
        self.gaps_tried = {}

    def advance_line(self, t, front, enemies):
        dt = 0.0 if self.last_t is None else max(0.0, min(t - self.last_t, 10.0))
        self.last_t = t
        st = self.staff
        fr = st.form.frame
        lw = st.line_leader()
        follow = st.follows(self, lw)
        off = -40.0 if self.refused else 0.0
        ahead = [fr.sd(e.pos)[1] for e in enemies if e.cl != MSL and fr.sd(e.pos)[1] > self.line_d - 10]
        if self.mode in ("advance", "attack", "pursue") and not any(u.contact for u in front):
            stop = self.doc["stop_m"] if self.mode != "attack" else 15.0
            limit = (min(ahead) - stop) if ahead else self.line_d + 200.0
            self.limit_d = limit
            if follow:
                lagging = lw.lead <= 0.0 and lw.mode in st.MOVING
                new = min(limit, lw.line_d + off)
                if new > self.line_d:
                    self.line_d = new
            else:
                lagging = st.line_lag(self) > self.doc["lag_max"] * (1.5 - self.traits.discipline)
                if not lagging and self.line_d < limit:
                    self.line_d = min(limit, self.line_d + PACE.get(self.pace, 3.0) * dt)
                if lw is self:
                    self.push_followers()
            if ahead and self.line_d >= limit - 2:
                if self.reached_t is None:
                    self.reached_t = t
            else:
                self.reached_t = None
            self.lead = max(0.0, min(40.0, limit - self.line_d)) if not lagging else 0.0
        elif self.mode == "fall_back":
            self.lead = 0.0
            if self.fall_to is None:
                self.fall_to = self.line_d - 120.0
            self.line_d = max(self.fall_to, self.line_d - 2.5 * dt)
        else:
            self.lead = 0.0
            self.limit_d = (min(ahead) - self.doc["stop_m"]) if ahead else 9e9
            if follow:
                new = min(self.limit_d, lw.line_d + off)
                if new > self.line_d:
                    self.line_d = new
        if self.mode != "fall_back":
            self.fall_to = None
        if follow != self._follow_said:
            self._follow_said = follow
            st.log(
                t,
                "LINE_FOLLOW",
                wing=self.name,
                leader=lw.name if lw else None,
                follow=follow,
                offset_m=off,
                mode=self.mode,
            )

    def push_followers(self):
        st = self.staff
        for x in st.wings.values():
            if x is not self and x.kind == "foot" and st.follows(x, self):
                off = -40.0 if x.refused else 0.0
                new = min(getattr(x, "limit_d", 9e9), self.line_d + off)
                if new > x.line_d:
                    x.line_d = new

    def span(self):
        f = self.staff.form
        ss = [f.slot[u.id][0] for u in self.front if u.id in f.slot]
        return (min(ss), max(ss)) if ss else (0.0, 0.0)

    def enemy_front(self):
        fr = self.staff.form.frame
        lo, hi = self.span()
        out = []
        for e in self.staff.world.enemies(self.staff.a):
            s, d = fr.sd(e.pos)
            if (
                lo - 80 <= s <= hi + 80
                and d >= self.staff.wline(self) - 60
                and d <= self.staff.wline(self) + 600
                and e.cl != MSL
            ):
                out.append(e)
        return out

    def tick(self, t):
        st = self.staff
        w = st.world
        fr = st.form.frame
        front = [u for u in self.front if u.standing]
        if not front:
            if not self.broken_said:
                self.broken_said = True
                self.report(t, "broken", detail="every unit of the front line is lost or fleeing")
            return
        lost = sum(1 for u in self.front if not u.standing)
        if not self.broken_said and lost >= max(2, (len(self.front) + 1) // 2):
            self.broken_said = True
            self.report(t, "breaking", detail="%d of %d front units lost or fleeing" % (lost, len(self.front)))
        enemies = self.enemy_front()
        foot_en = [e for e in enemies if e.cl == FOOT]
        self.advance_line(t, front, foot_en)
        if not foot_en and not any(u.contact for u in front):
            self.help_neighbour(t, front)
        if not self.contact_said and any(u.contact for u in front):
            self.contact_said = True
            self.report(t, "contact", detail="our front line is fighting")
        if foot_en == [] and self.contact_said and not self.won_said:
            self.won_said = True
            self.report(t, "enemy_broken", detail="no enemy stands before us")
        if self.mode == "fall_back" and (self.target or self.gap_task):
            st.log(t, "LET_GO", wing=self.name, units=sorted(set(self.target) | set(self.gap_task)))
            self.target.clear()
            self.gap_task.clear()
        for u in front + [x for x in self.second if x.standing]:
            tg = self.target.get(u.id)
            if tg and (tg not in w.units or not w.units[tg].standing):
                self.target.pop(u.id, None)
        self.prune_stale(t, self.target)
        if self.doc["relief"]:
            self.line_relief(t, front)
        if self.doc["exploit"]:
            self.exploit_gaps(t, front, enemies)
        self.run_gap_tasks(t)
        engage = 0.0
        if self.mode == "hold":
            engage = self.doc["engage_m"]
        elif self.mode == "attack" or self.mode == "pursue":
            engage = self.doc["stop_m"] + 45.0
        elif self.mode == "advance":
            pause = 10.0 if self.doc["relief"] else 4.0
            engage = (
                self.doc["stop_m"] + 45.0
                if (self.reached_t is not None and t - self.reached_t >= pause)
                else self.doc["engage_m"]
            )
        taken = {}
        for tg in self.target.values():
            taken[tg] = taken.get(tg, 0) + 1
        fighters = front + ([x for x in self.second if x.standing] if self.doc["second"] == "flanks" else [])
        for u in fighters:
            if u.id in self.target or u.id in self.gap_task:
                continue
            e, d = nearest(enemies, u.pos, lambda x: x.standing and foot_may_fight(u, x))
            if e and d <= engage and taken.get(e.id, 0) < 2 and self.mode != "fall_back":
                if self.doc["keep_line"]:
                    s_u, s_e = fr.sd(u.pos)[0], fr.sd(e.pos)[0]
                    if abs(s_u - s_e) > (u.w + e.w) / 2.0 + 25:
                        continue
                self.target[u.id] = e.id
                taken[e.id] = taken.get(e.id, 0) + 1
                st.order(u, "pa", t=e.id, why="%s closes with %s" % (self.name, e.nm))
        if self.doc["second"] == "flanks" and self.mode != "fall_back":
            busy = [
                e
                for e in w.enemies(st.a)
                if e.cl == FOOT and any(o.contact and o.foe == e.id for o in w.side(st.a, True))
            ]
            for u in [x for x in self.second if x.standing and x.id not in self.target and x.id not in self.gap_task]:
                e, d = nearest(busy, u.pos, lambda x: taken.get(x.id, 0) < 2)
                if e and d <= FLANK_GUARD_M:
                    self.target[u.id] = e.id
                    taken[e.id] = taken.get(e.id, 0) + 1
                    st.order(u, "pa", t=e.id, why="%s: flank guard %s takes the side of %s" % (self.name, u.nm, e.nm))
        flank = self.flank_threat(t, front)
        lead = self.lead
        for u in front + [x for x in self.second if x.standing]:
            if u.id in self.target or u.id in self.gap_task:
                continue
            p = st.form.point(u.id, st.wline(self) + lead)
            deg = fr.deg()
            if flank and u is flank[0]:
                deg = flank[1]
            run = self.mode == "attack" and u.foe_d < 120
            st.move(u, p, deg, run, why="%s line" % self.name)
        if self.doc["keep_line"] and self.mode in ("advance", "attack"):
            for u in front:
                if u.id in self.target or u.id in self.gap_task:
                    continue
                p = st.form.point(u.id, st.wline(self))
                if fr.sd(u.pos)[1] - fr.sd(p)[1] > self.doc["close_gap"] + 8:
                    st.move(
                        u,
                        p,
                        fr.deg(),
                        False,
                        why="%s: %s back into the phalanx" % (self.name, u.nm),
                        force=True,
                    )
        if t - self.last_report > 40:
            self.last_report = t
            self.report(
                t,
                "status",
                detail=self.status_text(),
                men=sum(u.men for u in self.units if u.standing),
                men0=sum(u.men0 for u in self.units),
            )
        if t - self.state_t >= 20:
            self.state_t = t
            ahead = [fr.sd(e.pos)[1] for e in enemies if e.cl != MSL]
            st.log(
                t,
                "WING_STATE",
                wing=self.name,
                mode=self.mode,
                line_d=round(self.line_d),
                lead=round(self.lead),
                lag=round(self.lag()),
                enemies=len(enemies),
                nearest_enemy_d=round(min(ahead) - self.line_d) if ahead else None,
                targets=len(self.target),
                gap_tasks=len(self.gap_task),
                fighting=sum(1 for u in front if u.contact),
            )

    def help_neighbour(self, t, front):
        if self.mode == "fall_back":
            return
        movers = list(front) if self.traits.initiative >= 0.45 else []
        if self.doc["second"] == "flanks":
            movers += [x for x in self.second if x.standing]
        if not movers:
            return
        w = self.staff.world
        busy = [
            e
            for e in w.enemies(self.staff.a)
            if e.cl == FOOT and any(o.contact and o.foe == e.id for o in w.side(self.staff.a, True))
        ]
        cen = self.centre()
        e, d = nearest(busy, cen)
        if not e or d > 350:
            return
        sent = 0
        for u in movers:
            if u.id not in self.target and not u.contact and sent < 2:
                self.target[u.id] = e.id
                sent += 1
                self.staff.order(
                    u,
                    "pa",
                    t=e.id,
                    why="%s free: %s turns on the side of %s" % (self.name, u.nm, e.nm),
                )
        if sent and not self.turned:
            self.turned = True
            self.report(t, "turning", detail="no enemy before us; we turn on the enemy fighting beside us")

    def status_text(self):
        f = [u for u in self.front if u.standing]
        fighting = sum(1 for u in f if u.contact)
        men = sum(u.men for u in self.units if u.standing)
        men0 = sum(u.men0 for u in self.units)
        return "%s: %d of %d front units standing, %d fighting, men %.0f%%, mode %s" % (
            self.name,
            len(f),
            len(self.front),
            fighting,
            100 * men / max(men0, 1),
            self.mode,
        )

    def lag(self):
        st = self.staff
        fr = st.form.frame
        worst = 0.0
        for u in self.front:
            if u.standing and u.id not in self.target and u.id not in self.gap_task:
                p = st.form.point(u.id, st.wline(self))
                behind = fr.sd(p)[1] - fr.sd(u.pos)[1]
                worst = max(worst, behind)
        return worst

    def line_relief(self, t, front):
        if t - self.relief_t < 25:
            return
        cfg_after = 45 + 45 * (1 - self.traits.initiative)
        for u in front:
            if not (u.contact and u.contact_s >= cfg_after):
                continue
            lost_since = (u.men_at_contact - u.men) / u.men0
            if not (u.frac < 0.55 or lost_since >= 0.15 or u.contact_s >= 2 * cfg_after):
                continue
            fresh, d = nearest(
                self.second,
                u.pos,
                lambda x: x.standing
                and not x.contact
                and x.frac >= 0.7
                and x.id not in self.target
                and x.id not in self.gap_task,
            )
            if not fresh or d > 150:
                continue
            foe = u.foe
            self.relief_t = t
            sl = self.staff.form.slot
            sl[u.id], sl[fresh.id] = sl[fresh.id], sl[u.id]
            self.front[self.front.index(u)] = fresh
            self.second[self.second.index(fresh)] = u
            self.target.pop(u.id, None)
            if foe:
                self.target[fresh.id] = foe
                self.staff.order(fresh, "pa", t=foe, why="RELIEF %s takes the fight of %s" % (fresh.nm, u.nm))
            p = self.staff.form.point(u.id, self.staff.wline(self))
            self.staff.move(
                u, p, self.staff.form.frame.deg(), True, why="RELIEF %s steps back through the gaps" % u.nm, force=True
            )
            self.staff.log(
                t,
                "RELIEF",
                wing=self.name,
                tired=u.id,
                tired_frac=round(u.frac, 2),
                fresh=fresh.id,
                contact_s=round(u.contact_s),
            )
            self.report(t, "relief", detail="%s relieved by %s" % (u.nm, fresh.nm))
            return

    def exploit_gaps(self, t, front, enemies):
        if len(self.gap_task) >= (2 if self.traits.initiative > 0.7 else 1):
            return
        fr = self.staff.form.frame
        line = sorted([e for e in enemies if e.standing and e.cl == FOOT], key=lambda e: fr.sd(e.pos)[0])
        for e1, e2 in zip(line, line[1:]):
            s1, d1 = fr.sd(e1.pos)
            s2, d2 = fr.sd(e2.pos)
            gap = abs(s2 - s1) - (e1.w + e2.w) / 2.0
            need = 30 - 15 * self.traits.initiative
            if gap < need or abs(d1 - d2) > 60:
                continue
            fixed = [e for e in (e1, e2) if any(u.contact and u.foe == e.id for u in front)]
            if not fixed:
                continue
            key = (e1.id, e2.id)
            if key in self.gaps_tried and t - self.gaps_tried[key] < 40:
                continue
            gp = fr.pt((s1 + s2) / 2.0, (d1 + d2) / 2.0 + 10)
            cand = [
                u
                for u in self.second + front
                if u.standing
                and not u.contact
                and u.id not in self.target
                and u.id not in self.gap_task
                and u.frac >= 0.6
            ]
            u, d = nearest(cand, gp)
            if not u or d > 220:
                continue
            self.gaps_tried[key] = t
            self.gap_task[u.id] = {"stage": "go", "point": gp, "enemy": fixed[0].id, "since": t}
            entry = fr.pt((s1 + s2) / 2.0, (d1 + d2) / 2.0 - 25)
            self.staff.move(
                u,
                entry,
                fr.deg(),
                True,
                why="GAP %s into the gap between %s and %s (%.0f m)" % (u.nm, e1.nm, e2.nm, gap),
                force=True,
            )
            self.staff.log(
                t, "GAP", wing=self.name, unit=u.id, between=[e1.id, e2.id], gap_m=round(gap), hit=fixed[0].id
            )
            self.report(t, "gap", detail="%s sent into a gap in the enemy line" % u.nm)
            return

    def run_gap_tasks(self, t):
        w = self.staff.world
        for uid, task in list(self.gap_task.items()):
            u = w.units[uid]
            e = w.units.get(task["enemy"])
            if not u.standing or not e or not e.standing or t - task["since"] > 60:
                self.gap_task.pop(uid, None)
                continue
            if task["stage"] == "go" and (dist(u.pos, task["point"]) < 45 or t - task["since"] > 25):
                task["stage"] = "hit"
                self.target[uid] = e.id
                self.gap_task.pop(uid, None)
                self.staff.order(u, "pa", t=e.id, why="GAP %s strikes the side of %s" % (u.nm, e.nm))

    def flank_threat(self, t, front):
        st = self.staff
        fr = st.form.frame
        lo, hi = self.span()
        names = st.order_names()
        for end, sign in (("left", -1), ("right", 1)):
            if (end == "left" and names.index(self.name) > 0) or (
                end == "right" and names.index(self.name) < len(names) - 1
            ):
                continue
            edge = lo if sign < 0 else hi
            for e in st.world.enemies(st.a):
                s, d = fr.sd(e.pos)
                beyond = (s - edge) * sign
                if 20 < beyond < 200 and abs(d - st.wline(self)) < 150:
                    endu = min(front, key=lambda u: sign * -fr.sd(u.pos)[0]) if front else None
                    if endu and not endu.contact:
                        if t - self.flank_said > 60:
                            self.flank_said = t
                            self.report(
                                t,
                                "flank_threat",
                                detail="enemy %s beyond our %s end" % ("horse" if e.cl == CAV else "foot", end),
                            )
                        return (endu, deg_of(e.pos[0] - endu.pos[0], e.pos[1] - endu.pos[1]))
        return None


class CavWing(Wing):
    kind = "cav"

    def __init__(self, staff, name, units, traits):
        super().__init__(staff, name, units, traits)
        self.every = 3.0
        self.mode = "screen"
        self.wait_said = False
        self.pulled_t = -999.0
        self.hammer_said = False
        self.beaten_said = False
        self.target = {}

    def odds_need(self):
        return 1.35 - 0.6 * self.traits.boldness

    def screen_point(self, u):
        st = self.staff
        return st.form.point(u.id, st.wline(self)) if u.id in st.form.slot else u.pos

    def tick(self, t):
        st = self.staff
        w = st.world
        fr = st.form.frame
        mine = [u for u in self.units if u.standing]
        if not mine:
            if not self.beaten_said:
                self.beaten_said = True
                self.report(t, "cav_beaten", detail="our horse on the %s is lost or fleeing" % self.name)
            return
        for uid, tg in list(self.target.items()):
            if tg not in w.units or not w.units[tg].standing:
                self.target.pop(uid, None)
        self.prune_stale(t, self.target)
        foes = w.enemies(st.a)
        cen = self.centre()
        ecav = [e for e in foes if e.cl == CAV and dist(e.pos, cen) < 320]
        men = sum(u.men for u in mine)
        emen = sum(e.men for e in ecav)
        for u in mine:
            if u.contact and u.contact_s > 20 and u.recent_loss(t, 15) > 0.12 and (emen > men * 0.9 or u.frac < 0.5):
                self.target.pop(u.id, None)
                back = add(u.pos, (fr.f[0] * -1, fr.f[1] * -1), 140)
                st.move(u, back, fr.deg(), True, why="%s: %s pulls out of a bad fight" % (self.name, u.nm), force=True)
                self.pulled_t = t
        if t - self.pulled_t < 15:
            return
        if self.mode == "fall_back":
            for u in mine:
                if u.id not in self.target:
                    p = add(self.screen_point(u), (-fr.f[0], -fr.f[1]), 120)
                    st.move(u, p, fr.deg(), True, why="%s falls back with the army" % self.name)
            return
        if ecav and self.mode != "flank_go":
            if men >= emen * self.odds_need():
                for u in mine:
                    if u.id not in self.target:
                        e, d = nearest(ecav, u.pos)
                        if e:
                            self.target[u.id] = e.id
                            st.order(
                                u,
                                "at",
                                t=e.id,
                                why="%s meets the enemy horse (%.0f v %.0f men)" % (self.name, men, emen),
                            )
                return
            for u in mine:
                p = self.screen_point(u)
                p = add(p, (-fr.f[0], -fr.f[1]), 40)
                st.move(
                    u,
                    p,
                    deg_of(ecav[0].pos[0] - u.pos[0], ecav[0].pos[1] - u.pos[1]),
                    False,
                    why="%s: enemy horse too strong, keep near the foot" % self.name,
                )
            return
        close = st.foot_fixed() or self.lines_close()
        ready = (
            self.mode == "flank_go"
            or (self.mode == "flank" and close)
            or (self.doc["hammer"] and self.mode == "screen" and st.foot_fixed())
        )
        if self.mode == "flank" and not close and not self.wait_said:
            self.wait_said = True
            st.log(
                t,
                "HAMMER_WAIT",
                wing=self.name,
                why="horse screens until the foot lines are %.0f m apart" % HAMMER_GO_M,
            )
        if ready:
            self.hammer(t, mine, foes)
            return
        for u in mine:
            if u.id in self.target:
                continue
            e, d = nearest(foes, u.pos)
            if e and d < 60 and self.mode != "hold":
                self.target[u.id] = e.id
                st.order(u, "at", t=e.id, why="%s: %s is struck at by %s" % (self.name, u.nm, e.nm))
                continue
            st.move(
                u, self.screen_point(u), fr.deg(), False, why="%s screens the end of the line" % self.name, slack=25.0
            )

    def lines_close(self):
        st = self.staff
        ours = [u for u in st.world.side(st.a, True) if u.cl == FOOT]
        theirs = [e for e in st.world.enemies(st.a) if e.cl == FOOT]
        return any(dist(u.pos, e.pos) <= HAMMER_GO_M for u in ours for e in theirs)

    def hammer(self, t, mine, foes):
        st = self.staff
        fr = st.form.frame
        sign = -1 if self.name == "left" else 1
        efoot = [e for e in foes if e.cl == FOOT]
        if not efoot:
            return
        end = max(efoot, key=lambda e: sign * fr.sd(e.pos)[0])
        s_end, d_end = fr.sd(end.pos)
        meet = fr.pt(s_end + sign * 120, d_end + 70)
        if self.mode != "flank_go":
            self.mode = "flank_go"
            self.stage_t = t
            if not self.hammer_said:
                self.hammer_said = True
                self.report(t, "hammer", detail="our horse on the %s rides round the enemy line" % self.name)
            st.log(t, "HAMMER", wing=self.name, point=[round(meet[0]), round(meet[1])], enemy_end=end.id)
        cen = self.centre()
        if dist(cen, meet) > 60 and t - self.stage_t < 50 and not any(u.id in self.target for u in mine):
            for k, u in enumerate(mine):
                spot = add(meet, fr.r, (k - (len(mine) - 1) / 2.0) * (u.w + 10.0))
                st.move(
                    u,
                    spot,
                    deg_of(end.pos[0] - u.pos[0], end.pos[1] - u.pos[1]),
                    True,
                    why="%s rides round to %s's side" % (self.name, end.nm),
                )
            return
        fixed = [
            e for e in efoot if any(o.contact and o.foe == e.id for o in st.world.side(st.a, True) if o.cl == FOOT)
        ]
        pool, what = fixed, "the side or rear of"
        if not fixed:
            if t - self.stage_t < HAMMER_WAIT_S:
                for k, u in enumerate(mine):
                    if u.id not in self.target:
                        spot = add(meet, fr.r, (k - (len(mine) - 1) / 2.0) * (u.w + 10.0))
                        st.move(
                            u,
                            spot,
                            deg_of(end.pos[0] - u.pos[0], end.pos[1] - u.pos[1]),
                            False,
                            why="%s waits beyond %s's end for our foot to close" % (self.name, end.nm),
                            slack=25.0,
                        )
                return
            pool = [e for e in foes if e.cl != FOOT and dist(e.pos, self.centre()) < 300]
            what = "the enemy's"
        for u in mine:
            if u.id in self.target:
                continue
            e, d = nearest(pool, u.pos)
            if e:
                self.target[u.id] = e.id
                st.order(u, "at", t=e.id, why="%s charges %s %s" % (self.name, what, e.nm))


class SkirmishWing(Wing):
    kind = "msl"

    def __init__(self, staff, units, traits):
        super().__init__(staff, "skirmishers", units, traits)
        self.every = 3.0
        self.mode = "screen"
        self.back = False
        self.fire_on = set()
        self.out = set()
        self.horse_t = {}

    def tick(self, t):
        st = self.staff
        fr = st.form.frame
        mine = [u for u in self.units if u.standing]
        for u in mine:
            if u.id not in self.fire_on:
                self.fire_on.add(u.id)
                st.order(u, "bh", b="fire_at_will", on=1, why="skirmishers shoot at will")
        foes = st.world.enemies(st.a)
        efoot_near = any(nearest(foes, u.pos, lambda e: e.cl != MSL)[1] < 90 for u in mine)
        if efoot_near or st.any_contact():
            if not self.back:
                self.back = True
                st.log(t, "SCREEN_BACK", wing=self.name)
            lo, hi = st.form.left_end, st.form.right_end
            fighting = [o for o in st.world.side(st.a, True) if o.contact]
            for k, u in enumerate(mine):
                sign = -1 if k % 2 == 0 else 1
                s = (lo - 25 - (k // 2) * 25) if sign < 0 else (hi + 25 + (k // 2) * 25)
                end_p = fr.pt(s, st.wline(self) - 30)
                horse = any(e.cl == CAV and not e.contact and dist(e.pos, u.pos) < 120 for e in foes)
                if horse:
                    self.horse_t[u.id] = t
                round_end = u.id in self.out or dist(u.pos, end_p) <= 60
                calm = t - self.horse_t.get(u.id, -999.0) >= 20.0
                shot = self.shoot_spot(u, foes, fighting) if round_end and calm else None
                if shot:
                    if u.id not in self.out:
                        self.out.add(u.id)
                        st.log(t, "SKIRM_OUT", unit=u.id, target=shot[1].id)
                    p, e = shot
                    st.move(
                        u,
                        p,
                        deg_of(e.pos[0] - u.pos[0], e.pos[1] - u.pos[1]),
                        False,
                        why="skirmishers shoot at %s from %.0f m" % (e.nm, SKIRM_STAND_M),
                        slack=15.0,
                    )
                    continue
                self.out.discard(u.id)
                st.move(
                    u,
                    end_p,
                    fr.deg(),
                    True,
                    why="skirmishers go round to the ends of the line" + (" (enemy horse near)" if horse else ""),
                    slack=25.0,
                )
            return
        for u in mine:
            st.move(
                u,
                st.form.point(u.id, st.wline(self)),
                fr.deg(),
                False,
                why="skirmishers screen ahead of the line",
                slack=20.0,
            )

    def shoot_spot(self, u, foes, fighting):
        def seg_d(p, a, b):
            ax, az = b[0] - a[0], b[1] - a[1]
            L = ax * ax + az * az
            k = 0.0 if L == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * ax + (p[1] - a[1]) * az) / L))
            return dist(p, (a[0] + k * ax, a[1] + k * az))

        best = None
        horse = [h for h in foes if h.cl == CAV and not h.contact]
        for e in foes:
            d = dist(u.pos, e.pos)
            if e.cl == CAV or d > SKIRM_REACH_M or any(dist(e.pos, o.pos) < 60 for o in fighting):
                continue
            if d <= SKIRM_STAND_M:
                p = u.pos
            else:
                p = add(e.pos, ((u.pos[0] - e.pos[0]) / d, (u.pos[1] - e.pos[1]) / d), SKIRM_STAND_M)
            if any(dist(p, o.pos) < 50 or seg_d(o.pos, u.pos, p) < 40 for o in fighting) or any(
                dist(p, h.pos) < 150 for h in horse
            ):
                continue
            if best is None or d < best[0]:
                best = (d, p, e)
        return (best[1], best[2]) if best else None


class ReserveWing(Wing):
    kind = "reserve"

    def __init__(self, staff, units, traits):
        super().__init__(staff, "reserve", units, traits)
        self.mode = "follow"
        self.target = {}

    def tick(self, t):
        st = self.staff
        w = st.world
        fr = st.form.frame
        mine = [u for u in self.units if u.standing]
        for uid, tg in list(self.target.items()):
            if tg not in w.units or not w.units[tg].standing:
                self.target.pop(uid, None)
        self.prune_stale(t, self.target)
        task = self.task or {}
        taken = {}
        for tg in self.target.values():
            taken[tg] = taken.get(tg, 0) + 1

        def pick(u, pool, reach):
            pool = [e for e in pool if foot_may_fight(u, e)]
            free = [e for e in pool if taken.get(e.id, 0) == 0]
            e, d = nearest(free, u.pos)
            if not e or d >= reach:
                e, d = nearest(pool, u.pos, lambda x: taken.get(x.id, 0) < 2)
            if e and d < reach:
                taken[e.id] = taken.get(e.id, 0) + 1
                return e
            return None

        if self.mode == "commit" and task.get("wing") in st.wings:
            wing = st.wings[task["wing"]]
            wc = wing.centre()
            if not wc:
                return
            foes = [e for e in w.enemies(st.a) if dist(e.pos, wc) < 250]
            for k, u in enumerate(mine):
                if u.id in self.target:
                    continue
                e = pick(u, foes, 160)
                if e:
                    self.target[u.id] = e.id
                    st.order(u, "pa", t=e.id, why="reserve goes in for the %s: %s at %s" % (task["wing"], u.nm, e.nm))
                else:
                    ss = [st.form.slot[x.id][0] for x in wing.front if x.id in st.form.slot] or [fr.sd(wc)[0]]
                    s_c = sum(ss) / len(ss)
                    p = fr.pt(s_c + (k - (len(mine) - 1) / 2.0) * (u.w + 10.0), st.wline(wing) - self.doc["d2"] - 30.0)
                    st.move(u, p, fr.deg(), True, why="reserve marches to the %s" % task["wing"], slack=15.0)
            return
        if self.mode == "cover":
            side = task.get("side", "left")
            sign = -1 if side == "left" else 1
            end = st.form.left_end if sign < 0 else st.form.right_end
            for k, u in enumerate(mine):
                if u.id in self.target:
                    continue
                e = pick(u, w.enemies(st.a), 70)
                if e:
                    self.target[u.id] = e.id
                    st.order(u, "pa", t=e.id, why="reserve on the %s flank meets %s" % (side, e.nm))
                    continue
                p = fr.pt(end + sign * (30 + k * (u.w + 6)), st.wline(self) - 40)
                st.move(u, p, (fr.deg() + sign * 90) % 360, True, why="reserve covers the %s flank" % side)
            return
        for u in mine:
            if u.id in self.target:
                continue
            e = pick(u, w.enemies(st.a), 45)
            if e:
                self.target[u.id] = e.id
                st.order(u, "pa", t=e.id, why="reserve defends itself")
                continue
            st.move(
                u,
                st.form.point(u.id, st.wline(self)),
                fr.deg(),
                False,
                why="reserve follows behind the line",
                slack=25.0,
            )


class GuardWing(Wing):
    kind = "guard"

    def __init__(self, staff, unit, traits):
        super().__init__(staff, "guard", [unit], traits)
        self.every = 3.0
        self.place = "rear"
        self.target = None

    def tick(self, t):
        st = self.staff
        u = self.units[0]
        if not u.standing:
            return
        fr = st.form.frame
        if self.place.startswith("lead_cavalry"):
            return
        if self.target and (self.target not in st.world.units or not st.world.units[self.target].standing):
            self.target = None
        if self.mode == "join":
            if not self.target:
                fixed = [
                    e
                    for e in st.world.enemies(st.a)
                    if any(o.contact and o.foe == e.id for o in st.world.side(st.a, True))
                ]
                e, d = nearest(fixed, u.pos)
                if e and d < 400:
                    self.target = e.id
                    st.order(u, "at", t=e.id, why="the general himself goes into the fight at %s" % e.nm)
            return
        e, d = nearest(st.world.enemies(st.a), u.pos)
        if e and d < 110:
            p = add(u.pos, (u.pos[0] - e.pos[0], u.pos[1] - e.pos[1]), 120.0 / max(d, 1.0))
            st.move(u, p, fr.deg(), True, why="the general keeps out of reach", force=True)
            return
        place = self.place
        if place in st.wings:
            wc = st.wings[place].centre() or u.pos
            p = add(wc, (-fr.f[0], -fr.f[1]), 110)
        elif place == "centre":
            p = fr.pt(0, st.wline(self) - 80)
        else:
            p = fr.pt(0, st.wline(self) - st.doc["d3"] - 60)
        st.move(u, p, fr.deg(), False, why="the general takes his place (%s)" % place, slack=30.0)
