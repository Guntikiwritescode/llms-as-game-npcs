#!/usr/bin/env python3
"""Makes regions.txt, the campaign script's map file, from game/data.

Usage: python3 make_regions.py [OUT]

Format: one line per land region (key, province, port, landmass L1.., settlement x y, display x y),
then PROV lines (a province's landmass) and CROSS lines (two landmasses joined by a sea region).
"""
import collections, json, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, 'game', 'data')
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'campaign', 'regions.txt')
owners = json.load(open(DATA + '/owners.json'))['owners']
adj = json.load(open(DATA + '/adjacency.json'))['adjacency']
pos = json.load(open(DATA + '/positions.json'))['regions']
reg = json.load(open(DATA + '/regions.json'))['land']
land = set(owners)
sea = {k for k in adj if '_sea_' in k}
nb = collections.defaultdict(set)
for a, ns in adj.items():
    for b in ns:
        nb[a].add(b); nb[b].add(a)
par = {k: k for k in land}
def find(x):
    while par[x] != x:
        par[x] = par[par[x]]; x = par[x]
    return x
for k in land:
    for n in nb[k]:
        if n in land:
            par[find(k)] = find(n)
comps = collections.defaultdict(list)
for k in land:
    comps[find(k)].append(k)
order = sorted(comps.values(), key=lambda c: (-len(c), min(c)))
landmass = {}
for i, c in enumerate(order, 1):
    for k in c:
        landmass[k] = 'L%d' % i
prov_votes = collections.defaultdict(collections.Counter)
for k in land:
    p = (reg.get(k) or {}).get('province_guess')
    if p: prov_votes[p][landmass[k]] += 1
cross = {}
for s in sorted(sea):
    ls = sorted(n for n in nb[s] if n in land)
    for i, a in enumerate(ls):
        for b in ls[i + 1:]:
            if landmass[a] != landmass[b]:
                key = tuple(sorted((landmass[a], landmass[b]))) + (s,)
                pa, pb = pos.get(a, {}).get('settlement_logical'), pos.get(b, {}).get('settlement_logical')
                d = ((pa[0] - pb[0]) ** 2 + (pa[1] - pb[1]) ** 2) ** 0.5 if pa and pb else 1e9
                if key not in cross: cross[key] = [a, b, 0, d]
                elif d < cross[key][3]: cross[key][:2], cross[key][3] = [a, b], d
                cross[key][2] += 1
def num(v): return '-' if v is None else ('%g' % v if isinstance(v, float) else str(v))
with open(out, 'w') as f:
    for k in sorted(land):
        p = pos.get(k, {})
        sl, sd = p.get('settlement_logical') or [None, None], p.get('settlement_display') or [None, None]
        prov = ((reg.get(k) or {}).get('province_guess')) or 'unknown'
        port = 1 if (reg.get(k) or {}).get('has_port') else 0
        f.write('%s %s %d %s %s %s %s %s\n' % (k, prov, port, landmass[k], num(sl[0]), num(sl[1]),
                                               num(round(sd[0], 3) if sd[0] is not None else None), num(round(sd[1], 3) if sd[1] is not None else None)))
    for p in sorted(prov_votes):
        f.write('PROV %s %s\n' % (p, sorted(prov_votes[p].items(), key=lambda kv: (-kv[1], int(kv[0][1:])))[0][0]))
    for key in sorted(cross):
        a, b, n = cross[key][:3]
        f.write('CROSS %s %s %s %s %s %d\n' % (key[0], key[1], key[2], a, b, n))
