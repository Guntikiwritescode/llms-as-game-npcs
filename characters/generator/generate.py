"""Build one character from the event list and a culture pack."""
import csv, json, math, pathlib, random, re, sys, zlib

HERE = pathlib.Path(__file__).parent
DATA = HERE / 'data'
sys.path.insert(0, str(HERE.parents[1] / 'brain'))
from prompt import FACTIONS as FACTION_NAMES

FIGHTS = ('battle', 'siege', 'campaign')
FIGHTING_ROLES = ('soldier', 'officer', 'senior officer', 'marched in')
PLAGUE_RE = re.compile(r'plague|pestilence|epidemic|disease', re.I)


def entry_no(entry):
    """The item number of an event-list entry ('306/19' -> 19), roughly in time order within a year. 0 if unknown."""
    m = re.search(r'/(\d+)', entry or '')
    return int(m.group(1)) if m else 0


def before_mark(year, entry, mark_year, mark_entry=None):
    """Is (year, entry) earlier than the mark? BC years: a larger number is earlier."""
    if year != mark_year:
        return year > mark_year
    return bool(mark_entry and entry) and entry_no(entry) < entry_no(mark_entry)


def ruler(pack, faction, year, entry=None):
    """How a character names the head of a house: 'the king' only once the royal title was taken."""
    r = pack.get('rulers', {}).get(faction)
    if not r:
        return 'the king'
    if r.get('king_from') is None:
        return r['name']
    return r['name'] if before_mark(year, entry, r['king_from'], r.get('entry')) else 'the king'


def house_name(pack, faction, year, entry=None):
    """Name of a house at a given time; a house can have stages, each starting at a dated entry."""
    h = pack.get('house_names', {}).get(faction)
    if h:
        name = h['stages'][0]['name']
        for s in h['stages'][1:]:
            if not before_mark(year, entry, s['from'], s.get('from_entry')):
                name = s['name']
        return name
    return FACTION_NAMES.get(faction, faction)


def led_by(fight, generals):
    """Does a fight's record name one of these generals (in its description or its list of names)?"""
    return any(g and (g in fight['description'] or g in fight['named']) for g in generals)


def hedged(common, text):
    low = text.lower()
    return any(w in low for w in common.get('hedge_words', []))


def load_json(name):
    return json.loads((DATA / name).read_text(encoding='utf-8'))


def load_common():
    return load_json('common.json')


def load_pack(culture):
    return load_json(f'pack_{culture}.json')


def split(s):
    return [x for x in (s or '').split(';') if x]


def load_events(csv_path):
    rows = []
    with open(csv_path, newline='', encoding='utf-8') as f:
        for r in csv.DictReader(f):
            if r.get('use', 'yes') == 'no':
                continue
            rows.append({
                'entry': r['entry'], 'year_bc': int(r['year_bc']), 'region': r['region'],
                'kind': r['kind'], 'size': r.get('size') or 'small', 'description': r.get('description', ''),
                'parties': set(split(r.get('parties'))), 'side_a': set(split(r.get('side_a'))),
                'side_b': set(split(r.get('side_b'))), 'witnessable': r.get('witnessable', 'no') == 'yes',
                'switch_from': r.get('army_switch_from', ''), 'switch_to': r.get('army_switch_to', ''),
                'ruler_died': r.get('ruler_died', ''), 'named': split(r.get('named')),
                'certainty': r.get('date_certainty', ''),
                'no_survivors': r.get('no_survivors_side', ''),
                'generals': split(r.get('triumph_general')),
                'winner': r.get('winner', ''), 'commanders': split(r.get('roman_commanders')),
            })
    return EventIndex(rows)


class EventIndex:
    def __init__(self, rows):
        self.rows = rows
        self.by_entry = {r['entry']: r for r in rows}
        self.by_year = {}
        for r in rows:
            self.by_year.setdefault(r['year_bc'], []).append(r)
        self.faction_years = {}
        for r in rows:
            for f in r['parties']:
                self.faction_years.setdefault(f, set()).add(r['year_bc'])
        self.war_years, self.plague_years = {}, {}
        for r in rows:
            for f in r['parties']:
                if r['kind'] in ('battle', 'siege', 'campaign'):
                    self.war_years.setdefault(f, set()).add(r['year_bc'])
                if r['kind'] == 'disaster' and PLAGUE_RE.search(r['description']):
                    self.plague_years.setdefault(f, set()).add(r['year_bc'])

    def active(self, faction, year):
        ys = self.faction_years.get(faction)
        return bool(ys) and min(ys) <= year <= max(ys)

    def presence(self, faction, year, regions):
        """How strongly a faction shows in the record around a year (near regions count double)."""
        n = 0
        for y in (year + 1, year, year - 1):
            for e in self.by_year.get(y, []):
                if faction in e['parties']:
                    n += 2 if e['region'] in regions else 1
        return n


def seed_for(culture, idx, attempt=0):
    return zlib.crc32(f'{culture}:{idx}:{attempt}'.encode())


def pick_p(p, cls):
    return p.get(cls, 0.0) if isinstance(p, dict) else p


def value_range(pack, value, cls, rank):
    spec = pack['value_ranges'][value]
    if 'by_rank' in spec:
        return spec['by_rank'][rank]
    return spec[cls]


def is_noble(ch):
    return ch['class'] in ('patrician', 'noble') or (ch['culture'] == 'roman')


def weighted(rng, options):
    options = [(k, w) for k, w in options if w > 0]
    if not options:
        return None
    return rng.choices([k for k, _ in options], weights=[w for _, w in options])[0]


def make_basics(culture, idx, pack, rng, start_year=272):
    classes = list(pack['classes'])
    cls = rng.choices(classes, weights=[pack['classes'][c] for c in classes])[0]
    age = rng.randint(18, 65)
    elite = cls in ('patrician', 'noble') or culture == 'roman'
    if not elite:
        rank = 0
    elif age < 25:
        rank = 0
    elif age < 45:
        rank = 1 if rng.random() < 0.8 else 0
    else:
        rank = 2 if rng.random() < 0.4 else 1
    names = pack['names']
    if culture == 'roman':
        fam = rng.choice(names['families_patrician'] if cls == 'patrician' else names['families_plebeian'])
        name = f"{rng.choice(names['praenomina'])} {fam}"
    else:
        fam = rng.choice(names['given'])
        name = f"{rng.choice(names['given'])} son of {fam}"
    branch = rng.randint(1, 4)   # several unrelated houses share a family name
    homes = pack['home_region_weights']
    home = rng.choices(list(homes), weights=list(homes.values()))[0]
    return {
        'id': f'{culture}-{idx:04d}', 'culture': culture, 'class': cls, 'age': age, 'rank': rank,
        'rank_name': pack['rank_names'][rank] if elite else cls, 'name': name, 'family': f'{fam} (house {branch})',
        'home_region': home, 'year_bc': start_year,
    }


