"""Lister and extractor for Total War pack files (PFH4/PFH5, not encrypted).
Pack layout as described by RPFM (MIT, see LICENSE-RPFM).

Usage:
  python3 pack_read.py list PACK [PATTERN]              -> path and size of each file (PATTERN: substring, lower case)
  python3 pack_read.py extract PACK PATTERN OUT_DIR     -> writes every matching file under OUT_DIR
"""
import os, struct, sys


def index(path):
    f = open(path, 'rb')
    head = f.read(28)
    magic = head[:4].decode('latin-1')
    typ, npack, pidx, nfile, fidx, ts = struct.unpack('<6I', head[4:28])
    hdr = 28 + (20 if typ & 0x100 else 0)
    if typ & 0x90:
        raise SystemExit(f'{path}: encrypted (type 0x{typ:x}), not read')
    f.seek(hdr)
    f.read(pidx)
    raw = f.read(fidx)
    out, p, off = [], 0, hdr + pidx + fidx
    for _ in range(nfile):
        size = struct.unpack('<I', raw[p:p + 4])[0]; p += 4
        if typ & 0x40:
            p += 4
        e = raw.index(b'\0', p)
        name = raw[p:e].decode('latin-1'); p = e + 1
        out.append((name, off, size)); off += size
    return magic, typ, out


if __name__ == '__main__':
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    cmd, pack = sys.argv[1], sys.argv[2]
    magic, typ, files = index(pack)
    pat = sys.argv[3].lower() if len(sys.argv) > 3 else ''
    if cmd == 'list':
        print(f'# {pack}: {magic} type 0x{typ:x}, {len(files)} files')
        for n, o, s in files:
            if pat in n.lower():
                print(s, n)
    elif cmd == 'extract':
        outdir = sys.argv[4]
        f = open(pack, 'rb'); k = 0
        for n, o, s in files:
            if pat in n.lower():
                dst = os.path.join(outdir, n.replace('\\', '/'))
                os.makedirs(os.path.dirname(dst), exist_ok=True)
                f.seek(o); open(dst, 'wb').write(f.read(s)); k += 1
