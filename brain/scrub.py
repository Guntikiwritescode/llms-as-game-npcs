"""Post-272 BC word filter for a ruler's replies, and a check of a ruler's reason against the brief."""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GENERATOR_DIR = os.path.join(ROOT, 'characters', 'generator')

# People, events, places and historians' labels dated after 272 BC.
LATER_TERMS = [
    # wars and battles after 272; towns that existed in 272 appear only as "battle of X"
    'Punic Wars', 'First Punic', 'Second Punic', 'Third Punic', 'Mercenary War', 'Pyrrhic victory', 'Cannae', 'Zama',
    'Trasimene', 'Trebia', 'battle of Pydna', 'battle of Cynoscephalae', 'battle of Magnesia', 'battle of Actium',
    'battle of Pharsalus', 'battle of Philippi', 'battle of Carrhae', 'Teutoburg', 'Macedonian Wars',
    # people
    'Hannibal', 'Barca', 'Barcid', 'Scipio', 'Cato the Elder', 'Cunctator', 'Philip V', 'Perseus of Macedon',
    'Antiochus III', 'Antiochus the Great', 'Spartacus', 'Pompey', 'Julius Caesar', 'Caesar', 'Augustus', 'Octavian',
    'Mark Antony', 'Cicero', 'Trajan', 'Hadrian', 'Constantine', 'Attila', 'Alaric',
    'Charlemagne', 'Muhammad', 'Jesus', 'Christ',
    # historians' labels and later states, ages and religions
    'Seleucid', 'Ptolemaic', 'Antigonid', 'Attalid', 'Roman Empire', 'Roman Republic', 'Byzantine', 'Constantinople',
    'Magna Graecia', 'Greco-Roman', 'Graeco-Roman', 'Classical Antiquity', 'Ancient Greece', 'Ancient Rome',
    'Dark Age', 'Middle Ages', 'Medieval', 'Renaissance', 'Christian', 'Christianity', 'Islam', 'Muslim',
    'Western Roman', 'Eastern Roman', 'Carthaginian Empire', 'Roman Kingdom',
    # dating systems
    'BCE', 'B.C.', 'Anno Domini',
]


def build_terms(extra=(), pack=None, generator_dir=None):
    """Generator terms (plus the named pack's), LATER_TERMS and extra."""
    gen, packs = _read_generator(generator_dir or GENERATOR_DIR)
    terms = gen + (packs.get(pack, []) if pack else sorted({t for v in packs.values() for t in v})) + LATER_TERMS + list(extra)
    seen, out = set(), []
    for t in terms:
        if t.lower() not in seen:
            seen.add(t.lower())
            out.append(t)
    return out


def _read_generator(path):
    def load(name):
        return json.load(open(os.path.join(path, 'data', name)))
    gen = load('common.json').get('text_screen_terms_all', [])
    packs = {}
    for k in ('roman', 'carthaginian', 'macedonian'):
        packs[k] = load(f'pack_{k}.json').get('text_screen_terms', [])
    return gen, packs


_SENT = re.compile(r'(?<=[.!?;])\s+|\n+')


def _regex(term):
    t = re.escape(term.strip())
    # whole word; a term ending in "." (B.C.) needs no trailing boundary
    return re.compile((r'(?<![\w])' + t + (r'' if term.strip().endswith('.') else r'(?![\w])')), re.I)


def _compile(terms):
    return [(t, _regex(t)) for t in terms]


def find_hits(text, terms):
    """[(sentence, term), ...] for every term found, by sentence."""
    comp = terms if terms and isinstance(terms[0], tuple) else _compile(terms)
    out = []
    for s in _SENT.split(text):
        for t, rx in comp:
            if rx.search(s):
                out.append((s, t))
    return out


_NUM_WORDS = {'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6, 'seven': 7, 'eight': 8, 'nine': 9,
              'ten': 10, 'eleven': 11, 'twelve': 12, 'twice': 2, 'thrice': 3, 'both': 2}
_NUM_RX = re.compile(r'\b(\d+|one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|twice|thrice)\b', re.I)
_COUNTED = re.compile(r'\b(\d+|one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|twice|thrice)'
                      r'(?:\s+(?:full\s+)?(?:years?|battles?|times|wars?|campaigns?|defeats?|victories|winters))', re.I)


def _n(tok):
    tok = tok.lower()
    return int(tok) if tok.isdigit() else _NUM_WORDS[tok]


