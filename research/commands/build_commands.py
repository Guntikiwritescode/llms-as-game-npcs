"""Lists every method, global function and dotted call in the game's Lua scripts, with its first file:line and a count.

Usage: python3 build_commands.py [LUA_ROOT [OUT_JSON]]   (defaults: game/files/lua, research/commands/commands.json)"""
import json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
LUA = os.path.join(ROOT, 'game', 'files', 'lua')
OUT = os.path.join(HERE, 'commands.json')

KEYWORDS = {'and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function', 'if', 'in', 'local',
            'nil', 'not', 'or', 'repeat', 'return', 'then', 'true', 'until', 'while'}


def strip_lua(text):
    """Replace every comment and string body by spaces (newlines kept, so line numbers stay)."""
    out = []
    i, n, line = 0, len(text), 1

    def blank(s):
        return ''.join(c if c == '\n' else ' ' for c in s)

    while i < n:
        c = text[i]
        if c == '-' and text.startswith('--', i):
            m = re.compile(r'--\[(=*)\[').match(text, i)
            if m:
                close = ']' + m.group(1) + ']'
                j = text.find(close, m.end())
                j = n if j < 0 else j + len(close)
                seg = text[i:j]
                out.append(blank(seg)); line += seg.count('\n'); i = j
            else:
                j = text.find('\n', i)
                j = n if j < 0 else j
                out.append(' ' * (j - i)); i = j
        elif c in '"\'':
            j = i + 1
            while j < n and text[j] != c and text[j] != '\n':
                j += 2 if text[j] == '\\' else 1
            j = min(j + 1, n)
            seg = text[i:j]
            out.append(c + blank(seg[1:-1]) + (c if len(seg) > 1 and seg[-1] == c else ''))
            line += seg.count('\n'); i = j
        elif c == '[' and re.compile(r'\[=*\[').match(text, i):
            m = re.compile(r'\[(=*)\[').match(text, i)
            close = ']' + m.group(1) + ']'
            j = text.find(close, m.end())
            j = n if j < 0 else j + len(close)
            seg = text[i:j]
            out.append(blank(seg)); line += seg.count('\n'); i = j
        else:
            out.append(c)
            if c == '\n':
                line += 1
            i += 1
    return ''.join(out)


DEF_RE = re.compile(r'\bfunction\s+([A-Za-z_][\w]*(?:\s*[.:]\s*[A-Za-z_]\w*)*)\s*\(')
METHOD_RE = re.compile(r':\s*([A-Za-z_]\w*)\s*\(')
GLOBAL_RE = re.compile(r'(?<![\w.:])([A-Za-z_]\w*(?:\s*\.\s*[A-Za-z_]\w*)*)\s*\(')


def line_of(code, pos):
    return code.count('\n', 0, pos) + 1


def find_calls(code):
    """Calls in stripped code. Definition headers (function a.b:c() ) are not calls."""
    masked = DEF_RE.sub(lambda m: 'function' + re.sub(r'[^\n]', ' ', m.group(0)[8:]), code)
    calls = []
    for m in METHOD_RE.finditer(masked):
        calls.append(('method', m.group(1), line_of(masked, m.start())))
    for m in GLOBAL_RE.finditer(masked):
        name = re.sub(r'\s+', '', m.group(1))
        if name in KEYWORDS:
            continue
        kind = 'dotted' if '.' in name else 'global'
        calls.append((kind, name, line_of(masked, m.start())))
    return calls


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else LUA
    out = sys.argv[2] if len(sys.argv) > 2 else OUT
    files = []
    for d, _, fs in os.walk(root):
        for f in fs:
            if f.endswith('.lua'):
                files.append(os.path.join(d, f))
    files.sort()
    res = {'method': {}, 'global': {}, 'dotted': {}}
    for p in files:
        text = open(p, 'rb').read().decode('latin-1')
        code = strip_lua(text)
        rel = os.path.relpath(p, root)
        for kind, name, line in find_calls(code):
            e = res[kind].setdefault(name, {'first': '%s:%d' % (rel, line), 'count': 0})
            e['count'] += 1
    doc = {'root': os.path.relpath(root, ROOT) if root.startswith(ROOT) else root,
           'methods': dict(sorted(res['method'].items())),
           'globals': dict(sorted(res['global'].items())),
           'dotted': dict(sorted(res['dotted'].items()))}
    with open(out, 'w') as f:
        json.dump(doc, f, indent=1, sort_keys=False)


if __name__ == '__main__':
    main()
