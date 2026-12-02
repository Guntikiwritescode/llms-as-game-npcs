"""Build prompts.json and rulers.json from the three ruler sheets (rome.md, carthage.md, macedon.md).

Usage: python3 build.py
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'brain'))
import prompt as bp
from check import trait
KW = json.load(open(os.path.join(ROOT, 'brain', 'known_world.json')))

RULERS = {
    'rom_rome': dict(sheet='rome.md', man='ruler-rome', label='Lucius Julius Libo',
                     culture='roman', war_candidates=['rom_epirus', 'rom_syracuse', 'rom_carthage', 'rom_macedon'],
                     forename_key='names_name_2147319505'),
    'rom_carthage': dict(sheet='carthage.md', man='ruler-carthage', label='Hannibal', culture='carthaginian',
                         forename_key='names_name_2147331980',
                         war_candidates=['rom_syracuse', 'rom_turdetani', 'rom_rome', 'rom_macedon']),
    'rom_macedon': dict(sheet='macedon.md', man='ruler-macedon', label='Antigonos II Gonatas, son of Demetrius',
                        culture='macedonian',
                        forename_key='names_name_2147349766',
                        war_candidates=['rom_epirus', 'rom_tylis', 'rom_athens', 'rom_sparta', 'rom_rome', 'rom_carthage']),
}
TRAITS = ['risk appetite', 'patience', 'temper', 'stubbornness']
REASON = {
 'rom_rome': {
  'risk appetite': "4: Roman virtue is a sure camp and good ground, not a gamble, but he can still fight every front.",
  'patience': "6: Rome wins by outlasting (Pyrrhus), but presses a war once begun.",
  'temper': "3: gravitas and restraint; a defeat makes him more careful, not vengeful.",
  'stubbornness': "9: constantia, no peace while an enemy army stands in Italy; Rome did not treat after Heraclea or Asculum."},
 'rom_carthage': {
  'risk appetite': "8: a bold stroke when the enemy looks away, as Agathocles showed in Africa.",
  'patience': "6: waits years for the opening, then moves at once.",
  'temper': "4: hides anger and strikes only when it pays.",
  'stubbornness': "8: a city judged an enemy is not forgotten; keeps the aim."},
 'rom_macedon': {
  'risk appetite': "9: reckless; the front-rank charge over walls and safety.",
  'patience': "2: wants action this season and cannot sit out two quiet years.",
  'temper': "8: an insult or defeat means blood at once.",
  'stubbornness': "5: drops a plan for a better one (Alexander's speed) but never the wish to win back what he lost."},
}

def trait_of(sheet, name):
    a = trait(sheet, name)
    assert len(a) == 1, (name, a)
    return a[0]

def main():
    prompts, men, traits = {}, {}, {}
    for F, r in RULERS.items():
        sheet = open(os.path.join(HERE, r['sheet']), encoding='utf8').read()
        prompts[r['man']] = bp.build_reference(sheet, r['culture'], KW, upper=True)
        men[F] = {'man': r['man'], 'label': r['label'], 'war_candidates': r['war_candidates'],
                  'forename_key': r['forename_key']}
        traits[F] = {t: {'score': trait_of(sheet, t), 'reason': REASON[F][t]} for t in TRAITS}
    json.dump(prompts, open(os.path.join(HERE, 'prompts.json'), 'w'), indent=1, ensure_ascii=False)
    json.dump({'order': list(RULERS), 'MEN': men, 'traits': traits},
              open(os.path.join(HERE, 'rulers.json'), 'w'), indent=1, ensure_ascii=False)

if __name__ == '__main__':
    main()
