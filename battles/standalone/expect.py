#!/usr/bin/env python3
"""Write battle_expect.txt: each unit's class, general flag, name and key. Usage: expect.py BATTLE_XML SIDE_A SIDE_B OUT"""

import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import armies as g

ROLE_CL = {"skirm": "msl", "line": "inf", "cav": "cav", "ele": "ele"}


def expect_lines(xml_text, side_a, side_b):
    alls = re.findall(r'<alliance id="(\d+)">(.*?)</alliance>', xml_text, re.S)
    if len(alls) != 2:
        raise SystemExit("xml must hold 2 alliances")
    out = []
    for a_idx, (aid, blk) in enumerate(alls, start=1):
        side = side_a if a_idx == 1 else side_b
        roles = {}
        for key, men, w, role in g.ARMIES[side]:
            roles.setdefault(key, set()).add(role)
        armies = re.findall(r"<army>(.*?)</army>", blk, re.S)
        if len(armies) != 1:
            raise SystemExit("alliance %s: %d armies (1 expected)" % (aid, len(armies)))
        units = re.findall(r'<unit [^>]*script_name="([^"]+)"[^>]*>(.*?)</unit>', armies[0], re.S)
        if len(units) != len(g.ARMIES[side]):
            raise SystemExit(
                "alliance %s: %d units in the xml, %d in ARMIES[%s]" % (aid, len(units), len(g.ARMIES[side]), side)
            )
        for i, (nm, body) in enumerate(units, start=1):
            key = re.search(r'<unit_type type="([^"]+)"', body).group(1)
            if key not in roles:
                raise SystemExit("unit %s key %s not in ARMIES[%s]" % (nm, key, side))
            gen = "<general>" in body
            if gen:
                cl = "cav" if key.endswith("_Cav") else "inf"
            else:
                rs = roles[key] - {"gen"}
                if len(rs) != 1:
                    raise SystemExit("unit %s key %s has roles %s" % (nm, key, sorted(roles[key])))
                cl = ROLE_CL[rs.pop()]
            out.append("X|a=%d|r=1|i=%d|cl=%s|gen=%d|nm=%s|key=%s" % (a_idx, i, cl, 1 if gen else 0, nm, key))
    return out


if __name__ == "__main__":
    xml_path, sa, sb, outp = sys.argv[1:5]
    lines = expect_lines(open(xml_path, encoding="utf-8").read(), sa, sb)
    open(outp, "w", newline="\n").write("\n".join(lines) + "\n")
