"""Formation drill: forms pike walls and phalanxes before contact and unforms them when the unit must move."""

import os

from hq_core import CAV, dist

DRILL = ("form_pike_wall", "form_hoplite_phalanx")
FORM_M = 120.0
FORM_CAV_M = 250.0
FORM_CAV_NEAR_M = 150.0
CHARGE_MS = 6.0
SURE_M = 60.0
OFF_M = 300.0
OFF_QUIET_S = 20.0
OFF_MODES = ("advance", "attack", "pursue", "fall_back")
WAIT_S = 10.0  # before an unanswered order is sent again
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def load_abilities(path=None):
    out = {}
    path = path or os.path.join(ROOT, "game", "data", "land_unit_abilities.txt")
    with open(path, encoding="utf-8") as f:
        for ln in f:
            if ln.startswith("#") or "|" not in ln:
                continue
            ab, key = [x.strip() for x in ln.split("|", 1)]
            out.setdefault(key.lower(), []).append(ab)
    return out


class FormDrill:
    def __init__(self, staff, table=None):
        self.staff = staff
        table = load_abilities() if table is None else table
        self.ab = {}
        for u in staff.world.side(staff.a):
            abs_ = table.get((u.key or "").lower(), [])
            pick = next((a for a in DRILL if a in abs_), None)
            if pick:
                self.ab[u.id] = pick
        self.unknown = set()
        self.unsure = set()
        self.sent = {}
        self.quiet_since = {}
        staff.log(0, "DRILL", units=self.ab, form_m=FORM_M, form_cav_m=FORM_CAV_M, sure_m=SURE_M)

    def near(self, u):
        d_any, d_cav = 9e9, 9e9
        for e in self.staff.world.enemies(self.staff.a):
            d = dist(u.pos, e.pos)
            d_any = min(d_any, d)
            if e.cl == CAV:
                if d <= FORM_CAV_NEAR_M:
                    d_cav = min(d_cav, d)
                elif d > 1.0:
                    closing = -((e.pos[0] - u.pos[0]) * e.vel[0] + (e.pos[1] - u.pos[1]) * e.vel[1]) / d
                    if closing >= CHARGE_MS:
                        d_cav = min(d_cav, d)
        return d_any, d_cav

    def tick(self, t):
        st = self.staff
        w = st.world
        if w.ph != "battle":
            return
        for uid, ab in self.ab.items():
            u = w.units[uid]
            if uid in self.unknown or u.st == 2:
                continue
            if u.st == 1:
                self.unknown.add(uid)
                st.log(t, "DRILL_LEFT", unit=uid, why="routed, formation unknown")
                continue
            on = (u.fm % 2) == 1
            s = self.sent.get(uid)
            if s and s[0] == u.fm and t - s[1] < WAIT_S:
                continue
            d_any, d_cav = self.near(u)
            if not on:
                if u.fm >= 3:
                    continue
                if d_any <= FORM_M or d_cav <= FORM_CAV_M:
                    why = "enemy %.0f m, horse %.0f m" % (d_any, d_cav if d_cav < 9e8 else -1)
                    if st.order(u, "fm", b=ab, on=1, why="DRILL %s forms %s (%s)" % (u.nm, ab, why), force=True):
                        self.sent[uid] = (u.fm, t)
                        if min(d_any, d_cav) < SURE_M:
                            self.unsure.add(uid)
                        else:
                            self.unsure.discard(uid)
                        st.log(
                            t,
                            "DRILL_FORM",
                            unit=uid,
                            ability=ab,
                            enemy_m=round(d_any),
                            horse_m=round(d_cav) if d_cav < 9e8 else None,
                            sure=uid not in self.unsure,
                        )
                continue
            if uid in self.unsure:
                continue
            if d_any > OFF_M and d_cav > OFF_M:
                self.quiet_since.setdefault(uid, t)
            else:
                self.quiet_since.pop(uid, None)
                continue
            wm = next((x.mode for x in st.wings.values() if u in x.units), None)
            if t - self.quiet_since[uid] >= OFF_QUIET_S and wm in OFF_MODES:
                if st.order(
                    u,
                    "fm",
                    b=ab,
                    on=0,
                    why="DRILL %s unforms to march (wing %s, no enemy within %.0f m for %.0f s)"
                    % (u.nm, wm, OFF_M, OFF_QUIET_S),
                    force=True,
                ):
                    self.sent[uid] = (u.fm, t)
                    self.quiet_since.pop(uid, None)
                    st.log(t, "DRILL_UNFORM", unit=uid, ability=ab, wing_mode=wm)
