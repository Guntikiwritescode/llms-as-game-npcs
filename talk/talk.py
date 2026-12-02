"""Terminal chat with the campaign rulers, without the game.

Usage: python3 talk.py   (rulers from mods/epirus/build/ unless RULERS_JSON and CULTURE_DIR say otherwise; server
and model from OLLAMA_URL, MODEL and MODEL_ID)
"""
import datetime, importlib.util, json, os, re, shutil, sys, textwrap, time, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
BUILD = os.path.join(ROOT, 'mods', 'epirus', 'build')
os.environ.setdefault('RULERS_JSON', os.path.join(BUILD, 'rulers.json'))
os.environ.setdefault('CULTURE_DIR', os.path.join(BUILD, 'cultures'))
sys.path.insert(0, os.path.join(ROOT, 'brain'))
import prompt as bp
import recall as rc
import everyday as ev

BASE = os.environ.get('OLLAMA_URL', 'http://localhost:11434')
MODEL = os.environ.get('MODEL', 'gemma4:e4b-it-q4_K_M')
MODEL_ID = os.environ.get('MODEL_ID', 'dc35e8d9c606')
KEEP = 8   # past exchanges sent with each question
REPLACEMENT = "I have not heard of that."
SENT = re.compile(r'(?<=[.!?;])\s+')


