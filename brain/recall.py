"""Find the character-sheet lines that match a question and put them next to it."""
import os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import prompt as bp

RULES = (
    "You are the man described below. Think, feel and decide as he would, from what he has lived and what he "
    "knows. Speak in plain modern English, in at most three sentences.\n"
    "When you are asked who or what a person, place, word or event is, you are given what you remember of it, and "
    "what any man of your people knows of the words and places named. These are your own memories: never call them "
    "lines or records.\n"
    "If your memories tell you about it, answer from them. Your memories may name one man in different ways (his name "
    "alone, his name with \"son of\" his father, or a nickname they give him): that is still one man, so speak of him "
    "as one man. Men with different fathers are different men.\n"
    "If the question gives a man a nickname, a number or a title that your memories never give him, he is another "
    "man: say who the one you know is, and that you know nothing of the one asked about. If your memories are about "
    "another man or place that only shares the name, say who that one is and that you know nothing of the one asked "
    "about. Otherwise the man or place in your memories is the one asked about: tell what you know of him.\n"
    "Apart from that, never say you know nothing of a man, place or event that your memories tell of, and never make "
    "one man of your memories into two.\n"
    "If only what your people know of the words and places speaks to it, say what those words or places mean to you "
    "and what your memories tell you of them, and stop there. Do not guess what the thing asked about is, and do not "
    "say what kind of thing you have no memory of.\n"
    "Say that you have not heard of it only when nothing you are given is about it, and then say nothing else.\n"
    "In these answers, every sentence must be about the thing asked. You may say how you feel about it, but do not "
    "add your beliefs about gods, kings or war, your own hopes, plans or worries, or any other man, place, god or "
    "event that is not part of its own story. A name that only sounds like the one asked about, or that comes up in "
    "the same memory, is no reason to bring it in; a man or place that bears the very name asked about is spoken of "
    "only as said above.\n"
    "When a choice or a situation is put before you, choose as asked and give your own reasons, about that choice "
    "only."
)

TITLE_WORDS = {'Who', 'What', 'Where', 'When', 'How', 'Is', 'Was', 'Were', 'The', 'King', 'Lake', 'Great', 'Elder',
               'Fair', 'First', 'Second', 'War', 'Battle', 'Do', 'You', 'Has', 'Have'}
STOP = {'happened', 'become', 'know', 'about', 'there', 'which', 'their', 'these', 'those'}

DENIAL = re.compile(r"^\s*(I have (never )?heard (nothing )?of|I have not heard of|I've never heard of|I do not know (of )?|"
                    r"I don't know (of )?|I have no knowledge of|I know nothing of)", re.I)
FIRST_NAMES = bp.ROMAN_FIRST_NAMES
PERSON_ENDS = {'us', 'os', 'ou', 'i'}
PLACE_ENDS = {'ines', 'ine', 'an', 'ans', 'ae', 'a', 'ea', 'eia', 'ia', 'um', 'e', 'i'}


def memory_units(prompt, system_rules):
    body = prompt.replace(system_rules, '')
    units = []
    for line in body.split('\n'):
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        if line.startswith('- '):
            units.append(line[2:])
        else:
            units += [s.strip() for s in re.split(r'(?<=[.;])\s+', line) if len(s.strip()) > 15]
    return units


def recall_units(prompt):
    return [u for u in memory_units(prompt, bp.SYSTEM_RULES) if not u.startswith(('You speak ', 'Skills and state:'))]


def tokens(question):
    names = [w for w in re.findall(r'\b[A-Z][a-z]+\b', question) if w not in TITLE_WORDS]
    if names:
        return names, True
    words = [w for w in re.findall(r'\b[a-z]{5,}\b', question.lower()) if w not in STOP]
    return words, False


def _stem(w):
    if w.endswith('eia'):   # Heracleia must also find Heraclea
        w = w[:-2]
    s = re.sub(r'(ines|ine|os|us|um|on|ae|es|is|a|e|i|o)$', '', w)
    return s if len(s) >= 6 else None


def stem_hit(token, st, unit):
    """A stem match must be another form of the same kind of name."""
    ends = PERSON_ENDS if token.endswith(('us', 'os')) else PLACE_ENDS
    return any(m.group(1) in ends for m in re.finditer(r'\b' + re.escape(st) + r'(\w+)\b', unit))


def tongue_lines(question, prompt):
    """The line naming the ruler's language, if the question names it."""
    m = re.search(r'You speak (\w+), your own tongue', prompt)
    return [f'"{m.group(1)}" is the name of your own tongue.'] if m and re.search(r'\b' + m.group(1) + r'\b', question) else []


def gloss_recall(everyday_lines, units, limit=1):
    """Look up the names in a Latin gloss in the memory too."""
    names = []
    for x in everyday_lines:
        m = re.match(r'In Latin, .*?"(\w+)" means: (.*)\.$', x)
        if m:
            names += [w for w in re.findall(r'\b[A-Z][a-z]+\b', m.group(2)) if w.lower() != m.group(1).lower()]
    units = [u for u in units if not u.startswith(('You are ', 'Now:'))]
    return recall_lines(' '.join(dict.fromkeys(names)), units, limit) if names else []


def recall_lines(question, units, limit=10):
    """Units that contain a name or word of the question, best match first."""
    toks, is_name = tokens(question)
    # a Roman first name counts only in a line that also matches another name in the question
    firsts = {t for t in toks if t in FIRST_NAMES} if is_name and any(t not in FIRST_NAMES for t in toks) else set()
    scored = []
    for i, u in enumerate(units):
        if is_name:
            hit = set()
            for t in toks:
                st = _stem(t)
                if re.search(r'\b' + re.escape(t) + r'\b', u) or (st and stem_hit(t, st, u)):
                    hit.add(t)
            if not hit - firsts:
                hit = set()
        else:
            hit = {t for t in toks if t in u.lower()}
        if hit:
            scored.append((-len(hit), 0 if u.startswith('Now:') else 1, i, u))
    scored.sort()
    return [u[:300] for *_, u in scored[:limit]]


def user_message(question, units, everyday_lines):
    """The user turn and whether anything was put next to the question."""
    got = recall_lines(question, units)
    parts = [question]
    if got:
        parts.append("What you recall that bears on this, from your own memory:\n" + '\n'.join('- ' + u for u in got))
    if everyday_lines:
        parts.append("What any man of your people knows of the words and places named:\n"
                     + '\n'.join('- ' + x for x in everyday_lines))
        extra = [u for u in gloss_recall(everyday_lines, units) if u not in got] if not got else []
        if extra:
            parts.append("What you recall of the names in those meanings, from your own memory:\n"
                         + '\n'.join('- ' + u for u in extra))
    if got:
        parts.append("Answer only this question, from what you are given above.")
    elif everyday_lines:
        parts.append("Say what these words or places mean to you and what you recall of them, then stop." if extra
                     else "Say what these words or places mean to you, then stop.")
    else:
        parts.append("Nothing in your memory bears on this.")
    return '\n\n'.join(parts), bool(got or everyday_lines)


def cut(answer, found):
    """When nothing was found, keep only the first sentence if it is a denial."""
    if found:
        return answer
    first = re.split(r'(?<=[.!?])\s+', answer.strip(), maxsplit=1)[0]
    return first if DENIAL.match(first) else answer
