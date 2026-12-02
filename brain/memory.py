"""A ruler's memory, kept as JSON-safe dicts."""
import hashlib
import random

EVENTS = {
    'battle_won': (35, 'ordinary'), 'battle_lost': (55, 'ordinary'),
    'army_destroyed': (85, 'trauma'), 'city_lost': (80, 'trauma'),
    'war_begun': (30, 'ordinary'), 'war_ended': (45, 'milestone'),
    'carried': (10, 'ordinary'), 'not_carried': (25, 'ordinary'), 'betrayal': (75, 'ordinary'),
}
PLAYER = 'PLAYER'
PLAYER_FACTOR = 1.5
CAPS = {'ordinary': 25, 'trauma': 3, 'milestone': 3}
MIN_VISIBLE = 5.0      # ignore below this weight when reading
PURGE_BELOW = 1.5
REPEAT_ADD = 0.4       # a repeat of the same key in the same turn adds this share of the base weight
TRUST_STEP = {'lost': -8, 'won': 4}
LESSON_CAP = 15
LESSON_LIFE = 10       # turns, unless re-confirmed
STORY_PARTS = 3
STORY_EVERY = 12
CONTRA = {'avoid': 'press', 'press': 'avoid'}   # lesson key prefixes that contradict


def new_memory():
    return {'entries': [], 'notes': {'enemies': {}, 'trust': {},
                                     'counts': {'won': 0, 'lost': 0, 'wars_begun': 0, 'wars_ended': 0}, 'lessons': []},
            'story': [], 'reflect': {'last_id': 0, 'last_turn': None}, 'next_id': 1, 'seen': []}


def half_life(e):
    w = abs(e['w'])
    if e['cls'] == 'trauma':
        return 5.0
    return 10.0 if w > 60 else 5.0 if w > 30 else 2.0


def weight_now(e, turn):
    if e['cls'] == 'milestone':
        w = e['w']
    else:
        w = e['w'] * 0.5 ** (max(0, turn - e['last_turn']) / half_life(e))
    return w


def _subject(e):
    return e.get('subject') or 'self'


def _enforce_caps(mem, subject, turn):
    for cls, cap in CAPS.items():
        group = [e for e in mem['entries'] if _subject(e) == subject and e['cls'] == cls]
        while len(group) > cap:
            weakest = min(group, key=lambda e: (abs(weight_now(e, turn)), e['id']))
            mem['entries'].remove(weakest)
            group.remove(weakest)


def add_entry(mem, turn, kind, subject=None, text='', w=None, cls=None, perspective='actor', public=False, data=None):
    """Add a weighted entry; the same (kind, subject) in one turn is merged."""
    base, c = EVENTS.get(kind, (10, 'ordinary'))
    w = base if w is None else w
    cls = cls or c
    for e in mem['entries']:
        if e['kind'] == kind and e.get('subject') == subject and e['turn'] == turn:
            e['w'] = max(-100, min(100, e['w'] + REPEAT_ADD * w))
            e['count'] += 1
            e['last_turn'] = turn
            if data:
                e['data'].update(data)
            return e
    e = {'id': mem['next_id'], 'turn': turn, 'kind': kind, 'subject': subject, 'text': text,
         'w': max(-100, min(100, w)), 'cls': cls, 'count': 1, 'last_turn': turn,
         'perspective': perspective, 'public': public, 'data': dict(data or {})}
    mem['next_id'] += 1
    mem['entries'].append(e)
    _enforce_caps(mem, _subject(e), turn)
    return e


def prune(mem, turn):
    """Drop decayed ordinary entries; returns how many."""
    keep = [e for e in mem['entries'] if e['cls'] != 'ordinary' or abs(weight_now(e, turn)) >= PURGE_BELOW]
    n = len(mem['entries']) - len(keep)
    mem['entries'] = keep
    return n


def _clamp_trust(x):
    return max(-100, min(100, x))


def _trust(mem, opp, step):
    t = mem['notes']['trust']
    t[opp] = _clamp_trust(t.get(opp, 0) + step)


def trust_label(t):
    return 'an enemy' if t <= -60 else 'unfriendly' if t <= -20 else 'neutral' if t < 20 else 'friendly' if t < 60 else 'an ally'


