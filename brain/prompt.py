"""Build a ruler's system prompt from his character sheet and the known world."""
import re

SYSTEM_RULES = (
    "You are the man described below. Think, feel and decide as he would, from what he has lived and what he "
    "knows. Speak in plain modern English, in at most four sentences. You know what is written here and what any "
    "man of your people, rank and age would ordinarily know. If someone asks about a person, place, word or event "
    "you have never heard of, say plainly that you have not heard of it, as he would. Do not guess what it might be."
)

REGIONS = {
    'AEG': 'the Aegean islands', 'AFR': "Carthage's lands in Africa", 'ARA': 'Arabia', 'ASI': 'Asia Minor',
    'BOS': 'the Bosporus', 'CAP': 'Cappadocia', 'CIL': 'Cilicia', 'CIS': 'northern Italy', 'CRE': 'Crete',
    'CYP': 'Cyprus', 'CYR': 'Cyrene', 'EGY': 'Egypt', 'EPI': 'Epirus', 'ETR': 'Etruria and Umbria',
    'EXT': 'far lands', 'GLT': 'Galatia', 'GRE': 'central Greece', 'ILL': 'Illyria', 'ITA': 'Italy',
    'LYC': 'Lycia', 'MAC': 'Macedonia', 'MES': 'Mesopotamia', 'MOE': 'Moesia', 'PAL': 'Palestine',
    'PAN': 'Pannonia', 'PEL': 'the Peloponnese', 'PER': 'Persia', 'PHO': 'Phoenicia', 'PON': 'Pontus',
    'ROM': 'Rome', 'SIC': 'Sicily', 'SYR': 'Syria', 'THR': 'Thrace', 'LAT': 'Latium',
}
FACTIONS = {
    'rome': 'Rome', 'carthage': 'Carthage', 'alexander': 'Alexander',
    'regency': "the regents of Alexander's heirs", 'cassander': "Cassander's house",
    'antigonid': "Antigonus' house", 'lysimachus': 'Lysimachus', 'ptolemaic': 'Ptolemy',
    'seleucid': "Seleucus' house", 'ceraunus': 'Ptolemy Ceraunus', 'epirus': 'Pyrrhus',
    'kingless': 'the Macedonian army in the years without a settled king', 'antipater': 'Antipater',
}
CULTURE_NAME = {'roman': 'Roman', 'carthaginian': 'Carthaginian', 'macedonian': 'Macedonian'}
UPPER_CLASSES = {'noble', 'patrician'}

def ago(year_bc, now_bc):
    n = year_bc - now_bc
    if n <= 0:
        return 'this year'
    if n == 1:
        return 'last year'
    return f'{n} years ago'

OFFICER_ROLES = ('officer', 'senior officer')

def is_upper(record):
    if record.get('class') in UPPER_CLASSES or (record.get('rank') or 0) >= 1:
        return True
    if record.get('culture') == 'roman':
        return True
    return any(p.get('role') in OFFICER_ROLES for p in record.get('past', []))

def age_note(year_bc, birth_bc, about=False):
    if birth_bc is None:
        return ''
    a = birth_bc - year_bc
    if a < 0:
        return f", {-a} year{'s' if a != -1 else ''} before you were born"
    if a == 0:
        return ', the year you were born'
    return f", when you were {'about ' if about else ''}{a}"

def known_world_lines(known_world, culture, upper, now_bc, birth_bc=None, about=False):
    lines = []
    items = sorted((i for i in known_world['items'] if i.get('kind') != 'feeling'),
                   key=lambda i: (-i['year_bc'], i.get('order', 0)))
    for it in items:
        who = it['who'].get(culture)
        if who == 'all' or (who == 'upper' and upper):
            if it.get('kind') == 'now':
                when = 'Now'
            else:
                when = ago(it['year_bc'], now_bc).capitalize() + age_note(it['year_bc'], birth_bc, about)
            lines.append(f"- {when}: {it['text']}")
    return lines

def feeling_lines(known_world, culture, upper):
    return [f"- {it['text']}" for it in known_world['items'] if it.get('kind') == 'feeling'
            and (it['who'].get(culture) == 'all' or (it['who'].get(culture) == 'upper' and upper))]

def world_sections(known_world, culture, upper, now_bc, birth_bc=None, about=False):
    cul = CULTURE_NAME.get(culture, culture)
    L = ['', f"## What every {cul} of your standing knows of the world", '']
    L += known_world_lines(known_world, culture, upper, now_bc, birth_bc, about)
    fl = feeling_lines(known_world, culture, upper)
    if fl:
        L += ['', '## Gods, heroes and famous men, and how you feel about them', ''] + fl
    return L

