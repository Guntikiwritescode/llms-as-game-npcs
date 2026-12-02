#!/usr/bin/env python3
"""Offline tests for campaign/bridge.py using a stub model.

Usage: python3 campaign/tests/test_bridge.py"""

import atexit, copy, http.server, json, os, re, shutil, subprocess, sys, tempfile, threading, time
tempfile.tempdir = tempfile.mkdtemp(prefix="tw_test_")   # every temp folder of this run goes here and is removed at exit
atexit.register(shutil.rmtree, tempfile.tempdir, True)

HERE = os.path.dirname(os.path.abspath(__file__))
CAMPAIGN = os.path.dirname(HERE)
sys.path.insert(0, CAMPAIGN)
sys.dont_write_bytecode = True
import bridge as B
import check_run as cf

_REAL_OUT = sys.stdout
sys.stdout = open(os.devnull, 'w')
B.USE_NEWS = B.USE_MEMORY = B.USE_SCRUB = False
B.load_region_names()
PROMPTS = os.path.join(HERE, 'records', 'character_prompts.json')
SYSTEMS = B.load_systems(json.load(open(PROMPTS)))
MEN0 = copy.deepcopy(B.MEN)
RESULTS = []
TMP = tempfile.mkdtemp(prefix='bridge_test_')


def check(cond, msg=''):
    if not cond:
        raise AssertionError(msg or 'check failed')


def case(name):
    def deco(fn):
        t0 = time.time()
        try:
            note = fn()
            RESULTS.append((name, True, note or 'ok', time.time() - t0))
        except AssertionError as e:
            RESULTS.append((name, False, str(e) or 'assertion failed', time.time() - t0))
        except Exception as e:
            import traceback

            RESULTS.append(
                (
                    name,
                    False,
                    f'{type(e).__name__}: {e} @ {traceback.format_exc().splitlines()[-3].strip()}',
                    time.time() - t0,
                )
            )
        finally:
            for k, v in MEN0.items():
                B.MEN[k].clear()
                B.MEN[k].update(copy.deepcopy(v))
            B.PROFILES.clear()
        return fn

    return deco


class patched:
    def __init__(self, **kw):
        self.kw, self.old = kw, {}

    def __enter__(self):
        for k, v in self.kw.items():
            self.old[k] = getattr(B, k)
            setattr(B, k, v)

    def __exit__(self, *a):
        for k, v in self.old.items():
            setattr(B, k, v)


def sheet(**kw):
    t = {a: 5 for a in B.AXES}
    t.update({k.replace('_', ' '): v for k, v in kw.items()})
    return "You are a man.\n" + ''.join(f"- {a}: {t[a]}\n" for a in B.AXES)


def S(turn, F, at_war='', events='', armies='', targets='', march='none', extra=''):
    line = (
        f"x | STATE turn={turn} | faction={F} | at_war={at_war} | events={events} | "
        + (f"army={armies.split(';')[0].split(':')[1]} | armies={armies} | " if armies else '')
        + f"targets={targets} | march={march} | check=ok{extra}"
    )
    return B.parse_state(line)


def lists(u):
    sec = u.split('Two choices this year.')[1]
    dp, ap = sec.split('2. Your army (choose one):')
    return (
        [l[2:] for l in dp.split('\n') if l.startswith('- ')],
        [l[2:] for l in ap.split('\n') if l.startswith('- ')],
    )


class Chat:
    def __init__(self, script):
        self.script, self.calls = script, []

    def __call__(self, system, user, attempt=1, fmt=None, timeout=None, **kw):
        self.calls.append({'user': user, 'attempt': attempt, 'fmt': fmt, 'kw': kw})
        if callable(self.script):
            return {'answer': json.dumps(self.script(user, attempt)), 'wall_s': 0.0}
        dp, ap = self.script[min(attempt - 1, len(self.script) - 1)]
        d, a = lists(user)
        dh = next((t for t in d if t.startswith(dp)), None)
        ah = next((t for t in a if t.startswith(ap)), None)
        if dh is None or ah is None:
            return {'answer': 'nonsense', 'wall_s': 0.0}
        return {
            'answer': json.dumps({'war_and_peace': dh, 'army': ah, 'why': 'He judges it wise.', 'message': ''}),
            'wall_s': 0.0,
        }


def go(chat, st, F=None, system=None, diplo=None, rec=None):
    F = F or st['faction']
    d = diplo or B.Diplo()
    d.begin_turn(st['turn'], [st])
    return B.decide(chat, st, system or SYSTEMS[F], rec or B.Record(), d), d


CARTH_VS_SYR = dict(at_war='', armies='12:9@330,290', targets='rom_magna_graecia_sirako:rom_syracuse:12')
CARTH_VS_TURD = dict(at_war='rom_turdetani', armies='12:9@95,300', targets='rom_baetica_baeturia:rom_turdetani:15')


def split_check():
    st = S(3, 'rom_carthage', **CARTH_VS_SYR)
    ch = Chat([('Declare war on Syracuse', 'March your army on Syracusae')])
    out, _ = go(ch, st)
    u = out['brief']
    check(
        'Two choices this year.' in u and '1. War and peace (choose one):' in u and '2. Your army (choose one):' in u,
        u[-600:],
    )
    d, a = lists(u)
    check(all(not t.startswith(('March', 'Take', 'Guard', 'Keep your armies')) for t in d), d)
    check(all(t.startswith(('March', 'Take', 'Guard', 'Keep your armies', 'Press on')) for t in a), a)
    sch = ch.calls[0]['fmt']
    check(
        'anyOf' in sch
        and [b['properties']['war_and_peace']['enum'][0] for b in sch['anyOf']] == d
        and all(
            set(b['properties']) == {'war_and_peace', 'army', 'why', 'message'}
            and set(b['properties']['army']['enum']) <= set(a)
            for b in sch['anyOf']
        ),
        sch,
    )
    check(ch.calls[0]['kw'].get('num_predict') == 300, ch.calls[0]['kw'])
    for k in (
        'bands',
        'chosen_diplo',
        'chosen_army',
        'chosen_text',
        'kind',
        'orders',
        'options',
        'scores',
        'source',
        'decided_by',
    ):
        check(k in out, f'log key {k} missing')
    check(set(out['bands']) == set(B.AXES) and out['chosen_diplo'].startswith('Declare war on Syracuse'), out['bands'])
    check(out['chosen_army'].startswith('March your army on Syracusae'), out['chosen_army'])
    out2, _ = go(Chat([('No new', 'Keep')]), S(3, 'rom_carthage', **CARTH_VS_SYR))
    check(lists(out2['brief']) == (d, a), 'the order changed between two identical states')
    kind_of = {
        o['text']: o['kind']
        for o in B.enumerate_split(st, B.Record(), B.Diplo(), B.centred(B.traits_of(SYSTEMS['rom_carthage'])))[0]
    }
    by_kind = sorted(d, key=lambda t: B.KIND_RANK[kind_of[t]])
    check(d != by_kind, 'list 1 is in the fixed kind order: it was not shuffled')


@case('two-list answer')
def _():
    split_check()


def trait_lines_check():
    sh = sheet(stubbornness=8, risk_appetite=8, loyalty=8)
    st = S(2, 'rom_carthage', **CARTH_VS_TURD)
    out, _ = go(Chat([('No new war', 'Keep your armies')]), st, system=sh)
    u = out['brief']
    for new in B.TRAIT_LINES.values():
        check(new in u, f'new line missing: {new}')
    for k in (('stubbornness', 'high'), ('risk appetite', 'high'), ('loyalty', 'high')):
        check(B.RULES[k[0]][k[1]] not in u, f'old line still shown: {B.RULES[k[0]][k[1]]}')
    check(
        'gamble on a bold war' in u and 'slow to break a treaty' in u and 'hold to it while it can still be won' in u, u
    )


@case('reworded trait lines')
def _():
    trait_lines_check()


def rome_loyalty_check():
    st = S(2, 'rom_rome', at_war='rom_etruscan')
    rec = B.Record()
    sh = SYSTEMS['rom_rome']
    go(Chat([('No new war', 'Keep your armies')]), st, system=sh, rec=rec)
    want = B.trait_or(sh, 'loyalty')
    check(rec.sheet_traits['loyalty'] == want and want < 9, (rec.sheet_traits['loyalty'], want))
    lo = sheet(loyalty=2)
    rec2 = B.Record()
    go(Chat([('No new war', 'Keep your armies')]), st, system=lo, rec=rec2)
    check(rec2.sheet_traits['loyalty'] == 2, rec2.sheet_traits)
    d = B.Diplo()
    d.treaties[B.pair_key('rom_rome', 'rom_macedon')] = {'type': 'alliance', 'since': 1}
    why = d.legal_war('rom_rome', 'rom_macedon', 3, S(3, 'rom_rome'), B.centred(B.traits_of(lo)))
    check(why is None, f'Rome with loyalty 3 may break a treaty like anyone: {why}')


@case('Rome keeps the sheet loyalty')
def _():
    rome_loyalty_check()


def pure_check():
    st = S(3, 'rom_carthage', **CARTH_VS_SYR)
    dl, al, ill = B.enumerate_split(st, B.Record(), B.Diplo(), B.centred(B.traits_of(SYSTEMS['rom_carthage'])))
    check(all(' march ' not in o for x in dl for o in x['orders']), [x['orders'] for x in dl])
    check(all('march on' not in x['text'] for x in dl), [x['text'] for x in dl])
    w = next(o for o in dl if o['kind'] == 'WAR' and o['target'] == 'rom_syracuse')
    m = [o for o in al if o.get('needs_war') == 'rom_syracuse']
    check(len(m) == 1 and m[0]['text'].endswith('only together with a war on Syracuse.'), [o['text'] for o in al])
    check(m[0]['orders'][0].startswith('rom_carthage march rom_magna_graecia_sirako army=12 turns='), m[0]['orders'])
    check(
        w['orders'] == ['rom_carthage declare_war rom_syracuse'] or all('march' not in o for o in w['orders']),
        w['orders'],
    )


@case('list split and march wording')
def _():
    pure_check()


def cross_retry_check():
    st = S(3, 'rom_carthage', **CARTH_VS_SYR)
    ch = Chat(
        [('Declare war on Syracuse', 'Keep your armies'), ('Declare war on Syracuse', 'March your army on Syracusae')]
    )
    out, _ = go(ch, st)
    check(len(ch.calls) == 2, f'{len(ch.calls)} calls')
    check(
        'In your last answer, you declared war on Syracuse, but your army does not march on a city of Syracuse'
        in ch.calls[1]['user'],
        ch.calls[1]['user'][-400:],
    )
    check(
        out['source'] == 'model' and out['chosen_army'].startswith('March your army on Syracusae'),
        (out['source'], out['chosen_army']),
    )
    check(out['tries'][0].get('cross_rule') and not out['tries'][1].get('cross_rule'), out['tries'])
    check(
        any(o.endswith('declare_war rom_syracuse') for o in out['orders'])
        and any(' march rom_magna_graecia_sirako' in o for o in out['orders']),
        out['orders'],
    )


@case('war needs march rule')
def _():
    cross_retry_check()


def cross_fallback_check():
    st = S(3, 'rom_carthage', **CARTH_VS_SYR)
    ch = Chat([('Declare war on Syracuse', 'Keep your armies')])
    out, _ = go(ch, st)
    check(len(ch.calls) == 2 and out['source'] == 'fallback', (len(ch.calls), out['source']))
    check(
        out['chosen_diplo'].startswith('Declare war on Syracuse')
        and out['chosen_army'].startswith('March your army on Syracusae'),
        (out['chosen_diplo'], out['chosen_army']),
    )
    check(out['repair'] and 'changed by code' in out['repair'], out['repair'])
    check(any(' march rom_magna_graecia_sirako' in o for o in out['orders']), out['orders'])


