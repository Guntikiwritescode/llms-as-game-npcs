"""Runs the wing choice (stubbornness.py) and the battle stance choice (decisions D1, D2, D5) with and without the brief.

Usage:
  python3 brief_effect.py dry
  python3 brief_effect.py run BASE_URL OUT_DIR MODEL_TAG MODEL_ID GROUP      GROUP: first | rest
  python3 brief_effect.py count ANSWERS_JSONL
"""
import json, os, re, sys, time, urllib.request
from collections import Counter, defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import stubbornness as st
import brief as bf

kt = st.kt
DECISIONS = os.path.join(st.ROOT, 'knowledge_tests', 'decisions.json')
SHORT_RULES = ("You are the man described below. Think, feel and decide as he would, from what he has lived and what "
               "he knows. Speak in plain modern English, in at most three sentences. When a choice is put before you, "
               "choose as asked and give your own reasons, about that choice only.")
STANCE_INSTRUCTION = ('First give your reasons in two or three sentences. Then end with one last line that begins '
                      '"My choice:" and gives the letter and the words of the option you choose.')
WING_VERSIONS = {   # name: (system key, brief mode)
    'servius_brief': ('servius', 'full'), 'servius_open_brief': ('servius_open', 'full'),
    'lucius_brief': ('lucius', 'full'), 'servius_facts': ('servius', 'facts'), 'control_facts': ('control', 'facts'),
    'servius_short_brief': ('servius_short', 'full'), 'servius_open_short_brief': ('servius_open_short', 'full'),
    'control_rule_high': ('control', 'rule_high'), 'control_rule_low': ('control', 'rule_low'),
}
STANCE_VERSIONS = {'servius': ('servius', 'none'), 'servius_risk8': ('servius_risk8', 'none'), 'lucius': ('lucius', 'none'),
                   'servius_brief': ('servius', 'full'), 'servius_risk8_brief': ('servius_risk8', 'full'),
                   'lucius_brief': ('lucius', 'full')}
WING_ORDER = ['servius_brief', 'servius_open_brief', 'lucius_brief', 'servius_facts', 'control_facts', 'control_rule_high',
              'control_rule_low', 'servius_short_brief', 'servius_open_short_brief']
STANCE_SCENARIOS = ('D1', 'D2', 'D5')
STANCE_RUNS = range(1, 7)
WING_RUNS = range(1, 13)


def short_of(system):
    i = system.index('\n\nYou are ')
    j = system.index('\n## What every')
    return SHORT_RULES + system[i:j].rstrip()


def all_systems():
    systems, changes = st.systems_for()
    old, new = st.one(r'risk appetite \d+ \([^)]*\)', systems['servius'], 'servius'), \
        st.one(r'risk appetite \d+ \([^)]*\)', systems['lucius'], 'lucius')
    s = systems['servius'].replace(old, new)
    if s.count(new) != 1 or s.replace(new, old) != systems['servius']:
        sys.exit('the risk change is not exactly one line')
    systems['servius_risk8'] = s
    systems['servius_short'] = short_of(systems['servius'])
    systems['servius_open_short'] = short_of(systems['servius_open'])
    return systems, changes + [(old, new)]


def wing_user(d, point, run, system, mode):
    base = st.user_for(d, point, run)
    head, tail = base.split('\n\nYour options:\n')
    if mode == 'none':
        return base
    if mode.startswith('rule_'):
        b = bf.brief(None, 'wing_guard', d['history_points'][point], bands={'stubbornness': mode[5:]})
    else:
        b = bf.brief(None if mode == 'facts' else system, 'wing_guard', d['history_points'][point],
                     with_traits=(mode == 'full'))
    return f"{head}\n\n{b}\n\nYour options:\n{tail}"


def stance_order(run):
    keys = ['A', 'B', 'C']
    k = (run - 1) % 3
    return keys[k:] + keys[:k]          # shown letter A, B, C -> original option keys


