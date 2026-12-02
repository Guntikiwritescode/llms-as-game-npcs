#!/usr/bin/env python3
"""Stamps battle.lua and the front end with their build ids and puts battle.lua into the start template.

Usage: python3 make_start.py BLOCK.lua START_TEMPLATE.lua FRONTEND.lua OUT_DIR
Writes OUT_DIR/py_start.lua (the template with the stamped block), OUT_DIR/frontend.lua (stamped) and OUT_DIR/build_id.txt (the front
end's id, the one launch.sh waits for in from_game.log). A build id is the md5 of the unstamped source.
"""

import hashlib
import os
import sys

BLOCK_MARK = b'"BUILD_ID_PLACEHOLDER"'
FRONT_MARK = b'"SA_BUILD_ID_PLACEHOLDER"'
TEMPLATE_MARK = b"--@@BATTLE_BLOCK@@"


def stamp(src, mark):
    if src.count(mark) != 1:
        sys.exit("expected exactly one %s" % mark.decode())
    bid = hashlib.md5(src).hexdigest()
    return bid, src.replace(mark, b'"%s"' % bid.encode())


def main(block, template, frontend, out):
    _, live = stamp(open(block, "rb").read(), BLOCK_MARK)
    front_id, front = stamp(open(frontend, "rb").read(), FRONT_MARK)
    tpl = open(template, "rb").read()
    if tpl.count(TEMPLATE_MARK) != 1:
        sys.exit("the start template must hold exactly one %s" % TEMPLATE_MARK.decode())
    os.makedirs(out, exist_ok=True)
    open(os.path.join(out, "py_start.lua"), "wb").write(tpl.replace(TEMPLATE_MARK, live))
    open(os.path.join(out, "frontend.lua"), "wb").write(front)
    open(os.path.join(out, "build_id.txt"), "w").write(front_id + "\n")


if __name__ == "__main__":
    if len(sys.argv) != 5:
        sys.exit(__doc__)
    main(*sys.argv[1:])
