#!/usr/bin/env python3
"""Runs check_run.py on made-up run folders and on the runs in records/."""
import atexit
import json
import os
import shutil
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import check_run as cf   # noqa: E402

R, C, M = 'rom_rome', 'rom_carthage', 'rom_macedon'
N = 10                       # planned turns; STATE turn=11 is needed
ENEMY = {R: 'rom_etruscan', C: 'rom_turdetani', M: 'rom_tylis'}
KEEP_R = "Keep Rome's wars and treaties as they are this year."
DEFENSE = 'Keep your armies on defense at home this year (no offensive target).'
PRESS = 'Press on against Syracusae (Syracuse): keep it as your war aim.'
NOWAR = 'No new war and no peace this year.'
WAR_EPIRUS = 'Declare war on Epirus.'

BASE = dict(stop=False, drop_last=False, forced=0, code=0, noeff_told=True, silent_extra_noeff=0,
            crossing='landed', far='ok', strikes='ok', peace_case='peace', rome_band='mid', war_on_menu=True, rome_break=False,
            heir='ok', refreeze=False, war_target='ok', no_death=False, drop_march=None, slave=False)


def build(path, **kw):
    o = dict(BASE, **kw)
    if os.path.exists(path):
        shutil.rmtree(path)
    os.makedirs(path)
    W = lambda name, text: open(os.path.join(path, name), 'w').write(text)
    W('run_header.txt', 'run_start fake\nstop fake game=1:TERM bridge=2:TERM\n')
    W('autoplay_on.txt', f'{N}\n')
    W('rulers.json', json.dumps({'order': [R, C, M], 'MEN': {k: {'man': 'm-' + k, 'label': k} for k in (R, C, M)},
                                 'traits': {k: {a: {'score': 5} for a in cf.AXES} for k in (R, C, M)}}))
    gl, last = [], N + 1 - (1 if o['drop_last'] else 0)
    for t in range(1, last + 1):
        for f in (R, C, M):
            ev = []
            if f == C and t in (2, 3) and o['peace_case'] != 'no_case':
                ev.append(f'battle_lost:{ENEMY[C]}:rom_x')
            elif t % 3 == 0 or t == 4:
                ev.append(f'battle_won:{ENEMY[f]}:rom_x')
            if f == M and t == 4 and not o['no_death']:
                ev.append('leader_changed:rom_macedon:names_name_2')
            if f == M and t == 4 and o['noeff_told']:
                ev.append('order_no_move:rom_thessalia:army_gone')
            march = 'none' if f == R else 'rom_sicily'
            aw = ENEMY[f] + (',rom_slave' if f == C and o['slave'] else '')   # an uprising at war with Carthage from turn 1
            gl.append(f'00:{t:02d}:00 | STATE turn={t} | faction={f} | at_war={aw} | events={";".join(ev)} | army=10@100,100 | '
                      f'armies=5:10@100,100 | targets=rom_x:{ENEMY[f]}:20 | march={march} | check=ok | load=0 | seq={t} | leader=names_name_1')
    gl.append(f'00:{last:02d}:30 | AUTOPLAY stopped: turn {N + 1} is past the last turn {N}')
    gl.append(f'00:{last:02d}:31 | QUIT QuitForScript: ok=true')      # after the clean finish, not an abort
    if o['stop']:
        gl.insert(20, '00:05:00 | STOP end turn button failed turn=5 poll=1')
    W('from_game.log', '\n'.join(gl) + '\n')
    dl = []
    for t in range(1, N + 1):
        dl.append(f'DIP {t} 00:{t:02d}:00 TREATIES t={t} {R} n=2 rom_syracuse=current_treaty_trade_agreement/rom_Hellenistic/sc_rom_greek,'
                  f'rom_epirus=rom_Hellenistic/sc_rom_greek,{ENEMY[R]}=current_treaty_at_war/rom_Roman/sc_rom_roman')
    W('diplo.log', '\n'.join(dl) + '\n')
    W('diplo_state.json', json.dumps({'breaks': []}))
    bl = [{'event': 'start', 'rulers': [R, C, M], 'men': {k: {'man': 'm-' + k} for k in (R, C, M)}, 'sheet_sources': {}}]
    orders_by_turn = {t: [] for t in range(1, N + 1)}
    nth = 0
    for t in range(1, N + 1):
        for f in (R, C, M):
            nth += 1
            bands = {'risk appetite': 'mid', 'patience': 'mid', 'temper': 'mid', 'stubbornness': 'mid',
                     'loyalty': (o['rome_band'] if f == R else 'mid'), 'friendliness': 'mid'}
            diplo, army, orders = NOWAR, PRESS, []
            options = []
            scores = []
            if f == R:
                diplo, army = KEEP_R, DEFENSE
                options = [['d1', KEEP_R, []], ['a1', DEFENSE, []]]
                if o['war_on_menu'] or t != 3:
                    options.append(['d2', WAR_EPIRUS, [f'{R} declare_war rom_epirus']])
                scores = [[WAR_EPIRUS, 0.1, []], [KEEP_R, 0.5, []]]
                if o['rome_break'] and t == 4:
                    diplo = 'Declare war on Syracuse.'
                    orders = [f't4 {R} declare_war rom_syracuse']
                    options.append(['d3', diplo, orders])
                    scores.append([diplo, 0.2, []])
            elif f == C:
                options = [['d1', NOWAR, []], ['a1', PRESS, []]]
                if t == 1:
                    army = "March your army on Messana (Syracuse) (about three years' march)."
                    orders = [f't1 {C} march rom_sicily army=9 turns=3']
                    options.append(['a2', army, orders])
                if t == 3 and o['peace_case'] == 'peace':
                    options.append(['d2', 'Seek peace with Turdetani.', []])
                if t == 3 and o['peace_case'] in ('peace_joined', 'peace_joined_other'):   # answer to a waiting offer joined with a peace
                    other = 'Turdetani' if o['peace_case'] == 'peace_joined' else 'Gaetuli'
                    options.append(['d2', f"Put off Rome's offer of peace, and seek peace with {other}.", []])
            else:
                options = [['d1', NOWAR, []], ['a1', DEFENSE, []]]
                army = DEFENSE
                if f == M and t == 6 and o['war_target'] == 'no_target':
                    army = 'Wait and see.'
                if f == M and t == 2:
                    army = "March your army on Larissa (Epirus) (about two years' march)."
                    orders = [f't2 {M} march rom_thessalia army=18 turns=2']
                    options.append(['a2', army, orders])
                if f == M and t == 5:
                    diplo = "Refuse Rome's offer of peace."
                    army = PRESS
                    options.append(['d2', diplo, []])
            src = 'model'
            if nth <= o['forced']:
                src = 'forced'
            elif o['forced'] < nth <= o['forced'] + o['code']:
                src = 'code'
            illegal = []
            if f == R and t == 2:
                illegal = [['Take Foo.', 'no army of yours can reach it within 4 years; your forces must rebuild or wait']]
            ev = {'event': 'decision', 'turn': t, 'faction': f, 'skipped': False, 'bands': bands, 'check_status': 'ok', 'options': options,
                  'removed': [], 'illegal': illegal, 'scores': scores, 'chosen': 'x+y', 'chosen_text': diplo + ' ' + army,
                  'chosen_diplo': diplo, 'chosen_army': army, 'kind': 'K+K', 'source': src, 'why_source': src, 'decided_by': src,
                  'used_default': False, 'code_reason': None, 'orders': orders}
            bl.append(ev)
            orders_by_turn[t].extend(orders)
        if t == 4 and not o['no_death']:
            bl.append({'event': 'leader_changed', 'turn': 4, 'faction': M, 'old': 'a', 'new': 'b', 'new_name': 'Elasus'})
            h = {'event': 'heir', 'turn': 4, 'faction': M, 'old_label': 'Antigonos', 'new_label': 'Pyrrhos', 'generator_id': 'gen-0012',
                 'culture': 'macedonian', 'private_cleared': True, 'public_kept': 3}
            if o['heir'] == 'ok':
                bl.append(h)
            elif o['heir'] == 'not_cleared':
                h['private_cleared'] = False
                bl.append(h)
    W('bridge_log.jsonl', '\n'.join(json.dumps(e) for e in bl) + '\n')
    for t, lines in orders_by_turn.items():
        W(f'orders_t{t}.txt', f'ORDERS v2 turn={t} load=0 rulers=3\n' + ''.join(x + f' #{t}.x.{i}\n' for i, x in enumerate(lines)) + f'END {len(lines)}\n')
    a, n = [], [0]

    def L(tag, rest):
        n[0] += 1
        a.append(f'ATK {n[0]} 00:00:00 {tag} {rest}')

    def job(num, t, fac, mode, aim, axy, cqi, start, tfac, txy, reach, steptxt='', hexes=None, battle=False, now=None, noeff=None,
            refreeze=False, why=None):
        L('HOLD', f't={t} fac={fac} job={num} timer ok=true')
        d = max(abs(start[0] - axy[0]), abs(start[1] - axy[1]))
        extra = f' step={steptxt} route_hexes={hexes}' if steptxt else ''
        L(mode, f't={t} fac={fac} aim={aim}@{axy[0]},{axy[1]} cqi={cqi}@{start[0]},{start[1]} units=8 ins=false -> {tfac} cqi=99@{txy[0]},{txy[1]} '
                f'units=6 from_city=0 d={d} can_reach={reach} arm=1 reset=nil{extra} enable=nil order=nil held=yes')
        if battle:
            L('PENDING', f't={t} attacker={fac} cqi={cqi}@{start[0]},{start[1]} defender={tfac} cqi=99@{txy[0]},{txy[1]} ordered=YES')
        if noeff:
            L('NO_EFFECT', f't={t} fac={fac} cqi={cqi} at {start[0]},{start[1]} aim={aim}: no move and no battle, given back to the AI ({noeff})')
        now = now or start
        L('RELEASE', f't={t} fac={fac} job={num} why={why or ("battle done after 0 s" if battle else "stopped after 10 s")} cqi={cqi} '
                     f'now {now[0]},{now[1]} polls=1 freeze=nil release ok=true end_turn ok=true')
        if noeff:
            L('REFREEZE' if refreeze else 'NO_REFREEZE', f'fac={fac} cqi={cqi}' + ('' if refreeze else ': its order had no effect, it stays with the AI'))
        L('TURN_END', f't={t} fac={fac} ordered cqi={cqi} was {start[0]},{start[1]} now {now[0]},{now[1]} target {tfac} cqi=99 now {txy[0]},{txy[1]}')

    miss = o['strikes'] == 'miss'
    job(1, 1, R, 'ATTACK', 'rom_x', (120, 100), 5, (100, 100), ENEMY[R], (120, 100), 'true', battle=not miss, now=(110, 100))
    job(2, 1, M, 'ATTACK', 'rom_y', (120, 110), 18, (100, 110), ENEMY[M], (120, 110), 'true', battle=not miss, now=(110, 110))
    job(7, 2, R, 'ATTACK', 'rom_x', (120, 100), 5, (110, 100), ENEMY[R], (120, 100), 'true', battle=not miss, now=(115, 100))
    job(8, 3, R, 'ATTACK', 'rom_x', (120, 100), 5, (115, 100), ENEMY[R], (120, 100), 'true', battle=not miss, now=(118, 100))
    if o['strikes'] == 'far_miss':   # can_reach=true at d=30, closer, no battle
        job(10, 5, M, 'ATTACK', 'rom_y', (130, 110), 18, (100, 110), ENEMY[M], (130, 110), 'true', battle=False, now=(115, 110))
    if o['drop_march']:   # a march order that never becomes a job: NOAIM on its turn
        L('NOAIM', f't=2 fac={M}')
    else:
        job(6, 2, M, 'FAR_ATTACK', 'rom_thessalia', (140, 110), 18, (100, 110), ENEMY[M], (140, 110), 'false', steptxt='106,110 kind=land', hexes=12,
            now=(106, 110))
    job(9, 3, M, 'ATTACK', 'rom_thessalia', (140, 110), 18, (106, 110), ENEMY[M], (140, 110), 'true', noeff='army_gone', refreeze=o['refreeze'])
    for k in range(o['silent_extra_noeff']):
        job(20 + k, 4 + k, R, 'ATTACK', 'rom_z', (130, 100), 5, (100, 100), ENEMY[R], (130, 100), 'true')
    cr = o['crossing']
    if cr != 'none':
        far = {'ok': 32, 'toofar': 61, 'mismatch': 32}[o['far']]   # 61 hexes is one over the cap
        job(3, 1, C, 'FAR_ATTACK', 'rom_sicily', (140, 100), 9, (100, 100), ENEMY[C], (140, 100), 'false', steptxt='106,100 kind=sea', hexes=far, now=(106, 100))
        job(4, 2, C, 'FAR_ATTACK', 'rom_sicily', (140, 100), 9, (106, 100), ENEMY[C], (140, 100), 'false', steptxt='112,100 kind=sea', hexes=far - 6, now=(112, 100))
        if cr == 'landed':
            job(5, 3, C, 'FAR_ATTACK', 'rom_sicily', (140, 100), 9, (112, 100), ENEMY[C], (140, 100), 'false', steptxt='attack kind=land_ashore', hexes=5, now=(118, 100))
        else:
            job(5, 3, C, 'FAR_ATTACK', 'rom_sicily', (140, 100), 9, (112, 100), ENEMY[C], (140, 100), 'false', steptxt='attack kind=land_ashore', hexes=5,
                noeff='no landing')
    W('atk.log', '\n'.join(a) + '\n')
    if cr == 'failed_told' or cr == 'failed_silent':
        txt = open(os.path.join(path, 'from_game.log')).read()
        ev = 'order_no_move:rom_sicily:' if cr == 'failed_told' else ''
        txt = txt.replace('STATE turn=4 | faction=rom_carthage | at_war=rom_turdetani | events=', 'STATE turn=4 | faction=rom_carthage | at_war=rom_turdetani | events=' + ev, 1)
        W('from_game.log', txt)
    if o['drop_march'] == 'changed_hands':   # the city changed hands in between: not a dropped order
        txt = open(os.path.join(path, 'from_game.log')).read().rstrip('\n')
        W('from_game.log', txt + f'\n00:00:00 | ORDER LINE t2 {M} march rom_thessalia army=18 turns=2 #2.x.0\n00:00:01 | MARCH ended {M}: rom_thessalia changed hands to rom_athens (live)\n')
    if o['far'] == 'mismatch':
        p = os.path.join(path, 'orders_t1.txt')
        W('orders_t1.txt', open(p).read().replace('turns=3', 'turns=1'))
    return path