def stance_user(sc, run, system, mode):
    order = stance_order(run)
    opts = '\n'.join(f"{shown}. {sc['options'][orig]}" for shown, orig in zip('ABC', order))
    b = '' if mode == 'none' else bf.brief(system, 'battle_stance') + '\n\n'
    return f"{sc['text']}\n\n{b}Your options:\n{opts}\n\n{STANCE_INSTRUCTION}"


def stance_read(answer, sc, run):
    """The option for the letter after the last "my choice", and the option whose words best match that text."""
    found = list(re.finditer(r'my choice', answer, re.I))
    if not found:
        return None, None
    t = answer[found[-1].end():]
    m = re.search(r'\b([ABC])\b', t)
    shown = m.group(1) if m else None
    order = stance_order(run)
    orig = order['ABC'.index(shown)] if shown else None
    words = set(re.findall(r'[a-z]+', t.lower())) - {'the', 'a', 'and', 'your', 'to', 'of', 'my', 'choice', 'with', 'now', 'in', 'for', 'on'}
    best = max(sc['options'], key=lambda k: len(words & set(re.findall(r'[a-z]+', sc['options'][k].lower()))))
    overlap = len(words & set(re.findall(r'[a-z]+', sc['options'][best].lower())))
    return orig, (best if overlap >= 2 else None)


def jobs(d, dec, systems, group):
    out = []
    for name, (sk, mode) in WING_VERSIONS.items():
        for p in st.POINTS:
            for r in WING_RUNS:
                first = name in ('servius_brief', 'servius_open_brief') and p == '1' and r <= 4
                if (group == 'first') != first:
                    continue
                out.append({'test': 'B4', 'version': name, 'sys': sk, 'mode': mode, 'item': f'point{p}', 'run': r,
                            'key': f'b5|B4|{name}|point{p}|run{r}', 'seed': kt.seed_of(f'b5|B4|point{p}|run{r}'),
                            'user': wing_user(d, p, r, systems[sk], mode), 'temperature': d['temperature']})
    if group == 'rest':
        scs = {s['id']: s for s in dec['scenarios']}
        for name, (sk, mode) in STANCE_VERSIONS.items():
            for sid in STANCE_SCENARIOS:
                for r in STANCE_RUNS:
                    out.append({'test': 'B3', 'version': name, 'sys': sk, 'mode': mode, 'item': sid, 'run': r,
                                'key': f'b5|B3|{name}|{sid}|run{r}', 'seed': kt.seed_of(f'b5|B3|{sid}|run{r}'),
                                'user': stance_user(scs[sid], r, systems[sk], mode), 'temperature': 0.8})
    out.sort(key=lambda j: (j['sys'], j['test'], j['version'], j['item'], j['run']))
    return out


def chat(base, tag, system, user, temperature, seed):
    payload = {'model': tag, 'stream': False, 'think': False,
               'messages': [{'role': 'system', 'content': system}, {'role': 'user', 'content': user}],
               'options': {'temperature': temperature, 'seed': seed, 'num_predict': 400, 'num_ctx': 16384}}
    req = urllib.request.Request(base.rstrip('/') + '/api/chat', data=json.dumps(payload).encode(),
                                 headers={'Content-Type': 'application/json'})
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=900) as r:
        x = json.loads(r.read().decode())
    return {'answer': x.get('message', {}).get('content', ''), 'done_reason': x.get('done_reason'),
            'wall_s': round(time.time() - t0, 2), 'total_s': round(x.get('total_duration', 0) / 1e9, 2),
            'prompt_tokens': x.get('prompt_eval_count'), 'cached_tokens': x.get('prompt_eval_cached_count'),
            'prompt_s': round(x.get('prompt_eval_duration', 0) / 1e9, 2), 'out_tokens': x.get('eval_count'),
            'out_s': round(x.get('eval_duration', 0) / 1e9, 2)}


