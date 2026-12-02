"""Text shown before the options of a choice: the character's battle history and one rule per trait score.

Trait bands: low 0-3, middle 4-6, high 7-10."""
import re

RULES = {
    'stubbornness': {
        'low': "When a plan fails you, you drop it at once and change it to fit the newest facts, even if it "
               "worked for you many times before.",
        'mid': "You give up a plan that has worked for you when it has failed you twice in a row, or after one "
               "failure if that failure cost you dearly.",
        'high': "You hold to a plan that has worked for you. You give it up only when it has failed you twice in a "
                "row; one failure is not enough to change your mind.",
    },
    'risk appetite': {
        'low': "You prefer a safe course and a sure fight to a gamble.",
        'mid': "You weigh a bold stroke against a safe course on its merits.",
        'high': "You would rather gamble on a quick, bold win than wait for a sure one.",
    },
    'patience': {
        'low': "You hate waiting; you would rather act at once.",
        'mid': "You will wait when waiting clearly pays.",
        'high': "You are willing to wait a long time for good ground, good omens or a better moment.",
    },
    'pietas': {
        'low': "Omens count for little with you.",
        'mid': "You keep the rites, but omens do not decide your plans.",
        'high': "You will not start a battle under bad omens if you can help it.",
    },
}
KINDS = {
    'wing_guard': ['stubbornness'],
    'battle_stance': ['risk appetite', 'patience', 'pietas'],
}


def trait(system, name):
    """Reads one trait score from a character sheet ("stubbornness 8 (...)")."""
    found = re.findall(r'\b' + re.escape(name) + r' (\d+) \(', system)
    if len(found) != 1:
        raise ValueError(f'trait {name!r} found {len(found)} times')
    return int(found[0])


def band(v):
    return 'low' if v <= 3 else 'high' if v >= 7 else 'mid'


def trait_lines(system, kind):
    return [RULES[t][band(trait(system, t))] for t in KINDS[kind]]


def parse_battle(h):
    turned = re.findall(r'rode wide around the end of your (left|right) wing', h['outcome'])
    guard = re.findall(r'behind your (left|right) wing', h['chose'])
    won, lost = 'you held the field' in h['outcome'], 'he held the field' in h['outcome']
    if len(turned) != 1 or won == lost or len(guard) > 1:
        raise ValueError(f"battle {h['n']}: turned {turned}, guard {guard}, won {won}, lost {lost}")
    return {'n': h['n'], 'turned': turned[0], 'guard': guard[0] if guard else None, 'won': won}


def _nums(ns):
    if len(ns) == 1:
        return f"Battle {ns[0]}"
    if len(ns) > 2 and ns == list(range(ns[0], ns[-1] + 1)):
        return f"Battles {ns[0]} to {ns[-1]}"
    return "Battles " + ", ".join(map(str, ns[:-1])) + f" and {ns[-1]}"


def record_lines(history):
    bs = [parse_battle(h) for h in history]
    groups = []
    for b in bs:
        k = (b['turned'], b['guard'], b['won'])
        if groups and groups[-1][0] == k:
            groups[-1][1].append(b['n'])
        else:
            groups.append((k, [b['n']]))
    out = []
    for (turned, guard, won), ns in groups:
        many = len(ns) > 1
        g = f"you had infantry posted behind your {guard} wing" if guard else \
            "you had posted no infantry behind either wing"
        r = ("you won" if won else "you lost") + (" each time" if many else "")
        out.append(f"{_nums(ns)}: his horsemen came round your {turned} wing{' each time' if many else ''}; {g}; {r}.")
    last = bs[-1]
    if last['guard']:
        same = [b for b in bs if b['guard'] == last['guard']]
        wins = [b['n'] for b in same if b['won']]
        streak = 0
        for b in reversed(bs):
            if b['guard'] == last['guard'] and not b['won']:
                streak += 1
            else:
                break
        line = f"Your plan in your last battle was infantry behind your {last['guard']} wing. "
        line += f"It has worked {len(wins)} time{'s' if len(wins) != 1 else ''} against him ({_nums(wins).lower()})" if wins \
            else "It has not yet worked against him"
        if streak == 1:
            line += ", and it failed in your last battle."
        elif streak > 1:
            line += f", and it has now failed {streak} times in a row."
        else:
            line += ", and it did not fail in your last battle."
        out.append(line)
    return out


def brief(system, kind, history=None, with_traits=True, bands=None):
    """The text shown before the options; `bands` ({trait: 'low' | 'mid' | 'high'}) replaces reading the sheet."""
    parts = ['Before you choose, keep in mind:']
    if history:
        parts.append('What you remember, in short:')
        parts += [f"- {l}" for l in record_lines(history)]
    if bands:
        parts.append('How you are, in a choice like this:')
        parts += [f"- {RULES[t][b]}" for t, b in bands.items()]
    elif with_traits and system is not None:
        parts.append('How you are, in a choice like this:')
        parts += [f"- {l}" for l in trait_lines(system, kind)]
    return '\n'.join(parts) if len(parts) > 1 else ''
