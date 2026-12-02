"""ESF decoder (Rome II start position and map files).

Derived from RPFM (https://github.com/Frodo45127/rpfm, MIT, see LICENSE-RPFM): rpfm_lib/src/files/esf/{caab,utils,mod}.rs.
Nodes are Rec(name, version, groups) or plain Python values; coordinates are tuples.
"""
import struct, lzma, sys

class Rec:
    __slots__ = ("name", "version", "groups", "off")
    def __init__(self, name, version, groups, off):
        self.name, self.version, self.groups, self.off = name, version, groups, off
    @property
    def children(self):
        return [c for g in self.groups for c in g]
    def recs(self, name=None):
        return [c for g in self.groups for c in g if isinstance(c, Rec) and (name is None or c.name == name)]
    def vals(self):
        return [c for g in self.groups for c in g if not isinstance(c, Rec)]
    def __repr__(self):
        return "Rec(%s v%d groups=%d)" % (self.name, self.version, len(self.groups))

class Coord2(tuple): pass
class Coord3(tuple): pass
class Angle(int): pass

class Reader:
    def __init__(self, data):
        self.d = data; self.p = 0; self.count = 0
    def u8(self): v = self.d[self.p]; self.p += 1; return v
    def u16(self): v = struct.unpack_from("<H", self.d, self.p)[0]; self.p += 2; return v
    def u32(self): v = struct.unpack_from("<I", self.d, self.p)[0]; self.p += 4; return v
    def cauleb(self):
        v = 0; b = self.u8()
        while b & 0x80:
            v = (v << 7) | (b & 0x7f); b = self.u8()
        return (v << 7) | (b & 0x7f)
    def u24be(self):
        b = self.d[self.p:self.p+3]; self.p += 3; return (b[0] << 16) | (b[1] << 8) | b[2]
    def i24be(self):
        v = self.u24be(); return v - (1 << 24) if v & 0x800000 else v
    def sstr8(self):
        n = self.u16(); s = self.d[self.p:self.p+n].decode("utf-8", "replace"); self.p += n; return s
    def sstr16(self):
        n = self.u16(); s = self.d[self.p:self.p+2*n].decode("utf-16-le", "replace"); self.p += 2*n; return s

_ARR = {0x41: ("B", 1), 0x42: ("b", 1), 0x43: ("<h", 2), 0x44: ("<i", 4), 0x45: ("<q", 8), 0x47: ("<H", 2),
        0x48: ("<I", 4), 0x49: ("<Q", 8), 0x4a: ("<f", 4), 0x4b: ("<d", 8), 0x50: ("<h", 2)}

