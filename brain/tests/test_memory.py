import json, os, random, sys, unittest
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import memory as M


def roundtrip(m):
    return json.loads(json.dumps(m))


class Weights(unittest.TestCase):
    def synthetic(self, turns=40):
        m = M.new_memory()
        rnd = random.Random(7)
        for t in range(1, turns + 1):
            for _ in range(rnd.randint(1, 3)):
                opp = rnd.choice(['Epirus', 'Tylis', 'Athens'])
                kind = rnd.choice(['battle_won', 'battle_lost', 'war_begun', 'carried', 'not_carried'])
                M.add_entry(m, t, kind, subject=opp, text=f"{kind} {t}", w=rnd.choice([20, 40, 60, 70]) + rnd.random())
            if t % 7 == 0:
                M.add_entry(m, t, 'army_destroyed', subject='Epirus', text='destroyed')
            if t % 9 == 0:
                M.add_entry(m, t, 'war_ended', subject='Tylis', text='ended')
        return m

    def test_caps(self):
        m = self.synthetic(120)
        for subj in ('Epirus', 'Tylis', 'Athens'):
            for cls, cap in M.CAPS.items():
                self.assertLessEqual(sum(1 for e in m['entries'] if e['subject'] == subj and e['cls'] == cls), cap)
        self.assertEqual(sum(1 for e in m['entries'] if e['subject'] == 'Epirus' and e['cls'] == 'trauma'), 3)
        self.assertEqual(sum(1 for e in m['entries'] if e['subject'] == 'Tylis' and e['cls'] == 'milestone'), 3)
        before = {e['id'] for e in m['entries'] if e['cls'] != 'ordinary'}
        for i in range(40):
            M.add_entry(m, 121 + i, 'battle_lost', subject='Epirus', text='x')
        after = {e['id'] for e in m['entries'] if e['cls'] != 'ordinary'}
        self.assertEqual(before, after)
        M.prune(m, 500)
        self.assertEqual(before, {e['id'] for e in m['entries'] if e['cls'] != 'ordinary'})

    def test_decay_identical_after_reload(self):
        m = self.synthetic()
        for t in (10, 25, 40, 60):
            a = [round(M.weight_now(e, t), 9) for e in m['entries']]
            b = [round(M.weight_now(e, t), 9) for e in roundtrip(m)['entries']]
            self.assertEqual(a, b)
        e = m['entries'][0]
        w0 = e['w']
        M.weight_now(e, 40)
        self.assertEqual(e['w'], w0)

    def test_half_life_and_milestone(self):
        m = M.new_memory()
        a = M.add_entry(m, 0, 'battle_lost', 'X', w=70)
        b = M.add_entry(m, 0, 'battle_won', 'X', w=40)
        c = M.add_entry(m, 0, 'carried', 'X', w=20)
        d = M.add_entry(m, 0, 'war_ended', 'X', w=50)
        self.assertAlmostEqual(M.weight_now(a, 10), 35)
        self.assertAlmostEqual(M.weight_now(b, 5), 20)
        self.assertAlmostEqual(M.weight_now(c, 2), 10)
        self.assertEqual(M.weight_now(d, 99), 50)
        self.assertEqual(M.prune(m, 12), 1)

    def test_same_turn_merge(self):
        m = M.new_memory()
        a = M.add_entry(m, 4, 'battle_lost', 'X', w=50)
        b = M.add_entry(m, 4, 'battle_lost', 'X', w=50)
        self.assertIs(a, b)
        self.assertEqual((a['count'], a['w']), (2, 70))
        self.assertEqual(len(m['entries']), 1)
        M.add_entry(m, 5, 'battle_lost', 'X', w=50)
        self.assertEqual(len(m['entries']), 2)


