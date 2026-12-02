#!/usr/bin/env python3
"""Tests of armies.py, expect.py and make_start.py.

Usage: python3 test_armies.py
"""

import atexit
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
from xml.dom import minidom

HERE = os.path.dirname(os.path.abspath(__file__))
SA = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(SA))
sys.path.insert(0, SA)
import armies as G
import expect as E
tempfile.tempdir = tempfile.mkdtemp(prefix="tw_test_")   # every temp folder of this run goes here and is removed at exit
atexit.register(shutil.rmtree, tempfile.tempdir, True)

PASS = 0


def check(c, m):
    global PASS
    if not c:
        raise AssertionError("FAIL: " + m)
    PASS += 1


def lua_compiles(path):
    if shutil.which("luac5.1"):
        return subprocess.call(["luac5.1", "-p", path]) == 0
    if shutil.which("luajit"):
        return subprocess.call(["luajit", "-b", path, os.devnull]) == 0
    raise AssertionError("FAIL: no luac5.1 or luajit to check Lua syntax (brew install luajit)")


TEMPLATE_KEYS = set()
for f in os.listdir(G.TEMPLATES):
    TEMPLATE_KEYS |= set(re.findall(r'unit_type type="([^"]+)"', open(os.path.join(G.TEMPLATES, f)).read()))
LATE = {
    "Rom_Legionary_Cohort",
    "Rom_Eagle_Cohort",
    "Rom_Onager",
    "Rom_Legionary_Cav",
    "Gre_Sarissa_Cav",
    "Gre_Thorax_Pike",
    "Gre_Levy_Pike",
    "Gre_Silver_Shield_Pike",
    "Gre_Bronze_Shield_Pike",
}
CASES = [
    ("pydna", "rome", "macedon"),
    ("raphia", "rome", "macedon"),
    ("cannae", "rome", "carthage"),
    ("raphia", "rome", "carthage"),
]


def problems(xml, template_path, who):
    P = []
    head, sides, tail = G.read_template(template_path)
    t = open(template_path).read()
    al = re.findall(r'<alliance id="(\d+)">(.*?)</alliance>', xml, re.S)
    if len(al) != 2:
        return ["not 2 alliances"]
    if xml[xml.index("<battle_description>") :] != t[t.index("<battle_description>") :]:
        P.append("tail changed")
    for i, (idx, blk) in enumerate(al):
        fac = re.search(r"<faction>([^<]*)", blk).group(1)
        if fac != G.FACTION_KEY[who[i]]:
            P.append("faction side %d" % i)
        units = re.findall(
            r'<unit num_soldiers="(\d+)" script_name="([^"]+)">\s*<unit_type type="([^"]+)"/>\s*<position x="(-?[\d.]+)" y="(-?[\d.]+)"/>\s*<orientation radians="([\d.]+)"/>',
            blk,
        )
        if len(units) != len(re.findall(r"<unit ", blk)):
            P.append("unit parse side %d" % i)
        names = [u[1] for u in units]
        if len(set(names)) != len(names):
            P.append("script_name not unique side %d" % i)
        if not units or "<general>" not in blk.split("</unit>")[0]:
            P.append("first unit is not the general, side %d" % i)
        for u in units:
            if u[2] not in TEMPLATE_KEYS:
                P.append("unit_type %s not in the game xmls" % u[2])
            if u[2] in LATE:
                P.append("unit_type %s is not 272 BC" % u[2])
            if not G.inside(sides[i]["poly"], float(u[3]), float(u[4])):
                P.append("%s outside deployment area" % u[1])
        cx = sum(float(u[3]) for u in units) / len(units)
        cy = sum(float(u[4]) for u in units) / len(units)
        ex, ey = G.centroid(sides[1 - i]["poly"])
        want = math.atan2(ex - cx, ey - cy) % (2 * math.pi)
        got = float(units[0][5])
        if abs((want - got + math.pi) % (2 * math.pi) - math.pi) > 0.3:
            P.append("side %d faces the wrong way (%.2f vs %.2f)" % (i, got, want))
    return P


