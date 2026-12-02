"""Everyday word, place and family-name lookups for a ruler."""
import csv, json, os, re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from everyday_data import norm, stem

NATIVE = {'roman': 'Latin', 'carthaginian': 'Punic', 'macedonian': 'Greek'}
HEARTLAND = {'roman': ['ROM', 'ETR', 'ITA'], 'carthaginian': ['AFR', 'SIC', 'SAR'],
             'macedonian': ['MAC', 'GRE', 'PEL', 'THR', 'EPI']}
PLACE_STOP = {'Italy', 'Sicily', 'Greece', 'Egypt', 'Macedonia', 'Africa', 'Asia', 'Rome', 'Carthage', 'Thrace', 'Epirus', 'Syria', 'Persia'}
REGION_NAMES = {'SAR': 'Sardinia', 'ROM': 'Rome and Latium', 'ITA': 'Italy',
                'ETR': 'central Italy'}
# Languages and regions of the characters in characters/reference.
REFERENCE = {
    'servius': {'culture': 'roman', 'upper': True, 'languages': [('Latin', 'own'), ('Greek', 'some')], 'regions': ['ROM', 'ITA']},
    'lucius': {'culture': 'roman', 'upper': True, 'languages': [('Latin', 'own'), ('Oscan', 'some'), ('Greek', 'a little')], 'regions': ['ROM', 'ITA']},
    'himilco': {'culture': 'carthaginian', 'upper': True, 'languages': [('Punic', 'own'), ('Greek', 'good'), ('Latin', 'a little')], 'regions': ['AFR', 'SIC']},
    'nicanor': {'culture': 'macedonian', 'upper': True, 'languages': [('Greek', 'own'), ('Thracian', 'a little'), ('Gallic', 'a little')], 'regions': ['MAC', 'GRE', 'PEL', 'ASI']},
}


