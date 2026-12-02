#!/usr/bin/env python3
"""Tests of cultures.py: config checks, install, personas, uninstall.

Usage: python3 test_cultures.py
"""

import atexit
import json
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
BATTLES = os.path.dirname(HERE)
ROOT = os.path.dirname(BATTLES)
COMMANDER = os.path.join(BATTLES, "commander")
sys.path.insert(0, BATTLES)
sys.path.insert(0, COMMANDER)
import cultures as BC
import hq_wings as W
import hq_general as G
import hq as HQM
tempfile.tempdir = tempfile.mkdtemp(prefix="tw_test_")   # every temp folder of this run goes here and is removed at exit
atexit.register(shutil.rmtree, tempfile.tempdir, True)

RESULTS = []
TMP = tempfile.mkdtemp(prefix="cultures_")
EXCFG = os.path.join(ROOT, "mods", "epirus", "battle", "battle_doctrine.json")
RULERS = os.path.join(ROOT, "characters", "rulers")


def check(cond, msg):
    RESULTS.append((bool(cond), msg))
    if not cond:
        print("FAIL " + msg)


def refused(edit, want):
    d = json.load(open(EXCFG))
    edit(d)
    p = os.path.join(TMP, "cfg_%d.json" % len(RESULTS))
    json.dump(d, open(p, "w"))
    for fn in os.listdir(os.path.dirname(EXCFG)):
        if fn.endswith(".md") and not os.path.exists(os.path.join(TMP, fn)):
            open(os.path.join(TMP, fn), "w").write(open(os.path.join(os.path.dirname(EXCFG), fn)).read())
    try:
        BC.load_config(p)
    except BC.ConfigError as e:
        return want in str(e), str(e)
    return False, "accepted"


before = {
    "culture_of": W.culture_of("rom_epirus"),
    "keys": sorted(W.CULTURE),
    "mean": sorted(W.Traits.MEAN),
    "hq_cof": HQM.culture_of,
    "plan": G.default_plan("macedon", {"risk": 5}),
}
cfg = BC.load_config(EXCFG)
e = cfg["cultures"]["epirote"]
check(
    e["doc"]["gap_k"] == 0.3
    and e["doc"]["second"] == W.CULTURE["macedon"]["second"]
    and e["doc"]["d2"] == W.CULTURE["macedon"]["d2"]
    and e["mean"]["boldness"] == 0.7
    and len(e["doctrine_text"].split()) <= 146,
    "the example config loads and takes base fields",
)
for edit, want, name in (
    (
        lambda d: d["cultures"]["epirote"]["doc"].update(phalanx_depth=16),
        "unknown doc field 'phalanx_depth'",
        "unknown field",
    ),
    (lambda d: d["cultures"]["epirote"]["doc"].update(second="beside"), "second must be one of", "bad choice"),
    (lambda d: d["cultures"]["epirote"]["doc"].update(relief="yes"), "relief must be true or false", "bad type"),
    (
        lambda d: d["cultures"]["epirote"]["plan"].update(pace="gallop"),
        "plan pace='gallop' is not allowed",
        "bad plan value",
    ),
    (lambda d: d["cultures"].update(rome={"base": "rome"}), "must be a new name", "a built-in name"),
    (lambda d: d["factions"].update(rom_epirus="atlantean"), "culture 'atlantean' is neither", "unknown culture"),
):
    ok, msg = refused(edit, want)
    check(ok, f"refused: {name} ({msg[:90]})")
long_md = os.path.join(TMP, "doctrine_long.md")
open(long_md, "w").write("# a heading\n" + " ".join(["word"] * 147) + "\n")
d = json.load(open(EXCFG))
d["cultures"]["epirote"]["doctrine"] = long_md
json.dump(d, open(os.path.join(TMP, "cfg_long.json"), "w"))
try:
    BC.load_config(os.path.join(TMP, "cfg_long.json"))
    ok = False
except BC.ConfigError as ex:
    ok = "adds 150 words (limit 149" in str(ex)
open(long_md, "w").write(" ".join(["word"] * 146) + "\n")
check(
    ok
    and BC.load_config(os.path.join(TMP, "cfg_long.json"))["cultures"]["epirote"]["doctrine_text"].count("word") == 146,
    "a doctrine of 147 words is refused, 146 is taken",
)

