#!/usr/bin/env python3
"""Builds the campaign pack in a temp dir with build.sh and checks what is inside."""
import hashlib
import os
import struct
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
CAMPAIGN = os.path.dirname(HERE)
ROOT = os.path.dirname(CAMPAIGN)
GAME_IO = '/tmp/tw_test_game_io/'
FE_NAME = 'lua_scripts\\frontend_scripted.lua'
GS_NAME = 'campaigns\\main_rome\\scripting.lua'
RESULTS = []


def check(cond, msg):
    RESULTS.append(bool(cond))
    if not cond:
        print('FAIL ' + msg)


def read_pack(path):
    d = open(path, 'rb').read()
    assert d[:4] == b'PFH4', path
    ptype, _, _, n, ilen, _ = struct.unpack('<6I', d[4:28])
    idx, pos, entries = d[28:28 + ilen], 28 + ilen, []
    i = 0
    for _ in range(n):
        size = struct.unpack('<I', idx[i:i + 4])[0]
        end = idx.index(b'\0', i + 4)
        entries.append((idx[i + 4:end].decode('ascii'), size))
        i = end + 1
    out = {}
    for name, size in entries:
        out[name] = d[pos:pos + size]
        pos += size
    return ptype, out


def build(tmp, name):
    env = dict(os.environ, TW_GAME_IO=GAME_IO, LUA_OUT=os.path.join(tmp, name + '_lua'))
    cmd = ['bash', os.path.join(CAMPAIGN, 'build.sh'), os.path.join(tmp, 'tw_%s.pack' % name)]
    p = subprocess.run(cmd, env=env, capture_output=True, text=True)
    check(p.returncode == 0, 'build.sh succeeds')
    if p.returncode:
        print(p.stdout + p.stderr)
    return os.path.join(tmp, 'tw_%s.pack' % name), env['LUA_OUT']


def main():
    gs = os.path.join(ROOT, 'game', 'files', 'lua', 'data_rome2.pack', 'campaigns', 'main_rome', 'scripting.lua')
    fe = os.path.join(ROOT, 'game', 'files', 'lua', 'data.pack', 'lua_scripts', 'frontend_scripted.lua')
    if not (os.path.isfile(gs) and os.path.isfile(fe)):
        print('SKIP the game\'s Lua files are not under game/files/lua')
        return 0
    gs_src, fe_src = open(gs, 'rb').read(), open(fe, 'rb').read()
    with tempfile.TemporaryDirectory(prefix='tw_pack.') as tmp:
        open_pack, open_lua = build(tmp, 'campaign')
        ptype, files = read_pack(open_pack)
        check(ptype == 4 and sorted(files) == sorted([FE_NAME, GS_NAME]), 'pack is type 4 with the two scripts')
        add_game = open(os.path.join(open_lua, 'add_game.lua'), 'rb').read()
        add_fe = open(os.path.join(open_lua, 'add_frontend.lua'), 'rb').read()
        for name, game_src, ours in ((GS_NAME, gs_src, add_game), (FE_NAME, fe_src, add_fe)):
            nl = b'\r\n' if b'\r\n' in game_src else b'\n'
            want = game_src + nl + ours.replace(b'@GAME_IO@', GAME_IO.encode()).replace(b'\r\n', b'\n').replace(b'\n', nl)
            check(files[name] == want, '%s is the game\'s file plus ours' % name)
            check(b'@GAME_IO@' not in files[name] and GAME_IO.encode() in files[name], '%s: game_io folder replaces placeholder' % name)

        src = {n: open(os.path.join(CAMPAIGN, 'lua', n + '.lua'), 'rb').read() for n in ('main', 'world', 'attack_orders', 'join_war', 'frontend')}
        ph = b'BUILD_ID_PLACEHOLDER'
        for n, data in src.items():
            if n in ('attack_orders', 'join_war'):
                continue
            check(ph in data, 'lua/%s.lua holds the build id placeholder' % n)
        check(ph not in add_game and ph not in add_fe, 'no placeholder is left in the built Lua')
        for n in ('main', 'frontend'):
            md5 = hashlib.md5(src[n]).hexdigest().encode()
            built = add_fe if n == 'frontend' else add_game
            check(md5 in built, 'the build id of %s is the md5 of lua/%s.lua' % (n, n))
        for n, data in {'add_game.lua': add_game, 'add_frontend.lua': add_fe}.items():
            check(b'/Users/' not in data and b'/home/' not in data, '%s holds no machine path' % n)

    bad = RESULTS.count(False)
    print('pack tests: %d passed, %d failed' % (len(RESULTS) - bad, bad))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
