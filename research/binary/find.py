"""Search the game program (thin arm64 Mach-O) for names, calls, references, pointer tables and instructions.

    python3 find.py names
    python3 find.py callers ADDR [--w1 N]
    python3 find.py calls-from ADDR             python3 find.py calls-from --vt VTABLE N
    python3 find.py calls-to ADDR
    python3 find.py owner ADDR --depth N        python3 find.py owner --class TYPENAME
    python3 find.py xref STRING
    python3 find.py refs ADDR [--slop N]
    python3 find.py imm OFFSET [--via [OBJ]]
    python3 find.py ptrtab NAME
    python3 find.py vtab ADDR N
    python3 find.py disasm ADDR [--max N]
    python3 find.py db-rows TABLE_FILE FIELDS

Every command except db-rows also takes --bin PATH (default: game/files/rome2_arm64).
"""

import argparse
import re
import struct

import macho
from macho import ptr


def hexint(s):
    return int(s, 16)


def text(m):
    for sg, sect, addr, sz, o in m.secs:
        if sg == '__TEXT' and sect == '__text':
            return addr, m.b[o:o + sz]


def words(code):
    n = len(code) // 4
    return struct.unpack(f'<{n}I', code[:n * 4])


def branches(addr, ws):
    """Yield (pc, target, is_bl) for every B and BL."""
    for i, w in enumerate(ws):
        if (w & 0x7C000000) == 0x14000000:
            imm = w & 0x3FFFFFF
            if imm & 0x2000000:
                imm -= 0x4000000
            pc = addr + 4 * i
            yield pc, pc + 4 * imm, bool(w >> 31)


def loads(addr, ws, win, once=True):
    """Yield (adrp pc, index of the add, address formed) for ADRP + ADD imm on the same register within win instructions."""
    for i, w in enumerate(ws):
        if (w & 0x9F000000) != 0x90000000:
            continue
        pc = addr + 4 * i
        imm = (((w >> 5) & 0x7FFFF) << 2) | ((w >> 29) & 3)
        if imm & (1 << 20):
            imm -= 1 << 21
        page = (pc & ~0xFFF) + (imm << 12)
        for j in range(i + 1, min(i + 1 + win, len(ws))):
            a = ws[j]
            if (a & 0xFF800000) == 0x91000000 and ((a >> 5) & 31) == (w & 31):
                yield pc, j, page + (((a >> 10) & 0xFFF) << (12 if (a >> 22) & 1 else 0))
                if once:
                    break


def str_va(m, s):
    key = s.encode() + b'\0'
    fo = m.b.find(key)
    while fo > 0 and m.b[fo - 1] != 0:
        fo = m.b.find(key, fo + 1)
    for sg, sect, addr, sz, o in m.secs:
        if o and fo >= 0 and o <= fo < o + sz:
            return addr + fo - o


def data(m):
    """Yield (segment, section, address, 8-byte values) for every file-backed __DATA section."""
    for sg, sect, addr, sz, o in m.secs:
        if sg.startswith('__DATA') and o:
            n = sz // 8
            yield sg, sect, addr, struct.unpack(f'<{n}Q', m.b[o:o + n * 8])


def read8(m, va):
    for sg, sect, addr, sz, o in m.secs:
        if addr <= va < addr + sz and o:
            return struct.unpack('<Q', m.b[o + va - addr:o + va - addr + 8])[0]
    return 0


def slots(m, taddr, tend):
    """Map each function address to the data slots that point at it."""
    out = {}
    for sg, sect, addr, vals in data(m):
        for i, v in enumerate(vals):
            t = ptr(v)
            if t and taddr <= t < tend:
                out.setdefault(t, []).append(addr + 8 * i)
    return out