ALL_PASS = {r: 'pass' for r in ('turns', 'unforced', 'replies', 'land_orders', 'sea_crossings', 'march_range', 'attacks', 'peace_offers', 'war_reasons', 'succession', 'stalled_orders', 'active_wars')}
CASES = [
    ('baseline: every rule passes', {}, ALL_PASS),
    ('turns: abort line and last turn missing', dict(stop=True, drop_last=True), {'turns': 'FAIL'}),
    ('unforced: one forced choice', dict(forced=1), {'unforced': 'FAIL', 'replies': 'pass'}),
    ('replies: four of 30 choices by code', dict(code=4), {'replies': 'FAIL', 'unforced': 'pass'}),
    ('land_orders: no-effect order not told to the ruler', dict(noeff_told=False), {'land_orders': 'FAIL'}),
    ('sea_crossings: crossing fails, ruler told, no landing', dict(crossing='failed_told'), {'sea_crossings': 'FAIL'}),
    ('sea_crossings: crossing fails, ruler not told', dict(crossing='failed_silent'), {'sea_crossings': 'FAIL'}),
    ('march_range: army sent more than 60 route hexes away', dict(far='toofar'), {'march_range': 'FAIL'}),
    ('march_range: told 1 turn, route 3 turns', dict(far='mismatch'), {'march_range': 'FAIL'}),
    ('march_range: a march order dropped: NOAIM on its turn', dict(drop_march='noaim'), {'march_range': 'FAIL'}),
    ('march_range: a march not made because the city changed hands is not a drop', dict(drop_march='changed_hands'), {'march_range': 'pass'}),
    ('attacks: strikes in reach start no battle', dict(strikes='miss'), {'attacks': 'FAIL'}),
    ('peace_offers: peace missing after 2 lost battles', dict(peace_case='peace_missing'), {'peace_offers': 'FAIL'}),
    ('peace_offers: an uprising (rom_slave) at war 10 years with no peace option is not a case', dict(slave=True), {'peace_offers': 'pass'}),
    ('peace_offers: the answer to an offer joined with peace with this enemy is peace on the menu', dict(peace_case='peace_joined'), {'peace_offers': 'pass'}),
    ('peace_offers: the answer to an offer joined with peace with another enemy is not', dict(peace_case='peace_joined_other'), {'peace_offers': 'FAIL'}),
    ('attacks: a can_reach strike 30 hexes away with no battle is not a 1-turn strike', dict(strikes='far_miss'), {'attacks': 'pass', 'land_orders': 'pass'}),
    ('war_reasons: Rome loyalty band clamped to high', dict(rome_band='high'), {'war_reasons': 'FAIL'}),
    ('war_reasons: war option off his menu', dict(war_on_menu=False), {'war_reasons': 'FAIL'}),
    ('war_reasons: Rome breaks a treaty without cause', dict(rome_break=True), {'war_reasons': 'FAIL'}),
    ('succession: heir event missing', dict(heir='missing'), {'succession': 'FAIL'}),
    ('succession: heir event: private memory not cleared', dict(heir='not_cleared'), {'succession': 'FAIL'}),
    ('stalled_orders: army refrozen after a no-effect order', dict(refreeze=True), {'stalled_orders': 'FAIL'}),
    ('active_wars: an army choice with no target and not the defensive one', dict(war_target='no_target'), {'active_wars': 'FAIL'}),
    ('no case: no crossing, no death, no lost battles', dict(crossing='none', no_death=True, peace_case='no_case'),
     {'sea_crossings': 'skip', 'succession': 'skip', 'peace_offers': 'skip', 'turns': 'pass', 'active_wars': 'pass'}),
]


