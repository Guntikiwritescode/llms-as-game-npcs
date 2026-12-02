"""Check the three ruler sheets and their built prompts against the generator's anachronism check and ranges.

Usage: python3 check.py [--selftest]   (needs prompts.json from build.py; exit code 1 on any failure)
"""
import json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'brain'))
import prompt as bp
D = lambda n: json.load(open(os.path.join(ROOT, 'characters', 'generator', 'data', n)))
COMMON = D('common.json')
PACKS = {'roman': D('pack_roman.json'), 'carthaginian': D('pack_carthaginian.json'), 'macedonian': D('pack_macedonian.json')}
SHEETS = {'rom_rome': ('rome.md', 'roman', 'ruler-rome', 'patrician', 2),
          'rom_carthage': ('carthage.md', 'carthaginian', 'ruler-carthage', 'noble', 2),
          'rom_macedon': ('macedon.md', 'macedonian', 'ruler-macedon', 'noble', None)}
VALKEYS = {  # sheet label -> pack value key
 'roman': {'dignitas': 'dignitas', 'auctoritas': 'auctoritas', 'gravitas': 'gravitas', 'virtus': 'virtus', 'pietas': 'pietas',
           'fides': 'fides', 'constantia': 'constantia', 'gloria': 'gloria', 'frugality': 'frugality', 'mos maiorum': 'mos_maiorum'},
 'carthaginian': {'family standing': 'family_standing', 'wealth as fitness to lead': 'wealth_as_fitness',
                  'the council above any one man': 'council_above_one_man', 'piety': 'piety', 'prudence': 'prudence',
                  'personal glory': 'personal_glory', 'keeping deals': 'keeping_deals'},
 'macedonian': {'philotimia, love of honor,': 'philotimia', 'aristeia, excellence in battle,': 'aristeia',
                'loyalty of your Friends to you': 'loyalty_to_king', 'reward for service': 'reward_for_service',
                'Macedonian custom': 'macedonian_custom', 'piety': 'piety'},
}
# Events, people and words dated after 272 BC; case-insensitive regexes.
EXTRA = [r'\bCannae\b', r'\bTrasimene\b', r'\bTrebia\b', r'\bZama\b', r'\bScipio', r'\bAfricanus\b', r'\bBarca\b', r'\bBarcid',
         r'\bSaguntum\b', r'\bMasinissa\b', r'\bSyphax\b', r'\bRegulus\b', r'\bEcnomus\b', r'\bAlps\b', r'\bPunic Wars?\b',
         r'\b(First|Second|Third) Punic\b', r'\bPyrrhic\b', r'\bHellenistic\b', r'\bDiadochi\b', r'\bAntigonid',
         r'Alexander the Great', r'\bMacedonian Wars?\b', r'\bSocial War\b', r'\bCaesar\b', r'\bAugustus\b',
         r'\bEmpire\b.*\bRoman\b', r'\bMessana\b.*\bwar\b', r'\bBC\b', r'\bB\.C\.', r'\bBCE\b', r'\b(?:19|20)\d\d\b',
         r'\bexemplar\b', r'\bbasically\b', r'\barchetype\b', r'\bruler-(rome|carthage|macedon)\b', r'\bpersonality\b',
         r'\bRoman Virtue\b', r'\bwarlike\b', r'\bstrategic opportunist\b', r'\bcai_\b', r'\bTotal War\b', r'\bRome II\b']

def trait(sheet, name):
    a = re.findall(r'\b' + re.escape(name) + r' (\d+) \(', sheet)
    return [int(x) for x in a]

