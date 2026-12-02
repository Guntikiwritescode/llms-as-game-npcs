#!/usr/bin/env python3
import atexit
import contextlib
import importlib.util
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
MODS = os.path.dirname(HERE)
ROOT = os.path.dirname(MODS)
sys.path.insert(0, MODS)
sys.path.insert(0, os.path.join(ROOT, 'campaign'))
EX = os.path.join(MODS, 'epirus')
TMP = tempfile.mkdtemp(prefix='tw_mod.')
atexit.register(shutil.rmtree, TMP, True)
RESULTS = []


def check(cond, msg):
    RESULTS.append((bool(cond), msg))
    if not cond:
        print('FAIL ' + msg)


def run(args):
    r = subprocess.run([sys.executable] + args, capture_output=True, text=True, timeout=170, env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
    return r.returncode, r.stdout + r.stderr


code, out = run([os.path.join(MODS, 'validate.py'), EX])
check(code == 0 and 'error:' not in out, 'example is valid')


def mod_copy(prefix, name, edit):
    d = os.path.join(TMP, prefix + name)
    shutil.copytree(EX, d, ignore=shutil.ignore_patterns('build'))
    m = json.load(open(os.path.join(d, 'mod.json')))
    m['include'] = {k: os.path.normpath(os.path.join(EX, v)) for k, v in m['include'].items()}
    json.dump(m, open(os.path.join(d, 'mod.json'), 'w'))
    edit(d)
    return d


def broken(name, edit):
    return run([os.path.join(MODS, 'validate.py'), mod_copy('broken_', name, edit)])


def sub(path, a, b):
    s = open(path).read()
    assert a in s, (path, a)
    open(path, 'w').write(s.replace(a, b, 1))


def edit_json(path, fn):
    d = json.load(open(path))
    fn(d)
    json.dump(d, open(path, 'w'))


SHEET = lambda d: os.path.join(d, 'rulers', 'pyrrhus.md')
FAC = lambda d: os.path.join(d, 'factions', 'rom_epirus.json')
PACK = lambda d: os.path.join(d, 'cultures', 'pack_epirote.json')
CASES = [
    ('later_term', lambda d: sub(SHEET(d), 'Lessons you drew:', 'Lessons you drew: a Pyrrhic victory is no victory;'), "post-272 BC term 'Pyrrhic victory'"),
    ('later_year', lambda d: sub(SHEET(d), 'Goals:', 'Goals: by 268 BC, rule Italy.'), 'the year 268 BC is after 272 BC'),
    ('game_key', lambda d: sub(SHEET(d), 'Goals:', 'Goals: take rom_hellas_peloponnesos.'), 'a game key (rom_hellas_peloponnesos)'),
    ('no_loyalty', lambda d: sub(SHEET(d), 'loyalty 6 (', 'faith 6 ('), "trait 'loyalty' must appear exactly once"),
    ('twice', lambda d: sub(SHEET(d), 'Values (0 to 10):', 'Values (0 to 10): temper 3 (at home);'), "trait 'temper' must appear exactly once"),
    ('bad_faction', lambda d: edit_json(FAC(d), lambda f: f['war_candidates'].append('rom_atlantis')), "faction key 'rom_atlantis'"),
    ('bad_region', lambda d: edit_json(FAC(d), lambda f: f['home_regions'].append('rom_epirus_nowhere')), "region key 'rom_epirus_nowhere'"),
    ('no_heir', lambda d: edit_json(PACK(d), lambda p: p.update(men=[{'id': 'epirote-x', 'name': 'X', 'temperament': {'risk_appetite': 3}}])),
     'culture epirote (ruler rom_epirus): no usable heir'),
    ('long_doctrine', lambda d: open(os.path.join(d, 'battle', 'doctrine_epirote.md'), 'a').write(' word' * 40 + '\n'), 'adds 158 words (limit 149'),
    ('bad_everyday', lambda d: edit_json(FAC(d), lambda f: f['everyday_regions'].append('LAT')), "everyday_regions 'LAT' is not a land code of everyday.py"),
]
for name, fn, want in CASES:
    code, out = broken(name, fn)
    check(code == 1 and want in out, f"broken '{name}' rejected" + ('' if want in out else ' <- got: ' + out[-400:]))



def variant(name, edit):
    return run([os.path.join(MODS, 'validate.py'), mod_copy('variant_', name, edit)])


def as_seleucid(d):
    edit_json(os.path.join(d, 'mod.json'), lambda m: m.update(rulers=['rom_rome', 'rom_carthage', 'rom_macedon', 'rom_seleucid']))
    edit_json(FAC(d), lambda f: f.update(faction='rom_seleucid'))
    edit_json(os.path.join(d, 'battle', 'battle_doctrine.json'), lambda b: b.update(factions={'rom_seleucid': 'epirote'}, personas={}))
    sub(SHEET(d), 'Goals:', 'Goals: make the Seleucid house the first in Asia.')


def as_hannibal(d):
    edit_json(FAC(d), lambda f: f.update(label='Hannibal, son of Gisco'))
    sub(SHEET(d), 'Goals:', 'Goals: that the name of Hannibal be remembered.')


for name, fn, want_valid, term in (
        ('own_label', as_hannibal, True, ''),
        ('own_screen_name', as_seleucid, True, ''),
        ('other_label', lambda d: sub(SHEET(d), 'Goals:', 'Goals: that the name of Hannibal be remembered.'), False, "post-272 BC term 'Hannibal'"),
        ('other_screen_name', lambda d: sub(SHEET(d), 'Goals:', 'Goals: make the Seleucid house the first in Asia.'), False, "post-272 BC term 'Seleucid'")):
    code, out = variant(name, fn)
    ok = (code == 0 and 'error:' not in out) if want_valid else (code == 1 and term in out)
    check(ok, f"own name '{name}': " + ('accepted' if want_valid else 'rejected') + ('' if ok else ' <- got: ' + out[-500:]))

code, out = variant('everyday_sar', lambda d: edit_json(FAC(d), lambda f: f['everyday_regions'].append('SAR')))
check(code == 0, 'everyday_regions SAR accepted' + ('' if code == 0 else ' <- got: ' + out[-400:]))

BAT = lambda d: os.path.join(d, 'battle', 'battle_doctrine.json')
write_json = lambda path, v: json.dump(v, open(path, 'w'))
MORE_CASES = [
    ('root_list', lambda d: write_json(os.path.join(d, 'mod.json'), ['rom_rome']), 'must hold a JSON object ({...}), not a list'),
    ('faction_root_list', lambda d: write_json(FAC(d), [1, 2]), 'must hold a JSON object ({...}), not a list'),
    ('pack_root_list', lambda d: write_json(PACK(d), []), 'must hold a JSON object ({...}), not a list'),
    ('faction_key_list', lambda d: edit_json(FAC(d), lambda f: f.update(faction=['rom_epirus'])), "faction key ['rom_epirus'] is not in"),
    ('label_list', lambda d: edit_json(FAC(d), lambda f: f.update(label=['Pyrrhus'])), "'label' is missing (or not a text: list)"),
    ('four_digit_year', lambda d: sub(SHEET(d), 'Goals:', 'Goals: to equal the heroes of 1184 BC;'), 'the year 1184 BC has more than 3 digits'),
    ('range_first_late', lambda d: sub(SHEET(d), 'Goals:', 'Goals: to end what the wars of 264 to 280 BC began;'),
     "the year 264 BC in '264 to 280 BC' is after 272 BC"),
    ('between_late', lambda d: sub(SHEET(d), 'Goals:', 'Goals: to rule all Greece between 270 and 280 BC;'),
     "the year 270 BC in 'between 270 and 280 BC' is after 272 BC"),
    ('ad_date', lambda d: sub(SHEET(d), 'Goals:', 'Goals: to rule until AD 14;'), 'AD or CE date (use BC years up to 272)'),
    ('sheet_note', lambda d: sub(SHEET(d), 'Goals:', 'Goals: <one goal of his>;'), 'the sheet still has template notes or <placeholders>'),
    ('json_note', lambda d: edit_json(FAC(d), lambda f: f.update(everyday_regions_why='<why these lands>')), 'still has a template note <why these lands>'),
    ('river_home', lambda d: edit_json(FAC(d), lambda f: f['home_regions'].append('rom_riv_nilos')),
     "region key 'rom_riv_nilos' has no province and no settlement"),
    ('aggression_bool', lambda d: edit_json(FAC(d), lambda f: f.update(aggression=True)), 'aggression must be text (or left out), not bool'),
    ('personality_int', lambda d: edit_json(FAC(d), lambda f: f.update(personality=3)), 'personality must be text (or left out), not int'),
    ('list_text', lambda d: edit_json(FAC(d), lambda f: f.update(home_regions='rom_epirus')), 'home_regions must be a list of keys (texts), not str'),
    ('leave_out_text', lambda d: edit_json(FAC(d), lambda f: f['knowledge'].update(leave_out_kinds='feeling')),
     'knowledge.leave_out_kinds must be a list of texts, not str'),
    ('pack_bool_score', lambda d: edit_json(PACK(d), lambda p: p['men'][0]['temperament'].update(loyalty=True)),
     'temperament must give the six scores as whole numbers 0-10'),
    ('pack_values_list', lambda d: edit_json(PACK(d), lambda p: p['men'][0].update(values=['glory'])), 'values must be a table of name -> number 0-10'),
    ('pack_goals_text', lambda d: edit_json(PACK(d), lambda p: p['men'][0].update(goals='Win land')), 'goals must be a list of texts'),
    ('pack_one_bad_man', lambda d: edit_json(PACK(d), lambda p: p['men'].append(dict(p['men'][0], id='epirote-0099', goals=['By 268 BC, rule Italy.']))),
     'man epirote-0099: the year 268 BC is after 272 BC'),
    # fault shown only in the built sheet
    ('pack_bad_sheet', lambda d: edit_json(PACK(d), lambda p: p['men'].append(dict(p['men'][0], id='epirote-0099', values={'a Pyrrhic victory': 7}))),
     "pack man epirote-0099 (his sheet): post-272 BC term 'Pyrrhic victory'"),
    ('pack_ruler_label', lambda d: (as_hannibal(d), edit_json(PACK(d), lambda p: p['men'][1].update(goals=['To be remembered as Hannibal is.']))),
     "pack_epirote.json man epirote-0002: post-272 BC term 'Hannibal'"),
    ('pack_year_text', lambda d: edit_json(PACK(d), lambda p: p['men'][0]['memories'][0].update(year_bc='268')), 'a memory of 268 BC is after 272 BC'),
    ('pack_year_word', lambda d: edit_json(PACK(d), lambda p: p['men'][0]['memories'][0].update(year_bc='280 BC')), "a memory's year_bc '280 BC' is not a whole number"),
    ('pack_river', lambda d: edit_json(PACK(d), lambda p: p['men'][0].update(home_region='rom_terra_incognita')),
     "region key 'rom_terra_incognita' has no province and no settlement"),
    ('persona_faction', lambda d: edit_json(BAT(d), lambda b: b['personas'].update(rom_atlantis='You are a king.')), "battle personas: faction key 'rom_atlantis'"),
    ('pack_other_name', lambda d: edit_json(PACK(d), lambda p: p['men'][1].update(goals=['To be remembered as Hannibal is.'])), "post-272 BC term 'Hannibal'"),
]
for name, fn, want in MORE_CASES:
    code, out = broken(name, fn)
    check(code == 1 and want in out and 'Traceback' not in out,
          f"broken '{name}' rejected" + ('' if want in out and 'Traceback' not in out else ' <- got: ' + out[-400:]))


def other_faction(d, F, man):   # second faction file
    f = json.load(open(FAC(d)))
    f.update(faction=F, man=man, war_candidates=['rom_sparta'], sheet='../rulers/pyrrhus.md')
    write_json(os.path.join(d, 'factions', F + '.json'), f)
    edit_json(os.path.join(d, 'mod.json'), lambda m: m['factions'].append('factions/' + F + '.json'))


def included_culture(d):   # included rulers.json with rom_macedon's culture changed
    m = json.load(open(os.path.join(d, 'mod.json')))
    r = json.load(open(m['include']['rulers_json']))
    r['MEN']['rom_macedon']['culture'] = 'epirote'
    write_json(os.path.join(d, 'rulers_incl.json'), r)
    m['include']['rulers_json'] = os.path.join(d, 'rulers_incl.json')
    write_json(os.path.join(d, 'mod.json'), m)


for name, fn, note in (
        ('aggression_empty', lambda d: edit_json(FAC(d), lambda f: f.update(aggression='')), 'VALID'),
        ('replaces_included', lambda d: other_faction(d, 'rom_macedon', 'ruler-macedon-x'),
         'rom_macedon is in the included rulers.json too: this faction file replaces it'),
        ('not_a_ruler', lambda d: other_faction(d, 'rom_athens', 'ruler-athens-x'), "rom_athens is not in mod.json's rulers: this faction file is not used"),
        ('included_culture', included_culture, 'VALID'),
        ('pack_own_name', lambda d: edit_json(PACK(d), lambda p: p['men'][0].update(name='Hannibal son of Lykon')), 'VALID')):
    code, out = variant(name, fn)
    ok = code == 0 and 'error:' not in out and (note == 'VALID' or note in out)
    check(ok, f"variant '{name}' accepted" + ('' if ok else ' <- got: ' + out[-500:]))

_, out = run(['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import validate; print(validate.validate(sys.argv[2])[2]["heirs"])',
              MODS, os.path.join(TMP, 'variant_included_culture')])
check(out.strip() == "{'roman': 5, 'carthaginian': 5, 'epirote': 6}", f'heirs counted per culture <- got: {out[-300:]}')

BUILD = os.path.join(TMP, 'build')
code, out = run([os.path.join(MODS, 'build.py'), EX, BUILD])
check(code == 0 and out.startswith('built'), 'build.py builds the example' + ('' if code == 0 else ' <- ' + out[-600:]))
if code != 0:
    sys.exit(1)
check(open(os.path.join(BUILD, 'rulers_on.txt')).read() == 'rom_rome\nrom_carthage\nrom_macedon\nrom_epirus\n'
      and open(os.path.join(BUILD, 'seat.txt')).read() == 'rom_parthia\n' and not os.path.exists(os.path.join(BUILD, 'personality_on.txt')),
      'built rulers_on and seat files')
P = json.load(open(os.path.join(BUILD, 'prompts.json')))
pyr = P['ruler-epirus']
check('## What every Epirote of your standing knows of the world' in pyr and 'Pyrrhus is alive' not in pyr and 'Beneventum' not in pyr
      and 'You revere Alexander' not in pyr and 'Philip, king of Macedon, won a great victory at Chaeronea.' in pyr,
      'built sheet: Epirote heading, left-out items gone')
check(not re.search(r'\b\d{3} BC\b', pyr) and '8 years ago, when you were about 39: crossed the sea to help Tarentum' in pyr,
      "sheet years are written as 'N years ago'")
RJ = json.load(open(os.path.join(BUILD, 'rulers.json')))
_t = RJ['traits']['rom_epirus']
check(list(_t) == ['risk appetite', 'patience', 'temper', 'stubbornness', 'loyalty', 'friendliness'] and _t['loyalty'] == {'score': 6}
      and _t['friendliness'] == {'score': 7} and all(_t[a]['reason'].startswith(f"{_t[a]['score']}:") for a in list(_t)[:4]),
      f'rulers.json traits: {_t}')


def build_variant(name, edit):
    d = mod_copy('bvariant_', name, edit)
    out_dir = os.path.join(d, 'build')
    code, out = run([os.path.join(MODS, 'build.py'), d, out_dir])
    return code, out, out_dir


def doctrine_sub(d, sub_dir='doctrines'):
    os.makedirs(os.path.join(d, 'battle', sub_dir), exist_ok=True)
    shutil.copyfile(os.path.join(d, 'battle', 'doctrine_epirote.md'), os.path.join(d, 'battle', sub_dir, 'doctrine_epirote.md'))
    edit_json(BAT(d), lambda b: b['cultures']['epirote'].update(doctrine=sub_dir + '/doctrine_epirote.md'))


code, out, bo = build_variant('doctrine_sub', doctrine_sub)
bj = json.load(open(os.path.join(bo, 'battle', 'battle_doctrine.json'))) if code == 0 else {}
code2, out2 = run([os.path.join(ROOT, 'battles', 'cultures.py'), 'check', os.path.join(bo, 'battle', 'battle_doctrine.json')]) if code == 0 else (1, '')
check(code == 0 and (bj.get('cultures') or {}).get('epirote', {}).get('doctrine') == 'doctrine_epirote.md' and code2 == 0 and 'config ok' in out2,
      'doctrine in a subfolder: built and accepted'
      + ('' if code == 0 and code2 == 0 else ' <- ' + (out + out2)[-500:]))


def two_doctrines(d):
    doctrine_sub(d, 'a')
    os.makedirs(os.path.join(d, 'battle', 'b'), exist_ok=True)
    shutil.copyfile(os.path.join(d, 'battle', 'doctrine_epirote.md'), os.path.join(d, 'battle', 'b', 'doctrine_epirote.md'))
    edit_json(BAT(d), lambda b: b['cultures'].update(epirote2=dict(b['cultures']['epirote'], doctrine='b/doctrine_epirote.md')))


code, out, bo = build_variant('two_doctrines', two_doctrines)
check(code == 1 and 'error: two doctrines are named doctrine_epirote.md' in out,
      'two doctrines of one file name: not built' + ('' if code == 1 else ' <- ' + out[-500:]))


def pack_name_only(d):
    edit_json(FAC(d), lambda f: f.pop('culture_name'))
    edit_json(PACK(d), lambda p: p.update(culture_name='Epeirote'))


code, out, bo = build_variant('pack_name', pack_name_only)
pp = json.load(open(os.path.join(bo, 'prompts.json'))).get('ruler-epirus', '') if code == 0 else ''
cn = json.load(open(os.path.join(bo, 'rulers.json')))['MEN']['rom_epirus'].get('culture_name') if code == 0 else None
check(code == 0 and '## What every Epeirote of your standing knows of the world' in pp and cn == 'Epeirote',
      "culture_name taken from the pack"
      + ('' if code == 0 else ' <- ' + out[-500:]))

# bridge
with contextlib.redirect_stdout(io.StringIO()):
    import bridge as B
B.USE_NEWS = B.USE_MEMORY = B.USE_SCRUB = False
B.load_region_names()
B.load_rulers_json([os.path.join(BUILD, 'rulers.json')])
with contextlib.redirect_stdout(io.StringIO()):
    SYS = B.load_systems(P)
check(B.RULERS == ['rom_rome', 'rom_carthage', 'rom_macedon', 'rom_epirus'] and B.SHEET_SOURCES.get('rom_epirus') == 'rulers.json'
      and 'rom_epirus' not in B.PLACEHOLDER_USED and B.MEN['rom_epirus']['label'] == 'Pyrrhus, son of Aeacides',
      'bridge reads the four rulers and the built sheet')
tr = B.traits_of(SYS['rom_epirus'])
check(tr == {'risk appetite': 9, 'patience': 2, 'temper': 6, 'stubbornness': 4, 'loyalty': 6, 'friendliness': 7} and B.CULTURE_OF['rom_epirus'] == 'epirote'
      and B.AGGRESSION_W['rom_epirus'] == B.AGGRESSION_ORD['high'] and B.MEN['rom_epirus']['war_candidates'][0] == 'rom_sparta',
      'traits and war candidates from built files')
gd = os.path.join(TMP, 'gio')
os.makedirs(gd)
open(os.path.join(gd, 'seat.txt'), 'w').write(open(os.path.join(BUILD, 'seat.txt')).read())
check(B.apply_seat(gd) == 'rom_parthia' and not any(m.get('bystander') for m in B.MEN.values()), 'seat rom_parthia, no ruler marked as the seat')
# Epirus army near Sparta
SP = 'rom_hellas_peloponnesos'
tile = tuple(B.WORLD['pos'][SP])
army = None
for dx, dy in ((3, 0), (-3, 0), (0, 3), (0, -3), (2, 2), (-2, -2), (4, 1), (1, 4)):
    t2 = (tile[0] + dx, tile[1] + dy)
    h = B.route_hexes(t2, tile)
    if h is not None and h <= 10:
        army = t2
        break
check(army is not None, f'a routable tile near Sparta ({tile}): {army}')
line = (f"x | STATE turn=3 | faction=rom_epirus | at_war=rom_sparta | events= | army=9@{army[0]},{army[1]} | armies=500:9@{army[0]},{army[1]} | "
        f"targets={SP}:rom_sparta:4 | march=none | check=ok")
st = B.parse_state(line)


def lists(u):
    sec = u.split('Two choices this year.')[1]
    dp, ap = sec.split('2. Your army (choose one):')
    return ([l[2:] for l in dp.split('\n') if l.startswith('- ')], [l[2:] for l in ap.split('\n') if l.startswith('- ')])


SEEN = {}


def chat(system, user, attempt=1, fmt=None, timeout=None, **kw):
    SEEN['system'], SEEN['user'] = system, user
    d, a = lists(user)
    return {'answer': json.dumps({'war_and_peace': next(t for t in d if t.startswith('No new war')),
                                  'army': next(t for t in a if t.startswith('Take Sparta')), 'why': 'Sparta must be humbled.', 'message': ''}), 'wall_s': 0.0}


d = B.Diplo()
d.begin_turn(3, [st])
with contextlib.redirect_stdout(io.StringIO()):
    out = B.decide(chat, st, SYS['rom_epirus'], B.Record(), d)
check(out['orders'] and re.fullmatch(r't3 rom_epirus take rom_hellas_peloponnesos army=500 turns=\d+', out['orders'][-1]) is not None,
      f"'Take Sparta' gives the order: {out['orders']}")
check(SEEN.get('system') == SYS['rom_epirus'] and 'Ambracia' in SEEN['system'], 'the model was asked with his built sheet')
check(B.everyday_profile('rom_epirus') == {'culture': 'epirote', 'upper': True, 'languages': [('Greek', 'own')], 'regions': ['EPI', 'ITA', 'MAC', 'PEL', 'SIC']},
      f"everyday profile from rulers.json: {B.everyday_profile('rom_epirus')}")
check('What you know of the places named below:' in SEEN['user'] and '- From your own memory, about Sparta:' in SEEN['user'],
      'his brief recalls a sheet line about Sparta')


def local_lines():
    with contextlib.redirect_stdout(io.StringIO()):
        dl, al, ill = B.enumerate_split(st, B.Record(), B.Diplo(), B.centred(B.traits_of(SYS['rom_epirus'])))
    return B.local_context_lines('rom_epirus', st, SYS['rom_epirus'], al)


lang = B.RULER_META_FILE['rom_epirus'].pop('language')   # no everyday profile
no_prof = B.everyday_profile('rom_epirus') is None
with_any = local_lines()
B.RULER_META_FILE['rom_epirus']['language'] = lang
check(no_prof and any(x.startswith('From your own memory, about Sparta:') for x in with_any),
      'memory recalled with no everyday profile')

_spec = importlib.util.spec_from_file_location('validate_mod_for_example', os.path.join(MODS, 'validate.py'))
VM = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(VM)
_fac = json.load(open(os.path.join(EX, 'factions', 'rom_epirus.json')))
_names = json.load(open(os.path.join(ROOT, 'game', 'data', 'names.json'), encoding='utf-8'))['names']
_want = VM.name_set(_fac['label'], _names.get('rom_epirus'), _fac['culture'], _fac.get('culture_name'))
check(B.RULER_META_FILE['rom_epirus'].get('culture_name') == 'Epirote' and B.ruler_own_names('rom_epirus') == _want,
      f"bridge and validate.py agree on his own names: {sorted(_want)}")

_nw = B.brain_mod('news')
_tier = _nw.tier_of({'faction': 'rom_epirus', 'region': B.news_region('rom_epirus')},
                    {'actors': ['rom_macedon', 'rom_athens'], 'region': 'rom_macedonia_thessalia'}, B.hops_dist)
check(B.WORLD['capitals'].get('rom_epirus') is None and B.news_region('rom_epirus') == 'rom_macedonia_epeiros' and _tier in ('near', 'mid'),
      f"battle news reaches Pyrrhus at {B.news_region('rom_epirus')} ({_tier})")

# heir succession
B.CULTURE_PACK_DIRS[:] = [os.path.join(BUILD, 'cultures')]
B._GEN['rows'] = None
systems = dict(SYS)
records = {F: B.Record() for F in B.MEN}
diplo = B.Diplo()
st1 = B.parse_state("x | STATE turn=4 | faction=rom_epirus | at_war=rom_sparta | events= | targets= | march=none | check=ok | leader=names_name_1")
B.world_changes([st1], systems, records, diplo, 4)
records['rom_epirus'].entries.append({'turn': 3, 'kind': 'war', 'key': 'rom_sparta', 'text': 'You went to war with Sparta.'})
st2 = B.parse_state("x | STATE turn=5 | faction=rom_epirus | at_war=rom_sparta | events=leader_changed:rom_epirus:names_name_999999123 | targets= | march=none | check=ok")
ev = [e for e in B.world_changes([st2], systems, records, diplo, 5) if e['event'] == 'heir']
check(len(ev) == 1 and ev[0]['culture'] == 'epirote' and ev[0]['generator_id'].startswith('epirote-') and ev[0]['old_label'] == 'Pyrrhus, son of Aeacides',
      f"heir from the Epirote pack: {ev[0]['generator_id'] if ev else None}")
if ev:
    sh = systems['rom_epirus']
    check(f"You are {ev[0]['new_label']}, an Epirote" in sh and set(B.traits_of(sh)) == set(B.AXES) and 'Pyrrhus' not in sh,
          'heir sheet has six traits and is not Pyrrhus\'s')
    check([x['kind'] for x in records['rom_epirus'].entries] == ['succession'] and 'Pyrrhus' in records['rom_epirus'].entries[0]['text'],
          'private memory cleared, one succession line')

code, out = run([os.path.join(ROOT, 'battles', 'cultures.py'), 'check', os.path.join(BUILD, 'battle', 'battle_doctrine.json')])
check(code == 0 and 'config ok' in out and 'culture epirote (base macedon, plan from macedon)' in out, 'built battle config accepted')

n_ok = sum(1 for r in RESULTS if r[0])
print(f'epirus mod tests: {n_ok}/{len(RESULTS)} passed')
sys.exit(0 if n_ok == len(RESULTS) else 1)