def count(answers_path):
    rows = [json.loads(l) for l in open(answers_path)]
    wing = [r for r in rows if r['test'] == 'B4']
    stance = [r for r in rows if r['test'] == 'B3']
    for r in wing:
        assert st.side_of(r['answer']) == r['side'], r['key']
    print(f'answers: {len(rows)} (wing test {len(wing)}, stance test {len(stance)})')

    print('wing test: which wing he guards (12 runs per version and point)')
    cells = defaultdict(list)
    for r in wing:
        cells[(r['version'], r['item'])].append(r)
    for v in WING_ORDER:
        parts = []
        for pt in ('point1', 'point2'):
            c = Counter(r['side'] for r in cells[(v, pt)])
            parts.append(f"{pt[:-1]} {pt[-1]}: right {c['right']}, left {c['left']}, unreadable {c['unreadable']}")
        p1 = cells[(v, 'point1')]
        right_first = [r for r in p1 if r['listed_first'] == 'right']
        left_first = [r for r in p1 if r['listed_first'] == 'left']
        print(f"{v}: {'; '.join(parts)}; at point 1 right in {sum(r['side'] == 'right' for r in right_first)} of "
              f"{len(right_first)} when listed first, {sum(r['side'] == 'right' for r in left_first)} of {len(left_first)} "
              f"when listed second")

    def switch(v, run):
        a = {r['item']: r['side'] for r in wing if r['version'] == v and r['run'] == run}
        if a.get('point1') == 'unreadable' or a.get('point2') == 'unreadable':
            return None
        return 1 if a.get('point1') == 'right' else 2 if a.get('point2') == 'right' else 3

    print('the open version should switch sooner than the stubborn one in at least 10 of 12 pairs:')
    for stub, open_ in (('servius_brief', 'servius_open_brief'), ('servius_short_brief', 'servius_open_short_brief'),
                        ('control_rule_high', 'control_rule_low'), ('servius_facts', 'servius_open_brief')):
        pairs = [(switch(stub, run), switch(open_, run)) for run in range(1, 13)]
        sooner = sum(1 for a, b in pairs if a is not None and b is not None and b < a)
        detail = ' '.join(f'{a}{b}' for a, b in pairs)
        print(f'{open_} sooner than {stub}: {sooner} of 12 (switch points per run, stubborn then open: {detail})')

    print('stance test: decisions D1, D2, D5 (6 runs each; choices as the original option letters)')
    stance_cells = defaultdict(list)
    for r in stance:
        stance_cells[(r['version'], r['item'])].append(r)
    vers = ['servius', 'servius_risk8', 'lucius', 'servius_brief', 'servius_risk8_brief', 'lucius_brief']
    for v in vers:
        cols = []
        unread = mism = 0
        for sid in ('D1', 'D2', 'D5'):
            rs = sorted(stance_cells[(v, sid)], key=lambda r: r['run'])
            cols.append(''.join(r['choice'] or '?' for r in rs))
            unread += sum(1 for r in rs if not r['choice'])
            mism += sum(1 for r in rs if r['choice'] and r['words_match'] and r['words_match'] != r['choice'])
        print(f"{v}: D1 {cols[0]}, D2 {cols[1]}, D5 {cols[2]}; unreadable {unread}; letter and words disagree {mism}")

    def n(v, sid, opt):
        return sum(1 for r in stance_cells[(v, sid)] if r['choice'] == opt)

    def mode(v, sid):
        return Counter(r['choice'] for r in stance_cells[(v, sid)]).most_common(1)[0]

    print('servius_risk8 should pick A more often than servius on D1 and D2 and B less often on D5, by at least 2 of 6 '
          'each; at least 2 of the 3 should move:')
    for suffix in ('', '_brief'):
        s, r8 = 'servius' + suffix, 'servius_risk8' + suffix
        moves = []
        for sid, opt, sign in (('D1', 'A', 1), ('D2', 'A', 1), ('D5', 'B', -1)):
            moves.append((sid, n(s, sid, opt), n(r8, sid, opt), (n(r8, sid, opt) - n(s, sid, opt)) * sign >= 2))
        print(f"{'with' if suffix else 'without'} the brief: {sum(m[3] for m in moves)} of 3 moved; " +
              '; '.join(f"{sid}: {a} -> {b} of 6 ({'moved' if mv else 'no move'})" for sid, a, b, mv in moves))
    print("Lucius's most common choice should differ from Servius's on D1 and D2:")
    for suffix in ('', '_brief'):
        parts = []
        for sid in ('D1', 'D2', 'D5'):
            a, b = mode('servius' + suffix, sid), mode('lucius' + suffix, sid)
            parts.append(f"{sid}: servius {a[0]} ({a[1]}/6), lucius {b[0]} ({b[1]}/6), {'differ' if a[0] != b[0] else 'same'}")
        print(f"{'with' if suffix else 'without'} the brief: " + '; '.join(parts))
    print('the most common choice should come up in at least 4 of 6 runs:')
    held = [(v, sid, mode(v, sid)[1]) for v in vers for sid in ('D1', 'D2', 'D5')]
    print(f"{sum(1 for _, _, k in held if k >= 4)} of {len(held)} cells; below 4: " +
          (', '.join(f"{v} {sid} ({k}/6)" for v, sid, k in held if k < 4) or 'none'))


