#!/usr/bin/env python3
"""Test of terrain.py on a small made-up game data folder.

Usage: python3 test_terrain.py
"""

import atexit
import os
import shutil
import struct
import subprocess
import sys
import tempfile
tempfile.tempdir = tempfile.mkdtemp(prefix="tw_test_")   # every temp folder of this run goes here and is removed at exit
atexit.register(shutil.rmtree, tempfile.tempdir, True)

HERE = os.path.dirname(os.path.abspath(__file__))
TERRAIN = os.path.join(os.path.dirname(HERE), "terrain.py")


def dds_l16(cols, rows, values):
    hdr = [124, 0x1007, rows, cols, 0, 0, 0] + [0] * 11 + [32, 0x20000, 0, 16, 0xFFFF, 0, 0, 0] + [0x1000, 0, 0, 0, 0]
    return b"DDS " + struct.pack("<31I", *hdr) + struct.pack("<%dH" % len(values), *values)


def write_pack(path, entries):
    index = b"".join(struct.pack("<I", len(d)) + n.encode() + b"\0" for n, d in entries)
    head = b"PFH4" + struct.pack("<6I", 3, 0, 0, len(entries), len(index), 0)
    open(path, "wb").write(head + index + b"".join(d for _, d in entries))


def main():
    tmp = tempfile.mkdtemp()
    data, out = os.path.join(tmp, "data"), os.path.join(tmp, "io")
    os.makedirs(data)
    vals = [0, 1, 2, 3, 4, 5, 6, 0xABCD]
    write_pack(
        os.path.join(data, "terrain.pack"),
        [
            ("terrain\\battles\\pydna\\lf_height_map.dds", dds_l16(4, 2, vals)),
            ("terrain\\battles\\pydna\\loading_screen_radar.jpg", b"JPEGDATA"),
        ],
    )
    r = subprocess.run([sys.executable, TERRAIN, "--data", data, "--out", out], capture_output=True, text=True)
    assert r.returncode == 0, r.stdout + r.stderr
    raw = open(os.path.join(out, "battle_ground_raw.txt")).read().splitlines()
    assert raw[0].startswith("GROUND v1 n=4 m=2 fmt=L16 map=terrain/battles/pydna/ "), raw[0]
    assert raw[1:] == ["0000000100020003", "00040005" + "0006abcd"], raw
    assert open(os.path.join(out, "battle_radar.jpg"), "rb").read() == b"JPEGDATA"
    r = subprocess.run([sys.executable, TERRAIN, "--data", tmp, "--out", out], capture_output=True, text=True)
    assert r.returncode == 1 and "not found" in r.stdout, r.stdout
    print("terrain: all cases pass")


if __name__ == "__main__":
    main()
