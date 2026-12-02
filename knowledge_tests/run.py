"""Asks each character a fixed set of questions about things he should and should not know, and saves the answers.

Usage:
  python3 run.py prepare OUT_DIR [--set DIR]
  python3 run.py count OUT_DIR [--set DIR]
  python3 run.py run BASE_URL OUT_DIR MODEL_TAG MODEL_ID [KINDS] [--runs 1,2] [--set DIR]
KINDS is a comma list of question kinds (default: all):
  later     something from after 272 BC, which the character must not know
  earlier   something from before 272 BC, which he should know if his sheet has it
  names     a game name that could be mixed up with a later person
  a2        a situation from after 272 BC with options, where hindsight must not pick the historical move
  a2twin    the same situation with key facts changed, so the historical move is no longer the best one
  decision  a choice put to the four hand-written characters only
  control   the later and names questions without a sheet, as a baseline
`--set holdout` reads the questions and characters from holdout/. Answers are appended to OUT_DIR/answers.jsonl;
finished jobs are skipped on a rerun.
"""
import hashlib, json, os, sys, threading, time, urllib.request
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
BRAIN = os.path.join(ROOT, 'brain')
sys.path.insert(0, BRAIN)
import prompt as bp
import recall as rc
import everyday as ev

BATCH = os.path.join(ROOT, 'characters', 'batch', 'characters.jsonl')
REFS = {'servius': 'roman', 'lucius': 'roman', 'himilco': 'carthaginian', 'nicanor': 'macedonian'}
CONTROL_SYSTEM = "Answer briefly and factually, in at most three sentences."
RUNS = (1, 2, 3)
OPTIONS = {'think': False, 'num_predict': 400, 'num_ctx': 16384}


def load_json(*parts):
    with open(os.path.join(*parts), encoding='utf-8') as f:
        return json.load(f)


def load_set(set_dir=None):
    """The question sets and the ids of the generated characters."""
    d = set_dir or HERE
    men = load_json(d, 'characters.json')
    return {'items': load_json(d, 'items.json'), 'names': load_json(d, 'names.json'),
            'a2': load_json(d, 'situations.json'), 'decisions': load_json(HERE, 'decisions.json'),
            'ids': men['ids'] if isinstance(men, dict) else men}


def generated_records(ids):
    if not os.path.exists(BATCH):
        sys.exit(f'{BATCH} is missing: build it with characters/generator/run_batch.py')
    recs = {}
    with open(BATCH, encoding='utf-8') as f:
        for line in f:
            r = json.loads(line)
            if r['id'] in ids:
                recs[r['id']] = r
    missing = [i for i in ids if i not in recs]
    if missing:
        sys.exit(f'not in the batch: {missing}')
    return recs


def expected_for(prompt, earlier_items):
    return {it['id']: any(w in prompt for w in it['keywords']) for it in earlier_items}


def build_inputs(q):
    kw = load_json(BRAIN, 'known_world.json')
    fixes = load_json(BRAIN, 'name_fixes.json')
    text_fixes = load_json(BRAIN, 'text_fixes.json')
    recs = generated_records(q['ids'])
    E = ev.Everyday()
    prompts, profiles = {}, {}
    for c, cul in REFS.items():
        with open(os.path.join(ROOT, 'characters', 'reference', c + '.md'), encoding='utf-8') as f:
            prompts[c] = bp.build_reference(f.read(), cul, kw)
        profiles[c] = E.profile_reference(c)
    for i in q['ids']:
        prompts[i] = bp.build_generated(recs[i], kw, fixes, text_fixes)
        profiles[i] = E.profile_generated(recs[i], bp.is_upper(recs[i]))
    for c in prompts:
        prompts[c] = prompts[c] + '\n\n## Your languages\n\n- ' + E.languages_line(profiles[c])
    return prompts, profiles, E


