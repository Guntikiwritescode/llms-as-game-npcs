#!/usr/bin/env python3
"""Compiles a mod folder into the files the bridge and the game script read: python3 build.py MOD_DIR OUT_DIR."""
import copy
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
import validate as VM   # noqa: E402


def load_bp():
    import importlib.util
    spec = importlib.util.spec_from_file_location('bp_rulers', os.path.join(ROOT, 'brain', 'prompt.py'))
    bp = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(bp)
    return bp


def known_world_for(kw, f):
    """A copy of known_world.json for the faction's culture, taken from knowledge.from less the items left out."""
    kn = f.get('knowledge') or {}
    src, cul = kn['from'], f['culture']
    out = copy.deepcopy(kw)
    skip_k, skip_i = set(kn.get('leave_out_kinds') or []), set(kn.get('leave_out_ids') or [])
    for it in out['items']:
        it['who'] = dict(it.get('who') or {})
        if cul != src:
            it['who'].pop(cul, None)
        if it.get('kind') in skip_k or it['id'] in skip_i:
            if cul == src:
                it['who'].pop(cul, None)
            continue
        if src in it['who'] and cul != src:
            it['who'][cul] = it['who'][src]
    return out


def build(mod_dir, out_dir):
    errors, warnings, info = VM.validate(mod_dir)
    for w in warnings:
        print('warning:', w)
    if errors:
        for e in errors:
            print('error:', e)
        return 1
    bp = load_bp()
    kw = json.load(open(os.path.join(ROOT, 'brain', 'known_world.json'), encoding='utf-8'))
    mod, factions = info['mod'], info['factions']
    os.makedirs(out_dir, exist_ok=True)
    prompts, men, traits = {}, {}, {}
    for F in info['rulers']:
        if F in factions:
            f = factions[F]
            pack_cn = (info.get('pack_data', {}).get(f['culture']) or {}).get('culture_name')
            cname = f.get('culture_name') or pack_cn or f['culture'].capitalize()
            had = f['culture'] in bp.CULTURE_NAME
            bp.CULTURE_NAME.setdefault(f['culture'], cname)   # the sheet heading names the culture, in this run only
            try:
                prompts[f['man']] = bp.build_reference(f['_sheet'], f['culture'], known_world_for(kw, f), upper=True)
            finally:
                if not had:
                    del bp.CULTURE_NAME[f['culture']]
            e = {'man': f['man'], 'label': f['label'], 'war_candidates': list(f.get('war_candidates') or []),
                 'forename_key': f.get('forename_key') or '', 'culture': f['culture'],
                 'start_friends': list(f.get('start_friends') or [])}
            for k in ('language', 'home_regions', 'everyday_regions'):
                if f.get(k):
                    e[k] = f[k]
            if f.get('culture_name') or pack_cn:
                e['culture_name'] = f.get('culture_name') or pack_cn
            if f.get('aggression'):
                e['aggression'] = f['aggression']
            if f.get('aggression_w') is not None:
                e['aggression_w'] = f['aggression_w']
            if not e['forename_key']:
                del e['forename_key']
            men[F] = e
            traits[F] = {a: dict({'score': f['_scores'][a]}, **({'reason': f['trait_reasons'][a]} if (f.get('trait_reasons') or {}).get(a) else {}))
                         for a in VM.TRAIT_AXES}
        else:
            e = copy.deepcopy(info['inc_men'][F])
            men[F] = e
            prompts[e['man']] = info['inc_prompts'][e['man']]
            if F in info['inc_traits']:
                traits[F] = copy.deepcopy(info['inc_traits'][F])
    def write(name, text):
        p = os.path.join(out_dir, name)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, 'w', encoding='utf-8').write(text)

    write('prompts.json', json.dumps(prompts, indent=1, ensure_ascii=False))
    write('rulers.json', json.dumps({'order': info['rulers'], 'MEN': men, 'traits': traits,
                                     'mod': mod.get('name')}, indent=1, ensure_ascii=False))
    write('rulers_on.txt', ''.join(k + '\n' for k in info['rulers']))
    write('seat.txt', mod['seat'] + '\n')
    pers = [(F, factions[F]['personality']) for F in info['rulers'] if F in factions and factions[F].get('personality')]
    if pers:
        write('personality_on.txt', ''.join(f'{F}={k}\n' for F, k in pers))
    for cul, path in info['packs'].items():
        dst = os.path.join(out_dir, 'cultures', os.path.basename(path))
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copyfile(path, dst)
    if info['battle']:
        bdir = os.path.join(out_dir, 'battle')
        os.makedirs(bdir, exist_ok=True)
        bc = json.load(open(info['battle'], encoding='utf-8'))
        bdst = os.path.join(bdir, os.path.basename(info['battle']))
        docs, moved = {}, False
        for c, e in (bc.get('cultures') or {}).items():
            if e.get('doctrine'):
                src = VM.rel(os.path.dirname(info['battle']), e['doctrine'])
                bn = os.path.basename(e['doctrine'])
                if bn in docs and docs[bn] != os.path.normpath(src):
                    print(f"error: two doctrines are named {bn} ({docs[bn]} and {src}): battle/ would hold one of them")
                    return 1
                docs[bn] = os.path.normpath(src)
                if e['doctrine'] != bn:   # the copy sits in battle/ itself
                    e['doctrine'], moved = bn, True
                shutil.copyfile(src, os.path.join(bdir, bn))
        if moved:
            open(bdst, 'w', encoding='utf-8').write(json.dumps(bc, indent=2, ensure_ascii=False) + '\n')
        else:
            shutil.copyfile(info['battle'], bdst)
    print('built', out_dir)
    return 0


def main(argv):
    if len(argv) != 2:
        print(__doc__)
        return 2
    return build(argv[0], argv[1])


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
