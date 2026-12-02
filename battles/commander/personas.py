"""Persona text sent to the model: the ruler sheet's command lines plus the culture's doctrine."""

import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DOCTRINE_DIR = os.path.join(ROOT, "battles", "doctrines")

MD = {"rom_rome": "rome.md", "rom_carthage": "carthage.md", "rom_macedon": "macedon.md"}
CULTURE = {"rom_rome": "rome", "rom_carthage": "carthage", "rom_macedon": "macedon"}
LEAD = " Doctrine you follow: "
MAX_ADDED = 149  # words


def doctrine(doctrine_dir, fac):
    path = os.path.join(doctrine_dir, "%s.md" % CULTURE[fac])
    body = [l.strip() for l in open(path, encoding="utf-8").read().splitlines() if l.strip() and not l.startswith("#")]
    text = " ".join(body)
    if not text:
        raise SystemExit("doctrine: %s is empty" % path)
    if len((LEAD + text).split()) > MAX_ADDED:
        raise SystemExit("doctrine: %s adds %d words (limit %d)" % (path, len((LEAD + text).split()), MAX_ADDED))
    return text


def persona(rulers_dir, fac, enemy_fac, doctrine_dir=DOCTRINE_DIR, enemy_name=None):
    lines = open(os.path.join(rulers_dir, MD[fac]), encoding="utf-8").read().splitlines()
    first = lines[0]
    who = first[: first.index(". ") + 1] if ". " in first else first
    temp = next(l for l in lines if l.startswith("Temperament"))
    items = []
    for name in ("risk appetite", "stubbornness", "temper"):
        m = re.search(r"\b" + name + r" (\d+) \(([^)]*)\)", temp)
        if not m:
            raise SystemExit("persona: no '%s' item in %s" % (name, MD[fac]))
        items.append("%s %s of 10 (%s)" % (name, m.group(1), m.group(2)))
    lessons = next(l for l in lines if l.startswith("Lessons you drew:"))
    skills = next(l for l in lines if l.startswith("Skills and state:"))
    m = re.search(r"Command experience: ([^.]*\.)", skills)
    if not m:
        raise SystemExit("persona: no 'Command experience' sentence in %s" % MD[fac])
    enemy = enemy_name or MD[enemy_fac].replace(".md", "").capitalize()
    text = (
        "%s Your temperament: %s. %s You know: %s You now command your army in a field battle against %s. "
        "Give the orders this man would give." % (who, "; ".join(items), lessons, m.group(1), enemy)
    )
    return text + LEAD + doctrine(doctrine_dir, fac)
