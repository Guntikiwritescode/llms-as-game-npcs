"""File parsing, geometry and the order of battle for hq.py."""

import math
import os
import re

FOOT, CAV, MSL = "inf", "cav", "msl"


def read_text(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return None


def atomic_write(path, text):
    tmp = path + ".hq.tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(text)
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)


def parse_expect(text):
    out = {}
    for ln in (text or "").splitlines():
        if not ln.startswith("X|"):
            continue
        d = dict(p.split("=", 1) for p in ln.split("|")[1:] if "=" in p)
        if "a" in d and "i" in d:
            uid = "a%s.%s.%s" % (d["a"], d.get("r", "1"), d["i"])
            out[uid] = {
                "cl": d.get("cl", FOOT),
                "gen": d.get("gen") == "1",
                "key": d.get("key", ""),
                "nm": d.get("nm", uid),
            }
    return out


def parse_units(text):
    if not text or not text.startswith("UNITS "):
        return None
    lines = text.strip().splitlines()
    m = re.match(r"UNITS n=(\d+)", lines[0])
    if not m or lines[-1] != "END %s" % m.group(1):
        return None
    out = {}
    for ln in lines[1:-1]:
        p = ln.split("|")
        if p[0] != "D" or len(p) != 11:
            continue
        out[p[1]] = {
            "a": int(p[2]),
            "r": int(p[3]),
            "i": int(p[4]),
            "men0": float(p[5]),
            "x": float(p[6]),
            "z": float(p[7]),
            "y": float(p[8]),
            "bear": float(p[9]),
            "w": float(p[10]),
        }
    return out if len(out) == int(m.group(1)) else None


def parse_snap(text):
    if not text or not text.startswith("SNAP "):
        return None
    lines = text.strip().splitlines()
    head = dict(p.split("=", 1) for p in lines[0].split()[1:] if "=" in p)
    try:
        seq = int(head["seq"])
    except (KeyError, ValueError):
        return None
    if lines[-1] != "END %d" % seq:
        return None
    snap = {
        "seq": seq,
        "t": float(head.get("t", 0)),
        "clk": float(head.get("clk", 0)),
        "ph": head.get("ph", "?"),
        "sides": {},
        "units": {},
    }
    for ln in lines[1:-1]:
        p = ln.split("|")
        if p[0] == "A" and len(p) >= 8:
            d = dict(x.split("=", 1) for x in p[2:] if "=" in x)
            snap["sides"][int(p[1])] = {
                "last": int(d.get("last", 0)),
                "run": d.get("run"),
                "fb": d.get("fb") == "1",
            }
        elif p[0] == "U" and len(p) == 11:
            snap["units"][p[1]] = (
                float(p[2]),
                float(p[3]),
                float(p[4]),
                int(p[5]),
                int(p[6]),
                int(p[7]),
                int(p[8]),
                int(p[9]),
                int(p[10]),
            )
    return snap


def dist(a, b):
    return math.hypot(a[0] - b[0], a[1] - b[1])


# bearing in degrees: 0 = +z, 90 = +x (the game's convention)
def deg_of(dx, dz):
    return math.degrees(math.atan2(dx, dz)) % 360.0


def vec_of(deg):
    r = math.radians(deg)
    return (math.sin(r), math.cos(r))


def right_of(f):
    return (f[1], -f[0])


def add(p, v, k=1.0):
    return (p[0] + v[0] * k, p[1] + v[1] * k)


def centroid(points):
    pts = [p for p in points if p]
    if not pts:
        return None
    return (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))


class Unit:
    def __init__(self, uid, d, ex):
        self.id = uid
        self.a = d["a"]
        self.men0 = max(d["men0"], 1.0)
        self.pos = (d["x"], d["z"])
        self.y = d["y"]
        self.bear0 = d["bear"]
        self.w = max(d["w"], 10.0)
        self.cl = (ex or {}).get("cl", FOOT)
        self.gen = (ex or {}).get("gen", False)
        self.key = (ex or {}).get("key", "")
        self.nm = (ex or {}).get("nm", uid)
        self.men = self.men0
        self.st = 0
        self.o = 0
        self.vis = 1
        self.trail = []
        self.vel = (0.0, 0.0)
        self.face = self.bear0
        self.contact = False
        self.contact_s = 0.0
        self.men_at_contact = self.men
        self.loss_win = []
        self.foe = None
        self.foe_d = 9e9
        self.fm = 0
        self.inpl = 0

    @property
    def standing(self):
        return self.st == 0

    @property
    def frac(self):
        return self.men / self.men0

    def recent_loss(self, now, secs=15.0):
        old = [m for (t, m) in self.loss_win if now - t <= secs]
        return (old[0] - self.men) / self.men0 if old else 0.0