def check(key, sheet, prompt):
    f = []
    _, cul, _, cls, rank = SHEETS[key]
    pack = PACKS[cul]
    low_s, low_p = sheet.lower(), prompt.lower()
    for term in pack['text_screen_terms'] + COMMON.get('text_screen_terms_all', []):
        for where, low in (('sheet', low_s), ('prompt', low_p)):
            if term.lower() in low:
                f.append(f"{where} mentions something he cannot know: {term}")
    for k in ['openness', 'conscientiousness', 'extraversion', 'agreeableness', 'neuroticism', 'stubbornness', 'risk appetite', 'temper', 'patience']:
        v = trait(sheet, k)
        if len(v) != 1:
            f.append(f"trait {k} found {len(v)} times in sheet")
            continue
        lo, hi = pack['temperament_ranges'][k.replace(' ', '_')]
        if not lo <= v[0] <= hi: f.append(f"{k} {v[0]} outside {lo}-{hi}")
        if not 0 <= v[0] <= 10: f.append(f"{k} {v[0]} outside 0-10")
    for label, vk in VALKEYS[cul].items():
        m = re.findall(r'(?:^|[;:.] )' + re.escape(label) + r' (\d+) \(', sheet)
        if len(m) != 1:
            f.append(f"value {label!r} found {len(m)} times")
            continue
        spec = pack['value_ranges'][vk]
        lo, hi = spec['by_rank'][rank] if 'by_rank' in spec else spec[cls]
        if not lo <= int(m[0]) <= hi: f.append(f"value {label} {m[0]} outside {lo}-{hi} for {cls}")
    for rx in EXTRA:
        for where, txt in (('sheet', sheet), ('prompt', prompt)):
            if re.search(rx, txt, re.I):
                if rx == r'\bBC\b' and where == 'sheet': continue   # sheets use BC dates; the prompt does not
                f.append(f"{where} matches {rx}")
    body = sheet.replace('It is 272 BC.', '', 1)   # the start-year line is the only 272 BC allowed
    for y in re.findall(r'(\d{3}) BC', body):
        if int(y) <= 272: f.append(f"year {y} BC is the start year or later")
    for t in ['risk appetite', 'patience', 'temper', 'stubbornness']:
        a = re.findall(r'\b' + re.escape(t) + r' (\d+) \(', prompt)
        b = re.findall(r'(?m)^- ' + re.escape(t) + r': (\d+)\s*$', prompt)
        if len(a) + len(b) != 1: f.append(f"bridge would find trait {t!r} {len(a)+len(b)} times")
    if not prompt.startswith(bp.SYSTEM_RULES): f.append("prompt does not start with SYSTEM_RULES")
    if key != 'rom_carthage' and re.search(r'Hannibal', prompt): f.append("Hannibal named outside Carthage")
    return f

def main():
    prompts = json.load(open(os.path.join(HERE, 'prompts.json')))
    total = 0
    for key, (fname, _, man, _, _) in SHEETS.items():
        sheet = open(os.path.join(HERE, fname), encoding='utf8').read()
        f = check(key, sheet, prompts[man])
        total += len(f)
        for x in f: print(key, x)
    print('failures:', total)
    return total

def selftest():
    prompts = json.load(open(os.path.join(HERE, 'prompts.json')))
    sheet = open(os.path.join(HERE, 'rome.md'), encoding='utf8').read()
    pr = prompts['ruler-rome']
    cases = {
     'generator term "Punic War"': (sheet + '\nHe remembers the Punic War.\n', pr + ' Punic War'),
     'generator term "velites" (Roman pack)': (sheet + ' velites', pr),
     'temperament out of range (risk appetite 12)': (sheet.replace('risk appetite 4 (', 'risk appetite 12 ('), pr),
     'value out of range (fides 10, max 9)': (sheet.replace('fides 9 (', 'fides 10 ('), pr),
     'later battle "Cannae"': (sheet, pr + ' Cannae'),
     'label not from the sheet ("Roman Virtue")': (sheet, pr + ' Roman Virtue Exemplar'),
     'BC year in prompt': (sheet, pr + ' in 280 BC'),
     'start-year event in sheet (272 BC)': (sheet + '\n272 BC: something.\n', pr),
     'trait twice in prompt': (sheet, pr + ' stubbornness 9 (again)'),
     'wrong prompt header': (sheet, 'Hello. ' + pr),
     'Hannibal in Rome prompt': (sheet, pr + ' Hannibal'),
    }
    bad = 0
    for name, (s, p) in cases.items():
        f = check('rom_rome', s, p)
        if not f: print('not caught:', name)
        bad += (not f)
    assert not check('rom_rome', sheet, pr), 'clean Rome failed'
    print('selftest: cases', len(cases), 'missed', bad)
    return bad

if __name__ == '__main__':
    if '--selftest' in sys.argv: sys.exit(1 if selftest() else 0)
    sys.exit(1 if main() else 0)
