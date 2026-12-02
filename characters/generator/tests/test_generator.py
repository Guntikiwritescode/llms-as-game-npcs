"""Generates 300 Macedonian characters with a 255 BC start; each must pass check_character and none may serve Epirus after 272 BC.

Usage: python3 test_generator.py [EVENT_LIST_CSV]   (default: ../events.csv)
"""
import pathlib, random, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
import generate as G
from checks import check_character

EVENTS = sys.argv[1] if len(sys.argv) > 1 else str(pathlib.Path(__file__).resolve().parents[1] / 'events.csv')
common = G.load_common()
events = G.load_events(EVENTS)

mpack = G.load_pack('macedonian')
for idx in range(300):
    rng = random.Random(idx)
    basics = G.make_basics('macedonian', idx, mpack, rng, start_year=255)
    basics['age'] = 45
    ch = G.make_character('macedonian', 2000 + idx, mpack, common, events, basics=basics)
    fails = check_character(ch, G.write_sheet(ch, mpack), mpack, common, events)
    assert not fails, fails
    assert not any(a['faction'] == 'epirus' and a['to_bc'] < 272 for a in ch['allegiance']), ch['allegiance']
print('generator tests passed')
