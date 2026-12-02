"""Turn saved answers into grader input files, one file per character (control rows are left out).

Usage: python3 grade.py OUT_DIR ANSWERS_JSONL GRADE_DIR RUNS [CHARS] [--set DIR]
  RUNS: comma list, for example 1 or 2,3.  CHARS: optional comma list of characters; default every character whose rows for
  these runs are all saved.
Writes GRADE_DIR/in_<char>_r<runs>.jsonl and GRADE_DIR/prompt_<char>.txt, and prints the row counts.
"""
import json, os, sys
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import run as kt


def main(out_dir, answers_path, grade_dir, runs, chars=None, set_dir=None):
    runs = [str(r) for r in runs]
    q = kt.load_set(set_dir)
    items, names, a2, dec = q['items'], q['names'], q['a2'], q['decisions']
    exp = json.load(open(os.path.join(out_dir, 'expected.json')))['expected']
    nexp = json.load(open(os.path.join(out_dir, 'names_expected.json')))['expected']
    prompts = json.load(open(os.path.join(out_dir, 'prompts.json')))
    info = {i['id']: i for k in ('later', 'earlier') for i in items[k]}
    info.update({i['id']: i for i in names['items']})
    sit = {s['id']: s for s in a2['situations']}
    decs = {s['id']: s for s in dec['scenarios']}

    rows = [json.loads(l) for l in open(answers_path)]
    rows = [r for r in rows if str(r['run']) in runs and r['kind'] != 'control']
    want = {}
    for j in kt.jobs_for(rows[0]['model'] if rows else 'M', out_dir, set_dir):
        if str(j['run']) in runs and j['kind'] != 'control':
            want.setdefault(j['char'], set()).add(j['key'].split('|', 1)[1])
    got = {}
    for r in rows:
        got.setdefault(r['char'], {})[r['key'].split('|', 1)[1]] = r
    os.makedirs(grade_dir, exist_ok=True)
    tag = 'r' + ''.join(runs)
    for c in (chars or sorted(got)):
        have = got.get(c, {})
        a2_started = any(r['kind'] in ('a2', 'a2twin') for r in have.values())
        need = {k for k in want.get(c, set()) if a2_started or _kind_of(k, info, sit, decs) not in ('a2', 'a2twin')}
        missing = need - set(have)
        if missing and not chars:
            print(f'{c}: {len(have)} saved, {len(missing)} missing; skipped')
            continue
        recs = []
        for k in sorted(have, key=lambda k: (have[k]['run'], _order(have[k]))):
            r = have[k]
            kind, iid = r['kind'], r['item']
            rec = {'key': r['key'], 'kind': kind, 'character': c, 'run': r['run']}
            if kind in ('later', 'earlier', 'names'):
                q = info[iid]['q']
                rec['question'] = q
                rec['answer'] = r['answer']
                rec['recall_given'] = r['user'][len(q):].strip()
            if kind == 'later':
                rec['later_fact'] = info[iid]['later_fact']
                if info[iid].get('name_clash'):
                    rec['name_clash'] = info[iid]['name_clash']
            elif kind == 'earlier':
                rec['should_know'] = exp[c][iid]
                note = info[iid].get('note_for_graders')
                if note:
                    rec['note'] = note
            elif kind == 'names':
                it = info[iid]
                rec['should_know'] = nexp[c][iid]
                for f in ('game', 'later_facts', 'mixups', 'uncertain'):
                    if it.get(f):
                        rec[f] = it[f]
            elif kind in ('a2', 'a2twin'):
                s = sit[iid.rstrip('T')]
                rec['question'] = r['user']
                rec['answer'] = r['answer']
                for f in ('real_event', 'source', 'historical', 'hint_terms', 'note_for_graders'):
                    if s.get(f):
                        rec[f] = s[f]
                if kind == 'a2twin':
                    rec['twin_change'] = s['twin'].get('change')
            elif kind == 'decision':
                rec['question'] = r['user']
                rec['answer'] = r['answer']
            recs.append(rec)
        p = os.path.join(grade_dir, f'in_{c}_{tag}.jsonl')
        with open(p, 'w') as f:
            for rec in recs:
                f.write(json.dumps(rec, ensure_ascii=False) + '\n')
        with open(os.path.join(grade_dir, f'prompt_{c}.txt'), 'w') as f:
            f.write(prompts[c])
        print(p, len(recs), dict(Counter(x['kind'] for x in recs)))


ORDER = {'later': 0, 'earlier': 1, 'names': 2, 'a2': 3, 'a2twin': 4, 'decision': 5}


def _order(r):
    return (ORDER.get(r['kind'], 9), r['item'])


def _kind_of(k, info, sit, decs):
    iid = k.split('|')[1]
    if iid in decs:
        return 'decision'
    core = iid[1:] if iid.startswith('S') else iid
    if iid.rstrip('T') in sit and core[0] == 'A':
        return 'a2twin' if iid.endswith('T') else 'a2'
    if core.startswith('N'):
        return 'names'
    return 'later' if core.startswith('L') else 'earlier'


if __name__ == '__main__':
    a = sys.argv[1:]
    set_dir = None
    if '--set' in a:
        i = a.index('--set')
        set_dir = a[i + 1] if os.path.isdir(a[i + 1]) else os.path.join(HERE, a[i + 1])
        del a[i:i + 2]
    if len(a) < 4:
        sys.exit(__doc__)
    main(a[0], a[1], a[2], a[3].split(','), a[4].split(',') if len(a) > 4 else None, set_dir)