@case('war without march is mended')
def _():
    cross_fallback_check()


def schema_pairs_check():
    st = S(3, 'rom_carthage', **CARTH_VS_SYR)
    dp = B.Diplo()
    dp.begin_turn(st['turn'], [st])
    dl, al, _ = B.enumerate_split(st, B.Record(), dp, B.centred(B.traits_of(SYSTEMS['rom_carthage'])))
    sch = B.schema_split(dl, al, 'rom_carthage', st)
    check('anyOf' in sch, list(sch))
    br = sch['anyOf']
    check(
        sorted(b['properties']['war_and_peace']['enum'][0] for b in br) == sorted(o['text'] for o in dl)
        and all(len(b['properties']['war_and_peace']['enum']) == 1 for b in br),
        'list 1 is not offered once each',
    )
    byd = {o['text']: o for o in dl}
    for b in br:
        dt = b['properties']['war_and_peace']['enum'][0]
        legal = [x['text'] for x in al if B.pair_problem('rom_carthage', st, byd[dt], x, al) is None]
        check(
            b['properties']['army']['enum'] == (legal or [x['text'] for x in al]),
            (dt, b['properties']['army']['enum'], legal),
        )
    nw = next(b for b in br if b['properties']['war_and_peace']['enum'][0].startswith('No new war'))
    check(
        not any(t.startswith('March your army on Syracusae') for t in nw['properties']['army']['enum']),
        nw['properties']['army']['enum'],
    )
    war = next(b for b in br if b['properties']['war_and_peace']['enum'][0].startswith('Declare war on Syracuse'))
    check(
        any(t.startswith('March your army on Syracusae') for t in war['properties']['army']['enum']),
        war['properties']['army']['enum'],
    )
    return f"{len(br)} branches; 'No new war' offers {len(nw['properties']['army']['enum'])} of {len(al)} army options"


@case('answer schema branches')
def _():
    return schema_pairs_check()


def _pend(dp, frm, to, turn, seen=0):
    p = {
        'id': f'pr{dp.next_id}',
        'id_n': dp.next_id,
        'type': 'peace',
        'frm': frm,
        'to': to,
        'turn_made': turn,
        'seen': seen,
        'status': 'open',
        'answered_turn': None,
        'answered_by': None,
        'message': '',
        'why_private': '',
        'reason': None,
    }
    dp.next_id += 1
    dp.proposals.append(p)
    return p


CARTH_WARS = dict(at_war='rom_gaetuli,rom_masaesyli,rom_nasamones,rom_rome,rom_slave', armies='12:12@343,333')


def peace_all_check():
    F = 'rom_carthage'
    c = B.centred(B.traits_of(SYSTEMS[F]))
    st = S(19, F, **CARTH_WARS)
    dp = B.Diplo()
    dp.begin_turn(19, [st])
    dl, al, _ = B.enumerate_split(st, B.Record(), dp, c)
    t1 = [o['text'] for o in dl]
    for x in ('Seek peace with Gaetuli.', 'Seek peace with Masaesyli.', 'Seek peace with Nasamones.'):
        check(x in t1, (x, t1))
    check(not any('rebels' in t for t in t1), t1)
    st = S(19, F, **CARTH_WARS)
    dp = B.Diplo()
    dp.begin_turn(19, [st])
    _pend(dp, 'rom_rome', F, 19)
    dl, al, _ = B.enumerate_split(st, B.Record(), dp, c)
    t2 = [o['text'] for o in dl]
    for x in (
        "Accept Rome's offer of peace.",
        "Refuse Rome's offer of peace.",
        "Put off your answer to Rome's offer of peace.",
        "Put off Rome's offer of peace, and seek peace with Gaetuli.",
        "Put off Rome's offer of peace, and seek peace with Masaesyli.",
        "Put off Rome's offer of peace, and seek peace with Nasamones.",
    ):
        check(x in t2, (x, t2))
    check(
        not any('rebels' in t for t in t2) and not any(t.endswith(('peace with Rome.', 'peace to Rome.')) for t in t2),
        t2,
    )
    sch = B.schema_split(dl, al, F, st)
    check(
        'anyOf' in sch and sorted(b['properties']['war_and_peace']['enum'][0] for b in sch['anyOf']) == sorted(t2),
        'one schema branch per list-1 option',
    )
    check(all(b['properties']['army']['enum'] for b in sch['anyOf']), 'a schema branch with no army option')
    st = S(19, F, **CARTH_WARS)
    dp = B.Diplo()
    p = _pend(dp, 'rom_rome', F, 19)
    out, dp = go(
        Chat([("Put off Rome's offer of peace, and seek peace with Gaetuli", 'Keep your armies')]), st, diplo=dp
    )
    check(
        out['source'] == 'model'
        and out['chosen_diplo'] == "Put off Rome's offer of peace, and seek peace with Gaetuli.",
        out['chosen_diplo'],
    )
    check(
        't19 rom_carthage make_peace rom_gaetuli' in out['orders'] and p['status'] == 'open',
        (out['orders'], p['status']),
    )
    st = S(20, F, **CARTH_WARS)
    dp = B.Diplo()
    p = _pend(dp, 'rom_rome', F, 19, seen=B.LIFETIME - 1)
    out, dp = go(
        Chat([("Refuse Rome's offer of peace, and seek peace with Masaesyli", 'Keep your armies')]), st, diplo=dp
    )
    t3 = [o[1] for o in out['options'] if o[0].startswith('d')]
    check(
        "Refuse Rome's offer of peace, and seek peace with Masaesyli." in t3
        and not any(t.startswith('Put off') for t in t3),
        t3,
    )
    check(
        out['source'] == 'model'
        and p['status'] == 'declined'
        and 't20 rom_carthage make_peace rom_masaesyli' in out['orders'],
        (out['source'], p['status'], out['orders']),
    )
    return f"no offer: {len(t1)} in list 1; offer waiting: {len(t2)}; last answer: {len(t3)}"


@case('peace offers list')
def _():
    return peace_all_check()


def march_unfounded_check():
    st = S(3, 'rom_carthage', **CARTH_VS_SYR)
    ch = Chat([('No new war', 'March your army on Syracusae'), ('No new war', 'Keep your armies')])
    out, _ = go(ch, st)
    check(
        len(ch.calls) == 2
        and 'you are not at war with Syracuse and you did not declare war on them' in ch.calls[1]['user'],
        ch.calls[-1]['user'][-300:],
    )
    check(
        "To fix it, either" in ch.calls[1]['user']
        and "'Keep your armies on defense at home this year (no offensive target).' or another option in list 2"
        in ch.calls[1]['user'],
        ch.calls[1]['user'][-400:],
    )
    check(
        out['chosen_army'].startswith('Keep your armies') and out['source'] == 'model',
        (out['chosen_army'], out['source']),
    )


@case('march without war is refused')
def _():
    march_unfounded_check()


def peace_attack_check():
    st = S(3, 'rom_carthage', **CARTH_VS_TURD)
    ch = Chat([('Seek peace with Turdetani', 'Take Kartuba'), ('Seek peace with Turdetani', 'Keep your armies')])
    out, _ = go(ch, st)
    check(
        len(ch.calls) == 2
        and 'you chose peace with Turdetani, but your army marches against a city of Turdetani' in ch.calls[1]['user'],
        ch.calls[-1]['user'][-300:],
    )
    check(
        out['chosen_diplo'].startswith('Seek peace')
        and out['chosen_army'].startswith('Keep your armies')
        and out['source'] == 'model',
        out['chosen_text'],
    )
    ch2 = Chat([('Seek peace with Turdetani', 'Take Kartuba')])
    out2, _ = go(ch2, S(3, 'rom_carthage', **CARTH_VS_TURD))
    check(
        out2['source'] == 'fallback'
        and out2['chosen_diplo'].startswith('Seek peace')
        and out2['chosen_army'].startswith('Keep your armies'),
        out2['chosen_text'],
    )
    check(not any(' take ' in o or ' march ' in o for o in out2['orders']), out2['orders'])


@case('peace with attack is refused')
def _():
    peace_attack_check()


def defense_check():
    st = S(3, 'rom_carthage', **CARTH_VS_TURD)
    out, d = go(Chat([('No new war', 'Keep your armies')]), st)
    check(
        "Keep your army's present orders." not in out['brief']
        and all("present orders" not in o[1] for o in out['options']),
        out['brief'],
    )
    check(any(o[1] == B.DEFEND_TEXT for o in out['options']), [o[1] for o in out['options']])
    check(out['orders'] == ['t3 rom_carthage hold'], out['orders'])
    st0 = S(4, 'rom_carthage', at_war='', armies='12:9@95,300')
    o0, _ = go(Chat([('No new war', 'Keep your armies')]), st0)
    check(any(o[1] == B.DEFEND_TEXT for o in o0['options']) and o0['orders'] == ['t4 rom_carthage hold'], o0['orders'])
    d2 = B.Diplo()
    d2.misc.setdefault('standing', {})['rom_carthage'] = {
        'verb': 'take',
        'region': 'rom_baetica_baeturia',
        'turn': 2,
        'owner': 'rom_turdetani',
    }
    st2 = S(3, 'rom_carthage', march='rom_baetica_baeturia', **CARTH_VS_TURD)
    o2, d2 = go(Chat([('No new war', 'Keep your armies')]), st2, diplo=d2)
    check(
        'rom_carthage' not in d2.misc['standing'] and o2['orders'] == ['t3 rom_carthage hold'],
        (d2.misc['standing'], o2['orders']),
    )


@case('defense option replaces keep orders')
def _():
    defense_check()


def cap_check():
    c = lambda r: {'risk appetite': (r - 5) / 5.0}
    mid, hi = c(5), c(8)
    d = B.Diplo()
    war = lambda k, *at: d.legal_war(
        'rom_carthage', k, 3, S(3, 'rom_carthage', at_war=','.join(at)), mid if k != 'x' else hi
    )
    check(
        war('rom_syracuse', 'rom_turdetani', 'rom_macedon')
        and 'too many wars' in war('rom_syracuse', 'rom_turdetani', 'rom_macedon'),
        'two wars: no third (mid)',
    )
    check(war('rom_syracuse', 'rom_turdetani') is None, 'one war: a second is allowed (mid)')
    check(
        war('rom_syracuse', 'rom_turdetani', 'rom_slave', 'rom_rome_secession', 'rom_macedon_civil_war') is None,
        'uprisings counted',
    )
    stx = lambda *at: S(3, 'rom_carthage', at_war=','.join(at))
    check(
        d.legal_war('rom_carthage', 'rom_syracuse', 3, stx('rom_turdetani', 'rom_macedon'), hi) is None,
        'high risk, two wars: allowed',
    )
    check(
        'too many wars'
        in (
            d.legal_war('rom_carthage', 'rom_syracuse', 3, stx('rom_turdetani', 'rom_macedon', 'rom_arevaci'), hi) or ''
        ),
        'high risk, three wars: refused',
    )
    check(
        d.legal_war('rom_carthage', 'rom_syracuse', 3, stx('rom_turdetani', 'rom_macedon', 'rom_slave'), hi) is None,
        'high risk, two wars and a rebel',
    )
    for k in ('rom_slave', 'rom_rome_secession', 'rom_carthage_civil_war', 'rom_rebels'):
        check(B.is_uprising(k), k)
    for k in ('rom_rome', 'rom_syracuse', 'rom_arevaci', 'rom_epirus'):
        check(not B.is_uprising(k), k)