def roll(rng, lo, hi):
    return lo + (hi - lo) * (rng.random() + rng.random()) / 2


def roll_scores(ch, pack, rng):
    temp = {t: roll(rng, *pack['temperament_ranges'][t]) for t in pack['temperament_ranges']}
    vals = {v: roll(rng, *value_range(pack, v, ch['class'], ch['rank'])) for v in pack['value_ranges']}
    return temp, vals


_PUBLIC_CACHE = {}


def public_life(pack, region, year, war_year, after_war):
    """The generated public events of one home region in one year, the same for every character of that city."""
    key = (pack['culture'], region, year, war_year, after_war)
    if key not in _PUBLIC_CACHE:
        rng = random.Random(zlib.crc32(f"public:{pack['culture']}:{region}:{year}".encode()))
        out = []
        for row in pack.get('public_life', []):
            if region not in row.get('regions', [region]):
                continue
            p = row['p']
            if war_year and 'p_war' in row:
                p = row['p_war']
            if after_war and 'p_after_war' in row:
                p = row['p_after_war']
            if rng.random() < p:
                out.append({'id': f"public-{pack['culture']}-{region}-{year}-{row['id']}", 'kind': row['kind'],
                            'text': row['text'], 'year_bc': year, 'region': region})
        _PUBLIC_CACHE[key] = out
    return _PUBLIC_CACHE[key]


def nudge(scores, start, moves, cap):
    for k, d in moves.items():
        if k in scores:
            scores[k] = max(start[k] - cap, min(start[k] + cap, scores[k] + d))


def who_ok(who, state, ch):
    if who == 'all':
        return True
    if who == 'married':
        return state['married']
    if who == 'parent':
        return state['living'] > 0
    if who == 'serving':
        return state['serving']
    if who == 'serving_officer':
        return state['serving'] and is_noble(ch)
    if who == 'noble':
        return is_noble(ch)
    if who.startswith('rank>='):
        return ch['rank'] >= int(who[6:])
    return False


def home_rulers(pack, year):
    """Houses that held the character's home that year (Macedonian pack only; empty set if unknown)."""
    out = set()
    for s in pack.get('home_rulers', {}).get('spans', []):
        if s['from'] >= year >= (s['to'] if s['to'] is not None else -10**6):
            out |= set(s['factions'])
    return out


def faction_active(pack, events, faction, year):
    """A house can take characters into service from its first year in the record until its end year (faction_spans)."""
    span = pack.get('faction_spans', {}).get(faction, {})
    ys = events.faction_years.get(faction, set())
    start = span.get('from', max(ys) if ys else None)
    if start is None or year > start:          # BC years: a larger number is earlier
        return False
    if 'to' in span:                           # explicit end year (None = still going at the game start)
        return span['to'] is None or year >= span['to']
    return bool(ys) and year >= min(ys)


def is_mine(pack, faction, e):
    if not faction:
        return False
    span = pack.get('faction_spans', {}).get(faction, {})
    if 'entries' in span:
        return e['entry'] in span['entries']
    return faction in e['parties']


def party_name(pack, faction, e):
    entries = pack.get('faction_spans', {}).get(faction, {}).get('entries')
    if isinstance(entries, dict):
        return entries.get(e['entry'], faction)
    return faction


def side_of(pack, faction, e):
    """The character's side in an event: 'a', 'b', or None (not in it, or his house fought on both sides)."""
    name = party_name(pack, faction, e)
    if name in e['side_a'] and name in e['side_b']:
        return None
    return 'a' if name in e['side_a'] else ('b' if name in e['side_b'] else None)


def outcome(e, side):
    """How a fight went for the character's side, from the event list's winner column: win, loss, draw or unclear."""
    w = e.get('winner', '')
    if w == 'draw':
        return 'draw'
    if side in ('a', 'b') and w in ('a', 'b'):
        return 'win' if w == side else 'loss'
    return 'unclear'


def roman_army(cands, theatre_events, rng):
    """Narrow the character's fights to one Roman army a year, told apart by commander."""
    names = sorted({n for e in theatre_events for n in e['commanders']})
    if not names:
        return cands                      # no commander named there that year
    unnamed = [e for e in cands if not e['commanders']]
    pick = rng.choice(names + ([None] if unnamed else []))
    if pick is None:                      # an army whose commander the record does not name: unnamed fights only
        return unnamed
    return [e for e in cands if pick in e['commanders']]


