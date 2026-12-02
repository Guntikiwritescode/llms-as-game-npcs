#!/usr/bin/env python3
"""Answers the campaign script's path requests from the game's pathfinding file.

Usage: python3 pathd.py serve [GAME_IO [PPD]]   (defaults: $TW_GAME_IO or game_io/, game/files/pathfinding.ppd)
"""
# Request (the campaign script writes game_io/path_req.txt, one line):
#   REQ <id> <faction> <cqi> <ax> <ay> <tx> <ty> [occ x,y;x,y;...]
# Answer (written atomically to game_io/path_ans.txt, one line):
#   ANS <id> <wx> <wy> <kind> hexes=<n> legs=<land/sea legs> path_to=<tx>,<ty> [shore=back_from_X,Y | shore=embark_from_X,Y]
#   ANS <id> none - none why=<reason>
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import ppd_path  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
STEP = 6
DEFAULT_PPD = os.path.join(ROOT, 'game', 'files', 'pathfinding.ppd')


def default_game_io():
    return os.environ.get('TW_GAME_IO') or os.path.join(ROOT, 'game_io')


def _step(m, rid, a, b, occ):
    r = m.path(a, b)
    if not r:
        return "ANS %s none - none why=no_path" % rid, None
    path = r[0]
    if len(path) < 2:
        return "ANS %s none - none why=already_there" % rid, path
    start_sea = m.is_sea(*a)
    k = 0
    kind = None
    for i in range(1, min(STEP, len(path) - 1) + 1):
        h = path[i]
        k = i
        if m.is_sea(*h) != start_sea:
            kind = 'land_ashore' if start_sea else 'embark'
            break
    if kind is None:
        kind = 'sea' if start_sea else 'land'
    if k == 0:
        return "ANS %s none - none why=target_next" % rid, path
    while k > 0 and (path[k] in occ or path[k] == b):
        k -= 1
    if k == 0:
        return "ANS %s none - none why=all_steps_occupied" % rid, path
    if m.is_sea(*path[k]) != start_sea:
        kind = 'land_ashore' if start_sea else 'embark'
    elif kind in ('embark', 'land_ashore'):
        kind = 'sea' if start_sea else 'land'
    w = path[k]
    legs = ppd_path.legs(m, path)
    return "ANS %s %d %d %s hexes=%d legs=%s path_to=%d,%d" % (rid, w[0], w[1], kind, len(path) - 1,
                                                                "/".join("%s%d" % (l[0], l[3]) for l in legs), b[0], b[1]), path


def answer(m, rid, ax, ay, tx, ty, occ):
    """The answer line for one request; a land step stops one hex short of the shore."""
    out, path = _step(m, rid, (ax, ay), (tx, ty), occ)
    f = out.split()
    if path is None or len(f) < 5 or f[2] == 'none' or f[4] != 'land' or m.is_sea(ax, ay):
        return out
    w = (int(f[2]), int(f[3]))
    if w not in path:
        return out
    k = path.index(w)
    if k + 1 >= len(path) or not m.is_sea(*path[k + 1]):
        return out
    j = k - 1
    while j >= 1 and path[j] in occ:
        j -= 1
    if j >= 1:
        new, kind, how = path[j], 'land', 'back'
    else:
        nxt = path[k + 1]
        if nxt in occ or nxt == (tx, ty):
            return out
        new, kind, how = nxt, 'embark', 'embark'
    f[2], f[3], f[4] = str(new[0]), str(new[1]), kind
    return ' '.join(f) + ' shore=%s_from_%d,%d' % (how, w[0], w[1])


def parse_occ(s):
    out = set()
    if not s:
        return out
    for part in s.split(';'):
        if ',' in part:
            x, y = part.split(',')
            out.add((int(x), int(y)))
    return out


def serve(gio, ppd):
    m = ppd_path.Map(ppd)
    req, ans, stop = os.path.join(gio, 'path_req.txt'), os.path.join(gio, 'path_ans.txt'), os.path.join(gio, 'pathd_stop.txt')
    log = open(os.path.join(gio, 'pathd.log'), 'a')
    log.write("%s START ppd=%s w=%d h=%d\n" % (time.strftime('%H:%M:%S'), ppd, m.w, m.h))
    log.flush()
    last = None
    while not os.path.exists(stop):
        try:
            line = open(req).read().strip()
        except OSError:
            line = ''
        f = line.split()
        if len(f) >= 8 and f[0] == 'REQ' and f[1] != last:
            last = f[1]
            t0 = time.time()
            try:
                out = answer(m, f[1], int(f[4]), int(f[5]), int(f[6]), int(f[7]), parse_occ(f[9] if len(f) > 9 and f[8] == 'occ' else ''))
            except Exception as e:   # keep serving after a bad request
                out = "ANS %s none - none why=error_%s" % (f[1], type(e).__name__)
            tmp = ans + '.tmp'
            with open(tmp, 'w') as h:
                h.write(out + "\n")
            os.replace(tmp, ans)
            log.write("%s %s -> %s (%.2f s)\n" % (time.strftime('%H:%M:%S'), line[:200], out, time.time() - t0))
            log.flush()
        time.sleep(0.2)
    log.write("%s STOP\n" % time.strftime('%H:%M:%S'))
    log.flush()


if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == 'serve':
        serve(sys.argv[2] if len(sys.argv) > 2 else default_game_io(), sys.argv[3] if len(sys.argv) > 3 else DEFAULT_PPD)
    else:
        sys.exit(__doc__)
