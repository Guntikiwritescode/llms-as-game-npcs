#!/usr/bin/env python3
"""Write the battle xml of a stand-alone battle: two armies placed in a historic battle's deployment areas.

Usage: python3 armies.py --slot cannae|pydna|raphia --a rome --b carthage --out OUTDIR [--templates DIR]
Writes OUTDIR/<xx>_battle.xml; the rest of the xml (deployment areas, cameras, terrain, weather) comes from the slot's template in game/files/battles.
"""

import argparse
import math
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TEMPLATES = os.path.join(ROOT, "game", "files", "battles")

SLOTS = {"raphia": "ra_battle.xml", "cannae": "cn_battle.xml", "pydna": "py_battle.xml"}
FACTION_KEY = {"rome": "rom_rome", "carthage": "rom_carthage", "macedon": "rom_macedon"}
PREFIX = {"rome": "Rom", "carthage": "Car", "macedon": "Mac"}

# (unit_type key, soldiers, width metres, role)
# roles: gen (commander, first in list), skirm (front), line (main rows), cav (wings), ele (front gaps)
ARMIES = {
    # Rome: manipular legion
    "rome": [("Rom_Legatus", 40, 20.0, "gen")]
    + [("Rom_Velites", 120, 25.0, "skirm")] * 3
    + [("Rom_Hastati", 160, 21.0, "line")] * 5
    + [("Rom_Principes", 160, 21.0, "line")] * 4
    + [("Rom_Triarii", 160, 21.0, "line")] * 2
    + [("Rom_Equites", 80, 26.1, "cav")] * 2
    + [("Aux_Ita_Socii_Equites_Extraordinarii", 80, 26.1, "cav")] * 1,
    # Carthage: citizen and Libyan spears, mercenaries, Numidian horse, elephants
    "carthage": [("Car_General", 40, 20.0, "gen")]
    + [("Mer_Ibe_Balearic_Slingers", 120, 25.0, "skirm")] * 1
    + [("Afr_War_Elephants", 18, 30.5, "ele")] * 2
    + [("Car_Hoplites", 160, 21.0, "line")] * 4
    + [("Car_Libyan_Infantry", 160, 21.0, "line")] * 3
    + [("Car_Libyan_Hoplites", 160, 21.0, "line")] * 2
    + [("Mer_Gal_Warriors", 160, 21.0, "line")] * 2
    + [("Mer_Ibe_Sword", 160, 21.0, "line")] * 2
    + [("Car_Cav", 80, 26.1, "cav")] * 2
    + [("Mer_Num_Cav", 80, 26.1, "cav")] * 2,
    # Macedon: pike phalanx, thureos spearmen, peltasts, companion and Thessalian horse, Gallic mercenaries
    "macedon": [("Gre_Companion_Cav", 40, 20.7, "gen")]
    + [("Gre_Javelinmen", 120, 25.0, "skirm")] * 1
    + [("Gre_Peltasts", 120, 25.0, "skirm")] * 1
    + [("Mer_Gre_Cretan_Archers", 120, 25.0, "skirm")] * 1
    + [("Gre_Pike", 160, 29.5, "line")] * 6
    + [("Gre_Foot_Companions", 160, 21.0, "line")] * 1
    + [("Gre_Thureos_Spears", 160, 21.0, "line")] * 2
    + [("Gre_Hoplites", 160, 21.0, "line")] * 2
    + [("Gre_Agrianian_Axemen", 120, 21.0, "line")] * 1
    + [("Mer_Gal_Warriors", 160, 21.0, "line")] * 2
    + [("Gre_Thessalian_Cav", 80, 26.1, "cav")] * 2,
}


