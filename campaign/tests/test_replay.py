#!/usr/bin/env python3
"""Replays records/four_rulers through bridge.py."""
import os
import re
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
BRIDGE = os.path.join(os.path.dirname(HERE), 'bridge.py')
RUN = os.path.join(HERE, 'records', 'four_rulers')


def main():
    tmp = tempfile.mkdtemp(prefix='tw_replay.')
    env = dict(os.environ, RULERS_JSON=os.path.join(RUN, 'rulers.json'), CULTURE_DIR=os.path.join(RUN, 'cultures'), PYTHONDONTWRITEBYTECODE='1',
               TMPDIR=tmp)
    try:
        p = subprocess.run([sys.executable, '-B', BRIDGE, 'replay', RUN], env=env, capture_output=True, text=True)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    last = (p.stdout.strip().splitlines() or [''])[-1]
    m = re.match(r'replay cached: turns=(\d+) same=(\d+) different=(\d+) brief_mismatches=(\d+)', last)
    ok = bool(m) and m.groups() == ('26', '25', '1', '0')
    if ok:
        print('replay test: passed (%s)' % last.split(' out=')[0].replace('replay cached: ', ''))
    else:
        print('FAIL replay of records/four_rulers: ' + (last or p.stderr[-300:]))
        print('replay test: FAILED')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
