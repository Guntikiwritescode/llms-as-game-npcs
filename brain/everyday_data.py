"""Build the everyday-knowledge data: Latin word meanings (Whitaker's WORDS) and ancient places (Pleiades) by region.

Usage: python3 everyday_data.py WHITAKER_DICTLINE PLEIADES_GIS_DIR EVENT_LIST_CSV KNOWN_WORLD_JSON OUT_DIR
"""
import csv, json, os, re, sys, unicodedata

REGION_BOXES = {  # code: [(lat_min, lat_max, lon_min, lon_max), ...]; the first matching code in this order wins
    'ROM': [(41.2, 42.25, 11.9, 13.9)],
    'ETR': [(42.0, 44.3, 10.0, 13.1)],
    'ITA': [(37.9, 41.2, 13.4, 18.6), (41.2, 43.6, 13.0, 16.2)],
    'CIS': [(43.8, 46.8, 6.6, 13.9)],
    'SIC': [(36.6, 38.35, 12.3, 15.7)],
    'SAR': [(38.8, 41.3, 8.1, 9.9)],
    'AFR': [(32.0, 37.6, 7.5, 11.6)],
    'MAC': [(39.9, 42.0, 20.8, 24.2)],
    'THR': [(40.4, 42.8, 24.2, 29.2)],
    'EPI': [(38.9, 40.9, 19.3, 21.3)],
    'PEL': [(36.3, 38.0, 21.0, 23.5)],
    'GRE': [(37.9, 39.9, 21.3, 24.7)],
    'CRE': [(34.8, 35.7, 23.4, 26.4)],
    'CYP': [(34.5, 35.8, 32.0, 34.7)],
    'LYC': [(36.0, 37.0, 28.8, 31.0)],
    'CIL': [(36.3, 37.6, 32.5, 36.5)],
    'GLT': [(38.5, 40.5, 31.5, 34.5)],
    'CAP': [(37.5, 40.5, 34.5, 38.5)],
    'PON': [(40.0, 41.8, 33.0, 42.0)],
    'ASI': [(36.0, 42.1, 26.0, 36.5)],
    'AEG': [(35.8, 40.5, 23.0, 28.5)],
    'BOS': [(44.0, 46.0, 33.0, 39.0)],
    'MOE': [(42.8, 45.0, 20.0, 29.0)],
    'PAN': [(45.0, 48.5, 14.0, 20.0)],
    'ILL': [(40.9, 44.0, 15.5, 20.5)],
    'PHO': [(32.8, 34.8, 34.8, 36.3)],
    'PAL': [(31.0, 32.8, 34.2, 36.0)],
    'SYR': [(33.0, 37.0, 35.5, 40.0)],
    'EGY': [(24.0, 31.7, 29.0, 34.0)],
    'CYR': [(30.0, 33.2, 19.5, 25.2)],
    'MES': [(30.0, 37.5, 40.0, 48.5)],
    'PER': [(25.0, 38.0, 48.5, 62.0)],
}
KEEP_TYPES = {'settlement', 'lake', 'river', 'mountain', 'island', 'cape', 'bay', 'port', 'region', 'people'}
NATURAL = {'lake', 'river', 'mountain', 'island', 'cape', 'bay'}
ANCIENT_LANGS = {'la', 'grc', 'grc-latn', 'la-latn', ''}


# Later names that Pleiades dates as early as the place.
LATER_NAME = re.compile(
    r'hadrian|adrianoupol'
    r'|pompeiopol'
    r'|attale'
    r'|\biuli|\bjuli'
    r'|\baugust'
    r'|traian|trajan|plotinopol|marcianopol'
    r'|claudian|mons claudius'
    r'|valentia'
)
# Names that are later only at one place (the same name elsewhere is old): place id -> names.
LATER_NAME_AT = {
    '570459': {'antigoneia', 'antigonea', 'antigonia'},   # Mantineia, renamed Antigoneia in 222 BC
}


def region_of(lat, lon):
    for code, boxes in REGION_BOXES.items():
        for a, b, c, d in boxes:
            if a <= lat <= b and c <= lon <= d:
                return code
    return None


def norm(s):
    s = unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()
    s = re.sub(r'[^a-z ]', '', s)
    return s


GENERIC = {'lacus', 'lago', 'lake', 'mons', 'monte', 'montes', 'mount', 'flumen', 'fluvius', 'fiume', 'river', 'insula',
           'isola', 'island', 'promunturium', 'capo', 'cape', 'sinus', 'golfo', 'portus', 'porto', 'oros', 'limne',
           'potamos', 'nesos', 'akra', 'acra', 'kolpos', 'polis', 'nova', 'novum', 'magna', 'minor', 'maior', 'superior',
           'inferior', 'della', 'delle', 'santa', 'sant', 'with', 'near', 'unlocated'}


def stem(w):
    return re.sub(r'(us|um|os|on|ae|es|is|eia|ea|ia|a|e|i|o)$', '', w)


LATER_SENSE = re.compile(r'bishop|pope|church|christian|medieval|monk|saint|abbot|cathedral|emperor|imperial'
                         r'|\bpagan\b'
                         r'|^province$'
                         r'|\bcivilian',
                         re.I)


def world_words(event_csv, known_world_json):
    text = ' '.join(r['description'] for r in csv.DictReader(open(event_csv, encoding='utf-8')))
    text += ' ' + ' '.join(i['text'] for i in json.load(open(known_world_json))['items'])
    return set(re.findall(r'\b[A-Z][a-z]+\b', text))