BC.install(EXCFG, HQM)
check(
    W.culture_of("rom_epirus") == "epirote"
    and HQM.culture_of("rom_epirus") == "epirote"
    and HQM.culture_of("rom_rome") == "rome"
    and HQM.culture_of("rom_macedon") == "macedon",
    "culture_of: rom_epirus is epirote, others unchanged",
)
check(
    W.CULTURE["epirote"]["gap_k"] == 0.3 and W.Traits.MEAN["epirote"]["boldness"] == 0.7,
    "hq_wings.CULTURE and Traits.MEAN hold epirote",
)
p = HQM.default_plan("epirote", {"risk": 9})
pm = G.default_plan("macedon", {"risk": 9})
check(
    p["main_effort"] == "right"
    and p["cavalry_mass"] == "right"
    and p["contingencies"] == pm["contingencies"]
    and p["general_place"] == pm["general_place"]
    and G.default_plan is HQM.default_plan
    and G.parse_plan(json.dumps(p), pm) is not None,
    "default_plan(epirote) is the Macedonian plan with changes",
)
EPI = (
    [("cav", "Gre_Companion_GEN", -300, 200, 60)]
    + [("inf", "Gre_Pike", -200, -60 + 40 * k, 160) for k in range(4)]
    + [("cav", "Gre_Thessalian_Cav", -220, 150, 60), ("cav", "Gre_Thessalian_Cav", -220, 190, 60)]
)
ROME = (
    [("inf", "Rom_GEN", 300, 0, 30)]
    + [("inf", "Rom_Hastati", 200, -90 + 60 * k, 120) for k in range(4)]
    + [("inf", "Rom_Principes", 240, -60 + 60 * k, 120) for k in range(3)]
    + [("inf", "Rom_Triarii", 280, -30 + 60 * k, 60) for k in range(2)]
)
gio = os.path.join(TMP, "gio")
os.makedirs(gio)
units, ex, snapu = [], [], []
for a, lst in ((1, EPI), (2, ROME)):
    for i, (cl, key, x, z, men) in enumerate(lst, 1):
        units.append(
            "D|a%d.1.%d|%d|1|%d|%d|%.1f|%.1f|0.0|%.1f|30.0" % (a, i, a, i, men, x, z, 90.0 if a == 1 else 270.0)
        )
        ex.append(
            "X|a=%d|r=1|i=%d|cl=%s|gen=%s|nm=%s|key=%s" % (a, i, cl, "1" if key.endswith("_GEN") else "0", key, key)
        )
        snapu.append("U|a%d.1.%d|%.1f|%.1f|0.0|%d|0|0|1|0|0" % (a, i, x, z, men))