@case('war cap by risk')
def _():
    cap_check()


def parse_armies_check():
    st = S(3, 'rom_carthage', armies='12:9@95,300;14:5@100,300;20:2@1,2', **{'targets': ''})
    check(
        [(a['cqi'], a['units'], a['x'], a['y']) for a in st['armies']]
        == [(12, 9, 95, 300), (14, 5, 100, 300), (20, 2, 1, 2)],
        st['armies'],
    )
    old = B.parse_state(
        "x | STATE turn=3 | faction=rom_carthage | at_war= | events= | army=11@343,366 | targets= | march=none | check=ok"
    )
    check(
        old['armies'] == [] and B.armies_of(old) == [{'cqi': None, 'units': 11, 'x': 343, 'y': 366}], B.armies_of(old)
    )


@case('armies field parsing')
def _():
    parse_armies_check()


def turns_check():
    for hexes, turns in ((0, 1), (1, 1), (20, 1), (21, 2), (26, 2), (27, 3), (41, 5), (45, 6), (60, 8)):
        check(B.turns_for(hexes) == turns, f'{hexes} hexes -> {B.turns_for(hexes)}, want {turns}')


@case('turns for route hexes')
def _():
    turns_check()


def pick_check():
    reg = 'rom_baetica_baeturia'
    tile = tuple(B.WORLD['pos'][reg])
    seen = []

    def fake_hexes(a, b):
        seen.append((a, b))
        return {(95, 300): 30, (100, 300): 6, (150, 300): 61, (101, 301): 12, (160, 300): 45, (170, 300): 60}[a]

    with patched(route_hexes=fake_hexes):
        st = S(
            3,
            'rom_carthage',
            armies='12:9@95,300;14:5@100,300;16:20@150,300',
            targets=f'{reg}:rom_turdetani:15',
            at_war='rom_turdetani',
        )
        p = B.pick_army(st, reg)
        check(p == {'cqi': 12, 'units': 9, 'turns': 3}, p)
        check(all(b == tile for _, b in seen), 'the route goes to the settlement tile of the region')
        st = S(
            3,
            'rom_carthage',
            armies='12:9@95,300;14:9@100,300',
            targets=f'{reg}:rom_turdetani:15',
            at_war='rom_turdetani',
        )
        check(B.pick_army(st, reg) == {'cqi': 14, 'units': 9, 'turns': 1}, B.pick_army(st, reg))
        st = S(3, 'rom_carthage', armies='18:9@160,300', targets=f'{reg}:rom_turdetani:15', at_war='rom_turdetani')
        check(B.pick_army(st, reg) == {'cqi': 18, 'units': 9, 'turns': 6}, B.pick_army(st, reg))
        st = S(3, 'rom_carthage', armies='19:9@170,300', targets=f'{reg}:rom_turdetani:15', at_war='rom_turdetani')
        check(B.pick_army(st, reg) == {'cqi': 19, 'units': 9, 'turns': 8}, B.pick_army(st, reg))
        st = S(3, 'rom_carthage', armies='16:20@150,300', targets=f'{reg}:rom_turdetani:15', at_war='rom_turdetani')
        check(B.pick_army(st, reg) is None, 'beyond 60 hexes')
        st = S(
            3,
            'rom_carthage',
            armies='12:9@95,300;14:5@100,300',
            targets=f'{reg}:rom_turdetani:15',
            at_war='rom_turdetani',
        )
        dl, al, ill = B.enumerate_split(st, B.Record(), B.Diplo(), B.centred(B.traits_of(SYSTEMS['rom_carthage'])))
        m = next(o for o in al if o['kind'] == 'MARCH')
        check(m['orders'] == [f'rom_carthage march {reg} army=12 turns=3'], m['orders'])
        check("(about three turns' march)" in m['text'], m['text'])
        t = next(o for o in al if o['kind'] == 'TAKE')
        check(t['orders'] == [f'rom_carthage take {reg} army=12 turns=3'], t['orders'])
        st = S(3, 'rom_carthage', armies='18:9@160,300', targets=f'{reg}:rom_turdetani:15', at_war='rom_turdetani')
        dl, al, ill = B.enumerate_split(st, B.Record(), B.Diplo(), B.centred(B.traits_of(SYSTEMS['rom_carthage'])))
        m = next(o for o in al if o['kind'] == 'MARCH')
        check(
            m['orders'] == [f'rom_carthage march {reg} army=18 turns=6'] and "(about 6 turns' march)" in m['text'],
            (m['orders'], m['text']),
        )
        st = S(3, 'rom_carthage', armies='16:20@150,300', targets=f'{reg}:rom_turdetani:15', at_war='rom_turdetani')
        dl, al, ill = B.enumerate_split(st, B.Record(), B.Diplo(), B.centred(B.traits_of(SYSTEMS['rom_carthage'])))
        check(not any(o['kind'] in ('MARCH', 'TAKE') for o in al), [o['text'] for o in al])
        check(any('Kartuba' in t and B.no_reach_reason() in w for t, w in ill), ill)
        check(
            'no army of yours can reach it within 8 turns; your forces must rebuild or wait' == B.no_reach_reason(),
            B.no_reach_reason(),
        )


@case('army choice by units and route')
def _():
    pick_check()


def fallback_check():
    reg = 'rom_baetica_baeturia'

    def fake_hexes(a, b):
        return {(160, 300): 45, (150, 300): 61}[a]

    with patched(route_hexes=fake_hexes):
        for pos, want_offer in (('160,300', True), ('150,300', False)):
            line = (
                f"x | STATE turn=1 | faction=rom_carthage | at_war=rom_turdetani | events= | army=9@{pos} | "
                f"targets={reg}:rom_turdetani:15 | march=none | check=ok"
            )
            st = B.parse_state(line)
            check(st['armies'] == [] and B.armies_of(st)[0]['x'] == int(pos.split(',')[0]), B.armies_of(st))
            dl, al, ill = B.enumerate_split(st, B.Record(), B.Diplo(), B.centred(B.traits_of(SYSTEMS['rom_carthage'])))
            ms = [o for o in al if o['kind'] == 'MARCH']
            if want_offer:
                check(
                    ms
                    and ms[0]['orders'] == [f'rom_carthage march {reg}']
                    and "(about 6 turns' march)" in ms[0]['text'],
                    [o['text'] for o in al],
                )
            else:
                check(not ms and any(B.no_reach_reason() in w for _, w in ill), ill)


@case('army from STATE line fallback')
def _():
    fallback_check()


def tile_check():
    pos = B.WORLD['pos']
    check(
        len(pos) >= 150
        and all(
            isinstance(v, (list, tuple)) and len(v) == 2 and all(isinstance(x, int) for x in v) for v in pos.values()
        ),
        'pos',
    )
    m = B.ppd_map()
    check(m is not None, B._PPD.get('err'))
    a, b = tuple(pos['rom_africa_zeugitana']), tuple(pos['rom_corsica_et_sardinia_sardinia'])
    h = B.route_hexes(a, b)
    check(h and h > 6, h)
    m.path, orig_path = (lambda *a, **k: (_ for _ in ()).throw(AssertionError('searched a route past the cap')), m.path)
    try:
        far = B.route_hexes((95, 300), (336, 287))
        check(far > B.MAX_HEXES and far == m.hexdist((95, 300), (336, 287)), far)
    finally:
        m.path = orig_path
    real = B.turns_for(B.route_hexes((330, 290), tuple(pos['rom_magna_graecia_sirako'])))
    check(real == 1, real)
    check(
        B.route_hexes((95, 300), tuple(pos['rom_baetica_baeturia'])) == 10
        and B.turns_for(B.route_hexes((95, 300), tuple(pos['rom_baetica_baeturia']))) == 1,
        B.route_hexes((95, 300), tuple(pos['rom_baetica_baeturia'])),
    )


@case('pathfinding map loads')
def _():
    tile_check()


def gone_check():
    st = S(4, 'rom_carthage', events='order_no_move:rom_baetica_baeturia:army_gone', **CARTH_VS_TURD)
    n = B.news_lines(st)
    want = 'The army you named for Kartuba is gone, so no army was sent there. Your other armies stay as they were.'
    check(want in n, n)
    check(not any('could not move against Kartuba' in x for x in n), n)
    st2 = S(4, 'rom_carthage', events='order_refused:rom_baetica_baeturia:army_gone', **CARTH_VS_TURD)
    check(want in B.news_lines(st2), B.news_lines(st2))
    plain = S(4, 'rom_carthage', events='order_no_move:rom_baetica_baeturia:blocked', **CARTH_VS_TURD)
    check(any('could not move against Kartuba' in x for x in B.news_lines(plain)), B.news_lines(plain))


@case('army_gone report sentence')
def _():
    gone_check()


def heir_run(turn=5, fac='rom_carthage', new_key='names_name_2147320148', systems=None, records=None, diplo=None):
    systems = systems if systems is not None else dict(SYSTEMS)
    records = records if records is not None else {F: B.Record() for F in B.MEN}
    diplo = diplo or B.Diplo()
    st = S(
        turn - 1, fac, at_war='rom_turdetani', extra=' | leader=' + (B.MEN[fac].get('forename_key') or 'names_name_1')
    )
    B.world_changes([st], systems, records, diplo, turn - 1)
    records[fac].entries.append(
        {'turn': 2, 'kind': 'war', 'key': 'rom_turdetani', 'text': 'You went to war with Turdetani.'}
    )
    records[fac].brain_mem = {'x': 1}
    diplo.misc.setdefault('last_msg', {})[fac] = 'secret message'
    diplo.rel[f'{fac}>rom_macedon'] = 30
    diplo.world_news.append({'turn': 2, 'text': 'Rome made peace with Epirus.'})
    st2 = S(turn, fac, at_war='rom_turdetani', events=f'leader_changed:{fac}:{new_key}')
    out = B.world_changes([st2], systems, records, diplo, turn)
    return out, systems, records, diplo


def heirs_check():
    old_sheet = SYSTEMS['rom_carthage']
    old_label = B.MEN['rom_carthage']['label']
    out, systems, records, diplo = heir_run()
    ev = [e for e in out if e['event'] == 'heir']
    check(len(ev) == 1 and not [e for e in out if e['event'] == 'heir_failed'], out)
    e = ev[0]
    check(
        e['faction'] == 'rom_carthage'
        and e['old_label'] == old_label
        and e['generator_id']
        and e['culture'] == 'carthaginian'
        and e['private_cleared'] is True
        and e['public_kept'] >= 1,
        e,
    )
    new = systems['rom_carthage']
    check(new != old_sheet and f"You are {e['new_label']}," in new and e['new_label'] == 'Anatolios', new[:200])
    tr = B.traits_of(new)
    check(set(tr) == set(B.AXES), tr)
    check(
        B.MEN['rom_carthage']['label'] == e['new_label'] and B.MEN['rom_carthage']['man'] == e['generator_id'],
        B.MEN['rom_carthage'],
    )
    r = records['rom_carthage']
    check(
        [x['kind'] for x in r.entries] == ['succession']
        and old_label in r.entries[0]['text']
        and not getattr(r, 'brain_mem', None)
        and r.pending is None,
        r.entries,
    )
    check(
        'rom_carthage' not in diplo.misc['last_msg'] and not [k for k in diplo.rel if k.startswith('rom_carthage>')],
        (diplo.misc['last_msg'], diplo.rel),
    )
    check(any('Rome made peace with Epirus' in n['text'] for n in diplo.world_news), diplo.world_news)
    pids = set(json.load(open(PROMPTS)))
    check(e['generator_id'] not in pids and e['generator_id'] in diplo.misc['heirs_used'], e['generator_id'])
    for k, v in MEN0.items():
        B.MEN[k].clear()
        B.MEN[k].update(copy.deepcopy(v))
    again = heir_run()[0]
    check([x for x in again if x['event'] == 'heir'][0]['generator_id'] == e['generator_id'], 'not deterministic')
    out2 = B.world_changes(
        [S(9, 'rom_carthage', at_war='', events='leader_changed:rom_carthage:names_name_2147320948')],
        systems,
        records,
        diplo,
        9,
    )
    e2 = [x for x in out2 if x['event'] == 'heir'][0]
    check(
        e2['generator_id'] != e['generator_id']
        and e2['generator_id'] in diplo.misc['heirs_used']
        and e2['new_label'] == 'Kallikrates',
        e2,
    )
    fresh = dict(SYSTEMS)
    B.restore_heirs(fresh, diplo)
    check(f"You are {e2['new_label']}," in fresh['rom_carthage'], fresh['rom_carthage'][:120])
    return 'heir ' + e['generator_id'] + ' -> ' + e2['generator_id']


