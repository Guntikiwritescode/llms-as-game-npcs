"""Reads the model's probability of each option after "My choice:" instead of sampling answers (used by battle_learning_probs.py).

Usage: python3 choice_probs.py wing OUT_JSON | stance OUT_JSON
  wing: the wing messages of brief_effect.py; stance: its decisions D1, D2, D5 in all three letter orders.
Environment: OLLAMA_URL (default http://localhost:11434), MODEL (default gemma4:e4b-it-q4_K_M).
"""
import json, math, os, sys, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
BASE = os.environ.get('OLLAMA_URL', 'http://localhost:11434')
TAG = os.environ.get('MODEL', 'gemma4:e4b-it-q4_K_M')
PREFIX = 'My choice: Take some infantry from your centre and post them behind your'


def raw_prompt(system, user, prefix=''):
    """The gemma4 chat format, with no tools and thinking off."""
    head = ('<|turn>system\n' + system.strip() + '<turn|>\n') if system else ''
    return '<bos>' + head + '<|turn>user\n' + user.strip() + '<turn|>\n' + '<|turn>model\n' + prefix


def post_gen(payload, base=None):
    req = urllib.request.Request((base or BASE) + '/api/generate', data=json.dumps(payload).encode(), headers={'Content-Type': 'application/json'})
    with urllib.request.urlopen(req, timeout=900) as r:
        return json.loads(r.read().decode())


def raw_next(system, user, prefix, base=None):
    r = post_gen({'model': TAG, 'stream': False, 'raw': True, 'think': False, 'logprobs': True, 'top_logprobs': 20,
                  'prompt': raw_prompt(system, user, prefix),
                  'options': {'temperature': 0, 'num_predict': 1, 'num_ctx': 16384, 'seed': 1}}, base)
    lp = r.get('logprobs') or []
    return r.get('response', ''), (lp[0]['top_logprobs'] if lp else []), r


def p_right(top):
    """Chance of 'right' among 'left' and 'right' (any case, with or without a leading space)."""
    pl = sum(math.exp(t['logprob']) for t in top if t['token'].strip().lower() == 'left')
    pr = sum(math.exp(t['logprob']) for t in top if t['token'].strip().lower() == 'right')
    return (pr / (pl + pr) if pl + pr > 0 else None), pl + pr


if __name__ == '__main__':
    if len(sys.argv) != 3 or sys.argv[1] not in ('wing', 'stance'):
        sys.exit(__doc__)
    import brief_effect
    d = json.load(open(brief_effect.st.SET))
    systems, _ = brief_effect.all_systems()
    res = []
    if sys.argv[1] == 'stance':
        dec = json.load(open(brief_effect.DECISIONS))
        scs = {x['id']: x for x in dec['scenarios']}
        for name, (sk, mode) in brief_effect.STANCE_VERSIONS.items():
            for sid in brief_effect.STANCE_SCENARIOS:
                for run in (1, 2, 3):
                    user = brief_effect.stance_user(scs[sid], run, systems[sk], mode)
                    out, top, r = raw_next(systems[sk], user, 'My choice:')
                    order = brief_effect.stance_order(run)
                    pl = {L: sum(math.exp(t['logprob']) for t in top if t['token'].strip().rstrip('.').upper() == L) for L in 'ABC'}
                    tot = sum(pl.values())
                    p_opt = {order['ABC'.index(L)]: (pl[L] / tot if tot else None) for L in 'ABC'}
                    res.append({'version': name, 'item': sid, 'run': run, 'next': out, 'p_option': p_opt, 'mass_letters': tot,
                                'top': [(t['token'], t['logprob']) for t in top[:6]], 'total_s': r.get('total_duration', 0) / 1e9})
                    print(name, sid, run, repr(out), {k: round(v, 3) for k, v in p_opt.items() if v is not None},
                          round(tot, 3), f"{res[-1]['total_s']:.1f}s", flush=True)
                    json.dump(res, open(sys.argv[2], 'w'), indent=1)
        sys.exit(0)
    for name, (sk, mode) in brief_effect.WING_VERSIONS.items():
        for pt in ('1', '2'):
            for run in (1, 2):          # run 1 lists left first, run 2 lists right first
                user = brief_effect.wing_user(d, pt, run, systems[sk], mode)
                out, top, r = raw_next(systems[sk], user, PREFIX)
                pr, mass = p_right(top)
                res.append({'version': name, 'point': pt, 'run': run, 'listed_first': brief_effect.st.first_listed(d, run),
                            'next': out, 'p_right': pr, 'mass_left_right': mass,
                            'top': [(t['token'], t['logprob']) for t in top[:6]], 'total_s': r.get('total_duration', 0) / 1e9})
                print(name, pt, run, repr(out), pr, round(mass, 3), f"{res[-1]['total_s']:.1f}s", flush=True)
                json.dump(res, open(sys.argv[2], 'w'), indent=1)
