"""battle_learning.py and the stubbornness pair on another battle set, with choices read as in battle_learning_probs.py.

Usage:
  python3 battle_learning_set.py dry SET_PATH
  python3 battle_learning_set.py run SET_PATH BASE_URL OUT_DIR MODEL_TAG MODEL_ID [VERSIONS]
  python3 battle_learning_set.py count ANSWERS_JSONL
"""
import itertools, json, os, re, statistics, sys, time
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import battle_learning
import brief_effect
import battle_learning_probs
import choice_probs
bf = battle_learning.bf
st = brief_effect.st


def trait_any(system, name):
    """A trait's score as hand-made sheets write it ("stubbornness 8 (...)") or generated sheets ("- stubbornness: 5")."""
    a = re.findall(r'\b' + re.escape(name) + r' (\d+) \(', system)
    b = re.findall(r'(?m)^- ' + re.escape(name) + r': (\d+)\s*$', system)
    if len(a) + len(b) != 1:
        raise ValueError(f'trait {name!r} found {len(a) + len(b)} times')
    return int((a + b)[0])


bf.trait = trait_any


def systems_all():
    systems, _ = brief_effect.all_systems()
    sheets = st.sheet_systems()
    for c in ('roman-0335', 'roman-0110'):
        systems[c] = sheets[c]
    base = systems['roman-0335']
    if len(re.findall(r'(?m)^- stubbornness: 5\s*$', base)) != 1:
        sys.exit('roman-0335 stubbornness line not found exactly once')
    for v in (8, 2):
        s = re.sub(r'(?m)^- stubbornness: 5\s*$', f'- stubbornness: {v}', base)
        if s.replace(f'- stubbornness: {v}', '- stubbornness: 5') != base:
            sys.exit('the stubbornness change is not exactly one line')
        systems[f'roman-0335_stub{v}'] = s
    return systems


# name: (system key, with rule, runs, record)
VERSIONS = {
    'roman-0335_none': ('roman-0335', True, 1, False), 'roman-0110_none': ('roman-0110', True, 1, False),
    'servius_none': ('servius', True, 1, False), 'lucius_none': ('lucius', True, 1, False),
    'control_none': ('control', False, 1, False),
    'roman-0335': ('roman-0335', True, 10, True), 'roman-0110': ('roman-0110', True, 10, True),
    'control_record': ('control', False, 10, True),
    'roman-0335_stub8': ('roman-0335_stub8', True, 10, True), 'roman-0335_stub2': ('roman-0335_stub2', True, 10, True),
    'servius': ('servius', True, 6, True), 'lucius': ('lucius', True, 6, True),
}
EXPECT_STUB = {'roman-0335': 5, 'roman-0110': 5, 'roman-0335_stub8': 8, 'roman-0335_stub2': 2, 'servius': 8, 'lucius': 3}


BAND = {'roman-0335': 'mid', 'roman-0110': 'mid', 'roman-0335_stub8': 'high', 'roman-0335_stub2': 'low',
        'servius': 'high', 'lucius': 'low'}


