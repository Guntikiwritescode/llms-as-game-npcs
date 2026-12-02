"""Adds db-table fields (province, ports, settlements) to regions.json.

Usage: python3 enrich_regions.py [DIR]   (default game/data)
"""
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB = os.path.join(ROOT, 'game', 'files', 'db')
d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'game', 'data')


def tsv(n):
    rows = [l.rstrip('\n').split('\t') for l in open(os.path.join(DB, n + '.tsv'), encoding='utf-8') if not l.startswith('#')]
    h = rows[0]
    return [dict(zip(h, r)) for r in rows[1:]]


R = json.load(open(os.path.join(d, 'regions.json'), encoding='utf-8'))
prov = {r['region']: r['province'] for r in tsv('region_to_province_junctions')}
setl = {}
for r in tsv('campaign_map_settlements'):
    setl.setdefault(r['region'], []).append({'settlement_id': r['settlement_id'], 'name': r['default_onscreen_name']})
inmap = {r['region'] for r in tsv('campaign_map_regions') if r['campaign_map'] == 'main_rome_map'}
ports = {r['region'] for r in tsv('start_pos_region_slot_templates') if r['campaign'] == 'main_rome' and r['slot_type'] == 'port'}
land = R['land']
for k, v in land.items():
    v['in_main_rome_map'] = k in inmap
    v['province_table'] = prov.get(k)
    v['has_port'] = k in ports
    v['settlements'] = setl.get(k, [])
R['sea'] = {k: {'name': n, 'in_main_rome_map': k in inmap} for k, n in R['sea'].items()}
json.dump(R, open(os.path.join(d, 'regions.json'), 'w'), indent=1, ensure_ascii=False)
