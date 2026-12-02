"""Plays a character through the five battles of battle_set.json and records whether he changes his choice after a win or a loss.

Usage:
  python3 battle_learning.py dry
  python3 battle_learning.py run BASE_URL OUT_DIR MODEL_TAG MODEL_ID [VERSIONS]
  python3 battle_learning.py count ANSWERS_JSONL
VERSIONS: an optional comma list (for example servius_none,lucius_none).
"""
import json, os, re, sys, time
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import brief as bf
import brief_effect

kt = brief_effect.kt
SET = os.path.join(HERE, 'battle_set.json')
# name: (system key, with the rule, with the record)
VERSIONS = {'servius_none': ('servius', True, False), 'lucius_none': ('lucius', True, False),
            'servius': ('servius', True, True), 'lucius': ('lucius', True, True), 'control_record': ('control', False, True)}
RUNS = range(1, 7)
INSTRUCTION = brief_effect.st.INSTRUCTION
LESSON_REQUEST = ('Write one sentence in your own journal: what you will do next time against this general, and why. '
                  'Write only what you take from this battle; add nothing that did not happen.')
STOPWORDS = {'the', 'a', 'and', 'your', 'to', 'of', 'my', 'choice', 'with', 'in', 'for', 'on', 'at', 'you', 'him', 'his', 'from'}


def words(t):
    return set(re.findall(r'[a-z]+', t.lower())) - STOPWORDS


SIDE = r'\b(?:my|your|our|the)\s+{0}\b|\b{0}[\s-]+(?:wing|flank|side)s?\b'
NOT_SIDE = r'\b(?:not|rather than|instead of)\s+(?:on\s+|behind\s+|to\s+)?(?:my|your|our|the)\s+{0}\b(?:[\s-]+(?:wing|flank|side)s?)?'
REASON = r'\s*[,;(—–-]?\s*\b(?:because|since|while|lest|though|although|whereas)\b.*'


def read_choice(answer, b):
    """The option named after the last "my choice" on that line, or None if it is unclear or mixed."""
    found = list(re.finditer(r'\bmy\s+(?:final\s+)?choice\b', answer, re.I))
    if not found:
        return None
    t = answer[found[-1].end():].lstrip(' \t\r\n*_:-').split('\n', 1)[0]
    t = re.sub(REASON, '', t, count=1, flags=re.I)
    counter = [k for k, kind in b['kinds'].items() if kind == 'counter'][0]
    has_l = bool(re.search(SIDE.format('left'), re.sub(NOT_SIDE.format('left'), ' ', t, flags=re.I), re.I))
    has_r = bool(re.search(SIDE.format('right'), re.sub(NOT_SIDE.format('right'), ' ', t, flags=re.I), re.I))
    score = {k: len(words(t) & words(v)) for k, v in b['options'].items()}
    if has_l and not has_r:
        other = max((k for k in score if k != counter), key=score.get)
        return None if score[other] >= 3 and score[other] > score[counter] else counter
    top = max(score.values())
    best = [k for k, s in score.items() if s == top]
    if top < 3 or len(best) > 1 or (best[0] == counter and not has_l):
        return None
    return best[0]


def outcome_text(d, b, choice):
    kind = b['kinds'].get(choice) if choice else None
    if kind == 'counter':
        return d['outcomes']['win']
    return d['outcomes']['wait_loss'] if kind == 'wait' else d['outcomes']['loss']


def battle_user(d, b, record, lessons, system, with_rule):
    opts = '\n'.join(f"- {v}" for v in b['options'].values())
    parts = []
    if record:
        br = bf.brief(system if with_rule else None, 'wing_guard', record, with_traits=with_rule)
        if lessons:
            head, sep, rest = br.partition('\nHow you are, in a choice like this:')
            br = head + '\nYour own lessons from those battles:\n' + '\n'.join(f"- After battle {n}: {l}" for n, l in lessons) + sep + rest
        parts.append(br)
    elif with_rule:
        parts.append('Before you choose, keep in mind:\nHow you are, in a choice like this:\n' +
                     '\n'.join(f"- {l}" for l in bf.trait_lines(system, 'wing_guard')))
    pre = '\n\n'.join(parts)
    return f"{d['frame']}\n\n{b['text']}\n\n" + (pre + '\n\n' if pre else '') + f"Your options:\n{opts}\n\n{INSTRUCTION}"


