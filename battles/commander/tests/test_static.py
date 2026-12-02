#!/usr/bin/env python3
"""Check battle.lua for forbidden calls (unit:bearing, os.time, os.clock, string.find) and numbers above 1,000,000.

Usage: python3 test_static.py battle.lua
"""

import re, sys

src = open(sys.argv[1], encoding="utf-8").read()
code_lines = []
for ln in src.splitlines():
    s = re.sub(r'"(?:[^"\\]|\\.)*"', '""', ln)
    s = s.split("--", 1)[0]
    code_lines.append(s)
code = "\n".join(code_lines)
fails = []
if re.search(r":bearing\s*\(", code):
    fails.append("bearing() call")
if re.search(r"\bos\.(time|clock)\b", code):
    fails.append("os.time or os.clock")
if re.search(r"\bstring\.find\b|:find\s*\(", code):
    fails.append("string.find")
for m in re.finditer(r"(?<![\w.])(\d+(?:\.\d+)?(?:e\d+)?)", code):
    try:
        if float(m.group(1)) > 1000000:
            fails.append("number above 1,000,000: " + m.group(1))
    except ValueError:
        pass
print("static checks: " + ("all pass" if not fails else "FAILED: " + "; ".join(fails)))
sys.exit(1 if fails else 0)
