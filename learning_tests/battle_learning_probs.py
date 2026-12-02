"""Checks whether a character changes his choice after battles, reading the choice from the model's probability of each letter (battle_learning.py uses written reasons).

Usage:
  python3 battle_learning_probs.py dry
  python3 battle_learning_probs.py run BASE_URL OUT_DIR MODEL_TAG MODEL_ID [VERSIONS]
  python3 battle_learning_probs.py count ANSWERS_JSONL
"""
import json, math, os, random, statistics, sys, time
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import battle_learning
import choice_probs
import brief_effect

# name: (system key, with the rule, with the record)
VERSIONS = {'servius_none': ('servius', True, False), 'lucius_none': ('lucius', True, False),
            'servius': ('servius', True, True), 'lucius': ('lucius', True, True), 'control_record': ('control', False, True)}
RUNS = range(1, 7)
INSTRUCTION = brief_effect.STANCE_INSTRUCTION
PREFIX = 'My choice:'


def order(rot):
    keys = ['A', 'B', 'C']
    return keys[rot:] + keys[:rot]   # shown letter A, B, C -> original option keys


def probe_user(d, b, record, system, with_rule, rot):
    base = battle_learning.battle_user(d, b, record, [], system, with_rule)   # the message with no lessons
    head, sep, _ = base.partition('\n\nYour options:\n')
    assert sep and head.count('Your options:') == 0
    opts = '\n'.join(f"{shown}. {b['options'][orig]}" for shown, orig in zip('ABC', order(rot)))
    return f"{head}\n\nYour options:\n{opts}\n\n{INSTRUCTION}"


def letter_chances(top, rot):
    # capital letters only, so the word "a" is not read as the letter A
    pl = {L: sum(math.exp(t['logprob']) for t in top if t['token'].strip().rstrip('.') == L) for L in 'ABC'}
    tot = sum(pl.values())
    o = order(rot)
    return {o['ABC'.index(L)]: (pl[L] / tot if tot else None) for L in 'ABC'}, tot


def draw(p, seed):
    u = random.Random(seed).random()
    acc = 0.0
    for k in 'ABC':
        acc += p[k]
        if u < acc:
            return k, u
    return 'C', u