def read_template(path):
    t = open(path, encoding="utf-8").read()
    alls = re.findall(r'<alliance id="(\d+)">(.*?)</alliance>', t, re.S)
    if len(alls) != 2:
        raise SystemExit("template must hold 2 alliances: %s" % path)
    head = t[: t.index('<alliance id="0">')]
    tail = t[t.index("<battle_description>") :]
    sides = []
    for idx, blk in alls:
        da = re.search(r"<deployment_area>(.*?)</deployment_area>", blk, re.S).group(1)
        poly = [(float(x), float(y)) for x, y in re.findall(r"<position x=['\"](-?[\d.]+)['\"] y=['\"](-?[\d.]+)", da)]

        def grab(tag):
            m = re.search(r"<%s\b[^>]*/>" % tag, blk)
            return m.group(0) if m else ""

        gen = re.search(r"<general>.*?</general>", blk, re.S)
        sides.append(
            {
                "poly": poly,
                "area": re.search(r"<deployment_area>.*?</deployment_area>", blk, re.S).group(0),
                "cam_start": grab("camera_start_position"),
                "cam_target": grab("camera_target_position"),
                "hints": grab("campaign_ai_battle_hints"),
                "rout": re.search(r"<rout_position[^>]*?(?:/>|>\s*</rout_position>)", blk).group(0),
                "faction": re.search(r"<faction>([^<]*)</faction>", blk).group(1),
                "general": gen.group(0) if gen else "",
            }
        )
    return head, sides, tail


def centroid(poly):
    return (sum(p[0] for p in poly) / len(poly), sum(p[1] for p in poly) / len(poly))


def inside(poly, x, y):
    c = False
    n = len(poly)
    for i in range(n):
        x1, y1 = poly[i]
        x2, y2 = poly[(i + 1) % n]
        if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:
            c = not c
    return c


def layout(army, poly, enemy_poly, margin=6.0):
    """Return [(type, soldiers, width, x, y, orientation)] with unit centres inside poly; orientation is atan2(dx, dy) toward the enemy's centre."""
    cx, cy = centroid(poly)
    ex, ey = centroid(enemy_poly)
    d = math.hypot(ex - cx, ey - cy)
    fx, fy = (ex - cx) / d, (ey - cy) / d  # forward (toward enemy)
    lx, ly = -fy, fx  # lateral
    orient = math.atan2(fx, fy) % (2 * math.pi)
    proj = [(p[0] - cx) * lx + (p[1] - cy) * ly for p in poly]
    lat_half = (max(proj) - min(proj)) / 2.0
    scale = 1.0
    for _ in range(12):
        out = _place(army, cx, cy, fx, fy, lx, ly, lat_half, scale)
        if all(inside(poly, x, y) for (_, _, _, x, y) in out):
            return [(t, m, w, x, y, orient) for (t, m, w, x, y) in out]
        scale *= 0.85
    raise SystemExit("army does not fit the deployment area even at scale %.2f" % scale)


def _place(army, cx, cy, fx, fy, lx, ly, lat_half, s):
    gap, rowgap = 3.0 * s, 28.0 * s
    gen = [u for u in army if u[3] == "gen"]
    skirm = [u for u in army if u[3] == "skirm"]
    ele = [u for u in army if u[3] == "ele"]
    line = [u for u in army if u[3] == "line"]
    cav = [u for u in army if u[3] == "cav"]
    pts = []

    def row(units, f_off, centre=0.0):
        tot = sum(u[2] + gap for u in units) - gap
        l = centre - tot / 2.0
        for u in units:
            l += u[2] / 2.0
            pts.append((u[0], u[1], u[2], cx + fx * f_off + lx * l, cy + fy * f_off + ly * l))
            l += u[2] / 2.0 + gap

    cap = max(3, int(1.5 * lat_half * 0.8 / (21.0 + gap)))
    rows = [line[i : i + cap] for i in range(0, len(line), cap)]
    row(skirm, 45.0 * s)
    for i, r in enumerate(rows):
        row(r, -i * rowgap)
    if ele:
        row(ele, 20.0 * s)
    first = rows[0] if rows else []
    half = (sum(u[2] + gap for u in first)) / 2.0 + 25.0 * s
    left, right = cav[::2], cav[1::2]
    for side, grp in ((-1, left), (1, right)):
        l = side * half
        for u in grp:
            l += side * (u[2] / 2.0)
            pts.append((u[0], u[1], u[2], cx - fx * 10.0 * s + lx * l, cy - fy * 10.0 * s + ly * l))
            l += side * (u[2] / 2.0 + gap)
    row(gen, -(len(rows) + 0.3) * rowgap)
    gen_t = gen[0][0] if gen else None
    pts.sort(key=lambda p: 0 if (p[0] == gen_t and gen) else 1)
    return pts