def classes(m, slot_map, taddr, tend, fn):
    """(class name, slot index) for each virtual table that holds fn; the typeinfo name sits before the table."""
    out = []
    for s in slot_map.get(fn, []):
        k = s
        while True:
            v = ptr(read8(m, k - 8))
            if v and taddr <= v < tend:
                k -= 8
                continue
            break
        ti = ptr(read8(m, k - 8))
        nv = ptr(read8(m, ti + 8)) if ti else None
        out.append((macho.cstr(m, nv) if nv else None, (s - k) // 8))
    return out


def names(args):
    m = macho.load(args.bin)
    for f, n in sorted(m.names.items()):
        print('%x %s' % (f, n))


def callers(args):
    m = macho.load(args.bin)
    addr, code = text(m)
    ws = words(code)
    want = set(args.addr)
    for pc, t, bl in branches(addr, ws):
        if t not in want:
            continue
        if args.w1 is not None:
            i = (pc - addr) // 4
            movz = 0x52800000 | (args.w1 << 5) | 1
            if movz not in ws[max(0, i - 5):i]:
                continue
        f = macho.fn_of(m, pc)
        print('%x %s -> %x  in fn %x %s' % (pc, 'bl' if bl else 'b', t, f, m.names.get(f, '')))


def dec(w):
    sf = 'x' if w >> 31 else 'w'
    if (w & 0x7F800000) == 0x52800000:
        return f'mov {sf}{w & 31}, #{((w >> 5) & 0xFFFF) << (16 * ((w >> 21) & 3))}'
    if (w & 0x7F800000) == 0x12800000:
        return f'mov {sf}{w & 31}, #~{(w >> 5) & 0xFFFF}'
    if (w & 0x7FE0FFE0) == 0x2A0003E0:
        return f'mov {sf}{w & 31}, {sf}{(w >> 16) & 31}'
    if (w & 0x7F800000) == 0x32000000 and ((w >> 5) & 31) == 31:
        return f'orr-imm {sf}{w & 31}, zr, (raw {w:08x})'
    if (w & 0xFC000000) == 0x94000000:
        return 'bl ...'
    return f'.. {w:08x}'


def calls_to(args):
    m = macho.load(args.bin)
    addr, code = text(m)
    ws = words(code)
    want = set(args.addr)
    for pc, t, bl in branches(addr, ws):
        if bl and t in want:
            print(f'== call {hex(t)} at {hex(pc)}')
            k = (pc - addr) // 4
            for j in range(max(0, k - 12), k):
                print(f'   {hex(addr + 4 * j)}  {dec(ws[j])}')


def calls_from(args):
    m = macho.load(args.bin)
    taddr, code = text(m)
    tend = taddr + len(code)
    slot_map = slots(m, taddr, tend)

    def show(fn, label):
        end = macho.fn_end(m, fn)
        o = fn - taddr
        targets = [t for pc, t, bl in branches(fn, words(code[o:o + end - fn])) if not fn <= t < end]
        print(f'== {label} fn {hex(fn)}: {len(targets)} calls')
        seen = set()
        for t in targets:
            if t in seen:
                continue
            seen.add(t)
            own = [f'{n}#{k}' for n, k in classes(m, slot_map, taddr, tend, t)]
            if own:
                print(f'   -> {hex(t)} {"; ".join(own)[:160]}')

    if args.vt:
        vp, n = int(args.vt[0], 16), int(args.vt[1])
        for k in range(n):
            f = ptr(read8(m, vp + 8 * k))
            if f and taddr <= f < tend:
                show(f, f'slot {k}')
    for a in args.addr:
        show(a, 'fn')


def owner(args):
    m = macho.load(args.bin)
    taddr, code = text(m)
    tend = taddr + len(code)
    ws = words(code)
    slot_map = slots(m, taddr, tend)
    calls = {}
    for pc, t, bl in branches(taddr, ws):
        calls.setdefault(t, []).append(pc)

    def report(a, d, ind):
        f = macho.fn_of(m, a)
        cl = classes(m, slot_map, taddr, tend, f)
        print(f'{ind}{hex(a)} in fn {hex(f)}: ' + ('; '.join(f'{n} slot {k}' for n, k in cl) if cl else 'not virtual'))
        if not cl and d > 0:
            cs = calls.get(f, [])
            print(f'{ind}  {len(cs)} caller(s)')
            for c in cs[:8]:
                report(c, d - 1, ind + '    ')

    for a in args.addr:
        report(a, args.depth, '')
    for cname in args.cls:
        # name -> typeinfo -> vtable(s) -> code that forms the vtable pointer
        nva = str_va(m, cname)
        tis = []
        vptrs = []
        for sg, sect, addr, vals in data(m):
            for i, v in enumerate(vals):
                if nva and ptr(v) == nva:
                    tis.append(addr + 8 * i - 8)
        for sg, sect, addr, vals in data(m):
            for i, v in enumerate(vals):
                if ptr(v) in tis:
                    vptrs.append(addr + 8 * i + 8)
        print(f'## {cname}: name {hex(nva) if nva else None} typeinfo {[hex(t) for t in tis]} vptrs {[hex(v) for v in vptrs]}')
        want = set(vptrs)
        for pc, j, t in loads(taddr, ws, 4):
            # the vptr is often formed as the vtable address + 0x10
            hit = t in want or ((t + 16) in want and j + 1 < len(ws) and (ws[j + 1] & 0xFFC00000) == 0x91000000
                                and ((ws[j + 1] >> 10) & 0xFFF) == 0x10)
            if hit:
                print(f'  vptr formed at {hex(pc)}')
                report(pc, args.depth, '    ')


def xref(args):
    m = macho.load(args.bin)
    taddr, code = text(m)
    cpu = struct.unpack('<I', m.b[4:8])[0]
    vas = {s: (int(s, 16) if s.startswith('0x') else str_va(m, s)) for s in args.target}
    found = {t: [] for t in vas.values() if t}
    if cpu == 0x0100000C:
        for pc, j, t in loads(taddr, words(code), 4):
            if t in found:
                found[t].append(pc)
    else:
        # x86_64: RIP-relative LEA
        i = code.find(b'\x8d')
        while i != -1:
            if i >= 1 and code[i - 1] in (0x48, 0x4c) and (code[i + 1] & 0xc7) == 0x05:
                at = taddr + i - 1
                t = at + 7 + struct.unpack('<i', code[i + 2:i + 6])[0]
                if t in found:
                    found[t].append(at)
            i = code.find(b'\x8d', i + 1)
    for s, v in vas.items():
        print(f'## {s!r}: va {hex(v) if v else None}: ' + ' '.join(hex(h) for h in found.get(v, [])))


def refs(args):
    m = macho.load(args.bin)
    taddr, code = text(m)
    for pc, j, va in loads(taddr, words(code), 8, once=False):
        a = taddr + 4 * j
        f = macho.fn_of(m, a)
        for t in args.addr:
            if abs(va - t) <= args.slop:
                print('%x %x forms %x (want %x) in fn %x %s' % (pc, a, va, t, f, m.names.get(f, '')))


def imm(args):
    m = macho.load(args.bin)
    addr, code = text(m)
    ws = words(code)
    kinds = {0x39400000: ('ldrb', 1), 0x39000000: ('strb', 1), 0xB9400000: ('ldr w', 4), 0xB9000000: ('str w', 4),
             0xF9400000: ('ldr x', 8), 0xF9000000: ('str x', 8), 0x79400000: ('ldrh', 2), 0x79000000: ('strh', 2)}
    for i, w in enumerate(ws):
        k = w & 0xFFC00000
        if k not in kinds or ((w >> 10) & 0xFFF) * kinds[k][1] != args.off:
            continue
        if args.via is not None and not via(ws, i, args.via):
            continue
        a = addr + 4 * i
        f = macho.fn_of(m, a)
        print('%x %s rt=%d rn=%d fn=%x %s' % (a, kinds[k][0], w & 31, (w >> 5) & 31, f, m.names.get(f, '')))


def via(ws, i, obj):
    """True for an LDRB whose base register was loaded by LDR xN, [xM, #obj] within the previous 6 instructions."""
    if (ws[i] & 0xFFC00000) != 0x39400000:
        return False
    rn = (ws[i] >> 5) & 31
    for p in ws[max(0, i - 6):i]:
        if (p & 0xFFC00000) == 0xF9400000 and (p & 31) == rn and ((p >> 10) & 0xFFF) * 8 == obj:
            return True
    return False


def ptrtab(args):
    m = macho.load(args.bin)
    want = {}
    for s in args.name:
        va = str_va(m, s)
        if va:
            want[va] = s
    for sg, sect, addr, vals in data(m):
        n = len(vals)
        for i, v in enumerate(vals):
            t = ptr(v)
            if t in want and i + 1 < n:
                f = ptr(vals[i + 1])
                print(f'{want[t]:32s} slot {sg},{sect} {hex(addr + 8 * i)}  next -> {hex(f) if f else hex(vals[i + 1])}')


def vtab(args):
    m = macho.load(args.bin)
    for sg, sect, addr, sz, o in m.secs:
        if addr <= args.addr < addr + sz and o:
            for i in range(args.n):
                v = read8(m, args.addr + 8 * i)
                t = v if macho.BASE <= v < macho.BASE + 0x10000000 else (macho.BASE + (v & ((1 << 36) - 1)) if not v >> 63 else None)
                print(f'{hex(args.addr + 8 * i)} [{sg},{sect}] raw {v:016x} -> {hex(t) if t else "bind"}')
            return
    print('address not in a file-backed section')


def disasm(args):
    from capstone import Cs, CS_ARCH_ARM64, CS_MODE_ARM
    m = macho.load(args.bin)
    md = Cs(CS_ARCH_ARM64, CS_MODE_ARM)

    def name(t):
        if t in m.names:
            return 'LUA:' + m.names[t]
        f = macho.fn_of(m, t)
        return ('fn_%x' % f) + ('' if f == t else '+%x' % (t - f))

    for fn in args.addr:
        end = min(macho.fn_end(m, fn), fn + args.max * 4)
        print('=== %x %s (%d instr)' % (fn, m.names.get(fn, ''), (macho.fn_end(m, fn) - fn) // 4))
        regs = {}
        for ins in md.disasm(macho.read(m, fn, end - fn), fn):
            note = ''
            ops = ins.op_str
            if ins.mnemonic == 'adrp':
                r, v = ops.split(', ')
                regs[r] = int(v.replace('#', ''), 16)
            elif ins.mnemonic == 'add' and re.match(r'x\d+, x\d+, #0x[0-9a-f]+$', ops):
                d, s, v = [x.strip() for x in ops.split(',')]
                if s in regs:
                    va = regs[s] + int(v.replace('#', ''), 16)
                    regs[d] = va
                    c = macho.cstr(m, va)
                    note = '"%s"' % c if c else '@%x' % va
            elif ins.mnemonic in ('bl', 'b') and ops.startswith('#'):
                t = int(ops[1:], 16)
                if not (fn <= t < end) or ins.mnemonic == 'bl':
                    note = name(t)
            print('  %x: %-6s %-40s %s' % (ins.address, ins.mnemonic, ops, note))


def db_header(b):
    """Skip the optional GUID and version blocks; return (offset of the first row, version, row count)."""
    p = 0
    if b[p:p + 4] == b'\xfd\xfe\xfc\xff':
        p += 6 + 2 * struct.unpack('<H', b[p + 4:p + 6])[0]
    ver = 0
    if b[p:p + 4] == b'\xfc\xfd\xfe\xff':
        ver = struct.unpack('<I', b[p + 4:p + 8])[0]
        p += 8
    p += 1
    return p + 4, ver, struct.unpack('<I', b[p:p + 4])[0]


def db_rows(args):
    types = 's' * int(args.fields) if args.fields.isdigit() else args.fields
    b = open(args.file, 'rb').read()
    p, ver, nrows = db_header(b)
    out = []
    for r in range(nrows):
        row = []
        for f, t in enumerate(types):
            if t == 's':
                n = struct.unpack('<H', b[p:p + 2])[0]
                if p + 2 + n > len(b):
                    raise SystemExit(f'row {r} field {f}: string runs past the end; FIELDS is wrong')
                row.append(b[p + 2:p + 2 + n].decode('latin-1'))
                p += 2 + n
            elif t == 'f':
                row.append('%.7g' % struct.unpack('<f', b[p:p + 4])[0])
                p += 4
            elif t == 'i':
                row.append(str(struct.unpack('<i', b[p:p + 4])[0]))
                p += 4
            elif t == 'b':
                row.append(str(b[p]))
                p += 1
        out.append(row)
    if p != len(b):
        raise SystemExit(f'{len(b) - p} bytes left after {nrows} rows; FIELDS is wrong')
    print(f'# version {ver}, rows {nrows}')
    for row in out:
        print(' | '.join(row))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest='cmd', required=True)

    def add(name, func, help, binary=True):
        s = sub.add_parser(name, help=help)
        if binary:
            s.add_argument('--bin', default=macho.binary_path([]), help='program to read')
        s.set_defaults(func=func)
        return s

    add('names', names, 'Lua binding name of each function that has one')

    s = add('callers', callers, 'BL and B callers of addresses')
    s.add_argument('addr', nargs='+', type=hexint)
    s.add_argument('--w1', type=hexint, help='only calls with w1 set to this constant (MOVZ) in the 5 instructions before')

    s = add('calls-from', calls_from, 'call targets inside functions, with the classes whose virtual tables hold them')
    s.add_argument('addr', nargs='*', type=hexint)
    s.add_argument('--vt', nargs=2, metavar=('VPTR', 'N'), help='the first N functions of a virtual table')

    s = add('calls-to', calls_to, 'BL calls to addresses with the 12 instructions before each')
    s.add_argument('addr', nargs='+', type=hexint)

    s = add('owner', owner, 'class whose virtual table holds a function, or its callers up to --depth levels')
    s.add_argument('addr', nargs='*', type=hexint)
    s.add_argument('--depth', type=int, default=2)
    s.add_argument('--class', dest='cls', nargs='+', default=[], metavar='NAME',
                   help='typeinfo names: find the code that forms their vtable pointers')

    s = add('xref', xref, 'code that loads the address of C strings')
    s.add_argument('target', nargs='+', help="string, or an address starting with 0x")

    s = add('refs', refs, 'ADRP + ADD pairs that form addresses')
    s.add_argument('addr', nargs='+', type=hexint)
    s.add_argument('--slop', type=hexint, default=0, help='accept addresses this far from the wanted ones')

    s = add('imm', imm, 'load/store instructions with an unsigned immediate byte offset')
    s.add_argument('off', type=hexint)
    s.add_argument('--via', nargs='?', const=0x2b18, type=hexint, metavar='OBJ',
                   help='only LDRB whose base was loaded from [xM, #OBJ] just before (default 2b18)')

    s = add('ptrtab', ptrtab, 'data slots pointing at C strings and the slot after each')
    s.add_argument('name', nargs='+')

    s = add('vtab', vtab, 'N pointer slots from an address')
    s.add_argument('addr', type=hexint)
    s.add_argument('n', type=int)

    s = add('disasm', disasm, 'disassemble whole functions with notes on calls and strings')
    s.add_argument('addr', nargs='+', type=hexint)
    s.add_argument('--max', type=int, default=400, help='most instructions per function')

    s = add('db-rows', db_rows, 'rows of a db table file', binary=False)
    s.add_argument('file')
    s.add_argument('fields', help='field count (all strings) or types: s string, f float32, i int32, b byte')

    args = p.parse_args()
    args.func(args)


if __name__ == '__main__':
    main()