class Enemies(unittest.TestCase):
    def test_battle_line_replaced(self):
        m = M.new_memory()
        M.note_battle(m, 3, 'Philon', 'lost', place='Pella', opponent_name='Philon')
        l1 = m['notes']['enemies']['Philon']['line']
        M.note_battle(m, 5, 'Philon', 'lost', place='Larissa', trick='struck our flank with cavalry', opponent_name='Philon')
        M.note_battle(m, 7, 'Philon', 'won', place='Argos', opponent_name='Philon')
        en = m['notes']['enemies']
        self.assertEqual(len(en), 1)
        self.assertEqual((en['Philon']['n_met'], en['Philon']['n_won'], en['Philon']['n_lost']), (3, 1, 2))
        self.assertNotEqual(l1, en['Philon']['line'])
        self.assertIn('three times', en['Philon']['line'])
        self.assertEqual(en['Philon']['line'].count('Met '), 1)
        b = M.brief(m, 8)
        self.assertEqual(len(b['enemies']), 1)
        self.assertIn('Argos', b['enemies'][0])
        self.assertIn('struck our flank', b['enemies'][0])
        self.assertEqual(m['notes']['trust']['Philon'], -8 - 8 + 4)

    def test_enemy_line_order(self):
        m = M.new_memory()
        for i, o in enumerate(['A', 'B', 'C', 'D', 'E']):
            M.note_battle(m, 5, o, 'lost' if i != 4 else 'won', destroyed=(i == 2))
        b = M.brief(m, 6)
        self.assertEqual(len(b['enemies']), 3)
        self.assertTrue(b['enemies'][0].startswith('Met C'))
        self.assertFalse(any(x.startswith('Met E') for x in b['enemies']))

    def test_player_line(self):
        m = M.new_memory()
        M.note_battle(m, 4, M.PLAYER, 'lost', place='Heraclea', opponent_name='Gaius Fabricius')
        M.note_battle(m, 4, 'Other', 'lost', place='X')
        b = M.brief(m, 5)
        self.assertTrue(b['enemies'][0].startswith('The one you now face, Gaius Fabricius'))
        pe = [e for e in m['entries'] if e['subject'] == M.PLAYER][0]
        oe = [e for e in m['entries'] if e['subject'] == 'Other'][0]
        self.assertAlmostEqual(pe['w'], min(100, 55 * 1.5))
        self.assertEqual(oe['w'], 55)

    def test_trust_clamped_and_labels(self):
        m = M.new_memory()
        for i in range(30):
            M.note_battle(m, i, 'Z', 'lost')
        self.assertEqual(m['notes']['trust']['Z'], -100)
        for i in range(60):
            M.note_battle(m, 40 + i, 'Z', 'won')
        self.assertEqual(m['notes']['trust']['Z'], 100)
        self.assertEqual([M.trust_label(t) for t in (-80, -30, 0, 30, 80)],
                         ['an enemy', 'unfriendly', 'neutral', 'friendly', 'an ally'])

    def test_lost_battle_brief(self):
        m = M.new_memory()
        M.note_battle(m, 3, 'rom_epirus', 'lost', place='Pella')
        lines = M.brief_lines(m, 4, name_of=lambda k: {'rom_epirus': 'Epirus'}.get(k, k))
        self.assertTrue(any('Epirus' in l and 'lost' in l for l in lines), lines)


class Reflection(unittest.TestCase):
    def losses(self, n, trick='struck our flank with cavalry', opp='Philon', t0=1, unit=None, terrain=None):
        m = M.new_memory()
        for i in range(n):
            M.note_battle(m, t0 + i, opp, 'lost', trick=trick, place=f"p{i}", unit=unit, terrain=terrain)
        return m

    def test_triggers(self):
        m = M.new_memory()
        self.assertEqual(M.reflection_due(m), [])
        M.note_battle(m, 1, 'P', 'lost')
        self.assertEqual(M.reflection_due(m), ['lost_battle'])
        M.reflect(m, 'r', 1, {'stubbornness': 3, 'patience': 5}, 30)
        self.assertEqual(M.reflection_due(m), [])
        M.note_battle(m, 2, 'P', 'won')
        self.assertEqual(M.reflection_due(m), [])
        M.note_war(m, 3, 'P', begun=False)
        self.assertEqual(M.reflection_due(m), ['war_end'])
        m2 = self.losses(3)
        self.assertIn('three_losses', M.reflection_due(m2))
        M.note_battle(m2, 9, 'P', 'won')
        M.reflect(m2, 'r', 9, {}, 30)
        self.assertEqual(M.reflection_due(m2), [])

    def test_lesson_has_evidence_ids(self):
        m = self.losses(2)
        out = M.reflect(m, 'r1', 3, {'stubbornness': 0, 'patience': 10}, 25)
        adopted = [r for r in out if r['adopted']]
        self.assertTrue(adopted)
        l = m['notes']['lessons'][0]
        self.assertEqual(sorted(l['evidence']), [1, 2])
        self.assertIn('guard against struck our flank', l['text'])
        for i in l['evidence']:
            self.assertIn(i, [e['id'] for e in m['entries']])

    def run_men(self, traits, age, n=200, losses=2):
        hits = 0
        for s in range(n):
            m = self.losses(losses, t0=3 + s % 5)
            out = M.reflect(m, f"man{s}", 3 + s % 5 + losses, traits, age)
            hits += any(r['adopted'] for r in out)
        return hits / n

    def test_adoption_rates_by_man(self):
        young = self.run_men({'stubbornness': 2, 'patience': 6}, 28, losses=2)
        self.assertGreaterEqual(young, 0.80)
        old = self.run_men({'stubbornness': 9, 'patience': 2}, 60, losses=4)
        self.assertLess(old, 0.40)
        self.assertEqual(self.run_men({'stubbornness': 9, 'patience': 2}, 60, losses=3), 0.0)
        self.assertEqual(self.run_men({'stubbornness': 9, 'patience': 2}, 60, losses=2), 0.0)
        self.assertGreater(self.run_men({'stubbornness': 5, 'patience': 5}, 40, losses=3), 0.4)

    def test_adoption_formula(self):
        self.assertAlmostEqual(M.adoption_p(2, 6, 28), 0.87)
        self.assertAlmostEqual(M.adoption_p(9, 2, 60), 0.19)
        self.assertEqual(M.adoption_p(10, 0, 90), 0.10)
        self.assertEqual(M.adoption_p(0, 10, 20), 0.95)

    def test_same_seed_same_result(self):
        a = self.losses(3)
        b = self.losses(3)
        ra = M.reflect(a, 'x', 4, {'stubbornness': 4, 'patience': 4}, 40)
        rb = M.reflect(b, 'x', 4, {'stubbornness': 4, 'patience': 4}, 40)
        self.assertEqual(ra, rb)

    def test_lessons_cap(self):
        m = M.new_memory()
        for i in range(40):
            M.add_lesson(m, {'key': f"avoid:k{i}", 'text': f"t{i}", 'evidence': list(range(i % 5 + 1))}, i)
        self.assertEqual(len(m['notes']['lessons']), M.LESSON_CAP)
        M.add_lesson(m, {'key': 'avoid:k39', 'text': 't39', 'evidence': [99]}, 45)
        self.assertEqual(len([l for l in m['notes']['lessons'] if l['key'] == 'avoid:k39']), 1)
        self.assertEqual(M.active_lessons(m, 39 + M.LESSON_LIFE + 1)[0]['key'], 'avoid:k39')
        self.assertEqual(M.active_lessons(m, 1000), [])

    def test_contradiction(self):
        m = M.new_memory()
        M.add_lesson(m, {'key': 'avoid:open:Philon', 'text': 'do not fight Philon', 'evidence': [1, 2]}, 5)
        self.assertIsNone(M.add_lesson(m, {'key': 'press:open:Philon', 'text': 'press Philon', 'evidence': [3]}, 6))
        self.assertEqual(m['notes']['lessons'][0]['rival'], 'press Philon')
        M.add_lesson(m, {'key': 'press:open:Philon', 'text': 'press Philon', 'evidence': [3, 4, 5]}, 7)
        self.assertEqual([l['key'] for l in m['notes']['lessons']], ['press:open:Philon'])
        self.assertEqual(m['notes']['lessons'][0]['rival'], 'do not fight Philon')

    def test_promises_rule(self):
        m = M.new_memory()
        M.add_entry(m, 2, 'not_carried', 'X', text='no')
        M.add_entry(m, 3, 'not_carried', 'Y', text='no')
        out = M.reflect(m, 'r', 4, {'stubbornness': 0, 'patience': 10}, 25)
        self.assertEqual(out[0]['key'], 'promises')

    def test_brief_lesson_cap(self):
        m = M.new_memory()
        for i in range(8):
            M.add_lesson(m, {'key': f"avoid:k{i}", 'text': f"t{i}", 'evidence': [i]}, i)
        b = M.brief(m, 8)
        self.assertEqual(len(b['lessons']), 3)
        self.assertTrue(b['lessons'][0].startswith('You have learned: t7'))

    def test_no_invented_trick(self):
        m = self.losses(3, trick=None)
        keys = [c['key'] for c in M._candidates(m)]
        self.assertTrue(all(not k.startswith('avoid:trick') for k in keys))
        self.assertIn('avoid:open:Philon', keys)


