"""Tests for build_cai_pack.py. Usage: python3 test_cai.py SCHEMA_RON [DB_DIR]   (or $RPFM_SCHEMA)"""
import os, sys, tempfile, shutil
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import build_cai_pack as B, db_tables
schema = sys.argv[1] if len(sys.argv) > 1 else os.environ.get('RPFM_SCHEMA')
if not schema:
    print('test_cai: skipped (no schema)')
    sys.exit(0)
B.SCHEMA = schema
if len(sys.argv) > 2:
    B.DB = sys.argv[2]
P = F = 0
def check(name, cond):
    global P, F
    if cond: P += 1
    else: F += 1; print('FAIL ' + name)

fields, names, base = B.load_base()
rows = B.make_rows(names, base)
k = names.index('key')
check('exactly two rows: carthage and macedon', [r[k] for r in rows] == ['tw_brain_carthage', 'tw_brain_macedon'])
check('no row for Rome', not any('rome' in r[k] for r in rows))
check('new keys not in the base table', not ({r[k] for r in rows} & {r[k] for r in base}))
g = lambda r, f: r[names.index(f)]
c, m = rows
check('carthage mix', (g(c,'strategic_component'), g(c,'diplomatic_component'), g(c,'reliability_policy_key'), g(c,'budget_policy_key'), g(c,'deal_evaluation_component'), g(c,'military_aggressiveness_policy')) == ('strategic_opportunist','historian','cai_prp_medium','militaristic','strength_driven','cai_pmap_very_high'))
check('macedon mix', (g(m,'strategic_component'), g(m,'diplomatic_component'), g(m,'reliability_policy_key'), g(m,'budget_policy_key'), g(m,'deal_evaluation_component'), g(m,'military_aggressiveness_policy')) == ('reckless','default','cai_prp_medium','militaristic','warlike','cai_pmap_very_high'))
check('21 fields per row and version 10', all(len(r) == 21 for r in rows) and B.VERSION == 10 and len(fields) == 21)
check('link check on new rows', B.check_links(names, rows, base) == [])
check('link check on base rows', B.check_links(names, base, base) == [])
# bad keys in linked fields
for f, bad in [('strategic_component', 'strategist_x'), ('budget_policy_key', 'militarist'), ('reliability_policy_key', 'cai_prp_max'),
               ('deal_evaluation_component', 'warlikee'), ('technology_manager_key', 'no_such_tech'), ('military_aggressiveness_policy', 'cai_pmap_extreme')]:
    r2 = [list(x) for x in rows]; r2[1][names.index(f)] = bad
    probs = B.check_links(names, r2, base)
    check('broken %s is caught' % f, len(probs) == 1 and bad in probs[0] and 'tw_brain_macedon' in probs[0])
d = tempfile.mkdtemp()
try:
    sys.argv = ['x', '--schema', schema, '--db', B.DB, '--out', d]; B.main()
    path = os.path.join(d, 'tw_brain_cai_personalities')
    raw = open(path, 'rb').read()
    v, n, back = db_tables.read(path, {10: fields})
    check('reads back the same rows', v == 10 and back == rows and n == names)
    p2 = os.path.join(d, 'rt'); db_tables.write(p2, v, db_tables.guid_block(path), back, fields)
    check('round trip byte-identical', open(p2, 'rb').read() == raw)
    check('header is version marker + version 10 + row count 2', raw[:4] == b'\xfc\xfd\xfe\xff' and raw[4:8] == b'\x0a\x00\x00\x00' and raw[9:13] == b'\x02\x00\x00\x00')
    open(p2, 'wb').write(raw[:-3])
    try: db_tables.read(p2, {10: fields}); refused = False
    except SystemExit: refused = True
    check('truncated file is refused', refused)
finally:
    shutil.rmtree(d)
print('test_cai: %d passed, %d failed' % (P, F))
sys.exit(1 if F else 0)
