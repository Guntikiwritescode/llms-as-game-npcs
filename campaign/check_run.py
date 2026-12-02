#!/usr/bin/env python3
"""Checks one campaign run folder against twelve rules (turns reached, forced choices, order outcomes, peace and war menus, heirs).

Usage: python3 check_run.py RUN_FOLDER [--planned N] [--rulers FILE] [--prompts FILE] [--names FILE]
"""
import argparse
import collections
import glob
import json
import math
import os
import re
import sys

sys.dont_write_bytecode = True

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

RULERS_DEFAULT = ['rom_rome', 'rom_carthage', 'rom_macedon']
AXES = ['risk appetite', 'patience', 'temper', 'stubbornness', 'loyalty', 'friendliness']
MAX_HEXES = 60           # the travel cap in route hexes
ATTACK_REACH = 20        # within this many hexes the game's attack() goes in one turn
HEXES_PER_TURN = 6       # same as STEP in sea/pathd.py
CAP_TURNS = 8
CAP_GRACE = 1            # a landing or battle is seen in the turn after the last move: one turn of grace
STALE_YEARS = 5          # peace_offers: years at war with no battle
LOSS_STREAK = 2          # peace_offers: battles lost in a row
NUMBER_WORDS = {'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10}
REBUILD_PHRASE = 'must rebuild or wait'
REPORT_KINDS = {'order_no_move', 'aim_stalled', 'order_refused', 'order_cancelled', 'army_gone', 'order_gone', 'crossing_failed',
                'sea_failed', 'landing_failed', 'order_failed'}


def turns_of(hexes):
    return 1 + math.ceil(max(0, hexes - ATTACK_REACH) / HEXES_PER_TURN)


def read_lines(p):
    if not os.path.exists(p):
        return []
    with open(p, errors='replace') as f:
        return f.read().splitlines()


def read_text(p):
    if not os.path.exists(p):
        return None
    with open(p, errors='replace') as f:
        return f.read()


def read_jsonl(p):
    out = []
    for l in read_lines(p):
        l = l.strip()
        if not l:
            continue
        try:
            e = json.loads(l)
        except ValueError:
            continue
        if isinstance(e, dict):
            out.append(e)
    return out


def kv(s):
    return {k: v.rstrip(':;,') for k, v in re.findall(r'(\w+)=(\S+)', s)}


def tile(s):
    m = re.match(r'^\(?(-?\d+),(-?\d+)\)?$', s or '')
    return (int(m.group(1)), int(m.group(2))) if m else None


def cheb(a, b):
    if a is None or b is None:
        return None
    return max(abs(a[0] - b[0]), abs(a[1] - b[1]))


def pct(a, b):
    return f'{100.0 * a / b:.1f}%' if b else 'n/a'


def trait(system, name, default=None):
    a = re.findall(r'\b' + re.escape(name) + r' (\d+) \(', system)
    b = re.findall(r'(?m)^- ' + re.escape(name) + r': (\d+)\s*$', system)
    if not a and not b and default is not None:
        return default
    if len(a) + len(b) != 1:
        raise ValueError(f'trait {name!r} found {len(a) + len(b)} times')
    return int((a + b)[0])


def band(v):
    return 'low' if v <= 3 else 'high' if v >= 7 else 'mid'


def traits_of(system):
    base = ('risk appetite', 'patience', 'temper', 'stubbornness')
    return {a: trait(system, a, None if a in base else 5) for a in AXES}


def load_json(p):
    try:
        with open(p, encoding='utf-8') as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def sheet_for(fac, start, rulers_path, prompts_path):
    """(traits dict, source note) for a ruler's sheet, from rulers.json or else prompts.json."""
    rj = load_json(rulers_path) if rulers_path else None
    men = (start or {}).get('men', {}) or {}
    man = (men.get(fac) or {}).get('man')
    sheet, src = None, None
    if isinstance(rj, dict) and isinstance(rj.get('MEN'), dict):
        e = rj['MEN'].get(fac)
        if isinstance(e, dict):
            man = e.get('man') or man
            if man:
                pj = load_json(os.path.join(os.path.dirname(rulers_path), 'prompts.json')) or {}
                sheet = pj.get(man)
            tr = (rj.get('traits') or {}).get(fac)
            if not sheet and isinstance(tr, dict):
                def sc(v):
                    return int(v.get('score', 5)) if isinstance(v, dict) else int(v)
                sheet = ''.join(f'- {a}: {sc(tr.get(a, 5))}\n' for a in AXES)
            if sheet:
                src = 'rulers.json'
    if not sheet and man and prompts_path:
        pj = load_json(prompts_path) or {}
        if pj.get(man):
            sheet, src = pj[man], 'prompts.json'
    if not sheet:
        return None, f'no sheet found for {fac}'
    try:
        return traits_of(sheet), src
    except ValueError as e:
        return None, str(e)


class Run:
    def __init__(self, folder, planned=None, rulers_path=None, prompts_path=None, names_path=None):
        self.folder = folder
        self.name = os.path.basename(os.path.normpath(folder))
        def p(n):
            return os.path.join(folder, n)
        self.gl = read_lines(p('from_game.log'))
        self.atk = read_lines(p('atk.log'))
        self.dip = read_lines(p('diplo.log'))
        self.bl = read_jsonl(p('bridge_log.jsonl'))
        self.header = read_text(p('run_header.txt')) or ''
        self.stdout = read_lines(p('bridge_stdout.log'))
        self.freeze_watch = read_lines(p('freeze_watch.log'))
        self.pathd = read_lines(p('pathd.log'))
        self.path_ans = {}   # request id -> (kind, hexes, legs)
        for l in self.pathd:
            m = re.search(r'REQ (\S+) .*-> ANS \S+ -?\d+ -?\d+ (\w+) hexes=(\d+)(?: legs=(\S+))?', l)
            if m:
                self.path_ans[m.group(1)] = (m.group(2), int(m.group(3)), m.group(4) or '')
        self.diplo_state = load_json(p('diplo_state.json')) or {}
        self.start = next((e for e in self.bl if e.get('event') == 'start'), {}) or {}
        self.rulers = list(self.start.get('rulers') or []) or None
        self.names = {}
        self.rulers_path = rulers_path
        self.prompts_path = prompts_path
        self._load_names(names_path)
        self._planned_arg = planned
        self._parse_states()
        self._parse_decisions()
        self._parse_orders()
        self._parse_atk()
        self._parse_treaties()
        if not self.rulers:
            self.rulers = [r for r in RULERS_DEFAULT if any(k[1] == r for k in self.states)] or sorted({d['faction'] for d in self.decs})

    def _load_names(self, names_path):
        cands = []
        if names_path:
            cands.append(names_path)
        src = str(self.start.get('names_source') or '')
        if src.startswith('file:'):
            cands.append(src[5:])
        cands.append(os.path.join(ROOT, 'game', 'data', 'names.json'))
        for c in cands:
            d = load_json(c) if c and os.path.exists(c) else None
            if isinstance(d, dict) and isinstance(d.get('names'), dict):
                self.names = d['names']
                break
        self.rev_names = {}
        for k, v in self.names.items():
            self.rev_names.setdefault(v, k)

    def name_of(self, key):
        if not key:
            return None
        if key in self.names:
            return self.names[key]
        k = re.sub(r'^rom_', '', key)
        return ' '.join(w.capitalize() for w in k.split('_') if w) or key

    def key_of(self, name):
        if name in self.rev_names:
            return self.rev_names[name]
        for k in set(self.names) | {'rom_' + re.sub(r'\W+', '_', name.lower())}:
            if self.name_of(k) == name:
                return k
        return None

    def _parse_states(self):
        self.states = {}      # (turn, faction) -> dict (the last one if a turn was played twice)
        self.state_turns = []
        for line in self.gl:
            if '| STATE turn=' not in line:
                continue
            parts = [x.strip() for x in line.split(' | ')]
            d = {}
            for x in parts[1:]:
                if '=' in x:
                    a, b = x.split('=', 1)
                    d[a.strip()] = b.strip()
            m = re.search(r'STATE turn=(\d+)', line)
            if not m or 'faction' not in d:
                continue
            t = int(m.group(1))
            ev = []
            for item in (d.get('events') or '').split(';'):
                if item.strip():
                    a = (item.strip().split(':', 2) + ['', ''])[:3]
                    ev.append((a[0], a[1], a[2]))
            aw = {x for x in (d.get('at_war') or '').split(',') if x}
            army = d.get('army', '')
            self.states[(t, d['faction'])] = {'turn': t, 'faction': d['faction'], 'at_war': aw, 'events': ev, 'army': army,
                                              'armies': d.get('armies')}
            self.state_turns.append(t)
        self.last_turn = max(self.state_turns) if self.state_turns else 0

    def _parse_decisions(self):
        self.decs_all = []
        for e in self.bl:
            if e.get('event') == 'decision':
                self.decs_all.append(e)
        self.decs = [d for d in self.decs_all if not d.get('skipped')]
        self.dec = {}
        for d in self.decs:
            self.dec[(d['turn'], d['faction'])] = d
        self.heirs = [e for e in self.bl if e.get('event') == 'heir']
        self.leader_changes = [e for e in self.bl if e.get('event') == 'leader_changed']

    def _parse_orders(self):
        self.orders = []
        files = sorted(glob.glob(os.path.join(self.folder, 'orders_t*.txt')),
                       key=lambda x: int(re.search(r'orders_t(\d+)\.txt$', x).group(1)) if re.search(r'orders_t(\d+)\.txt$', x) else 0)
        for f in files:
            for line in read_lines(f):
                m = re.match(r'^t(\d+) (\S+) (\S+)(?: (\S+))?(.*)$', line.strip())
                if not m:
                    continue
                self.orders.append({'t': int(m.group(1)), 'fac': m.group(2), 'verb': m.group(3), 'arg': m.group(4),
                                    'kv': kv(m.group(5) or '')})

    def _parse_atk(self):
        jobs, cur, last = [], {}, {}
        self.pend = []           # (t, attacker, ordered)
        self.noeffs = []
        self.refreeze = []       # (idx, fac, cqi, kind) kind 'REFREEZE' or 'NO_REFREEZE'
        self.stuck = []
        self.progress = []
        self.hold_idx = []       # (idx, fac, t)

        def new_job(fac, t, n, idx):
            j = {'n': n, 't': t, 'fac': fac, 'idx': idx, 'head': None, 'steps': [], 'noeff': None, 'release': None,
                 'alt': [], 'req': None}
            jobs.append(j)
            cur[fac] = j
            last[fac] = j
            return j

        for idx, line in enumerate(self.atk):
            m = re.match(r'^ATK (\d+) (\S+) (\w+)\s?(.*)$', line)
            if not m:
                continue
            tag, rest = m.group(3), m.group(4)
            f = kv(rest)
            t = int(f['t']) if f.get('t', '').isdigit() else None
            fac = f.get('fac')
            if tag == 'HOLD' and fac and t is not None:
                new_job(fac, t, int(f['job']) if f.get('job', '').isdigit() else None, idx)
                self.hold_idx.append((idx, fac, t))
            elif tag == 'PATH_REQ' and fac:
                j = cur.get(fac)
                if j is not None and j['t'] == t:
                    j['req'] = f.get('req')
            elif tag in ('ATTACK', 'FAR_ATTACK', 'ATTACK_BY_SEA') and fac and t is not None:
                if 'held=yes' not in rest:
                    continue
                j = cur.get(fac)
                if j is None or j['t'] != t or j['head'] is not None:
                    j = new_job(fac, t, None, idx)
                mm = re.search(r'aim=(\S+?)(?:@(-?\d+,-?\d+))? cqi=(\d+)@(-?\d+,-?\d+) units=(\d+)', rest)
                tg = re.search(r'-> (\w+) cqi=(\d+)@(-?\d+,-?\d+)', rest)
                j['head'] = {'mode': tag, 'aim': mm.group(1) if mm else f.get('aim'), 'aim_tile': tile(mm.group(2)) if mm else None,
                             'cqi': mm.group(3) if mm else None, 'start': tile(mm.group(4)) if mm else None,
                             'target_tile': tile(tg.group(3)) if tg else None, 'd': int(f['d']) if f.get('d', '').isdigit() else None,
                             'can_reach': f.get('can_reach'), 'step': ' step=' in rest, 'kind': f.get('kind'), 'step_tile': tile(f.get('step')),
                             'route_hexes': int(f['route_hexes']) if f.get('route_hexes', '').isdigit() else None, 'idx': idx}
            elif tag == 'ALT_ATTACK' and fac:
                j = cur.get(fac)
                mm = re.search(r'cqi=(\d+)@(-?\d+,-?\d+)', rest)
                if j is not None and mm:
                    j['alt'].append((mm.group(1), tile(mm.group(2))))
            elif tag == 'STEP' and fac:
                j = cur.get(fac)
                if j is None or j['t'] != t:
                    j = new_job(fac, t, None, idx)
                j['steps'].append({'kind': f.get('kind'), 'route_hexes': int(f['route_hexes']) if f.get('route_hexes', '').isdigit() else None})
            elif tag == 'NO_EFFECT' and fac:
                mm = re.search(r'cqi=(\d+) at (\S+) aim=(\S+?):(.*)$', rest)
                ne = {'idx': idx, 't': t, 'fac': fac, 'cqi': f.get('cqi'), 'at': tile(mm.group(2)) if mm else None,
                      'aim': mm.group(3) if mm else f.get('aim'), 'reason': 'army_gone' if 'army_gone' in rest else (mm.group(4).strip()[:80] if mm else rest[:80])}
                self.noeffs.append(ne)
                j = cur.get(fac) or last.get(fac)
                if j is not None and j['t'] == t:
                    j['noeff'] = ne
            elif tag in ('REFREEZE', 'NO_REFREEZE') and fac:
                self.refreeze.append((idx, fac, f.get('cqi'), tag))
            elif tag == 'RELEASE' and fac:
                mm = re.search(r'RELEASE t=(\d+) fac=(\w+) job=(\d+) why=(.*?) cqi=(\d+) now (\S+)', line)
                n = int(f['job']) if f.get('job', '').isdigit() else None
                j = next((x for x in reversed(jobs) if x['n'] == n and x['fac'] == fac), None) if n is not None else None
                j = j or cur.get(fac)
                if j is not None and mm:
                    j['release'] = {'why': mm.group(4), 'cqi': mm.group(5), 'now': tile(mm.group(6)), 'now_raw': mm.group(6)}
                cur.pop(fac, None)
            elif tag == 'PENDING':
                self.pend.append((t, f.get('attacker'), (f.get('ordered') or '').lower() == 'yes', f.get('defender')))
            elif tag == 'STUCK' and fac:
                self.stuck.append({'t': t, 'fac': fac, 'aim': f.get('aim')})
            elif tag == 'PROGRESS' and fac:
                mm = re.search(r'dist was (\d+) now (\d+)', rest)
                self.progress.append({'t': t, 'fac': fac, 'aim': f.get('aim'), 'cqi': f.get('cqi'),
                                      'was': int(mm.group(1)) if mm else None, 'now': int(mm.group(2)) if mm else None})
        self.jobs = jobs
        self.pend_ordered = {(t, a) for t, a, o, d in self.pend if o}

    def _parse_treaties(self):
        self.treaties = {}       # (turn, faction) -> {other: [tokens]}
        for line in self.dip:
            m = re.match(r'^DIP \d+ \S+ TREATIES t=(\d+) (\S+) n=\d+\s*(.*)$', line)
            if not m:
                continue
            d = {}
            for item in m.group(3).split(','):
                if '=' in item:
                    k, v = item.split('=', 1)
                    d[k.strip()] = re.findall(r'current_treaty_\w+', v)
            self.treaties[(int(m.group(1)), m.group(2))] = d

    def has_treaty(self, turn, fac, other):
        d = self.treaties.get((turn, fac))
        if d is None:
            return None
        toks = [x for x in d.get(other, []) if x != 'current_treaty_at_war']
        return bool(toks)

    def news_after(self, fac, t, span=2):
        """(turn, kind, key, detail) from the STATE lines of one ruler in turns t+1 .. t+span."""
        out = []
        for tt in range(t + 1, t + span + 1):
            s = self.states.get((tt, fac))
            if s:
                out.extend((tt,) + e for e in s['events'])
        return out

    def told_no_effect(self, ne):
        """True if a STATE line of the next 2 turns tells the ruler the order had no effect."""
        if ne['t'] is None:
            return False
        for tt, kind, key, detail in self.news_after(ne['fac'], ne['t'], 2):
            gone = 'army_gone' in (kind + key + detail)
            if gone or (kind in REPORT_KINDS and (not ne['aim'] or key == ne['aim'])):
                return True
        return False


def job_kind(j):
    h = j['head']
    if not h:
        return None
    if h['mode'] == 'ATTACK_BY_SEA':
        return 'sea'
    if h['step'] and h['kind']:
        return h['kind']
    if j['steps']:
        return j['steps'][0]['kind'] or 'land'
    return 'land'


def route_legs(run, j):
    a = run.path_ans.get(j['req']) if j.get('req') else None
    return a[2] if a else ''


def is_seaish(run, j):
    """True if the order's route crosses the sea."""
    return job_kind(j) in ('sea', 'embark', 'land_ashore') or bool(re.search(r'sea\d+', route_legs(run, j)))


def job_outcome(run, j):
    """battle, closer, moved_not_closer, noeff, gone, open."""
    h = j['head']
    if (j['t'], j['fac']) in run.pend_ordered or (j['release'] and j['release']['why'].startswith('battle')):
        return 'battle'
    if j['noeff'] is not None:
        return 'noeff'
    r = j['release']
    if r is None:
        return 'open'
    if r['now'] is None:
        return 'gone' if r['now_raw'] in ('gone', 'nil') else 'open'
    start = j['alt'][-1][1] if j['alt'] else (h['start'] if h else None)
    # a stepped order is judged against the step tile, else against the target
    target = (h['step_tile'] if (h and h['step_tile']) else
              h['aim_tile'] if (h and h['mode'] == 'FAR_ATTACK' and h['aim_tile']) else
              (h['target_tile'] if h else None) or (h['aim_tile'] if h else None))
    if r['now'] == start:
        return 'noeff'
    # the PROGRESS line of the next turn first (distance to the aim, was / now)
    for p in run.progress:
        if p['fac'] == j['fac'] and p['aim'] == (h['aim'] if h else None) and p['t'] == j['t'] + 1 and p['was'] is not None and p['cqi'] in (None, h['cqi'] if h else None, r['cqi']):
            return 'closer' if p['now'] < p['was'] else 'moved_not_closer'
    d0, d1 = cheb(start, target), cheb(r['now'], target)
    if d0 is not None and d1 is not None and d1 < d0:
        return 'closer'
    return 'moved_not_closer'


def route_hexes_of(run, j):
    """(hexes, how) for the army's route to the target at order time."""
    h = j['head']
    if h and h['route_hexes']:
        return h['route_hexes'], 'route'
    for s in j['steps']:
        if s['route_hexes']:
            return s['route_hexes'], 'route'
    if j['req'] and j['req'] in run.path_ans:
        return run.path_ans[j['req']][1], 'route'
    if h and h['d'] is not None:
        return h['d'], 'straight'
    return None, None


def result(rid, status, line):
    return {'rule': rid, 'status': status, 'line': line}


def planned_turns(run):
    if run._planned_arg:
        return run._planned_arg
    m = re.search(r'\d+', read_text(os.path.join(run.folder, 'autoplay_on.txt')) or '')
    if m:
        return int(m.group(0))
    for l in run.gl:
        mm = re.search(r'AUTOPLAY stopped: turn (\d+) is past the last turn (\d+)', l)
        if mm:
            return int(mm.group(2))
    return None


def check_turns(run):
    planned = planned_turns(run)
    # a line after the clean finish of the campaign ("AUTOPLAY stopped: turn N is past the last turn M") is not an abort
    fin = next((i for i, l in enumerate(run.gl) if re.search(r'AUTOPLAY stopped: turn \d+ is past the last turn \d+', l)), None)
    fin_time = run.gl[fin].split(' | ')[0].strip() if fin is not None else None
    def live(i):
        return fin is None or i < fin
    crashes = [l for i, l in enumerate(run.gl) if re.search(r'crash', l, re.I) and live(i)]
    gone = re.search(r'game=\d+:already_gone', run.header)
    stops = [l for i, l in enumerate(run.gl) if re.search(r'\| STOP\b', l) and live(i)] + [l for l in run.stdout if re.match(r'^STOP\b', l)]
    quits = [l for i, l in enumerate(run.gl) if 'QuitForScript' in l and live(i)]
    freezes = [l for i, l in enumerate(run.gl) if re.search(r'\| FREEZE\b', l) and 'war and peace off' not in l and live(i)]
    for l in run.freeze_watch:
        m = re.match(r'^FREEZE (\d\d:\d\d:\d\d)', l)
        if m and (fin_time is None or m.group(1) < fin_time):
            freezes.append(l)
    n_crash = len(crashes) + (1 if gone else 0)
    if not planned:
        return result('turns', 'FAIL', f'planned length not recorded (no autoplay_on.txt, no --planned); last STATE turn {run.last_turn}')
    full = run.last_turn >= planned + 1
    ok = full and n_crash == 0 and not stops and not freezes and not quits
    line = (f'planned {planned} turns (STATE turn={planned + 1} needed), reached STATE turn {run.last_turn} '
            f'({max(run.last_turn - 1, 0)} full turns); game crashes {n_crash}; STOP {len(stops)}, FREEZE {len(freezes)}, QuitForScript {len(quits)}')
    return result('turns', 'pass' if ok else 'FAIL', line)


def check_unforced(run):
    forced = [d for d in run.decs_all if d.get('source') == 'forced' or d.get('decided_by') == 'forced']
    return result('unforced', 'FAIL' if forced else 'pass', f"forced choices {len(forced)}")


def check_replies(run):
    decs = run.decs
    n = len(decs)
    by = collections.Counter(d.get('source') or '?' for d in decs)
    model = by.get('model', 0)
    code_why = collections.Counter(str(d.get('code_reason') or 'none') for d in decs if (d.get('source') or '') in ('code', 'fallback'))
    if not n:
        return result('replies', 'FAIL', 'no decisions in bridge_log.jsonl')
    ok = model / n >= 0.9
    line = (f"model made {model} of {n} choices ({pct(model, n)}, min 90%); code {by.get('code', 0)}, forced {by.get('forced', 0)}, "
            f"fallback {by.get('fallback', 0)}; code reasons: " + ', '.join(f'{k} x{v}' for k, v in code_why.most_common(4)))
    return result('replies', 'pass' if ok else 'FAIL', line)


def check_land_orders(run):
    heads = [j for j in run.jobs if j['head']]
    land = [j for j in heads if not is_seaish(run, j)]
    sea = [j for j in heads if is_seaish(run, j)]
    oc = collections.Counter(job_outcome(run, j) for j in land)
    carried = oc['battle'] + oc['closer']
    judged = len(land) - oc['open']
    noeffs = run.noeffs
    told = [ne for ne in noeffs if run.told_no_effect(ne)]
    if not judged and not noeffs:
        return result('land_orders', 'skip', f'no held land orders ({len(sea)} sea orders, counted in sea_crossings)')
    ok = (carried / judged >= 0.8 if judged else True) and len(told) == len(noeffs)
    line = (f"{carried} of {judged} held land orders carried out ({pct(carried, judged)}, min 80%): {oc['battle']} reached a battle, {oc['closer']} moved closer, "
            f"{oc['noeff']} no effect, {oc['moved_not_closer']} moved but not closer, {oc['gone']} army gone; no-effect orders told to the ruler "
            f"{len(told)} of {len(noeffs)}; {len(sea)} sea orders not counted here (in sea_crossings); if every sea order counted as not carried: "
            f"{pct(carried, judged + len(sea))}")
    return result('land_orders', 'pass' if ok else 'FAIL', line)


def episodes(run):
    """Sea crossings from atk.log: runs of one ruler's orders on one aim with sea steps."""
    by = collections.defaultdict(list)
    for j in run.jobs:
        if j['head'] and j['head']['aim']:
            by[(j['fac'], j['head']['aim'])].append(j)
    eps = []
    for (fac, aim), js in by.items():
        js.sort(key=lambda x: x['idx'])
        cur = None
        for j in js:
            sea = is_seaish(run, j)
            if cur is None:
                if not sea:
                    continue
                cur = {'fac': fac, 'aim': aim, 'jobs': [], 'start': j['t'], 'last': j['t']}
                eps.append(cur)
            elif j['t'] - cur['last'] > 2:
                cur = None
                if sea:
                    cur = {'fac': fac, 'aim': aim, 'jobs': [], 'start': j['t'], 'last': j['t']}
                    eps.append(cur)
                else:
                    continue
            cur['jobs'].append(j)
            cur['last'] = j['t']
            out = job_outcome(run, j)
            if out == 'noeff' or out == 'gone' or (job_kind(j) == 'land_ashore' and out in ('closer', 'moved_not_closer', 'battle')) or out == 'battle':
                cur['end'] = (j, out)
                cur = None
    return eps


def order_turns_for(run, fac, aim, t0):
    for o in run.orders:
        if o['fac'] == fac and o['verb'] in ('march', 'take') and o['arg'] == aim and o['t'] <= t0 and o['kv'].get('turns', '').isdigit():
            return int(o['kv']['turns'])
    return None


def check_sea_crossings(run):
    eps = episodes(run)
    rows = []
    for e in eps:
        fac, aim, s, l = e['fac'], e['aim'], e['start'], e['last']
        cap = order_turns_for(run, fac, aim, s) or CAP_TURNS
        allowed = min(cap, CAP_TURNS) + CAP_GRACE
        battle = any(a == fac and o and s <= t <= l + 1 for t, a, o, d in run.pend)
        end = e.get('end')
        elapsed = l - s + 1
        if battle or (end and end[1] == 'battle'):
            how = 'fought'
        elif end and job_kind(end[0]) == 'land_ashore' and end[1] in ('closer', 'moved_not_closer'):
            how = 'landed'
        elif end and end[1] in ('noeff', 'gone'):
            how = 'failed'
        else:
            how = 'open'
        told = False
        if how in ('failed', 'open'):
            for ne in run.noeffs:
                if ne['fac'] == fac and ne['aim'] == aim and ne['t'] is not None and s <= ne['t'] <= l + 1 and run.told_no_effect(ne):
                    told = True
            for st in run.stuck:
                if st['fac'] == fac and st['aim'] == aim:
                    for tt, kind, key, detail in run.news_after(fac, st['t'], 2):
                        if kind in REPORT_KINDS:
                            told = True
        in_cap = elapsed <= allowed
        if how in ('landed', 'fought'):
            verdict = 'landed or fought in the cap' if in_cap else 'landed or fought but late (over the cap)'
        elif how == 'failed':
            verdict = 'failed, ruler told' if told else 'failed, ruler not told'
        else:   # open: no landing, no battle, no failure line
            if run.last_turn and l >= run.last_turn - 1 and in_cap:
                verdict = 'open at the end of the run (inside the cap)'
            elif told:
                verdict = 'never landed, ruler told'
            else:
                verdict = 'never landed or fought, ruler not told' + ('' if in_cap else ' (past the cap)')
        rows.append({'ruler': fac, 'aim': aim, 'first_sea_turn': s, 'last_turn': l, 'turns': elapsed, 'cap_turns': allowed, 'verdict': verdict})
    n = len(rows)
    good = [r for r in rows if r['verdict'] == 'landed or fought in the cap']
    told_fail = [r for r in rows if r['verdict'] in ('failed, ruler told', 'never landed, ruler told')]
    openr = [r for r in rows if r['verdict'].startswith('open at the end')]
    bad = [r for r in rows if r not in good and r not in told_fail and r not in openr]
    chosen_txt = sum(1 for d in run.decs_all if 'across the sea' in ' '.join(str(d.get(k) or '') for k in ('chosen_text', 'chosen_diplo', 'chosen_army')))
    if not n:
        return result('sea_crossings', 'skip', f'no sea crossing in atk.log (a decision text said "across the sea" in {chosen_txt} choices; no army took a sea step)')
    ok = not bad and bool(good)
    line = (f"{n} crossing(s): {len(good)} landed or fought within the cap, {len(told_fail)} failed and told, {len(openr)} open at the end, {len(bad)} silent or late; "
            + '; '.join(f"{r['ruler']} to {r['aim']} t{r['first_sea_turn']}-t{r['last_turn']} ({r['turns']} turns, cap {r['cap_turns']}): {r['verdict']}" for r in rows[:4])
            + ('' if ok or good else '; no real landing or ordered battle across the sea in the run'))
    return result('sea_crossings', 'pass' if ok else 'FAIL', line)


def told_turns(text):
    m = re.search(r"about (\w+) (?:years?|turns?)(?:'s|')? ?(?:march)?", text or '')
    if not m:
        return None
    w = m.group(1).lower()
    return NUMBER_WORDS.get(w) or (int(w) if w.isdigit() else None)


REACH_JOB_TAGS = ('HOLD',)
REACH_REPORT_TAGS = ('ARMY_GONE', 'WEAK', 'NOARMY', 'AIM_OWN', 'NOTARGET')
REACH_DROP_TAGS = ('NOAIM', 'AIM_NOWAR')


def order_reach(run):
    """March and take lines of orders_t*.txt that never reach atk.log as a job or a report (a dropped order)."""
    planned = planned_turns(run)
    tags = collections.defaultdict(list)
    for line in run.atk:
        m = re.match(r'^ATK \d+ \S+ (\w+)\s?(.*)$', line)
        if not m:
            continue
        f = kv(m.group(2))
        if f.get('t', '').isdigit() and f.get('fac'):
            tags[(int(f['t']), f['fac'])].append(m.group(1))
    out = []
    for o in run.orders:
        if o['verb'] not in ('march', 'take') or not o['arg'] or o['t'] < 1 or (planned and o['t'] > planned):
            continue
        tg = tags.get((o['t'], o['fac']), [])
        jobs = [j for j in run.jobs if j['t'] == o['t'] and j['fac'] == o['fac'] and (j['head'] is None or j['head'].get('aim') == o['arg'])]
        if jobs and any(x in REACH_JOB_TAGS for x in tg):
            kind = 'job'
        elif any(x in REACH_REPORT_TAGS for x in tg):
            kind = 'reported'
        elif any(x in REACH_DROP_TAGS for x in tg):
            kind = 'dropped'
        else:
            kind = 'missing'
        excuse = None
        if kind in ('dropped', 'missing'):
            gl = run.gl
            start = next((i for i, l in enumerate(gl) if f"ORDER LINE t{o['t']} {o['fac']} {o['verb']} {o['arg']}" in l), 0)
            end = next((i for i in range(start, len(gl)) if f"ORDERS loaded t{o['t'] + 1} " in gl[i]), len(gl))
            owner = None
            for l in gl[start:end]:
                mm = re.search(r'ORDER_NEW ' + re.escape(o['fac']) + r' verb=\S+ region=' + re.escape(o['arg']) + r' owner=(\S+)', l)
                if mm:
                    owner = mm.group(1)
                    break
            for l in gl[start:end]:
                if f"MARCH ended {o['fac']}: {o['arg']} changed hands" in l:
                    excuse = 'the city changed hands'
                elif owner and f"STATE turn={o['t'] + 1} | faction={o['fac']} |" in l and f'peace_signed:{owner}' in l:
                    excuse = 'peace with ' + owner
            if owner and any(x['t'] == o['t'] and x['fac'] == o['fac'] and x['verb'] == 'make_peace' and x['arg'] == owner for x in run.orders):
                excuse = 'his own make_peace with ' + owner
        out.append({'t': o['t'], 'ruler': o['fac'], 'verb': o['verb'], 'target': o['arg'], 'reached_as': kind, 'atk_tags': sorted(set(tg)), 'excused': excuse})
    return out


def check_march_range(run):
    rows, seen = [], set()
    # one row per ruler, aim and army: a later army sent at the same aim without a new order is judged too
    for job in run.jobs:
        if not job['head']:
            continue
        key = (job['fac'], job['head']['aim'], job['head']['cqi'])
        if key in seen:
            continue
        o = next((x for x in sorted(run.orders, key=lambda x: -x['t']) if x['verb'] in ('march', 'take') and x['fac'] == job['fac']
                  and x['arg'] == job['head']['aim'] and x['t'] <= job['t']), None)
        if o is None:
            continue
        seen.add(key)
        hexes, how = route_hexes_of(run, job)
        actual = turns_of(hexes) if hexes else None
        told = int(o['kv']['turns']) if o['kv'].get('turns', '').isdigit() else None
        d = run.dec.get((o['t'], o['fac']))
        if told is None and d:
            told = told_turns(d.get('chosen_army') or '') or told_turns(d.get('chosen_diplo') or '') or told_turns(d.get('chosen_text') or '')
        ordered_army = o['kv'].get('army')
        rows.append({'route_hexes': hexes, 'route_known_from': how, 'actual_turns': actual, 'told_turns': told,
                     'army_mismatch': bool(ordered_army and ordered_army != job['head']['cqi'])})
    # over the cap: more than MAX_HEXES route hexes
    over_sure = [r for r in rows if r['route_hexes'] is not None and r['route_hexes'] > MAX_HEXES]
    comp = [r for r in rows if r['told_turns'] is not None and r['actual_turns'] is not None and r['route_known_from'] == 'route']
    diff = [r for r in comp if abs(r['told_turns'] - r['actual_turns']) > 1]
    untold = [r for r in rows if r['told_turns'] is None]
    mism = [r for r in rows if r['army_mismatch']]
    reach = order_reach(run)
    drops = [r for r in reach if r['reached_as'] in ('dropped', 'missing') and not r['excused']]
    reach_counts = collections.Counter(r['reached_as'] for r in reach)
    rebuild = sum(1 for d in run.decs for x in d.get('illegal', []) if REBUILD_PHRASE in str(x[1]))
    if not rows and not reach:
        return result('march_range', 'skip', 'no march or take order matched an army job in atk.log')
    ok = not over_sure and not diff and not mism and not drops
    line = (f"{len(rows)} orders with an army job: {len(over_sure)} sent an army more than {MAX_HEXES} route hexes ({CAP_TURNS} turns) away; told vs route differ by more than 1 turn in "
            f"{len(diff)} of {len(comp)} (route known); {len(untold)} told no number; army in the order differs from the army ordered {len(mism)}; "
            f"'must rebuild or wait' told {rebuild} times; march or take orders {len(reach)}: "
            + ', '.join(f'{k} {v}' for k, v in sorted(reach_counts.items())) + f"; dropped {len(drops)}"
            + (': ' + '; '.join(f"t{r['t']} {r['ruler']} {r['verb']} {r['target']}: {r['reached_as']} ({','.join(r['atk_tags']) or 'no atk line'})" for r in drops[:3]) if drops else ''))
    return result('march_range', 'pass' if ok else 'FAIL', line)


def check_attacks(run):
    # a strike in reach is one the game can make in one turn: can_reach=true and d <= ATTACK_REACH
    # (20 hexes); a can_reach=true strike farther away is counted in land_orders.
    held = [j for j in run.jobs if j['head'] and j['head']['mode'] == 'ATTACK' and j['head']['can_reach'] == 'true' and not j['head']['step']]
    strikes = [j for j in held if j['head']['d'] is None or j['head']['d'] <= ATTACK_REACH]
    farther = [j for j in held if j not in strikes]
    oc = collections.Counter('battle' if job_outcome(run, j) == 'battle' else 'no battle' for j in strikes)
    miss = [f"t{j['t']} {j['fac']} {j['head']['aim']} ({job_outcome(run, j)})" for j in strikes if job_outcome(run, j) != 'battle']
    far_rows = [f"t{j['t']} {j['fac']} {j['head']['aim']} d={j['head']['d']} ({job_outcome(run, j)})" for j in farther]
    tail = f"; can_reach=true but more than {ATTACK_REACH} hexes away (not counted here, counted in land_orders): " + ('; '.join(far_rows) or 'none')
    if not strikes:
        return result('attacks', 'skip', f'no strike in reach by land within {ATTACK_REACH} hexes' + tail)
    ok = oc['battle'] / len(strikes) >= 0.7
    return result('attacks', 'pass' if ok else 'FAIL', f"{oc['battle']} of {len(strikes)} strikes in reach by land (within {ATTACK_REACH} hexes) started a battle ({pct(oc['battle'], len(strikes))}, min 70%); misses: " + ('; '.join(miss) or 'none') + tail)


def peace_on_menu(run, d, enemy):
    # also an answer to a waiting offer joined with this peace ("Put off X's offer of peace, and seek peace with Y.")
    name = run.name_of(enemy)
    pat = re.compile(r"^(?:Offer peace to|Seek peace with) " + re.escape(name) + r"\.?$|^Accept " + re.escape(name) + r"'s offer of peace\.?$"
                     r"|, and (?:offer peace to|seek peace with) " + re.escape(name) + r"\.?$")
    return any(pat.search(str(o[1]).strip()) for o in d.get('options', []))


def is_uprising(key):
    """True for a revolt (rom_slave, rebels, a secession or a civil war's side)."""
    return bool(re.search(r'(^|_)(rebels?|slave|revolt\w*|separatists?)(_|$)|_(secession|civil_war)$', key or ''))


def check_peace_offers(run):
    war_start, results = {}, collections.defaultdict(list)
    cases, miss, accepts = [], [], []
    turns = sorted({t for (t, f) in run.states})
    prev_war = collections.defaultdict(set)
    for t in turns:
        for F in run.rulers:
            s = run.states.get((t, F))
            if not s:
                continue
            for e in s['at_war']:
                if e not in prev_war[F]:
                    war_start[(F, e)] = t
            prev_war[F] = set(s['at_war'])
            for kind, key, detail in s['events']:
                if kind in ('battle_won', 'battle_lost'):
                    if key in ('?', '') and len(s['at_war']) == 1:   # the log did not name the enemy; with one enemy it can only be that one
                        key = next(iter(s['at_war']))
                    if key:
                        results[(F, key)].append((t, 'W' if kind == 'battle_won' else 'L'))
            for E in sorted(s['at_war']):
                if is_uprising(E):   # rom_slave and every other uprising
                    continue
                res = results.get((F, E), [])
                streak = 0
                for tt, r in reversed(res):
                    if r == 'L':
                        streak += 1
                    else:
                        break
                years = t - war_start.get((F, E), t)
                why = []
                if streak >= LOSS_STREAK:
                    why.append(f'lost {streak} battles in a row')
                if years >= STALE_YEARS and not any(tt >= war_start.get((F, E), t) for tt, r in res):
                    why.append(f'{years} years at war, no battle')
                if not why:
                    continue
                d = run.dec.get((t, F))
                if d is None:
                    continue
                ok = peace_on_menu(run, d, E)
                cases.append({'t': t, 'ruler': F, 'enemy': E, 'why': ' and '.join(why), 'on_menu': ok})
                if not ok:
                    miss.append(f"t{t} {F} vs {E} ({' and '.join(why)})")
    for d in run.decs_all:
        if str(d.get('kind', '')).startswith('PEACE_ACCEPT') or '+PEACE_ACCEPT' in str(d.get('kind', '')) or str(d.get('chosen_diplo', '')).startswith('Accept '):
            accepts.append(f"t{d['turn']} {d['faction']} ({d.get('source')})")
    acc_model = sum(1 for d in run.decs_all if (str(d.get('kind', '')).startswith('PEACE_ACCEPT') or str(d.get('chosen_diplo', '')).startswith('Accept ')) and d.get('source') == 'model')
    on_menu = sum(1 for c in cases if c['on_menu'])
    if not cases:
        return result('peace_offers', 'skip', f'no turn where a ruler lost {LOSS_STREAK}+ battles in a row or was {STALE_YEARS}+ years at war with no battle (accepts by model: {acc_model})')
    ok = not miss
    line = (f"{len(cases)} ruler-turns qualified (lost {LOSS_STREAK}+ battles in a row, or {STALE_YEARS}+ years at war with no battle); peace on the menu in "
            f"{on_menu} ({pct(on_menu, len(cases))}, min 100%); peace accepts {len(accepts)} (by the model {acc_model}); "
            + ('every one had peace on the menu' if ok else f"{len(miss)} without: " + '; '.join(miss[:3]) + (' ...' if len(miss) > 3 else '')))
    return result('peace_offers', 'pass' if ok else 'FAIL', line)


def war_target_of(d):
    for o in d.get('orders', []):
        m = re.search(r'declare_war (\S+)', o)
        if m:
            return m.group(1)
    return None


def option_texts(d):
    menu = [str(o[1]) for o in d.get('options', [])]
    legal = list(menu) + [str(x[0]) for x in d.get('removed', [])] + [str(x[0]) for x in d.get('scores', [])]
    return menu, legal


def check_war_reasons(run):
    F = 'rom_rome'
    decs = sorted([d for d in run.decs if d['faction'] == F], key=lambda d: d['turn'])
    # (a) treaties Rome breaks without cause
    breaks = []
    state_breaks = [b for b in (run.diplo_state.get('breaks') or []) if b.get('breaker') == F]
    for d in decs:
        diplo = d.get('chosen_diplo') or d.get('chosen_text') or ''
        if not (diplo.startswith('Declare war') or str(d.get('kind', '')).startswith('WAR')):
            continue
        tgt = war_target_of(d)
        had = run.has_treaty(d['turn'], F, tgt) if tgt else None
        if had:
            cause = any(b.get('breaker') == tgt and b.get('victim') == F and b.get('turn', 0) <= d['turn'] for b in (run.diplo_state.get('breaks') or []))
            breaks.append({'t': d['turn'], 'target': tgt, 'cause': cause})
    for b in state_breaks:
        if not any(x['t'] == b.get('turn') and x['target'] == b.get('victim') for x in breaks):
            cause = any(x.get('breaker') == b.get('victim') and x.get('victim') == F and x.get('turn', 0) <= b.get('turn', 0) for x in (run.diplo_state.get('breaks') or []))
            breaks.append({'t': b.get('turn'), 'target': b.get('victim'), 'cause': cause})
    uncaused = [b for b in breaks if not b['cause']]
    # (b) not idle: a legal war target with no treaty, and a war option on it on his menu
    turns_legal, turns_ok, miss = 0, 0, []
    for d in decs:
        menu, legal = option_texts(d)
        tg = {}
        for txt in legal:
            m = re.match(r'^Declare war on (.+?)(?: and march on .*)?\.$', txt)
            if m:
                tg[m.group(1)] = run.key_of(m.group(1))
        tg = {n: k for n, k in tg.items() if not (k and run.has_treaty(d['turn'], F, k))}
        if not tg:
            continue
        turns_legal += 1
        on = {m.group(1) for t2 in menu for m in [re.match(r'^Declare war on (.+?)(?: and march on .*)?\.$', t2)] if m}
        if on & set(tg):
            turns_ok += 1
        else:
            miss.append(d['turn'])
    # (c) loyalty band as logged against his sheet
    rp = run.rulers_path or (os.path.join(run.folder, 'rulers.json') if os.path.exists(os.path.join(run.folder, 'rulers.json')) else os.path.join(ROOT, 'characters', 'rulers', 'rulers.json'))
    pp = run.prompts_path or os.path.join(ROOT, 'characters', 'rulers', 'prompts.json')
    sheet, src = sheet_for(F, run.start, rp, pp)
    heir_t = [e['turn'] for e in run.heirs if e.get('faction') == F]
    sheet_band = band(sheet['loyalty']) if sheet else None
    mism, comp, unchecked = [], 0, 0
    logged = collections.Counter()
    for d in decs:
        lb = (d.get('bands') or {}).get('loyalty')
        logged[lb] += 1
        if any(d['turn'] >= h for h in heir_t):
            hb = next((e for e in run.heirs if e.get('faction') == F and e['turn'] <= d['turn']), {})
            tr = hb.get('traits')
            if isinstance(tr, dict) and 'loyalty' in tr:
                comp += 1
                if band(int(tr['loyalty'])) != lb:
                    mism.append(d['turn'])
            else:
                unchecked += 1
            continue
        if sheet_band is None:
            unchecked += 1
            continue
        comp += 1
        if lb != sheet_band:
            mism.append(d['turn'])
    if not decs:
        return result('war_reasons', 'FAIL', 'Rome has no decision in bridge_log.jsonl')
    ok = not uncaused and turns_ok == turns_legal and not mism and comp > 0
    line = (f"treaties broken without cause {len(uncaused)} (max 0); war option on his menu in {turns_ok} of {turns_legal} turns with a legal war target and no treaty "
            f"(min 100%); logged loyalty band {dict(logged)} vs sheet {sheet['loyalty'] if sheet else '?'} = {sheet_band} ({src}): differs in {len(mism)} of {comp} turns"
            + (f", {unchecked} unchecked" if unchecked else ''))
    return result('war_reasons', 'pass' if ok else 'FAIL', line)


def check_succession(run):
    deaths = {}
    for e in run.leader_changes:
        if e.get('faction') in run.rulers:
            deaths[(e['faction'], e['turn'])] = e
    heirs = list(run.heirs)
    rows = []
    for (fac, t), e in sorted(deaths.items(), key=lambda x: (x[0][1], x[0][0])):
        h = next((x for x in heirs if x.get('faction') == fac and t <= x.get('turn', -1) <= t + 1), None)
        if h is None:
            rows.append({'ruler': fac, 'turn': t, 'ok': False, 'why': 'no heir event'})
            continue
        heirs.remove(h)
        why = []
        if not h.get('generator_id'):
            why.append('no generator_id')
        if h.get('private_cleared') is not True:
            why.append('private memories not cleared')
        pk = h.get('public_kept')
        if not isinstance(pk, int) or isinstance(pk, bool):
            why.append('public record count missing')
        if not h.get('new_label') or h.get('new_label') == h.get('old_label'):
            why.append('new man not named or same as the old')
        rows.append({'ruler': fac, 'turn': t, 'ok': not why, 'why': ', '.join(why) or 'ok'})
    heirs_ok = sum(1 for r in rows if r['ok'])
    if not rows:
        return result('succession', 'skip', 'no ruler died in this run')
    ok = all(r['ok'] for r in rows)
    line = (f"{len(rows)} ruler death(s) (leader_changed), {heirs_ok} with a full heir event (generator id, private memory cleared, public record count); heir events in the log {len(run.heirs)}; "
            + '; '.join(f"{r['ruler']} t{r['turn']}: {r['why']}" for r in rows[:4]))
    return result('succession', 'pass' if ok else 'FAIL', line)


def check_stalled_orders(run):
    rows = []
    for ne in run.noeffs:
        after = [r for r in run.refreeze if r[0] > ne['idx'] and r[1] == ne['fac'] and (r[2] == ne['cqi'])]
        nxt_hold = next((i for (i, f, t) in run.hold_idx if i > ne['idx'] and f == ne['fac']), 10 ** 9)
        after = [r for r in after if r[0] < nxt_hold]
        if after and after[0][3] == 'NO_REFREEZE':
            ok, why = True, 'given back to the AI'
        elif after:
            ok, why = False, 'refrozen'
        elif ne['reason'] == 'army_gone':
            ok, why = True, 'army gone (nothing to hold)'
        else:
            ok, why = False, 'no NO_REFREEZE line'
        rows.append({'t': ne['t'], 'ruler': ne['fac'], 'cqi': ne['cqi'], 'ok': ok, 'why': why})
    given_back = sum(1 for r in rows if r['ok'])
    if not rows:
        return result('stalled_orders', 'skip', 'no no-effect order in this run')
    ok = all(r['ok'] for r in rows)
    return result('stalled_orders', 'pass' if ok else 'FAIL', f"{given_back} of {len(rows)} no-effect orders left the army with the game's AI (NO_REFREEZE, no REFREEZE)" +
                  ('' if ok else '; not: ' + '; '.join(f"t{r['t']} {r['ruler']} cqi {r['cqi']} ({r['why']})" for r in rows if not r['ok'])))


def army_class(d):
    """active / defensive / none for one decision."""
    if d.get('chosen_army') is None and d.get('chosen_diplo') is None:
        return 'none'
    a = d.get('chosen_army') or ''
    if a.startswith(('March your army on', 'Take ', 'Press on against')):
        return 'active'
    if a.startswith(('Guard ', 'Keep your armies on defense at home')):
        return 'defensive'
    return 'none'


def check_active_wars(run):
    rows, noarmy = [], 0
    for (t, F), s in sorted(run.states.items()):
        if F not in run.rulers or not s['at_war']:
            continue
        d = run.dec.get((t, F))
        if d is None:
            continue
        if s['army'] in ('', 'none') and not (s.get('armies') or '').strip(';'):
            noarmy += 1
            continue
        c = army_class(d)
        peace_wait = any(x.startswith(('Accept', 'Refuse', 'Put off')) for x in [str(d.get('chosen_diplo') or ''), str(d.get('chosen_text') or '')])
        rows.append({'ruler': F, 'class': c, 'ok': c in ('active', 'defensive'), 'peace_offer_waiting': peace_wait})
    n = len(rows)
    okn = sum(1 for r in rows if r['ok'])
    byc = collections.Counter(r['class'] for r in rows)
    bad = [r for r in rows if not r['ok']]
    waiting = [r for r in rows if r['peace_offer_waiting']]
    wait_bad = [r for r in waiting if not r['ok']]
    by_ruler = collections.Counter(r['ruler'] for r in bad)
    if not n:
        return result('active_wars', 'skip', 'no ruler was at war in a logged turn')
    ok = okn == n
    line = (f"{okn} of {n} ruler-turns at war had an active target or the defensive choice ({pct(okn, n)}, min 100%); classes {dict(byc)}; "
            f"failing by ruler {dict(by_ruler)}; turns with a peace offer waiting {len(waiting)}, failing {len(wait_bad)}"
            + (f"; {noarmy} turns with no army skipped" if noarmy else ''))
    return result('active_wars', 'pass' if ok else 'FAIL', line)


RULES = [check_turns, check_unforced, check_replies, check_land_orders, check_sea_crossings, check_march_range, check_attacks, check_peace_offers, check_war_reasons, check_succession, check_stalled_orders, check_active_wars]


def count(folder, **kw):
    run = Run(folder, **kw)
    return run, [f(run) for f in RULES]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument('folder')
    ap.add_argument('--planned', type=int, default=None, help='planned turns, when the run has no autoplay_on.txt')
    ap.add_argument('--rulers', default=None)
    ap.add_argument('--prompts', default=None)
    ap.add_argument('--names', default=None)
    a = ap.parse_args(argv)
    if not os.path.isdir(a.folder):
        print(f'no such run folder: {a.folder}', file=sys.stderr)
        return 2
    run, res = count(a.folder, planned=a.planned, rulers_path=a.rulers, prompts_path=a.prompts, names_path=a.names)
    for r in res:
        print(f"{r['rule']:<15} {r['status']:<5} {r['line']}")
    n_pass = sum(1 for r in res if r['status'] == 'pass')
    n_fail = sum(1 for r in res if r['status'] == 'FAIL')
    n_ns = sum(1 for r in res if r['status'] == 'skip')
    print(f"run {run.name}: {n_pass} pass, {n_fail} FAIL, {n_ns} skipped: "
          + ('all passed' if n_fail == 0 else 'failed: ' + ' '.join(r['rule'] for r in res if r['status'] == 'FAIL')))
    return 0


if __name__ == '__main__':
    sys.exit(main())
