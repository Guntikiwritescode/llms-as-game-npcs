"""Builds owners/positions/adjacency/leaders JSON from the Rome II ESF files.
Usage: python3 esf_extract.py [STARTPOS MAP_DATA NAMES_TSV OUTDIR]  (defaults: game/files/..., game/data)
"""
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from esf_decode import Rec, load

def read_names(path):
    d = {}
    for l in open(path, encoding="utf-8"):
        p = l.rstrip("\n").split("\t")
        if len(p) >= 2: d[p[0]] = p[1]
    return d

def startpos_world(root):
    return root.recs("CAMPAIGN_ENV")[0].recs("CAMPAIGN_MODEL")[0].recs("WORLD")[0]

def owners_from(root):
    pre = root.recs("CAMPAIGN_PREOPEN_MAP_INFO")[0]
    ro = pre.recs("REGION_OWNERSHIPS_BY_THEATRE")[0].recs("REGION_OWNERSHIPS")[0]
    a = {g[0]: g[1] for g in ro.groups}
    w = startpos_world(root)
    b, rid = {}, {}
    for g in w.recs("REGION_MANAGER")[0].recs("REGIONS_ARRAY")[0].groups:
        r = g[0]; v = r.vals()
        rid[v[1]] = v[0]; b[v[1]] = v
    return a, b, rid

def build(startpos, mapdata, namesf, out):
    names = read_names(namesf)
    sroot = load(startpos)[0]
    mroot = load(mapdata)[0]
    own_a, regvals, rid = owners_from(sroot)
    w = startpos_world(sroot)
    id2key = {v: k for k, v in rid.items()}
    factions = {}
    for g in w.recs("FACTION_ARRAY")[0].groups:
        f = g[0]; fv = f.vals()
        factions[fv[1]] = dict(id=fv[0], capital_region=id2key.get(fv[8]))
    owners = dict(owners={k: own_a[k] for k in sorted(own_a)},
                  capitals={f: d for f, d in factions.items() if f in ("rom_rome", "rom_carthage", "rom_macedon")})
    rb = mroot.recs("REGIONS_DATA")[0].recs("REGIONS_BLOCK")[0]
    keys = [g[0].vals()[0] for g in rb.groups]
    centre = {}
    for g in mroot.recs("THEATRES_AND_REGIONS_FOR_UI")[0].recs("THEATRE")[0].recs("REGION_KEYS")[0].groups:
        centre[g[0]] = tuple(g[1])
    adj = {}
    for i, g in enumerate(rb.groups):
        r = g[0]
        nb = set()
        for nm in ("CONNECTIVITY_DIRECT_TRAVERSABLE_SAME", "CONNECTIVITY_DIRECT_TRAVERSABLE_OTHER"):
            flat = [x for gg in r.recs(nm)[0].groups for x in gg]
            for a in flat[0::2]:
                nb.add(keys[a])
        adj[keys[i]] = sorted(nb)
    adjacency = dict(adjacency={k: adj[k] for k in keys})
    pos = {}
    for g in rb.groups:
        r = g[0]; v = r.vals(); key = v[0]
        sis = r.recs("SETTLEMENT_INFO")
        si = sis[0] if sis else Rec("NONE", 0, [], 0)
        slots = [(sp.vals()[0], sp.vals()[1]) for sg in si.recs("SLOT_ARRAY_BLOCK") for sp in sg.recs("SLOT_POSITIONS_BLOCK")]
        pos[key] = dict(settlement_logical=list(slots[0]) if slots else None)
    for g in w.recs("REGION_MANAGER")[0].recs("REGIONS_ARRAY")[0].groups:
        r = g[0]; v = r.vals(); key = v[1]
        st = r.recs("SETTLEMENT")[0]
        los = st.recs("GARRISON_RESIDENCE")[0].recs("LINE_OF_SIGHT")[0].vals()
        d = pos[key]
        if len(los) >= 3:
            d["settlement_display"] = [round((los[1][0] + los[2][0]) / 2, 3), round((los[1][1] + los[2][1]) / 2, 3)]
        if centre.get(key):
            d["settlement_display"] = list(centre[key])  # same as the garrison characters' display position
    positions = dict(regions=pos)
    chars = {}
    for g in w.recs("FACTION_ARRAY")[0].groups:
        f = g[0]; fn = f.vals()[1]
        for cg in f.recs("CHARACTER_ARRAY")[0].groups:
            c = cg[0]; cv = c.vals(); cd = c.recs("CHARACTER_DETAILS")[0]; loc = c.recs("LOCOMOTABLE")[0].vals()
            nb = cd.recs("CHARACTER_NAME")[0].recs("NAMES_BLOCK")[0]
            slots = {gg[1]: gg[0].vals()[0] for gg in nb.groups}
            chars.setdefault(fn, []).append(dict(cqi=cv[0], type=cv[1], flag6=cv[6], bodyguard=cv[25] if len(cv) > 25 else None,
                         display=list(loc[0]), logical=[loc[1], loc[2]], name_keys={i: slots.get(i, "") for i in range(4)},
                         names={i: names.get(slots.get(i, ""), "") for i in range(4)}))
    leaders = {}
    for fn in ("rom_rome", "rom_carthage", "rom_macedon"):
        cand = [c for c in chars[fn] if c["flag6"] != 0 and c["type"] == "general"]
        L = cand[0] if cand else None
        if L:
            L = dict(L, forename_key=L["name_keys"][0], surname_key_slot1=L["name_keys"][1], clan_key_slot2=L["name_keys"][2], other_key_slot3=L["name_keys"][3])
        leaders[fn] = dict(leader=L)
    leaders_out = dict(leaders=leaders)
    os.makedirs(out, exist_ok=True)
    for nm, obj in (("owners", owners), ("positions", positions), ("adjacency", adjacency), ("leaders", leaders_out)):
        with open(os.path.join(out, nm + ".json"), "w") as f: json.dump(obj, f, indent=1, sort_keys=False, default=str)
    return dict(owners=owners, own_a=own_a, regvals=regvals, positions=positions, adjacency=adjacency, leaders=leaders_out, chars=chars)

if __name__ == "__main__":
    ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    F = os.path.join(ROOT, "game", "files")
    a = sys.argv[1:5] or [os.path.join(F, "main_rome_startpos.esf"), os.path.join(F, "map_data.esf"),
                          os.path.join(F, "text", "text__db__names.loc.tsv"), os.path.join(ROOT, "game", "data")]
    build(*a)