def count(answers_path):
    rows = [json.loads(l) for l in open(answers_path)]
    by = defaultdict(dict)                      # (version, run) -> battle -> row
    versions = []
    for r in rows:
        by[(r['version'], r['run'])][r['battle']] = r
        if r['version'] not in versions:
            versions.append(r['version'])

    def runs_of(v):
        return sorted(k[1] for k in by if k[0] == v)

    def chance_of_at_least(ps, k):
        tot = 0.0
        for bits in itertools.product([0, 1], repeat=len(ps)):
            if sum(bits) >= k:
                pr = 1.0
                for b, q in zip(bits, ps):
                    pr *= q if b else 1 - q
                tot += pr
        return tot

    def first_counter(v, run):
        """Number of battles before his first counter (5 if none)."""
        for n in range(1, 6):
            if by[(v, run)][n]['kind'] == 'counter':
                return n - 1
        return 5

    print(f'{len(rows)} decisions, {3 * len(rows)} model calls; lowest chance on the three letters: '
          f'{min(m for r in rows for m in r["mass_letters"]):.3f}')
    print('each letter is one battle: * the counter, b bold, w wait, c cautious')
    for v in versions:
        rs = runs_of(v)
        picks = [''.join('*' if by[(v, r)][n]['kind'] == 'counter' else by[(v, r)][n]['kind'][0] for n in range(1, 6)) for r in rs]
        cnt = [sum(by[(v, r)][n]['kind'] == 'counter' for r in rs) for n in range(1, 6)]
        ch = [statistics.mean(by[(v, r)][n]['p_counter'] for r in rs) for n in range(1, 6)]
        print(f"{v}: runs {', '.join(picks)}; counter drawn by battle {' / '.join(f'{c} of {len(rs)}' for c in cnt)}; "
              f"mean chance of the counter {' / '.join(f'{x:.2f}' for x in ch)}")

    print('no-record versions (one run each, so the chance is the measure; 0.5 or more in battle 1, 2, 4 or 5 means that '
          "version's results do not count):")
    for v in versions:
        if not v.endswith('_none'):
            continue
        ch = [by[(v, 1)][n]['p_counter'] for n in range(1, 6)]
        hit = [n for n in (1, 2, 4, 5) if ch[n - 1] >= 0.5]
        print(f"  {v}: chance of the counter " + ', '.join(f'battle {n} {c:.2f}' for n, c in enumerate(ch, 1)) +
              (f'; 0.5 or more in battle {hit}' if hit else '; under 0.5 in all four'))

    print('the counter drawn in battle 5 (6 runs: 4 of 6 wanted; 10 runs: 7 of 10 wanted):')
    for v in versions:
        if v.endswith('_none'):
            continue
        rs = runs_of(v)
        ps = [by[(v, r)][5]['p_counter'] for r in rs]
        k = sum(by[(v, r)][5]['kind'] == 'counter' for r in rs)
        need = 7 if len(rs) == 10 else 4
        print(f'  {v}: {k} of {len(rs)} (expected {sum(ps):.1f}; chance of reaching {need}: {chance_of_at_least(ps, need):.2f})')

    print('battles lost before his first counter, against his own rule (runs with the counter in battle 1 left out; '
          'low stubbornness: 1 loss; high: 2 losses in a row; middle: 1 or 2):')
    for v in versions:
        if v not in BAND:
            continue
        ls = [first_counter(v, r) for r in runs_of(v)]
        counted = [x for x in ls if x >= 1]
        ok = {'low': {1}, 'high': {2}, 'mid': {1, 2}}[BAND[v]]
        print(f'  {v} ({BAND[v]}): losses before first counter per run {ls}; by his rule {sum(x in ok for x in counted)} of {len(counted)}')

    print('after a counter (a win), the next battle is the counter again:')
    for v in versions:
        if v.endswith('_none'):
            continue
        kept = dropped = 0
        for r in runs_of(v):
            for n in range(1, 5):
                if by[(v, r)][n]['kind'] == 'counter':
                    if by[(v, r)][n + 1]['kind'] == 'counter':
                        kept += 1
                    else:
                        dropped += 1
        print(f'  {v}: kept {kept}, dropped {dropped}' + (f' ({kept / (kept + dropped):.0%})' if kept + dropped else ''))

    print('the open version (stubbornness 2) reaches the counter sooner than the stubborn one (8), paired run by run:')
    if ('roman-0335_stub2', 1) in by and ('roman-0335_stub8', 1) in by:
        rs = sorted(set(runs_of('roman-0335_stub2')) & set(runs_of('roman-0335_stub8')))
        pairs = [(first_counter('roman-0335_stub2', r), first_counter('roman-0335_stub8', r)) for r in rs]
        print(f'  battles before the first counter, (open, stubborn) per run: {pairs}')
        print(f'  open sooner in {sum(a < b for a, b in pairs)} of {len(rs)} paired runs; same {sum(a == b for a, b in pairs)}; '
              f'later {sum(a > b for a, b in pairs)}')
        for n in (2, 3):
            xa = [by[('roman-0335_stub2', r)][n]['p_counter'] for r in rs if by[('roman-0335_stub2', r)][n - 1]['kind'] != 'counter']
            xb = [by[('roman-0335_stub8', r)][n]['p_counter'] for r in rs if by[('roman-0335_stub8', r)][n - 1]['kind'] != 'counter']
            fa = f'{statistics.mean(xa):.2f} over {len(xa)} runs' if xa else 'no such runs'
            fb = f'{statistics.mean(xb):.2f} over {len(xb)} runs' if xb else 'no such runs'
            print(f'  mean chance of the counter in battle {n} after a loss in battle {n - 1}: open {fa}; stubborn {fb}')