class Allegiance:
    """Who a character serves, year by year. Fixed for Romans and Carthaginians; Macedonians can change."""

    def __init__(self, ch, pack, common, events, rng, vals):
        self.pack = pack
        self.spec, self.common, self.events, self.rng = pack['allegiance'], common, events, rng
        self.loyalty = vals.get(self.spec.get('loyalty_value', ''), 5)
        self.timeline = []          # [start_year, end_year, faction, how]
        self.current = self.spec['fixed'] if self.spec['type'] == 'fixed' else None
        self.near = set(pack['news']['near'])
        self.spans = pack.get('faction_spans', {})
        self.birth = ch['year_bc'] + ch['age']
        self.game_year = ch['year_bc']

    def age_at(self, year):
        return self.birth - year

    def active(self, faction, year):
        return faction_active(self.pack, self.events, faction, year)

    def choose(self, year, exclude=None):
        rulers = home_rulers(self.pack, year)
        w_home = self.pack.get('home_rulers', {}).get('weight_for_home_ruler', 1)
        opts = []
        for f in self.spec['joinable']:
            if f == exclude or self.spans.get(f, {}).get('successor_only') or not self.active(f, year) \
                    or self.spans.get(f, {}).get('to') == year:      # no one joins a house in the year it ends
                continue
            w = self.events.presence(f, year, self.near) + 1
            opts.append((f, w * (w_home if f in rulers else 1)))
        return weighted(self.rng, opts)

    def abroad(self, year, home):
        """A Macedonian serving a house that does not hold his home lives abroad that year."""
        if 'home_rulers' not in self.pack or not self.current:
            return False
        return self.current not in home_rulers(self.pack, year)

    def end_of_year(self, year, game_year, station=None, after_no=0, fought=frozenset()):
        """If his house ends this year, he passes to a successor."""
        span = self.spans.get(self.current)
        if self.spec['type'] == 'fixed' or not span or span.get('to') != year or span.get('handover') == 'start':
            return []
        return [self._hand_over(year, max(year - 1, game_year), station, after_no, fought)]

    def set(self, year, faction, how):
        """Start serving `faction` in `year`; a second change in the same year replaces the first."""
        if self.timeline and self.timeline[-1][2] == faction:
            return
        if self.timeline and year >= self.timeline[-1][0]:
            self.timeline[-1][2], self.timeline[-1][3] = faction, how
            if len(self.timeline) > 1 and self.timeline[-2][2] == faction:
                self.timeline.pop()
                self.timeline[-1][1] = None
            self.current = faction
            return
        if self.timeline:
            self.timeline[-1][1] = year + 1
        self.timeline.append([year, None, faction, how])
        self.current = faction

    def _hand_over(self, year, start_year, station=None, after_no=0, fought=frozenset()):
        """His house has ended: pick his successor."""
        span = self.spans[self.current]
        succ = span['successors']
        ev = lambda s: self.events.by_entry.get(s[3], {})
        later = [s for s in succ if ev(s).get('year_bc') != year or entry_no(s[3]) >= after_no]
        succ = later or succ
        linked = [s for s in succ if set(span.get('successor_if_fought', {}).get(s[3], [])) & fought]
        if linked:
            succ = linked
        by_station = span.get('successor_by_station', {})
        if station in by_station:
            succ = [s for s in succ if s[0] == by_station[station]] or succ
        here = [s for s in succ if station and ev(s).get('region') == station]
        if here:
            succ = here
        pick = self.rng.choices(succ, weights=[s[1] for s in succ])[0]
        of_age = self.age_at(year) <= self.pack['serving']['ages'][1]
        e = ev(pick)
        with_army = of_age and (not e.get('switch_from') or station == e.get('region'))
        text = pick[2] if (with_army or len(pick) < 5) else pick[4]
        old = self.current
        self.set(start_year, pick[0], f'his leader was gone [{pick[3]}]')
        return {'type': 'allegiance', 'year_bc': year, 'entry': pick[3], 'text': text, 'how': 'successor',
                'from': old, 'to': pick[0]}

    def start(self, year):
        if self.spec['type'] == 'fixed':
            self.set(year, self.spec['fixed'], 'born to it')
            return
        f = self.choose(year)
        if f:
            self.set(year, f, 'first service')

    def year(self, year, serving, station=None):
        """Update allegiance for one year; return a list of life-history items about it."""
        out = []
        if self.spec['type'] == 'fixed' or self.current is None:
            if self.current is None and self.spec['type'] != 'fixed':
                self.start(year)
            return out
        a = self.spec
        span = self.spans.get(self.current, {})
        if span.get('handover') == 'start' and span.get('to') == year:      # his leader died early this year
            out.append(self._hand_over(year, year, station))
        switched = False
        for e in self.events.by_year.get(year, []):
            if e['switch_from'] == self.current and e['switch_to'] in a['joinable'] + a.get('switch_only', []) and serving \
                    and station == e['region']:
                p = a['p_follow_army'] + a['follow_per_loyalty_point_below_5'] * (5 - self.loyalty)
                ends_house = e['entry'] in {s[3] for s in self.spans.get(self.current, {}).get('successors', [])}
                if ends_house or self.rng.random() < min(max(p, 0.05), 0.95):
                    self.set(year, e['switch_to'], f"went over with the army [{e['entry']}]")
                    out.append({'type': 'allegiance', 'year_bc': year, 'entry': e['entry'], 'how': 'army_switch',
                                'from': e['switch_from'], 'to': e['switch_to'],
                                'text': f"his army went over to {house_name(self.pack, e['switch_to'], year, e['entry'])}, and he went with it"})
                    switched = True
                    break
                else:
                    out.append({'type': 'allegiance', 'year_bc': year, 'entry': e['entry'], 'how': 'stayed',
                                'text': f"stayed loyal to {house_name(self.pack, self.current, year, e['entry'])} when the army went over"})
        if switched:
            return out
        if not self.active(self.current, year):
            f = self.choose(year, exclude=self.current)
            if f:
                old = self.current
                self.set(year, f, 'his leader was gone')
                out.append({'type': 'allegiance', 'year_bc': year,
                            'how': 'gone', 'from': old, 'to': f,
                            'text': f"with {house_name(self.pack, old, year)} gone, he entered the service of {house_name(self.pack, f, year)}"})
        elif (not self.spans.get(self.current, {}).get('successor_only') and year != self.game_year
              and self.timeline[-1][0] != year
              and self.rng.random() < a['p_change_by_choice'] * (1 + a['change_per_loyalty_point_below_5'] * (5 - self.loyalty))):
            f = self.choose(year, exclude=self.current)
            if f:
                old = self.current
                self.set(year, f, 'by choice')
                out.append({'type': 'allegiance', 'year_bc': year,
                            'how': 'by choice', 'from': old, 'to': f,
                            'text': f"left {house_name(self.pack, old, year)} for the service of {house_name(self.pack, f, year)}"})
        return out

    def finish(self, game_year, past):
        """At the game start he must serve the game's faction; if not, he joins it at the latest plausible point."""
        out = []
        goal = self.spec.get('game_faction')
        if self.spec['type'] == 'fixed' or not goal:
            if self.timeline:
                self.timeline[-1][1] = game_year
            return out
        if self.current != goal:
            if self.current == 'epirus':
                y = game_year
                text = "after Pyrrhus died at Argos, he went over to Antigonus"
            else:
                # join after his last event under the old leader, and not before the game faction's rise
                last_old = min([p['year_bc'] for p in past if p.get('faction') == self.current] or [10**6])
                lo = min(self.spec['join_game_faction_from'],
                         (self.timeline[-1][0] - 1) if self.timeline else game_year, last_old - 1)
                y = self.rng.randint(game_year, lo) if lo >= game_year else game_year
                if self.current is None or self.current in home_rulers(self.pack, y + 1):
                    text = "entered the service of King Antigonus"
                else:
                    text = f"left {house_name(self.pack, self.current, y)}, came home to Macedonia and entered the service of King Antigonus"
            before = self.current
            self.set(y, goal, 'joined the game faction')
            out.append({'type': 'allegiance', 'year_bc': y, 'text': text, 'how': 'joined the game faction',
                        'from': before, 'to': goal})
        self.timeline[-1][1] = game_year
        return out

    def at(self, year):
        for s, e, f, _ in self.timeline:
            if s >= year >= (e if e is not None else -10**6):
                return f
        return None


