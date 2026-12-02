"""Reads the game's arm64 Mach-O program: sections, function starts and Lua binding names.

The binary is game/files/rome2_arm64 (unpack rome2_arm64.xz first), or --bin PATH, or $ROME2_BINARY."""
import bisect, os, pickle, re, struct, sys, tempfile

BASE = 0x100000000
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEFAULT_BINARY = os.path.join(ROOT, 'game', 'files', 'rome2_arm64')


def binary_path(argv=None):
    """Binary to read: removes a '--bin PATH' pair from argv (default sys.argv), else $ROME2_BINARY, else the default."""
    argv = sys.argv if argv is None else argv
    if '--bin' in argv:
        i = argv.index('--bin')
        path = argv[i + 1]
        del argv[i:i + 2]
        return path
    return os.environ.get('ROME2_BINARY', DEFAULT_BINARY)


def cache_path(path):
    d = os.environ.get('TW_RE_CACHE_DIR', tempfile.gettempdir())
    return os.path.join(d, 'rome2_names_%d.pkl' % os.path.getsize(path))


class M:
    pass


def _uleb(blob, i):
    v, sh = 0, 0
    while True:
        c = blob[i]; i += 1
        v |= (c & 0x7f) << sh; sh += 7
        if not c & 0x80:
            return v, i


def segments(b):
    """Sections (segment, section, address, size, file offset), the LC_FUNCTION_STARTS (offset, size) and the __TEXT address."""
    secs = []
    ncmds = struct.unpack('<I', b[16:20])[0]
    p, fst, text_va = 32, None, None
    for _ in range(ncmds):
        cmd, cs = struct.unpack('<2I', b[p:p + 8])
        if cmd == 0x19:
            seg = b[p + 8:p + 24].rstrip(b'\0').decode()
            va = struct.unpack('<Q', b[p + 24:p + 32])[0]
            if seg == '__TEXT':
                text_va = va
            nsect = struct.unpack('<I', b[p + 64:p + 68])[0]
            q = p + 72
            for _ in range(nsect):
                sect = b[q:q + 16].rstrip(b'\0').decode()
                sg = b[q + 16:q + 32].rstrip(b'\0').decode()
                addr, sz, off = struct.unpack('<QQI', b[q + 32:q + 52])
                secs.append((sg, sect, addr, sz, off))
                q += 80
        elif cmd == 0x26:
            fst = struct.unpack('<2I', b[p + 8:p + 16])
        p += cs
    return secs, fst, text_va


def function_starts(b, fst, text_va):
    """Sorted function start addresses from the LC_FUNCTION_STARTS data."""
    starts, a, i = [], text_va, 0
    blob = b[fst[0]:fst[0] + fst[1]] if fst else b''
    while i < len(blob):
        v, i = _uleb(blob, i)
        if v == 0:
            break
        a += v; starts.append(a)
    return starts


def load(path=None, cache=None):
    path = path or binary_path()
    b = open(path, 'rb').read()
    m = M(); m.b = b
    m.secs, fst, text_va = segments(b)
    m.fstarts = function_starts(b, fst, text_va)
    cache = cache or cache_path(path)
    if os.path.exists(cache):
        m.names = pickle.load(open(cache, 'rb'))
    else:
        m.names = scan_names(m)
        pickle.dump(m.names, open(cache, 'wb'))
    return m


def scan_names(m):
    """Lua binding map: scan the data segments for {char* name, fn*} pairs where name is a lowercase identifier."""
    fs = set(m.fstarts)
    pat = re.compile(r'^[a-z_][a-z0-9_]{2,80}$')
    names = {}
    for sg, sect, addr, sz, o in m.secs:
        if not sg.startswith('__DATA') or o == 0:
            continue
        n = sz // 8
        vals = struct.unpack(f'<{n}Q', m.b[o:o + n * 8])
        for i in range(n - 1):
            a = ptr(vals[i]); f = ptr(vals[i + 1])
            if a and f and f in fs:
                s = cstr(m, a)
                if s and pat.match(s):
                    names.setdefault(f, s)
    return names


def off(m, va):
    for sg, sect, addr, sz, o in m.secs:
        if addr <= va < addr + sz:
            if sect in ('__bss', '__common'):
                return None
            return o + (va - addr)
    return None


def read(m, va, n):
    o = off(m, va)
    return None if o is None else m.b[o:o + n]


def sect_of(m, va):
    for sg, sect, addr, sz, o in m.secs:
        if addr <= va < addr + sz:
            return sg + ',' + sect
    return None


def cstr(m, va, mx=120):
    s = sect_of(m, va)
    if not s or ('cstring' not in s and 'const' not in s):
        return None
    d = read(m, va, mx)
    if not d:
        return None
    e = d.find(b'\0')
    if e <= 0:
        return None
    t = d[:e]
    if all(32 <= c < 127 for c in t):
        return t.decode()
    return None


def fn_of(m, va):
    i = bisect.bisect_right(m.fstarts, va) - 1
    return m.fstarts[i] if i >= 0 else None


def fn_end(m, fn):
    i = bisect.bisect_right(m.fstarts, fn)
    return m.fstarts[i] if i < len(m.fstarts) else fn + 0x400


def ptr(raw):
    """Decode a chained-fixup rebase pointer: the low 36 bits are the target offset when bit 63 is clear."""
    if BASE <= raw < BASE + 0x10000000:
        return raw
    if raw >> 63:
        return None
    t = raw & 0xFFFFFFFFF
    return BASE + t if t < 0x10000000 else None
