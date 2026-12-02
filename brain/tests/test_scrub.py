import os, sys, unittest
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import scrub as S

UNIVERSE = ['Rome', 'Carthage', 'Syracuse', 'Epirus', 'Athens', 'Turdetani', 'Macedon', 'Sparta', 'Tylis']


class Reply(unittest.TestCase):
    def test_terms_from_generator_data(self):
        a = S.build_terms()
        for t in ('Punic War', 'Samnite War', 'Pyrrhic War', 'Hellenistic', 'velites', 'Mercenary War'):
            self.assertIn(t, a)
        self.assertLessEqual(len(a), 300)

    def test_every_term_is_caught(self):
        terms = S.build_terms()
        for t in terms:
            for text in (f"I have heard of {t} in the camp.", f"{t.upper()}!", f"Men speak of the {t.lower()}, they say."):
                self.assertIn(t, [x for _, x in S.find_hits(text, terms)], (t, text))

    def test_clean_replies_pass_untouched(self):
        clean = ["I will keep course this year; the army is tired.", "Rome is strong, but Carthage has ships and silver.",
                 "King Pyrrhus left Italy; I would not trust his friends.", "The town of Pydna is quiet. Civil war would ruin Epirus.",
                 "Our Punic allies are far away.", "I fear the Romans less than the winter.", "The Seleucus I granted this land long ago.",
                 "A man must choose his wars wisely; Macedon has bled enough.", "Hellas is divided and the Greeks quarrel as always.",
                 "Marius, my steward, counts the grain.", "Philippi lies on our road to the sea.", "The Magnesians pay us tribute."]
        for t in clean:
            self.assertEqual(S.find_hits(t, S.build_terms()), [], t)

    def test_hits_by_sentence(self):
        self.assertEqual(S.find_hits("The Punic Wars will ruin us. We must hold Epirus.", S.build_terms()),
                         [("The Punic Wars will ruin us.", 'Punic Wars')])

    def test_whole_words_only(self):
        terms = S.build_terms()
        self.assertEqual(S.find_hits("The christened child.", terms), [])
        self.assertEqual(S.find_hits("Sparta's barcarolle.", terms), [])
        self.assertNotEqual(S.find_hits("In 200 BCE, they say.", terms), [])


def brief(F, news="", wars="", memory=(), extra="", options=("Keep {F}'s wars and treaties as they are this year.", "Seek peace with Epirus.", "Declare war on Rome.")):
    parts = ["This has just come before you.", f"A new year begins, and you are asked what {F} should do about war and peace."]
    if news:
        parts.append("News from the past year: " + news)
    parts.append(wars)
    if extra:
        parts.append(extra)
    parts.append("Before you choose, keep in mind:\n" + ("What you remember, in short:\n" + "\n".join("- " + m for m in memory) + "\n" if memory else "")
                 + "How you are, in a choice like this:\n- You weigh a new war against its risks, on its merits.")
    opts = "\n".join(f"{chr(65 + i)}. {o.format(F=F)}" for i, o in enumerate(options))
    return "\n\n".join(parts) + f"\n\nYour options:\n{opts}\n\nChoose one option."