class World:
    def __init__(self, units_d, expect_d):
        self.units = {uid: Unit(uid, d, expect_d.get(uid)) for uid, d in units_d.items()}
        self.t = 0.0
        self.clk = 0.0
        self.ph = "deploy"
        self.snap = None
        self.fwd = {}
        for a in (1, 2):
            own = centroid([u.pos for u in self.side(a)])
            other = centroid([u.pos for u in self.side(3 - a)])
            if own and other:
                self.fwd[a] = vec_of(deg_of(other[0] - own[0], other[1] - own[1]))
            else:
                self.fwd[a] = vec_of(0.0 if a == 1 else 180.0)

    def side(self, a, standing=False):
        return [u for u in self.units.values() if u.a == a and (u.standing or not standing) and u.st != 2]

    def enemies(self, a):
        mine = [u.pos for u in self.units.values() if u.a == a and u.standing]
        out = []
        for u in self.units.values():
            if u.a != a and u.standing:
                if u.vis or any(dist(u.pos, p) < 80 for p in mine):
                    out.append(u)
        return out

    def all_enemies(self, a):
        return [u for u in self.units.values() if u.a != a and u.standing]

    def update(self, snap):
        dt = snap["t"] - self.t if self.snap else 0.0
        self.t, self.clk, self.ph, self.snap = snap["t"], snap["clk"], snap["ph"], snap
        for uid, (x, z, y, men, st, o, vis, fm, pl) in snap["units"].items():
            u = self.units.get(uid)
            if not u:
                continue
            u.pos, u.men, u.st, u.o, u.vis, u.fm, u.inpl = (x, z), float(men), st, o, vis, fm, pl
            if y:
                u.y = y
            u.trail.append((self.t, x, z))
            u.trail = [p for p in u.trail if self.t - p[0] <= 12.0]
            u.loss_win.append((self.t, u.men))
            u.loss_win = [p for p in u.loss_win if self.t - p[0] <= 20.0]
            if len(u.trail) >= 2 and u.trail[-1][0] > u.trail[0][0]:
                t0, x0, z0 = u.trail[0]
                k = 1.0 / (self.t - t0)
                u.vel = ((x - x0) * k, (z - z0) * k)
        for u in self.units.values():
            if not u.standing:
                u.contact = False
                continue
            best, bd = None, 9e9
            for e in self.all_enemies(u.a):
                d = dist(u.pos, e.pos)
                if d < bd:
                    best, bd = e, d
            u.foe, u.foe_d = (best.id if best else None), bd
            was = u.contact
            u.contact = best is not None and bd <= 18.0 + min(u.w, best.w) / 2.0
            if u.contact and not was:
                u.men_at_contact = u.men
            if u.contact:
                u.contact_s += dt
                if best:
                    u.face = deg_of(best.pos[0] - u.pos[0], best.pos[1] - u.pos[1])
            else:
                u.contact_s = max(0.0, u.contact_s - 0.5 * dt)
                sp = math.hypot(*u.vel)
                if sp > 0.8:
                    u.face = deg_of(u.vel[0], u.vel[1])


class Frame:
    def __init__(self, origin, fwd):
        self.o = origin
        self.f = fwd
        self.r = right_of(fwd)

    def sd(self, p):
        dx, dz = p[0] - self.o[0], p[1] - self.o[1]
        return (dx * self.r[0] + dz * self.r[1], dx * self.f[0] + dz * self.f[1])

    def pt(self, s, d):
        return (self.o[0] + self.r[0] * s + self.f[0] * d, self.o[1] + self.r[1] * s + self.f[1] * d)

    def deg(self):
        return deg_of(self.f[0], self.f[1])


LINE_OF_KEY = [
    (r"Hastati", 1),
    (r"Principes", 2),
    (r"Triarii", 3),
    (r"Pike|Phalang|Foot_Companions|Pezhetairoi", 1),
    (r"Thureos|Hoplite|Hypaspist|Spear", 2),
]


def line_of(u):
    for pat, n in LINE_OF_KEY:
        if re.search(pat, u.key or "", re.I):
            return n
    return None


def rows_by_depth(units, frame, gap=15.0):
    srt = sorted(units, key=lambda u: -frame.sd(u.pos)[1])
    rows, cur, last = [], [], None
    for u in srt:
        d = frame.sd(u.pos)[1]
        if last is not None and last - d > gap and cur:
            rows.append(cur)
            cur = []
        cur.append(u)
        last = d
    if cur:
        rows.append(cur)
    return rows


class Order:

    def __init__(self, world, a):
        self.a = a
        own = world.side(a)
        cen = centroid([u.pos for u in own if u.cl == FOOT] or [u.pos for u in own])
        self.frame = Frame(cen, world.fwd[a])
        self.general = next((u for u in own if u.gen), None)
        foot = [u for u in own if u.cl == FOOT and u is not self.general]
        cav = [u for u in own if u.cl == CAV and u is not self.general]
        self.msl = [u for u in own if u.cl == MSL]
        lines = {1: [], 2: [], 3: []}
        known = [u for u in foot if line_of(u)]
        if len(known) >= max(2, len(foot) // 2):
            for u in foot:
                lines[line_of(u) or 2].append(u)
        else:
            rows = rows_by_depth(foot, self.frame)
            for k, row in enumerate(rows):
                lines[min(k + 1, 3)].extend(row)
        if not lines[1] and lines[2]:
            lines[1], lines[2] = lines[2], []
        self.lines = lines
        f = self.frame
        front = sorted(lines[1], key=lambda u: f.sd(u.pos)[0])
        n = len(front)
        if n >= 6:
            k = n // 3
            parts = {"left": front[:k], "centre": front[k : n - k], "right": front[n - k :]}
        elif n >= 2:
            k = n // 2
            parts = {"left": front[:k], "right": front[k:]}
        else:
            parts = {"centre": front}
        self.wings = {}
        for name, us in parts.items():
            if us:
                self.wings[name] = {"front": us, "second": []}
        names = [n for n in ("left", "centre", "right") if n in self.wings]
        sec = sorted(lines[2], key=lambda u: f.sd(u.pos)[0])
        nfront = sum(len(self.wings[n]["front"]) for n in names)
        k = 0
        for j, n in enumerate(names):
            share = (
                len(sec) - k
                if j == len(names) - 1
                else int(round(len(sec) * len(self.wings[n]["front"]) / float(max(nfront, 1))))
            )
            self.wings[n]["second"] = sec[k : k + share]
            k += share
        self.reserve = list(lines[3])
        self.cav = {"left": [], "right": []}
        mid = centroid([u.pos for u in front]) or cen
        ms = f.sd(mid)[0]
        for u in cav:
            self.cav["left" if f.sd(u.pos)[0] < ms else "right"].append(u)