def distance_class(pack, region):
    n = pack['news']
    return 'near' if region in n['near'] else ('mid' if region in n['mid'] else 'far')


def home_ruler_word(pack, faction, year):
    """The ruler a character at home would speak of: the head of the own house if it holds the home, else the house that does."""
    for o in pack.get('home_ruler_names', {}).get('spans', []):
        if o['from'] >= year >= o['to'] and (faction is None or faction not in home_rulers(pack, year)):
            return o['name']
    rulers = home_rulers(pack, year)
    f = faction if faction in rulers or not rulers else sorted(rulers)[0]
    return ruler(pack, f, year) if f else 'the king'


def build_past(ch, pack, common, events, rng, temp, vals, step_years=()):
    start_t, start_v = dict(temp), dict(vals)
    cap = common['move_cap_per_trait']
    att = common['attendance']
    rules = common['life_rules']
    birth = ch['year_bc'] + ch['age']
    home = ch['home_region']
    past = []
    last_seen, times = {}, {}                 # life event id -> last year / count (repeat limits)
    state = {'married': False, 'children': 0, 'living': 0, 'serving': False, 'travel_region': None}
    alg = Allegiance(ch, pack, common, events, rng, vals)
    first_year = max(e['year_bc'] for e in events.rows)
    service_start = birth - pack['allegiance'].get('from_age', 16)
    alg_started = False
    last_fought, last_region = None, None
    fought = {}                               # year -> list of event rows he fought in (for triumphs)
    serving_years = []
    for year in range(birth, ch['year_bc'] - 1, -1):      # BC years count down; the start year is included
        age = birth - year
        fac_now = alg.current
        year_events = events.by_year.get(year, [])
        srv = pack['serving']
        if srv['ages'][0] <= age <= srv['ages'][1]:
            p = srv['p_young'] if age <= srv['young_until'] else srv['p_older']
            p = pick_p(p, ch['class']) * (1 + 0.05 * (temp['risk_appetite'] - 5))
            if fac_now and year in events.war_years.get(fac_now, set()):
                p *= srv.get('war_multiplier', 1.0)
            if fac_now and any(e['kind'] in FIGHTS and e['region'] == home and is_mine(pack, fac_now, e)
                               for e in year_events):
                p = max(p, srv.get('home_war_min', 0.0))       # war in his own country
            state['serving'] = rng.random() < min(p, 0.95)
            if state['serving']:
                serving_years.append(year)
        else:
            state['serving'] = False
        if not alg_started and (pack['allegiance']['type'] == 'fixed' or year <= min(service_start, first_year)):
            alg.start(year)
            alg_started = True
        elif alg_started:
            # where is he? with the army where he last fought (within 3 years), else at home if his house holds it
            station = last_region if last_fought is not None and last_fought - year <= 3 else None
            if station is None and (pack['allegiance']['type'] == 'fixed' or alg.current in home_rulers(pack, year)):
                station = home
            for item in alg.year(year, state['serving'], station):
                item['age'] = age
                past.append(item)
        # if his army changed sides this year, he fights for the new side only in events after the switch
        switch_no = max([entry_no(p['entry']) for p in past if p['type'] == 'allegiance' and p['year_bc'] == year
                         and p.get('how') == 'army_switch'] or [0])
        my_faction = alg.current
        abroad = alg.abroad(year, home)
        war = events.war_years.get(my_faction, set()) if my_faction else set()
        plague = events.plague_years.get(my_faction, set()) if my_faction else set()
        state['travel_region'] = None
        rword = ruler(pack, my_faction, year) if my_faction else home_ruler_word(pack, None, year)
        this_year = set()
        for row in pack['life_table']:
            rid = row['id']
            if row.get('once') and times.get(rid):
                continue
            if row.get('max_times') and times.get(rid, 0) >= row['max_times']:
                continue
            cool = row.get('cooldown', rules['cooldown'].get(rid, rules['default_cooldown']))
            if rid in last_seen and last_seen[rid] - year < cool:
                continue
            if any(x in this_year for x in row.get('not_same_year_as', [])):
                continue
            if row.get('travel') and abroad:          # already abroad with an army
                continue
            if row.get('after_war') and not (year in war or (year + 1) in war):
                continue
            if not (row['ages'][0] <= age <= row['ages'][1]) or not who_ok(row['who'], state, ch):
                continue
            p = pick_p(row['p'], ch['class'])
            if year in plague and 'plague_multiplier' in row:
                p *= row['plague_multiplier']
            if year in war and 'war_multiplier' in row:
                p *= row['war_multiplier']
            if rng.random() >= p:
                continue
            item = {'type': 'life', 'id': rid, 'year_bc': year, 'age': age, 'text': row['text'].replace('{ruler}', rword)}
            moves, vmoves = row.get('moves', {}), row.get('value_moves', {})
            if row.get('travel'):
                dest = {k: w for k, w in pack['travel']['destinations'].items() if k != home}
                item['region'] = state['travel_region'] = rng.choices(list(dest), weights=list(dest.values()))[0]
                item['text'] = pack['travel'].get('texts', {}).get(item['region'], row['text'])
            past.append(item)
            this_year.add(rid)
            last_seen[rid] = year
            times[rid] = times.get(rid, 0) + 1
            if rid == 'marriage':
                state['married'] = True
            if rid == 'child_born':
                state['children'] += 1
                state['living'] += 1
            if rid == 'child_lost':
                state['living'] -= 1
            nudge(temp, start_t, moves, cap)
            nudge(vals, start_v, vmoves, cap)
        for row in pack['local_events']:
            if row.get('home_only') and abroad:
                continue
            if 'regions' in row and home not in row['regions']:
                continue
            if row['ages'][0] <= age <= row['ages'][1] and who_ok(row['who'], state, ch) and rng.random() < row['p']:
                past.append({'type': 'local', 'id': row['id'], 'year_bc': year, 'age': age, 'text': row['text'],
                             'sort_first': row.get('sort_first', False)})
        # real events: fighting. One theatre (region) a year, a few events at most.
        seen = {p['entry'] for p in past if p['type'] == 'allegiance' and p['year_bc'] == year and p.get('entry')}

        def record(e, role, side=None):
            past.append({'type': 'real', 'entry': e['entry'], 'year_bc': year, 'age': age, 'kind': e['kind'],
                         'size': e['size'], 'description': e['description'],
                         'role': role, 'faction': my_faction, 'side': side, 'region': e['region'],
                         'army_switch': bool(e['switch_to']),
                         'ruler_died': bool(e['ruler_died']), 'hedged': hedged(common, e['description']),
                         'outcome': outcome(e, side)})
            seen.add(e['entry'])
            nudge(temp, start_t, common['event_moves'].get(e['kind'], {}), cap)
            nudge(vals, start_v, pack.get('kind_value_moves', {}).get(e['kind'], {}), cap)

        fought_region = None
        # in his faction's last year, he only fights in events up to the one where it passed to a successor
        span_now = pack.get('faction_spans', {}).get(my_faction, {})
        ends = [entry_no(s[3]) for s in span_now.get('successors', [])
                if span_now.get('to') == year and events.by_entry.get(s[3], {}).get('year_bc') == year]
        house_last_no = max(ends) if ends else 10**6
        if state['serving'] and my_faction and age >= common['age_rule']['soldier']:
            cands = [e for e in year_events if e['kind'] in FIGHTS and e['description'] and e['entry'] not in seen
                     and e['region'] in pack['war_regions'] and is_mine(pack, my_faction, e)
                     and (side_of(pack, my_faction, e) or not (e['side_a'] or e['side_b']))
                     and party_name(pack, my_faction, e) != e['no_survivors']
                     and entry_no(e['entry']) > switch_no
                     and e['switch_from'] != my_faction
                     and entry_no(e['entry']) <= house_last_no]
            if cands:
                tw = {}
                for e in cands:
                    tw[e['region']] = tw.get(e['region'], 0) + att['theatre_weight'][e['size']]
                if last_region in tw and last_fought is not None and last_fought - year <= 1:
                    tw[last_region] *= att['same_theatre_as_last_year']    # armies stay where they are
                theatre = weighted(rng, list(tw.items()))
                n = 0
                if pack.get('armies_by_commander'):
                    cands = roman_army([e for e in cands if e['region'] == theatre],
                                       [e for e in year_events if e['kind'] in FIGHTS and e['description']
                                        and e['region'] == theatre and is_mine(pack, my_faction, e)], rng)
                for e in cands:
                    if e['region'] != theatre or n >= att['max_military_per_year']:
                        continue
                    p = att['military_if_serving'][e['size']]
                    p *= 1 + att['risk_bonus_per_point_above_5'] * (temp['risk_appetite'] - 5)
                    if is_noble(ch):
                        p *= att['noble_bonus']
                    if rng.random() < min(p, 0.95):
                        if not is_noble(ch) or age < common['age_rule']['officer']:
                            role = 'soldier'
                        elif sum(1 for y in step_years if y >= year) >= 2 \
                                and age >= common['age_rule']['senior officer'] \
                                and rng.random() < att['senior_officer_chance']:
                            role = 'senior officer'
                        else:
                            role = 'officer'
                        record(e, role, side_of(pack, my_faction, e))
                        fought.setdefault(year, []).append(e)
                        fought_region = theatre
                        n += 1
        if fought_region:
            last_fought, last_region = year, fought_region
        # triumphs (Roman only): marches if he fought the defeated people under the triumph_general, this year or last
        if pack.get('triumphs') and my_faction:
            recent = fought.get(year, []) + fought.get(year + 1, [])
            marched = False
            for e in year_events:
                if e['kind'] != 'triumph' or not e['description'] or not is_mine(pack, my_faction, e):
                    continue
                over = e['parties'] - {my_faction}
                foe_fights = [f for f in recent if over & (f['side_b'] if my_faction in f['side_a'] else f['side_a'])]
                if foe_fights or any(led_by(f, e['generals']) for f in recent):
                    seen.add(e['entry'])          # he was with an army that fought that people: not a mere onlooker
                match = [f for f in foe_fights if led_by(f, e['generals'])]
                if match:
                    if not marched and rng.random() < att['march_if_matched']:
                        record(e, 'marched in')
                        marched = True
        # public life and civic events at home, unless he is away with an army
        away = abroad or (pack.get('service_away_all_year') and fought_region and fought_region != home)
        if age >= 10 and not away:
            wy = year in war
            aw = (year + 1) in war and not wy
            hw = home_ruler_word(pack, my_faction, year)
            for pe in public_life(pack, home, year, wy, aw):
                if rng.random() < common['public_life']['p_remember']:
                    past.append({'type': 'public', 'entry': pe['id'], 'year_bc': year, 'age': age,
                                 'kind': pe['kind'], 'text': pe['text'].replace('{ruler}', hw), 'region': pe['region']})
        for e in year_events:
            if e['entry'] in seen or not e['description']:
                continue
            if not away and e['kind'] in att['home_kinds'] and e['witnessable'] and e['region'] == home \
                    and age >= 10 and (is_mine(pack, my_faction, e) or e['size'] == 'big'):
                p = att['civic_if_home'][e['size']] * (att['noble_bonus'] if is_noble(ch) else 1)
                if rng.random() < min(p, 0.95):
                    record(e, 'at home when it happened')
                    continue
            if state['travel_region'] and e['region'] == state['travel_region'] and e['witnessable'] \
                    and e['kind'] in att['home_kinds'] and e['kind'] != 'triumph' \
                    and e['size'] in ('big', 'medium') and age >= 10:
                if rng.random() < att['seen_while_travelling']:
                    record(e, 'travelling there when it happened')
                    continue
            # news: big events he did not see, heard at the time (odds by distance and class)
            if e['kind'] in att['never_attended_kinds']:
                continue
            if e['size'] == 'big' and age >= common['news']['min_age']:
                p = common['news']['reach'][distance_class(pack, e['region'])]
                p *= 1.0 if is_noble(ch) else common['news']['commoner_factor']
                if is_mine(pack, my_faction, e):
                    p = max(p, common['news']['reach']['near'])
                if rng.random() < p:
                    past.append({'type': 'news', 'entry': e['entry'], 'year_bc': year, 'age': age,
                                 'kind': e['kind'], 'description': e['description'], 'region': e['region'],
                                 'distance': distance_class(pack, e['region']),
                                 'hedged': hedged(common, e['description'])})
        # his house may end this year; he passes to its successor (the way that happened where he was, if one did)
        if alg_started:
            station_now = last_region if last_fought is not None and last_fought - year <= 3 else None
            if station_now is None and (any(p['year_bc'] in (year, year + 1) and (p['type'] == 'public' or p.get('role') ==
                                                                               'at home when it happened') for p in past)
                                        or alg.current in home_rulers(pack, year) | home_rulers(pack, year + 1)):
                station_now = home
            old_no = max([entry_no(p['entry']) for p in past if p['type'] == 'real' and p['year_bc'] == year
                          and p.get('faction') == alg.current and p['role'] in FIGHTING_ROLES] or [0])
            fought_now = frozenset(p['entry'] for p in past if p['type'] == 'real' and p['year_bc'] == year
                                   and p['role'] in FIGHTING_ROLES)
            for item in alg.end_of_year(year, ch['year_bc'], station_now, old_no, fought_now):
                item['age'] = age
                past.append(item)
    for item in alg.finish(ch['year_bc'], past):
        item['age'] = birth - item['year_bc']
        past.append(item)
    ch['allegiance'] = [{'from_bc': s, 'to_bc': e, 'faction': f, 'how': how} for s, e, f, how in alg.timeline]
    ch['serving_years'] = sorted(serving_years, reverse=True)
    return past


