"""Tests for the ESF decoder and extractor.
Usage: python3 test_esf.py"""
import atexit, math, os, shutil, sys, tempfile, unittest
HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.dirname(HERE)
sys.path.insert(0, GAME)
import esf_decode as E, esf_extract as X
F = os.path.join(GAME, "files")
SP = os.path.join(F, "main_rome_startpos.esf"); MD = os.path.join(F, "map_data.esf"); HL = os.path.join(F, "hlp_data.esf")
NM = os.path.join(F, "text", "text__db__names.loc.tsv")
OUT = tempfile.mkdtemp()
atexit.register(shutil.rmtree, OUT, True)
R = X.build(SP, MD, NM, OUT)
HEX_X, HEX_Y = 1.5, 3 * math.sqrt(3) / 4   # logical tile = display * (1.5, 1.299)

def count_tree(n):
    c = 1
    if isinstance(n, E.Rec):
        for g in n.groups:
            for ch in g: c += count_tree(ch)
    return c

class ESFTests(unittest.TestCase):
    def test_node_counts(self):
        for p in (SP, MD, HL):
            root, h, cnt = E.load(p)
            self.assertEqual(cnt, count_tree(root))
            self.assertGreater(cnt, 1000)
        self.assertEqual(E.load(SP)[2], 4320058)
    def test_header(self):
        h = E.load(SP)[1]
        self.assertEqual(h["decompressed_bytes"], 17456923)
        self.assertEqual(h["outer"]["nodes_parsed"], 29947)
    def test_rome_owns_latium(self):
        self.assertEqual(R["owners"]["owners"]["rom_italia_latium"], "rom_rome")
    def test_capital_owners(self):
        for f in ("rom_rome", "rom_carthage", "rom_macedon"):
            cap = R["owners"]["capitals"][f]["capital_region"]
            self.assertEqual(R["owners"]["owners"][cap], f, f)
    def test_owner_counts(self):
        self.assertEqual(len(R["regvals"]), 173); self.assertEqual(len(R["own_a"]), 173)
    def test_original_owner(self):
        self.assertEqual(sum(1 for k, v in R["regvals"].items() if v[11] != R["own_a"][k]), 7)
    def test_adjacency_symmetric(self):
        a = R["adjacency"]["adjacency"]
        self.assertEqual(len(a), 205)
        for k, ns in a.items():
            for n in ns: self.assertIn(k, a[n], (k, n))
        self.assertEqual(sorted(a["rom_italia_latium"]), ["rom_italia_etruria", "rom_italia_picenum", "rom_italia_samnium", "rom_sea_mare_tyrrhenum"])
    def test_positions(self):
        P = R["positions"]["regions"]
        self.assertEqual(P["rom_italia_latium"]["settlement_logical"], [313, 379])
        land = [k for k, d in P.items() if "settlement_display" in d]
        self.assertEqual(len(land), 173)
        for k in land: self.assertEqual(len(P[k]["settlement_logical"]), 2)
        for k in land:
            sl = P[k]["settlement_logical"]; d, l = (sl[0] / HEX_X, sl[1] / HEX_Y), P[k]["settlement_display"]
            self.assertLess(math.hypot(d[0] - l[0], d[1] - l[1]), 8, k)
        cols = [c for c in R["chars"]["rom_rome"] if c["type"] == "colonel" and c["logical"] == [313, 379]]
        self.assertTrue(cols)
    def test_leaders(self):
        L = R["leaders"]["leaders"]
        for f in L: self.assertEqual(sum(1 for c in R["chars"][f] if c["type"] == "general" and c["flag6"] != 0), 1, f)
        self.assertEqual(L["rom_rome"]["leader"]["names"][0], "Lucius")
        self.assertEqual(L["rom_carthage"]["leader"]["names"][0], "Hannibal")
        self.assertTrue(L["rom_macedon"]["leader"]["forename_key"].startswith("names_name_"))
    def test_regenerates_json(self):
        for n in ("owners", "positions", "adjacency", "leaders"):
            with open(os.path.join(OUT, n + ".json"), "rb") as a, open(os.path.join(GAME, "data", n + ".json"), "rb") as b:
                self.assertEqual(a.read(), b.read(), n)
    def test_bad_magic(self):
        with self.assertRaises(ValueError): E.decode(b"\x00\x00\x00\x00" + b"\x00" * 40)
    def test_truncated_file(self):
        d = open(MD, "rb").read()
        with self.assertRaises(Exception): E.decode(d[:len(d) // 2])
unittest.main(verbosity=1, argv=sys.argv[:1])