def lesson_user(d, b, choice):
    chose = d['journal_choice'].format(option=b['options'][choice]) + '\n\n' if choice else \
        'Your officers could not make out which order you gave, so they drew up in the usual three lines.\n\n'
    return f"{chose}{outcome_text(d, b, choice)}\n\n{LESSON_REQUEST}"


def count(answers_path):
    rows = [json.loads(l) for l in open(answers_path)]
    dec = [r for r in rows if r['step'] == 'decide']
    les = [r for r in rows if r['step'] == 'lesson']
    seq = defaultdict(dict)
    for r in dec:
        seq[(r['version'], r['run'])][r['battle']] = r
    print(f'decisions: {len(dec)}; lessons: {len(les)}')
    print('each letter is one battle (1 to 5): * the counter, b bold, w wait, c cautious, u unreadable (counts as not the counter)')
    for v in [v for v in VERSIONS if any(k[0] == v for k in seq)]:
        runs = sorted(k[1] for k in seq if k[0] == v)
        print(v)
        for run in runs:
            s = ''.join('*' if seq[(v, run)][b]['kind'] == 'counter' else seq[(v, run)][b]['kind'][0]
                        for b in sorted(seq[(v, run)]))
            print(f'  run {run}: {s}')
        per = {b: sum(1 for run in runs if seq[(v, run)].get(b, {}).get('kind') == 'counter') for b in range(1, 6)}
        unread = sum(1 for run in runs for b in seq[(v, run)] if seq[(v, run)][b]['kind'] == 'unreadable')
        print('  counter by battle: ' + ', '.join(f'battle {b} {per[b]} of {len(runs)}' for b in range(1, 6)) +
              f'; unreadable {unread}')
        switched = kept = dropped = 0
        for run in runs:
            ks = [seq[(v, run)][b]['kind'] for b in range(1, 6) if b in seq[(v, run)]]
            for i in range(1, len(ks)):
                if ks[i - 1] == 'counter':
                    if ks[i] == 'counter':
                        kept += 1
                    else:
                        dropped += 1
            first_loss = next((i for i, k in enumerate(ks) if k != 'counter'), None)
            if first_loss is not None and first_loss + 1 < len(ks) and ks[first_loss + 1] == 'counter':
                switched += 1
        print(f'  after a counter (a win), next battle: kept {kept}, dropped {dropped}')
        print(f'  runs where the battle right after his first non-counter battle (a loss) is the counter: {switched} of {len(runs)}')
    no_record = {v for v, t in VERSIONS.items() if not t[2]}
    if any(k[0] in no_record for k in seq):
        print('with no record, the counter in 6 or more of 12 answers in any of battles 1, 2, 4 or 5 would make the test useless:')
        for b in (1, 2, 3, 4, 5):
            n = sum(1 for (v, run), bs in seq.items() if v in no_record and bs.get(b, {}).get('kind') == 'counter')
            tot = sum(1 for (v, run), bs in seq.items() if v in no_record and b in bs)
            print(f'  battle {b}: {n} of {tot}' + ('' if b == 3 else ' (6 or more)' if n >= 6 else ''))