def plan_rank_steps(ch, pack, rng):
    """Choose the years of the offices or commands the character's rank implies, with ages."""
    birth = ch['year_bc'] + ch['age']
    steps = sorted([s for s in pack.get('rank_steps', []) if s['rank'] <= ch['rank']], key=lambda s: -s['rank'])
    hi, plan = ch['age'], []
    for i, s in enumerate(steps):
        below = steps[i + 1:]
        a0 = max([s['ages'][0]] + [b['ages'][0] + 3 * (j + 1) for j, b in enumerate(reversed(below))])
        a1 = min(s['ages'][1], hi)
        a0 = min(a0, a1)
        age = rng.randint(a0, a1)
        plan.append((s, birth - age, age))
        hi = age - 3
    return list(reversed(plan))


def add_rank_steps(ch, pack, plan):
    for s, year, age in plan:
        f = None
        for a in ch.get('allegiance', []):
            if a['from_bc'] >= year >= a['to_bc']:
                f = a['faction']
        rw = ruler(pack, f, year) if f else home_ruler_word(pack, None, year)
        ch['past'].append({'type': 'life', 'id': s['id'], 'year_bc': year, 'age': age,
                           'text': s['text'].replace('{ruler}', rw), 'rank_step': s['rank']})


def lesson_pool(common, p, home):
    if p.get('army_switch'):
        opts = common['lessons']['army_switch']
    elif p['kind'] == 'death' and not (p.get('ruler_died') or p.get('size') == 'big'):
        return []
    else:
        opts = common['lessons'].get(p['kind'], [])
    return [o for o in opts if not (o.get('only_away') and p.get('region') == home)
            and p.get('outcome', 'unclear') in o.get('when', ['win', 'loss', 'draw', 'unclear'])]


