"""Write a Total War mod pack: each entry is the game's Lua file with our code added to the end.

Usage: python3 pack.py OUT_PACK PACK_TYPE 'INTERNAL_PATH=GAME_FILE+OUR_LUA' ['INTERNAL_PATH=@DATA.xml' ...]
  OUT_PACK       a file named tw_<name>.pack
  INTERNAL_PATH  path inside the pack, with backslashes, as in the game's packs
  GAME_FILE      the game's file that ours is added to ("-" for none)
  OUR_LUA        our code; the text @GAME_IO@ in it is replaced by the game_io folder (TW_GAME_IO, else <repo>/game_io/)
  @DATA.xml      an xml file packed as it is
"""
import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def game_io_dir():
    d = os.environ.get('TW_GAME_IO') or os.path.join(ROOT, 'game_io')
    return os.path.abspath(d).rstrip('/') + '/'


def entry(game_file, ours):
    a = b'' if game_file == '-' else open(game_file, 'rb').read()
    nl = b'\r\n' if b'\r\n' in a else b'\n'
    code = open(ours, 'rb').read().replace(b'@GAME_IO@', game_io_dir().encode())
    b = code.replace(b'\r\n', b'\n').replace(b'\n', nl)
    return a + nl + b


def build(out, ptype, specs):
    index, blob = b'', b''
    for spec in specs:
        name, files = spec.split('=', 1)
        if files.startswith('@'):
            path = files[1:]
            if not (name.lower().endswith('.xml') and path.lower().endswith('.xml')):
                sys.exit('an @ entry must be an .xml file with an .xml path in the pack: ' + spec)
            data = open(path, 'rb').read()
            if not data.lstrip(b'\xef\xbb\xbf \t\r\n').startswith(b'<'):
                sys.exit('an @ entry must be xml (first character <): ' + path)
        else:
            orig, ours = files.split('+', 1)
            data = entry(orig, ours)
        index += struct.pack('<I', len(data)) + name.encode('ascii') + b'\0'
        blob += data
    head = b'PFH4' + struct.pack('<6I', ptype, 0, 0, len(specs), len(index), 0)
    with open(out, 'wb') as f:
        f.write(head + index + blob)
    return len(head + index + blob)


if __name__ == '__main__':
    args = sys.argv[1:]
    if len(args) < 3:
        sys.exit(__doc__)
    out, ptype = args[0], int(args[1])
    if not re.fullmatch(r'tw_[A-Za-z0-9_.-]+\.pack', os.path.basename(out)):
        sys.exit('the pack must be named tw_<letters, digits, _ . ->.pack')
    size = build(out, ptype, args[2:])
    print(f'wrote {out} ({size} bytes)')