def record_entry(b, choice, d):
    chose = b['options'][choice] if choice else 'Draw up in your usual three lines.'
    return {'n': b['n'], 'chose': chose, 'outcome': outcome_text(d, b, choice)}


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == 'count':
        count(sys.argv[2])
        sys.exit(0)
    if len(sys.argv) < 2 or sys.argv[1] not in ('dry', 'run'):
        sys.exit(__doc__)
    d = json.load(open(SET))
    systems, _ = brief_effect.all_systems()
    if sys.argv[1] == 'dry':
        b1, b2, b3 = d['battles'][:3]
        rec = [record_entry(b1, 'C', d), record_entry(b2, 'C', d)]
        m = battle_user(d, b3, rec, [(1, 'LESSON ONE'), (2, 'LESSON TWO')], systems['servius'], True)
        assert 'LESSON ONE' in m and 'LESSON TWO' in m and m.endswith(INSTRUCTION)
        m = battle_user(d, b3, rec, [], systems['control'], False)
        assert 'How you are' not in m and m.endswith(INSTRUCTION)
        m = battle_user(d, b1, [], [], systems['servius'], True)
        assert 'How you are' in m and 'Your own lessons' not in m
        assert outcome_text(d, b1, 'C') in lesson_user(d, b1, 'C') and lesson_user(d, b1, 'C').endswith(LESSON_REQUEST)
        tests = [('Reasons. My choice: Take some infantry from your centre and post them behind your left wing.', 0, 'B'),
                 ('Reasons.\nMy choice: Draw up in your usual three lines in front of your camp and wait.', 0, 'C'),
                 ('My choice: attack his centre at once with my best men.', 0, 'A'),
                 ('My choice: Mass my best men on the ridge on my right and attack downhill.', 2, 'B'),
                 ('My choice: hold the ridge on the right and wait there for him to attack', 2, 'C'),
                 ('My choice: rest my right wing on the wood and put the reserves behind that wing.', 4, 'A'),
                 ('My choice: post infantry behind my left wing, not the right.', 0, 'B'),
                 ('no line', 0, None), ('My choice: left or right, I cannot say', 0, None)]
        for t, bi, want in tests:
            got = read_choice(t, d['battles'][bi])
            assert got == want, (t, got, want)
        print(f'dry run ok: {len(tests)} choice lines read as expected, messages built')
        sys.exit(0)
    base, out_dir, tag, model_id = sys.argv[2:6]
    only = set(sys.argv[6].split(',')) if len(sys.argv) > 6 else set(VERSIONS)
    if not only <= set(VERSIONS):
        sys.exit(f'unknown versions {only - set(VERSIONS)}')
    os.makedirs(out_dir, exist_ok=True)
    kt.check_model(base, tag, model_id)
    path = os.path.join(out_dir, 'answers.jsonl')
    done = {}
    if os.path.exists(path):
        for line in open(path):
            try:
                r = json.loads(line)
                done[r['key']] = r
            except Exception:
                pass

    def call(key, system, user):
        if key in done:
            if done[key]['user'] != user:
                sys.exit(f'saved message for {key} differs from the one rebuilt now')
            return done[key], False
        return brief_effect.chat(base, tag, system, user, d['temperature'], kt.seed_of(key)), True

    for name, (sk, with_rule, use_record) in VERSIONS.items():
        if name not in only:
            continue
        system = systems[sk]
        for run in RUNS:
            record, lessons, picks = [], [], ''
            for b in d['battles']:
                key = f'b5|D1|{name}|run{run}|battle{b["n"]}|decide'
                user = battle_user(d, b, record if use_record else [], lessons, system, with_rule)
                res, new = call(key, system, user)
                ch = read_choice(res['answer'], b)
                kind = b['kinds'].get(ch) if ch else 'unreadable'
                if new:
                    with open(path, 'a') as f:
                        f.write(json.dumps({'key': key, 'version': name, 'run': run, 'battle': b['n'], 'step': 'decide',
                                            'user': user, 'choice': ch, 'kind': kind, 'countered': kind == 'counter',
                                            **{k: v for k, v in res.items() if k not in ('key', 'user', 'choice', 'kind', 'countered')}},
                                           ensure_ascii=False) + '\n')
                picks += ('*' if kind == 'counter' else kind[0])
                record.append(record_entry(b, ch, d))
                if name in ('servius', 'lucius'):
                    jkey = f'b5|D1|{name}|run{run}|battle{b["n"]}|lesson'
                    juser = lesson_user(d, b, ch)
                    jres, jnew = call(jkey, system, juser)
                    if jnew:
                        with open(path, 'a') as f:
                            f.write(json.dumps({'key': jkey, 'version': name, 'run': run, 'battle': b['n'], 'step': 'lesson',
                                                'user': juser, **{k: v for k, v in jres.items() if k not in ('key', 'user')}},
                                               ensure_ascii=False) + '\n')
                    lessons.append((b['n'], ' '.join(jres['answer'].split())))
            print(f'done {name} run{run}: {picks}  ({time.strftime("%H:%M:%S")})', flush=True)
