import json, os, re, sys, unittest
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import news

# stub distances: r1-r2 near, r3-r5 mid, r6+ far, r11 unknown
_T = {('r0', 'r0'): 0, ('r0', 'r1'): 1, ('r0', 'r2'): 2, ('r0', 'r3'): 3, ('r0', 'r4'): 4, ('r0', 'r5'): 5}
for i in range(6, 11):
    _T[('r0', f'r{i}')] = 10 + i


def table_distance(table, default=None):
    def dist(a, b):
        if a is None or b is None:
            return None
        if a == b:
            return 0
        return table.get((a, b), table.get((b, a), default))
    return dist


DIST = table_distance(_T)
RN = {f'r{i}': name for i, name in enumerate(['Pella','Larissa','Corinth','Thebes','Argos','Delphi','Ambracia','Dodona','Apollonia','Olynthus','Philippi','Edessa'])}
POOL = ['Epirus', 'Epidamnos', 'Sparta', 'Athens', 'Macedon', 'Carthage', 'Syracuse', 'Tylis', 'Rome']


def ev(i, region='r8', turn=3, importance=1, numbers=None, actors=('Sparta', 'Athens'), winner='Sparta', **kw):
    e = {'eid': f"e{i}", 'turn': turn, 'region': region, 'kind': 'battle', 'actors': list(actors), 'winner': winner,
         'numbers': numbers if numbers is not None else {'army_a': 4000, 'army_b': 3000, 'losses_a': 1000, 'losses_b': 1500},
         'importance': importance}
    e.update(kw)
    return e


def man(i, region='r0', faction='Macedon', commoner=False):
    return {'id': f"m{i}", 'faction': faction, 'region': region, 'commoner': commoner}


class Hearing(unittest.TestCase):
    def test_far_reach(self):
        for commoner, want in ((False, 0.08), (True, 0.08 * 0.6)):
            heard = tot = 0
            for m in range(1000):
                for e in range(20):
                    r = news.retell(ev(e, region='r8'), man(m, commoner=commoner), DIST)
                    tot += 1
                    heard += r is not None
            self.assertAlmostEqual(heard / tot, want, delta=0.03, msg=f"commoner={commoner}")

    def test_near_reach(self):
        n = sum(news.retell(ev(e, region='r1'), man(m), DIST) is not None for m in range(500) for e in range(10))
        self.assertAlmostEqual(n / 5000, 0.8, delta=0.03)
        n = sum(news.retell(ev(e, region='r4', importance=3), man(m, commoner=True), DIST) is not None
                for m in range(200) for e in range(5))
        self.assertEqual(n, 1000)

    def test_own_faction(self):
        for e in range(50):
            r = news.retell(ev(e, region='r9', actors=('Macedon', 'Epirus'), winner='Macedon'), man(e), DIST)
            self.assertIsNotNone(r)
            self.assertEqual((r['tier'], r['hops'], r['arrive_turn'], r['twisted']), ('own', 0, 3, False))
            self.assertIn("4,000", r['text']); self.assertNotIn('Men report', r['text'])

    def test_delay_by_distance(self):
        for region, tier, lo, hi in (('r1', 'near', 3, 3), ('r4', 'mid', 4, 5), ('r8', 'far', 5, 6), ('r11', 'unknown', 6, 7)):
            got = set()
            for m in range(200):
                r = news.retell(ev(1, region=region, importance=3 if tier != 'far' and tier != 'unknown' else 1), man(m), DIST)
                if r:
                    self.assertEqual(r['tier'], tier)
                    got.add(r['arrive_turn'])
            self.assertTrue(got and min(got) >= lo and max(got) <= hi, (tier, got))

    def test_waits_for_arrival(self):
        e = ev(1, region='r8', importance=1)
        m = next(man(i) for i in range(500) if news.retell(e, man(i), DIST))
        r = news.retell(e, m, DIST)
        self.assertEqual(news.news_for(m, [e], r['arrive_turn'] - 1, DIST), [])
        self.assertEqual(len(news.news_for(m, [e], r['arrive_turn'], DIST)), 1)