def gen(slot, a, b, d):
    G.main(["--slot", slot, "--a", a, "--b", b, "--out", d])
    return os.path.join(d, G.SLOTS[slot])


def test_xml():
    tmp = tempfile.mkdtemp()
    for slot, a, b in CASES:
        d = os.path.join(tmp, "%s_%s_%s" % (slot, a, b))
        xp = gen(slot, a, b, d)
        xml = open(xp).read()
        order = [
            re.search(r"<faction>([^<]*)", blk).group(1)
            for _, blk in re.findall(r'<alliance id="(\d+)">(.*?)</alliance>', xml, re.S)
        ]
        who = [k for f in order for k, v in G.FACTION_KEY.items() if v == f]
        P = problems(xml, os.path.join(G.TEMPLATES, G.SLOTS[slot]), who)
        check(P == [], "%s: %s" % (d, P))
        n = len(re.findall(r"<unit ", xml))
        check(30 <= n <= 45, "unit count %d" % n)
        minidom.parseString(xml.encode("utf-8"))


def test_sides_order():
    d = tempfile.mkdtemp()
    G.main(["--slot", "cannae", "--a", "rome", "--b", "carthage", "--out", d])
    f = re.findall(r"<faction>([^<]*)", open(os.path.join(d, "cn_battle.xml")).read())
    check(f == ["rom_carthage", "rom_rome"], "cannae keeps the template's order %s" % f)
    d = tempfile.mkdtemp()
    G.main(["--slot", "pydna", "--a", "macedon", "--b", "rome", "--out", d])
    f = re.findall(r"<faction>([^<]*)", open(os.path.join(d, "py_battle.xml")).read())
    check(f == ["rom_rome", "rom_macedon"], "pydna keeps the template's order %s" % f)


def test_expect():
    d = tempfile.mkdtemp()
    xp = gen("pydna", "rome", "macedon", d)
    lines = E.expect_lines(open(xp).read(), "rome", "macedon")
    check(len(lines) == len(G.ARMIES["rome"]) + len(G.ARMIES["macedon"]), "one expect line per unit")
    check(sum(1 for l in lines if "|gen=1|" in l) == 2, "one general a side")
    rec = os.path.join(ROOT, "battles", "commander", "tests", "records", "battle_expect.txt")
    check(open(rec).read() == "\n".join(lines) + "\n", "the expect file equals the recorded one")


def test_make_start():
    d = tempfile.mkdtemp()
    blk = os.path.join(d, "b.lua")
    fe = os.path.join(d, "f.lua")
    open(blk, "w").write('BLOCK_MARK_1 = 1\nBB.build_id = "BUILD_ID_PLACEHOLDER"\n')
    open(fe, "w").write('local SA_BUILD_ID = "SA_BUILD_ID_PLACEHOLDER"\n')
    out = os.path.join(d, "out")
    subprocess.check_call(
        [sys.executable, os.path.join(SA, "make_start.py"), blk, os.path.join(SA, "start_template.lua"), fe, out],
        stdout=subprocess.DEVNULL,
    )
    s = open(os.path.join(out, "py_start.lua")).read()
    check(
        "BLOCK_MARK_1" in s and "--@@BATTLE_BLOCK@@" not in s and "PLACEHOLDER" not in s,
        "script inserted at the marker and stamped",
    )
    check(s.index("BLOCK_MARK_1") < s.index("setup_battle"), "script before the set-up")
    check(lua_compiles(os.path.join(out, "py_start.lua")), "start lua compiles")
    check(lua_compiles(os.path.join(out, "frontend.lua")), "front end compiles")
    bid = open(os.path.join(out, "build_id.txt")).read().strip()
    check(
        re.fullmatch(r"[0-9a-f]{32}", bid) and bid in open(os.path.join(out, "frontend.lua")).read(),
        "front end stamped with its own md5",
    )


if __name__ == "__main__":
    try:
        test_xml()
        test_sides_order()
        test_expect()
        test_make_start()
    except AssertionError as e:
        print(e)
        print("FAILED after %d checks" % PASS)
        sys.exit(1)
    print("%d checks pass" % PASS)
