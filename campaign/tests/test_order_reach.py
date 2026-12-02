#!/usr/bin/env python3
"""Tests check_run.order_reach on march orders with and without an atk.log report."""
import os
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import check_run as cf   # noqa: E402

NO_EFFECT = """ATK 21 11:09:14 PREFREEZE_NONE t=20 fac=rom_macedon aim=rom_thracia_moesia army=23 had no effect from 476,374 or was given back as stuck for this aim: not frozen
ATK 22 11:09:14 PROGRESS t=20 fac=rom_macedon aim=rom_thracia_moesia cqi=23 dist was 40 now 40 flat=1
ATK 23 11:09:14 NAMED_NOEFF t=20 fac=rom_macedon aim=rom_thracia_moesia army=23 at 476,374: no_effect before for this aim; no other army is ordered
ATK 24 11:09:14 NOARMY t=20 fac=rom_macedon aim=rom_thracia_moesia army=23: no_effect (NAMED_NOEFF above); no army is ordered this turn
ATK 25 11:09:14 AIM_CLEARED t=20 fac=rom_macedon aim=rom_thracia_moesia army=23 why=no_effect cleared=true
"""
STUCK = """ATK 28 11:12:44 PREFREEZE t=21 fac=rom_macedon aim=rom_thracia_moesia cqi=23@476,376 units=15 disable=nil
ATK 29 11:12:44 PROGRESS t=21 fac=rom_macedon aim=rom_thracia_moesia cqi=23 dist was 40 now 40 flat=2
ATK 30 11:12:44 STUCK t=21 fac=rom_macedon aim=rom_thracia_moesia cqi=23 at 476,376 dist=40: no closer for 2 turns; the order names this army: given back to the AI and the aim ends
ATK 32 11:12:44 NOARMY t=21 fac=rom_macedon aim=rom_thracia_moesia army=23: the named army is stuck (STUCK above); no army is ordered this turn
ATK 33 11:12:44 AIM_CLEARED t=21 fac=rom_macedon aim=rom_thracia_moesia army=23 why=army_stuck cleared=true
"""
RESULTS = []


def check(cond, msg):
    RESULTS.append(bool(cond))
    if not cond:
        print('FAIL ' + msg)


def reach(atk_text, turn):
    with tempfile.TemporaryDirectory(prefix='tw_reach.') as d:
        open(os.path.join(d, 'atk.log'), 'w').write(atk_text)
        open(os.path.join(d, 'autoplay_on.txt'), 'w').write('25\n')
        open(os.path.join(d, f'orders_t{turn}.txt'), 'w').write(f't{turn} rom_macedon take rom_thracia_moesia army=23 turns=6\n')
        out = [r for r in cf.order_reach(cf.Run(d)) if r['t'] == turn and r['ruler'] == 'rom_macedon']
    return out[0]['reached_as'] if len(out) == 1 else out


drop = lambda s: ''.join(l + '\n' for l in s.splitlines() if ' NOARMY ' not in l)
for name, text, turn, early in (('no-effect', NO_EFFECT, 20, 'NAMED_NOEFF'), ('stuck', STUCK, 21, 'STUCK of the named army')):
    got = reach(text, turn)
    check(got == 'reported', f"{name} t{turn} with NOARMY: {got!r} (wanted 'reported')")
    got0 = reach(drop(text), turn)
    check(got0 == 'missing', f"{name} t{turn} without NOARMY: {got0!r} (wanted 'missing')")
print(f'check_reach tests: {sum(RESULTS)}/{len(RESULTS)} passed')
sys.exit(0 if all(RESULTS) else 1)
