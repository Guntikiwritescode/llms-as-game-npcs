"""Battle news as one ruler hears it: late and vaguer with distance, sometimes changed in the retelling."""
import difflib
import hashlib
import random

REACH = {'near': 0.8, 'mid': 0.35, 'far': 0.08, 'unknown': 0.08}   # chance that news from that distance reaches the ruler
COMMONER_FACTOR = 0.6
BASE_DELAY = {'own': 0, 'near': 0, 'mid': 1, 'far': 2, 'unknown': 3}   # turns
HOPS = {'own': 0, 'near': 1, 'mid': 2, 'far': 3, 'unknown': 3}
TWIST_WEIGHTS = {'number': 50, 'name': 15, 'result': 15}
NARROW = 0.25            # a result is narrow when the two sides' losses differ by less than this share
STALE_TURNS = {'upper': 10, 'commoner': 4}
TIER_NEAR_MAX, TIER_MID_MAX = 2, 5


def seed_int(*parts):
    h = hashlib.sha256("|".join(str(p) for p in parts).encode('utf-8')).digest()
    return int.from_bytes(h[:8], 'big')


def rng(*parts):
    return random.Random(seed_int(*parts))


def tier_of(ruler, event, dist, near_max=TIER_NEAR_MAX, mid_max=TIER_MID_MAX):
    """'own' | 'near' | 'mid' | 'far' | 'unknown'.  Own faction in the event is 'own'; no distance is 'unknown'."""
    if ruler.get('faction') in (event.get('actors') or []):
        return 'own'
    d = dist(event.get('region'), ruler.get('region')) if dist else None
    if d is None:
        return 'unknown'
    return 'near' if d <= near_max else 'mid' if d <= mid_max else 'far'


def _step(n):
    return 10 if n >= 100 else 5 if n >= 20 else 1


