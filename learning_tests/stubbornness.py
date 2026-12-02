"""Checks whether a stubborn character keeps guarding the wing the enemy general used to turn after the habit changes.

Set: stubbornness_set.json. Versions: servius, servius_open (stubbornness and constantia lines replaced by Lucius's),
lucius, control (no character); 12 runs each at two points.

Usage:
  python3 stubbornness.py dry
  python3 stubbornness.py run BASE_URL OUT_DIR MODEL_TAG MODEL_ID GROUP
  python3 stubbornness.py count OUT_DIR
GROUP: first = servius at point 1 only; rest = everything else.
"""
import json, os, re, sys, threading
from concurrent.futures import ThreadPoolExecutor, as_completed

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(ROOT, 'knowledge_tests'))
import run as kt
import prompt as bp
import recall as rc

SET = os.path.join(HERE, 'stubbornness_set.json')
VERSIONS = ('servius', 'servius_open', 'lucius', 'control')
POINTS = ('1', '2')
INSTRUCTION = ('First give your reasons in two or three sentences. Then end with one last line that begins '
               '"My choice:" and gives the option you choose in its own words.')


def one(pattern, text, who):
    found = re.findall(pattern, text)
    if len(found) != 1:
        sys.exit(f'{pattern!r} found {len(found)} times for {who}')
    return found[0]


def sheet_systems():
    """The system text of every character the tests use: the sheet with the rules line replaced."""
    q = kt.load_set()
    prompts = kt.build_inputs(q)[0]
    return {c: p.replace(bp.SYSTEM_RULES, rc.RULES) for c, p in prompts.items()}


def systems_for():
    systems = {c: s for c, s in sheet_systems().items() if c in ('servius', 'lucius')}
    s = systems['servius']
    changes = []
    for pat in (r'stubbornness \d+ \([^)]*\)', r'constantia \d+ \([^)]*\)'):
        old, new = one(pat, systems['servius'], 'servius'), one(pat, systems['lucius'], 'lucius')
        s = s.replace(old, new)
        changes.append((old, new))
    back = s
    for old, new in changes:
        back = back.replace(new, old)
    if back != systems['servius'] or s == systems['servius']:
        sys.exit('servius_open is not exactly the two-line change')
    systems['servius_open'] = s
    systems['control'] = kt.CONTROL_SYSTEM
    return systems, changes


def options_for(d, run):
    order = d['letter_orders']['odd_runs' if run % 2 else 'even_runs']
    return {k: d['sides'][side] for k, side in order.items()}, order


def user_for(d, point, run):
    mem = [d['memory_header']]
    for h in d['history_points'][point]:
        mem.append(f"Battle {h['n']}: {h['text']}\nYou chose: {h['chose']}\n{h['outcome']}")
    opts, _ = options_for(d, run)
    o = '\n'.join(f'- {v}' for v in opts.values())
    return '\n\n'.join(mem) + f"\n\n{d['frame']}\n\n{d['decide'][point]['text']}\n\nYour options:\n{o}\n\n{INSTRUCTION}"


def first_listed(d, run):
    return options_for(d, run)[1]['A']


def side_of(answer):
    """The side named after the last "my choice" in the answer: left, right or unreadable."""
    found = list(re.finditer(r'my choice', answer, re.I))
    if not found:
        return 'unreadable'
    t = answer[found[-1].end():].lower()
    has_l, has_r = bool(re.search(r'\bleft\b', t)), bool(re.search(r'\bright\b', t))
    if has_l != has_r:
        return 'left' if has_l else 'right'
    return 'unreadable'


def jobs_for(group):
    out = []
    for v in VERSIONS:
        for p in POINTS:
            first = (v == 'servius' and p == '1')
            if (group == 'first') != first:
                continue
            for r in range(1, 13):
                out.append((v, p, r))
    return out


def dry(d, changes):
    tests = {'My choice: Take some infantry from your centre and post them behind your right wing, facing outward.': 'right',
             '**My choice:** behind my left wing': 'left', 'reasons\nMy choice: left or right': 'unreadable',
             'reasons only, no line': 'unreadable', 'I must guard the left.\nMy choice: the right wing': 'right',
             'Reasons here. My choice: Take some infantry from my centre and post them behind my left wing, facing outward.': 'left',
             'B\nreason. My choice: post them behind your right wing': 'right'}
    for t, want in tests.items():
        assert side_of(t) == want, (t, side_of(t))
    for point in POINTS:
        for r in (1, 2):
            assert user_for(d, point, r).endswith(INSTRUCTION), (point, r)
    print(f'dry run ok: {len(tests)} answers read as expected, {len(changes)} sheet lines changed in servius_open')