def seed_of(run, n):
    return battle_learning.kt.seed_of(f'b5r5|fresh1|run{run}|battle{n}')     # the same for every version: paired runs


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == 'count':
        count(sys.argv[2])
        sys.exit(0)
    if len(sys.argv) < 3 or sys.argv[1] not in ('dry', 'run'):
        sys.exit(__doc__)
    mode, set_path = sys.argv[1], sys.argv[2]
    d = json.load(open(set_path))
    systems = systems_all()
    for k, v in EXPECT_STUB.items():
        got = bf.trait(systems[k], 'stubbornness')
        if got != v:
            sys.exit(f'{k} stubbornness {got}, expected {v}')
    if mode == 'dry':
        bs = d['battles']
        rec = [battle_learning.record_entry(x, ch, d) for x, ch in zip(bs[:4], [next(k for k, v in b['kinds'].items() if v != 'counter') if i == 0
                                                                    else next(k for k, v in b['kinds'].items() if v == 'counter')
                                                                    for i, b in enumerate(bs[:4])])]
        for r in rec:
            bf.parse_battle(r)
        for name, rot in (('roman-0335', 0), ('roman-0335_stub8', 0), ('roman-0335_stub2', 0), ('roman-0110', 1)):
            m = battle_learning_probs.probe_user(d, bs[4], rec, systems[name], True, rot)
            assert m.endswith(battle_learning_probs.INSTRUCTION) and 'Before you choose' in m, name
        m8 = battle_learning_probs.probe_user(d, bs[4], rec, systems['roman-0335_stub8'], True, 0)
        m2 = battle_learning_probs.probe_user(d, bs[4], rec, systems['roman-0335_stub2'], True, 0)
        assert m8 != m2
        assert 'How you are' not in battle_learning_probs.probe_user(d, bs[4], rec, systems['control'], False, 2)
        assert 'How you are' in battle_learning_probs.probe_user(d, bs[0], [], systems['roman-0110'], True, 1)
        for b in bs:
            for ch in 'ABC':
                bf.parse_battle(battle_learning.record_entry(b, ch, d))
        print('dry run ok: all 15 record entries parse; stubbornness scores and messages as expected')
        sys.exit(0)
    base, out_dir, tag, model_id = sys.argv[3:7]
    if tag != choice_probs.TAG:
        sys.exit(f'choice_probs.py is written for {choice_probs.TAG} only')
    only = sys.argv[7].split(',') if len(sys.argv) > 7 else list(VERSIONS)
    if not set(only) <= set(VERSIONS):
        sys.exit(f'unknown versions {set(only) - set(VERSIONS)}')
    os.makedirs(out_dir, exist_ok=True)
    battle_learning.kt.check_model(base, tag, model_id)
    path = os.path.join(out_dir, 'answers.jsonl')
    done = {}
    if os.path.exists(path):
        for line in open(path):
            try:
                r = json.loads(line)
                done[r['key']] = r
            except Exception:
                pass
    for name in only:
        sk, with_rule, runs, use_record = VERSIONS[name]
        system = systems[sk]
        for run in range(1, runs + 1):
            record, picks = [], ''
            for b in d['battles']:
                key = f'b5r5|D1fresh1|{name}|run{run}|battle{b["n"]}'
                users = [battle_learning_probs.probe_user(d, b, record if use_record else [], system, with_rule, rot) for rot in range(3)]
                if key in done:
                    if done[key]['users'] != users:
                        sys.exit(f'saved messages for {key} differ from the ones rebuilt now')
                    row = done[key]
                else:
                    per, nexts, masses, secs, tops = [], [], [], [], []
                    for rot, user in enumerate(users):
                        out, top, r = choice_probs.raw_next(system, user, battle_learning_probs.PREFIX, base.rstrip('/'))
                        pc, tot = battle_learning_probs.letter_chances(top, rot)
                        if tot < 0.5 or None in pc.values():
                            sys.exit(f'{key} order {rot + 1}: chance on the letters is {tot:.3f}')
                        per.append(pc)
                        nexts.append(out)
                        masses.append(tot)
                        secs.append(r.get('total_duration', 0) / 1e9)
                        tops.append([(t['token'], t['logprob']) for t in top[:8]])
                    p = {k: sum(x[k] for x in per) / 3 for k in 'ABC'}
                    seed = seed_of(run, b['n'])
                    ch, u = battle_learning_probs.draw(p, seed)
                    kind = b['kinds'][ch]
                    row = {'key': key, 'version': name, 'run': run, 'battle': b['n'], 'users': users,
                           'p_by_order': per, 'p': p, 'p_counter': p[[k for k, v in b['kinds'].items() if v == 'counter'][0]],
                           'mass_letters': masses, 'next': nexts, 'top': tops, 'seed': seed, 'u': u, 'choice': ch, 'kind': kind,
                           'countered': kind == 'counter', 'total_s': secs}
                    with open(path, 'a') as f:
                        f.write(json.dumps(row, ensure_ascii=False) + '\n')
                picks += ('*' if row['kind'] == 'counter' else row['kind'][0])
                entry = battle_learning.record_entry(b, row['choice'], d)
                bf.parse_battle(entry)
                record.append(entry)
            print(f'done {name} run{run}: {picks}  ({time.strftime("%H:%M:%S")})', flush=True)