def _forms(pos, f, s1, s2):
    s1l = s1.lower()
    if pos == 'N':
        decl, var = f[0], f[1]
        if decl == '1': return {s1l + 'a', s1l + 'ae'}
        if decl == '2': return {s1l + ('um' if var == '2' else 'os' if var == '6' else 'us'), s1l if var == '3' else s1l + ('a' if var == '2' else 'i')}
        if decl == '3': return {s1l, (s2 or s1).lower() + 'es'}
        if decl == '4': return {s1l + 'us'}
        if decl == '5': return {s1l + 'es'}
        return {s1l}
    decl, var = f[0], f[1]
    if decl == '1' and var == '1': return {s1l + 'us', s1l + 'a', s1l + 'um', s1l}
    if decl == '1': return {s1l, (s2 or s1).lower() + 'a'}
    if decl == '3': return {s1l, (s2 or s1).lower() + 'is'}
    return {s1l}


def latin(dictline, out, allowed_proper):
    flag = re.compile(r'\s([XA-H]) ([A-Z]) ([A-Z]) ([A-FX]) ([A-Z]) (.*)$')
    banned = re.compile(r'month|gens|emperor|Emperor|\bAD\b|A\.D\.|Christ|abb\.|denarius')
    best = {}
    for line in open(dictline, encoding='latin-1'):
        line = line.rstrip('\r\n')
        stems = [line[i:i + 19].strip() for i in (0, 19, 38, 57)]
        parts = line[76:].split()
        if not parts or parts[0] not in ('N', 'ADJ'):
            continue
        pos = parts[0]
        m = flag.search(line)
        if not m:
            continue
        age, _, _, freq, _, meaning = m.groups()
        if age not in 'XAB' or freq not in 'AB' or not stems[0] or stems[0] == 'zzz':
            continue
        if pos == 'N' and len(parts) > 4 and parts[4] == 'N':
            continue
        if banned.search(meaning):
            continue
        meaning = re.sub(r'\([^)]*\)|\[[^\]]*\]|\|', '', meaning)
        senses = [s.strip(' ,') for s in meaning.split(';')]
        senses = [s for s in senses if s and not LATER_SENSE.search(s)][:2]
        if not senses:
            continue
        if stems[0][0].isupper():
            first = re.findall(r'[A-Z][a-z]+', senses[0])
            if not first or first[0] not in allowed_proper and first[0] + 's' not in allowed_proper:
                continue
        rank = 'ABC'.index(freq)
        for f in _forms(pos, parts[1:3], stems[0], stems[1]):
            if len(f) < 3:
                continue
            if f not in best or rank < best[f][0]:
                best[f] = (rank, '; '.join(senses))
    words = {f: {'meaning': v[1]} for f, v in best.items()}
    json.dump(words, open(os.path.join(out, 'latin_words.json'), 'w'), ensure_ascii=False, sort_keys=True)


def places(gis, out):
    P = {r['id']: r for r in csv.DictReader(open(os.path.join(gis, 'places.csv'), encoding='utf-8-sig'))}
    T = {}
    for r in csv.DictReader(open(os.path.join(gis, 'places_place_types.csv'), encoding='utf-8-sig')):
        T.setdefault(r['place_id'], set()).add(r['place_type'])
    N = {}
    for r in csv.DictReader(open(os.path.join(gis, 'names.csv'), encoding='utf-8-sig')):
        N.setdefault(r['place_id'], []).append(r)
    by_region = {}
    for pid, p in P.items():
        types = T.get(pid, set()) & KEEP_TYPES
        if not types:
            continue
        try:
            lat, lon = float(p['representative_latitude']), float(p['representative_longitude'])
        except ValueError:
            continue
        reg = region_of(lat, lon)
        if not reg:
            continue
        natural = bool(types & NATURAL)
        names, match = [], set()
        for n in N.get(pid, []):
            try:
                after = int(n['year_after_which'])
            except ValueError:
                continue
            forms = [n['romanized_form_1'], n['romanized_form_2'], n['romanized_form_3'], n['attested_form']]
            if n['language_tag'] not in ANCIENT_LANGS:
                if after >= 1500:
                    for f in forms:
                        match.update(stem(w) for w in norm(f or '').split() if len(w) >= 4 and w not in GENERIC)
                continue
            if after > 300:
                continue
            if not natural and after >= -330:
                continue
            if LATER_NAME.search(norm(' '.join(f or '' for f in forms))):
                continue
            if any(norm(f or '') in LATER_NAME_AT.get(pid, ()) for f in forms):
                continue
            for f in forms:
                match.update(stem(w) for w in norm(f or '').split() if len(w) >= 4 and w not in GENERIC)
            form = (n['romanized_form_1'] or '').strip()
            if form and form not in names:
                names.append(form)
        if not names:
            continue
        typ = next(t for t in ['lake', 'river', 'mountain', 'island', 'cape', 'bay', 'port', 'settlement', 'region', 'people'] if t in types)
        if reg == 'AEG' and typ != 'island':
            continue
        by_region.setdefault(reg, []).append({'pleiades': pid, 'names': names[:3], 'type': typ,
                                              'match': sorted(match)})
    json.dump(by_region, open(os.path.join(out, 'places.json'), 'w'), ensure_ascii=False)


if __name__ == '__main__':
    dictline, gis, event_csv, known_world, out = sys.argv[1:6]
    os.makedirs(out, exist_ok=True)
    latin(dictline, out, world_words(event_csv, known_world))
    places(gis, out)