class Twist(unittest.TestCase):
    def rates(self, region, n=3000):
        tw = tot = 0
        for m in range(n):
            r = news.retell(ev(m % 40, region=region, importance=3, turn=3), man(m), DIST, name_pool=POOL)
            if r:
                tot += 1
                tw += r['twisted']
        return tw / tot

    def test_twist_rates_by_hops(self):
        self.assertAlmostEqual(self.rates('r1'), 0.20, delta=0.04)
        self.assertAlmostEqual(self.rates('r4'), 0.30, delta=0.04)
        tw = tot = 0
        for m in range(20000):
            r = news.retell(ev(m % 40, region='r8'), man(m), DIST, name_pool=POOL)
            if r:
                tot += 1; tw += r['twisted']
        self.assertAlmostEqual(tw / tot, 0.40, delta=0.05)

    def test_dishonest_teller(self):
        self.assertEqual(news.twist_chance(1, True), 0.35)
        self.assertEqual(news.twist_chance(0), 0.0)

    def test_twist_range(self):
        kinds = {}
        for m in range(4000):
            e = ev(m % 40, region='r4', importance=3, numbers={'army_a': 4000, 'army_b': 3000, 'losses_a': 1200, 'losses_b': 1000})
            out, d = news.twist(e, man(m), 2, POOL)
            if d is None:
                self.assertEqual(out, e); continue
            kinds[d['kind']] = kinds.get(d['kind'], 0) + 1
            if d['kind'] == 'number':
                self.assertGreaterEqual(abs(d['shown'] - d['original']) / d['original'], 0.19)
                self.assertLessEqual(abs(d['shown'] - d['original']) / d['original'], 0.41)
            if d['kind'] == 'name':
                self.assertIn(d['shown'], POOL); self.assertNotEqual(d['shown'], d['original'])
                self.assertNotIn(d['original'], out['actors'])
            if d['kind'] == 'result':
                self.assertEqual(d['original'], 'Sparta'); self.assertEqual(d['shown'], 'Athens')
        self.assertEqual(set(kinds), {'number', 'name', 'result'}, kinds)

    def test_wide_result(self):
        for m in range(3000):
            e = ev(m % 40, region='r4', importance=3, numbers={'losses_a': 300, 'losses_b': 2000})
            out, d = news.twist(e, man(m), 2, ())
            if d:
                self.assertEqual(d['kind'], 'number')

    def test_similar_name(self):
        self.assertEqual(news._similar('Epirus', POOL, ['Epirus', 'Sparta']), 'Epidamnos')

    def test_no_twist(self):
        e = ev(1, numbers={}, winner=None, actors=('Sparta', 'Athens'))
        for m in range(300):
            out = news.retell(e, man(m), DIST, name_pool=())
            self.assertFalse(out and out['twisted'])

    def test_deterministic_and_reload(self):
        evs = [ev(i, region=f"r{1 + i % 10}") for i in range(30)]
        a = [news.news_for(man(m), evs, 20, DIST, POOL) for m in range(60)]
        evs2 = json.loads(json.dumps(evs))
        b = [news.news_for(json.loads(json.dumps(man(m))), evs2, 20, DIST, POOL) for m in range(60)]
        self.assertEqual(a, b)
        self.assertEqual(json.dumps(a, sort_keys=True), json.dumps(b, sort_keys=True))
        self.assertTrue(any(x for x in a))

    def test_hop_changes_roll(self):
        self.assertNotEqual(news.seed_int('e', 'm', 1, 'twist'), news.seed_int('e', 'm', 2, 'twist'))