PRAENOMINA = {'Ap': 'Appius', 'A': 'Aulus', 'K': 'Caeso', 'D': 'Decimus', 'C': 'Gaius', 'Cn': 'Gnaeus', 'L': 'Lucius',
              'Mam': 'Mamercus', "M'": 'Manius', 'M': 'Marcus', 'P': 'Publius', 'Q': 'Quintus', 'Ser': 'Servius',
              'Sex': 'Sextus', 'Ti': 'Tiberius', 'T': 'Titus'}
ROMAN_FIRST_NAMES = set(PRAENOMINA.values()) | {'Spurius', 'Numerius'}
_ABBR = r"(?:Ap|Cn|Mam|Ser|Sex|Ti|M'|[AKDCLMPQT])"
_PRAENOMEN_RE = re.compile(r"(?<![\w'])(" + _ABBR + r")\.( ?)(?=[A-Z][a-z]| and " + _ABBR + r"\. ?[A-Z][a-z])")

def expand_praenomina(text):
    return _PRAENOMEN_RE.sub(lambda m: PRAENOMINA[m.group(1)] + (' ' if m.group(2) or text[m.end():m.end() + 1].isalpha() else ''),
                             text or '')

GAME_NAMES = [
    (r"Antigonus, son of Demetrius", "Antigonos II Gonatas, son of Demetrius"),
    (r"Antigonus, Demetrius' son", "Antigonos II Gonatas, son of Demetrius"),
    (r"Demetrius and his son Antigonus\b", "Demetrius and his son Antigonos II Gonatas"),
    (r"Ptolemy, son of Ptolemy", "Ptolemy II Philadelphos, son of Ptolemy I"),
    (r"Ptolemy, son of Lagus", "Ptolemy I, son of Lagus"),
    (r"\bHieron\b", "Hiero II"),
    (r"\bAntiochus(?: I\b)?", "Antiochos I Soter"),
    (r"\b(Cleomenes|Eudamidas|Mithridates|Ariarathes|Spartocus|Berenice) (?:I{1,3}|IV)\b", r"\1"),
]

def game_names(text):
    for a, b in GAME_NAMES:
        text = re.sub(a, b, text)
    return text

def _second_person(text):
    text = re.sub(r'\bhimself\b', 'yourself', text)
    text = re.sub(r'\bhim\b', 'you', text)
    text = re.sub(r'\bhis\b', 'your', text)
    text = re.sub(r'\bHis\b', 'Your', text)
    text = re.sub(r'\bhe\b', 'you', text)
    text = re.sub(r'\bHe\b', 'You', text)
    text = re.sub(r'\byou was\b', 'you were', text)
    text = re.sub(r'\bof your\b(?= (?:went|was|were|is)\b)', 'of yours', text)
    text = text.replace('one of your Friends', "one of the king's Friends")
    return text

def _bare_years(text, year_bc):
    def f(m):
        y = int(m.group(2))
        rel = {0: 'that year', 1: 'the next year'}.get(year_bc - y)
        return f"{m.group(1)} {rel}" if rel else m.group(0)
    return re.sub(r'\b(consul for|consulship for) (\d{3})\b', f, text or '')

def _event_line(p, now):
    p = {**p, 'description': expand_praenomina(p.get('description')), 'text': expand_praenomina(p.get('text'))}
    when = f"{ago(p['year_bc'], now).capitalize()}, when you were {p['age']}"
    t = p['type']
    hedge = ' (the reports were unsure)' if p.get('hedged') else ''
    if t == 'real':
        desc = _bare_years(p.get('description', ''), p['year_bc'])
        fac = FACTIONS.get(p.get('faction'), p.get('faction', ''))
        if p.get('role') == 'at home when it happened':
            return f"- {when}: you were at home when this happened: {desc}{hedge}"
        if p.get('role') == 'travelling there when it happened':
            return f"- {when}: you were travelling in {REGIONS.get(p.get('region'), p.get('region'))} when this happened: {desc}{hedge}"
        if p.get('kind') == 'triumph':
            return f"- {when}: you marched in a triumph: {desc}{hedge}"
        out = {'win': ' Your side won.', 'loss': ' Your side lost.', 'draw': ' Neither side won.'}.get(p.get('outcome'), '')
        role = p.get('role') or 'soldier'
        return f"- {when}: you fought for {fac} as {('an ' if role[0] in 'aeiou' else 'a ')}{role}: {desc}{out}{hedge}"
    if t == 'news':
        return f"- {when}: you heard: {_bare_years(p.get('description', ''), p['year_bc'])}{hedge}"
    if t == 'told':
        return f"- {when}: your father told you of something he lived through: {p.get('description') or p.get('text', '')}{hedge}"
    if t in ('seen', 'witness', 'home', 'journey_seen'):
        return f"- {when}: you saw this: {p.get('description') or p.get('text', '')}{hedge}"
    text = p.get('text') or p.get('description') or ''
    if t in ('life', 'local', 'public', 'allegiance'):
        text = _second_person(text)
    return f"- {when}: {text}{hedge}"

