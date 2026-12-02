#!/usr/bin/env python3
"""Shortest paths on Rome II's campaign hex map from pathfinding.ppd."""
# Neighbours: flat-top hexes, index y*w + x, the six edges in the PPD's order (up, up-right, down-right, down, down-left, up-left), as in CampaignMapToolkit.
# Cost of a path = its hex count, plus SWITCH for each change between land and sea.
import heapq
import ppd_read as P

EVEN = [(0, 1), (1, 0), (1, -1), (0, -1), (-1, -1), (-1, 0)]
ODD = [(0, 1), (1, 1), (1, 0), (0, -1), (-1, 0), (-1, 1)]
MAX_NODES = 400000


class Map:
    def __init__(self, path):
        self.p = P.read(path)
        self.w, self.h = self.p['w'], self.p['h']

    def is_sea(self, x, y):
        return P.cell(self.p, x, y)[0] == 1

    def steps(self, x, y):
        e = P.cell(self.p, x, y)[2]
        for d in range(6):
            if not e[d][1]:
                continue
            dx, dy = (ODD if x & 1 else EVEN)[d]
            nx, ny = x + dx, y + dy
            if 0 <= nx < self.w and 0 <= ny < self.h:
                yield nx, ny

    SWITCH = 30   # cost of crossing between land and sea

    @staticmethod
    def axial(x, y):
        return x, y - x // 2

    def hexdist(self, a, b):
        (q1, r1), (q2, r2) = self.axial(*a), self.axial(*b)
        return (abs(q1 - q2) + abs(r1 - r2) + abs(-q1 - r1 + q2 + r2)) // 2

    def path(self, a, b):
        dist, prev, seen = {a: 0}, {}, 0
        q = [(self.hexdist(a, b), 0, a)]
        while q:
            _, c, u = heapq.heappop(q)
            if u == b:
                break
            if c > dist.get(u, 1e18):
                continue
            seen += 1
            if seen > MAX_NODES:
                return None
            for nx, ny in self.steps(*u):
                v = (nx, ny)
                nc = c + 1 + (self.SWITCH if self.is_sea(*u) != self.is_sea(nx, ny) else 0)
                if nc < dist.get(v, 1e18):
                    dist[v] = nc; prev[v] = u; heapq.heappush(q, (nc + self.hexdist(v, b), nc, v))
        if b not in dist:
            return None
        out = [b]
        while out[-1] != a:
            out.append(prev[out[-1]])
        return list(reversed(out)), dist[b]


def legs(m, path):
    out, cur = [], None
    for h in path:
        k = 'sea' if m.is_sea(*h) else 'land'
        if k != cur:
            out.append([k, h, h, 0]); cur = k
        out[-1][2] = h; out[-1][3] += 1
    return out