class Strength(unittest.TestCase):
    def test_bands_contain_true_value(self):
        nums = [3, 7, 12, 19, 25, 40, 55, 80, 99, 100, 130, 250, 333, 480, 777, 1000, 1234, 2500, 4000, 4321, 9999, 12000,
                17500, 20000, 33333, 50000] * 2
        self.assertGreaterEqual(len(nums), 50)
        for n in nums:
            for tier, pct in (('near', 0.2), ('mid', 0.4)):
                lo, hi = news.band(n, pct)
                self.assertLessEqual(lo, n); self.assertGreaterEqual(hi, n)
                self.assertGreaterEqual(lo, int(n * (1 - pct)) - news._step(n)); self.assertLessEqual(hi, n * (1 + pct) + news._step(n))
                t = news.fuzz_number(n, tier)
                self.assertRegex(t, r"^between [\d,]+ and [\d,]+$")
                tl, th = [int(x.replace(',', '')) for x in re.findall(r"\d[\d,]*", t)]
                self.assertTrue(tl <= n <= th, (n, t))
            self.assertEqual(news.fuzz_number(n, 'own'), f"{n:,}")

    def test_far_no_digit(self):
        for n in range(1, 60000, 37):
            for tier in ('far', 'unknown'):
                self.assertFalse(re.search(r"\d", news.fuzz_number(n, tier)), (n, tier))
        for n in (5000, 40):
            self.assertFalse(re.search(r"\d", news.fuzz_number(n, 'own', stale=True)))

    def test_text_digits_by_tier(self):
        e = ev(1, region='r8', importance=1)
        for m in range(400):
            r = news.retell(e, man(m), DIST, region_names=RN)
            if r:
                self.assertFalse(re.search(r"\d", r['text']), r['text'])
        for m in range(400):
            r = news.retell(ev(1, region='r1'), man(m), DIST)
            if r and not r['twisted']:
                self.assertRegex(r['text'], r"between [\d,]+ and [\d,]+")

    def test_stale_news(self):
        e = ev(1, region='r1', turn=1)
        m = next(man(i) for i in range(100) if news.retell(e, man(i), DIST))
        old = news.retell(e, m, DIST, turn=20, region_names=RN)
        self.assertFalse(re.search(r"\d", old['text']))
        if not old['twisted']:
            self.assertIn('Sparta', old['text'])
        young = news.retell(e, m, DIST, turn=2, region_names=RN)
        self.assertTrue(re.search(r"\d", young['text']))
        mc = dict(m, commoner=True)
        r = news.retell(ev(2, region='r1', turn=1, importance=3), mc, DIST, turn=6, region_names=RN)
        self.assertFalse(re.search(r"\d", r['text']))

    def test_hedge_words(self):
        self.assertEqual(news.hedge(90), ''); self.assertTrue(news.hedge(60).startswith('Men report'))
        self.assertTrue(news.hedge(45).startswith('A rumour'))
        self.assertEqual([news.confidence(h) for h in range(4)], [90, 75, 60, 45])


class BattleRecords(unittest.TestCase):
    R = lambda self, side, enemy, res, region='Pella', turn=5, **kw: dict(turn=turn, region=region, side=side, enemy=enemy, result=res, **kw)

    def test_one_record(self):
        recs = news.battle_records([self.R('Macedon', 'Epirus', 'won'), self.R('Epirus', 'Macedon', 'lost')])
        self.assertEqual(len(recs), 1)
        self.assertEqual((recs[0]['status'], recs[0]['winner']), ('agreed', 'Macedon'))

    def test_pair_order(self):
        recs = news.battle_records([self.R('Epirus', 'Macedon', 'lost'), self.R('Macedon', 'Epirus', 'won'),
                                    self.R('Macedon', 'Epirus', 'won', turn=6), self.R('Macedon', 'Epirus', 'won', region='Larissa'),
                                    self.R('Macedon', 'Tylis', 'won')])
        self.assertEqual(len(recs), 4)
        self.assertEqual(sum(r['status'] == 'single' for r in recs), 3)

    def test_contested_when_sides_disagree(self):
        for a, b in (('won', 'won'), ('lost', 'lost')):
            rec = news.battle_records([self.R('Macedon', 'Epirus', a), self.R('Epirus', 'Macedon', b)])[0]
            self.assertEqual((rec['status'], rec['winner']), ('contested', None))
        rec = news.battle_records([self.R('Macedon', 'Epirus', 'won'), self.R('Macedon', 'Epirus', 'lost')])[0]
        self.assertEqual(rec['status'], 'contested')

    def test_contested_text(self):
        rec = news.battle_records([self.R('Macedon', 'Epirus', 'won'), self.R('Epirus', 'Macedon', 'won')])[0]
        r = news.retell(news.battle_event(rec), man(1, region='Pella'), table_distance({}), name_pool=())
        self.assertIn('each side claims', r['text'])

    def test_numbers_from_own_reports(self):
        rec = news.battle_records([self.R('Macedon', 'Epirus', 'won', numbers={'army': 4000, 'losses': 800}),
                                   self.R('Epirus', 'Macedon', 'lost', numbers={'army': 3000, 'losses': 1900})])[0]
        self.assertEqual(rec['numbers'], {'army_a': 3000, 'losses_a': 1900, 'army_b': 4000, 'losses_b': 800})  # pair sorted by name

    def test_from_state(self):
        st = {'turn': 6, 'faction': 'Macedon', 'events': [{'kind': 'battle_won', 'key': 'Epirus'}, {'kind': 'war_begun', 'key': 'x'}]}
        rs = news.reports_from_state(st)
        self.assertEqual(rs, [{'turn': 5, 'region': '?', 'side': 'Macedon', 'enemy': 'Epirus', 'result': 'won'}])


if __name__ == '__main__':
    unittest.main()