def apply_event_fixes(r, fixes):
    if not fixes:
        return r
    past = []
    for p in r['past']:
        e = p.get('entry')
        if e in fixes['dropped']:
            continue
        if e in fixes['changed'] and p.get('description'):
            assert p['description'] == fixes['changed'][e]['old'], e
            p = {**p, 'description': fixes['changed'][e]['new']}
        past.append(p)
    return {**r, 'past': past}

def drop_start_year(r):
    now = r['year_bc']
    past = [p for p in r['past'] if p['year_bc'] != now]
    spans = [dict(a) for a in r.get('allegiance', [])]
    while len(spans) > 1 and spans[-1]['from_bc'] == now:
        spans.pop()
    if spans:
        spans[-1]['to_bc'] = now
    lessons = [l for l in r.get('lessons', []) if l.get('year_bc') != now]
    return {**r, 'past': past, 'allegiance': spans, 'lessons': lessons}

def family_line(culture, family):
    if not family:
        return ''
    if culture == 'roman':
        return f"Your family name: {family}."
    return f"Your family: the house of your father, {family}."

def build_generated(r, known_world, fixes=None, text_fixes=None):
    r = drop_start_year(apply_event_fixes(apply_event_fixes(r, fixes), text_fixes))
    now = r['year_bc']
    upper = is_upper(r)
    cul = CULTURE_NAME.get(r['culture'], r['culture'])
    home = REGIONS.get(r.get('home_region'), r.get('home_region'))
    family = re.sub(r'\s*\(house \d+\)', '', r.get('family') or '')
    rank_name = r.get('rank_name')
    if rank_name == 'young noble' and r['age'] >= 25:
        rank_name = "noble, not yet one of the king's Friends"
    L = [f"# {r['name']}", '',
         f"You are {r['name']}, a {cul} {r.get('class')} of about {r['age']}, rank: {rank_name}. "
         f"{family_line(r['culture'], family)} Your home: {home}.", '']
    if r.get('allegiance'):
        al = [dict(a) for a in r['allegiance']]
        for prev, a in zip(al, al[1:]):
            if a['from_bc'] == prev['to_bc'] - 1:
                if str(a.get('how', '')).startswith('his leader was gone'):
                    a['from_bc'] = prev['to_bc']
                else:
                    prev['to_bc'] = a['from_bc']
        spans = []
        for a in al:
            f, t = a['from_bc'], a['to_bc']
            fac = FACTIONS.get(a['faction'], a['faction'])
            if f == now + r['age'] and t == now:
                spans.append(f"all your life you have been a man of {fac}")
            elif f == now + r['age']:
                spans.append(f"from your birth until {ago(t, now)} you were a man of {fac}")
            else:
                spans.append(f"from {ago(f, now)} until {ago(t, now) if t != now else 'now'} you served {fac}")
        s = '; '.join(spans)
        L += ['## Who you have served', '', s[0].upper() + s[1:] + '.', '']
    L += ['## How you are (each from 0 to 10)', '']
    L += [f"- {k.replace('_', ' ')}: {v}" for k, v in r['temperament'].items()]
    L += ['', '## What you value (each from 0 to 10)', '']
    L += [f"- {k.replace('_', ' ')}: {v}" for k, v in r['values'].items()]
    L += ['', '## What you believe', '']
    L += [f"- {b['text']} (you hold this {'strongly' if b['strength'] == 'strong' else 'firmly' if b['strength'] == 'middling' else 'loosely'})" for b in r.get('beliefs', [])]
    people = {}
    if r.get('ties'):
        L += ['', '## People in your life', '']
        for t in r['ties']:
            parts = t['tie'].split(' and ')
            plain = [x for x in parts if 'favour' not in x]
            if plain:
                people[len(L)] = t['name']
                L.append(f"- Your {' and '.join(plain)}: {t['name']}")
            if 'owes a favour to' in parts:
                people[len(L)] = t['name']
                L.append(f"- You owe a favour to {t['name']}")
            if 'is owed a favour by' in parts:
                people[len(L)] = t['name']
                L.append(f"- {t['name']} owes you a favour")
    lived = [p for p in r['past'] if p['type'] != 'news']
    news = [p for p in r['past'] if p['type'] == 'news']
    L += ['', '## What you have lived through', '']
    L += [_event_line(p, now) for p in sorted(lived, key=lambda p: -p['year_bc'])]
    if news:
        L += ['', '## News you heard at the time', '']
        L += [_event_line(p, now) for p in sorted(news, key=lambda p: -p['year_bc'])]
    if r.get('lessons'):
        L += ['', '## Lessons you drew', '']
        L += [f"- {l['lesson']}" for l in r['lessons']]
    L += ['', '## What drives you', '']
    you = lambda s: re.sub(r'\bhis\b', 'your', re.sub(r'\bhim\b', 'you', s))
    L += [f"- Goal: {you(g)}" for g in r.get('goals', [])] + [f"- Fear: {you(f)}" for f in r.get('fears', [])]
    L += world_sections(known_world, r['culture'], upper, now, birth_bc=now + r['age'])
    L = same_name_notes(L, people, r['name'], family, roman=r['culture'] == 'roman')
    return SYSTEM_RULES + '\n\n' + game_names('\n'.join(L))