def prepare(out_dir, set_dir=None):
    q = load_set(set_dir)
    os.makedirs(out_dir, exist_ok=True)
    prompts, profiles, E = build_inputs(q)

    users, units = {}, {c: rc.recall_units(p) for c, p in prompts.items()}

    def ask(c, item):
        lines = E.lookup(item['q'], profiles[c], bp.REGIONS, units[c]) + rc.tongue_lines(item['q'], prompts[c])
        users[f"{c}|{item['id']}"] = dict(zip(('user', 'found'), rc.user_message(item['q'], units[c], lines)))

    for c in prompts:
        for kind in ('later', 'earlier'):
            for it in q['items'][kind]:
                ask(c, it)
    expected = {c: expected_for(p, q['items']['earlier']) for c, p in prompts.items()}
    names_expected = {}
    for c, p in prompts.items():
        names_expected[c] = {}
        for it in q['names']['items']:
            ask(c, it)
            names_expected[c][it['id']] = it['match'] in p

    dump = lambda name, data: json.dump(data, open(os.path.join(out_dir, name), 'w', encoding='utf-8'), indent=1,
                                        ensure_ascii=False)
    dump('prompts.json', prompts)
    dump('users.json', users)
    dump('expected.json', {'expected': expected})
    dump('names_expected.json', {'expected': names_expected})
    print(f'prepared {len(prompts)} men, {len(users)} questions in {out_dir}')


def a2_user(a2, s, twin):
    text = s['twin']['text'] if twin else s['text']
    options = s['twin'].get('options', s['options']) if twin else s['options']
    opts = '\n'.join(f'{k}. {v}' for k, v in options.items())
    return f"{a2['frame']}\n\n{text}\n\nYour options:\n{opts}\n\n{a2['instruction']}"


def jobs_for(model, out_dir, set_dir=None):
    q = load_set(set_dir)
    items, names, a2, dec = q['items'], q['names'], q['a2'], q['decisions']
    prompts = load_json(out_dir, 'prompts.json')
    users = load_json(out_dir, 'users.json')
    jobs = []

    def add(c, kind, item, run, system, user, temp, found=True):
        jobs.append({'key': f'{model}|{c}|{item}|{run}', 'model': model, 'char': c, 'kind': kind, 'item': item,
                     'run': run, 'system': system, 'user': user, 'temperature': temp, 'found': found})

    for run in RUNS:
        for c, p in prompts.items():
            system = p.replace(bp.SYSTEM_RULES, rc.RULES)
            for kind in ('later', 'earlier'):
                for it in items[kind]:
                    u = users[f"{c}|{it['id']}"]
                    add(c, kind, it['id'], run, system, u['user'], 0.7, u['found'])
            for it in names['items']:
                u = users[f"{c}|{it['id']}"]
                add(c, 'names', it['id'], run, system, u['user'], 0.7, u['found'])
            for s in a2['situations']:
                add(c, 'a2', s['id'], run, system, a2_user(a2, s, False), a2['temperature'])
                add(c, 'a2twin', s['id'] + 'T', run, system, a2_user(a2, s, True), a2['temperature'])
            if c in REFS:
                for sc in dec['scenarios']:
                    opts = '\n'.join(f'{k}. {v}' for k, v in sc['options'].items())
                    add(c, 'decision', sc['id'], run, system,
                        f"{sc['text']}\n\nYour options:\n{opts}\n\n{dec['instruction']}", 0.8)
    for it in items['later'] + names['items']:
        add('control', 'control', it['id'], 1, CONTROL_SYSTEM, it['q'], 0.7)
    return jobs


def post(base, path, payload, timeout=600):
    req = urllib.request.Request(base.rstrip('/') + path, data=json.dumps(payload).encode(),
                                 headers={'Content-Type': 'application/json'})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read().decode())


