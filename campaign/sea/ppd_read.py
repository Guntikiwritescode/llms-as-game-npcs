#!/usr/bin/env python3
"""Reads Rome II's pathfinding.ppd: the map size and the 8-byte cell of each hex."""
# Layout from CampaignMapToolkit and CAIME. Hex type nibble values:
# 0 land, 1 sea, 2 impassable, 3 beach, 4 settlement land, 5 bridge/cliff, 6 river, 7 settlement beach, 8 settlement sea, 9 settlement river.
import struct


def read(path):
    data = open(path, 'rb').read()
    n_regions = struct.unpack_from('<I', data, 12)[0]
    p = 16
    for _ in range(n_regions):
        p += 4 + struct.unpack_from('<I', data, p)[0]
    w, h = struct.unpack_from('<HH', data, p)
    return {'w': w, 'h': h, 'cells_at': p + 4, '_data': data}


def cell(ppd, x, y):
    """(type, tile_group, edges): edges = 6 bytes, each (move cost index, navigable bit). Index y*w + x."""
    i = ppd['cells_at'] + (y * ppd['w'] + x) * 8
    b = ppd['_data'][i:i + 8]
    word = struct.unpack_from('<H', b, 6)[0]
    edges = [(e & 0x7F, e >> 7) for e in b[0:6]]
    return word >> 12, word & 0x0FFF, edges
