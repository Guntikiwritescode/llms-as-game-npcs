"""Reads and writes Rome II db tables (binary, from a pack) using RPFM's schema_rom2.ron (github.com/Frodo45127/rpfm-schemas, MIT).
Usage: python3 db_tables.py SCHEMA_RON TABLE_NAME TABLE_FILE    -> prints the rows, tab separated
TABLE_NAME is the folder name, e.g. cai_personalities_tables.
Format (as RPFM reads it): optional GUID marker FD FE FC FF + u16 len + UTF-16 guid; optional version marker
FC FD FE FF + i32 version; then a bool byte and a u32 row count; then rows. Version 0 if no version marker.
"""
import re, struct, sys


def schema_versions(ron, table):
    i = ron.find('"%s"' % table)
    if i < 0:
        raise SystemExit('table not in schema: ' + table)
    j = ron.find('\n        ],', i)
    block = ron[i:j]
    out = {}
    for m in re.finditer(r'version: (\d+),\s*fields: \[(.*?)\n                \],', block, re.S):
        v = int(m.group(1))
        fields = re.findall(r'name: "([^"]+)",\s*field_type: (\w+(?:\(\d+\))?)', m.group(2))
        out[v] = fields
    return out


def read(path, versions):
    b = open(path, 'rb').read()
    p = 0
    if b[p:p + 4] == b'\xfd\xfe\xfc\xff':
        p += 4
        n = struct.unpack_from('<H', b, p)[0]; p += 2 + 2 * n
    version = 0
    if b[p:p + 4] == b'\xfc\xfd\xfe\xff':
        p += 4
        version = struct.unpack_from('<i', b, p)[0]; p += 4
    p += 1
    rows_n = struct.unpack_from('<I', b, p)[0]; p += 4
    fields = versions.get(version)
    if fields is None:
        raise SystemExit('no schema for version %d (have %s)' % (version, sorted(versions)))
    rows = []
    for _ in range(rows_n):
        row = []
        for name, t in fields:
            if t == 'Boolean':
                row.append(b[p] != 0); p += 1
            elif t == 'I32':
                row.append(struct.unpack_from('<i', b, p)[0]); p += 4
            elif t == 'I64':
                row.append(struct.unpack_from('<q', b, p)[0]); p += 8
            elif t == 'F32':
                row.append(round(struct.unpack_from('<f', b, p)[0], 4)); p += 4
            elif t == 'F64':
                row.append(struct.unpack_from('<d', b, p)[0]); p += 8
            elif t == 'StringU8':
                n = struct.unpack_from('<H', b, p)[0]; p += 2
                row.append(b[p:p + n].decode('utf-8', 'replace')); p += n
            elif t == 'StringU16':
                n = struct.unpack_from('<H', b, p)[0]; p += 2
                row.append(b[p:p + 2 * n].decode('utf-16-le', 'replace')); p += 2 * n
            elif t in ('OptionalStringU8', 'OptionalStringU16'):
                has = b[p] != 0; p += 1
                if has:
                    n = struct.unpack_from('<H', b, p)[0]; p += 2
                    w = 1 if t.endswith('U8') else 2
                    row.append(b[p:p + w * n].decode('utf-8' if w == 1 else 'utf-16-le', 'replace')); p += w * n
                else:
                    row.append(None)
            elif t == 'ColourRGB':
                row.append(b[p:p + 4].hex()); p += 4
            else:
                raise SystemExit('field type not handled: ' + t)
        rows.append(row)
    if p != len(b):
        raise SystemExit('parse did not end at file end: %d of %d bytes (version %d)' % (p, len(b), version))
    return version, [n for n, _ in fields], rows


def write(path, version, guid_bytes, rows, fields):
    """Write rows back in the same layout. guid_bytes: the raw GUID header block (marker+len+utf16) or b''."""
    out = bytearray(guid_bytes)
    if version:
        out += b'\xfc\xfd\xfe\xff' + struct.pack('<i', version)
    out += b'\x01' + struct.pack('<I', len(rows))
    for row in rows:
        for (name, t), v in zip(fields, row):
            if t == 'Boolean':
                out += b'\x01' if v else b'\x00'
            elif t == 'I32':
                out += struct.pack('<i', int(v))
            elif t == 'I64':
                out += struct.pack('<q', int(v))
            elif t == 'F32':
                out += struct.pack('<f', float(v))
            elif t == 'F64':
                out += struct.pack('<d', float(v))
            elif t == 'StringU8':
                e = v.encode('utf-8'); out += struct.pack('<H', len(e)) + e
            elif t == 'StringU16':
                e = v.encode('utf-16-le'); out += struct.pack('<H', len(e) // 2) + e
            elif t in ('OptionalStringU8', 'OptionalStringU16'):
                if v is None:
                    out += b'\x00'
                else:
                    e = v.encode('utf-8' if t.endswith('U8') else 'utf-16-le')
                    out += b'\x01' + struct.pack('<H', len(e) // (1 if t.endswith('U8') else 2)) + e
            else:
                raise SystemExit('field type not handled on write: ' + t)
    open(path, 'wb').write(bytes(out))


def guid_block(path):
    b = open(path, 'rb').read()
    if b[:4] == b'\xfd\xfe\xfc\xff':
        n = struct.unpack_from('<H', b, 4)[0]
        return b[:6 + 2 * n]
    return b''


if __name__ == '__main__':
    ron = open(sys.argv[1]).read()
    vs = schema_versions(ron, sys.argv[2])
    version, names, rows = read(sys.argv[3], vs)
    print('# version %d, %d rows' % (version, len(rows)))
    print('\t'.join(names))
    for r in rows:
        print('\t'.join(str(x) for x in r))