def unit_xml(name, t, men, w, x, y, o, exp, general=None):
    caps = ""
    gen = ""
    if general is not None:
        caps = "<special_ability>com_rally</special_ability>\n\t\t\t\t\t<special_ability>com_inspire_unit</special_ability>"
        gen = "\n\t\t\t\t" + general
    return (
        '\t\t\t<unit num_soldiers="%d" script_name="%s">\n'
        '\t\t\t\t<unit_type type="%s"/>\n'
        '\t\t\t\t<position x="%.2f" y="%.2f"/>\n'
        '\t\t\t\t<orientation radians="%.2f"/>\n'
        '\t\t\t\t<width metres="%.2f"/>\n'
        "\t\t\t\t<unit_capabilities>\n\t\t\t\t\t%s\n\t\t\t\t</unit_capabilities>%s\n"
        '\t\t\t\t<unit_experience level="%d"/>\n'
        "\t\t\t</unit>\n"
    ) % (men, name, t, x, y, o, w, caps, gen, exp)


def build_xml(template_path, a, b):
    head, sides, tail = read_template(template_path)
    # keep the template's side order, so the general's name stays right
    if sides[0]["faction"] == FACTION_KEY[b] or sides[1]["faction"] == FACTION_KEY[a]:
        a, b = b, a
    parts = [head]
    for i, (who, other) in enumerate(((a, b), (b, a))):
        s = sides[i]
        lay = layout(ARMIES[who], s["poly"], sides[1 - i]["poly"])
        parts.append(
            '\t<alliance id="%d">\n\t\t<army>\n\t\t\t<faction>%s</faction>\n\n\t\t\t%s\n\n\t\t\t%s\n\t\t\t%s\n'
            % (i, FACTION_KEY[who], s["area"], s["cam_start"], s["cam_target"])
        )
        if s["hints"]:
            parts.append("\t\t\t%s\n" % s["hints"])
        parts.append("\n")
        for k, (t, men, w, x, y, o) in enumerate(lay):
            gen = s["general"] if k == 0 else None
            parts.append(unit_xml("%s_%02d" % (PREFIX[who], k + 1), t, men, w, x, y, o, 3 if k == 0 else 1, gen))
        parts.append(
            "\t\t</army>\n\n\t\t<victory_condition>\n\t\t\t<kill_or_rout_enemy></kill_or_rout_enemy>\n"
            "\t\t</victory_condition>\n\n\t\t%s\n\t</alliance>\n\n" % s["rout"]
        )
    parts.append("\t" + tail)
    return "".join(parts)


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--slot", required=True, choices=sorted(SLOTS))
    ap.add_argument("--a", required=True, choices=sorted(ARMIES))
    ap.add_argument("--b", required=True, choices=sorted(ARMIES))
    ap.add_argument("--out", required=True)
    ap.add_argument("--templates", default=TEMPLATES)
    ns = ap.parse_args(argv)
    xml_name = SLOTS[ns.slot]
    xml = build_xml(os.path.join(ns.templates, xml_name), ns.a, ns.b)
    os.makedirs(ns.out, exist_ok=True)
    path = os.path.join(ns.out, xml_name)
    open(path, "w", encoding="utf-8", newline="\n").write(xml)
    return 0


if __name__ == "__main__":
    sys.exit(main())
