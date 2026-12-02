"""Checks names.json and regions.json. Usage: python3 test_data.py [DIR]"""
import json, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.dirname(HERE)
d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(GAME, 'data')
fails = 0


def chk(c, m):
    global fails
    if not c:
        fails += 1
        print('FAIL', m)


def load(n):
    return json.load(open(os.path.join(d, n), encoding='utf-8'))


N = load('names.json')
R = load('regions.json')
chk(len(N['names']) == 191, 'all 191 faction keys named')
chk(all(isinstance(v, str) and v.strip() for v in N['names'].values()), 'no empty names')
for k in ('rom_rome', 'rom_carthage', 'rom_macedon'):
    chk(k in N['names'], 'ruler faction named: ' + k)
chk(len(R['land']) >= 170 and len(R['sea']) >= 20, 'region counts')
chk(all(v['name'] for v in R['land'].values()), 'all land regions named')
chk(all(v.get('in_main_rome_map') for v in R['land'].values()), 'every land key is in campaign_map_regions main_rome_map')
real = [v for k, v in R['land'].items() if '_riv_' not in k and k != 'rom_terra_incognita']
chk(all(v.get('province_table') for v in real), 'every real region has a province')
chk(sum(v['has_port'] for v in R['land'].values()) >= 60, 'port flags')

with tempfile.TemporaryDirectory() as t:
    for s in ('build_data.py', 'enrich_regions.py'):
        subprocess.run([sys.executable, '-I', os.path.join(GAME, s), t], check=True)
    for n in ('names.json', 'regions.json'):
        chk(open(os.path.join(t, n), 'rb').read() == open(os.path.join(GAME, 'data', n), 'rb').read(), n + ' regenerates identically')
print('test_data: %s' % ('FAIL' if fails else 'ok'))
sys.exit(1 if fails else 0)