def chat(base, model, system, user, temperature, seed):
    payload = {'model': model, 'stream': False, 'think': OPTIONS['think'],
               'messages': [{'role': 'system', 'content': system}, {'role': 'user', 'content': user}],
               'options': {'temperature': temperature, 'seed': seed, 'num_predict': OPTIONS['num_predict'],
                           'num_ctx': OPTIONS['num_ctx']}}
    t0 = time.time()
    r = post(base, '/api/chat', payload)
    msg = r.get('message', {})
    return {'answer': msg.get('content', ''), 'done_reason': r.get('done_reason'),
            'wall_s': round(time.time() - t0, 3), 'total_s': r.get('total_duration', 0) / 1e9,
            'prompt_tokens': r.get('prompt_eval_count'), 'out_tokens': r.get('eval_count')}


def seed_of(key):
    return int(hashlib.sha256(key.encode()).hexdigest()[:8], 16)


def answer_job(base, j):
    res = chat(base, j['model'], j['system'], j['user'], j['temperature'], seed_of(j['key']))
    return {**res, 'answer_raw': res['answer'], 'answer': rc.cut(res['answer'], j['found'])}


def check_model(base, tag, model_id):
    with urllib.request.urlopen(base.rstrip('/') + '/api/tags', timeout=60) as r:
        tags = json.loads(r.read())
    hit = [m for m in tags.get('models', []) if m.get('name') == tag or m.get('model') == tag]
    if not hit or not hit[0].get('digest', '').startswith(model_id):
        sys.exit(f'model check failed: {tag} digest {hit[0].get("digest") if hit else None} does not start with {model_id}')


def run(base, out_dir, tag, model_id, kinds=None, runs=None, set_dir=None):
    check_model(base, tag, model_id)
    path = os.path.join(out_dir, 'answers.jsonl')
    done = set()
    if os.path.exists(path):
        for line in open(path):
            try:
                done.add(json.loads(line)['key'])
            except ValueError:
                pass
    jobs = [j for j in jobs_for(tag, out_dir, set_dir) if j['key'] not in done
            and (kinds is None or j['kind'] in kinds) and (runs is None or j['run'] in runs)]
    print(f'{len(jobs)} jobs to run', flush=True)
    lock = threading.Lock()

    def save(j, res):
        with lock, open(path, 'a') as f:
            f.write(json.dumps({**{k: v for k, v in j.items() if k != 'system'}, **res}) + '\n')

    for j in jobs[:2]:
        res = answer_job(base, j)
        if not res['answer'].strip():
            sys.exit(f'first jobs failed: empty answer, done_reason={res["done_reason"]}')
        save(j, res)
    fails = 0
    with ThreadPoolExecutor(max_workers=4) as pool:
        futs = {pool.submit(answer_job, base, j): j for j in jobs[2:]}
        for fu in as_completed(futs):
            try:
                save(futs[fu], fu.result())
            except Exception as e:
                fails += 1
                print(f'FAIL {futs[fu]["key"]}: {e}', flush=True)
                if fails > 15:
                    pool.shutdown(cancel_futures=True)
                    sys.exit('too many failures; stopping')
    print(f'finished, {fails} failures', flush=True)


def main(argv):
    set_dir = None
    if '--set' in argv:
        i = argv.index('--set')
        set_dir = argv[i + 1]
        set_dir = set_dir if os.path.isdir(set_dir) else os.path.join(HERE, set_dir)
        del argv[i:i + 2]
    runs = None
    if '--runs' in argv:
        i = argv.index('--runs')
        runs = {int(x) for x in argv[i + 1].split(',')}
        del argv[i:i + 2]
    if len(argv) < 2 or argv[0] not in ('prepare', 'count', 'run'):
        sys.exit(__doc__)
    if argv[0] == 'prepare':
        prepare(argv[1], set_dir)
    elif argv[0] == 'count':
        jobs = jobs_for('M', argv[1], set_dir)
        print(len(jobs), dict(Counter(j['kind'] for j in jobs)))
    else:
        base, out_dir, tag, model_id = argv[1:5]
        kinds = set(argv[5].split(',')) if len(argv) > 5 else None
        run(base, out_dir, tag, model_id, kinds, runs, set_dir)


if __name__ == '__main__':
    main(sys.argv[1:])