def _name_key(name):
    w = name.split()
    return w[1] if len(w) > 1 and w[0] in ROMAN_FIRST_NAMES else w[0]

def same_name_notes(L, people, own_name, father, roman=False):
    L = list(L)
    others = '\n'.join(l for i, l in enumerate(L) if i not in people and i > 2)
    def seen(n):
        return bool(n) and re.search(r'\b' + re.escape(n) + r'\b', others) is not None
    for i, name in people.items():
        k = _name_key(name)
        m = re.search(r' son of (\w+)', name)
        f = m.group(1) if m else None
        if f and f == own_name.split()[0]:
            f = None
        if seen(k) and seen(f) and k == f:
            L[i] += f" (he and his father are different men from any other {k} you remember)"
        elif seen(k) and seen(f):
            L[i] += f" (a different man from any other {k} you remember, and his father is not any other {f} you remember)"
        elif seen(k):
            L[i] += f" (a different man from any other {k} you remember)"
        elif seen(f):
            L[i] += f" (his father is a different man from any other {f} you remember)"
    own = _name_key(own_name)
    who = [(x, n) for x, n in (('you', own), ('your father', None if roman else father)) if seen(n)]
    if who:
        names = []
        for _, n in who:
            if n not in names:
                names.append(n)
        L[2] += (f" The men named {' or '.join(names)} in what you remember are other men, not "
                 f"{' or '.join(x for x, _ in who)}.")
    return L

def _bc_to_ago(text, now=272):
    text = re.sub(r'It is 272 BC\.\s*', '', text)
    text = re.sub(r'(\d{3}) to (\d{3}) BC', lambda m: f"{int(m.group(1)) - now} to {int(m.group(2)) - now} years ago", text)
    text = re.sub(r'between (\d{3}) and (\d{3}) BC', lambda m: f"between {int(m.group(1)) - now} and {int(m.group(2)) - now} years ago", text)
    text = re.sub(r'since (\d{3}) BC', lambda m: f"for the last {int(m.group(1)) - now} years", text)
    text = re.sub(r'\b(in|In|of) (\d{3}) BC', lambda m: (ago(int(m.group(2)), now) if m.group(1) == 'in' else ago(int(m.group(2)), now).capitalize()) if m.group(1) != 'of' else 'from ' + ago(int(m.group(2)), now), text)
    text = re.sub(r'(\d{3}) BC', lambda m: ago(int(m.group(1)), now), text)
    return text

def _ages_on_life_entries(text, birth, now=272):
    def rng(m):
        a, b = int(m.group(2)), int(m.group(3))
        pre = 'About ' if m.group(1) else ''
        return f"{pre}{a - now} to {b - now} years ago, when you were about {birth - a} to {birth - b}:"
    text = re.sub(r'\b(About |about )?(\d{3}) to (\d{3}) BC:', rng, text)
    def one(m):
        y = int(m.group(2))
        return f"{m.group(1) or ''}{ago(y, now)}{age_note(y, birth, about=True)}:"
    return re.sub(r'(?<!to )\b(About |about )?(\d{3}) BC:', one, text)

def build_reference(brief, culture, known_world, upper=True, now=272):
    m = re.search(r'[Bb]orn[^.]*?about (\d{3}) BC', brief)
    birth = int(m.group(1)) if m else None
    if birth:
        brief = _ages_on_life_entries(brief, birth, now)
    body = expand_praenomina(_bc_to_ago(brief, now))
    return SYSTEM_RULES + '\n\n' + game_names(body.strip() + '\n' + '\n'.join(
        world_sections(known_world, culture, upper, now, birth_bc=birth, about=True)))