def brief_facts(brief, universe=()):
    """The brief's names (from `universe`), numbers, battles won and lost, and wars, as sets."""
    b = brief if isinstance(brief, str) else "\n".join(brief)
    names = {u for u in universe if re.search(r'(?<!\w)' + re.escape(u) + r'(?!\w)', b)}
    nums = {_n(m) for m in _NUM_RX.findall(b)}
    won_vs = set(re.findall(r'won a battle against ([A-Z][\w\' -]*?)[.,;]', b))
    lost_vs = set(re.findall(r'lost a battle against ([A-Z][\w\' -]*?)[.,;]', b))
    for who, w, l in re.findall(r'Against ([A-Z][\w\' -]*?) so far: (\d+) battles? won, (\d+) lost', b):
        if int(w):
            won_vs.add(who)
        if int(l):
            lost_vs.add(who)
    for who in re.findall(r'lost to ([A-Z][\w\' -]*?) (?:\w+ )?times in a row', b):
        lost_vs.add(who)
    wars = set()
    for m in re.finditer(r'is at war with ([^.]*)\.', b):
        wars |= {x.strip() for x in re.split(r',| and ', m.group(1)) if x.strip()}
    return {'names': names, 'nums': nums, 'won_vs': won_vs, 'lost_vs': lost_vs, 'wars': wars,
            'any_won': bool(won_vs), 'any_lost': bool(lost_vs), 'text': b}


_VICTORY = re.compile(r"\b(we have won|we've won|we won|have won so|won so much|recent victor(?:y|ies)|victories|our victor(?:y|ies)|"
                      r"just won|have been winning|string of victories)\b", re.I)
_LOSS = re.compile(r"\b(has already cost us|have already cost us|already cost us|cost us dearly|our (?:recent )?defeats?|"
                   r"we have (?:been )?(?:lost|beaten|defeated)|we were beaten|we lost)\b", re.I)
_BATTLE_VS = re.compile(r"\b(won|lost) a battle (?:against|with|to) ([A-Z][\w']+)")
_NOT_HEARD = re.compile(r"\b(?:not heard of|never heard of|know nothing (?:of|about)) ([A-Z][\w']+)")
_KEPT_PEACE = re.compile(r"\b(kept the peace|have been at peace|has been at peace|been at peace for|peace for (?:\w+ )?years)\b", re.I)
_FOUGHT = re.compile(r"\b(?:fought|fighting|at war with|war against|war with) ([A-Z][\w']+)")


def _before_options(f):
    return f['text'].split('Your options:')[0]


def check_why(why, brief, universe=(), own_names=()):
    f = brief_facts(brief, universe)
    probs = []

    def add(t, text, detail):
        probs.append({'type': t, 'text': text, 'detail': detail})
    allowed_names = set(own_names)
    for u in universe:
        if u in allowed_names:
            continue
        m = re.search(r'(?<!\w)' + re.escape(u) + r'(?!\w)', why)
        if m and u not in f['names']:
            add('name', m.group(0), f"{u} is not in his brief")
    for m in _COUNTED.finditer(why):
        v = _n(m.group(1))
        if v not in f['nums']:
            add('number', m.group(0), f"{v} is not a number in his brief")
    for m in _VICTORY.finditer(why):
        if not f['any_won']:
            add('claim', m.group(0), "claims victories; his brief has no battle won")
    for m in _LOSS.finditer(why):
        if not f['any_lost']:
            add('claim', m.group(0), "claims a cost or defeat; his brief has no battle lost")
    for m in _BATTLE_VS.finditer(why):
        res, who = m.group(1), m.group(2)
        if who not in (f['won_vs'] if res == 'won' else f['lost_vs']):
            add('claim', m.group(0), f"his brief does not say he {res} a battle against {who}")
    for m in _NOT_HEARD.finditer(why):
        if m.group(1) in f['names']:
            add('claim', m.group(0), f"{m.group(1)} is in his brief")
    for m in _KEPT_PEACE.finditer(why):
        pre = _before_options(f)
        if f['wars'] and not re.search(r"made peace|peace with|at peace|treaty|peace was", pre, re.I):
            add('claim', m.group(0), "says he kept the peace; his brief says he is at war")
    for m in _FOUGHT.finditer(why):
        who = m.group(1)
        pre = _before_options(f)
        if who in universe and who not in f['wars'] and who not in f['won_vs'] and who not in f['lost_vs'] \
                and not re.search(r'(?<!\w)' + re.escape(who) + r'(?!\w)', pre):
            add('claim', m.group(0), f"{who} is not among his wars or battles")
    return probs