def read_node(r, root, names, s8, s16):
    start = r.p
    b = r.u8(); r.count += 1
    if b & 0x80:
        if (b & 0x20) or root:
            ni = r.u16(); ver = r.u8()
        else:
            ver = (b & 0x1e) >> 1; ni = ((b & 1) << 8) + r.u8()
        name = names[ni]
        bsize = r.cauleb()
        ng = r.cauleb() if b & 0x40 else 1
        fin = r.p + bsize
        groups = []
        for _ in range(ng):
            if b & 0x40:
                es = r.cauleb(); gend = r.p + es
            else:
                gend = fin
            lst = []
            while r.p < gend:
                lst.append(read_node(r, False, names, s8, s16))
            if r.p != gend: raise ValueError("group size mismatch at %d" % r.p)
            groups.append(lst)
        if r.p != fin: raise ValueError("block size mismatch at %d" % r.p)
        return Rec(name, ver, groups, start)
    t = b
    if t == 0x01: return bool(r.u8())
    if t == 0x02: v = struct.unpack_from("<b", r.d, r.p)[0]; r.p += 1; return v
    if t == 0x03: v = struct.unpack_from("<h", r.d, r.p)[0]; r.p += 2; return v
    if t == 0x04: v = struct.unpack_from("<i", r.d, r.p)[0]; r.p += 4; return v
    if t == 0x05: v = struct.unpack_from("<q", r.d, r.p)[0]; r.p += 8; return v
    if t == 0x06: return r.u8()
    if t == 0x07: return r.u16()
    if t == 0x08: return r.u32()
    if t == 0x09: v = struct.unpack_from("<Q", r.d, r.p)[0]; r.p += 8; return v
    if t == 0x0a: v = struct.unpack_from("<f", r.d, r.p)[0]; r.p += 4; return v
    if t == 0x0b: v = struct.unpack_from("<d", r.d, r.p)[0]; r.p += 8; return v
    if t == 0x0c: v = struct.unpack_from("<ff", r.d, r.p); r.p += 8; return Coord2(v)
    if t == 0x0d: v = struct.unpack_from("<fff", r.d, r.p); r.p += 12; return Coord3(v)
    if t == 0x0e: return s16[r.u32()]
    if t == 0x0f: return s8[r.u32()]
    if t == 0x10: v = struct.unpack_from("<h", r.d, r.p)[0]; r.p += 2; return Angle(v)
    if t == 0x12: return True
    if t == 0x13: return False
    if t == 0x14: return 0
    if t == 0x15: return 1
    if t == 0x16: return r.u8()
    if t == 0x17: return r.u16()
    if t == 0x18: return r.u24be()
    if t == 0x19: return 0
    if t == 0x1a: v = struct.unpack_from("<b", r.d, r.p)[0]; r.p += 1; return v
    if t == 0x1b: v = struct.unpack_from("<h", r.d, r.p)[0]; r.p += 2; return v
    if t == 0x1c: return r.i24be()
    if t == 0x1d: return 0.0
    if t == 0x21 or t == 0x25: return ("unk%x" % t, r.u32())
    if t == 0x23: return ("unk23", r.u8())
    if t == 0x24: return ("unk24", r.u16())
    if t == 0x26:
        fb = r.u8()
        n = fb if (fb % 8 == 0 and fb != 0) else 7
        raw = bytes([fb]) + r.d[r.p:r.p+n]; r.p += n
        if r.p < len(r.d) and r.d[r.p] == 0x9C: r.p += 1
        return ("unk26", raw)
    if t in _ARR or t == 0x46 or t in (0x4c, 0x4d, 0x4e, 0x4f) or 0x56 <= t <= 0x5c:
        size = r.cauleb(); end = r.p + size; seg = r.d[r.p:end]
        if t == 0x41: out = [bool(x) for x in seg]
        elif t == 0x42: out = list(struct.unpack("<%db" % size, seg))
        elif t == 0x46: out = bytes(seg)
        elif t in _ARR:
            f, w = _ARR[t]; out = list(struct.unpack("<%d%s" % (size // w, f[-1]), seg))
        elif t == 0x4c: out = [Coord2(x) for x in struct.iter_unpack("<ff", seg)]
        elif t == 0x4d: out = [Coord3(x) for x in struct.iter_unpack("<fff", seg)]
        elif t == 0x4e: out = [s16[x[0]] for x in struct.iter_unpack("<I", seg)]
        elif t == 0x4f: out = [s8[x[0]] for x in struct.iter_unpack("<I", seg)]
        elif t == 0x56: out = list(seg)
        elif t == 0x57: out = [x[0] for x in struct.iter_unpack("<H", seg)]
        elif t == 0x58: out = [(seg[i] << 16) | (seg[i+1] << 8) | seg[i+2] for i in range(0, size, 3)]
        elif t == 0x5a: out = list(struct.unpack("<%db" % size, seg))
        elif t == 0x5b: out = [x[0] for x in struct.iter_unpack("<h", seg)]
        elif t == 0x5c:
            out = []
            for i in range(0, size, 3):
                v = (seg[i] << 16) | (seg[i+1] << 8) | seg[i+2]
                out.append(v - (1 << 24) if v & 0x800000 else v)
        r.p = end
        return out
    raise ValueError("unknown node type 0x%02x at %d" % (t, r.p - 1))

def decode(data):
    """Returns (root Rec, header dict, node_count)."""
    if data[:4] != b"\xca\xab\x00\x00":
        raise ValueError("not ABCA/CAAB: %r" % data[:4])
    r = Reader(data); r.p = 4
    r.u32(); r.u32(); noff = r.u32(); nodes_start = r.p
    r.p = noff
    names = [r.sstr8() for _ in range(r.u16())]
    s16 = {}
    for _ in range(r.u32()):
        s = r.sstr16(); s16[r.u32()] = s
    s8 = {}
    for _ in range(r.u32()):
        s = r.sstr8(); s8[r.u32()] = s
    r.p = nodes_start; r.count = 0
    root = read_node(r, True, names, s8, s16)
    if r.p != noff: raise ValueError("nodes end %d != names offset %d" % (r.p, noff))
    hdr = dict(nodes_parsed=r.count)
    kids = root.groups[0] if root.groups else []
    if kids and isinstance(kids[-1], Rec) and kids[-1].name == "COMPRESSED_DATA":
        c = kids[-1].groups[0]
        blob = c[0]; info = c[1]
        ln = info.groups[0][0]; magic = info.groups[0][1]
        alone = bytes(magic) + struct.pack("<Q", ln)
        dec = lzma.LZMADecompressor(lzma.FORMAT_ALONE).decompress(alone + bytes(blob))
        if len(dec) != ln: raise ValueError("decompressed %d != %d" % (len(dec), ln))
        inner_root, ihdr, icount = decode(dec)
        ihdr["outer"] = hdr; ihdr["decompressed_bytes"] = len(dec)
        return inner_root, ihdr, icount
    return root, hdr, r.count

def load(path):
    with open(path, "rb") as f: return decode(f.read())

if __name__ == "__main__":
    print(load(sys.argv[1])[0])