class Story(unittest.TestCase):
    def test_template_story(self):
        m = M.new_memory()
        for t in range(1, 7):
            M.note_battle(m, t, 'Epirus', 'won' if t % 3 else 'lost')
        self.assertFalse(M.summarise(m, 7))
        M.note_war(m, 6, 'Epirus', True)
        M.note_war(m, 6, 'Tylis', True)
        for t in range(7, 11):
            M.note_battle(m, t, 'Tylis', 'won')
        self.assertTrue(M.summarise(m, 11))
        s = M.story_so_far(m, 11, name_of=lambda k: k)
        self.assertEqual(len(s), 1)
        self.assertIn('your army won', s[0])
        self.assertIn('Epirus and Tylis', s[0])
        self.assertFalse(M.summarise(m, 11))

    def test_parts_capped_by_merging(self):
        m = M.new_memory()
        for t in range(1, 80):
            M.note_battle(m, t, 'E', 'won')
            M.summarise(m, t)
        self.assertLessEqual(len(m['story']), M.STORY_PARTS)
        self.assertEqual(sum(p['won'] for p in m['story']) + sum(1 for e in m['entries'] if not e.get('sumd')), 79)


class Bridge(unittest.TestCase):
    def test_ingest_record_entries_once(self):
        rec = [{'turn': 3, 'kind': 'choice', 'key': None, 'text': 'Keep'}, {'turn': 3, 'kind': 'battle_lost', 'key': 'rom_epirus', 'text': None},
               {'turn': 4, 'kind': 'war_begun', 'key': 'rom_epirus', 'text': None},
               {'turn': 4, 'kind': 'not_carried', 'key': 'rom_athens', 'text': '"Declare war on Athens." It was not carried out.'}]
        m = M.new_memory()
        self.assertEqual(M.ingest_record_entries(m, rec), 3)
        self.assertEqual(M.ingest_record_entries(m, rec), 0)
        self.assertEqual(len(m['entries']), 3)
        m2 = roundtrip(m)
        self.assertEqual(M.ingest_record_entries(m2, rec), 0)


if __name__ == '__main__':
    unittest.main()