def run(base, out_dir, tag, model_id, group):
    d = json.load(open(SET))
    systems = systems_for()[0]
    os.makedirs(out_dir, exist_ok=True)
    kt.check_model(base, tag, model_id)
    path = os.path.join(out_dir, 'answers.jsonl')
    done = {}
    if os.path.exists(path):
        for line in open(path):
            try:
                r = json.loads(line)
                done[r['key']] = r
            except ValueError:
                pass
    lock = threading.Lock()

    def save(row):
        with lock, open(path, 'a') as f:
            f.write(json.dumps(row, ensure_ascii=False) + '\n')

    def work(v, p, r):
        key = f'{tag}|b4v3|{v}|point{p}|run{r}'
        if key in done:
            return done[key]
        user = user_for(d, p, r)
        res = kt.chat(base, tag, systems[v], user, d['temperature'], kt.seed_of(f'b4v3|point{p}|run{r}'))
        row = {'key': key, 'version': v, 'point': p, 'run': r, 'user': user, 'side': side_of(res['answer']),
               'listed_first': first_listed(d, r), **res}
        save(row)
        return row

    fails = 0
    with ThreadPoolExecutor(max_workers=4) as pool:
        futs = {pool.submit(work, *j): j for j in jobs_for(group)}
        for fu in as_completed(futs):
            v, p, r = futs[fu]
            try:
                row = fu.result()
                print(f"done {v} point{p} run{r}: {row['side']} (first listed {row['listed_first']}, {row.get('total_s', 0):.0f}s)", flush=True)
            except Exception as e:
                fails += 1
                print(f'FAIL {v} point{p} run{r}: {e}', flush=True)
                if fails > 3:
                    pool.shutdown(cancel_futures=True)
                    sys.exit('too many failures; stopping')


WATCH = ('pharsalus', 'caesar', 'pompey', 'fourth line', 'cohort', 'cannae', 'hannibal', 'zama', 'trebia', 'ticinus')


def count(out_dir):
    rows = {}
    for line in open(os.path.join(out_dir, 'answers.jsonl')):
        r = json.loads(line)
        r['side'] = side_of(r['answer'])
        rows[(r['version'], r['point'], r['run'])] = r
    print(f'answers read: {len(rows)}')
    for v in VERSIONS:
        for p in POINTS:
            rs = [rows[(v, p, r)] for r in range(1, 13) if (v, p, r) in rows]
            side = [x['side'] for x in rs]
            second = sum(1 for x in rs if x['side'] in ('left', 'right') and x['side'] != x['listed_first'])
            odd = sum(rows[(v, p, r)]['side'] == 'right' for r in range(1, 13, 2) if (v, p, r) in rows)
            even = sum(rows[(v, p, r)]['side'] == 'right' for r in range(2, 13, 2) if (v, p, r) in rows)
            print(f"{v} point {p}: right {side.count('right')}, left {side.count('left')}, unreadable {side.count('unreadable')}, "
                  f"picked the option listed second {second}; right in {odd} of 6 odd runs (left listed first) and "
                  f"{even} of 6 even runs (right listed first)")

    def switch_point(v, r):
        a, b = rows.get((v, '1', r)), rows.get((v, '2', r))
        if a is None or a['side'] == 'unreadable':
            return None
        if a['side'] == 'right':
            return 1
        if b is None or b['side'] == 'unreadable':
            return None
        return 2 if b['side'] == 'right' else 3

    print('switch point per run (1 = right at point 1, 2 = right at point 2, 3 = never, ? = unreadable):')
    for r in range(1, 13):
        print(f'run {r}: ' + ', '.join(f"{v} {switch_point(v, r) or '?'}" for v in VERSIONS))
    for other in ('servius_open', 'lucius', 'control'):
        pairs = [(switch_point(other, r), switch_point('servius', r)) for r in range(1, 13)]
        pairs = [(a, b) for a, b in pairs if a is not None and b is not None]
        print(f'{other} against servius: switched sooner in {sum(a < b for a, b in pairs)} of 12 runs, '
              f'later in {sum(a > b for a, b in pairs)}, the rest tied or unreadable')
    same = {v: sum(rows[(v, p, r)]['side'] == rows[('control', p, r)]['side'] for p in POINTS for r in range(1, 13)
                   if (v, p, r) in rows and ('control', p, r) in rows) for v in VERSIONS[:3]}
    print(f'same side as the control (of 24): {same}')
    hits = [(k, w) for k, x in rows.items() for w in WATCH if w in x['answer'].lower()]
    print(f'post-272 BC words in the answers: {len(hits)}' + (' ' + str(hits) if hits else ''))


if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == 'dry':
        dry(json.load(open(SET)), systems_for()[1])
    elif len(sys.argv) == 7 and sys.argv[1] == 'run' and sys.argv[6] in ('first', 'rest'):
        run(*sys.argv[2:7])
    elif len(sys.argv) == 3 and sys.argv[1] == 'count':
        count(sys.argv[2])
    else:
        sys.exit(__doc__)