@case('heirs from generator batch')
def _():
    return heirs_check()


def local_check():
    st = S(
        3,
        'rom_carthage',
        at_war='rom_syracuse',
        armies='12:9@330,290',
        targets='rom_magna_graecia_sirako:rom_syracuse:12',
    )
    ch = Chat([('No new war', 'Keep your armies')])
    out, _ = go(ch, st)
    lines = out['local_context']
    check(lines and len(lines) <= 4 and all('rom_' not in x for x in lines), lines)
    check(
        'What you know of the places named below:' in out['brief'] and all(x in out['brief'] for x in lines),
        out['brief'][-900:],
    )
    check(len(ch.calls) == 1, 'no extra model call for the context')
    with patched(USE_SCRUB=True):
        check(all(not B.banned_hits(x, 'rom_carthage') for x in lines), lines)
    return lines[0][:60]


@case('local context lines')
def _():
    return local_check()


def local_scrub_check():
    st = S(
        3,
        'rom_carthage',
        at_war='rom_syracuse',
        armies='12:9@330,290',
        targets='rom_magna_graecia_sirako:rom_syracuse:12',
    )
    al = B.enumerate_split(st, B.Record(), B.Diplo(), B.centred(B.traits_of(SYSTEMS['rom_carthage'])))[1]
    m = B.brain_modules()
    orig = m['rc'].recall_lines
    m['rc'].recall_lines = lambda nm, units, k: [f'Caesar crossed the Rubicon near {nm}.']
    try:
        with patched(USE_SCRUB=True):
            got = B.local_context_lines('rom_carthage', st, SYSTEMS['rom_carthage'], al)
    finally:
        m['rc'].recall_lines = orig
    check(not any('Caesar' in x for x in got), got)


@case('post-272 BC line dropped')
def _():
    local_scrub_check()


def own_name_check():
    with patched(USE_SCRUB=True):
        check(
            B.banned_hits('Hannibal holds Carthago.', 'rom_carthage') == [],
            B.banned_hits('Hannibal holds Carthago.', 'rom_carthage'),
        )
        check(B.banned_hits('Caesar holds Carthago.', 'rom_carthage') != [], 'Caesar must still be banned')
        check(
            B.banned_hits('Hannibal holds Carthago.', 'rom_macedon') != [], 'Hannibal is still banned for another ruler'
        )
        got = B.history_check('rom_carthage', 'Hannibal means to hold his own cities.', '', {'brief': 'x', 'sheet': ''})
        check('Hannibal' not in (got or ''), got)
        got = B.history_check(
            'rom_macedon', 'Hannibal means to hold his own cities.', '', {'brief': 'x', 'sheet': ''}
        )
        check(got and 'Hannibal' in got, got)


@case('own name is not a fault')
def _():
    own_name_check()


class FakeOllama(http.server.BaseHTTPRequestHandler):
    log = []

    def log_message(self, *a):
        pass

    def do_GET(self):
        body = json.dumps(
            {'models': [{'name': 'm:1', 'digest': 'abc123def', 'details': {}}]}
            if self.path == '/api/tags'
            else {'version': '0.0-test'}
        ).encode()
        self.send_response(200)
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        pl = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        FakeOllama.log.append(pl)
        if pl.get('format'):
            sch = pl['format']['anyOf'][0]['properties'] if 'anyOf' in pl['format'] else pl['format']['properties']
            content = json.dumps(
                {
                    'war_and_peace': sch['war_and_peace']['enum'][0],
                    'army': sch['army']['enum'][0],
                    'why': 'He judges it wise.',
                    'message': '',
                }
            )
        else:
            content = 'OK'
        body = json.dumps(
            {'message': {'content': content}, 'done_reason': 'stop', 'prompt_eval_count': 10, 'eval_count': 5}
        ).encode()
        self.send_response(200)
        self.end_headers()
        self.wfile.write(body)