RECORDED = (('four_rulers', 10, ['sea_crossings', 'peace_offers']), ('four_rulers_stalled', 9, ['turns', 'land_orders', 'sea_crossings']))


def recorded():
    bad = 0
    for name, n_pass, fails in RECORDED:
        run, res = cf.count(os.path.join(HERE, 'records', name))
        got_pass = sum(1 for r in res if r['status'] == 'pass')
        got_fail = [r['rule'] for r in res if r['status'] == 'FAIL']
        ok = got_pass == n_pass and got_fail == fails and not any(r['status'] == 'skip' for r in res)
        bad += not ok
        if not ok:
            print(f'BAD recorded run {name}: {got_pass} pass, FAIL {" ".join(got_fail)} (wanted {n_pass} pass, FAIL {" ".join(fails)})')
    return bad


def main():
    base = sys.argv[1] if len(sys.argv) > 1 else tempfile.mkdtemp(prefix='tw_check_run.')
    if len(sys.argv) <= 1:
        atexit.register(shutil.rmtree, base, True)
    os.makedirs(base, exist_ok=True)
    bad = 0
    for i, (name, kw, want) in enumerate(CASES):
        folder = build(os.path.join(base, f'case{i:02d}'), **kw)
        run, res = cf.count(folder)
        got = {r['rule']: r['status'] for r in res}
        mism = {k: (v, got.get(k)) for k, v in want.items() if got.get(k) != v}
        others = {k: v for k, v in got.items() if k not in want and v != 'pass'}
        bad += bool(mism)
        if mism:
            print(f'BAD case{i:02d} {name}')
            print('      ' + ' '.join(f'{k}={v}' for k, v in got.items()))
            for k in want:
                if k != 'replies' or want[k] != 'pass':
                    line = next((r['line'] for r in res if r['rule'] == k), '(rule missing)')
                    print(f'      {k} -> {line[:230]}')
            print(f'      EXPECTED differently: {mism}')
            if others and name != 'baseline: every rule passes' and not name.startswith('no case'):
                print(f'      other rules not passing in this folder: {others}')
    bad += recorded()
    print('check_run tests: ' + ('all passed' if not bad else 'FAILED'))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