class Everyday:
    def __init__(self, data_dir=os.path.join(HERE, 'everyday'), event_csv=os.path.join(HERE, 'events.csv')):
        self.latin = json.load(open(os.path.join(data_dir, 'latin_words.json')))
        self.places = json.load(open(os.path.join(data_dir, 'places.json')))
        self.roman_names = json.load(open(os.path.join(data_dir, 'roman_names.json')))['names']
        self.greek_names = json.load(open(os.path.join(data_dir, 'greek_names.json')))['names']
        self.event_region = {r['entry']: r['region'] for r in csv.DictReader(open(event_csv, encoding='utf-8'))}

    def profile_generated(self, r, upper):
        langs = [(NATIVE[r['culture']], 'own')]
        if upper and r['culture'] in ('roman', 'carthaginian'):
            langs.append(('Greek', 'some'))
        regions = {r.get('home_region')}
        for p in r['past']:
            if p['type'] != 'news' and p.get('entry') in self.event_region:
                regions.add(self.event_region[p['entry']])
        if upper:
            regions.update(HEARTLAND[r['culture']])
        return {'culture': r['culture'], 'upper': upper, 'languages': langs, 'regions': sorted(x for x in regions if x)}

    def profile_reference(self, cid):
        p = dict(REFERENCE[cid])
        regions = set(p['regions']) | (set(HEARTLAND[p['culture']]) if p['upper'] else set())
        return {**p, 'regions': sorted(regions)}

    @staticmethod
    def languages_line(profile):
        own = [l for l, lvl in profile['languages'] if lvl == 'own'][0]
        extra = [f"{lvl} {l}" for l, lvl in profile['languages'] if lvl != 'own']
        s = f"You speak {own}, your own tongue" + (', and ' + ', '.join(extra) if extra else '') + '.'
        return s + ' Words of any other language mean nothing to you.'

    def lookup(self, question, profile, region_names, memory_units=(), limit_places=2):
        """Everyday lines for the names and words in a question; anything already in the memory is skipped."""
        mem = ' '.join(memory_units)
        if re.match(r'\s*who\b', question, re.I):
            return self.family_names(question, profile, mem) + self.punic_names(question, profile, mem) + \
                self.song_names(question, profile, mem)
        names = [w for w in re.findall(r"\b[A-Z][a-z]+\b", question)
                 if w not in {'What', 'Where', 'When', 'How', 'Is', 'Was', 'Were', 'The', 'Do', 'You', 'Have', 'Has', 'Lake', 'King', 'War', 'Battle', 'First', 'Second', 'Great'}]
        words = names + [w for w in re.findall(r"\b[a-z]{3,}\b", question) if w not in {'what', 'was', 'the', 'you', 'know', 'about', 'happened', 'where', 'did', 'does', 'and', 'who', 'are', 'were', 'there', 'has'}]
        words = [w for w in words if not re.search(r'\b' + re.escape(w) + r'\b', mem)]
        names = [w for w in names if w in words]
        out = []
        langs = dict(profile['languages'])
        if 'Latin' in langs:
            how = 'your own tongue' if langs['Latin'] == 'own' else f"which you speak ({langs['Latin']})"
            for w in words:
                g = self.latin.get(w.lower())
                if g:
                    out.append(f'In Latin, {how}, "{w}" means: {g["meaning"]}.')
        glossed = {w for w in words if 'Latin' in langs and self.latin.get(w.lower())}
        out += self.song_names(question, profile, mem)
        for w in names:
            if w in PLACE_STOP or w in glossed:
                continue
            st = stem(norm(w))
            if len(st) < 3:
                continue
            seen = set()
            for reg in profile['regions']:
                for pl in self.places.get(reg, []):
                    if st in pl['match'] and pl['pleiades'] not in seen and len(seen) < limit_places:
                        seen.add(pl['pleiades'])
                        kind = {'settlement': 'a town', 'lake': 'a lake', 'river': 'a river', 'mountain': 'a mountain', 'island': 'an island',
                                'cape': 'a cape', 'bay': 'a bay', 'port': 'a harbour town', 'region': 'a land', 'people': 'a people'}[pl['type']]
                        where = REGION_NAMES.get(reg) or region_names.get(reg, reg)
                        out.append(f"{' or '.join(pl['names'])}: {kind} in {where}.")
        return out

    def family_names(self, question, profile, mem=''):
        if profile['culture'] != 'roman':
            return []
        out = []
        for w in re.findall(r"\b[A-Z][a-z]+\b", question):
            n = self.roman_names.get(w)
            if not n or re.search(r'\b' + re.escape(w) + r'\b', mem):
                continue
            if n['kind'] == 'family name':
                out.append(f"{w}: a family name of Rome, borne by consuls and other leading men.")
            else:
                out.append(f"{w}: a surname used by men of the {' and '.join(n['with'])} family of Rome.")
        return out

    # Carthaginian names from the game's starting family and the known world.
    PUNIC_NAMES = {'Mago', 'Gisgo', 'Baalat', 'Hannibal', 'Hanno', 'Jezebel', 'Hamilcar', 'Lissa', 'Himilcar', 'Yanba',
                   'Euassan', 'Sisoi', 'Sidiatho', 'Zabul', 'Sororor', 'Sachon', 'Acasan', 'Zaba', 'Giddinis', 'Bomilcar',
                   'Hasdrubal'}

    def punic_names(self, question, profile, mem=''):
        if profile['culture'] != 'carthaginian':
            return []
        return [f"{w}: a name borne by people of Carthage." for w in re.findall(r"\b[A-Z][a-z]+\b", question)
                if w in self.PUNIC_NAMES and not re.search(r'\b' + re.escape(w) + r'\b', mem)]

    def song_names(self, question, profile, mem=''):
        """Names from Homer and Hesiod, for a ruler who speaks Greek well."""
        if dict(profile['languages']).get('Greek') not in ('own', 'good'):
            return []
        out = []
        for w in re.findall(r"\b[A-Z][a-z]+\b", question):
            n = self.greek_names.get(w)
            if n and not re.search(r'\b' + re.escape(w) + r'\b', mem):
                out.append(f"{w}: a name from the old Greek songs ({' and '.join(n['sources'])}).")
        return out