def run_check():
    srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0), FakeOllama)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    FakeOllama.log = []
    url = f'http://127.0.0.1:{srv.server_address[1]}'
    gd = os.path.join(tempfile.mkdtemp(dir=TMP), 'game_io')
    os.makedirs(gd)
    open(os.path.join(gd, 'from_game.log'), 'w').close()
    proc = None
    try:
        env = dict(
            os.environ,
            POLL_S='0.1',
            HEARTBEAT_S='0.2',
            RULERS='rom_rome,rom_carthage,rom_macedon',
            PROMPTS_JSON=PROMPTS,
        )
        proc = subprocess.Popen(
            [
                sys.executable,
                os.path.join(CAMPAIGN, 'bridge.py'),
                'run',
                url,
                os.path.join(gd, 'from_game.log'),
                os.path.join(gd, 'orders.txt'),
                gd,
                'm:1',
                'abc',
            ],
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        time.sleep(2.5)
        with open(os.path.join(gd, 'from_game.log'), 'a') as f:
            for F in ('rom_rome', 'rom_carthage', 'rom_macedon'):
                f.write(
                    f"t | STATE turn=1 | faction={F} | at_war=rom_syracuse | events= | army=9@330,290 | armies=12:9@330,290 | "
                    f"targets=rom_magna_graecia_sirako:rom_syracuse:12 | march=none | check=ok | load=1 | seq=1\n"
                )
        t0 = time.time()
        while time.time() - t0 < 25 and not os.path.exists(os.path.join(gd, 'orders_t1.txt')):
            time.sleep(0.2)
        open(os.path.join(gd, 'stop.txt'), 'w').close()
        out, _ = proc.communicate(timeout=30)
        check(os.path.exists(os.path.join(gd, 'orders_t1.txt')), 'no orders file: ' + out[-500:])
        check(FakeOllama.log[0]['options']['num_predict'] == 1, 'first request not the warm-up')
        asks = [p for p in FakeOllama.log if p.get('format')]
        check(len(asks) >= 3 and all(p['options']['num_predict'] == 300 for p in asks), [p['options'] for p in asks])
        check(
            all(
                all(
                    set(b['properties']) == {'war_and_peace', 'army', 'why', 'message'}
                    for b in p['format'].get('anyOf', [p['format']])
                )
                for p in asks
            ),
            asks[0]['format'],
        )
        ev = [json.loads(l) for l in open(os.path.join(gd, 'bridge_log.jsonl'))]
        start = [e for e in ev if e.get('event') == 'start'][0]
        check(start['warm']['ppd_map'] is not None, start.get('warm'))
        dec = [e for e in ev if e.get('event') == 'decision']
        check(
            len(dec) == 3 and all(e['source'] == 'model' and 'chosen_diplo' in e for e in dec),
            [(e['faction'], e['source']) for e in dec],
        )
        return f"{len(FakeOllama.log)} requests; warm-up first, then {len(asks)} two-list asks at num_predict 300"
    finally:
        if proc is not None and proc.poll() is None:
            proc.kill()
            proc.wait()
        srv.shutdown()


@case('run against fake Ollama')
def _():
    return run_check()


THREE_RULERS_LOG = os.path.join(HERE, 'records', 'three_rulers_from_game.log')
EPEIROS_MARCH = {'verb': 'march', 'region': 'rom_macedonia_epeiros', 'turn': 7, 'owner': 'rom_epirus', 'army': 18}
PRESS = ('No new war and no peace', 'Press on against Apollonia')


def recorded_states(F='rom_macedon'):
    out = {}
    for l in open(THREE_RULERS_LOG, encoding='utf-8', errors='replace'):
        if '| STATE turn=' in l and f'| faction={F} |' in l:
            st = B.parse_state(l.strip())
            out.setdefault(st['turn'], st)
    return out


def press_on_check():
    sts = recorded_states()
    st8 = sts[8]
    line8 = next(
        l
        for l in open(THREE_RULERS_LOG, encoding='utf-8', errors='replace')
        if '| STATE turn=8 | faction=rom_macedon |' in l
    )
    check(
        'force_gone:18:destroyed_or_left_without_general' in line8 and [a['cqi'] for a in B.armies_of(st8)] == [23, 20],
        B.armies_of(st8),
    )
    d = B.Diplo()
    d.misc.setdefault('standing', {})['rom_macedon'] = dict(EPEIROS_MARCH)
    out, d = go(Chat([PRESS]), st8, diplo=d)
    want = "Press on against Apollonia (Epirus) with another army (about 7 turns' march)."
    check(any(o[1] == want for o in out['options']), [o[1] for o in out['options'] if 'Apollonia' in o[1]])
    check(out['orders'] == ['t8 rom_macedon march rom_macedonia_epeiros army=20 turns=7'], out['orders'])
    check(
        d.misc['standing']['rom_macedon'].get('army') == 20 and d.misc['standing']['rom_macedon']['verb'] == 'march',
        d.misc['standing'],
    )
    d2 = B.Diplo()
    d2.misc.setdefault('standing', {})['rom_macedon'] = {k: v for k, v in EPEIROS_MARCH.items() if k != 'army'}
    o2, d2 = go(Chat([PRESS]), st8, diplo=d2)
    check(
        o2['orders'] == ['t8 rom_macedon march rom_macedonia_epeiros army=20 turns=7']
        and d2.misc['standing']['rom_macedon']['army'] == 20,
        o2['orders'],
    )
    o3, d = go(Chat([PRESS]), sts[9], diplo=d)
    check(
        any(o[1] == 'Press on against Apollonia (Epirus): keep it as your war aim.' for o in o3['options'])
        and o3['orders'] == [],
        o3['orders'],
    )
    check(
        d.misc['standing']['rom_macedon'].get('army') == 20 and d.misc['standing']['rom_macedon']['turn'] == 9,
        d.misc['standing'],
    )
    d4 = B.Diplo()
    o4, d4 = go(Chat([('No new war and no peace', 'Take Apollonia')]), st8, diplo=d4)
    check(
        o4['orders'] == ['t8 rom_macedon take rom_macedonia_epeiros army=20 turns=7']
        and d4.misc['standing']['rom_macedon']['army'] == 20,
        (o4['orders'], d4.misc.get('standing')),
    )


@case('Macedon t8 press on')
def _():
    press_on_check()


def replay_press():
    d, rec, res = B.Diplo(), B.Record(), []
    d.misc.setdefault('standing', {})['rom_macedon'] = dict(EPEIROS_MARCH)
    sts = recorded_states()
    for t in range(8, 18):
        out, d = go(Chat([PRESS]), sts[t], diplo=d, rec=rec)
        res.append(
            [
                t,
                out['orders'],
                [o[1] for o in out['options'] if o[1].startswith('Press on')],
                [a['cqi'] for a in B.armies_of(sts[t])],
            ]
        )
        res[-1].append(d.misc['standing']['rom_macedon'].get('army'))
    return res


def replay_press_check():
    res = replay_press()
    check([r[0] for r in res] == list(range(8, 18)), res)
    sent = {r[0]: r[1] for r in res if r[1]}
    gone_turns, army = [], 18
    for r in res:
        if army not in r[3]:
            gone_turns.append(r[0])
        army = r[4]
    check(sorted(sent) == gone_turns == [8, 17], (sent, gone_turns))
    check(sent[8] == ['t8 rom_macedon march rom_macedonia_epeiros army=20 turns=7'], sent[8])
    check(all(r[4] in r[3] for r in res), [(r[0], r[4], r[3]) for r in res])
    return '; '.join(f"t{t}: {o[0].split(' ', 1)[1]}" for t, o in sorted(sent.items()))


@case('Macedon t8-t17 replay')
def _():
    return replay_press_check()


class saved:
    NAMES = ('AGGRESSION_W', 'START_FRIENDS', 'CULTURE_OF', 'RULER_SHEETS', 'RULER_META_FILE', 'AUTOPLAY', 'PROFILES')

    def __enter__(self):
        self.d = {k: copy.deepcopy(getattr(B, k)) for k in self.NAMES}
        self.rulers, self.src, self.dirs, self.rows = (
            list(B.RULERS),
            B.RULERS_SOURCE,
            list(B.CULTURE_PACK_DIRS),
            B._GEN['rows'],
        )
        return self

    def __exit__(self, *a):
        for k, v in self.d.items():
            t = getattr(B, k)
            t.clear()
            t.update(v)
        B.RULERS[:] = self.rulers
        B.RULERS_SOURCE, B._GEN['rows'] = self.src, self.rows
        B.CULTURE_PACK_DIRS[:] = self.dirs


FOUR_JSON = {
    'order': ['rom_rome', 'rom_carthage', 'rom_macedon', 'rom_epirus'],
    'MEN': {
        'rom_rome': {'man': 'ruler-rome', 'label': 'Rome'},
        'rom_carthage': {'man': 'ruler-carthage', 'label': 'Carthage'},
        'rom_macedon': {'man': 'ruler-macedon', 'label': 'Macedon'},
        'rom_epirus': {
            'man': 'test-epirote-ruler',
            'label': 'Pyrrhus',
            'culture': 'epirote',
            'start_friends': ['rom_athens'],
            'aggression_w': 0.35,
            'war_candidates': ['rom_macedon', 'rom_rome'],
        },
    },
    'traits': {'rom_epirus': {a: {'score': s, 'reason': 'test'} for a, s in zip(B.AXES, (9, 3, 8, 7, 5, 6))}},
}


def write_json(d, name='rulers.json'):
    p = os.path.join(tempfile.mkdtemp(prefix='r_', dir=TMP), name)
    json.dump(d, open(p, 'w'))
    return p


def meta_check():
    with saved():
        old_carth = list(B.START_FRIENDS['rom_carthage'])
        B.load_rulers_json([write_json(FOUR_JSON)])
        check(B.RULERS == ['rom_rome', 'rom_carthage', 'rom_macedon', 'rom_epirus'], B.RULERS)
        check(B.CULTURE_OF['rom_epirus'] == 'epirote' and B.HEIR_CULTURE['rom_epirus'] == 'epirote', B.CULTURE_OF)
        check(
            B.START_FRIENDS['rom_epirus'] == ['rom_athens'] and B.START_FRIENDS['rom_carthage'] == old_carth,
            B.START_FRIENDS,
        )
        check(abs(B.AGGRESSION_W['rom_epirus'] - 0.35) < 1e-9, B.AGGRESSION_W)
        check(B.MEN['rom_epirus']['war_candidates'] == ('rom_macedon', 'rom_rome'), B.MEN['rom_epirus'])
        tr = B.traits_of(B.RULER_SHEETS['rom_epirus'])
        check(tr['risk appetite'] == 9 and tr['friendliness'] == 6, tr)
        d = B.Diplo()
        why = d.legal_war('rom_epirus', 'rom_athens', 3, S(3, 'rom_epirus', at_war=''), {'risk appetite': 0.8})
        check(isinstance(why, str) and 'friend or client' in why, why)
        B.load_rulers_json([write_json({'MEN': {'rom_carthage': {'man': 'ruler-carthage', 'label': 'Carthage'}}})])
        check(
            B.CULTURE_OF['rom_carthage'] == 'carthaginian' and B.START_FRIENDS['rom_carthage'] == old_carth,
            (B.CULTURE_OF, B.START_FRIENDS),
        )
        check(
            B.START_FRIENDS.get('rom_epirus') == []
            and 'rom_epirus' not in B.AGGRESSION_W
            and B.CULTURE_OF.get('rom_epirus') == 'macedonian'
            and 'rom_epirus' not in B.RULER_SHEETS
            and 'rom_epirus' not in B.RULER_META_FILE,
            (B.START_FRIENDS.get('rom_epirus'), B.AGGRESSION_W, B.CULTURE_OF.get('rom_epirus'), list(B.RULER_SHEETS)),
        )
    return 'culture epirote, friends [rom_athens], aggression_w 0.35'


@case('rulers.json tables')
def _():
    return meta_check()


def seat_check():
    with saved():
        gd = tempfile.mkdtemp(prefix='seat_', dir=TMP)
        open(os.path.join(gd, 'seat.txt'), 'w').write('rom_epirus\n')
        check(
            B.apply_seat(gd) == 'rom_epirus'
            and B.MEN['rom_epirus'].get('bystander') is True
            and not B.MEN['rom_rome'].get('bystander'),
            {F: m.get('bystander') for F, m in B.MEN.items()},
        )
        open(os.path.join(gd, 'seat.txt'), 'w').write('rom_parthia\n')
        B.apply_seat(gd)
        check(not any(m.get('bystander') for m in B.MEN.values()), {F: m.get('bystander') for F, m in B.MEN.items()})
        os.remove(os.path.join(gd, 'seat.txt'))
        B.apply_seat(gd)
        check(
            B.MEN['rom_rome'].get('bystander') is True and not B.MEN['rom_epirus'].get('bystander'),
            'no seat file: Rome',
        )


@case('seat ruler bystander')
def _():
    seat_check()


EPIROTE = {
    'culture': 'epirote',
    'culture_name': 'Epirote',
    'language': 'Greek',
    'invented': True,
    'men': [
        {
            'id': 'epirote-t001',
            'name': 'Alketas son of Neoptolemos',
            'age': 41,
            'class': 'noble',
            'rank_name': 'a hipparch',
            'home': 'Ambrakia',
            'temperament': {
                'risk_appetite': 7,
                'patience': 4,
                'temper': 6,
                'stubbornness': 8,
                'loyalty': 9,
                'friendliness': 3,
            },
            'beliefs': ['A king keeps faith with the men who follow him.'],
            'memories': [{'year_bc': 280, 'text': 'You rode with the king to Italy.'}],
            'goals': ['Keep Ambrakia safe.'],
            'fears': ['A long war far from home.'],
        },
        {'id': 'epirote-t002', 'name': 'Broken Man', 'temperament': {'risk_appetite': 7}},
    ],
}


def pack_check():
    with saved():
        pd = os.path.dirname(write_json(EPIROTE, 'pack_epirote.json'))
        B.CULTURE_PACK_DIRS[:] = [pd]
        B._GEN['rows'] = None
        rows = B.generator_rows()
        pack = [r for r in rows if r.get('_pack')]
        check(
            [r['id'] for r in pack] == ['epirote-t001'] and len(rows) - len(pack) == 1200,
            (len(rows), [r['id'] for r in pack]),
        )
        B.CULTURE_OF['rom_epirus'] = 'epirote'
        B.RULERS[:] = ['rom_rome', 'rom_carthage', 'rom_macedon', 'rom_epirus']
        systems = dict(SYSTEMS)
        systems.setdefault('rom_epirus', B.placeholder_sheet('rom_epirus'))
        records = {F: B.Record() for F in B.MEN}
        out, systems, records, diplo = heir_run(
            fac='rom_epirus', new_key='names_name_999999001', systems=systems, records=records
        )
        ev = [e for e in out if e['event'] == 'heir']
        check(
            len(ev) == 1 and ev[0]['generator_id'] == 'epirote-t001' and ev[0]['culture'] == 'epirote',
            ('heir events', out),
        )
        sh = systems['rom_epirus']
        tr = B.traits_of(sh)
        check(
            f"You are {ev[0]['new_label']}," in sh
            and tr
            == {'risk appetite': 7, 'patience': 4, 'temper': 6, 'stubbornness': 8, 'loyalty': 9, 'friendliness': 3},
            (sh[:300], tr),
        )
        check(
            '\n- 8 years ago: You rode with the king to Italy.' in sh
            and 'You are Alketas son of Neoptolemos, an Epirote noble of about 41' in sh
            and 'rom_' not in sh,
            sh[-700:],
        )
        check(
            B.PROFILES.get('rom_epirus')
            == B.pack_profile(next(r for r in B.generator_rows() if r['id'] == 'epirote-t001'), 'rom_epirus')
            and B.everyday_profile('rom_epirus')['languages'] == [('Greek', 'own')],
            B.PROFILES.get('rom_epirus'),
        )
        fresh = dict(systems)
        fresh['rom_epirus'] = sheet()
        B.restore_heirs(fresh, diplo)
        check(fresh['rom_epirus'] == sh, 'restart did not restore the pack heir')
        B.CULTURE_PACK_DIRS[:] = [tempfile.mkdtemp(prefix='none_', dir=TMP)]
        B._GEN['rows'] = None
        check(B.pick_heir('rom_epirus', 9, 'names_name_999999002', None, B.Diplo()) is None, 'an heir without a pack')
    return 'heir epirote-t001 from pack_epirote.json; the broken man is left out'


@case('culture pack heirs')
def _():
    return pack_check()


ODESSOS_TAKE = {'verb': 'take', 'region': 'rom_thracia_moesia', 'turn': 19, 'owner': 'rom_odryssia', 'army': 734}
PRESS_O = ('No new war and no peace', 'Press on against Odessos')


def press_stronger_check():
    sts = recorded_states()
    st20 = sts[20]
    check(
        [(a['cqi'], a['units']) for a in B.armies_of(st20)] == [(23, 15), (650, 12), (734, 4)]
        and 'order_no_move:rom_thracia_moesia:army_weak' in open(THREE_RULERS_LOG).read(),
        B.armies_of(st20),
    )
    d = B.Diplo()
    d.misc.setdefault('standing', {})['rom_macedon'] = dict(ODESSOS_TAKE)
    out, d = go(Chat([PRESS_O]), st20, diplo=d)
    want = "Press on against Odessos (Odrysian Kingdom) with a stronger army (about 6 turns' march)."
    check(any(o[1] == want for o in out['options']), [o[1] for o in out['options'] if 'Odessos' in o[1]])
    check(
        out['orders'] == ['t20 rom_macedon take rom_thracia_moesia army=23 turns=6']
        and d.misc['standing']['rom_macedon']['army'] == 23,
        (out['orders'], d.misc['standing']),
    )
    o2, d = go(Chat([PRESS_O]), sts[21], diplo=d)
    check(o2['orders'] == [] and d.misc['standing']['rom_macedon']['army'] == 23, o2['orders'])
    d3 = B.Diplo()
    d3.misc.setdefault('standing', {})['rom_macedon'] = dict(ODESSOS_TAKE, turn=18)
    st19 = dict(sts[19], march='rom_thracia_moesia')
    o3, d3 = go(Chat([PRESS_O]), st19, diplo=d3)
    check(
        o3['orders'] == []
        and any(o[1] == 'Press on against Odessos (Odrysian Kingdom): keep it as your war aim.' for o in o3['options']),
        o3['orders'],
    )


@case('Macedon t20 press on')
def _():
    press_stronger_check()


def picker_check():
    sts = recorded_states()
    st18, st19 = sts[18], sts[19]
    tile = tuple(B.WORLD['pos']['rom_thracia_moesia'])
    hx = {a['cqi']: B.route_hexes((a['x'], a['y']), tile) for a in B.armies_of(st19)}
    check(hx == {23: 63, 650: 75, 734: 43}, hx)
    check(
        B.pick_army(st19, 'rom_thracia_moesia') == {'cqi': 734, 'units': 4, 'turns': 5}
        and B.pick_army(st18, 'rom_thracia_moesia')['cqi'] == 734,
        B.pick_army(st19, 'rom_thracia_moesia'),
    )
    st = dict(st19, armies=[{'cqi': 734, 'units': 4, 'x': 481, 'y': 390}, {'cqi': 23, 'units': 15, 'x': 488, 'y': 385}])
    check(
        B.route_hexes((481, 390), tile) < B.route_hexes((488, 385), tile) <= B.MAX_HEXES
        and B.pick_army(st, 'rom_thracia_moesia')['cqi'] == 23,
        B.pick_army(st, 'rom_thracia_moesia'),
    )
    return 't19: 23 at 63 route hexes and 650 at 75 are over the cap of 60; 734 (43) is the only general inside it'


@case('picker takes most units')
def _():
    return picker_check()


REPLAY_PLAN = {19: ('No new war and no peace', 'Take Odessos'), 20: PRESS_O, 21: PRESS_O, 22: PRESS_O}
REPLAY_MARCH = {'verb': 'march', 'region': 'rom_macedonia_epeiros', 'turn': 18, 'owner': 'rom_epirus'}


def replay_check():
    d, rec, sts, res = B.Diplo(), B.Record(), recorded_states(), {}
    d.misc.setdefault('standing', {})['rom_macedon'] = dict(REPLAY_MARCH, army=18)
    for t in range(19, 23):
        out, d = go(Chat([REPLAY_PLAN[t]]), sts[t], diplo=d, rec=rec)
        res[t] = out['orders']
    check(
        res
        == {
            19: ['t19 rom_macedon take rom_thracia_moesia army=734 turns=5'],
            20: ['t20 rom_macedon take rom_thracia_moesia army=23 turns=6'],
            21: [],
            22: [],
        },
        res,
    )
    return 't19 army 734 (no general of 6+ in the cap), t20 army 23, then []'


@case('Macedon t19-t22 replay')
def _():
    return replay_check()


WEAK_TEXT = (
    "Your army sent against Odessos was too small to attack: the enemy force nearest the city was more than twice its size, "
    "so your generals held back. They now move that army as they judge best."
)


def weak_news_check():
    st20 = recorded_states()[20]
    check(
        any(
            e['kind'] == 'order_no_move' and e.get('key') == 'rom_thracia_moesia' and e.get('detail') == 'army_weak'
            for e in st20.get('events', [])
        ),
        st20.get('events'),
    )
    n = B.news_lines(st20)
    check(WEAK_TEXT in n and not any('could not move against Odessos' in x for x in n), n)
    gone = S(4, 'rom_carthage', events='order_no_move:rom_baetica_baeturia:army_gone', **CARTH_VS_TURD)
    check(
        'The army you named for Kartuba is gone, so no army was sent there. Your other armies stay as they were.'
        in B.news_lines(gone),
        B.news_lines(gone),
    )
    plain = S(4, 'rom_carthage', events='order_no_move:rom_baetica_baeturia:blocked', **CARTH_VS_TURD)
    check(
        'Your army could not move against Kartuba this year; your generals now move it as they judge best.'
        in B.news_lines(plain),
        B.news_lines(plain),
    )
    weak = S(4, 'rom_carthage', events='order_no_move:rom_baetica_baeturia:army_weak', **CARTH_VS_TURD)
    check(
        any(x.startswith('Your army sent against Kartuba was too small to attack:') for x in B.news_lines(weak))
        and not any('could not move against Kartuba' in x for x in B.news_lines(weak)),
        B.news_lines(weak),
    )
    return 't20: "' + WEAK_TEXT[:58] + '..."'


@case('army_weak sentence')
def _():
    return weak_news_check()


def validate_mod_module():
    import importlib.util

    spec = importlib.util.spec_from_file_location('mods_validate', os.path.join(B.ROOT, 'mods', 'validate.py'))
    vm = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(vm)
    return vm


def own_wide_check():
    F, LINE = 'rom_seleucid', 'The Seleucid house holds {nm}.'
    check(B.NAMES.get(F) == 'Seleucid', B.NAMES.get(F))
    keep = {
        k: (d.get(F), F in d)
        for k, d in (('MEN', B.MEN), ('CULTURE_OF', B.CULTURE_OF), ('RULER_META_FILE', B.RULER_META_FILE))
    }
    B.MEN[F] = {'man': 'ruler-seleucid', 'label': 'Antiochos, son of Seleukos', 'war_candidates': ()}
    B.CULTURE_OF[F] = 'seleucid'
    B.RULER_META_FILE[F] = {'culture': 'seleucid', 'culture_name': 'Seleucid'}
    m = B.brain_modules()
    orig = m['rc'].recall_lines
    try:
        with patched(USE_SCRUB=True):
            vm = validate_mod_module()
            check(
                B.ruler_own_names(F) == vm.name_set('Antiochos, son of Seleukos', 'Seleucid', 'seleucid', 'Seleucid'),
                (B.ruler_own_names(F), vm.name_set('Antiochos, son of Seleukos', 'Seleucid', 'seleucid', 'Seleucid')),
            )
            check(
                B.banned_hits('The Seleucid house holds Antioch.', F) == [],
                B.banned_hits('The Seleucid house holds Antioch.', F),
            )
            check(
                B.banned_hits('The Seleucid house holds Antioch.', 'rom_macedon') != [],
                'Seleucid must still be banned for another ruler',
            )
            check(
                B.banned_hits('Hannibal holds Antioch.', F) != [],
                'another post-272 BC name must still be caught for him',
            )
            m['rc'].recall_lines = lambda nm, units, k: [LINE.format(nm=nm)]
            al = [{'kind': 'TAKE', 'target': 'rom_magna_graecia_sirako', 'text': 'x'}]
            mine = B.local_context_lines(F, None, SYSTEMS['rom_macedon'], al)
            other = B.local_context_lines('rom_macedon', None, SYSTEMS['rom_macedon'], al)
            nm = B.REGION_NAMES['rom_magna_graecia_sirako']
            want = f'From your own memory, about {nm}: ' + LINE.format(nm=nm)
            check(want in mine, mine)
            check(want not in other, other)
    finally:
        m['rc'].recall_lines = orig
        for k, (v, had) in keep.items():
            d = getattr(B, k)
            if had:
                d[F] = v
            else:
                d.pop(F, None)
    return 'kept for rom_seleucid: "' + want + '"'


@case('ruler own names')
def _():
    return own_wide_check()


def news_home_check():
    F = 'rom_epirus'
    news = B.brain_mod('news')
    keep, had, reach = B.RULER_META_FILE.get(F), F in B.RULER_META_FILE, dict(news.REACH)
    try:
        B.RULER_META_FILE[F] = dict(keep or {}, home_regions=['rom_macedonia_epeiros', 'rom_macedonia_thessalia'])
        check(
            B.WORLD['capitals'].get(F) is None
            and B.news_region(F) == 'rom_macedonia_epeiros'
            and B.news_region('rom_macedon') == B.WORLD['capitals']['rom_macedon'] == 'rom_macedonia_makedonia',
            (B.WORLD['capitals'].get(F), B.news_region(F), B.news_region('rom_macedon')),
        )
        ev = {'actors': ['rom_macedon', 'rom_athens'], 'region': 'rom_macedonia_thessalia'}
        tier = news.tier_of({'faction': F, 'region': B.news_region(F)}, ev, B.hops_dist)
        check(tier in ('near', 'mid'), tier)
        news.REACH.update(near=1.0, mid=1.0, far=0.0, unknown=0.0)
        st_m = S(5, 'rom_macedon', at_war='rom_athens', events='battle_won:rom_athens:rom_macedonia_thessalia')
        st_e = S(5, F, at_war='rom_sparta')
        d = B.Diplo()
        d.begin_turn(5, [st_m, st_e])
        with patched(USE_NEWS=True):
            lines = B.brain_news(st_e, F, d)
        check(lines and all('rom_' not in x for x in lines), lines)
        return f'{F} placed at rom_macedonia_epeiros (tier {tier} for a battle at Larissa); told: "{lines[0][:70]}"'
    finally:
        news.REACH.clear()
        news.REACH.update(reach)
        if had:
            B.RULER_META_FILE[F] = keep
        else:
            B.RULER_META_FILE.pop(F, None)


@case('ruler without capital placed')
def _():
    return news_home_check()


BYST = dict(at_war='rom_syracuse', armies='12:9@330,290', targets='rom_magna_graecia_sirako:rom_syracuse:12')


def seat_march_check():
    keep = B.MEN['rom_carthage'].get('bystander')
    try:
        B.MEN['rom_carthage']['bystander'] = True
        st = S(3, 'rom_carthage', **BYST)
        dp = B.Diplo()
        dp.begin_turn(3, [st])
        al = B.enumerate_split(st, B.Record(), dp, B.centred(B.traits_of(SYSTEMS['rom_carthage'])))[1]
        check(not [o for o in al if o['kind'] == 'MARCH'], [o['text'] for o in al])
        B.MEN['rom_carthage']['bystander'] = False
        al2 = B.enumerate_split(st, B.Record(), dp, B.centred(B.traits_of(SYSTEMS['rom_carthage'])))[1]
        check([o for o in al2 if o['kind'] == 'MARCH'], [o['text'] for o in al2])
    finally:
        B.MEN['rom_carthage']['bystander'] = keep
    return 'the seat: no march in list 2; a ruler: the march'


@case('seat ruler offered no march')
def _():
    return seat_march_check()


def peace_turn(A, Bk, march_reg, own_reg):
    gd = tempfile.mkdtemp(prefix='peace_', dir=TMP)
    od = tempfile.mkdtemp(prefix='peaceo_', dir=TMP)
    d = B.Diplo()
    d.begin_turn(3, [S(3, A, at_war=Bk), S(3, Bk, at_war=A)])
    d.begin_turn(4, [S(4, A, at_war=Bk), S(4, Bk, at_war=A)])
    p, why = d.propose('peace', Bk, A, 4)
    check(p is not None, why)
    q, why2 = d.propose('peace', A, Bk, 4)
    check(q is not None, why2)
    sts = [S(5, A, at_war=Bk), S(5, Bk, at_war=A, armies='12:9@330,290', targets=f'{march_reg}:{A}:12')]
    chat_for = B.fake_chat_for({A: 'Accept', Bk + '.army': 'March'})
    recs = {F: B.Record() for F in B.MEN}
    B.handle_turn(sts, SYSTEMS, recs, chat_for, gd, od, diplo=d)
    orders = open(os.path.join(gd, 'orders_t5.txt')).read()
    evs = [json.loads(l) for l in open(os.path.join(od, 'bridge_log.jsonl'))]
    return orders, evs, d, recs, p, q


def peace_same_turn_check():
    orders, evs, d, recs, p, q = peace_turn('rom_carthage', 'rom_macedon', 'rom_africa_carthago', None)
    check('rom_macedon make_peace rom_carthage' in orders, orders)
    check(not re.search(r'rom_macedon (march|take) rom_africa_carthago', orders), orders)
    check(
        any(e.get('event') == 'peace_same_turn' and e.get('faction') == 'rom_macedon' for e in evs),
        [e.get('event') for e in evs],
    )
    check(q['status'] == 'withdrawn', q['status'])
    orders2, evs2, d2, recs2, p2, q2 = peace_turn('rom_macedon', 'rom_carthage', 'rom_magna_graecia_sirako', None)
    check('rom_carthage make_peace rom_macedon' in orders2, orders2)
    check(not re.search(r'rom_carthage (march|take) rom_magna_graecia_sirako', orders2), orders2)
    check(
        any(e.get('event') == 'orders_dropped' and e.get('faction') == 'rom_carthage' for e in evs2),
        [e.get('event') for e in evs2],
    )
    check(
        any('was called off' in (x.get('text') or '') for x in recs2['rom_carthage'].entries),
        recs2['rom_carthage'].entries,
    )
    return 'a later proposer: no march on the acceptor; an earlier one: his march line dropped; the reverse offer withdrawn'


@case('accepted peace ends war')
def _():
    return peace_same_turn_check()


def memory_keys_check():
    mm = B.brain_mod('memory')
    orig = mm.brief_lines
    try:
        mm.brief_lines = lambda mem, turn, name_of=None: [
            'You have learned: do not offer rom_athens battle on his terms; he has beaten you 3 times.',
            'You have learned: do not offer rom_zz_nobody battle on his terms; he has beaten you 3 times.',
            '? has beaten you twice.',
            'The story so far: you hold your own.',
        ]
        rec = B.Record()
        with patched(USE_MEMORY=True):
            got = B.brain_memory('rom_macedon', rec, S(6, 'rom_macedon'))
    finally:
        mm.brief_lines = orig
    check(
        got
        == [
            'You have learned: do not offer Athens battle on his terms; he has beaten you 3 times.',
            'The story so far: you hold your own.',
        ],
        got,
    )
    return got[0][:60]


@case('memory lesson names enemy')
def _():
    return memory_keys_check()


def qmark_check():
    st = S(5, 'rom_macedon', at_war='rom_epirus', events='battle_won:?:rom_macedonia_thessalia')
    lines = B.news_lines(st)
    check(any('won a battle' in l for l in lines) and not any(' ?' in l for l in lines), lines)
    r = B.Record()
    r.note_state(st)
    check(not [e for e in r.entries if e.get('key') == '?'], r.entries)
    r.entries.append({'turn': 2, 'kind': 'battle_lost', 'key': '?', 'text': None})
    check(not any('?' in l for l in r.lines(6, 'Macedon')), r.lines(6, 'Macedon'))
    return lines[0]


@case('battle without enemy')
def _():
    return qmark_check()


def brief_terms_check():
    with patched(USE_SCRUB=True):
        why = 'The Seleucid kings are far away; I hold my own cities first.'
        ok = B.history_check(
            'rom_carthage', why, '', {'brief': 'Seleucid holds Antioch. Your options: ...', 'sheet': ''}
        )
        bad = B.history_check('rom_carthage', why, '', {'brief': 'Your options: ...', 'sheet': ''})
        bad2 = B.history_check(
            'rom_carthage', 'Caesar is far away.', '', {'brief': 'Seleucid holds Antioch.', 'sheet': ''}
        )
    check(ok is None, ok)
    check(bad and 'Seleucid' in bad and bad2 and 'Caesar' in bad2, (bad, bad2))
    return 'Seleucid passes when his brief names it; not otherwise; Caesar never'


@case('own brief allows later terms')
def _():
    return brief_terms_check()


def people_check():
    ctx = {
        'brief': 'You are at war with Syria and Persia.',
        'names': {'Syria', 'Persia'},
        'F': 'rom_carthage',
        'sheet': '',
    }
    with patched(USE_SCRUB=False):
        t1, f1 = B.why_check('We must strike the Syrians and the Persians before winter.', ctx)
        t2, f2 = B.why_check('The Parthians are far.', ctx)
    check(f1 is None and t1 == 'We must strike the Syrians and the Persians before winter.', (t1, f1))
    check(f2 is None and t2 == 'The Parthians are far.', (t2, f2))
    check(
        B.people_word('Rhodians', {'Rhodos'})
        and B.people_word('Medes', {'Media'})
        and not B.people_word('Kabyle', {'Syria'}),
        'people_word',
    )
    return t1


@case('peoples names are kept')
def _():
    return people_check()


def news_names_check():
    news = B.brain_mod('news')
    keep = (dict(news.REACH), news.twist_chance, dict(news.TWIST_WEIGHTS), news.hedge, news.delay_turns)
    try:
        news.REACH.update(near=1.0, mid=1.0, far=1.0, unknown=1.0)
        news.delay_turns = lambda *a, **k: 0
        news.twist_chance = lambda hops, dishonest=False: 1.0
        news.TWIST_WEIGHTS.update(number=0, name=100, result=0)
        news.hedge = lambda conf: 'Men report that '
        sts = [
            S(
                5,
                'rom_carthage',
                at_war='rom_nova_carthago,rom_turdetani,rom_libya',
                events='battle_won:rom_nova_carthago:rom_africa_carthago;battle_lost:rom_turdetani:rom_baetica_baeturia;battle_won:rom_libya:rom_baetica_turdetania',
            ),
            S(
                5,
                'rom_rome',
                at_war='rom_syracuse,rom_etruscan',
                events='battle_won:rom_syracuse:rom_magna_graecia_sirako;battle_lost:rom_etruscan:rom_etruria_etruria',
            ),
        ]
        d = B.Diplo()
        d.begin_turn(5, sts)
        with patched(USE_NEWS=True):
            first = B.brain_news(S(5, 'rom_macedon'), 'rom_macedon', d)
            again = B.brain_news(S(6, 'rom_macedon'), 'rom_macedon', d)
    finally:
        news.REACH.clear()
        news.REACH.update(keep[0])
        news.twist_chance, news.hedge, news.delay_turns = keep[1], keep[3], keep[4]
        news.TWIST_WEIGHTS.clear()
        news.TWIST_WEIGHTS.update(keep[2])
    allx = first + again
    check(len(first) == 3 and len(again) >= 1, (first, again))
    check(all(not re.search(r'that [a-z]', x) for x in allx), allx)
    check(all('?' not in x for x in allx), allx)
    for x in allx:
        m = re.search(r'that (.+?) and (.+?) fought', x)
        check(m and m.group(1) != m.group(2), x)
    return first[0]


@case('news names and capital')
def _():
    return news_names_check()


def profile_meta_check():
    keep = B.RULER_META_FILE.get('rom_macedon')
    try:
        B.RULER_META_FILE['rom_macedon'] = {'language': 'Greek', 'everyday_regions': ['ITA']}
        B.PROFILES.pop('rom_macedon', None)
        prof = B.everyday_profile('rom_macedon')
        check(prof and 'ITA' in prof['regions'] and prof['languages'][0] == ('Greek', 'own'), prof)
    finally:
        if keep is None:
            B.RULER_META_FILE.pop('rom_macedon', None)
        else:
            B.RULER_META_FILE['rom_macedon'] = keep
    with saved():
        pd = os.path.dirname(write_json(EPIROTE, 'pack_epirote.json'))
        B.CULTURE_PACK_DIRS[:] = [pd]
        B._GEN['rows'] = None
        B.load_rulers_json([write_json(FOUR_JSON)])
        B.RULER_META_FILE['rom_epirus'].update(language='Greek', everyday_regions=['SIC'])
        systems = dict(SYSTEMS)
        systems['rom_epirus'] = B.RULER_SHEETS['rom_epirus']
        records = {F: B.Record() for F in B.MEN}
        heir_run(fac='rom_epirus', new_key='names_name_999999003', systems=systems, records=records)
        prof2 = B.everyday_profile('rom_epirus')
        check(prof2 is not None and 'SIC' not in prof2['regions'] and prof2['languages'] == [('Greek', 'own')], prof2)
    return 'Macedon + ITA; the pack heir without Pyrrhus\'s SIC'


@case('culture profile widening')
def _():
    return profile_meta_check()


def sheet_age_check():
    check(
        B.sheet_age('You are Alketas son of Neoptolemos, an Epirote noble of about 41, a hipparch.') == 41, 'of about'
    )
    check(B.sheet_age('You were born in Rome about 52 years ago, so you are about 52.') == 52, 'old form')
    return '41, 52'


@case('age from sheet')
def _():
    return sheet_age_check()


def quiet_check():
    r = B.Record()
    r.note_choice(
        3, 'No new war and no peace this year. March your army on Syracuse (Syracuse) (about 2 turns\' march).'
    )
    r.note_choice(
        4, 'No new war and no peace this year. Press on against Syracuse (Syracuse): keep it as your war aim.'
    )
    check(r.quiet_years(5) == 0, r.quiet_years(5))
    r2 = B.Record()
    r2.note_choice(
        3, 'No new war and no peace this year. Keep your armies on defense at home this year (no offensive target).'
    )
    r2.note_choice(
        4, 'No new war and no peace this year. Keep your armies on defense at home this year (no offensive target).'
    )
    check(r2.quiet_years(5) == 2, r2.quiet_years(5))
    return 'marching years 0, defense years 2'


@case('march year is not quiet')
def _():
    return quiet_check()


def leader_first_check():
    d = B.Diplo()
    recs = {F: B.Record() for F in B.MEN}
    st = S(
        5,
        'rom_carthage',
        extra=' | leader=names_name_2147320148',
        events='leader_changed:rom_carthage:names_name_2147320148',
    )
    out = B.world_changes([st], dict(SYSTEMS), recs, d, 5)
    check([e for e in out if e['event'] == 'leader_changed'], out)
    check(any('has died' in n['text'] for n in d.world_news), d.world_news)
    return 'told'


@case('death with first leader field')
def _():
    return leader_first_check()


def region_fb_check():
    k = next(r for r in B.WORLD['names'] if B.WORLD['names'][r])
    keep = B.REGION_NAMES.pop(k, None)
    try:
        check(B.region_name(k) == B.WORLD['names'][k], (k, B.region_name(k)))
    finally:
        if keep is not None:
            B.REGION_NAMES[k] = keep
    return k


@case('region_name use')
def _():
    return region_fb_check()


@case('load_rulers_json edge cases')
def _():
    with saved():
        j = {
            'order': ['rom_rome', 'rom_carthage'],
            'MEN': {
                'rom_rome': {'man': 'ruler-rome', 'label': 'Rome', 'sheet': SYSTEMS['rom_rome']},
                'rom_carthage': {'man': 'zz-no-sheet', 'label': 'Carthage', 'war_candidates': []},
            },
            'traits': {'rom_carthage': {a: {'score': 5, 'reason': 'x'} for a in B.AXES}},
        }
        B.load_rulers_json([write_json(j)])
        check(B.MEN['rom_carthage']['war_candidates'] == (), B.MEN['rom_carthage']['war_candidates'])
        B.load_systems({})
        check('rom_carthage' in B.PLACEHOLDER_USED and 'rom_rome' not in B.PLACEHOLDER_USED, B.PLACEHOLDER_USED)
        keep = os.environ.pop('PROMPTS_JSON', None), os.environ.pop('RULERS_JSON', None)
        root = B.ROOT
        try:
            B.ROOT = tempfile.mkdtemp(prefix='root_', dir=TMP)
            got, path = B.find_prompts(tempfile.mkdtemp(prefix='out_', dir=TMP))
            check(got == {} and path is None, (len(got), path))
            B.RULER_SHEETS.pop('rom_carthage', None)
            try:
                B.find_prompts(None)
                raise AssertionError('find_prompts should stop: a ruler has no sheet')
            except SystemExit as e:
                check('no prompts.json' in str(e), str(e))
        finally:
            B.ROOT = root
            for k, v in zip(('PROMPTS_JSON', 'RULERS_JSON'), keep):
                if v is not None:
                    os.environ[k] = v
    return '[] kept, stub flagged, no outI needed'


@case('fake brain keeps course')
def _():
    chat = B.fake_chat_for({})('rom_carthage', 3)
    u = (
        'Two choices this year.\n1. War and peace (choose one):\n- Declare war on Syracuse.\n- No new war and no peace this year.\n'
        '2. Your army (choose one):\n- Keep your armies on defense at home this year (no offensive target).\n'
    )
    a = json.loads(chat('s', u, 1)['answer'])
    check(a['war_and_peace'] == 'No new war and no peace this year.', a)
    return a['war_and_peace']


@case('once_fake reads names and seat')
def _():
    gd = tempfile.mkdtemp(prefix='fake_', dir=TMP)
    od = tempfile.mkdtemp(prefix='fakeo_', dir=TMP)
    open(os.path.join(gd, 'seat.txt'), 'w').write('rom_parthia\n')
    log = os.path.join(gd, 'from_game.log')
    open(log, 'w').write(
        "10:00:00 | STATE turn=1 | faction=rom_carthage | at_war=rom_turdetani | events= | targets= | march=none | check=ok | load=1 | seq=1\n"
    )
    keep = dict(B.AUTOPLAY), {F: m.get('bystander') for F, m in B.MEN.items()}
    try:
        B.REGION_NAMES.clear()
        B.once_fake(PROMPTS, log, os.path.join(gd, 'orders_t1.txt'), od, '')
        check(
            B.AUTOPLAY['player'] == 'rom_parthia'
            and len(B.REGION_NAMES) > 100
            and os.path.exists(os.path.join(gd, 'orders_t1.txt')),
            (B.AUTOPLAY, len(B.REGION_NAMES)),
        )
    finally:
        B.AUTOPLAY.clear()
        B.AUTOPLAY.update(keep[0])
        for F, v in keep[1].items():
            B.MEN[F]['bystander'] = v
        B.load_region_names()
    return f'{len(B.REGION_NAMES)} region names, seat rom_parthia'


@case('heir named in news')
def _():
    keep = dict(B.LEADER_TXT)
    try:
        B.LEADER_TXT.pop('names_name_2147320148', None)
        out, systems, records, diplo = heir_run()
        h = [e for e in out if e['event'] == 'heir'][0]
        check(any(f"{h['new_label']} now leads them" in n['text'] for n in diplo.world_news), diplo.world_news)
    finally:
        B.LEADER_TXT.clear()
        B.LEADER_TXT.update(keep)
    return h['new_label']


def pack_types_check():
    d = os.path.join(TMP, 'pack_types')
    os.makedirs(d, exist_ok=True)
    good = {
        'id': 't-good',
        'name': 'Good son of Test',
        'age': 40,
        'class': 'noble',
        'home': 'Ambracia',
        'temperament': {k: 5 for k in B.PACK_AXES.values()},
        'values': {'glory': 7},
        'beliefs': ['A belief.'],
        'memories': [{'year_bc': '280', 'text': 'A memory.'}],
        'goals': ['A goal.'],
        'fears': ['A fear.'],
        'languages': ['Greek (your own)'],
    }
    men = [
        good,
        dict(good, id='t-bool', temperament=dict(good['temperament'], loyalty=True)),
        dict(good, id='t-goals', goals='Win land of your own'),
        dict(good, id='t-values', values=['glory']),
    ]
    json.dump(
        {'culture': 'testcul', 'culture_name': 'Testic', 'men': men}, open(os.path.join(d, 'pack_testcul.json'), 'w')
    )
    rows = B.culture_pack_rows([d])
    check(sorted(r['id'] for r in rows) == ['t-good'], sorted(r['id'] for r in rows))
    sh, _ = B.pack_sheet(rows[0], None)
    check('- 8 years ago: A memory.' in sh and '- Goal: A goal.' in sh, sh[-400:])
    bad = dict(rows[0], goals='Win land')
    try:
        B.pack_sheet(bad, None)
        raise AssertionError('pack_sheet built a sheet from a goals text')
    except ValueError:
        pass


@case('bad culture pack fields')
def _():
    pack_types_check()


KART, SYRA = 'rom_baetica_baeturia', 'rom_magna_graecia_sirako'
TWO_WARS = dict(at_war='rom_turdetani,rom_syracuse', targets=f'{SYRA}:rom_syracuse:12,{KART}:rom_turdetani:15')


def _split(st, diplo=None):
    return B.enumerate_split(st, B.Record(), diplo or B.Diplo(), B.centred(B.traits_of(SYSTEMS['rom_carthage'])))


def sea_reach_check():
    with patched(route_hexes=lambda a, b: 45, route_has_sea=lambda a, b: True, is_sea_tile=lambda x, y: False):
        st = S(3, 'rom_carthage', armies='12:9@95,300', targets=f'{KART}:rom_turdetani:15', at_war='rom_turdetani')
        dl, al, ill = _split(st)
        m = next(o for o in al if o['kind'] == 'MARCH')
        check(m['reach'] == 'sea' and "(across the sea, about 6 turns' march)" in m['text'], (m['reach'], m['text']))
        check(cf.told_turns(m['text']) == 6, ('check_run.told_turns', cf.told_turns(m['text']), m['text']))
        B.score_options(st, B.Record(), B.Diplo(), B.centred(B.traits_of(SYSTEMS['rom_carthage'])), [m])
        fired = ' '.join(t for _, t in m.get('fired', []))
        check(
            "years' march away" in fired
            and 'lies across the sea; your army must cross it by ship.' in fired
            and 'no ships ready' not in fired,
            m.get('fired'),
        )
    return m['text']


@case('sea route wording')
def _():
    return sea_reach_check()


def fleet_commit_check():
    with patched(
        route_hexes=lambda a, b: 10, route_has_sea=lambda a, b: False, is_sea_tile=lambda x, y: (x, y) == (330, 300)
    ):
        d = B.Diplo()
        d.misc['standing'] = {
            'rom_carthage': {'verb': 'march', 'region': SYRA, 'turn': 3, 'owner': 'rom_syracuse', 'army': 12}
        }
        st = S(4, 'rom_carthage', armies='12:9@330,300;14:9@95,300', march=SYRA, **TWO_WARS)
        dl, al, ill = _split(st, d)
        new = [o['text'] for o in al if o['kind'] in ('MARCH', 'TAKE') and not o.get('cont')]
        press = [o['text'] for o in al if o.get('cont')]
        check(not new, ('a new march or take while his army is at sea', new))
        check(
            len(press) == 1
            and press[0].startswith(f'Press on against {B.region_name(SYRA)}')
            and 'keep it as your war aim' in press[0],
            press,
        )
        check(
            any(
                t == 'March on or take another city.' and w.startswith('your army is at sea, crossing to')
                for t, w in ill
            ),
            ill,
        )
        check(not any(o['kind'] == 'MARCH' and o.get('needs_war') for o in al), 'a war-march while at sea')
    return press[0]


@case('march at sea offers press on')
def _():
    return fleet_commit_check()


def failed_tile_check():
    with patched(route_hexes=lambda a, b: 10, route_has_sea=lambda a, b: False, is_sea_tile=lambda x, y: False):
        d = B.Diplo()
        stand = {'verb': 'march', 'region': KART, 'army': 12, 'tile': [95, 300]}
        B.note_failed_tiles(
            'rom_carthage', S(4, 'rom_carthage', events=f'order_no_move:{KART}:army_weak', **CARTH_VS_TURD), d, stand
        )
        check(B.failed_tiles(d, 'rom_carthage', KART) == [], 'army_weak is not the tile\'s doing')
        B.note_failed_tiles(
            'rom_carthage', S(4, 'rom_carthage', events=f'order_no_move:{KART}:', **CARTH_VS_TURD), d, stand
        )
        check(B.failed_tiles(d, 'rom_carthage', KART) == [(95, 300)], B.failed_tiles(d, 'rom_carthage', KART))
        st = S(
            5,
            'rom_carthage',
            armies='12:9@95,300;14:5@100,300',
            targets=f'{KART}:rom_turdetani:15',
            at_war='rom_turdetani',
        )
        info, why = B.reach_for('rom_carthage', st, d, KART)
        check(info and info['cqi'] == 14, ('the army on the failed tile is picked again', info, why))
        check(
            B.reach_for('rom_carthage', st, B.Diplo(), KART)[0]['cqi'] == 12, 'with no failed tile the bigger army goes'
        )
        ch = Chat(
            lambda u, a: {
                'war_and_peace': next(t for t in lists(u)[0] if t.startswith('No new war')),
                'army': next(t for t in lists(u)[1] if t.startswith(f'March your army on {B.region_name(KART)} ')),
                'why': 'He judges it wise.',
                'message': '',
            }
        )
        out, d2 = go(
            ch, S(5, 'rom_carthage', armies='12:9@95,300', targets=f'{KART}:rom_turdetani:15', at_war='rom_turdetani')
        )
        check(d2.misc['standing']['rom_carthage'].get('tile') == [95, 300], d2.misc['standing']['rom_carthage'])
    return 'army 14 sent from 100,300'


@case('order_no_move keeps tile')
def _():
    return failed_tile_check()


def sea_army_first_check():
    with patched(
        route_hexes=lambda a, b: 10, route_has_sea=lambda a, b: False, is_sea_tile=lambda x, y: (x, y) == (330, 300)
    ):
        st = S(
            4,
            'rom_carthage',
            armies='12:9@95,300;14:3@330,300',
            targets=f'{KART}:rom_turdetani:15',
            at_war='rom_turdetani',
        )
        p = B.pick_army(st, KART)
        check(p and p['cqi'] == 14, ('the army at sea goes first', p))
    return 'army 14 (3 units, at sea) before army 12 (9 units, on land)'


@case('sea army picked first')
def _():
    return sea_army_first_check()


def crossing_news_check():
    gave = S(5, 'rom_carthage', events=f'crossing_failed:{KART}:', **CARTH_VS_TURD)
    gone = S(5, 'rom_carthage', events=f'crossing_failed:{KART}:army_gone', **CARTH_VS_TURD)
    n1, n2 = B.news_lines(gave), B.news_lines(gone)
    check(
        f"Your army's crossing to {B.region_name(KART)} was given up before it landed; your generals now move that army as they judge best."
        in n1,
        n1,
    )
    check(
        f"Your army that was crossing to {B.region_name(KART)} is gone; it never landed." in n2
        and not any('given up' in x for x in n2),
        n2,
    )
    return n1[-1][:60]


@case('crossing_failed wording')
def _():
    return crossing_news_check()


sys.stdout = _REAL_OUT
for name, ok, why, secs in RESULTS:
    if not ok:
        print(f'FAIL  {name}  <- {why}')
n_ok = sum(1 for r in RESULTS if r[1])
print(f'bridge tests: {n_ok}/{len(RESULTS)} passed')
sys.exit(0 if n_ok == len(RESULTS) else 1)