def note_battle(mem, turn, opponent, result, place=None, trick=None, unit=None, terrain=None,
                destroyed=False, opponent_name=None):
    """result 'won' | 'lost'.  The opponent id is the enemy general or faction; PLAYER for the player's general."""
    won = result == 'won'
    kind = 'battle_won' if won else 'army_destroyed' if destroyed else 'battle_lost'
    base = EVENTS[kind][0] * (PLAYER_FACTOR if opponent == PLAYER else 1)
    data = {k: v for k, v in (('place', place), ('trick', trick), ('unit', unit), ('terrain', terrain)) if v}
    e = add_entry(mem, turn, kind, subject=opponent, w=min(100, base), data=data,
                  text=f"{'Won' if won else 'Lost'} against {opponent_name or opponent}" + (f" at {place}" if place else ''))
    en = mem['notes']['enemies'].setdefault(opponent, {'name': opponent_name or opponent, 'n_met': 0, 'n_won': 0, 'n_lost': 0,
                                                       'last_turn': turn, 'last_result': result, 'last_place': None,
                                                       'last_trick': None, 'player': opponent == PLAYER, 'line': ''})
    if opponent_name:
        en['name'] = opponent_name
    en['n_met'] += 1
    en['n_won' if won else 'n_lost'] += 1
    en['last_turn'], en['last_result'] = turn, result
    if place:
        en['last_place'] = place
    if trick:
        en['last_trick'] = trick
    en['line'] = _enemy_line(en, None)
    _trust(mem, opponent, TRUST_STEP['won' if won else 'lost'])
    mem['notes']['counts']['won' if won else 'lost'] += 1
    return e


def note_war(mem, turn, opponent, begun=True):
    mem['notes']['counts']['wars_begun' if begun else 'wars_ended'] += 1
    return add_entry(mem, turn, 'war_begun' if begun else 'war_ended', subject=opponent, public=True,
                     text=f"War with {opponent} {'began' if begun else 'ended'}")


def ingest_record_entries(mem, entries):
    """Add new record entries to the memory; returns how many."""
    seen = set(tuple(x) for x in mem['seen'])
    n = 0
    for r in entries:
        sig = (r['turn'], r['kind'], r.get('key'), r.get('text'))
        if sig in seen or r['kind'] == 'choice':
            continue
        seen.add(sig)
        mem['seen'].append(list(sig))
        k, t, key = r['kind'], r['turn'], r.get('key')
        if k == 'battle_won':
            note_battle(mem, t, key, 'won')
        elif k == 'battle_lost':
            note_battle(mem, t, key, 'lost')
        elif k == 'war_begun':
            note_war(mem, t, key, True)
        elif k == 'war_ended':
            note_war(mem, t, key, False)
        elif k in ('carried', 'not_carried'):
            add_entry(mem, t, k, subject=key, text=r.get('text') or '')
        else:
            continue
        n += 1
    return n


def losses_in_a_row(mem, opponent=None):
    seq = [e for e in sorted(mem['entries'], key=lambda e: e['id'])
           if e['kind'] in ('battle_won', 'battle_lost', 'army_destroyed') and (opponent is None or e['subject'] == opponent)]
    n = 0
    for e in reversed(seq):
        if e['kind'] == 'battle_won':
            break
        n += e['count']
    return n


def reflection_due(mem):
    """Reasons to reflect now; empty if none."""
    last = mem['reflect']['last_id']
    new = [e for e in mem['entries'] if e['id'] > last]
    why = []
    if any(e['kind'] in ('battle_lost', 'army_destroyed') for e in new):
        why.append('lost_battle')
    if any(e['kind'] == 'war_ended' for e in new):
        why.append('war_end')
    opps = {e['subject'] for e in mem['entries'] if e['kind'] in ('battle_lost', 'army_destroyed')}
    if new and (losses_in_a_row(mem) >= 3 or any(losses_in_a_row(mem, o) >= 3 for o in opps)):
        why.append('three_losses')
    return why


def adoption_p(stubbornness, patience, age):
    return max(0.10, min(0.95, 0.85 - 0.05 * stubbornness - 0.01 * max(0, age - 35) + 0.02 * patience))


def evidence_needed(stubbornness):
    return 2 + stubbornness // 4


