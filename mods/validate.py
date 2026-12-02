#!/usr/bin/env python3
"""Checks a mod folder before build.py compiles it: python3 validate.py MOD_DIR (exit 0 valid, 1 invalid)."""
import contextlib
import io
import json
import os
import re
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, 'brain'))
sys.path.insert(0, os.path.join(ROOT, 'campaign'))
TRAIT_AXES = ('risk appetite', 'patience', 'temper', 'stubbornness', 'loyalty', 'friendliness')
REASON_AXES = TRAIT_AXES[:4]
KNOWLEDGE = ('roman', 'carthaginian', 'macedonian')


def bridge():
    with contextlib.redirect_stdout(io.StringIO()):
        import bridge as B
    return B


def everyday_codes():
    """The land codes everyday.py has places for (keys of brain/everyday/places.json)."""
    return set(json.load(open(os.path.join(ROOT, 'brain', 'everyday', 'places.json'))))


def battle_cultures():
    import importlib.util
    spec = importlib.util.spec_from_file_location('battle_cultures', os.path.join(ROOT, 'battles', 'cultures.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def rel(mod_dir, p):
    return p if os.path.isabs(p) else os.path.normpath(os.path.join(mod_dir, p))


def read_json(path, errors, what):
    """The JSON object in path, or None with one error."""
    try:
        d = json.load(open(path, encoding='utf-8'))
    except (OSError, ValueError) as e:
        errors.append(f"{what}: cannot read {path}: {e}")
        return None
    if not isinstance(d, dict):
        errors.append(f"{what}: {path} must hold a JSON object ({{...}}), not a {type(d).__name__}")
        return None
    return d


PLACEHOLDER = re.compile(r'<[^<>\n]{1,80}>')


def json_placeholders(d, where):
    """Every "<...>" placeholder left in a text of a JSON value."""
    out = []
    def walk(x, path):
        if isinstance(x, str):
            m = PLACEHOLDER.search(x)
            if m:
                out.append(f"{where}: {path or 'value'} still has a template note {m.group(0)[:60]}")
        elif isinstance(x, dict):
            for k, v in x.items():
                walk(v, f"{path}.{k}" if path else str(k))
        elif isinstance(x, list):
            for i, v in enumerate(x):
                walk(v, f"{path}[{i}]")
    walk(d, '')
    return out


def list_of_text(v):
    return isinstance(v, list) and all(isinstance(x, str) and x for x in v)


def year_of(v):
    if isinstance(v, bool):
        return None
    if isinstance(v, int):
        return v
    if isinstance(v, str) and v.isdigit():
        return int(v)
    return None


def name_set(*names):
    """Own names, lower case: each name and each word of it as bridge.ruler_own_names does for a label."""
    out = set()
    for n in names:
        if n:
            out.add(str(n).lower())
            out |= {w.strip(',.;:()').lower() for w in str(n).replace('_', ' ').split() if w.strip(',.;:()')}
    return out


def text_faults(text, where, terms, year, own=()):
    """Faults of one text for 272 BC; `own` are names the text may use."""
    import scrub
    out = []
    for sent, term in scrub.find_hits(text, terms):
        if term.lower() in own:
            continue
        out.append(f"{where}: post-272 BC term '{term}' in: {sent.strip()[:120]}")
    for m in re.finditer(r'\b(\d{1,3}) BC\b', text):
        if int(m.group(1)) < year:
            out.append(f"{where}: the year {m.group(0)} is after {year} BC")
    for m in re.finditer(r'\b(\d{4,}) BC\b', text):
        out.append(f"{where}: the year {m.group(0)} has more than 3 digits: write it in words (e.g. 'long ago, in the time of the heroes')")
    for m in re.finditer(r'\b(\d{1,4}) to (\d{1,4}) BC\b|\bbetween (\d{1,4}) and (\d{1,4}) BC\b', text):
        a = int(m.group(1) or m.group(3))
        if a < year:
            out.append(f"{where}: the year {a} BC in '{m.group(0)}' is after {year} BC")
    if re.search(r'\b(?:AD|A\.D\.|CE|C\.E\.)\s*\d+|\b\d+\s*(?:AD|A\.D\.|CE|C\.E\.)(?![\w.])', text):
        out.append(f"{where}: AD or CE date (use BC years up to 272)")
    if re.search(r'\bBCE\b', text):
        out.append(f"{where}: 'BCE' (write BC)")
    m = PLACEHOLDER.search(text)
    if m:
        out.append(f"{where}: a template note {m.group(0)[:60]} is still in the text")
    if re.search(r'\brom_[a-z_]+', text):
        out.append(f"{where}: a game key ({re.search(r'rom_[a-z_]+', text).group(0)}) in text the model reads")
    return out


def validate(mod_dir):
    """Returns (errors, warnings, info); info holds what build.py uses."""
    import scrub
    BC = battle_cultures()
    B = bridge()
    errors, warnings = [], []
    mod_dir = os.path.abspath(mod_dir)
    mod = read_json(os.path.join(mod_dir, 'mod.json'), errors, 'mod.json')
    if mod is None:
        return errors, warnings, {}
    errors += json_placeholders(mod, 'mod.json')
    for k in ('factions', 'culture_packs'):
        if mod.get(k) is not None and not list_of_text(mod[k]):
            errors.append(f"mod.json: {k} must be a list of file paths (texts), not {type(mod[k]).__name__}")
            mod[k] = []
    if mod.get('battle') is not None and not isinstance(mod['battle'], str):
        errors.append(f"mod.json: battle must be a file path (text), not {type(mod['battle']).__name__}")
        mod.pop('battle')
    names = json.load(open(os.path.join(ROOT, 'game', 'data', 'names.json'), encoding='utf-8'))['names']
    land = json.load(open(os.path.join(ROOT, 'game', 'data', 'regions.json'), encoding='utf-8'))['land']
    terms = scrub.build_terms()
    year = 272

    def fac_ok(k, where):
        if not isinstance(k, str) or k not in names:
            errors.append(f"{where}: faction key {k!r} is not in game/data/names.json")

    def reg_ok(k, where):
        if not isinstance(k, str) or k not in land:
            errors.append(f"{where}: region key {k!r} is not a land region of game/data/regions.json")
        elif not land[k].get('province_table') or not land[k].get('settlements'):
            errors.append(f"{where}: region key {k!r} has no province and no settlement in game/data/regions.json (a river or terra incognita), "
                          "not a settled region")

    rulers = mod.get('rulers') or []
    if not list_of_text(rulers) or not rulers or len(set(rulers)) != len(rulers):
        errors.append("mod.json: rulers must be a list of faction keys, each once")
        rulers = [k for k in rulers if isinstance(k, str)] if isinstance(rulers, list) else []
    for k in rulers:
        fac_ok(k, 'mod.json rulers')
    fac_ok(mod.get('seat'), 'mod.json seat')
    if mod.get('seat') and mod.get('seat') != 'rom_parthia':
        warnings.append(f"seat {mod.get('seat')}: campaign/frontend_start.sh always starts the campaign as rom_parthia")
    if mod.get('seat') in rulers:
        warnings.append(f"seat {mod.get('seat')} is also a ruler: the game reports on him each turn but no model answers for him")

    # the included rulers (an existing rulers.json and prompts.json)
    inc = mod.get('include') or {}
    inc_men, inc_traits, inc_prompts = {}, {}, {}
    if not isinstance(inc, dict):
        errors.append("mod.json: include must be an object")
        inc = {}
    if inc.get('rulers_json'):
        d = read_json(rel(mod_dir, inc['rulers_json']), errors, 'include rulers_json')
        if d:
            inc_men, inc_traits = d.get('MEN') or {}, d.get('traits') or {}
            if not isinstance(inc_men, dict) or not all(isinstance(v, dict) for v in inc_men.values()):
                errors.append("include rulers_json: MEN must be an object of faction -> object")
                inc_men = {}
        p = read_json(rel(mod_dir, inc.get('prompts_json') or os.path.join(os.path.dirname(inc['rulers_json']), 'prompts.json')),
                      errors, 'include prompts_json')
        inc_prompts = p or {}

    # the new rulers (faction files)
    factions = {}
    for fp in mod.get('factions') or []:
        path = rel(mod_dir, fp)
        f = read_json(path, errors, fp)
        if not f:
            continue
        F = f.get('faction')
        where = f"{fp} ({F})"
        fac_ok(F, where)
        if not isinstance(F, str):
            continue
        errors += json_placeholders(f, fp)
        if F in factions:
            errors.append(f"{where}: a second faction file for {F}")
        if F in inc_men and F in rulers:   # the faction file replaces the included ruler (build.py uses it)
            warnings.append(f"{where}: {F} is in the included rulers.json too: this faction file replaces it")
        if F not in rulers:
            warnings.append(f"{where}: {F} is not in mod.json's rulers: this faction file is not used")
        bad_req = False
        for k in ('man', 'label', 'sheet', 'culture'):
            if not f.get(k) or not isinstance(f.get(k), str):
                errors.append(f"{where}: '{k}' is missing" + ('' if f.get(k) is None else f" (or not a text: {type(f[k]).__name__})"))
                bad_req = True
        if isinstance(f.get('culture'), str) and f['culture'] and not re.fullmatch(r'[a-z_]+', f['culture']):
            errors.append(f"{where}: culture {f['culture']!r} must be lower case letters and _")
        for lst in ('war_candidates', 'start_friends', 'home_regions', 'everyday_regions'):
            if f.get(lst) is not None and not (isinstance(f[lst], list) and all(isinstance(x, str) for x in f[lst])):
                errors.append(f"{where}: {lst} must be a list of keys (texts), not {type(f[lst]).__name__}")
                f[lst] = [x for x in f[lst] if isinstance(x, str)] if isinstance(f[lst], list) else []
        for lst in ('war_candidates', 'start_friends'):
            for k in f.get(lst) or []:
                fac_ok(k, f"{where} {lst}")
        if not f.get('war_candidates'):
            warnings.append(f"{where}: no war_candidates (he is offered no war by name)")
        for k in f.get('home_regions') or []:
            reg_ok(k, f"{where} home_regions")
        for k in ('aggression', 'personality'):
            if f.get(k) == '':
                f.pop(k)
            elif f.get(k) is not None and not isinstance(f[k], str):
                errors.append(f"{where}: {k} must be text (or left out), not {type(f[k]).__name__}")
                f.pop(k)
        for k in ('culture_name', 'forename_key'):
            if f.get(k) is not None and not isinstance(f[k], str):
                errors.append(f"{where}: {k} must be text, not {type(f[k]).__name__}")
                f.pop(k)
        if f.get('aggression') is not None and f['aggression'] not in B.AGGRESSION_ORD:
            errors.append(f"{where}: aggression must be one of {sorted(B.AGGRESSION_ORD)}")
        if f.get('personality') is not None and not re.fullmatch(r'[A-Za-z0-9_]+', f['personality']):
            errors.append(f"{where}: personality key must be letters, digits and _")
        if f.get('language') is not None and (not isinstance(f['language'], str) or not f['language'].strip()):
            errors.append(f"{where}: language must be the name of his own language (e.g. Greek)")
        codes = everyday_codes()
        for c in f.get('everyday_regions') or []:
            if c not in codes:
                errors.append(f"{where}: everyday_regions {c!r} is not a land code of everyday.py (brain/everyday/places.json: {sorted(codes)})")
        kn = f.get('knowledge') or {}
        if not isinstance(kn, dict):
            errors.append(f"{where}: knowledge must be an object")
            kn = {}
        for lst in ('leave_out_kinds', 'leave_out_ids'):
            if kn.get(lst) is not None and not (isinstance(kn[lst], list) and all(isinstance(x, str) for x in kn[lst])):
                errors.append(f"{where}: knowledge.{lst} must be a list of texts, not {type(kn[lst]).__name__}")
                kn[lst] = []
        if not isinstance(f.get('trait_reasons') or {}, dict):
            errors.append(f"{where}: trait_reasons must be an object")
            f['trait_reasons'] = {}
        if kn.get('from') not in KNOWLEDGE:
            errors.append(f"{where}: knowledge.from must be one of {KNOWLEDGE} (the cultures of brain/known_world.json)")
        kw = json.load(open(os.path.join(ROOT, 'brain', 'known_world.json'), encoding='utf-8'))
        ids = {it['id'] for it in kw['items']}
        for i in kn.get('leave_out_ids') or []:
            if i not in ids:
                errors.append(f"{where}: knowledge.leave_out_ids {i!r} is not an item of known_world.json")
        sheet_p = f.get('sheet') if isinstance(f.get('sheet'), str) else None
        sp = rel(os.path.dirname(path), sheet_p) if sheet_p else None
        sp = sp if sp and os.path.exists(sp) else (rel(mod_dir, sheet_p) if sheet_p else None)
        if not sp or not os.path.exists(sp):
            errors.append(f"{where}: sheet {f.get('sheet')!r} not found")
            continue
        sheet = open(sp, encoding='utf-8').read()
        if '<!--' in sheet or PLACEHOLDER.search(sheet):
            errors.append(f"{where}: the sheet still has template notes or <placeholders>")
        scores = {}
        for a in TRAIT_AXES:
            try:
                n = B.trait(sheet, a)
            except ValueError as e:
                errors.append(f"{where}: trait {a!r} must appear exactly once as '{a} N (reason)': {e}")
                continue
            if not 0 <= n <= 10:
                errors.append(f"{where}: trait {a} is {n}, not 0 to 10")
            scores[a] = n
        for a in REASON_AXES:
            r = (f.get('trait_reasons') or {}).get(a)
            if not r:
                errors.append(f"{where}: trait_reasons has no {a!r}")
            elif a in scores and not str(r).startswith(f"{scores[a]}:"):
                errors.append(f"{where}: trait_reasons {a!r} starts '{str(r)[:4]}' but the sheet says {scores[a]}")
        if not re.search(r'[Bb]orn[^.]*?about (\d{3}) BC', sheet):
            errors.append(f"{where}: the sheet must say 'born ... about <YEAR> BC' (the sheet builder reads his age from it)")
        txt_of = lambda k: f.get(k) if isinstance(f.get(k), str) else None
        own = name_set(txt_of('label'), names.get(F), txt_of('culture'), txt_of('culture_name'))
        errors += text_faults(sheet, f"{where} sheet", terms, year, own=own)
        errors += text_faults(txt_of('label') or '', f"{where} label", terms, year, own=own)
        if bad_req:
            continue
        factions[F] = dict(f, _sheet_path=sp, _sheet=sheet, _scores=scores)

    for k in rulers:
        if k not in factions and k not in inc_men:
            errors.append(f"ruler {k}: neither in the included rulers.json nor in a faction file")
    men_ids = [inc_men[k].get('man') for k in rulers if k in inc_men and k not in factions] + [f.get('man') for f in factions.values()]
    if len(set(men_ids)) != len(men_ids):
        errors.append(f"man ids are not unique: {men_ids}")
    for k in rulers:
        if k in inc_men and k not in factions and inc_men[k].get('man') not in inc_prompts:
            errors.append(f"ruler {k}: his man {inc_men[k].get('man')!r} has no sheet in the included prompts.json")
    pack_data = {}   # culture -> the pack's JSON (its culture_name is one of the culture's own names)

    def culture_own(cul, pk=None):   # the names of a culture: itself, its written name, and the mod's factions of that culture
        fs = [F for F, f in factions.items() if f.get('culture') == cul]
        pk = pk or pack_data.get(cul) or {}
        return name_set(cul, pk.get('culture_name'), *[names.get(F) for F in fs], *[factions[F].get('culture_name') for F in fs])

    # culture packs
    packs, pack_men = {}, []
    for pp in mod.get('culture_packs') or []:
        path = rel(mod_dir, pp)
        pk = read_json(path, errors, pp)
        if not pk:
            continue
        errors += json_placeholders(pk, pp)
        cul = pk.get('culture')
        if not cul or not isinstance(cul, str) or os.path.basename(path) != f"pack_{cul}.json":
            errors.append(f"{pp}: the file must be named pack_<culture>.json with that culture inside (culture {cul!r})")
            continue
        for k in ('culture_name', 'language'):
            if pk.get(k) is not None and not isinstance(pk[k], str):
                errors.append(f"{pp}: {k} must be text, not {type(pk[k]).__name__}")
        pack_data[cul] = pk
        if not isinstance(pk.get('men') or [], list) or not all(isinstance(m, dict) for m in pk.get('men') or []):
            errors.append(f"{pp}: men must be a list of objects")
            continue
        kept = {r['id'] for r in B.culture_pack_rows([os.path.dirname(path)]) if r.get('_pack') == os.path.basename(path)}
        for m in pk.get('men') or []:
            mid = m.get('id')
            t = m.get('temperament')
            if not (isinstance(t, dict) and all(isinstance(t.get(k), int) and not isinstance(t.get(k), bool) and 0 <= t[k] <= 10
                                                for k in B.PACK_AXES.values())):
                errors.append(f"{pp}: man {mid!r}: temperament must give the six scores as whole numbers 0-10 ({', '.join(B.PACK_AXES.values())}; not true/false)")
            if mid not in kept:
                errors.append(f"{pp}: man {mid!r} would be left out by the bridge (id, name and six temperament scores 0-10 needed)")
            for k in ('name', 'class', 'home', 'rank_name', 'home_region'):
                if m.get(k) is not None and not isinstance(m[k], str):
                    errors.append(f"{pp}: man {mid}: {k} must be text")
            if m.get('age') is not None and (isinstance(m['age'], bool) or not isinstance(m['age'], int)):
                errors.append(f"{pp}: man {mid}: age must be a whole number")
            vals = m.get('values')
            if vals is not None and not (isinstance(vals, dict) and all(isinstance(v, (int, float)) and not isinstance(v, bool) and 0 <= v <= 10 for v in vals.values())):
                errors.append(f"{pp}: man {mid}: values must be a table of name -> number 0-10")
                vals = {}
            for v in (vals or {}):
                if v in TRAIT_AXES or v.replace('_', ' ') in TRAIT_AXES:
                    errors.append(f"{pp}: man {mid}: a value named {v!r} reads as a trait (the sheet would have it twice)")
            for k in ('goals', 'fears', 'languages'):
                if m.get(k) is not None and not list_of_text(m[k]):
                    errors.append(f"{pp}: man {mid}: {k} must be a list of texts")
            if m.get('beliefs') is not None and not (isinstance(m['beliefs'], list) and all(isinstance(b, str) or (isinstance(b, dict) and isinstance(b.get('text'), str)) for b in m['beliefs'])):
                errors.append(f"{pp}: man {mid}: beliefs must be a list of texts (or of {{\"text\": ...}})")
            mems = m.get('memories')
            if mems is not None and not (isinstance(mems, list) and all(isinstance(x, str) or (isinstance(x, dict) and isinstance(x.get('text'), str)) for x in mems)):
                errors.append(f"{pp}: man {mid}: memories must be a list of texts or of {{\"year_bc\": ..., \"text\": ...}}")
                mems = []
            if m.get('home_region'):
                reg_ok(m['home_region'], f"{pp} man {mid}")
            txt = ' '.join([str(m.get('name') or ''), str(m.get('home') or ''), str(m.get('rank_name') or '')]
                           + [b['text'] if isinstance(b, dict) else str(b) for b in (m.get('beliefs') if isinstance(m.get('beliefs'), list) else [])]
                           + [x['text'] if isinstance(x, dict) else str(x) for x in mems or []]
                           + [str(x) for x in (m.get('goals') if isinstance(m.get('goals'), list) else [])]
                           + [str(x) for x in (m.get('fears') if isinstance(m.get('fears'), list) else [])])
            errors += text_faults(txt, f"{pp} man {mid}", terms, year, own=culture_own(cul, pk) | name_set(m.get('name')))
            for x in mems or []:
                if isinstance(x, dict) and x.get('year_bc') is not None:
                    y = year_of(x['year_bc'])
                    if y is None:
                        errors.append(f"{pp} man {mid}: a memory's year_bc {x['year_bc']!r} is not a whole number")
                    elif y < year:
                        errors.append(f"{pp} man {mid}: a memory of {y} BC is after {year} BC")
        packs[cul] = path
        pack_men += [r for r in B.culture_pack_rows([os.path.dirname(path)]) if r.get('_pack') == os.path.basename(path)]
    ids = [r['id'] for r in pack_men]
    if len(set(ids)) != len(ids):
        errors.append("pack man ids are not unique across the packs")

    gen = []
    if os.path.exists(B.GENERATOR_JSONL):
        with open(B.GENERATOR_JSONL, encoding='utf-8') as fh:
            gen = [json.loads(l) for l in fh if l.strip()]
    else:
        warnings.append(f"the generator batch {B.GENERATOR_JSONL} is not here: only culture packs are counted for heirs")
    gen_ids = {r['id'] for r in gen}
    for r in pack_men:
        if r['id'] in gen_ids:
            errors.append(f"pack man {r['id']}: the same id is in the generator batch")
    for r in pack_men:   # every ruler of a pack must build a sheet the bridge reads
        try:
            sh, _ = B.heir_sheet(r, None)
            B.traits_of(sh)
            errors += text_faults(sh, f"pack man {r['id']} (his sheet)", terms, year,
                                  own=culture_own(r['culture']) | name_set(r.get('name')))
        except Exception as e:
            errors.append(f"pack man {r['id']}: the bridge cannot build his sheet: {type(e).__name__}: {e}")
    heirs = {}
    for k in rulers:
        cul = factions[k]['culture'] if k in factions else ((inc_men.get(k) or {}).get('culture') or B.CULTURE_OF.get(k))
        if not cul:
            errors.append(f"ruler {k}: no culture (set 'culture' in his faction file)")
            continue
        if cul in heirs:
            continue
        used = set(men_ids)
        n_ok, first_err = 0, None
        for r in [x for x in pack_men if x['culture'] == cul] + [x for x in gen if x.get('culture') == cul][:5]:
            if r['id'] in used:
                continue
            try:
                sh, _ = B.heir_sheet(r, None)
                B.traits_of(sh)
                errors_here = text_faults(sh, f"heir {r['id']}", terms, year, own=culture_own(cul) | name_set(r.get('name')))
                if errors_here:
                    first_err = errors_here[0]
                    continue
                n_ok += 1
            except Exception as e:
                first_err = f"{type(e).__name__}: {e}"
        heirs[cul] = n_ok
        if n_ok == 0:
            errors.append(f"culture {cul} (ruler {k}): no usable heir in the generator batch or the culture packs"
                          + (f" (last fault: {first_err})" if first_err else ''))

    # battle
    bpath = rel(mod_dir, mod['battle']) if mod.get('battle') else None
    bcfg = None
    if bpath:
        try:
            bcfg = BC.load_config(bpath)
        except BC.ConfigError as e:
            errors.append(f"battle config: {e}")
        if bcfg:
            braw = read_json(bpath, [], 'battle config')
            if braw:
                errors += json_placeholders(braw, 'battle config')
            for k in bcfg['factions']:
                fac_ok(k, 'battle factions')
                if k not in rulers:
                    warnings.append(f"battle config: {k} is not a ruler of this mod")
            for c, e in bcfg['cultures'].items():
                if e['doctrine_text']:
                    bf = [k for k, v in bcfg['factions'].items() if v == c]
                    own = culture_own(c) | name_set(c, *[names.get(k) for k in bf])
                    errors += text_faults(e['doctrine_text'], f"battle doctrine {c}", terms, year, own=own)
            for k, p in bcfg['personas'].items():
                fac_ok(k, 'battle personas')
                src = factions.get(k) or inc_men.get(k) or {}   # an included ruler's own names too
                own = name_set(names.get(k), src.get('label'), src.get('culture'), src.get('culture_name'))
                errors += text_faults(p, f"battle persona {k}", terms, year, own=own)
    info = {'mod': mod, 'factions': factions, 'inc_men': inc_men, 'inc_traits': inc_traits,
            'inc_prompts': inc_prompts, 'packs': packs, 'pack_data': pack_data, 'battle': bpath, 'heirs': heirs, 'rulers': rulers}
    return errors, warnings, info


def main(argv):
    if len(argv) != 1:
        print(__doc__)
        return 2
    errors, warnings, info = validate(argv[0])
    for w in warnings:
        print('warning:', w)
    for e in errors:
        print('error:', e)
    return 0 if not errors else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
