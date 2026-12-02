#!/usr/bin/env python3
"""Tests sea/pathd.py on the game map: land, embark and shore steps, and the serve loop."""
import os
import subprocess
import sys
import tempfile
import time

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
SEA = os.path.join(os.path.dirname(HERE), 'sea')
sys.path.insert(0, SEA)
import pathd      # noqa: E402
import ppd_path   # noqa: E402

m = ppd_path.Map(pathd.DEFAULT_PPD)
P = F = 0


def ck(cond, msg):
    global P, F
    if cond:
        P += 1
    else:
        F += 1
        print('FAIL', msg)


def f(a):
    s = a.split()
    return (int(s[2]), int(s[3]), s[4]) if s[2] != 'none' else None


ans = pathd.answer
rome = ans(m, 'r', 313, 379, 267, 373, {(313, 379)})
ck(f(rome) == (308, 377, 'land') and 'shore=back_from_307,376' in rome, 'Roma to Corsica land step: ' + rome)
ck('hexes=46 legs=land7/sea38/land2 path_to=267,373' in rome, 'the route fields: hexes, legs, path_to')
nxt = ans(m, 'r2', 308, 377, 267, 373, {(308, 377)})
ck(f(nxt) == (306, 376, 'embark'), 'next turn boards at 306,376: ' + nxt)
pyr = ans(m, 'p', 400, 357, 370, 355, {(400, 357), (397, 356)})
ck(f(pyr) == (397, 355, 'embark') and 'shore=' not in pyr, 'an embark step is unchanged: ' + pyr)
mac = ans(m, 'm', 494, 388, 517, 386, set())
ck(f(mac) == (494, 382, 'land') and 'shore=' not in mac, 'a land route is unchanged: ' + mac)
occ = ans(m, 'o', 313, 379, 267, 373, {(313, 379), (308, 377)})
ck(f(occ) == (309, 377, 'land'), 'one more hex back: ' + occ)
blk = ans(m, 'b', 308, 377, 267, 373, {(308, 377), (306, 376)})
ck(f(blk) == (307, 376, 'land') and 'shore=' not in blk, 'sea hex taken, no shore choice: ' + blk)
same = ans(m, 's', 313, 379, 313, 379, set())
ck(same == 'ANS s none - none why=already_there', 'start = target: already_there: ' + same)
nowhere = ans(m, 'n', 313, 379, 0, 0, set())
ck(f(nowhere) is None and 'why=' in nowhere, 'unreachable target gives none with reason: ' + nowhere)
ck(pathd.parse_occ('1,2;3,4') == {(1, 2), (3, 4)} and pathd.parse_occ('') == set(), 'parse_occ reads x,y;x,y')

with tempfile.TemporaryDirectory(prefix='tw_pathd.') as g:
    p = subprocess.Popen([sys.executable, '-B', os.path.join(SEA, 'pathd.py'), 'serve', g, pathd.DEFAULT_PPD])
    try:
        open(os.path.join(g, 'path_req.txt'), 'w').write('REQ 7_1 rom_rome 5 313 379 267 373 occ 313,379\n')
        got = ''
        for _ in range(100):
            try:
                got = open(os.path.join(g, 'path_ans.txt')).read().strip()
            except OSError:
                got = ''
            if got:
                break
            time.sleep(0.2)
        ck(got.startswith('ANS 7_1 308 377 land ') and 'shore=back_from_307,376' in got, 'serve answers path_req.txt: ' + got)
        open(os.path.join(g, 'path_req.txt'), 'w').write('REQ 7_2 rom_rome 5 x y z\n')
        open(os.path.join(g, 'path_req.txt'), 'w').write('REQ 7_3 rom_rome 5 313 379 267 373\n')
        time.sleep(1)
        ck(open(os.path.join(g, 'path_ans.txt')).read().startswith('ANS 7_3 '), 'a bad request does not stop the helper')
    finally:
        open(os.path.join(g, 'pathd_stop.txt'), 'w').close()
        try:
            p.wait(timeout=10)
        except subprocess.TimeoutExpired:
            p.kill()
    log = open(os.path.join(g, 'pathd.log')).read()
    ck('START' in log and log.rstrip().endswith('STOP'), 'pathd.log has START and STOP lines')
print('%s %d of %d' % ('pathd tests: all passed' if F == 0 else 'pathd tests: FAILED', P, P + F))
sys.exit(1 if F else 0)