def _candidates(mem):
    ents = sorted(mem['entries'], key=lambda e: e['id'])
    lost = [e for e in ents if e['kind'] in ('battle_lost', 'army_destroyed')]
    out = []
    by = {}
    for e in lost:
        if e['data'].get('trick'):
            by.setdefault((e['subject'], e['data']['trick']), []).append(e)
    for (opp, trick), es in by.items():
        out.append({'key': f"avoid:trick:{opp}:{trick}", 'text': f"guard against {trick} from {opp}",
                    'evidence': [e['id'] for e in es], 'n': sum(e['count'] for e in es), 'min': 2})
    nc = [e for e in ents if e['kind'] == 'not_carried']
    if nc:
        out.append({'key': 'promises', 'text': "do not promise what cannot be kept",
                    'evidence': [e['id'] for e in nc], 'n': sum(e['count'] for e in nc), 'min': 1})
    byu = {}
    for e in lost:
        if e['data'].get('unit'):
            byu.setdefault((e['data']['unit'], e['data'].get('terrain')), []).append(e)
    for (unit, terrain), es in byu.items():
        out.append({'key': f"avoid:unit:{unit}:{terrain}", 'min': 2,
                    'text': f"do not trust {unit}" + (f" in {terrain}" if terrain else ''),
                    'evidence': [e['id'] for e in es], 'n': sum(e['count'] for e in es)})
    for opp in sorted({e['subject'] for e in lost}):
        run = losses_in_a_row(mem, opp)
        if run >= 3:
            es = [e for e in lost if e['subject'] == opp][-run:]
            out.append({'key': f"avoid:open:{opp}", 'min': 3,
                        'text': f"do not offer {opp} battle on his terms; he has beaten you {run} times",
                        'evidence': [e['id'] for e in es], 'n': run})
    return out


def add_lesson(mem, lesson, turn):
    """Add or re-confirm a lesson; of two contradicting lessons the better-evidenced wins."""
    ls = mem['notes']['lessons']
    for old in ls:
        if old['key'] == lesson['key']:
            old['evidence'] = sorted(set(old['evidence']) | set(lesson['evidence']))
            old['expires'] = turn + LESSON_LIFE
            return old
    pre, _, rest = lesson['key'].partition(':')
    opp_key = f"{CONTRA[pre]}:{rest}" if pre in CONTRA else None
    for old in list(ls):
        if opp_key and old['key'] == opp_key:
            if len(lesson['evidence']) > len(old['evidence']):
                lesson['rival'] = old['text']
                ls.remove(old)
            else:
                old['rival'] = lesson['text']
                return None
    new = dict(lesson, turn=turn, expires=turn + LESSON_LIFE)
    ls.append(new)
    while len(ls) > LESSON_CAP:
        ls.remove(min(ls, key=lambda l: (len(l['evidence']), l['turn'])))
    return new


def reflect(mem, record_id, turn, traits, age, max_new=2):
    stub, pat = traits.get('stubbornness', 5), traits.get('patience', 5)
    p = adoption_p(stub, pat, age)
    need_base = evidence_needed(stub)
    cands = sorted(_candidates(mem), key=lambda c: (-c['n'], c['key']))[:max_new]
    out = []
    for c in cands:
        need = max(c['min'], need_base)
        row = {'key': c['key'], 'text': c['text'], 'p': p, 'have': c['n'], 'need': need, 'evidence': c['evidence'], 'adopted': False}
        known = any(l['key'] == c['key'] for l in mem['notes']['lessons'])
        if known:
            add_lesson(mem, c, turn)
            row['adopted'] = True
        elif c['n'] >= need:
            h = hashlib.sha256(f"{record_id}|{c['key']}|{turn}".encode()).digest()
            if random.Random(int.from_bytes(h[:8], 'big')).random() < p:
                row['adopted'] = add_lesson(mem, c, turn) is not None
        out.append(row)
    mem['reflect']['last_id'] = mem['next_id'] - 1
    mem['reflect']['last_turn'] = turn
    return out


def active_lessons(mem, turn):
    return sorted((l for l in mem['notes']['lessons'] if l['expires'] >= turn), key=lambda l: (-l['turn'], l['key']))