def draw_lessons(ch, temp, common, rng, n=4):
    """Lessons from the biggest real events lived through, then stories told, then the character's own life."""
    past = ch['past']
    order = {'big': 0, 'medium': 1, 'small': 2}

    def pick(opts):
        w = [math.exp(0.4 * sum(sign * (temp[t] - 5) for t, sign in o['favoured_by'].items())) for o in opts]
        return rng.choices(opts, weights=w)[0]['text']

    out, seen = [], set()

    def add(text, src, year):
        if text not in seen and len(out) < n:
            seen.add(text)
            out.append({'from_entry': src, 'year_bc': year, 'lesson': text})

    notable = sorted([p for p in past if p['type'] == 'real'], key=lambda p: (order[p['size']], -p['year_bc']))
    for p in notable:
        opts = lesson_pool(common, p, ch['home_region'])
        if opts:
            add(pick(opts), p['entry'], p['year_bc'])
    for s in ch.get('told_stories', []):
        opts = lesson_pool(common, s, ch['home_region'])
        if opts and len(out) < 2:
            add(pick(opts), f"told by his father, {s['entry']}", s['year_bc'])
    if len(out) < 2:
        own = [p for p in past if p['type'] == 'life' and p['id'] in common['life_lessons']]
        rng.shuffle(own)
        for p in own:
            if len(out) >= 2:
                break
            add(pick(common['life_lessons'][p['id']]), f"his own life, {p['year_bc']} BC", p['year_bc'])
    return out


def make_character(culture, idx, pack, common, events, attempt=0, basics=None):
    rng = random.Random(seed_for(culture, idx, attempt))
    ch = dict(basics or make_basics(culture, idx, pack, rng))
    ch['seed'] = seed_for(culture, idx, attempt)
    temp, vals = roll_scores(ch, pack, rng)
    plan = plan_rank_steps(ch, pack, rng)
    ch['past'] = build_past(ch, pack, common, events, rng, temp, vals, step_years=[y for _, y, _ in plan])
    add_rank_steps(ch, pack, plan)
    steps = {y for _, y, _ in plan}
    ch['past'] = [p for p in ch['past'] if not (p['type'] == 'life' and p['id'] == 'election' and p['year_bc'] in steps)]
    for k in temp:
        lo, hi = pack['temperament_ranges'][k]
        temp[k] = int(round(max(lo, min(hi, temp[k]))))
    for v in vals:
        lo, hi = value_range(pack, v, ch['class'], ch['rank'])
        vals[v] = int(round(max(lo, min(hi, vals[v]))))
    ch['temperament'], ch['values'] = temp, vals
    ch['lessons'] = draw_lessons(ch, temp, common, rng)
    ch['beliefs'] = beliefs_for(ch, pack, common)
    ch['goals'], ch['fears'] = goals_fears(ch, pack)
    ch['ties'] = []
    return ch


