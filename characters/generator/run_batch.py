"""Generate a batch of characters and check them; write characters.jsonl and the sheets to OUT_DIR.

Usage: python3 run_batch.py [EVENT_LIST_CSV OUT_DIR [N_PER_CULTURE]]   (defaults: events.csv, characters/batch, 400)
"""
import json, pathlib, random, sys
import generate as G
from checks import check_character, check_batch_ties

CULTURES = ['roman', 'carthaginian', 'macedonian']


def build_batch(events, common, packs, n):
    chars, failed = [], []
    for culture in CULTURES:
        pack = packs[culture]
        for idx in range(n):
            ok = False
            # no two living characters with the same name in the same house
            basics = G.make_basics(culture, idx, pack, random.Random(G.seed_for(culture, idx)))
            taken = {(c['name'], c['family']) for c in chars}
            fam, house = basics['family'].rsplit(' (house ', 1)
            k = int(house.rstrip(')'))
            while (basics['name'], basics['family']) in taken:
                k += 1
                basics['family'] = f'{fam} (house {k})'
            for attempt in range(common['variety']['max_rebuilds'] + 1):
                ch = G.make_character(culture, idx, pack, common, events, attempt=attempt, basics=basics)
                fails = check_character(ch, G.write_sheet(ch, pack), pack, common, events, chars)
                if not fails:
                    ok = True
                    break
            (chars if ok else failed).append(ch if ok else {'id': ch['id'], 'fails': fails})
    G.connect(chars, common, random.Random(2026))
    late = []
    ties = check_batch_ties(chars, common, events)
    for ch in chars:
        f = check_character(ch, G.write_sheet(ch, packs[ch['culture']]), packs[ch['culture']], common, events, [])
        f += ties.get(ch['id'], [])
        if f:
            late.append((ch['id'], f))
    return chars, failed, late


def main():
    here = pathlib.Path(__file__).resolve().parent
    csv_path = sys.argv[1] if len(sys.argv) > 1 else str(here / 'events.csv')
    out_dir = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else here.parent / 'batch'
    n = int(sys.argv[3]) if len(sys.argv) > 3 else 400
    out_dir.mkdir(parents=True, exist_ok=True)
    common = G.load_common()
    packs = {c: G.load_pack(c) for c in CULTURES}
    events = G.load_events(csv_path)
    chars, failed, late = build_batch(events, common, packs, n)
    with open(out_dir / 'characters.jsonl', 'w', encoding='utf-8') as f:
        for c in chars:
            f.write(json.dumps(c, ensure_ascii=False) + '\n')
    sheets = out_dir / 'sheets'
    sheets.mkdir(exist_ok=True)
    for c in chars:
        (sheets / f"{c['id']}.md").write_text(G.write_sheet(c, packs[c['culture']]), encoding='utf-8')
    for c in failed:
        print('failed after rebuilds:', c['id'], c['fails'][:3])
    for cid, f in late:
        print('failed:', cid, f[:3])
    if failed or late:
        sys.exit(1)


if __name__ == '__main__':
    main()