def summarise(mem, turn, every=STORY_EVERY):
    """Fold the oldest unsummarised entries into one story part; returns True if a part was made."""
    todo = sorted((e for e in mem['entries'] if not e.get('sumd')), key=lambda e: e['id'])
    if len(todo) < every:
        return False
    chunk = todo[:every]
    part = {'y0': min(e['turn'] for e in chunk), 'y1': max(e['turn'] for e in chunk),
            'won': sum(e['count'] for e in chunk if e['kind'] == 'battle_won'),
            'lost': sum(e['count'] for e in chunk if e['kind'] in ('battle_lost', 'army_destroyed')),
            'wars': sorted({e['subject'] for e in chunk if e['kind'] in ('war_begun', 'war_ended') and e['subject']})}
    for e in chunk:
        e['sumd'] = True
    st = mem['story']
    st.append(part)
    while len(st) > STORY_PARTS:
        a, b = st[0], st[1]
        st[:2] = [{'y0': min(a['y0'], b['y0']), 'y1': max(a['y1'], b['y1']), 'won': a['won'] + b['won'],
                   'lost': a['lost'] + b['lost'], 'wars': sorted(set(a['wars']) | set(b['wars']))}]
    return True


def _plural(n, w):
    return f"{n} {w}" + ('' if n == 1 else 's')


def story_so_far(mem, turn, name_of=None):
    nm = name_of or (lambda k: k)
    out = []
    for p in mem['story']:
        a, b = turn - p['y0'], turn - p['y1']
        when = f"{a} years ago" if a == b else f"between {a} and {b} years ago"
        s = f"{when[0].upper() + when[1:]} your army won {_plural(p['won'], 'battle')} and lost {p['lost']}"
        if p['wars']:
            ws = [nm(w) for w in p['wars']]
            s += "; you were at war with " + (ws[0] if len(ws) == 1 else ", ".join(ws[:-1]) + " and " + ws[-1])
        out.append(s + ".")
    return out


_WORDS = {1: 'once', 2: 'twice', 3: 'three times', 4: 'four times', 5: 'five times'}


def _ago(k):
    return "this year" if k <= 0 else "last year" if k == 1 else f"{k} years ago"


def _enemy_line(en, turn, trust=None):
    n = en['n_met']
    s = f"Met {en['name']} {_WORDS.get(n, str(n) + ' times')}"
    if en.get('player'):
        s = f"The one you now face, {en['name']}: you have met {_WORDS.get(n, str(n) + ' times')}"
    won = en.get('last_result') == 'won'
    s += f"; last time you {'won' if won else 'lost'}" + (f" at {en['last_place']}" if en.get('last_place') else '')
    if turn is not None:
        s += f" ({_ago(turn - en['last_turn'])})"
    if en.get('last_trick'):
        s += f"; he {en['last_trick']}"
    if trust is not None:
        s += f"; you regard him as {trust_label(trust)}"
    return s + "."


def brief(mem, turn, name_of=None, max_enemies=3, max_lessons=3):
    """{'story': [...], 'enemies': [...], 'lessons': [...]}, enemies ranked by their strongest visible entry."""
    ranked = []
    for opp, en in mem['notes']['enemies'].items():
        ws = [abs(weight_now(e, turn)) for e in mem['entries'] if e.get('subject') == opp
              and e['kind'] in ('battle_won', 'battle_lost', 'army_destroyed')]
        w = max(ws) if ws else 0
        if w >= MIN_VISIBLE:
            ranked.append((-w, opp))
    ranked.sort()
    enemies = []
    for _, opp in ranked[:max_enemies]:
        en = mem['notes']['enemies'][opp]
        if name_of and not en.get('player'):
            en = dict(en, name=name_of(opp))
        enemies.append(_enemy_line(en, turn, mem['notes']['trust'].get(opp)))
    lessons = [f"You have learned: {l['text']}." + (f" (Yet you wonder whether to {l['rival']}.)" if l.get('rival') else '')
               for l in active_lessons(mem, turn)[:max_lessons]]
    return {'story': story_so_far(mem, turn, name_of), 'enemies': enemies, 'lessons': lessons}


def brief_lines(mem, turn, name_of=None):
    b = brief(mem, turn, name_of)
    return b['story'] + b['enemies'] + b['lessons']