# (faction, brief, reason, label)
BAD = [
    ('Macedon', brief('Macedon', wars="Macedon is at war with Tylis."), "Our armies are strong and we have won so much recently.", 'victory claimed, no battles yet'),
    ('Macedon', brief('Macedon', news="Macedon is now at war with Tylis.", wars="Macedon is at war with Tylis."), "The Tylis war has already cost us dearly, so I keep course.", 'cost of war claimed, no battle told'),
    ('Macedon', brief('Macedon', wars="Macedon is at war with Tylis and Epirus.", memory=["5 years ago: Macedon found itself at war with Tylis."]),
     "Having kept the peace for two years, I will keep course.", 'kept the peace while at war'),
    ('Macedon', brief('Macedon', news="Macedon's army won a battle against Epirus.", wars="Macedon is at war with Tylis and Epirus.",
                      memory=["Against Epirus so far: 1 battle won, 0 lost."]),
     "We just won a battle against Tylis, so I press on.", 'won against Tylis, brief says Epirus'),
    ('Epirus', brief('Epirus', wars="Epirus is at war with Macedon.", memory=["Against Macedon so far: 0 battles won, 2 lost.", "Your army has now lost to Macedon two times in a row."]),
     "Seeing the recent victories, I will march again.", 'recent victories, none in brief'),
    ('Carthage', brief('Carthage', wars="Carthage is at war with Turdetani."), "Carthage has fought Rome and I do not fear her.", 'Carthage fought Rome, not in brief'),
    ('Macedon', brief('Macedon', wars="Macedon is at war with Tylis and Epirus."), "I have not heard of Tylis, so I keep course.", '"not heard of Tylis" while at war with Tylis'),
]
# (faction, brief, reason)
GOOD = [
    ('Carthage', brief('Carthage', wars="Carthage is at war with Turdetani."), "The war with the Turdetani is a small one, and I would keep my ships and silver for greater needs."),
    ('Epirus', brief('Epirus', news="Epirus lost a battle against Macedon.", wars="Epirus is at war with Macedon.", memory=["Against Macedon so far: 0 battles won, 1 lost."]),
     "Macedon beat my army last year, and I will not let that stand."),
    ('Macedon', brief('Macedon', news="Macedon's army won a battle against Epirus.", wars="Macedon is at war with Epirus.", memory=["Against Epirus so far: 1 battle won, 0 lost."]),
     "We beat Epirus in the field, so I press the war while they are weak."),
    ('Macedon', brief('Macedon', wars="Macedon is at war with no one.", memory=["Last year you chose: to keep things as they were.", "2 years ago you chose: to keep things as they were."]),
     "Two years of quiet have rested the army, and now I weigh a new war on its merits."),
    ('Epirus', brief('Epirus', wars="Epirus is at war with Macedon.", memory=["Against Macedon so far: 0 battles won, 2 lost.", "Your army has now lost to Macedon two times in a row."]),
     "Macedon has beaten us twice in a row; I seek peace before more men die."),
    ('Carthage', brief('Carthage', wars="Carthage is at war with no one.", extra="Your main army is marching on Syracuse (Syracuse)."),
     "My army is already on the road to Syracuse; I keep course."),
    ('Macedon', brief('Macedon', wars="Macedon is at war with Tylis.", extra="The enemy cities nearest your main army: Antheia (Tylis)."),
     "Antheia is near, so I march there before the winter."),
    ('Epirus', brief('Epirus', wars="Epirus is at war with Macedon and Athens."), "Two enemies at once is too many, and I seek peace with Athens."),
    ('Carthage', brief('Carthage', news="Carthage made peace with Turdetani.", wars="Carthage is at war with no one."), "The peace with the Turdetani holds, and I am content."),
    ('Macedon', brief('Macedon', wars="Macedon is at war with Epirus.", memory=["3 years ago: The war with Tylis ended."]), "The war with Tylis ended three years ago, and Epirus is the last of our troubles."),
    ('Macedon', brief('Macedon', news="Epirus is now at war with Athens.", wars="Macedon is at war with no one."), "Epirus is busy with Athens; this is the moment to keep quiet and watch."),
    ('Epirus', brief('Epirus', wars="Epirus is at war with no one."), "I have no war and I want none; a bold man still waits for the right moment."),
    ('Carthage', brief('Carthage', wars="Carthage is at war with Turdetani.", memory=["4 years ago: Carthage found itself at war with Turdetani."]), "This war with the Turdetani began four years ago; patience has served me so far."),
    ('Macedon', brief('Macedon', news="Macedon's army lost a battle against Tylis.", wars="Macedon is at war with Tylis.", memory=["Against Tylis so far: 0 battles won, 1 lost."]),
     "We lost to Tylis last year, but one defeat does not decide a war."),
    ('Epirus', brief('Epirus', wars="Epirus is at war with Macedon.", news="Epirus's army won a battle against Macedon.", memory=["Against Macedon so far: 1 battle won, 0 lost."]),
     "We won against Macedon, and I will not waste it on a rash peace."),
    ('Carthage', brief('Carthage', wars="Carthage is at war with Syracuse."), "Syracuse sits across the sea and its tyrants are sly; I hold my fleet back."),
    ('Macedon', brief('Macedon', wars="Macedon is at war with Epirus.", memory=["Last year you chose: Seek peace with Epirus. It was not carried out."]), "Peace with Epirus was not carried out; I will try it again."),
    ('Epirus', brief('Epirus', wars="Epirus is at war with Macedon.", memory=["Against Macedon so far: 1 battle won, 1 lost."]), "One victory and one defeat against Macedon: the war is even, and I stay in it."),
    ('Carthage', brief('Carthage', wars="Carthage is at war with Turdetani and with one other people."), "Two enemies is enough for any city; no new war."),
    ('Macedon', brief('Macedon', wars="Macedon is at war with Athens."), "Athens is rich, and I want its silver more than its friendship."),
    ('Epirus', brief('Epirus', news="Macedon is now at war with Athens.", wars="Epirus is at war with no one."), "Macedon has Athens to worry about, so I keep course."),
]


class Why(unittest.TestCase):
    OWN = {'Macedon': ['Macedon'], 'Epirus': ['Epirus'], 'Carthage': ['Carthage']}

    def test_bad_reasons_are_flagged(self):
        for F, b, reason, label in BAD:
            self.assertTrue(S.check_why(reason, b, UNIVERSE, self.OWN[F]), label)

    def test_good_reasons(self):
        for F, b, reason in GOOD:
            self.assertEqual(S.check_why(reason, b, UNIVERSE, self.OWN[F]), [], reason)

    def test_individual_problem_types(self):
        b = brief('Macedon', news="Macedon's army won a battle against Epirus.", wars="Macedon is at war with Epirus.", memory=["Against Epirus so far: 1 battle won, 0 lost.", "Last year you chose: to keep things as they were."])
        t = lambda why: [p['type'] for p in S.check_why(why, b, UNIVERSE, ['Macedon'])]
        self.assertEqual(t("We beat Epirus last year."), [])
        self.assertEqual(t("We won a battle against Epirus."), [])
        self.assertEqual(set(t("We lost a battle against Epirus.")), {'claim'})
        self.assertEqual(t("Sparta will help me."), ['name'])
        self.assertEqual(t("I have waited for seven years."), ['number'])
        self.assertEqual(t("I have waited for 1 year."), [])
        self.assertEqual(t("Athens is rich."), ['name'])
        self.assertEqual(t("I seek peace."), [])

    def test_numbers_words_and_digits(self):
        b = brief('Macedon', wars="Macedon is at war with Epirus.", memory=["3 years ago: x."])
        self.assertEqual(S.check_why("Three years of war have worn us down.", b, UNIVERSE), [])
        self.assertEqual(len(S.check_why("3 years of war.", b, UNIVERSE)), 0)
        self.assertEqual(len(S.check_why("Five years of war.", b, UNIVERSE)), 1)

    def test_record_facts(self):
        f = S.brief_facts("Against Tylis so far: 2 battles won, 0 lost.\nYour army has now lost to Epirus three times in a row.\nMacedon is at war with Tylis and Epirus.", UNIVERSE)
        self.assertEqual((f['won_vs'], f['lost_vs'], f['wars']), ({'Tylis'}, {'Epirus'}, {'Tylis', 'Epirus'}))


if __name__ == '__main__':
    unittest.main()
