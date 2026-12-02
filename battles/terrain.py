#!/usr/bin/env python3
"""Write the battle map's height map (battle_ground_raw.txt) and radar picture from the game's terrain pack.

Usage: python3 terrain.py [--data GAME_DATA_DIR] [--out GAME_IO_DIR] [--xml BATTLE_XML | --pack PACK | --map terrain/battles/<name>/]
"""

import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def pack_index(path):
    with open(path, "rb") as f:
        h = f.read(28)
        if len(h) < 28 or h[:3] != b"PFH":
            return None
        t, rc, rs, n, isz, ts = struct.unpack("<6I", h[4:28])
        f.read(rs)
        idx = f.read(isz)
    out, i, off = [], 0, 28 + rs + isz
    hasts = bool(t & 0x40)
    for _ in range(n):
        size = struct.unpack("<I", idx[i : i + 4])[0]
        i += 4
        if hasts:
            i += 4
        j = idx.index(b"\0", i)
        name = idx[i:j].decode("latin1")
        i = j + 1
        out.append((name, off, size))
        off += size
    return out


def read_entry(path, off, size):
    with open(path, "rb") as f:
        f.seek(off)
        return f.read(size)


def find_files(data_dir, wanted):
    """Map lower-case entry names to (pack, offset, size); a later pack replaces an earlier one."""
    found = {}
    for fn in sorted(os.listdir(data_dir)):
        if not fn.endswith(".pack"):
            continue
        p = os.path.join(data_dir, fn)
        idx = pack_index(p)
        if not idx:
            continue
        for name, off, size in idx:
            ln = name.lower()
            if ln in wanted:
                found[ln] = (p, off, size)
    return found


def map_from_xml(text):
    m = re.search(r"<battle_map_definition>\s*<name>([^<]+)</name>", text)
    pa = re.search(r'<playable_area\s+dimension\s*=\s*"(\d+)"', text)
    return (m.group(1).strip() if m else None), (int(pa.group(1)) if pa else None)


def map_from_pack(path):
    for name, off, size in pack_index(path) or []:
        if name.lower().endswith(".xml"):
            t = read_entry(path, off, size).decode("latin1", "replace")
            mp, pa = map_from_xml(t)
            if mp:
                return mp, pa
    return None, None


def dds_grid(d):
    """-> (cols, rows, fmt, values list row-major). L16 / L8 luminance, R32F (fourcc 114), R16F (fourcc 111)."""
    if d[:4] != b"DDS ":
        raise ValueError("not a DDS file")
    hdr = struct.unpack("<31I", d[4:128])
    rows, cols = hdr[2], hdr[3]
    pf_flags, fourcc, bits = hdr[19], d[84:88], hdr[21]
    raw = d[128:]
    n = rows * cols
    if pf_flags & 0x20000 and bits == 16:
        return cols, rows, "L16", list(struct.unpack("<%dH" % n, raw[: 2 * n]))
    if pf_flags & 0x20000 and bits == 8:
        return cols, rows, "L8", list(raw[:n])
    if pf_flags & 0x4:
        code = struct.unpack("<I", fourcc)[0]
        if code == 114:
            return cols, rows, "F", list(struct.unpack("<%df" % n, raw[: 4 * n]))
        if code == 111:
            return cols, rows, "F", list(struct.unpack("<%de" % n, raw[: 2 * n]))
    raise ValueError("height map pixel format not handled (flags %#x, fourcc %r, bits %d)" % (pf_flags, fourcc, bits))


def write_raw(out_path, cols, rows, fmt, vals, mp, src, playable):
    with open(out_path, "w") as f:
        f.write("GROUND v1 n=%d m=%d fmt=%s map=%s src=%s playable=%s\n" % (cols, rows, fmt, mp, src, playable or "-"))
        for r in range(rows):
            row = vals[r * cols : (r + 1) * cols]
            if fmt == "L16":
                f.write("".join("%04x" % v for v in row) + "\n")
            elif fmt == "L8":
                f.write("".join("%02x" % v for v in row) + "\n")
            else:
                f.write(" ".join("%.3f" % v for v in row) + "\n")


def main(argv):
    def arg(k):
        return argv[argv.index(k) + 1] if k in argv else None

    rome2 = os.environ.get("ROME2_DIR") or os.path.expanduser(
        "~/Library/Application Support/Steam/steamapps/common/Total War Rome II"
    )
    data = arg("--data") or os.environ.get("DATA_DIR") or os.path.join(rome2, "TotalWarRome2Data", "data")
    out = arg("--out") or os.environ.get("TW_GAME_IO") or os.path.join(ROOT, "game_io")
    mp, playable = arg("--map"), None
    if not (mp or arg("--xml") or arg("--pack")):
        argv = argv + ["--xml", os.path.join(ROOT, "game", "files", "battles", "py_battle.xml")]
    if arg("--xml"):
        mp, playable = map_from_xml(open(arg("--xml"), encoding="latin1").read())
    elif arg("--pack"):
        mp, playable = map_from_pack(arg("--pack"))
    if not mp:
        print("terrain: no map name found")
        return 1
    folder = mp.replace("/", "\\").lower()
    if not folder.endswith("\\"):
        folder += "\\"
    hm, radar = folder + "lf_height_map.dds", folder + "loading_screen_radar.jpg"
    found = find_files(data, {hm, radar})
    if hm not in found:
        print("terrain: %s not found in the packs of %s" % (hm, data))
        return 1
    p, off, size = found[hm]
    cols, rows, fmt, vals = dds_grid(read_entry(p, off, size))
    os.makedirs(out, exist_ok=True)
    write_raw(
        os.path.join(out, "battle_ground_raw.txt"),
        cols,
        rows,
        fmt,
        vals,
        mp,
        "%s:%s" % (os.path.basename(p), hm),
        playable,
    )
    if radar in found:
        rp, ro, rs = found[radar]
        open(os.path.join(out, "battle_radar.jpg"), "wb").write(read_entry(rp, ro, rs))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