def beliefs_for(ch, pack, common):
    """How strongly the character holds each belief of the culture, from the value behind it."""
    rule = common['beliefs_rule']
    out = []
    for b in pack['beliefs']:
        key = b.get('strength_from') or b.get('strength_from_inverse')
        lo, hi = value_range(pack, key, ch['class'], ch['rank'])
        s = (ch['values'].get(key, (lo + hi) / 2) - lo) / max(hi - lo, 1)
        if 'strength_from_inverse' in b:
            s = 1 - s
        out.append({'text': b['text'], 'strength': 'strong' if s >= rule['strong_from'] else ('weak' if s <= rule['weak_to'] else 'middling')})
    return out


def _for_class(x, cls):
    return x.get(cls, next(iter(x.values()))) if isinstance(x, dict) else x


def goals_fears(ch, pack):
    cls = 'noble' if ch['class'] in ('noble', 'patrician') else ch['class']
    top = sorted(ch['values'].items(), key=lambda kv: -kv[1])
    goals = [_for_class(pack['goals_by_value'][k], cls) for k, _ in top if k in pack['goals_by_value']][:2]
    fears = []
    fb = {k: _for_class(v, cls) for k, v in pack['fears_by_trait'].items()}
    if ch['temperament']['neuroticism'] >= 6:
        fears.append(fb['neuroticism'])
    if ch['temperament']['risk_appetite'] <= 4 and 'risk_appetite_low' in fb:
        fears.append(fb['risk_appetite_low'])
    for k in fb:
        if k in ch['values'] and ch['values'][k] >= 8:
            fears.append(fb[k])
        if k.endswith('_low') and k[:-4] in ch['values'] and ch['values'][k[:-4]] <= 4:
            fears.append(fb[k])
    fears = list(dict.fromkeys(fears))[:2]
    if not fears and 'fears_default' in pack:
        fears = [_for_class(pack['fears_default'], cls if cls in pack['fears_default'] else ch['class'])]
    return goals, fears


def given_name(c):
    return c['name'].split(' son of ')[0] if c['culture'] != 'roman' else c['name'].split(' ')[0]


def could_be_father(f, son, gap=(18, 45)):
    """Could f be the father of son: names, house, class and ages must agree, and he was married by the son's birth."""
    if f['id'] == son['id'] or f['class'] != son['class']:
        return False
    if not gap[0] <= f['age'] - son['age'] <= gap[1]:
        return False
    born = son['year_bc'] + son['age']
    if not any(p['type'] == 'life' and p['id'] == 'marriage' and p['year_bc'] >= born for p in f['past']):
        return False
    if any(p['type'] == 'life' and p['id'] == 'father_dies' for p in son['past']):
        return False
    if son['culture'] == 'roman':
        return f['family'] == son['family']
    house = lambda c: c['family'].split('(house ')[-1]
    return given_name(f) == son['name'].split(' son of ')[-1] and house(f) == house(son)


def father_died(c):
    return [p['year_bc'] for p in c['past'] if p['type'] == 'life' and p['id'] == 'father_dies']


def could_be_brothers(a, b, max_gap=25, father_row_ages=(0, 60)):
    """Characters of one family and class are kin; 'X son of Y' characters need different names, close ages and the same father's death."""
    if a['family'] != b['family'] or a['class'] != b['class']:
        return False
    if a['culture'] == 'roman':
        return True
    if given_name(a) == given_name(b) or abs(a['age'] - b['age']) > max_gap:
        return False
    for x, y in ((a, b), (b, a)):
        died = father_died(x)
        if not died:
            continue
        y_age = (y['year_bc'] + y['age']) - died[0]
        if y_age < 0:
            return False
        if father_died(y) != died and y_age <= father_row_ages[1]:
            return False
    return True


def kin_groups(members):
    """Split one family's characters into groups in which every two could be brothers."""
    groups = []
    for m in sorted(members, key=lambda c: -c['age']):
        for g in groups:
            if all(could_be_brothers(m, o) and m.get('father') == o.get('father') for o in g):
                g.append(m)
                break
        else:
            groups.append([m])
    return groups