def load_bridge():
    spec = importlib.util.spec_from_file_location('bridge', os.path.join(ROOT, 'campaign', 'bridge.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def post(path, payload, timeout=300):
    req = urllib.request.Request(BASE + path, data=json.dumps(payload).encode(), headers={'Content-Type': 'application/json'})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read().decode())


def check_model():
    try:
        with urllib.request.urlopen(BASE + '/api/tags', timeout=10) as r:
            tags = json.loads(r.read().decode())
    except OSError as e:
        sys.exit(f'Ollama is not answering at {BASE} ({e}). Start Ollama and run this again.')
    hit = [m for m in tags.get('models', []) if m.get('name') == MODEL]
    if not hit or not hit[0].get('digest', '').startswith(MODEL_ID):
        sys.exit(f'{MODEL} with id {MODEL_ID} is not in Ollama.')


def ask(system, history, user, seed):
    msgs = [{'role': 'system', 'content': system}] + history + [{'role': 'user', 'content': user}]
    r = post('/api/chat', {'model': MODEL, 'stream': False, 'think': False, 'keep_alive': '30m', 'messages': msgs,
                           'options': {'temperature': 0.4, 'seed': seed, 'num_predict': 300, 'num_ctx': 16384}})
    return ((r.get('message') or {}).get('content') or '').strip()


class Ruler:
    def __init__(self, B, F, system):
        self.B, self.F, self.system = B, F, system
        self.E = ev.Everyday()
        self.units = rc.recall_units(system)
        self.profile = B.everyday_profile(F)
        self.history = []

    def names(self, q):
        """Capitalised names in q, except a word capitalised only at a sentence start."""
        toks, is_name = rc.tokens(q)
        if not is_name:
            return []
        starts = re.findall(r'(?:^|[.!?]\s+)([A-Z][a-z]+)', q)
        return [t for t in toks if t not in starts or len(re.findall(r'\b' + t + r'\b', q)) > starts.count(t)]

    def message(self, q):
        """The text sent for q, and whether the answer is cut at "I have not heard of"."""
        named = bool(self.names(q))
        lines = self.E.lookup(q, self.profile, bp.REGIONS, self.units) if self.profile else []
        lines = [x for x in lines + rc.tongue_lines(q, self.system) if not self.B.banned_hits(x, self.F)]
        text, found = rc.user_message(q, self.units if rc.tokens(q)[1] else [], lines)
        if found or named:
            return text, named and not found
        return q, False

    def screen(self, answer, said):
        redo, yours = {}, set()
        for s, t in self.B.banned_hits(answer, self.F):
            if t.lower() not in said:
                redo.setdefault(t, set()).add(s.strip())
            elif not (rc.DENIAL.match(s) and not re.search(r'[,;:]|\bbut\b|\bthough\b', s)):
                yours.add(t)
        return redo, sorted(yours)

    def reply(self, q, seed):
        user, cut = self.message(q)
        said = ' '.join([h['content'] for h in self.history if h['role'] == 'user'] + [q]).lower()
        raw = ask(self.system, self.history[-2 * KEEP:], user, seed)
        answer = raw
        redo, yours = self.screen(raw, said)
        hits = sorted(redo)
        if redo:
            answer = ask(self.system + '\n\nDo not speak of ' + ', '.join(hits) + '.', self.history[-2 * KEEP:], user, seed + 1)
            redo, yours = self.screen(answer, said)
            bad = {s for ss in redo.values() for s in ss}
            out = []
            for s in SENT.split(answer):
                if any(b and b in s for b in bad):
                    if REPLACEMENT not in out:
                        out.append(REPLACEMENT)
                else:
                    out.append(s)
            answer = ' '.join(out)
        before = answer
        if cut:
            answer = rc.cut(answer, False)
        self.history += [{'role': 'user', 'content': q}, {'role': 'assistant', 'content': answer}]
        return {'question': q, 'sent': user, 'raw': raw, 'answer': answer, 'screened': hits, 'yours': yours,
                'cut': answer != before, 'seed': seed}


def show(name, text):
    width = min(shutil.get_terminal_size((100, 20)).columns, 100)
    print(textwrap.fill(text, width, initial_indent=f'{name}: ', subsequent_indent='    ') + '\n')


def pick(B, systems):
    print('\nWho do you want to talk to?')
    for i, F in enumerate(B.RULERS, 1):
        print(f'  {i}  {B.MEN[F]["label"]} ({B.NAMES.get(F, F)})')
    while True:
        s = input('Number (q to quit): ').strip().lower()
        if s in ('q', 'quit', '/quit'):
            return None
        if s.isdigit() and 1 <= int(s) <= len(B.RULERS):
            F = B.RULERS[int(s) - 1]
            return Ruler(B, F, systems[F])


def main():
    check_model()
    B = load_bridge()
    systems = B.load_systems(B.find_prompts()[0])
    logs = os.path.join(HERE, 'logs')
    os.makedirs(logs, exist_ok=True)
    print('Commands: /switch (change ruler), /new (clear history), /quit')
    seed = int(time.time()) % 100000
    r = pick(B, systems)
    while r:
        label = B.MEN[r.F]['label']
        log = os.path.join(logs, datetime.datetime.now().strftime('%Y%m%d_%H%M%S_') + r.F + '.jsonl')
        print(f'\nYou are speaking with {label}.\n')
        nxt = None
        while nxt is None:
            try:
                q = input('You: ').strip()
            except (EOFError, KeyboardInterrupt):
                print()
                return
            if not q:
                continue
            if q == '/quit':
                return
            if q == '/switch':
                nxt = pick(B, systems)
                break
            if q == '/new':
                r.history = []
                print('(History cleared.)\n')
                continue
            seed += 2
            t0 = time.time()
            try:
                rec = r.reply(q, seed)
            except OSError as e:
                print(f'(No answer from the model: {e})\n')
                continue
            rec['seconds'] = round(time.time() - t0, 1)
            with open(log, 'a', encoding='utf-8') as f:
                f.write(json.dumps(rec, ensure_ascii=False) + '\n')
            print()
            show(label, rec['answer'])
            if rec['screened']:
                print(f'(Filter: the first answer used post-272 BC terms ({", ".join(rec["screened"])}) and was regenerated.)\n')
            if rec['yours']:
                print(f'(Filter: {", ".join(rec["yours"])} is post-272 BC, but you said it first, so it was kept.)\n')
            if rec['cut']:
                print('(Cut: no memory matches this name, so only the first sentence is kept.)\n')
        r = nxt


if __name__ == '__main__':
    main()