open(os.path.join(gio, "battle_units.txt"), "w").write(
    "UNITS n=%d build=t\n%s\nEND %d\n" % (len(units), "\n".join(units), len(units))
)
open(os.path.join(gio, "battle_expect.txt"), "w").write("\n".join(ex) + "\n")
open(os.path.join(gio, "battle_snap.txt"), "w").write(
    "\n".join(
        ["SNAP seq=1 t=1.0 clk=1.0 ph=deploy calls=0 wrap=0 odd=0"]
        + ["A|%d|last=0|seq=1|run=x|ap=0|rej=0|exp=0|fb=0|q=0" % a for a in (1, 2)]
        + snapu
        + ["END 1"]
    )
    + "\n"
)
hq = HQM.HQ(
    gio + "/",
    None,
    {
        1: {"risk": 9, "patience": 2, "temper": 6, "stubborn": 4},
        2: {"risk": 4, "patience": 6, "temper": 3, "stubborn": 9},
    },
    {1: "Epirus", 2: "Rome"},
    {1: "rom_epirus", 2: "rom_rome"},
    seed=5,
    clock=lambda: 0.0,
)
hq.step()
s1, s2 = hq.staffs.get(1), hq.staffs.get(2)
check(
    s1 is not None
    and s1.culture == "epirote"
    and s1.doc is W.CULTURE["epirote"]
    and s1.form.doc is W.CULTURE["epirote"]
    and s1.plan["main_effort"] == "right"
    and s1.plan["cavalry_mass"] == "right",
    "Epirus gets the Epirote culture",
)
check(
    s2 is not None and s2.culture == "rome" and s2.doc is W.CULTURE["rome"],
    "the Roman side is unchanged (culture rome, Roman doc)",
)
staff_logs = [json.loads(l) for l in open(os.path.join(gio, "hq_log.jsonl")) if json.loads(l)["ev"] == "STAFF"]
check(
    [x.get("culture") for x in staff_logs][:2] == ["epirote", "rome"],
    "the HQ log names each side's culture (STAFF epirote, rome)",
)
pers = HQM.load_personas(RULERS, "rom_rome", "rom_epirus")
check(
    pers[2].startswith("You are Pyrrhus, son of Aeacides")
    and pers[2].endswith(e["doctrine_text"])
    and " Doctrine you follow: " in pers[2],
    "Epirus's side: config persona and doctrine file",
)
check(
    "against Epirus" in pers[1]
    and "Doctrine you follow:" in pers[1]
    and pers[1].startswith("You are Lucius Julius Libo"),
    "Rome's side: own persona, Roman doctrine, enemy Epirus: " + pers[1][:60],
)
plain = HQM.load_personas(RULERS, "rom_rome", "rom_macedon")
check(
    plain[1].startswith("You are Lucius Julius Libo") and "against Macedon" in plain[1],
    "Rome against Macedon: own personas as before",
)
BC.uninstall()
check(
    W.culture_of("rom_epirus") == before["culture_of"] == "rome"
    and sorted(W.CULTURE) == before["keys"]
    and sorted(W.Traits.MEAN) == before["mean"]
    and HQM.culture_of is before["hq_cof"]
    and G.default_plan("macedon", {"risk": 5}) == before["plan"],
    "uninstall(): commander is as it was",
)
r = subprocess.run(
    [sys.executable, os.path.join(COMMANDER, "tests", "test_hq.py")],
    capture_output=True,
    text=True,
    timeout=170,
    cwd=TMP,
    env=dict(os.environ, PYTHONDONTWRITEBYTECODE="1"),
)
check(
    r.returncode == 0 and "all pass" in r.stdout,
    "test_hq.py passes: " + (r.stdout.strip().splitlines() or ["?"])[-1],
)
egypt_cfg = json.load(open(EXCFG))
egypt_cfg["factions"].update(rom_ptolemaics="macedon", rom_nova_carthago="carthage")
egypt_cfg["personas"]["rom_nova_carthago"] = "You hold New Carthage for its council."
egypt_cfg["cultures"]["epirote"]["doctrine"] = os.path.join(os.path.dirname(EXCFG), egypt_cfg["cultures"]["epirote"]["doctrine"])
egypt_path = os.path.join(TMP, "egypt.json")
json.dump(egypt_cfg, open(egypt_path, "w"))
BC.install(egypt_path, HQM)
pe = HQM.load_personas(RULERS, "rom_rome", "rom_ptolemaics")
check(
    pe[2].startswith("You command the army of Egypt.")
    and pe[2].endswith(BC.builtin_doctrine("macedon"))
    and "rom_" not in pe[2],
    "Egypt: default persona and Macedonian doctrine: "
    + pe[2][:50],
)
check(
    "against Egypt" in pe[1] and "Ptolemaics" not in pe[1] and "rom_" not in pe[1],
    "Rome's persona names the enemy Egypt",
)
pn = HQM.load_personas(RULERS, "rom_rome", "rom_nova_carthago")
check(
    "against Nova Carthago" in pn[1]
    and "Nova_carthago" not in pn[1]
    and pn[2].startswith("You hold New Carthage")
    and "Doctrine you follow:" in pn[2],
    "Nova Carthago: enemy named, config persona, Carthaginian doctrine",
)
BC.uninstall()
code = (
    "import sys; sys.path.insert(0, %r); sys.path.insert(0, %r); import cultures as BC; BC.install(%r); import hq, hq_wings as W; "
    "patched = hq.culture_of('rom_epirus'); BC.uninstall(); print(patched, hq.culture_of is W.culture_of, hq.culture_of('rom_epirus'))"
) % (BATTLES, COMMANDER, EXCFG)
early = subprocess.run(
    [sys.executable, "-B", "-c", code],
    capture_output=True,
    text=True,
    timeout=60,
    env=dict(os.environ, PYTHONDONTWRITEBYTECODE="1"),
)
check(
    early.stdout.split() == ["epirote", "True", "rome"],
    "install() before hq import, then uninstall(): "
    + (early.stdout + early.stderr).strip()[-120:],
)
carthage_cfg = json.load(open(EXCFG))
carthage_cfg["cultures"]["epirote"]["plan_from"] = "carthage"
carthage_cfg["cultures"]["epirote"]["plan"] = {}
carthage_cfg["cultures"]["epirote"]["doctrine"] = os.path.join(os.path.dirname(EXCFG), carthage_cfg["cultures"]["epirote"]["doctrine"])
carthage_path = os.path.join(TMP, "carthage_plan.json")
json.dump(carthage_cfg, open(carthage_path, "w"))
BC.install(carthage_path, HQM)
check(
    HQM.default_plan("epirote", {"risk": 5}) == G.default_plan("rome", {"risk": 5}),
    "plan_from carthage takes the commander's Carthage plan",
)
BC.uninstall()
n_ok = sum(1 for x in RESULTS if x[0])
print(f"{n_ok} checks pass" if n_ok == len(RESULTS) else f"{len(RESULTS) - n_ok} of {len(RESULTS)} checks FAILED")
sys.exit(0 if n_ok == len(RESULTS) else 1)