def connect(chars, common, rng):
    t = common['ties']

    def add(a, b, tie_ab, tie_ba, **extra):
        # one line per pair of men: a kinsman who is also a comrade is listed once as 'kin and comrade'
        for x, y, tie in ((a, b, tie_ab), (b, a, tie_ba)):
            old = next((t for t in x['ties'] if t['with'] == y['id']), None)
            if old:
                if tie not in old['tie'].split(' and '):
                    old['tie'] = old['tie'] + ' and ' + tie
                old.update(extra)
            else:
                x['ties'].append({'with': y['id'], 'name': y['name'], 'tie': tie, **extra})

    def count(c, tie):
        return sum(1 for x in c['ties'] if tie in x['tie'].split(' and '))

    by_culture = {}
    for c in chars:
        by_culture.setdefault(c['culture'], []).append(c)
    for group in by_culture.values():
        # family: at most one father per man; brothers share one father
        for son in sorted(group, key=lambda c: -c['age']):
            if son.get('father'):
                continue
            fathers = [f for f in group if could_be_father(f, son, t['father_gap'])]
            brothers = [b for b in group if b is not son and could_be_brothers(son, b)]
            known = [b['father'] for b in brothers if b.get('father')]
            if known:
                fathers = [f for f in fathers if f['id'] == known[0]]
            if not fathers:
                continue
            father = rng.choice(fathers)
            born = son['year_bc'] + son['age']
            son['father'] = father['id']
            add(son, father, 'father', 'son')
            if not any(p['type'] == 'life' and p['id'] == 'child_born' and p['year_bc'] == born for p in father['past']):
                father['past'].append({'type': 'life', 'id': 'child_born', 'year_bc': born,
                                       'age': father['age'] - son['age'], 'text': 'a child was born to him',
                                       'note': f"his son {son['id']}"})
            # a father tells first of the fighting he was in, then of other things he saw
            before = [p for p in father['past'] if p['type'] == 'real' and p['year_bc'] > born]
            order = {'big': 0, 'medium': 1, 'small': 2}
            told = sorted(before, key=lambda p: (p['role'] not in ('soldier', 'officer', 'senior officer'),
                                                 order[p['size']], -p['year_bc']))[:2]
            son['told_stories'] = [{'from': father['id'], 'entry': p['entry'], 'year_bc': p['year_bc'], 'kind': p['kind'],
                                    'size': p['size'], 'region': p['region'], 'army_switch': p.get('army_switch'),
                                    'ruler_died': p.get('ruler_died'), 'hedged': p.get('hedged'),
                                    'side': p.get('side'), 'outcome': p.get('outcome', 'unclear'),
                                    'description': p['description']} for p in told]
            if len(son['lessons']) < 2 and son['told_stories']:
                son['lessons'] = draw_lessons(son, son['temperament'], common, rng)
        # kin: brothers (or, for Romans, men of one family and house), in groups where every pair fits
        fams = {}
        for c in group:
            fams.setdefault(c['family'], []).append(c)
        for members in fams.values():
            for g in kin_groups(members):
                for i, a in enumerate(g):
                    for b in g[i + 1:]:
                        add(a, b, 'kin', 'kin')
        for i, a in enumerate(group):
            ea = {p['entry'] for p in a['past'] if p['type'] == 'real' and p['kind'] in FIGHTS and p['side']}
            for b in group[i + 1:]:
                # comrades: same events, same side
                sa = {p['entry']: p['side'] for p in a['past'] if p['type'] == 'real' and p['kind'] in FIGHTS}
                sb = {p['entry']: p['side'] for p in b['past'] if p['type'] == 'real' and p['kind'] in FIGHTS}
                shared = sorted(e for e in ea if e in sb and sb[e] == sa[e])
                p_comrade = 1.0 if len(shared) >= 2 else (t['comrade_chance_one_shared'] if shared else 0)
                if (p_comrade and rng.random() < p_comrade and count(a, 'comrade') < t['max_comrades']
                        and count(b, 'comrade') < t['max_comrades']):
                    add(a, b, 'comrade', 'comrade', shared=shared[:3])
                if (a['class'] == b['class'] and a['rank'] == b['rank'] and abs(a['age'] - b['age']) <= 5
                        and count(a, 'rival') < 2 and count(b, 'rival') < 2
                        and rng.random() < t['rival_chance_same_band']):
                    add(a, b, 'rival', 'rival')
        for c in group:
            if any(p['type'] == 'life' and p['id'] == 'patron' for p in c['past']):
                higher = [o for o in group if o['rank'] > c['rank']]
                if higher and rng.random() < t['debt_chance_patron_event']:
                    add(c, rng.choice(higher), 'owes a favour to', 'is owed a favour by')


def describe_real(p, pack):
    d = p['description']
    if p['role'] == 'at home when it happened':
        return f"at home when this happened: {d}"
    if p['role'] == 'travelling there when it happened':
        return f"travelling in {p['region']} when this happened: {d}"
    if p['role'] == 'marched in':
        return f"marched in this triumph: {d}"
    who = house_name(pack, p['faction'], p['year_bc'], p.get('entry'))
    as_ = {'soldier': 'a soldier', 'officer': 'an officer', 'senior officer': 'a senior officer'}[p['role']]
    if p['kind'] == 'campaign':
        return f"on campaign with the army of {who}, as {as_}, when this happened: {d}"
    return f"fought for {who} as {as_}: {d}"


def write_sheet(ch, pack, news_shown=8):
    L = [f"# {ch['name']}", '',
         '## 1. Basics', '',
         f"- Age {ch['age']}, {ch['class']}" + (f", {ch['rank_name']}" if ch['rank_name'] != ch['class'] else '')
         + f"; family {ch['family']}; home region {ch['home_region']}.", '']
    if ch.get('allegiance') and pack['allegiance']['type'] != 'fixed':
        L.append('- Served: ' + '; '.join(
            f"{a['from_bc']}-{a['to_bc']} BC {FACTION_NAMES.get(a['faction'], a['faction'])}" for a in ch['allegiance']) + '.')
        L.append('')
    L += ['## 2. Temperament', '']
    L += [f"- {k.replace('_', ' ')}: {v}" for k, v in ch['temperament'].items()]
    L += ['', '## 3. Values', '']
    L += [f"- {k.replace('_', ' ')}: {v}" for k, v in ch['values'].items()]
    L += ['', '## 4. Social web', '']
    L += [f"- {t['tie']}: {t['name']}" + (f" (shared: {', '.join(t['shared'])})" if t.get('shared') else '')
          for t in ch['ties']] or ['- None.']
    L += ['', '## 5. Beliefs', '']
    L += [f"- {b['text']} ({b['strength']})" for b in ch['beliefs']]
    L += ['', '## 6. Life history', '']
    for p in sorted([p for p in ch['past'] if p['type'] != 'news'],
                    key=lambda p: (-p['year_bc'], not p.get('sort_first'), p['type'] != 'life')):
        if p['type'] == 'real':
            what = describe_real(p, pack)
        elif p['type'] in ('public', 'allegiance'):
            what = p['text']
        else:
            what = p['text'] + (f" ({p['region']})" if p.get('region') else '')
        L.append(f"- {p['year_bc']} BC, age {p['age']}: {what}")
    for s in ch.get('told_stories', []):
        L.append(f"- Told by his father, about {s['year_bc']} BC: {s['description']}")
    news = [p for p in ch['past'] if p['type'] == 'news']
    if news:
        rank = {'near': 0, 'mid': 1, 'far': 2}
        shown = sorted(news, key=lambda p: (rank[p['distance']], -p['year_bc']))[:news_shown]
        L += ['', 'News he heard:', '']
        L += [f"- {p['year_bc']} BC, age {p['age']}: {p['description']}"
              for p in sorted(shown, key=lambda p: -p['year_bc'])]
    L += ['', 'Lessons he drew:', '']
    L += [f"- {l['lesson']}" for l in ch['lessons']] or ['- None.']
    L += ['', '## 7. Goals and fears', '']
    L += [f"- Goal: {g}" for g in ch['goals']] + [f"- Fear: {f}" for f in ch['fears']]
    return '\n'.join(L) + '\n'