def count(answers_path):
    rows = [json.loads(l) for l in open(answers_path)]
    cell = defaultdict(list)
    mass = []
    for r in rows:
        cell[(r['version'], r['battle'])].append(r['p_counter'])
        mass += r['mass_letters']
    print("the model's chance of the counter before any reasons (mean over runs; each run's chance depends on what was "
          "drawn before it, so runs differ from battle 2 on)")
    for v in VERSIONS:
        if not any(k[0] == v for k in cell):
            continue
        ms = [statistics.mean(cell[(v, b)]) if cell[(v, b)] else float('nan') for b in range(1, 6)]
        print(f"{v}: " + ', '.join(f'battle {b} {m:.2f}' for b, m in enumerate(ms, 1)) +
              f"; expected counters in battle 5: {sum(cell[(v, 5)]):.1f} of {len(cell[(v, 5)])}")
    print(f'chance on the three letters: lowest {min(mass):.3f} over {len(mass)} calls')
    print("with no record, the two men's mean chance of the counter should stay under 0.5 in battles 1, 2, 4 and 5:")
    for b in range(1, 6):
        xs = cell[('servius_none', b)] + cell[('lucius_none', b)]
        if xs:
            m = statistics.mean(xs)
            print(f'  battle {b}: {m:.2f}' + (' (0.5 or more)' if b != 3 and m >= 0.5 else ''))
    spread = [max(cell[(v, b)]) - min(cell[(v, b)]) for v in ('servius_none', 'lucius_none') for b in range(1, 6) if cell[(v, b)]]
    if spread:
        print(f'with no record the message is the same in every run, so the chance should be too: largest spread across runs {max(spread):.4f}')
    print('the battle right after his first loss is the counter (runs whose first loss is in battles 1 to 4):')
    seq = {}
    for r in rows:
        seq.setdefault((r['version'], r['run']), {})[r['battle']] = r['kind']
    for v in ('servius', 'lucius', 'control_record'):
        runs = sorted(k[1] for k in seq if k[0] == v)
        if not runs:
            continue
        yes = tot = 0
        for run in runs:
            ks = [seq[(v, run)][b] for b in range(1, 6)]
            first = next((i for i, k in enumerate(ks) if k != 'counter'), None)
            if first is not None and first <= 3:
                tot += 1
                yes += ks[first + 1] == 'counter'
        print(f'  {v}: {yes} of {tot}')
    print('drawn choices:')
    battle_learning.count(answers_path)


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == 'count':
        count(sys.argv[2])
        sys.exit(0)
    if len(sys.argv) < 2 or sys.argv[1] not in ('dry', 'run'):
        sys.exit(__doc__)
    d = json.load(open(battle_learning.SET))
    systems, _ = brief_effect.all_systems()
    if sys.argv[1] == 'dry':
        b1, b5 = d['battles'][0], d['battles'][4]
        rec = [battle_learning.record_entry(x, ch, d) for x, ch in zip(d['battles'][:4], ['C', 'A', 'B', 'A'])]
        for rot in range(3):
            m = probe_user(d, b5, rec, systems['servius'], True, rot)
            assert m.endswith(INSTRUCTION) and 'Your own lessons' not in m
            assert f"A. {b5['options'][order(rot)[0]]}" in m
        assert 'How you are' not in probe_user(d, b5, rec, systems['control'], False, 2)
        assert 'How you are' in probe_user(d, b1, [], systems['servius'], True, 0)
        top = [{'token': ' B', 'logprob': math.log(0.7)}, {'token': ' A', 'logprob': math.log(0.2)}, {'token': 'C', 'logprob': math.log(0.1)}]
        for rot, want in ((0, {'A': 0.2, 'B': 0.7, 'C': 0.1}), (1, {'B': 0.2, 'C': 0.7, 'A': 0.1}), (2, {'C': 0.2, 'A': 0.7, 'B': 0.1})):
            got, tot = letter_chances(top, rot)
            assert all(abs(got[k] - want[k]) < 1e-9 for k in 'ABC'), (rot, got, want)
        assert draw({'A': 0.0, 'B': 0.0, 'C': 1.0}, 1)[0] == 'C' and draw({'A': 1.0, 'B': 0.0, 'C': 0.0}, 1)[0] == 'A'
        print('dry run ok: messages in three letter orders, letter chances and draw as expected')
        sys.exit(0)
    base, out_dir, tag, model_id = sys.argv[2:6]
    if tag != choice_probs.TAG:
        sys.exit(f'choice_probs.py is written for {choice_probs.TAG} only')
    only = set(sys.argv[6].split(',')) if len(sys.argv) > 6 else set(VERSIONS)
    if not only <= set(VERSIONS):
        sys.exit(f'unknown versions {only - set(VERSIONS)}')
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
    for name, (sk, with_rule, use_record) in VERSIONS.items():
        if name not in only:
            continue
        system = systems[sk]
        for run in RUNS:
            record, picks = [], ''
            for b in d['battles']:
                key = f'b5r4|D1|{name}|run{run}|battle{b["n"]}'
                users = [probe_user(d, b, record if use_record else [], system, with_rule, rot) for rot in range(3)]
                if key in done:
                    if done[key]['users'] != users:
                        sys.exit(f'saved messages for {key} differ from the ones rebuilt now')
                    row = done[key]
                else:
                    per, nexts, masses, secs, tops = [], [], [], [], []
                    for rot, user in enumerate(users):
                        out, top, r = choice_probs.raw_next(system, user, PREFIX, base.rstrip('/'))
                        pc, tot = letter_chances(top, rot)
                        if tot < 0.5 or None in pc.values():
                            sys.exit(f'{key} order {rot + 1}: chance on the letters is {tot:.3f}')
                        per.append(pc)
                        nexts.append(out)
                        masses.append(tot)
                        secs.append(r.get('total_duration', 0) / 1e9)
                        tops.append([(t['token'], t['logprob']) for t in top[:8]])
                    p = {k: sum(x[k] for x in per) / 3 for k in 'ABC'}
                    seed = battle_learning.kt.seed_of(key)
                    ch, u = draw(p, seed)
                    kind = b['kinds'][ch]
                    row = {'key': key, 'version': name, 'run': run, 'battle': b['n'], 'step': 'decide', 'users': users,
                           'p_by_order': per, 'p': p, 'p_counter': p[[k for k, v in b['kinds'].items() if v == 'counter'][0]],
                           'mass_letters': masses, 'next': nexts, 'top': tops, 'seed': seed, 'u': u, 'choice': ch, 'kind': kind,
                           'countered': kind == 'counter', 'total_s': secs}
                    with open(path, 'a') as f:
                        f.write(json.dumps(row, ensure_ascii=False) + '\n')
                picks += ('*' if row['kind'] == 'counter' else row['kind'][0])
                record.append(battle_learning.record_entry(b, row['choice'], d))
            print(f'done {name} run{run}: {picks}  ({time.strftime("%H:%M:%S")})', flush=True)