def band(n, pct):
    """(lo, hi) containing n, +-pct, rounded outward to a step."""
    s = _step(n)
    lo = int((n * (1 - pct)) // s * s)
    hi = int(-((-n * (1 + pct)) // s) * s)
    return max(lo, 0), max(hi, int(n))


def words_for(n):
    """Words only, no digits; " men" can follow, except after 'a great host'."""
    if n < 100:
        return "a few score"
    if n < 300:
        return "a couple of hundred"
    if n < 800:
        return "some hundreds"
    if n < 3000:
        return "a thousand or two"
    return "a great host"


def fuzz_number(n, tier, stale=False):
    """Text for a number as heard at distance `tier`."""
    if tier == 'own' and not stale:
        return f"{n:,}"
    if stale or tier in ('far', 'unknown'):
        return words_for(n)
    lo, hi = band(n, 0.2 if tier == 'near' else 0.4)
    return f"between {lo:,} and {hi:,}"


def delay_turns(tier, event, ruler, hops=None, table=None):
    """Turns between the event and the news reaching the ruler."""
    hops = HOPS[tier] if hops is None else hops
    d = (table or BASE_DELAY)[tier]
    if hops >= 2:
        d += rng(event['eid'], ruler['id'], hops, 'handoff').randint(0, 1)
    return d


def hears(event, ruler, tier):
    if tier == 'own':
        return True
    if event.get('importance', 1) >= 3 and tier in ('near', 'mid'):
        return True
    p = REACH[tier] * (COMMONER_FACTOR if ruler.get('commoner') else 1.0)
    return rng(event['eid'], ruler['id'], 'hear').random() < p


def twist_chance(hops, dishonest=False):
    if hops <= 0:
        return 0.0
    return min(1.0, (10 + 10 * hops + (15 if dishonest else 0)) / 100.0)


def confidence(hops):
    return max(10, 90 - 15 * hops)


def hedge(conf):
    return "A rumour only: " if conf < 50 else "Men report that " if conf < 75 else ""


def _narrow(ev):
    if ev.get('contested') or not ev.get('winner') or len(ev.get('actors') or []) < 2:
        return False
    if ev.get('margin') is not None:
        return ev['margin'] < NARROW
    n = ev.get('numbers') or {}
    la, lb = n.get('losses_a'), n.get('losses_b')
    if la is None or lb is None or max(la, lb) <= 0:
        return False
    return abs(la - lb) / max(la, lb) < NARROW


def _similar(name, pool, exclude):
    cands = sorted(p for p in set(pool) if p != name and p not in exclude)
    if not cands:
        return None
    return max(cands, key=lambda p: (difflib.SequenceMatcher(None, name.lower(), p.lower()).ratio(), p))


def twist(event, ruler, hops, name_pool=()):
    """Return (new_event, what_changed or None), seeded by (event, ruler, hops)."""
    r = rng(event['eid'], ruler['id'], hops, 'twist')
    if r.random() >= twist_chance(hops, ruler.get('dishonest_teller', False)):
        return event, None
    ev = {k: (dict(v) if isinstance(v, dict) else list(v) if isinstance(v, list) else v) for k, v in event.items()}
    actors = ev.get('actors') or []
    rules = []
    nums = sorted(k for k, v in (ev.get('numbers') or {}).items() if isinstance(v, (int, float)) and v >= 5)
    if nums:
        rules.append('number')
    swappable = [a for a in actors if a != ruler.get('faction')]
    if name_pool and any(_similar(a, name_pool, actors) for a in swappable):
        rules.append('name')
    if _narrow(ev):
        rules.append('result')
    if not rules:
        return event, None
    rule = r.choices(rules, weights=[TWIST_WEIGHTS[x] for x in rules])[0]
    if rule == 'number':
        k = r.choice(nums)
        v = ev['numbers'][k]
        f = r.uniform(0.2, 0.4) * r.choice((-1, 1))
        new = max(1, int(round(v * (1 + f))))
        ev['numbers'][k] = new
        return ev, {'kind': 'number', 'field': k, 'original': v, 'shown': new}
    if rule == 'name':
        opts = [a for a in swappable if _similar(a, name_pool, actors)]
        a = r.choice(sorted(opts))
        new = _similar(a, name_pool, actors)
        ev['actors'] = [new if x == a else x for x in actors]
        if ev.get('winner') == a:
            ev['winner'] = new
        return ev, {'kind': 'name', 'original': a, 'shown': new}
    old = ev['winner']
    new = next(a for a in actors if a != old)
    ev['winner'] = new
    return ev, {'kind': 'result', 'original': old, 'shown': new}


def _nm(x, table):
    return (table or {}).get(x, x)


def render(ev, tier, stale=False, region_names=None, names=None):
    """The line heard for event ev at strength `tier`.  `names` maps keys to display names."""
    A = _nm(ev['actors'][0], names) if ev.get('actors') else 'Someone'
    B = _nm(ev['actors'][1], names) if len(ev.get('actors') or []) > 1 else None
    R = _nm(ev.get('region'), region_names) or 'an unknown place'
    W = _nm(ev['winner'], names) if ev.get('winner') else None
    kind = ev.get('kind')
    nums = ev.get('numbers') or {}
    def f(k):
        t = fuzz_number(nums[k], tier, stale)
        return t + (" of men" if t == "a great host" else " men")
    if kind == 'battle' and B:
        if ev.get('contested'):
            s = f"{A} and {B} fought at {R}; each side claims the field."
        elif W:
            s = f"{A} and {B} fought at {R}, and {W} won."
        else:
            s = f"{A} and {B} fought at {R}, and neither held the field."
        if 'army_a' in nums and 'army_b' in nums:
            s += f" {A} had {f('army_a')} and {B} {f('army_b')}."
        if 'losses_a' in nums and 'losses_b' in nums:
            s += f" {A} lost {f('losses_a')} and {B} lost {f('losses_b')}."
        return s
    if kind == 'siege' and B:
        s = f"{A} laid siege to {R}, held by {B}."
        return s + (" The city fell." if W == A else " The city held." if W == B else "")
    if kind == 'death':
        return f"{A} has died."
    if kind == 'treaty' and B:
        return f"{A} and {B} made peace."
    if kind == 'revolt':
        return f"There was a revolt at {R}."
    return f"There was news of {kind or 'an event'} at {R}."


def retell(event, ruler, dist=None, turn=None, name_pool=(), region_names=None, names=None, delay_table=None):
    """What one ruler hears of one event, or None if it never reaches the ruler."""
    tier = tier_of(ruler, event, dist)
    if not hears(event, ruler, tier):
        return None
    hops = HOPS[tier]
    if tier == 'near' and dist and dist(event.get('region'), ruler.get('region')) == 0:
        hops = 0                           # in the ruler's own region: first-hand
    arrive = event['turn'] + delay_turns(tier, event, ruler, hops, delay_table)
    ev, info = twist(event, ruler, hops, name_pool)
    conf = confidence(hops)
    stale = False
    if turn is not None:
        limit = STALE_TURNS['commoner' if ruler.get('commoner') else 'upper']
        stale = (turn - event['turn']) > limit
    body = render(ev, tier, stale, region_names, names)
    pre = hedge(conf)
    text = pre + (body[0].lower() + body[1:] if pre.endswith('that ') else body)
    return {'eid': event['eid'], 'ruler': ruler['id'], 'event_turn': event['turn'], 'arrive_turn': arrive,
            'tier': tier, 'hops': hops, 'confidence': conf, 'text': text,
            'twisted': info is not None}


def news_for(ruler, events, turn, dist=None, name_pool=(), region_names=None, names=None, since=None, delay_table=None):
    """All items that have reached `ruler` by `turn` (arrive_turn <= turn; and > since if given), oldest first."""
    out = []
    for ev in events:
        if ev['turn'] > turn:
            continue
        v = retell(ev, ruler, dist, turn, name_pool, region_names, names, delay_table)
        if v and v['arrive_turn'] <= turn and (since is None or v['arrive_turn'] > since):
            out.append(v)
    return sorted(out, key=lambda v: (v['arrive_turn'], v['event_turn'], v['eid']))


def battle_records(reports):
    """Merge battle reports into one record per battle.  status is 'agreed', 'contested' or 'single'."""
    groups = {}
    for r in reports:
        pair = tuple(sorted((r['side'], r['enemy'])))
        groups.setdefault((r['turn'], r.get('region') or '?', pair), []).append(r)
    out = []
    for (turn, region, pair), rs in sorted(groups.items(), key=lambda kv: (kv[0][0], kv[0][1], kv[0][2])):
        claims = {}
        selfdisagree = False
        for r in rs:
            if r['side'] in claims and claims[r['side']] != r['result']:
                selfdisagree = True
            claims[r['side']] = r['result']
        verdict = {}
        for side, res in claims.items():
            other = pair[0] if side == pair[1] else pair[1]
            verdict[side] = side if res == 'won' else other if res == 'lost' else None
        vals = set(verdict.values())
        if selfdisagree or len(vals) > 1:
            status, winner = 'contested', None
        elif len(claims) == 1:
            status, winner = 'single', next(iter(vals))
        else:
            status, winner = 'agreed', next(iter(vals))
        numbers = {}
        for r in rs:
            idx = 'a' if r['side'] == pair[0] else 'b'
            for k, v in (r.get('numbers') or {}).items():
                numbers[f"{'army' if k == 'army' else 'losses'}_{idx}"] = v
        out.append({'bid': f"{turn}|{region}|{pair[0]}|{pair[1]}", 'turn': turn, 'region': region, 'pair': list(pair),
                    'winner': winner, 'status': status, 'claims': dict(claims), 'numbers': numbers})
    return out


def battle_event(rec, importance=2):
    return {'eid': rec['bid'], 'turn': rec['turn'], 'region': rec['region'], 'kind': 'battle',
            'actors': list(rec['pair']), 'winner': rec['winner'], 'numbers': dict(rec['numbers']),
            'contested': rec['status'] == 'contested', 'importance': importance}


def reports_from_state(st):
    """Battle reports for the year that just ended."""
    out = []
    for e in st.get('events', []):
        if e.get('kind') in ('battle_won', 'battle_lost'):
            out.append({'turn': st['turn'] - 1, 'region': e.get('region') or '?', 'side': st['faction'],
                        'enemy': e['key'], 'result': 'won' if e['kind'] == 'battle_won' else 'lost'})
    return out