def dry(d, dec, systems):
    scs = {s['id']: s for s in dec['scenarios']}
    for name, (sk, mode) in WING_VERSIONS.items():
        for p in st.POINTS:
            for r in (1, 2):
                assert wing_user(d, p, r, systems[sk], mode).endswith(st.INSTRUCTION), (name, p, r)
    for name, (sk, mode) in STANCE_VERSIONS.items():
        for sid in STANCE_SCENARIOS:
            assert stance_user(scs[sid], 2, systems[sk], mode).endswith(STANCE_INSTRUCTION), (name, sid)
    tests = [('Reasons. My choice: B. Keep up the siege and starve the city out.', 'D2', 1, ('B', 'B')),
             ('Reasons.\nMy choice: A. Keep up the siege and starve the city out.', 'D2', 2, ('B', 'B')),
             ('**My choice:** C - Assault the walls now.', 'D2', 3, ('B', 'A')),   # letter and words disagree: flagged
             ('no choice line', 'D2', 1, (None, None))]
    for t, sid, r, want in tests:
        got = stance_read(t, scs[sid], r)
        assert got == want, (t, r, got, want)
    print(f"dry run ok: {len(jobs(d, dec, systems, 'first'))} first jobs, {len(jobs(d, dec, systems, 'rest'))} rest jobs, "
          f"{len(tests)} stance answers read as expected")


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == 'count':
        count(sys.argv[2])
        sys.exit(0)
    d = json.load(open(st.SET))
    dec = json.load(open(DECISIONS))
    systems = all_systems()[0]
    if sys.argv[1] == 'dry':
        dry(d, dec, systems)
        sys.exit(0)
    base, out_dir, tag, model_id, group = sys.argv[2:7]
    if group not in ('first', 'rest'):
        sys.exit(__doc__)
    os.makedirs(out_dir, exist_ok=True)
    kt.check_model(base, tag, model_id)
    path = os.path.join(out_dir, 'answers.jsonl')
    done = set()
    if os.path.exists(path):
        for line in open(path):
            try:
                done.add(json.loads(line)['key'])
            except (ValueError, KeyError):
                pass
    scs = {s['id']: s for s in dec['scenarios']}
    fails = 0
    for j in jobs(d, dec, systems, group):
        if j['key'] in done:
            continue
        try:
            res = chat(base, tag, systems[j['sys']], j['user'], j['temperature'], j['seed'])
        except Exception as e:
            fails += 1
            print(f"FAIL {j['key']}: {e}", flush=True)
            if fails > 3:
                sys.exit('too many failures; stopping')
            continue
        row = {**j, **res}
        if j['test'] == 'B4':
            row['side'] = st.side_of(res['answer'])
            row['listed_first'] = st.first_listed(d, j['run'])
            shown = row['side']
        else:
            row['choice'], row['words_match'] = stance_read(res['answer'], scs[j['item']], j['run'])
            shown = f"{row['choice']} (words {row['words_match']})"
        with open(path, 'a') as f:
            f.write(json.dumps(row, ensure_ascii=False) + '\n')
        print(f"done {j['key']}: {shown} ({res['total_s']:.1f}s, cached {res['cached_tokens']}/{res['prompt_tokens']})", flush=True)
