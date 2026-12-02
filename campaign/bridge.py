"""Reads the game's from_game.log, asks the model for each ruler's decision once a year (war and peace, then the army) and writes orders_t<N>.txt for the game script.

Usage:
  python3 bridge.py run BASE_URL GAME_LOG ORDERS_FILE OUT_DIR MODEL_TAG MODEL_ID
  python3 bridge.py replay RUN_FOLDER [--prompts FILE] [--fake-brain]
Environment: RULERS_JSON, CULTURE_DIR, NAMES_JSON, NAMES_LOC, PROMPTS_JSON, SEA_DIR, GENERATOR_JSONL, RULERS=a,b,c, BUDGET_S, TURN_CAP_S.
"""

import copy, difflib, hashlib, importlib.util, json, os, re, sys, tempfile, threading, time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
BRAIN = os.path.join(ROOT, "brain")
GAME_DATA = os.path.join(ROOT, "game", "data")
GAME_FILES = os.path.join(ROOT, "game", "files")
AXES = ["risk appetite", "patience", "temper", "stubbornness", "loyalty", "friendliness"]
TRAITS = AXES[:4]
REACH_HOPS = 6  # most land regions from a region he holds that still count as reachable
REACH_TILES = 96  # most map tiles from that region's city
TILES_PER_YEAR = 24  # tiles an army moves in one turn (one year)
REACH_YEAR_W = 0.3
REACH_SEA_W = 0.8
STALL_W = 1.0
PEACE_STALE = 0.4
PEACE_NOREACH = 0.5
NEIGHBOURS_MAX = 3
STRAIN_LOSS = 0.3
STRAIN_YEARS = 3
STRAIN_WEAK = 1.0
LIFETIME = 2  # a peace proposal lives for the receiver's next 2 decided turns
TRUCE = 3  # turns of truce after an accepted peace
REFUSAL_CD = 2  # turns before the same offer may be made again after a refusal or an expiry
MAX_ATTEMPTS = 2
WAR_PER_WAR = 0.5
BUDGET_S = float(os.environ.get("BUDGET_S", "150"))
TURN_CAP_S = float(os.environ.get("TURN_CAP_S", "1200"))
TIMEOUT_S = 240.0  # one HTTP call never waits longer than this
SKIP_LIMIT = 2  # at most this many skipped turns in a row per ruler
BREAKER_FAILS = 2  # this many fallbacks in a row ...
BREAKER_TURNS = 3  # ... and the ruler is decided by code alone for this many turns
PARIAH_TURNS = 5
YEARS_PER_TURN = 1.0  # STATE carries no game date, so one turn counts as one year of a ruler's age
PRESS_STUB = 0.5
CONT_W = 0.4
CONT_STUB = 0.4
# Switches for the brain modules; the tests turn them off.
USE_NEWS = True
USE_MEMORY = True
USE_SCRUB = True
PICK_MIN_UNITS = 6  # an army with fewer units is too small to be sent on a take
MAX_HEXES = 60  # a city whose route is longer than this for every army is not offered
FREE_HEXES = 20  # the first turn of a march covers this many hexes
HEXES_PER_TURN = 6  # after that, one more turn for every 6 hexes (the path helper's step)
NUM_PREDICT_SPLIT = 300  # tokens the two-list answer may use
MAX_WARS_LOW_MID, MAX_WARS_HIGH = (2, 3)
AGGRESSION_ORD = {"very_low": -1.0, "low": -0.5, "medium": 0.0, "medium_to_high": 0.4, "high": 0.8, "very_high": 1.2}
AGGRESSION_W = {"rom_rome": AGGRESSION_ORD["high"]}
_AGGRESSION_W0 = dict(AGGRESSION_W)
LOAD = {
    "KEEP": {"patience": 1.0, "risk appetite": -0.5, "stubbornness": 0.5, "temper": -0.3},
    "WAR": {"risk appetite": 1.5, "patience": -1.0, "temper": 0.5, "friendliness": -0.5},
    "PEACE": {"risk appetite": -1.0, "temper": -1.0, "stubbornness": -1.0, "patience": 0.5, "friendliness": 0.5},
    "MARCH": {"risk appetite": 1.0, "patience": -0.5, "stubbornness": 0.5},
    "TAKE": {"risk appetite": 1.2, "patience": -0.8, "temper": 0.5, "friendliness": -0.3},
    "GUARD": {"patience": 0.8, "risk appetite": -0.5, "stubbornness": 0.3, "temper": -0.2},
    "ALLY": {"friendliness": 1.5, "loyalty": 0.5, "risk appetite": -0.3},
    "TRADE": {"friendliness": 1.0, "patience": 0.5, "risk appetite": -0.5},
    "BREAK": {"loyalty": -2.0},
}
LOAD_KEY = {
    "DEFEND": "GUARD",
    "KEEP": "KEEP",
    "WAR": "WAR",
    "PEACE_OFFER": "PEACE",
    "PEACE_ACCEPT": "PEACE",
    "MARCH": "MARCH",
    "TAKE": "TAKE",
    "GUARD": "GUARD",
    "ALLY_OFFER": "ALLY",
    "ALLY_ACCEPT": "ALLY",
    "TRADE_OFFER": "TRADE",
    "TRADE_ACCEPT": "TRADE",
}
AXIS_ADJ = {
    "risk appetite": ("cautious", "bold"),
    "patience": ("impatient", "patient"),
    "temper": ("cool-headed", "quick to anger"),
    "stubbornness": ("quick to change course", "stubborn"),
    "loyalty": ("not bound by oaths", "faithful to your word"),
    "friendliness": ("cold toward others", "warm toward others"),
}
LOAD_WHAT = {
    "KEEP": "keeping things as they are",
    "WAR": "a new war",
    "PEACE": "peace",
    "MARCH": "marching on a city",
    "TAKE": "taking a city by force",
    "GUARD": "standing guard over your own city",
    "ALLY": "an alliance",
    "TRADE": "a trade pact",
    "BREAK": "breaking a treaty",
}
KIND_RANK = {
    "KEEP": 0,
    "DEFEND": 1,
    "GUARD": 1,
    "MARCH": 2,
    "TAKE": 3,
    "PEACE_ACCEPT": 4,
    "PEACE_DECLINE": 5,
    "PEACE_OFFER": 6,
    "ALLY_ACCEPT": 7,
    "ALLY_DECLINE": 8,
    "ALLY_OFFER": 9,
    "TRADE_ACCEPT": 10,
    "TRADE_DECLINE": 11,
    "TRADE_OFFER": 12,
    "WAR": 13,
}
BASE_NAMES = {
    "rom_rome": "Rome",
    "rom_carthage": "Carthage",
    "rom_syracuse": "Syracuse",
    "rom_epirus": "Epirus",
    "rom_athens": "Athens",
    "rom_turdetani": "Turdetani",
    "rom_macedon": "Macedon",
    "rom_sparta": "Sparta",
    "rom_tylis": "Tylis",
}
NAMES_PATHS = [os.environ.get("NAMES_JSON") or os.path.join(GAME_DATA, "names.json")]
NAMES = dict(BASE_NAMES)
NAMES_SOURCE = "fallback"
NAME_FLAGS = set()


def load_names(paths=None):
    global NAMES, NAMES_SOURCE
    NAMES = dict(BASE_NAMES)
    NAMES_SOURCE = "fallback"
    NAME_FLAGS.clear()
    for p in paths or NAMES_PATHS:
        if not p or not os.path.exists(p):
            continue
        try:
            d = json.load(open(p, encoding="utf-8"))
        except (OSError, ValueError):
            continue
        for k in ("factions", "names"):
            if isinstance(d, dict) and isinstance(d.get(k), dict):
                d = d[k]
                break
        if not isinstance(d, dict):
            continue
        got = {}
        for k, v in d.items():
            if isinstance(v, dict):
                v = v.get("name") or v.get("display") or v.get("text")
            if isinstance(k, str) and isinstance(v, str) and v.strip():
                got[k] = v.strip()
        if got:
            NAMES.update(got)
            NAMES_SOURCE = "file:" + p
            return


def is_rebel(key):
    return bool(re.search("(^|_)(rebels?|slave|revolt\\w*|separatists?)(_|$)", key or ""))


def is_uprising(key):
    return bool(key) and (is_rebel(key) or bool(re.search("_(secession|civil_war)$", key)))


def readable(key):
    k = re.sub("^rom_", "", key or "")
    return " ".join((w.capitalize() for w in k.split("_") if w)) or (key or "?")


def name_of(key):
    if not key:
        return None
    if is_rebel(key):
        return "the rebels"
    if key in NAMES:
        return NAMES[key]
    NAME_FLAGS.add(key)
    return readable(key)


def unnamed_keys(keys):
    return sorted((k for k in set(keys) if k and (not is_rebel(k)) and (k not in NAMES)))


load_names()
MEN = {
    "rom_rome": {
        "man": "rome",
        "label": "Rome",
        "war_candidates": ("rom_carthage", "rom_macedon"),
        "bystander": True,
    },
    "rom_carthage": {
        "man": "himilco",
        "label": "Himilco",
        "war_candidates": ("rom_syracuse", "rom_rome", "rom_macedon"),
    },
    "rom_macedon": {
        "man": "macedonian-0297",
        "label": "Nicanor son of Nicanor",
        "war_candidates": ("rom_epirus", "rom_athens", "rom_rome", "rom_carthage"),
    },
    "rom_epirus": {
        "man": "macedonian-0309",
        "label": "Amyntas son of Archias",
        "war_candidates": ("rom_macedon", "rom_rome"),
    },
}
RULERS_DEFAULT = ["rom_rome", "rom_carthage", "rom_macedon"]
RULERS = list(RULERS_DEFAULT)
RULER_SHEETS = {}
RULERS_SOURCE = "placeholder"
PLACEHOLDER_USED = set()
STUB_SHEETS = set()
RULERS_JSON_PATHS = [os.environ.get("RULERS_JSON") or os.path.join(ROOT, "characters", "rulers", "rulers.json")]
PLACEHOLDER_TRAITS = {
    "rom_rome": {"risk appetite": 6, "patience": 5, "temper": 6, "stubbornness": 6, "loyalty": 9, "friendliness": 4},
    "rom_carthage": {
        "risk appetite": 4,
        "patience": 7,
        "temper": 4,
        "stubbornness": 5,
        "loyalty": 5,
        "friendliness": 6,
    },
    "rom_macedon": {"risk appetite": 6, "patience": 4, "temper": 7, "stubbornness": 6, "loyalty": 4, "friendliness": 4},
    "rom_epirus": {"risk appetite": 5, "patience": 5, "temper": 8, "stubbornness": 5, "loyalty": 5, "friendliness": 5},
}
START_FRIENDS = {
    "rom_carthage": ["rom_libya", "rom_nova_carthago"],
    "rom_macedon": ["rom_athens", "rom_sparta"],
    "rom_epirus": [],
    "rom_rome": [],
}
_START_FRIENDS0 = copy.deepcopy(START_FRIENDS)
AUTOPLAY = {"on": False, "player": "rom_rome"}


def apply_seat(folder):
    """Reads the player's faction from game_io/seat.txt."""
    seat = "rom_rome"
    p = os.path.join(folder, "seat.txt")
    if os.path.exists(p):
        with open(p) as f:
            m = re.fullmatch("\\s*([A-Za-z0-9_]+)\\s*", f.readline())
        if m:
            seat = m.group(1)
    AUTOPLAY["player"] = seat
    for F in MEN:
        MEN[F]["bystander"] = F == seat
    return seat


def set_rulers(keys):
    RULERS[:] = list(keys)


RULER_META_FILE = {}


def apply_ruler_meta():
    cul = globals().get("CULTURE_OF")
    if cul is None:
        return
    if "_CULTURE_OF0" in globals():
        cul.clear()
        cul.update(_CULTURE_OF0)
    for F, m in RULER_META_FILE.items():
        if m.get("culture"):
            cul[F] = m["culture"]


def load_rulers_json(paths=None):
    global RULERS_SOURCE
    for p in paths or RULERS_JSON_PATHS:
        if not p or not os.path.exists(p):
            continue
        try:
            d = json.load(open(p, encoding="utf-8"))
        except (OSError, ValueError):
            continue
        order = d.get("order") if isinstance(d, dict) else None
        traits_all = d.get("traits") if isinstance(d, dict) and isinstance(d.get("traits"), dict) else {}
        if isinstance(d, dict) and isinstance(d.get("MEN"), dict):
            d = d["MEN"]
        elif isinstance(d, dict) and isinstance(d.get("rulers"), (dict, list)):
            d = d["rulers"]
        ents = {}
        if isinstance(d, list):
            for e in d:
                if isinstance(e, dict) and e.get("faction"):
                    ents[e["faction"]] = e
        elif isinstance(d, dict):
            ents = {k: v for k, v in d.items() if isinstance(v, dict) and k.startswith(("rom_", "rebel"))}
        if not ents:
            continue
        RULER_SHEETS.clear()
        RULER_META_FILE.clear()
        STUB_SHEETS.clear()
        AGGRESSION_W.clear()
        AGGRESSION_W.update(_AGGRESSION_W0)
        START_FRIENDS.clear()
        START_FRIENDS.update(copy.deepcopy(_START_FRIENDS0))
        prompts = {}
        pp = os.path.join(os.path.dirname(p), "prompts.json")
        if os.path.exists(pp):
            try:
                prompts = json.load(open(pp, encoding="utf-8"))
            except (OSError, ValueError):
                prompts = {}
        for F, e in ents.items():
            m = MEN.setdefault(F, {"man": F, "label": readable(F), "war_candidates": ()})
            m["man"] = e.get("man") or e.get("id") or m["man"]
            m["label"] = e.get("label") or e.get("name") or m["label"]
            if e.get("forename_key"):
                m["forename_key"] = e["forename_key"]
            if e.get("war_candidates") is not None:
                m["war_candidates"] = tuple(e["war_candidates"])
            sheet = e.get("sheet") or e.get("system") or prompts.get(m["man"])
            tr = e.get("traits") if isinstance(e.get("traits"), dict) else traits_all.get(F)
            if not sheet and isinstance(tr, dict):
                sc = lambda v: int(v.get("score", 5)) if isinstance(v, dict) else int(v)
                sheet = f"You are {m['label']}.\n" + "".join((f"- {a}: {sc(tr.get(a, 5))}\n" for a in AXES))
                STUB_SHEETS.add(F)
            if sheet:
                RULER_SHEETS[F] = sheet
            if isinstance(e.get("aggression"), str) and e["aggression"] in AGGRESSION_ORD:
                AGGRESSION_W[F] = AGGRESSION_ORD[e["aggression"]]
            meta = RULER_META_FILE.setdefault(F, {})
            if isinstance(e.get("aggression_w"), (int, float)) and (not isinstance(e.get("aggression_w"), bool)):
                AGGRESSION_W[F] = float(e["aggression_w"])
            if isinstance(e.get("start_friends"), list):
                START_FRIENDS[F] = [str(x) for x in e["start_friends"]]
            if isinstance(e.get("culture"), str) and e["culture"]:
                meta["culture"] = e["culture"]
            for k in ("language", "home_regions", "everyday_regions", "culture_name"):
                if e.get(k):
                    meta[k] = e[k] if isinstance(e[k], str) else [str(x) for x in e[k]]
        keys = [k for k in order or list(ents) if k in MEN]
        apply_ruler_meta()
        if keys:
            set_rulers(keys)
        RULERS_SOURCE = "file:" + p
        return


def placeholder_sheet(F):
    t = PLACEHOLDER_TRAITS.get(F) or {a: 5 for a in AXES}
    return (
        f"You are {MEN[F]['label']}, who rules {name_of(F)}. (default sheet: the real ruler file was not found.)\n"
        + "".join((f"- {a}: {t.get(a, 5)}\n" for a in AXES))
    )


if os.environ.get("RULERS"):
    set_rulers([x for x in os.environ["RULERS"].split(",") if x])
else:
    load_rulers_json()
INSTRUCTION = "Answer in JSON: choice (one option, copied exactly), why (one or two sentences, only facts you were told), message (one sentence to the other ruler if the option sends one, else empty)."
RULES = {
    "risk appetite": {
        "low": "You prefer a safe course to a gamble.",
        "mid": "You weigh a new war against its risks, on its merits.",
        "high": "You would rather gamble on a bold war than wait for a sure peace.",
    },
    "patience": {
        "low": "You hate waiting; a year spent doing nothing galls you.",
        "mid": "You will wait when waiting clearly pays.",
        "high": "You are willing to wait years for a better moment.",
    },
    "temper": {
        "low": "A defeat does not make you want revenge; you judge coolly.",
        "mid": "A defeat stings, but you do not let it decide for you.",
        "high": "When an enemy beats your army, you want to strike back.",
    },
    "stubbornness": {
        "low": "When a choice of yours goes wrong, you drop it at once.",
        "mid": "You give up a course that has failed you twice in a row, or once if it cost you dearly.",
        "high": "Once you have chosen a war, you hold to it.",
    },
    "loyalty": {
        "low": "An oath binds you only while it suits you.",
        "mid": "You keep your word unless it costs you dearly.",
        "high": "You keep your treaties, whatever they cost you.",
    },
    "friendliness": {
        "low": "You trust no other ruler.",
        "mid": "You deal with other rulers on their merits.",
        "high": "You like to have friends among the other rulers.",
    },
}
TRAIT_LINES = {
    (
        "stubbornness",
        "high",
    ): "Once you have chosen a war, you hold to it while it can still be won; a war that drags on for years with no battle, or keeps costing you battles, you will end.",
    (
        "risk appetite",
        "high",
    ): "You would rather gamble on a bold war than wait for a sure peace, but you see no glory in a war you cannot reach or win.",
    (
        "loyalty",
        "high",
    ): "You are slow to break a treaty without cause; a war on someone you have no treaty with is another matter.",
}


def rule_text(axis, band_):
    """The sentence the brief shows for an axis at a band (the reworded TRAIT_LINES line where there is one)."""
    if (axis, band_) in TRAIT_LINES:
        return TRAIT_LINES[axis, band_]
    return RULES[axis][band_]


def trait(system, name):
    a = re.findall("\\b" + re.escape(name) + " (\\d+) \\(", system)
    b = re.findall("(?m)^- " + re.escape(name) + ": (\\d+)\\s*$", system)
    if len(a) + len(b) != 1:
        raise ValueError(f"trait {name!r} found {len(a) + len(b)} times")
    return int((a + b)[0])


def trait_or(system, name, default=5):
    """trait() with a default for a sheet that lacks the axis (loyalty or friendliness on a short sheet)."""
    a = re.findall("\\b" + re.escape(name) + " (\\d+) \\(", system)
    b = re.findall("(?m)^- " + re.escape(name) + ": (\\d+)\\s*$", system)
    if len(a) + len(b) == 0:
        return default
    return trait(system, name)


def band(v):
    return "low" if v <= 3 else "high" if v >= 7 else "mid"


def traits_of(system):
    return {a: trait(system, a) if a in TRAITS else trait_or(system, a) for a in AXES}


def centred(tr):
    return {a: (v - 5) / 5.0 for a, v in tr.items()}


LOADSEQ_RE = re.compile("(?:\\s*\\|)?\\s*\\b(load|seq)=(\\d+)")
METAS = {}


def state_key(text):
    """Sha1 of the STATE text without load= and seq=; the answer cache key."""
    plain = LOADSEQ_RE.sub("", text)
    return hashlib.sha1(" | ".join((p.strip() for p in plain.split("|") if p.strip())).encode("utf-8")).hexdigest()


def parse_meta(line):
    """A STATE_META line as {'kind': 'META', turn, faction, n_game, n_list}, else None."""
    mm = re.search("STATE_META turn=(\\d+) faction=(\\S+)(.*)$", line)
    if not mm:
        return None
    kv = dict(re.findall("(\\w+)=(\\S+)", mm.group(3)))
    num = lambda k: int(kv[k]) if kv.get(k, "").lstrip("-").isdigit() else None
    return {
        "kind": "META",
        "turn": int(mm.group(1)),
        "faction": mm.group(2),
        "n_game": num("n_game"),
        "n_list": num("n_list"),
    }


def parse_other(line):
    """TURN_SKIPPED, RELOAD and APPLY lines of the game log as records, else None."""
    m = re.search("(?:^|\\| )(TURN_SKIPPED|RELOAD|APPLY)\\b ?(.*)$", line)
    if not m:
        return None
    kind, rest = (m.group(1), m.group(2).strip())
    kv = dict(re.findall("(\\w+)=(\\S+)", rest))

    def num(k):
        return int(kv[k]) if k in kv and kv[k].isdigit() else None

    if kind == "TURN_SKIPPED":
        t = re.match("t(\\d+)\\b", rest)
        return {"kind": kind, "turn": int(t.group(1)) if t else None, "load": num("load"), "reason": kv.get("reason")}
    if kind == "RELOAD":
        return {
            "kind": kind,
            "load": num("load"),
            "turn": num("turn"),
            "phase": kv.get("phase"),
            "rollback": num("rollback"),
        }
    a = re.match("(start|done) (\\S+)", rest)
    return {"kind": kind, "stage": a.group(1), "id": a.group(2)} if a else None


def parse_state(line):
    """A STATE, TURN_SKIPPED, RELOAD, APPLY or STATE_META line as a record dict, else None."""
    m = re.search("STATE (.*)$", line)
    if not m:
        return parse_other(line)
    text = m.group(1)
    ls = {k: int(v) for k, v in LOADSEQ_RE.findall(text)}
    text = LOADSEQ_RE.sub("", text)
    st = {
        "kind": "STATE",
        "turn": None,
        "faction": None,
        "at_war": [],
        "events": [],
        "check": "none",
        "friends": [],
        "army": None,
        "armies": [],
        "targets": [],
        "march": None,
        "leader": None,
        "load": ls.get("load", 0),
        "seq": ls.get("seq", 0),
        "key": state_key(m.group(1)),
        "line": line.rstrip("\n"),
    }
    for part in text.split(" | "):
        k, _, v = part.partition("=")
        k, v = (k.strip(), v.strip())
        if k == "turn":
            st["turn"] = int(v) if v.isdigit() else None
        elif k == "faction":
            st["faction"] = v
        elif k == "at_war":
            st["at_war"] = [x for x in v.split(",") if x]
        elif k == "events":
            for e in v.split(";"):
                bits = e.split(":")
                if len(bits) >= 2 and bits[0]:
                    st["events"].append({"kind": bits[0], "key": bits[1], "detail": bits[2] if len(bits) > 2 else "?"})
        elif k == "check":
            st["check"] = v
        elif k == "friends":
            st["friends"] = [x for x in v.split(",") if x]
        elif k == "army":
            st["army"] = None if v in ("", "none") else v
        elif k == "armies":
            for part in v.split(";"):
                mm = re.fullmatch("\\s*(\\d+):(\\d+)@(-?\\d+),(-?\\d+)\\s*", part)
                if mm:
                    st["armies"].append(
                        {
                            "cqi": int(mm.group(1)),
                            "units": int(mm.group(2)),
                            "x": int(mm.group(3)),
                            "y": int(mm.group(4)),
                        }
                    )
        elif k == "targets":
            for t in v.split(","):
                bits = t.split(":")
                if len(bits) == 3 and bits[0]:
                    st["targets"].append({"region": bits[0], "owner": bits[1], "dist": bits[2]})
        elif k == "march":
            st["march"] = None if v in ("", "none") else v
        elif k == "leader":
            st["leader"] = None if v in ("", "?", "none") else v
    if st["turn"] is None or st["faction"] not in MEN:
        return None
    return st


REGION_NAMES = {}
ESF_DIRS = [GAME_DATA]
WORLD = {"owners": {}, "adj": {}, "capitals": {}, "names": {}, "source": None, "pos": {}}


def load_world(dirs=None):
    """owners.json (region -> owner at the start, capitals) and adjacency.json (region -> neighbours, land and sea)."""
    WORLD.update(owners={}, adj={}, capitals={}, names={}, source=None, pos={})
    for d in dirs or ESF_DIRS:
        po, pa = (os.path.join(d, "owners.json"), os.path.join(d, "adjacency.json"))
        if os.path.exists(po) and os.path.exists(pa):
            try:
                o, a = (json.load(open(po, encoding="utf-8")), json.load(open(pa, encoding="utf-8")))
                WORLD["owners"] = dict(o["owners"])
                WORLD["adj"] = {k: list(v) for k, v in a["adjacency"].items()}
                WORLD["capitals"] = {k: v.get("capital_region") for k, v in (o.get("capitals") or {}).items()}
                WORLD["source"] = os.path.abspath(d)
                pp = os.path.join(d, "positions.json")
                if os.path.exists(pp):
                    try:
                        WORLD["pos"] = {
                            k: tuple(v["settlement_logical"])
                            for k, v in json.load(open(pp, encoding="utf-8"))["regions"].items()
                            if isinstance(v, dict) and v.get("settlement_logical")
                        }
                    except (OSError, ValueError, KeyError, TypeError):
                        WORLD["pos"] = {}
            except (OSError, ValueError, KeyError, AttributeError):
                WORLD.update(owners={}, adj={}, capitals={}, source=None)
                continue
            break
    pr = os.path.join(GAME_DATA, "regions.json")
    if os.path.exists(pr):
        try:
            land = json.load(open(pr, encoding="utf-8")).get("land") or {}
            WORLD["names"] = {k: v["name"] for k, v in land.items() if isinstance(v, dict) and v.get("name")}
        except (OSError, ValueError):
            pass
    return WORLD["source"]


def region_name(r):
    return REGION_NAMES.get(r) or WORLD["names"].get(r)


def owner_view(diplo=None):
    """Region -> owner: the start map updated by the STATE lines (diplo.owners)."""
    v = dict(WORLD["owners"])
    if diplo is not None:
        v.update(diplo.owners)
    return v


def world_lines(st, diplo=None):
    """Map facts in words for one ruler, from the start map updated by the STATE lines."""
    if not WORLD["owners"]:
        return []
    F = st["faction"]
    view = owner_view(diplo)
    gone = set(diplo.fallen) if diplo is not None else set()
    mine = sorted((r for r, o in view.items() if o == F))
    if not mine:
        return []
    adj = WORLD["adj"]

    def land_nb(r):
        return [n for n in adj.get(r, []) if n in view]

    out = []
    held = [region_name(r) for r in mine if region_name(r)]
    cap = WORLD["capitals"].get(F)
    if cap in mine and region_name(cap):
        held = [region_name(cap)] + [x for x in held if x != region_name(cap)]
    if held:
        out.append(f"{name_of(F)} holds {', '.join(held[:5])}" + (" and other lands." if len(held) > 5 else "."))
    near = {}
    for r in mine:
        for n in land_nb(r):
            if view[n] != F and view[n] not in gone and name_of(view[n]) and region_name(n):
                near.setdefault(view[n], set()).add(region_name(n))
    for o, regs in sorted(near.items(), key=lambda kv: (-len(kv[1]), name_of(kv[0])))[:4]:
        regs = sorted(regs)
        out.append(f"{name_of(o)} holds {', '.join(regs[:3])} next to your lands.")
    touch = []
    live = [x for x in RULERS if x not in gone]
    for i, a in enumerate(live):
        for b2 in live[i + 1 :]:
            ra = [r for r, o in view.items() if o == a]
            border = any((view.get(n) == b2 for r in ra for n in land_nb(r)))
            touch.append((a, b2, border))
    if len(live) > 1:
        yes = [f"{name_of(a)} and {name_of(b2)}" for a, b2, t in touch if t]
        no = [f"{name_of(a)} and {name_of(b2)}" for a, b2, t in touch if not t]
        if yes:
            out.append("By land the lands of these rulers touch: " + "; ".join(yes) + ".")
        if no:
            out.append("By land the lands of these rulers do not touch: " + "; ".join(no) + ".")
    if out:
        out.insert(
            0,
            "What you know of the lands around you (as they stood when the campaign began, changed only by what you have been told since):",
        )
    return out


load_world()
BRAIN_DIRS = [BRAIN]
BRAIN_LOADED, BRAIN_ERR = ({}, {})


def brain_mod(name):
    """Imports brain/<name>.py by file path."""
    if name in BRAIN_LOADED:
        return BRAIN_LOADED[name]
    mod = None
    for d in BRAIN_DIRS:
        path = os.path.join(d, name + ".py")
        if os.path.exists(path):
            try:
                spec = importlib.util.spec_from_file_location("brain_" + name, path)
                mod = importlib.util.module_from_spec(spec)
                spec.loader.exec_module(mod)
            except Exception as e:
                mod, BRAIN_ERR[name] = (None, f"{type(e).__name__}: {e}"[:160])
            break
    else:
        BRAIN_ERR[name] = "not found"
    BRAIN_LOADED[name] = mod
    return mod


def hops_dist(a, b):
    """Map steps between two regions (breadth-first over adjacency.json), None if either is unknown."""
    adj = WORLD["adj"]
    if a is None or b is None or a not in adj or (b not in adj):
        return None
    if a == b:
        return 0
    seen, frontier, d = ({a}, [a], 0)
    while frontier and d < 12:
        d += 1
        nxt = []
        for r in frontier:
            for n in adj.get(r, []):
                if n == b:
                    return d
                if n not in seen:
                    seen.add(n)
                    nxt.append(n)
        frontier = nxt
    return None


def is_sea_region(r):
    return (r or "").startswith("rom_sea_")


def reach_of(F, region, diplo=None):
    """('land', years) | ('sea', None) | ('far', years or None) | (None, None) when the map is not known."""
    import heapq

    adj, pos = (WORLD["adj"], WORLD.get("pos") or {})
    if not adj or region not in adj:
        return (None, None)
    view = owner_view(diplo)
    mine = [r for r, o in view.items() if o == F and r in adj]
    if not mine:
        return (None, None)

    def step(a, b):
        if a in pos and b in pos:
            return max(abs(pos[a][0] - pos[b][0]), abs(pos[a][1] - pos[b][1]))
        return TILES_PER_YEAR

    best = {r: (0, 0) for r in mine}
    heap = [(0, 0, r) for r in mine]
    while heap:
        d, h, r = heapq.heappop(heap)
        if best.get(r, (1000000000.0,))[0] < d or h >= REACH_HOPS:
            continue
        for n in adj.get(r, []):
            if is_sea_region(n):
                continue
            nd = d + step(r, n)
            if nd < best.get(n, (1000000000.0,))[0]:
                best[n] = (nd, h + 1)
                heapq.heappush(heap, (nd, h + 1, n))
    far_years = None
    if region in best:
        tiles = best[region][0]
        if tiles <= REACH_TILES:
            return ("land", max(1, -(-tiles // TILES_PER_YEAR)))
        far_years = -(-tiles // TILES_PER_YEAR)
    seas_t = {n for n in adj.get(region, []) if is_sea_region(n)}
    seas_m = {n for r in mine for n in adj.get(r, []) if is_sea_region(n)}
    seas_m |= {n for s in seas_m for n in adj.get(s, []) if is_sea_region(n)}
    if seas_t & seas_m:
        return ("sea", None)
    return ("far", far_years)


def reach_text(cls, years):
    if cls == "land":
        tail = "s'" if years != 1 else "'s"
        return f" (about {NUMBER_WORDS.get(years, str(years))} year{tail} march)"
    if cls == "sea":
        return " (across the sea: your generals must find ships)"
    return ""


def neighbours_of(F, diplo=None):
    """Factions holding a land region next to one of the ruler's, most shared borders first (rebels and destroyed factions left out)."""
    adj = WORLD["adj"]
    view = owner_view(diplo)
    gone = set(diplo.fallen) | set(diplo.gone) if diplo is not None else set()
    n = {}
    for r, o in view.items():
        if o != F:
            continue
        for x in adj.get(r, []):
            ox = view.get(x)
            if ox and ox != F and (not is_sea_region(x)) and (not is_rebel(ox)) and (ox not in gone) and name_of(ox):
                n[ox] = n.get(ox, 0) + 1
    return [k for k, _ in sorted(n.items(), key=lambda kv: (-kv[1], kv[0]))]


def aim_city(F, enemy, diplo=None):
    """The city of ENEMY the ruler can reach soonest, land first (fewest years), then sea; (region, class, years) or None."""
    best = None
    for r, o in owner_view(diplo).items():
        if o != enemy or not region_name(r):
            continue
        rc, ry = reach_of(F, r, diplo)
        if rc not in ("land", "sea"):
            continue
        key = (0 if rc == "land" else 1, ry or 99, r)
        if best is None or key < best[0]:
            best = (key, (r, rc, ry))
    return best[1] if best else None


def brain_state(diplo):
    return diplo.misc.setdefault("mind", {"reports": [], "seen": [], "told": {}})


def battle_importance(rec):
    """3 if either side is one of the rulers, else news.py's default 2."""
    return 3 if any((a in RULERS for a in rec.get("pair", []))) else 2


def news_region(F):
    """The ruler's capital, else the first region of home_regions; None if neither."""
    cap = WORLD["capitals"].get(F)
    if cap:
        return cap
    hr = (RULER_META_FILE.get(F) or {}).get("home_regions") or []
    return hr[0] if hr else None


def brain_news(st, F, diplo):
    """Battle news for ruler F from news.py: by distance, with delays and hedges."""
    news = brain_mod("news") if USE_NEWS else None
    if news is None or diplo is None:
        return []
    mi = brain_state(diplo)
    for G, s in sorted(diplo.cur.items()):
        tag = f"{s['turn']}.{G}"
        if tag in mi["seen"]:
            continue
        mi["seen"].append(tag)
        s2 = dict(
            s,
            events=[
                (
                    dict(e, region=e["detail"])
                    if e["kind"] in ("battle_won", "battle_lost") and e.get("detail") in WORLD["adj"]
                    else e
                )
                for e in s["events"]
            ],
        )
        mi["reports"] += news.reports_from_state(s2)
    turn = st["turn"]
    events = [news.battle_event(r, importance=battle_importance(r)) for r in news.battle_records(mi["reports"])]
    events = [e for e in events if F not in e["actors"]]
    told = mi.setdefault("told", {}).setdefault(F, {})
    known = lambda a: bool(a) and a != "?" and (a in NAMES or is_rebel(a))
    evs = [
        dict(
            e,
            actors=[name_of(a) for a in e["actors"]],
            winner=name_of(e["winner"]) if e.get("winner") else e.get("winner"),
            region=e.get("region") if region_name(e.get("region")) else None,
        )
        for e in events
        if all((known(a) for a in e["actors"]))
    ]
    pool = sorted({name_of(k) for k in RULERS if name_of(k)} | {a for e in evs for a in e["actors"]})
    ruler = {"id": F, "faction": name_of(F), "region": news_region(F)}
    items = news.news_for(ruler, evs, turn, hops_dist, pool, REGION_NAMES or WORLD["names"], {})
    out = []
    for it in items:
        if told.get(it["eid"], turn) != turn or "rom_" in it["text"]:
            continue
        if len(out) >= 3:
            break
        told[it["eid"]] = turn
        out.append(news_caps(it["text"], pool))
    return out[:3]


def news_caps(text, names):
    """Capitalizes a name that starts the line after news.py lowercased it."""
    i = text.find("that ")
    if i < 0:
        return text
    rest = text[i + 5 :]
    for n in sorted((x for x in names if x and x[0].isupper()), key=len, reverse=True):
        if rest.startswith(n[0].lower() + n[1:]):
            return text[: i + 5] + n + rest[len(n) :]
    return text


def brain_memory(F, rec, st):
    """Memory lines for the "what you remember" section."""
    mem_mod = brain_mod("memory") if USE_MEMORY else None
    if mem_mod is None:
        return []
    mem = getattr(rec, "brain_mem", None)
    if mem is None:
        mem = rec.brain_mem = mem_mod.new_memory()
    turn = st["turn"]
    mem_mod.ingest_record_entries(mem, rec.entries)
    due = mem_mod.reflection_due(mem)
    tr, age0 = (getattr(rec, "sheet_traits", None), getattr(rec, "sheet_age", None))
    if due and tr and (age0 is not None):
        age = age0 + (turn - 1) * YEARS_PER_TURN
        rows = mem_mod.reflect(mem, F, turn, {"stubbornness": tr["stubbornness"], "patience": tr["patience"]}, age)
        REFLECT_LOG.append(
            {
                "event": "reflect",
                "turn": turn,
                "faction": F,
                "due": due,
                "age": age,
                "rows": rows,
            }
        )
    mem_mod.summarise(mem, turn)
    mem_mod.prune(mem, turn)
    lines = mem_mod.brief_lines(mem, turn, name_of)
    out = []
    for l in lines:
        l2 = re.sub(
            "\\brom_[a-z0-9_]+",
            lambda m: NAMES.get(m.group(0)) or ("the rebels" if is_rebel(m.group(0)) else m.group(0)),
            l,
        )
        if "rom_" in l2 or re.search("(?:^|\\s)\\?(?=[\\s.,;:]|$)", l2):
            continue
        out.append(l2)
    return out


def own_name_set(*names):
    """Lower-case names: each name and each word of it, punctuation stripped."""
    out = set()
    for n in names:
        if n:
            out.add(str(n).lower())
            out |= {w.strip(",.;:()").lower() for w in str(n).replace("_", " ").split() if w.strip(",.;:()")}
    return out


def ruler_own_names(F):
    """The active ruler's own names, lower case: label and each word of it, punctuation stripped."""
    lab = (MEN.get(F) or {}).get("label") or ""
    meta = RULER_META_FILE.get(F) or {}
    return own_name_set(lab, NAMES.get(F), CULTURE_OF.get(F), meta.get("culture_name"))


def banned_hits(text, F, told=None):
    """Banned-word hits of a text (scrub.py's list) as [(sentence, term)]."""
    sc = brain_mod("scrub") if USE_SCRUB else None
    if sc is None or not text:
        return []
    if "terms" not in BRAIN_ERR_CACHE:
        BRAIN_ERR_CACHE["terms"] = sc.build_terms()
    hit = sc.find_hits(text, sc._compile(BRAIN_ERR_CACHE["terms"]))
    if F:
        own = ruler_own_names(F)
        hit = [(sent, t) for sent, t in hit if t.lower() not in own]
    if told:
        low = told.lower()
        hit = [(sent, t) for sent, t in hit if not re.search("(?<![\\w])" + re.escape(t.lower()) + "(?![\\w])", low)]
    return hit


def history_check(F, why, message, ctx):
    """scrub.py check of a ruler's words for knowledge of later history; returns a correction or None."""
    sc = brain_mod("scrub") if USE_SCRUB else None
    if sc is None:
        return None
    for text in (why, message):
        if text:
            hit = banned_hits(text, F, (ctx or {}).get("brief"))
            if hit:
                return "do not speak of " + ", ".join(sorted({t for _, t in hit})) + "; he does not know it"
    if why:
        own = [name_of(F), MEN[F]["label"]] + MEN[F]["label"].split()
        meta = RULER_META_FILE.get(F) or {}
        own += [w.strip(",.;:()") for w in MEN[F]["label"].split()] + [
            x for x in (NAMES.get(F), CULTURE_OF.get(F), meta.get("culture_name")) if x
        ]
        own += sorted(ruler_own_names(F))
        probs = sc.check_why(
            why,
            (ctx or {}).get("brief", "") + "\n" + (ctx or {}).get("sheet", ""),
            universe=[n for n in NAMES.values() if n],
            own_names=own,
        )
        if probs:
            return probs[0]["detail"] or probs[0]["text"]
    return None


BRAIN_ERR_CACHE = {}
REFLECT_LOG = []


def gone_concerns(st, k):
    """A destroyed faction is reported to a ruler only if the ruler could fight it, was at war with it, or it is a ruler."""
    F = st["faction"]
    return bool(name_of(k)) and (
        k in RULERS
        or k in MEN.get(F, {}).get("war_candidates", ())
        or k in st["at_war"]
        or any((e["kind"] == "war_ended" and e.get("key") == k for e in st["events"]))
    )


def news_lines(st):
    F = name_of(st["faction"])
    out = []
    gone_now = {e["key"] for e in st["events"] if e["kind"] == "faction_gone"}
    for e in st["events"]:
        place = region_name(e["detail"])
        where = f" near {place}" if place else ""
        against = f" against {name_of(e['key'])}" if name_of(e["key"]) and (not e["key"] == "?") else ""
        if e["kind"] == "battle_won":
            out.append(f"{F}'s army won a battle{against}{where}.")
        elif e["kind"] == "battle_lost":
            out.append(f"{F}'s army lost a battle{against}{where}.")
        elif e["kind"] == "war_declared" and name_of(e["key"]):
            out.append(f"{F} went to war with {name_of(e['key'])}.")
        elif e["kind"] == "peace_signed" and name_of(e["key"]):
            out.append(f"{F} made peace with {name_of(e['key'])}.")
        elif e["kind"] == "war_begun":
            out.append(f"{F} is now at war with {name_of(e['key']) or 'another people'}.")
        elif e["kind"] == "city_taken" and region_name(e["key"]):
            out.append(f"{F}'s army took {region_name(e['key'])}.")
        elif e["kind"] == "war_ended" and e["key"] in gone_now and name_of(e["key"]):
            continue
        elif e["kind"] == "war_ended":
            out.append(
                f"The war with {name_of(e['key'])} has ended."
                if name_of(e["key"])
                else "A war with another people has ended."
            )
        elif e["kind"] == "faction_gone" and gone_concerns(st, e["key"]):
            was = e["key"] in st["at_war"] or any(
                (x["kind"] == "war_ended" and x.get("key") == e["key"] for x in st["events"])
            )
            out.append(
                f"{name_of(e['key'])} has been destroyed: they hold no city and have no army left."
                + (" Your war with them is over." if was else "")
            )
        elif e["kind"] == "faction_back" and gone_concerns(st, e["key"]):
            out.append(f"{name_of(e['key'])} has risen again: they hold a city or have an army once more.")
        elif e["kind"] == "war_failed" and name_of(e["key"]):
            out.append(f"{F}'s declaration of war on {name_of(e['key'])} had no effect: there is no war with them.")
        elif (
            e["kind"] in ("order_no_move", "order_refused") and e.get("detail") == "army_gone" and region_name(e["key"])
        ):
            out.append(
                f"The army you named for {region_name(e['key'])} is gone, so no army was sent there. Your other armies stay as they were."
            )
        elif e["kind"] == "order_no_move" and e.get("detail") == "army_weak" and region_name(e["key"]):
            out.append(
                f"Your army sent against {region_name(e['key'])} was too small to attack: the enemy force nearest the city was more than twice its size, so your generals held back. They now move that army as they judge best."
            )
        elif e["kind"] == "crossing_failed" and region_name(e["key"]):
            if e.get("detail") == "army_gone":
                out.append(f"Your army that was crossing to {region_name(e['key'])} is gone; it never landed.")
            else:
                out.append(
                    f"Your army's crossing to {region_name(e['key'])} was given up before it landed; your generals now move that army as they judge best."
                )
        elif e["kind"] == "order_no_move" and region_name(e["key"]):
            out.append(
                f"Your army could not move against {region_name(e['key'])} this year; your generals now move it as they judge best."
            )
        elif e["kind"] == "aim_stalled" and region_name(e["key"]):
            out.append(
                f"Your army has got no closer to {region_name(e['key'])} for two years; your generals now move it as they judge best."
            )
        elif e["kind"] in ("order_refused", "order_cancelled", "order_moved") and region_name(e["key"]):
            where2 = region_name(e["key"])
            out.append(
                {
                    "order_refused": f"Your order concerning {where2} could not be carried out.",
                    "order_cancelled": f"Your order concerning {where2} was called off.",
                    "order_moved": f"Your army has moved on {where2}.",
                }[e["kind"]]
            )
    return out


NUMBER_WORDS = {1: "one", 2: "two", 3: "three", 4: "four", 5: "five"}


def war_check(st):
    c = st.get("check")
    if c == "ok":
        return ("ok", 0)
    if c == "gone":
        return ("gone", 0)
    if c == "mismatch":
        meta = METAS.get((st["turn"], st["faction"]))
        extra = 1
        if meta and meta.get("n_game") is not None and (meta.get("n_list") is not None):
            extra = meta["n_game"] - meta["n_list"]
        if extra == 1:
            return ("ok_extra", 1)
        return ("mismatch", max(extra, 0))
    return ("unknown", 0)


def wars_sentence(st, extra=0):
    F = name_of(st["faction"])
    named = [name_of(k) for k in st["at_war"] if name_of(k)]
    word = NUMBER_WORDS.get(extra, str(extra))
    if named:
        text = named[0] if len(named) == 1 else ", ".join(named[:-1]) + " and " + named[-1]
        if extra:
            text += f", and with {word} other {('people' if extra == 1 else 'peoples')} you have no name for"
    elif extra:
        text = f"{word} {('people' if extra == 1 else 'peoples')} you have no name for"
    else:
        text = "no one"
    return f"{F} is at war with {text}."


def army_units(st):
    """Unit count of the main army in a STATE line ('12@100,100' -> 12), or None."""
    m = re.match("\\s*(\\d+)@", st.get("army") or "")
    return int(m.group(1)) if m else None


class Record:
    def __init__(self):
        self.entries = []
        self.pending = None
        self.first_units = None

    def note_state(self, st):
        """Adds what the game reported since the last good STATE line (the year that just ended)."""
        year = st["turn"] - 1
        if self.first_units is None and army_units(st) is not None:
            self.first_units = army_units(st)
        if self.pending:
            t, kind, key, text = self.pending
            if kind in ("war", "peace"):
                done = any(
                    (
                        e["kind"] == ("war_declared" if kind == "war" else "peace_signed") and e["key"] == key
                        for e in st["events"]
                    )
                )
                self.entries.append(
                    {
                        "turn": t,
                        "kind": "carried" if done else "not_carried",
                        "key": key,
                        "text": f'"{text}" ' + ("It was carried out." if done else "It was not carried out."),
                    }
                )
            self.pending = None
        for e in st["events"]:
            if (
                e["kind"] in ("battle_won", "battle_lost", "war_begun", "war_ended")
                and name_of(e["key"])
                and (not e["key"] == "?")
            ):
                self.entries.append({"turn": year, "kind": e["kind"], "key": e["key"], "text": None})

    def note_choice(self, turn, text, kind="keep", key=None):
        """Kind 'war' and 'peace' (a direct peace with a faction the game runs) are checked against the next STATE's news; everything else is only logged."""
        self.entries.append({"turn": turn, "kind": "choice", "key": key, "text": text})
        if kind in ("war", "peace"):
            self.pending = (turn, kind, key, text)

    def note_diplo(self, turn, key, text):
        self.entries.append({"turn": turn, "kind": "diplo", "key": key, "text": text})

    def quiet_years(self, turn):
        """Years running, up to last year, the ruler chose to keep course."""
        by_turn = {e["turn"]: e["text"] for e in self.entries if e["kind"] == "choice"}
        n, t = (0, turn - 1)
        while t in by_turn and by_turn[t].startswith(("Keep", "Guard", "No new war")):
            if any((w in by_turn[t] for w in (" March your army", " Press on against", " Take "))):
                break
            n, t = (n + 1, t - 1)
        return n

    def lost_this_year(self, key, turn):
        return any((e["kind"] == "battle_lost" and e["key"] == key and (e["turn"] == turn - 1) for e in self.entries))

    def his_war_on(self, key):
        """Turn of the ruler's latest carried-out war declaration on key, or None."""
        ts = [
            e["turn"]
            for e in self.entries
            if e["kind"] == "carried" and e["key"] == key and e["text"].startswith('"Declare war')
        ]
        return max(ts) if ts else None

    def losses_recent(self, turn, years=None):
        """Battles the ruler's armies lost (to any enemy) in the last `years` years before this turn."""
        years = STRAIN_YEARS if years is None else years
        return sum((1 for e in self.entries if e["kind"] == "battle_lost" and turn - 1 - years < e["turn"] <= turn - 1))

    def losses_in_a_row(self, key):
        n = 0
        for e in reversed([e for e in self.entries if e["key"] == key and e["kind"] in ("battle_won", "battle_lost")]):
            if e["kind"] == "battle_lost":
                n += 1
            else:
                break
        return n

    def lines(self, turn, F):
        dated = []

        def ago(t):
            k = turn - t
            return "This year" if k == 0 else "Last year" if k == 1 else f"{k} years ago"

        for e in self.entries:
            if e["kind"] in ("choice", "carried", "not_carried", "diplo", "succession") or e["turn"] >= turn - 1:
                continue
            if e.get("key") == "?":
                continue
            n = name_of(e["key"])
            words = {
                "battle_won": f"{F}'s army won a battle against {n}.",
                "battle_lost": f"{F}'s army lost a battle against {n}.",
                "war_begun": f"{F} found itself at war with {n}.",
                "war_ended": f"The war with {n} ended.",
            }[e["kind"]]
            dated.append((e["turn"] + 1, 0, f"{ago(e['turn'] + 1)}: {words}"))
        choices = [e for e in self.entries if e["kind"] == "choice"]
        for c in choices[-3:]:
            res = next(
                (
                    e["text"].split('" ', 1)[1]
                    for e in self.entries
                    if e["kind"] in ("carried", "not_carried") and e["turn"] == c["turn"]
                ),
                "",
            )
            what = "to keep things as they were." if c["text"].startswith("Keep") else c["text"]
            dated.append((c["turn"], 1, f"{ago(c['turn'])} you chose: {what}" + (f" {res}" if res else "")))
        for e in [e for e in self.entries if e["kind"] == "succession"][-1:]:
            dated.append((e["turn"], 3, e["text"]))
        for e in [e for e in self.entries if e["kind"] == "diplo"][-3:]:
            dated.append((e["turn"], 2, f"{ago(e['turn'])}: {e['text']}"))
        out = [t for _, _, t in sorted(dated)]
        tally = {}
        for e in self.entries:
            if e["kind"] in ("battle_won", "battle_lost") and (not e.get("key") == "?"):
                w, l = tally.get(e["key"], (0, 0))
                tally[e["key"]] = (w + 1, l) if e["kind"] == "battle_won" else (w, l + 1)
        for k, (w, l) in sorted(tally.items(), key=lambda x: name_of(x[0])):
            out.append(f"Against {name_of(k)} so far: {w} battle{('s' if w != 1 else '')} won, {l} lost.")
            row = self.losses_in_a_row(k)
            if row >= 2:
                out.append(f"Your army has now lost to {name_of(k)} {NUMBER_WORDS.get(row, str(row))} times in a row.")
        return out


def pair_key(a, b):
    return "|".join(sorted((a, b)))


class Diplo:
    def __init__(self):
        self.proposals = []
        self.next_id = 1
        self.rel = {}
        self.truce_until = {}
        self.treaties = {}
        self.refused_until = {}
        self.breaks = []
        self.pariah_until = {}
        self.war_seen = {}
        self.done = []
        self.started = []
        self.misc = {"skips": {}, "asked": {}, "wake_next": {}, "fails": {}, "code_only_until": {}, "last_msg": {}}
        self.notes = []
        self.events = []
        self.fallen = []
        self.world_news = []
        self.owners = {}
        self.cur = {}
        self.gone = []

    def to_json(self):
        d = {k: v for k, v in self.__dict__.items() if k not in ("cur", "events")}
        return json.loads(json.dumps(d))

    @classmethod
    def from_json(cls, d):
        o = cls()
        for k, v in (d or {}).items():
            if k in o.__dict__ and k not in ("cur", "events"):
                setattr(o, k, v)
        return o

    def get_rel(self, a, b):
        return self.rel.get(f"{a}>{b}", 0.0)

    def add_rel(self, a, b, x):
        self.rel[f"{a}>{b}"] = max(-100.0, min(100.0, self.get_rel(a, b) + x))

    def decay(self, F, c_stub):
        """Once per decision: relations of F toward others decay 20% (10% if flexible, 30% if stubborn)."""
        f = 0.3 if c_stub >= 0.4 else 0.1 if c_stub <= -0.4 else 0.2
        for k in list(self.rel):
            if k.startswith(F + ">"):
                self.rel[k] = round(self.rel[k] * (1 - f), 3)

    def open_for(self, F):
        return sorted([p for p in self.proposals if p["status"] == "open" and p["to"] == F], key=lambda p: p["id_n"])

    def open_between(self, frm, to, typ):
        return [
            p
            for p in self.proposals
            if p["status"] == "open" and p["frm"] == frm and (p["to"] == to) and (p["type"] == typ)
        ]

    def get(self, pid):
        return next((p for p in self.proposals if p["id"] == pid), None)

    def truce_left(self, a, b, turn):
        return max(0, self.truce_until.get(pair_key(a, b), 0) - turn + 1)

    def treaty(self, a, b, turn):
        """The kind of treaty in force between a and b: 'truce', the treaty type, or None."""
        if pair_key(a, b) in self.treaties:
            return self.treaties[pair_key(a, b)]["type"]
        return "truce" if self.truce_left(a, b, turn) > 0 else None

    def cooldown_left(self, typ, a, b, turn):
        return max(0, self.refused_until.get(f"{typ}|{a}>{b}", 0) - turn)

    def war_turns(self, a, b, turn):
        f = self.war_seen.get(pair_key(a, b))
        return 0 if f is None else turn - f

    def legal_offer(self, typ, a, b, turn, st):
        if a == b or b not in RULERS or a not in RULERS:
            return "proposals exist only between the rulers"
        if typ == "peace":
            if b not in st["at_war"]:
                return "not at war"
            if self.war_turns(a, b, turn) < 1:
                return "the war began this turn"
        elif typ in ("trade", "alliance"):
            if b in st["at_war"]:
                return "at war"
            if pair_key(a, b) in self.treaties and self.treaties[pair_key(a, b)]["type"] == typ:
                return "already in force"
        if self.open_between(a, b, typ):
            return "an offer is already open"
        if self.cooldown_left(typ, a, b, turn) > 0:
            return "refused recently"
        return None

    def legal_war(self, a, b, turn, st, c):
        if b in st["at_war"]:
            return "already at war"
        if b in st.get("friends", []) + START_FRIENDS.get(a, []):
            return f"{name_of(b)} is a friend or client"
        if AUTOPLAY["on"] and b == AUTOPLAY["player"]:
            return "the player takes no part in wars during autoplay"
        risk = round(c.get("risk appetite", 0) * 5 + 5)
        active = [k for k in st["at_war"] if not is_uprising(k)]
        if len(active) >= (MAX_WARS_LOW_MID if risk <= 6 else MAX_WARS_HIGH):
            return f"too many wars already ({len(active)}) for his nerve"
        t = self.treaty(a, b, turn)
        if t:
            if c.get("loyalty", 0) > -0.6:
                return f"a {t} holds with {name_of(b)}"
        return None

    def propose(self, typ, frm, to, turn, message="", why=""):
        """Returns (proposal or None, reason)."""
        why_not = self.legal_offer(typ, frm, to, turn, self.cur.get(frm) or {"at_war": [], "friends": []})
        if why_not:
            return (None, why_not)
        p = {
            "id": f"pr{self.next_id}",
            "id_n": self.next_id,
            "type": typ,
            "frm": frm,
            "to": to,
            "turn_made": turn,
            "seen": 0,
            "status": "open",
            "answered_turn": None,
            "answered_by": None,
            "message": message[:160],
            "why_private": why,
            "reason": None,
        }
        self.next_id += 1
        self.proposals.append(p)
        self.events.append({"event": "proposal", "turn": turn, "id": p["id"], "from": frm, "to": to, "kind": typ})
        if len(self.open_for(to)) > 2:
            self._close(p, "declined", "code", turn, "busy")
            self.events.append(
                {
                    "event": "answer",
                    "turn": turn,
                    "proposal": p["id"],
                    "by": to,
                    "answer": "declined",
                    "decided_by": "code",
                }
            )
            self.notes.append([frm, turn, to, f"{name_of(to)} was too busy to take up your offer of {typ}."])
        return (p, None)

    def _close(self, p, status, by, turn, reason=None):
        p["status"], p["answered_by"], p["answered_turn"], p["reason"] = (status, by, turn, reason)

    def answer(self, pid, accepted, by, turn):
        p = self.get(pid)
        if p is None or p["status"] != "open":
            return None
        self._close(p, "accepted" if accepted else "declined", by, turn)
        self.events.append(
            {
                "event": "answer",
                "turn": turn,
                "proposal": p["id"],
                "by": p["to"],
                "answer": "accepted" if accepted else "declined",
                "decided_by": by if by in ("model", "forced") else "code",
            }
        )
        a, b = (p["frm"], p["to"])
        if accepted:
            if p["type"] == "peace":
                self.truce_until[pair_key(a, b)] = turn + TRUCE
                self.war_seen.pop(pair_key(a, b), None)
                for q in self.proposals:
                    if (
                        q is not p
                        and q["status"] == "open"
                        and (q["type"] == "peace")
                        and ({q["frm"], q["to"]} == {a, b})
                    ):
                        self._close(q, "withdrawn", "code", turn, "peace made")
                        self.events.append(
                            {
                                "event": "answer",
                                "turn": turn,
                                "proposal": q["id"],
                                "by": q["to"],
                                "answer": "withdrawn",
                                "decided_by": "code",
                            }
                        )
            else:
                self.treaties[pair_key(a, b)] = {"type": p["type"], "since": turn}
            self.add_rel(b, a, 15)
            self.add_rel(a, b, 25)
            self.notes.append([a, turn, b, f"{name_of(b)} accepted your offer of {p['type']}."])
        else:
            self.refused_until[f"{p['type']}|{a}>{b}"] = turn + REFUSAL_CD
            self.add_rel(a, b, -5)
            self.notes.append([a, turn, b, f"{name_of(b)} refused your offer of {p['type']}."])
        return p

    def receiver_decided(self, F, turn, shown_pid=None):
        """Called after ruler F's DECIDED turn, never for a skipped turn (that is what extends a proposal's life)."""
        tag = f"{turn}.{F}"
        if tag in self.done:
            return []
        self.done.append(tag)
        expired = []
        p = self.get(shown_pid) if shown_pid else None
        if p and p["status"] == "open":
            p["seen"] += 1
            if p["seen"] >= LIFETIME:
                self._expire(p, turn)
                expired.append(p)
        return expired

    def _expire(self, p, turn):
        self._close(p, "expired", "expiry", turn)
        self.events.append(
            {
                "event": "answer",
                "turn": turn,
                "proposal": p["id"],
                "by": p["to"],
                "answer": "expired",
                "decided_by": "expiry",
            }
        )
        self.refused_until[f"{p['type']}|{p['frm']}>{p['to']}"] = turn + REFUSAL_CD
        self.notes.append([p["frm"], turn, p["to"], f"{name_of(p['to'])} did not answer your offer of {p['type']}."])

    def life_left(self, p):
        return LIFETIME - p["seen"]

    def begin_turn(self, turn, states):
        """Once per turn, before the first ruler: war_seen, stale proposals void."""
        if turn in self.started:
            return
        self.started.append(turn)
        self.cur = {s["faction"]: s for s in states}
        for s in states:
            for t in s.get("targets", []):
                self.owners[t["region"]] = t["owner"]
            for e in s.get("events", []):
                if e["kind"] == "city_taken":
                    self.owners[e["key"]] = s["faction"]
        for s in states:
            if s.get("check") == "gone" and s["faction"] not in self.gone:
                self.gone.append(s["faction"])
            for e in s.get("events", []):
                if e["kind"] == "faction_gone" and e.get("key") and (e["key"] not in self.gone):
                    self.gone.append(e["key"])
                elif e["kind"] == "faction_back" and e.get("key") in self.gone and (e["key"] not in self.fallen):
                    self.gone.remove(e["key"])
            if s["faction"] in RULERS:
                for e in s.get("events", []):
                    if e["kind"] == "peace_signed" and e.get("key"):
                        k = pair_key(s["faction"], e["key"])
                        self.truce_until[k] = max(self.truce_until.get(k, 0), turn - 1 + TRUCE)
            for k in s["at_war"]:
                self.war_seen.setdefault(pair_key(s["faction"], k), turn)
        for p in list(self.proposals):
            if p["status"] != "open":
                continue
            if p["frm"] in self.gone or p["to"] in self.gone:
                self._close(p, "void", "code", turn, "a faction fell")
                continue
            a, b = (p["frm"], p["to"])
            wars = {s["faction"]: s["at_war"] for s in states}
            at_war = b in wars.get(a, []) or a in wars.get(b, [])
            known = a in wars or b in wars
            if known and p["type"] == "peace" and (not at_war):
                self._close(p, "void", "code", turn, "no longer at war")
            elif known and p["type"] in ("trade", "alliance") and at_war:
                self._close(p, "void", "code", turn, "now at war")

    def record_break(self, breaker, victim, turn):
        """A truce or treaty broken by a war declaration: relations, pariah flag, record."""
        self.breaks.append({"breaker": breaker, "victim": victim, "turn": turn})
        self.truce_until.pop(pair_key(breaker, victim), None)
        self.treaties.pop(pair_key(breaker, victim), None)
        self.add_rel(victim, breaker, -50)
        for x in RULERS:
            if x not in (breaker, victim):
                self.add_rel(x, breaker, -15)
        self.pariah_until[breaker] = turn + PARIAH_TURNS

    def drain_notes(self, records):
        for F, turn, key, text in self.notes:
            if F in records:
                records[F].note_diplo(turn, key, text)
        n = len(self.notes)
        self.notes = []
        return n


def army_lines(st):
    """Where the ruler's main army is going and the enemy cities nearest it (only names the game's text gives)."""
    out = []
    if st.get("march") and region_name(st["march"]):
        out.append(
            f"Your war aim is {region_name(st['march'])}. Your generals lead the armies there by their own routes; the aim stands unless you choose another city, hold, or make peace with its owner."
        )
    named = [
        f"{region_name(t['region'])}" + (f" ({name_of(t['owner'])})" if name_of(t["owner"]) else "")
        for t in st.get("targets", [])
        if region_name(t["region"])
    ]
    if named:
        out.append("The enemy cities nearest your main army: " + ", ".join(named) + ".")
    elif st["at_war"] and (not st.get("army")):
        out.append(f"{name_of(st['faction'])} has no field army.")
    return out


def option(kind, text, orders=(), target=None, **kw):
    d = {
        "kind": kind,
        "text": text,
        "orders": list(orders),
        "target": target,
        "legal": True,
        "why_not": None,
        "prop": None,
        "putoff": False,
        "direct": False,
        "brk": False,
        "score": 0.0,
        "fired": [],
    }
    d.update(kw)
    return d


def peace_orders(a, b):
    return [f"{a} allow_peace {b}", f"{a} make_peace {b}", f"{a} block_war {b}"]


def war_orders(a, b):
    return [f"{a} allow_war {b}", f"{a} declare_war {b}", f"{a} block_peace {b}"]


NAMES_LOC_PATHS = [os.environ.get("NAMES_LOC") or os.path.join(GAME_FILES, "text", "text__db__names.loc.tsv")]
LEADER_TXT = {}


def load_leader_names(paths=None):
    """Names_name_<id> -> text, from the game's text table (names.loc.tsv)."""
    LEADER_TXT.clear()
    for pth in paths or NAMES_LOC_PATHS:
        if pth and os.path.exists(pth):
            for line in open(pth, encoding="utf-8", errors="replace"):
                bits = line.rstrip("\n").split("\t")
                if len(bits) >= 2 and bits[0].startswith("names_name_") and bits[1].strip():
                    LEADER_TXT[bits[0]] = bits[1].strip()
    return len(LEADER_TXT)


load_leader_names()
CULTURE_OF = {
    "rom_rome": "roman",
    "rom_carthage": "carthaginian",
    "rom_macedon": "macedonian",
    "rom_epirus": "macedonian",
}
_CULTURE_OF0 = dict(CULTURE_OF)
apply_ruler_meta()
PROFILES = {}
_BRAIN_MODS = {}


def brain_modules():
    if _BRAIN_MODS:
        return _BRAIN_MODS
    try:
        if BRAIN not in sys.path:
            sys.path.insert(0, BRAIN)
        import prompt as bp
        import recall as rc
        import everyday as ev

        _BRAIN_MODS.update(bp=bp, rc=rc, ev=ev)
        _BRAIN_MODS["E"] = ev.Everyday()
    except Exception as e:
        _BRAIN_MODS["err"] = f"{type(e).__name__}: {e}"[:160]
    _BRAIN_MODS.setdefault("err", None)
    return _BRAIN_MODS


PROVINCE_EVERYDAY = {
    "macedonia": ["MAC"],
    "thracia": ["THR"],
    "illyria": ["ILL"],
    "italia": ["ITA"],
    "syria": ["SYR"],
    "aegyptos": ["EGY"],
    "cilicia": ["CIL"],
    "mesopotamia": ["MES"],
    "persis": ["PER"],
    "pannonia": ["PAN"],
    "bosporus": ["BOS"],
    "corsica_et_sardinia": ["SAR"],
    "bithynia_et_pontus": ["PON"],
    "galatia_et_cappadocia": ["GLT", "CAP"],
}
_PROVINCE = {}


def province_of(region):
    if not _PROVINCE:
        pr = os.path.join(GAME_DATA, "regions.json")
        if os.path.exists(pr):
            try:
                land = json.load(open(pr, encoding="utf-8")).get("land") or {}
                _PROVINCE.update({k: v.get("province_guess") for k, v in land.items() if isinstance(v, dict)})
            except (OSError, ValueError):
                pass
        _PROVINCE.setdefault("", None)
    return _PROVINCE.get(region)


def meta_profile(F, cul):
    """Everyday profile from rulers.json for a culture everyday.py does not know."""
    meta = RULER_META_FILE.get(F) or {}
    lang = meta.get("language")
    if not lang:
        return None
    regions = {c for r in meta.get("home_regions") or [] for c in PROVINCE_EVERYDAY.get(province_of(r), [])} | set(
        meta.get("everyday_regions") or []
    )
    return {"culture": cul, "upper": True, "languages": [(lang, "own")], "regions": sorted((x for x in regions if x))}


def everyday_profile(F):
    m = brain_modules()
    if F in PROFILES:
        return PROFILES[F]
    cul, ev = (CULTURE_OF.get(F), m.get("ev"))
    if not cul or ev is None:
        return None
    if cul not in getattr(ev, "NATIVE", {}) or cul not in getattr(ev, "HEARTLAND", {}):
        return meta_profile(F, cul)
    langs = [(ev.NATIVE[cul], "own")] + ([("Greek", "some")] if cul in ("roman", "carthaginian") else [])
    prof = {"culture": cul, "upper": True, "languages": langs, "regions": sorted(ev.HEARTLAND[cul])}
    meta = RULER_META_FILE.get(F) or {}
    extra = {c for r in meta.get("home_regions") or [] for c in PROVINCE_EVERYDAY.get(province_of(r), [])} | set(
        meta.get("everyday_regions") or []
    )
    if meta.get("language"):
        lang = meta["language"]
        prof["languages"] = [(lang, "own")] + [x for x in langs if x[0] != lang and x[1] != "own"]
    prof["regions"] = sorted(set(prof["regions"]) | {x for x in extra if x})
    return prof


def pack_profile(r, fac):
    """Everyday profile of a culture-pack heir, or None without a language."""
    ev = brain_modules().get("ev")
    cul = r.get("culture")
    lang = r.get("_language") or next(
        (str(x).split(" (")[0].strip() for x in r.get("languages") or [] if str(x).strip()), None
    )
    if not lang and ev is not None and (cul in getattr(ev, "NATIVE", {})):
        lang = ev.NATIVE[cul]
    if not lang:
        return None
    regs = [r.get("home_region")] + list((RULER_META_FILE.get(fac) or {}).get("home_regions") or [])
    codes = {c for x in regs if x for c in PROVINCE_EVERYDAY.get(province_of(x), [])}
    if ev is not None and cul in getattr(ev, "HEARTLAND", {}):
        codes |= set(ev.HEARTLAND[cul])
    return {"culture": cul, "upper": True, "languages": [(lang, "own")], "regions": sorted((x for x in codes if x))}


def local_context_lines(F, st, system, al, limit=4):
    m = brain_modules()
    E, bp = (m.get("E"), m.get("bp"))
    if E is None or bp is None:
        return []
    prof = everyday_profile(F)
    names = []
    for o in al:
        r = o.get("target")
        if o["kind"] in ("MARCH", "TAKE") and r and region_name(r) and (region_name(r) not in names):
            names.append(region_name(r))
    rc = m["rc"]
    try:
        units = rc.recall_units(system)
    except Exception:
        units = []
    out = []
    for nm in names[:3]:
        try:
            got = rc.recall_lines(nm, units, 1)
            places = E.lookup(nm, prof, bp.REGIONS, units) if prof is not None else []
        except Exception:
            continue
        for x in places[:1]:
            out.append(x)
        for u in got[:1]:
            if re.search("\\b" + re.escape(nm) + "\\b", u):
                out.append(f"From your own memory, about {nm}: {re.sub('^Now: ', '', u)[:200]}")
    return [x for x in out if "rom_" not in x and (not banned_hits(x, F))][:limit]


HEIR_CULTURE = CULTURE_OF
GENERATOR_JSONL = os.environ.get("GENERATOR_JSONL") or os.path.join(ROOT, "characters", "batch", "characters.jsonl")
PROMPT_IDS = set()
_GEN = {"rows": None, "kw": None}
CULTURE_PACK_DIRS = [os.environ["CULTURE_DIR"]] if os.environ.get("CULTURE_DIR") else []
PACK_AXES = {
    "risk appetite": "risk_appetite",
    "patience": "patience",
    "temper": "temper",
    "stubbornness": "stubbornness",
    "loyalty": "loyalty",
    "friendliness": "friendliness",
}
PACK_RULES = "You are the man described below. Think, feel and decide as he would, from what he has lived and what he knows. Speak in plain modern English, in at most four sentences. You know what is written here and what any man of your people, rank and age would ordinarily know. If someone asks about a person, place, word or event you have never heard of, say plainly that you have not heard of it, as he would. Do not guess what it might be."


def culture_pack_rows(dirs=None):
    """The characters of every pack_<culture>.json in the pack folders, each marked '_pack' with its file."""
    out = []
    for d in dirs or CULTURE_PACK_DIRS:
        if not d or not os.path.isdir(d):
            continue
        for fn in sorted(os.listdir(d)):
            if not (fn.startswith("pack_") and fn.endswith(".json")):
                continue
            try:
                pk = json.load(open(os.path.join(d, fn), encoding="utf-8"))
            except (OSError, ValueError):
                continue
            cul = pk.get("culture") if isinstance(pk, dict) else None
            if not isinstance(cul, str) or not isinstance(pk.get("men") or [], list):
                continue
            for m in pk.get("men") or [] if cul else []:
                t = m.get("temperament") if isinstance(m, dict) else None
                if not (
                    isinstance(m, dict)
                    and m.get("id")
                    and m.get("name")
                    and isinstance(t, dict)
                    and all((isinstance(t.get(k), int) and 0 <= t[k] <= 10 for k in PACK_AXES.values()))
                ):
                    continue
                if not pack_man_ok(m):
                    continue
                cn, lang = (pk.get("culture_name"), pk.get("language"))
                cn, lang = (cn if isinstance(cn, str) else None, lang if isinstance(lang, str) else None)
                out.append(dict(m, culture=cul, _pack=fn, _culture_name=cn or cul.capitalize(), _language=lang))
    return out


def pack_man_ok(m):
    """True if every field of a culture-pack character has the type pack_sheet writes."""
    txt = lambda v: v is None or isinstance(v, str)
    num = lambda v: isinstance(v, (int, float)) and (not isinstance(v, bool))
    texts = lambda v: v is None or (isinstance(v, list) and all((isinstance(x, str) for x in v)))
    rows = lambda v: v is None or (
        isinstance(v, list)
        and all((isinstance(x, str) or (isinstance(x, dict) and isinstance(x.get("text"), str)) for x in v))
    )
    t = m.get("temperament") or {}
    return (
        isinstance(m.get("id"), str)
        and isinstance(m.get("name"), str)
        and all((isinstance(t.get(k), int) and (not isinstance(t.get(k), bool)) for k in PACK_AXES.values()))
        and all((txt(m.get(k)) for k in ("class", "home", "rank_name", "home_region")))
        and (m.get("age") is None or (isinstance(m["age"], int) and (not isinstance(m["age"], bool))))
        and (m.get("values") is None or (isinstance(m["values"], dict) and all((num(v) for v in m["values"].values()))))
        and rows(m.get("beliefs"))
        and rows(m.get("memories"))
        and texts(m.get("goals"))
        and texts(m.get("fears"))
        and texts(m.get("languages"))
    )


def generator_rows():
    """Records of the generator batch (characters/batch/characters.jsonl), then the characters of the culture packs."""
    if _GEN["rows"] is None:
        rows = []
        if os.path.exists(GENERATOR_JSONL):
            with open(GENERATOR_JSONL, encoding="utf-8") as f:
                rows = [json.loads(l) for l in f if l.strip()]
        seen = {r["id"] for r in rows}
        rows += [r for r in culture_pack_rows() if r["id"] not in seen]
        _GEN["rows"] = rows
    return _GEN["rows"]


def pack_sheet(r, name):
    if not pack_man_ok(r):
        raise ValueError(f"culture-pack man {r.get('id')!r}: a field has the wrong type (mods/validate.py says which)")
    m = brain_modules()
    rc = m.get("rc")
    rules = rc.RULES if rc is not None else PACK_RULES
    nm = name or r["name"]
    t = r["temperament"]
    cn = r.get("_culture_name") or ""
    L = [
        rules,
        "",
        f"# {nm}",
        "",
        f"You are {nm}, {('an' if cn[:1].upper() in 'AEIOU' else 'a')} {cn} {r.get('class') or 'man'} of about {r.get('age', '?')}"
        + (f", {r['rank_name']}" if r.get("rank_name") else "")
        + "."
        + (f" Your home: {r['home']}." if r.get("home") else ""),
        "",
        "## How you are (each from 0 to 10)",
        "",
    ]
    L += [f"- {axis}: {t[key]}" for axis, key in PACK_AXES.items()]
    if r.get("values"):
        L += ["", "## What you value (each from 0 to 10)", ""] + [
            f"- {k.replace('_', ' ')}: {v}" for k, v in r["values"].items()
        ]
    if r.get("beliefs"):
        L += ["", "## What you believe", ""] + [f"- {(b['text'] if isinstance(b, dict) else b)}" for b in r["beliefs"]]
    if r.get("memories"):
        L += ["", "## What you have lived through", ""]
        for x in r["memories"]:
            if isinstance(x, dict):
                ago = int(x["year_bc"]) - 272 if str(x.get("year_bc", "")).isdigit() else None
                when = (
                    None
                    if ago is None or ago < 0
                    else "This year" if ago == 0 else "1 year ago" if ago == 1 else f"{ago} years ago"
                )
                L.append(f"- {when}: {x['text']}" if when else f"- {x['text']}")
            else:
                L.append(f"- {x}")
    if r.get("goals") or r.get("fears"):
        L += (
            ["", "## What drives you", ""]
            + [f"- Goal: {g}" for g in r.get("goals", [])]
            + [f"- Fear: {f}" for f in r.get("fears", [])]
        )
    langs = r.get("languages") or ([r["_language"] + " (your own)"] if r.get("_language") else [])
    if langs:
        L += ["", "## Your languages", "", "- " + "; ".join(langs)]
    sheet = "\n".join(L)
    traits_of(sheet)
    return (sheet, None)


def heir_sheet(r, name):
    """Character sheet of a generated character, in the layout the bridge reads."""
    if r.get("_pack"):
        return pack_sheet(r, name)
    m = brain_modules()
    bp, rc, E = (m.get("bp"), m.get("rc"), m.get("E"))
    if bp is None:
        raise RuntimeError("brain modules not available: " + str(m.get("err")))
    if _GEN["kw"] is None:
        j = lambda f: json.load(open(os.path.join(BRAIN, f), encoding="utf-8"))
        _GEN["kw"] = (j("known_world.json"), j("name_fixes.json"), j("text_fixes.json"))
    kw, fixes, tfix = _GEN["kw"]
    r2 = dict(r, name=name or r["name"])
    sheet = bp.build_generated(r2, kw, fixes, tfix)
    if rc is not None:
        sheet = sheet.replace(bp.SYSTEM_RULES, rc.RULES)
    prof = None
    if E is not None:
        prof = E.profile_generated(r, bp.is_upper(r))
        sheet += "\n\n## Your languages\n\n- " + E.languages_line(prof)
    traits_of(sheet)
    return (sheet, prof)


def pick_heir(fac, turn, new_key, name, diplo):
    """An unused character of the faction's culture, chosen with a seed from faction, turn and the new leader's key."""
    import random

    cul = HEIR_CULTURE.get(fac)
    if not cul:
        return None
    taken = set(diplo.misc.get("heirs_used", [])) | PROMPT_IDS | {x.get("man") for x in MEN.values()}
    pool = sorted((r for r in generator_rows() if r["culture"] == cul and r["id"] not in taken), key=lambda r: r["id"])
    random.Random(seed_of(f"heir|{fac}|t{turn}|{new_key}")).shuffle(pool)
    for r in pool:
        try:
            sheet, prof = heir_sheet(r, name)
        except Exception:
            continue
        return (r, sheet, prof)
    return None


def public_count(fac, st, diplo, turn):
    """The public things a new ruler keeps: the faction's wars, truces and treaties, and the world news so far."""
    wars = len(st["at_war"]) if st else 0
    pacts = sum((1 for k, v in diplo.truce_until.items() if fac in k.split("|") and v >= turn)) + sum(
        (1 for k in diplo.treaties if fac in k.split("|"))
    )
    return wars + pacts + len(diplo.world_news)


def clear_private(fac, records, diplo, old_label, turn):
    """Clears the dead ruler's private memory: record, last message and feelings."""
    records[fac] = Record()
    records[fac].entries.append({"turn": turn, "kind": "succession", "key": None, "text": f"You succeed {old_label}."})
    diplo.misc.setdefault("last_msg", {}).pop(fac, None)
    diplo.misc.setdefault("fails", {})[fac] = 0
    diplo.misc.setdefault("code_only_until", {}).pop(fac, None)
    for k in [k for k in diplo.rel if k.startswith(fac + ">")]:
        del diplo.rel[k]


def make_heir(fac, new_key, new_name, turn, st, systems, records, diplo, old_label):
    got = pick_heir(fac, turn, new_key, new_name, diplo)
    if got is None:
        return None
    r, sheet, prof = got
    name = new_name or r["name"]
    kept = public_count(fac, st, diplo, turn)
    systems[fac] = sheet
    MEN[fac]["label"], MEN[fac]["man"] = (name, r["id"])
    if prof is not None:
        PROFILES[fac] = prof
    elif r.get("_pack"):
        PROFILES[fac] = pack_profile(r, fac)
    clear_private(fac, records, diplo, old_label, turn)
    diplo.misc.setdefault("heirs_used", []).append(r["id"])
    diplo.misc.setdefault("heirs", {})[fac] = {
        "id": r["id"],
        "name": name,
        "turn": turn,
        "culture": r["culture"],
        "key": new_key,
    }
    return {
        "event": "heir",
        "turn": turn,
        "faction": fac,
        "old_label": old_label,
        "new_label": name,
        "generator_id": r["id"],
        "culture": r["culture"],
        "private_cleared": True,
        "public_kept": kept,
    }


def restore_heirs(systems, diplo):
    """Puts each heir back after a bridge restart (same character and name, rebuilt from the batch)."""
    for fac, h in (diplo.misc.get("heirs") or {}).items():
        if fac not in systems or (
            (MEN.get(fac) or {}).get("man") == h["id"] and f"You are {h['name']}," in systems[fac]
        ):
            continue
        r = next((x for x in generator_rows() if x["id"] == h["id"]), None)
        if r is None:
            continue
        try:
            systems[fac], prof = heir_sheet(r, h["name"])
        except Exception:
            continue
        MEN[fac]["label"], MEN[fac]["man"] = (h["name"], h["id"])
        if prof is not None:
            PROFILES[fac] = prof
        elif r.get("_pack"):
            PROFILES[fac] = pack_profile(r, fac)


def world_changes(states, systems, records, diplo, turn):
    """Leader changes and fallen rulers; once per turn, before the first ruler."""
    out = []
    restore_heirs(systems, diplo)
    leaders = diplo.misc.setdefault("leaders", {})
    done = diplo.misc.setdefault("wc_done", [])
    obs = []
    for st in states:
        if st.get("leader"):
            obs.append((st["faction"], st["leader"], False))
        for e in st["events"]:
            if e["kind"] == "leader_changed" and e.get("detail") and (e["detail"] != "?"):
                obs.append((e["key"], e["detail"], True))
    obs = [o for o in obs if o[2]] + [o for o in obs if not o[2]]
    for fac, new, was_event in obs:
        if fac not in MEN or fac not in RULERS:
            continue
        cur = leaders.get(fac)
        if cur is None:
            leaders[fac] = {"key": MEN[fac].get("forename_key") if was_event else new, "label": MEN[fac]["label"]}
            cur = leaders[fac]
        if cur["key"] == new:
            continue
        tag = f"{turn}.{fac}.{new}"
        if tag in done:
            continue
        done.append(tag)
        old_label = cur["label"]
        txt = LEADER_TXT.get(new)
        new_label = txt or f"the new leader of {name_of(fac)}"
        who = name_of(fac)
        wn_i = len(diplo.world_news)
        diplo.world_news.append(
            {
                "turn": turn,
                "text": f"{old_label} of {who} has died; "
                + (f"{txt} now leads them." if txt else "a new leader now leads them."),
            }
        )
        heir = None
        if fac in systems and fac in records:
            try:
                heir = make_heir(
                    fac,
                    new,
                    txt,
                    turn,
                    next((s for s in states if s["faction"] == fac), None),
                    systems,
                    records,
                    diplo,
                    old_label,
                )
            except Exception as e:
                out_err = f"{type(e).__name__}: {e}"[:160]
                out.append({"event": "heir_failed", "turn": turn, "faction": fac, "reason": out_err})
        if heir is not None:
            new_label = heir["new_label"]
            if not txt and heir.get("new_label"):
                diplo.world_news[wn_i]["text"] = f"{old_label} of {who} has died; {heir['new_label']} now leads them."
        else:
            if fac in systems and old_label and (old_label in systems[fac]):
                systems[fac] = systems[fac].replace(old_label, new_label, 1)
            MEN[fac]["label"] = new_label
            if fac in records:
                records[fac].entries.append(
                    {"turn": turn, "kind": "succession", "key": None, "text": f"You succeed {old_label}."}
                )
        leaders[fac] = {"key": new, "label": new_label}
        out.append(
            {"event": "leader_changed", "turn": turn, "faction": fac, "old": cur["key"], "new": new, "new_name": txt}
        )
        if heir is not None:
            out.append(heir)
    fell = []
    for st in states:
        if st.get("check") == "gone":
            fell.append(st["faction"])
        fell += [e["key"] for e in st["events"] if e["kind"] == "ruler_fell"]
    for fac in fell:
        if fac in diplo.fallen or fac not in MEN or fac not in RULERS:
            continue
        diplo.fallen.append(fac)
        diplo.world_news.append({"turn": turn, "text": f"{name_of(fac)} has fallen."})
        for p in diplo.proposals:
            if p["status"] == "open" and fac in (p["frm"], p["to"]):
                diplo._close(p, "void", "code", turn, "a ruler fell")
        out.append({"event": "ruler_fell", "turn": turn, "faction": fac})
    return out


def guard_targets(st, diplo):
    """Own cities the ruler may be ordered to guard: only while at war with an army."""
    F = st["faction"]
    if not (st["at_war"] and st.get("army")):
        return []
    view = owner_view(diplo)
    mine = [r for r, o in view.items() if o == F and region_name(r)]
    out = []
    cap = WORLD["capitals"].get(F)
    if cap in mine:
        out.append(cap)
    out += [
        r for r in sorted(mine) if any((view.get(n) in st["at_war"] for n in WORLD["adj"].get(r, []))) and r not in out
    ][:1]
    return out[:2]


NO_CHANGE = "No new war and no peace this year."
DEFEND_TEXT = "Keep your armies on defense at home this year (no offensive target)."
SEA_DIR = os.environ.get("SEA_DIR") or os.path.join(HERE, "sea")
PPD_FILE = os.path.join(GAME_FILES, "pathfinding.ppd")
_PPD = {"map": None, "tried": False, "err": None, "path": None}
ROUTE_CACHE = {}
ROUTE_SEA = {}


def ppd_map():
    """The game's pathfinding file as ppd_path.Map (campaign/sea/ppd_path.py)."""
    if _PPD["tried"]:
        return _PPD["map"]
    _PPD["tried"] = True
    d = os.path.abspath(SEA_DIR)
    if os.path.exists(PPD_FILE) and os.path.exists(os.path.join(d, "ppd_path.py")):
        added = d not in [os.path.abspath(x) for x in sys.path]
        if added:
            sys.path.insert(0, d)
        try:
            import ppd_path

            _PPD["map"], _PPD["path"] = (ppd_path.Map(PPD_FILE), PPD_FILE)
            return _PPD["map"]
        except Exception as e:
            _PPD["err"] = f"{type(e).__name__}: {e}"[:160]
        finally:
            if added and d in sys.path:
                sys.path.remove(d)
    if _PPD["err"] is None:
        _PPD["err"] = "pathfinding.ppd not found"
    return None


def route_hexes(a, b):
    """Length in hexes of the game's route from tile a to tile b (sea and land hexes count the same), None if there is none."""
    cap = MAX_HEXES
    key = (tuple(a), tuple(b), cap)
    if key not in ROUTE_CACHE:
        m, hexes = (ppd_map(), None)
        if m is not None:
            try:
                lb = m.hexdist(key[0], key[1])
                if lb > cap:
                    hexes = lb
                else:
                    r = m.path(key[0], key[1])
                    hexes = None if not r else len(r[0]) - 1
                    if r and (not m.is_sea(*key[0])):
                        ROUTE_SEA[key] = any((m.is_sea(*h) for h in r[0][1:]))
            except Exception:
                hexes = None
        ROUTE_CACHE[key] = hexes
    return ROUTE_CACHE[key]


def route_has_sea(a, b):
    """True when the game's route from land tile a to tile b crosses a sea hex (known only for routes within MAX_HEXES)."""
    route_hexes(a, b)
    return bool(ROUTE_SEA.get((tuple(a), tuple(b), MAX_HEXES)))


def is_sea_tile(x, y):
    m = ppd_map()
    if m is None:
        return False
    try:
        return bool(m.is_sea(x, y))
    except Exception:
        return False


def failed_tiles(diplo, F, region):
    """The tiles from which an order on REGION moved nothing (order_no_move), as tuples."""
    if diplo is None:
        return []
    return [tuple(t) for t in ((diplo.misc.get("failed_tiles") or {}).get(F) or {}).get(region, [])]


def note_failed_tiles(F, st, diplo, stand):
    if diplo is None or not stand.get("tile"):
        return
    for e in st.get("events", []):
        if (
            e["kind"] == "order_no_move"
            and e.get("key") == stand.get("region")
            and (e.get("detail") not in ("army_gone", "army_weak", "not_at_war", "no_target"))
        ):
            lst = diplo.misc.setdefault("failed_tiles", {}).setdefault(F, {}).setdefault(e["key"], [])
            t = [int(stand["tile"][0]), int(stand["tile"][1])]
            if t not in lst:
                lst.append(t)


def fleet_at_sea(st, diplo, stand):
    """The army of the ruler's standing march or take when it stands at sea and the march still stands, else None."""
    if not army_pick_ready():
        return None
    sreg = stand.get("region")
    if stand.get("verb") not in ("take", "march") or not sreg or st.get("march") != sreg or (stand.get("army") is None):
        return None
    live = {t["region"]: t for t in st.get("targets", [])}
    own = live[sreg]["owner"] if sreg in live else stand.get("owner") or owner_view(diplo).get(sreg)
    if not own or own not in st.get("at_war", []):
        return None
    a = next((a for a in armies_of(st) if a.get("cqi") is not None and a["cqi"] == stand["army"]), None)
    return a if a is not None and is_sea_tile(a["x"], a["y"]) else None


def turns_for(hexes):
    return 1 + -(-max(0, hexes - FREE_HEXES) // HEXES_PER_TURN)


def armies_of(st):
    """The ruler's armies as [{'cqi', 'units', 'x', 'y'}], from armies= when the line has it, else the single army= (cqi None)."""
    if st.get("armies"):
        return list(st["armies"])
    m = re.match("\\s*(\\d+)@(-?\\d+),(-?\\d+)", st.get("army") or "")
    return [{"cqi": None, "units": int(m.group(1)), "x": int(m.group(2)), "y": int(m.group(3))}] if m else []


def army_pick_ready():
    return bool(WORLD.get("pos") and ppd_map() is not None)


def pick_army(st, region, avoid=None, full=False):
    """The army that goes to the settlement tile of region: most units among those within MAX_HEXES."""
    tile = (WORLD.get("pos") or {}).get(region)
    if tile is None:
        return None
    skip = set((tuple(t) for t in avoid or ()))
    best = None
    for a in armies_of(st):
        if (a["x"], a["y"]) in skip:
            continue
        h = route_hexes((a["x"], a["y"]), tuple(tile))
        if h is None or h > MAX_HEXES:
            continue
        t = turns_for(h)
        key = (-a["units"], t, a["cqi"] if a["cqi"] is not None else 0)
        key = (0 if is_sea_tile(a["x"], a["y"]) else 1,) + key
        if best is None or key < best[0]:
            best = (key, {"cqi": a["cqi"], "units": a["units"], "turns": t}, a)
    if not best:
        return None
    if full:
        a = best[2]
        return dict(best[1], x=a["x"], y=a["y"], sea=bool(route_has_sea((a["x"], a["y"]), tuple(tile))))
    return best[1]


def no_reach_reason():
    return f"no army of yours can reach it within {turns_for(MAX_HEXES)} turns; your forces must rebuild or wait"


def reach_for(F, st, diplo, region):
    """(info, None) when a city can be marched on, else (None, reason)."""
    if army_pick_ready():
        info = pick_army(st, region, failed_tiles(diplo, F, region), full=True)
        if info:
            return (dict(info, unnamed=False, reach="sea" if info.get("sea") else "land", years=info["turns"]), None)
        return (None, no_reach_reason())
    rc, ry = reach_of(F, region, diplo)
    if rc == "far":
        return (
            None,
            "too far for your armies" + (f" (about {ry} years)" if ry else " (no land route and no shared sea)"),
        )
    return ({"cqi": None, "units": None, "turns": None, "unnamed": True, "reach": rc, "years": ry}, None)


def turns_phrase(n, sea=False):
    tail = "'s" if n == 1 else "s'"
    return f" ({('across the sea, ' if sea else '')}about {NUMBER_WORDS.get(n, str(n))} turn{tail} march)"


def info_phrase(info):
    return (
        reach_text(info.get("reach"), info.get("years"))
        if info.get("unnamed")
        else turns_phrase(info["turns"], info.get("reach") == "sea")
    )


def march_orders(F, verb, region, info):
    """"<F> march <region>" with army=<cqi> turns=<n> added when the army's cqi is known."""
    o = f"{F} {verb} {region}"
    if info and (not info.get("unnamed")) and (info.get("cqi") is not None):
        o += f" army={info['cqi']} turns={info['turns']}"
    return [o]


def war_city_for(F, k, st, diplo):
    """The city of faction k the ruler's armies reach soonest: (region, info) or None."""
    if not army_pick_ready():
        a = aim_city(F, k, diplo)
        if a and a[1] == "land":
            return (a[0], {"cqi": None, "units": None, "turns": None, "unnamed": True, "reach": a[1], "years": a[2]})
        return None
    arms, m, pos = (armies_of(st), ppd_map(), WORLD["pos"])
    if not arms:
        return None
    near = []
    for r, o in owner_view(diplo).items():
        if o == k and region_name(r) and (r in pos):
            near.append((min((m.hexdist((a["x"], a["y"]), tuple(pos[r])) for a in arms)), r))
    best = None
    for _, r in sorted(near)[:4]:
        info = pick_army(st, r, failed_tiles(diplo, F, r), full=True)
        if info:
            key = (info["turns"], -info["units"], r)
            if best is None or key < best[0]:
                best = (
                    key,
                    (r, dict(info, unnamed=False, reach="sea" if info.get("sea") else "land", years=info["turns"])),
                )
    return best[1] if best else None


def enumerate_split(st, rec, diplo, c):
    """(list 1, list 2, illegal)."""
    F, turn = (st["faction"], st["turn"])
    illegal = []
    bystander = MEN[F].get("bystander")
    gone = set(diplo.fallen) | set(diplo.gone)
    pend = diplo.open_for(F)
    dl = []
    if pend:
        p = pend[0]
        n = name_of(p["frm"])
        typ = p["type"]
        kind_of = {"peace": "PEACE", "trade": "TRADE", "alliance": "ALLY"}[typ]
        word = {"peace": "peace", "trade": "a trade pact", "alliance": "an alliance"}[typ]
        dl.append(
            option(
                f"{kind_of}_ACCEPT",
                f"Accept {n}'s offer of {word}.",
                peace_orders(p["frm"], F) if typ == "peace" else [],
                target=p["frm"],
                prop=p["id"],
            )
        )
        dl.append(option(f"{kind_of}_DECLINE", f"Refuse {n}'s offer of {word}.", [], target=p["frm"], prop=p["id"]))
        if diplo.life_left(p) > 1:
            dl.append(option("KEEP", f"Put off your answer to {n}'s offer of {word}.", [], putoff=True, prop=p["id"]))
        last = diplo.life_left(p) <= 1
        lead = f"Refuse {n}'s offer of {word}" if last else f"Put off {n}'s offer of {word}"
        for k in [k for k in st["at_war"] if name_of(k) and k not in gone and (k != p["frm"]) and (not is_uprising(k))]:
            if k in RULERS and k != F:
                text = f"{lead}, and offer peace to {name_of(k)}."
                why = diplo.legal_offer("peace", F, k, turn, st)
                if why:
                    illegal.append((text, why))
                else:
                    dl.append(
                        option("PEACE_OFFER", text, [], target=k, prop=p["id"], answer="decline" if last else "putoff")
                    )
            elif not bystander:
                dl.append(
                    option(
                        "PEACE_OFFER",
                        f"{lead}, and seek peace with {name_of(k)}.",
                        peace_orders(F, k),
                        target=k,
                        direct=True,
                        prop=p["id"],
                        answer="decline" if last else "putoff",
                    )
                )
    else:
        dl.append(option("KEEP", NO_CHANGE))
        for k in [k for k in st["at_war"] if name_of(k) and k not in gone and not is_uprising(k)]:
            if k in RULERS and k != F:
                why = diplo.legal_offer("peace", F, k, turn, st)
                text = f"Offer peace to {name_of(k)}."
                if why:
                    illegal.append((text, why))
                else:
                    dl.append(option("PEACE_OFFER", text, [], target=k))
            elif not bystander:
                dl.append(option("PEACE_OFFER", f"Seek peace with {name_of(k)}.", peace_orders(F, k), target=k, direct=True))
        cand_w = list(MEN[F]["war_candidates"])
        if WORLD["adj"]:
            cand_w += [k for k in neighbours_of(F, diplo) if k not in cand_w and k not in st["at_war"]][:NEIGHBOURS_MAX]
        for k in cand_w:
            if k == F or k in gone or (bystander and k not in RULERS):
                continue
            text = f"Declare war on {name_of(k)}."
            why = diplo.legal_war(F, k, turn, st, c)
            if why:
                illegal.append((text, why))
                continue
            ords = war_orders(F, k)
            o = option("WAR", text, ords, target=k, brk=bool(diplo.treaty(F, k, turn)), aim=None, owner=k)
            if not bystander:
                o["march_for"] = war_city_for(F, k, st, diplo)
            dl.append(o)
    al = []
    al.append(option("DEFEND", DEFEND_TEXT, [] if bystander else [f"{F} hold"]))
    armies = armies_of(st)
    stand = diplo.misc.setdefault("standing", {}).get(F) or {}
    note_failed_tiles(F, st, diplo, stand)
    fleet = fleet_at_sea(st, diplo, stand)
    if fleet is not None:
        illegal.append(
            ("March on or take another city.", f"your army is at sea, crossing to {region_name(stand['region'])}")
        )
    first = None
    for x in st.get("targets", []):
        reg = x["region"]
        if not armies or not region_name(reg):
            continue
        info, why = reach_for(F, st, diplo, reg)
        if info is None:
            illegal.append((f"March your army on {region_name(reg)}.", why))
        elif first is None and reg != st.get("march"):
            first = (x, info)
    if first and (not bystander) and (fleet is None):
        x, info = first
        owner = name_of(x["owner"])
        al.append(
            option(
                "MARCH",
                f"March your army on {region_name(x['region'])}"
                + (f" ({owner})" if owner else "")
                + info_phrase(info)
                + ".",
                march_orders(F, "march", x["region"], info),
                target=x["region"],
                reach=info["reach"],
                years=info["years"],
                owner=x["owner"],
                info=info,
                army=info.get("cqi"),
                turns=info.get("turns"),
            )
        )
    if not bystander:

        def already(verb, region):
            return stand.get("verb") == verb and stand.get("region") == region and (st.get("march") == region)

        live = {t["region"]: t for t in st.get("targets", [])}
        sreg = stand.get("region")
        s_own = live[sreg]["owner"] if sreg in live else stand.get("owner") or owner_view(diplo).get(sreg)
        if (
            stand.get("verb") in ("take", "march")
            and sreg
            and (st.get("march") == sreg)
            and s_own
            and region_name(sreg)
            and (s_own in st["at_war"])
            and (s_own not in gone)
        ):
            info, why = reach_for(F, st, diplo, sreg)
            if info is None:
                illegal.append((f"Press on against {region_name(sreg)}.", why))
            else:
                verb = "TAKE" if stand["verb"] == "take" else "MARCH"
                cqis = [a["cqi"] for a in armies_of(st) if a.get("cqi") is not None]
                lost = (
                    bool(cqis)
                    and stand.get("army") not in cqis
                    and (not info.get("unnamed"))
                    and (info.get("cqi") is not None)
                )
                cur = next(
                    (a for a in armies_of(st) if a.get("cqi") is not None and a["cqi"] == stand.get("army")), None
                )
                weak = (
                    not lost
                    and cur is not None
                    and (not info.get("unnamed"))
                    and (info.get("cqi") not in (None, cur["cqi"]))
                    and (cur["units"] < PICK_MIN_UNITS)
                    and ((info.get("units") or 0) >= PICK_MIN_UNITS)
                    and (fleet is None)
                )
                if lost or weak:
                    al.append(
                        option(
                            verb,
                            f"Press on against {region_name(sreg)} ({name_of(s_own)}) with {('a stronger' if weak else 'another')} army{info_phrase(info)}.",
                            march_orders(F, stand["verb"], sreg, info),
                            target=sreg,
                            owner=s_own,
                            cont=True,
                            reissue=True,
                            reach=info["reach"],
                            years=info["years"],
                            info=info,
                            army=info.get("cqi"),
                            turns=info.get("turns"),
                        )
                    )
                else:
                    al.append(
                        option(
                            verb,
                            f"Press on against {region_name(sreg)} ({name_of(s_own)}): keep it as your war aim.",
                            [],
                            target=sreg,
                            owner=s_own,
                            cont=True,
                            reach=info["reach"],
                            years=info["years"],
                            info=info,
                        )
                    )
        cands = []
        for t in st.get("targets", []):
            reg, own = (t["region"], t["owner"])
            if not (
                armies
                and region_name(reg)
                and (own in st["at_war"])
                and name_of(own)
                and (own != F)
                and (own not in gone)
            ):
                continue
            info, why = reach_for(F, st, diplo, reg)
            if info is None:
                illegal.append((f"Take {region_name(reg)} from {name_of(own)}.", why))
            elif len(cands) < 2 and fleet is None:
                cands.append((t, info))
        for t, info in cands:
            if not already("take", t["region"]):
                al.append(
                    option(
                        "TAKE",
                        f"Take {region_name(t['region'])} from {name_of(t['owner'])}" + info_phrase(info) + ".",
                        march_orders(F, "take", t["region"], info),
                        target=t["region"],
                        owner=t["owner"],
                        reach=info["reach"],
                        years=info["years"],
                        info=info,
                        army=info.get("cqi"),
                        turns=info.get("turns"),
                    )
                )
        for reg in guard_targets(st, diplo):
            if not already("guard", reg):
                al.append(
                    option("GUARD", f"Guard {region_name(reg)}, one of your own cities.", [f"{F} guard {reg}"], target=reg)
                )
    for o in dl:
        if o["kind"] == "WAR" and o.get("march_for") and (fleet is None):
            region, info = o["march_for"]
            k = o["target"]
            al.append(
                option(
                    "MARCH",
                    f"March your army on {region_name(region)} ({name_of(k)}){info_phrase(info)} - only together with a war on {name_of(k)}.",
                    march_orders(F, "march", region, info),
                    target=region,
                    owner=k,
                    needs_war=k,
                    reach=info["reach"],
                    years=info["years"],
                    info=info,
                    army=info.get("cqi"),
                    turns=info.get("turns"),
                )
            )
    dl.sort(key=lambda o: KIND_RANK[o["kind"]])
    al.sort(key=lambda o: KIND_RANK[o["kind"]])
    return (dl, al, illegal)


def attack_owner(o):
    """The faction whose city an army option goes against (march, take, press on), else None."""
    return o.get("owner") if o["kind"] in ("MARCH", "TAKE") else None


def pair_problem(F, st, dch, ach, al):
    """Why an answer's two choices do not fit together, worded to follow "In your last answer, ", or None."""
    X, dk = (attack_owner(ach), dch["kind"])
    if X and dk in ("PEACE_OFFER", "PEACE_ACCEPT") and (dch.get("target") == X):
        return f"you chose peace with {name_of(X)}, but your army marches against a city of {name_of(X)}"
    if X and X not in st["at_war"] and (not (dk == "WAR" and dch.get("target") == X)):
        ways = []
        if ach.get("needs_war") == X:
            ways.append(f"choose 'Declare war on {name_of(X)}.' in list 1")
        q = next((o for o in al if o["kind"] == "DEFEND"), None)
        ways.append(
            f"choose '{q['text']}' or another option in list 2 that fits your choice in list 1"
            if q is not None
            else "choose another option in list 2 that fits your choice in list 1"
        )
        return (
            f"your army marches on a city of {name_of(X)}, but you are not at war with {name_of(X)} and you did not declare war on them. To fix it, either "
            + ", or ".join(ways)
        )
    if dk == "WAR" and any((o.get("needs_war") == dch["target"] for o in al)) and (X != dch["target"]):
        m = next((o for o in al if o.get("needs_war") == dch["target"]))
        return f"you declared war on {name_of(dch['target'])}, but your army does not march on a city of {name_of(dch['target'])}. To fix it, either choose '{m['text']}' in list 2, or choose another option in list 1 instead of the war on {name_of(dch['target'])}"
    return None


def repair_pair(F, st, dch, ach, al):
    """Mends the army choice after two failed tries: a war on X gets the march on X's city, else defense."""
    if dch["kind"] == "WAR":
        m = next((o for o in al if o.get("needs_war") == dch["target"]), None)
        if m is not None:
            return m
    quiet = next((o for o in al if o["kind"] in ("DEFEND", "KEEP")), None)
    return quiet if quiet is not None and pair_problem(F, st, dch, quiet, al) is None else None


def code_pair(F, st, dl, al):
    """The top-scored war and peace option, then the top-scored army option that fits it."""
    d = pick_top(sorted(dl, key=lambda o: -o["score"]))
    fit = [o for o in sorted(al, key=lambda o: -o["score"]) if pair_problem(F, st, d, o, al) is None] or sorted(
        al, key=lambda o: -o["score"]
    )
    a = pick_top(fit)
    return (d, a)


def score_options(st, rec, diplo, c, opts):
    F, turn = (st["faction"], st["turn"])
    wars = len(st["at_war"])
    for o in opts:
        k, fired, s = (o["kind"], [], 0.0)

        def add(w, text):
            nonlocal s
            s += w
            if abs(w) >= 0.15 and text:
                fired.append((round(w, 3), text))

        lk = LOAD_KEY.get(k)
        if lk:
            for ax, w in LOAD[lk].items():
                if ax == "stubbornness" and k in ("KEEP", "GUARD") and st["at_war"]:
                    continue
                v = w * c[ax]
                if abs(c[ax]) >= 0.2:
                    adj = AXIS_ADJ[ax][1 if c[ax] > 0 else 0]
                    add(v, f"You are {adj}, and that {('favours' if v > 0 else 'weighs against')} {LOAD_WHAT[lk]}.")
                else:
                    add(v, None)
        if o["brk"]:
            v = LOAD["BREAK"]["loyalty"] * c["loyalty"]
            add(
                v,
                f"A treaty holds with {name_of(o['target'])}; you are {AXIS_ADJ['loyalty'][1 if c['loyalty'] > 0 else 0]}.",
            )
        t = o["target"]
        if k == "WAR":
            per_war = WAR_PER_WAR * max(0.0, 1.0 - c["risk appetite"])
            add(-per_war * wars, f"You are already fighting {wars} war{('s' if wars != 1 else '')}." if wars else None)
            nl = rec.losses_recent(turn)
            if nl:
                add(
                    -STRAIN_LOSS * nl,
                    f"Your armies have lost {NUMBER_WORDS.get(nl, str(nl))} battle{('s' if nl != 1 else '')} in the last {NUMBER_WORDS.get(STRAIN_YEARS, str(STRAIN_YEARS))} years.",
                )
            u = army_units(st)
            if u is not None and rec.first_units and (u < rec.first_units / 2.0):
                add(
                    -STRAIN_WEAK,
                    f"Your main army is down to {u} unit{('s' if u != 1 else '')}, from {rec.first_units}.",
                )
            if rec.lost_this_year(t, turn) and c["temper"] > 0:
                add(1.2 * c["temper"], f"{name_of(t)} beat your army last year and you are quick to anger.")
            aw = AGGRESSION_W.get(F, 0.0)
            if aw:
                add(aw, f"{name_of(F)} is an aggressive power.")
        elif k == "MARCH":
            aw = AGGRESSION_W.get(F, 0.0)
            if aw:
                add(aw / 2, f"{name_of(F)} is an aggressive power.")
        elif k in ("PEACE_OFFER", "PEACE_ACCEPT"):
            lr = rec.losses_in_a_row(t)
            if lr:
                add(
                    0.8 * min(lr, 3),
                    f"Your army has lost to {name_of(t)} {NUMBER_WORDS.get(lr, str(lr))} time{('s' if lr != 1 else '')} in a row.",
                )
            if wars > 1:
                add(0.4 * (wars - 1), f"{name_of(F)} is fighting {wars} wars at once.")
            if rec.lost_this_year(t, turn) and lr < 2 and (c["temper"] > 0):
                add(-1.2 * c["temper"], f"{name_of(t)} beat your army last year and you are quick to anger.")
            if c["stubbornness"] > 0 and rec.his_war_on(t) is not None and (lr < 2):
                add(-1.0 * c["stubbornness"], f"You chose the war on {name_of(t)} and you hold to what you chose.")
            aw = AGGRESSION_W.get(F, 0.0)
            if aw:
                add(-aw / 2, f"{name_of(F)} is an aggressive power.")
            if t in st["at_war"]:
                yrs = diplo.war_turns(F, t, turn)
                fought = any(
                    (
                        e["kind"] in ("battle_won", "battle_lost") and e["key"] == t and (e["turn"] >= turn - 3)
                        for e in rec.entries
                    )
                )
                if yrs > 2 and (not fought):
                    n = min(yrs - 2, 3)
                    add(
                        PEACE_STALE * n,
                        f"This war with {name_of(t)} has brought no battle in {NUMBER_WORDS.get(min(yrs, 9), str(yrs))} years.",
                    )
                nl = rec.losses_recent(turn)
                if nl:
                    add(
                        STRAIN_LOSS * nl,
                        f"Your armies have lost {NUMBER_WORDS.get(nl, str(nl))} battle{('s' if nl != 1 else '')} in the last {NUMBER_WORDS.get(STRAIN_YEARS, str(STRAIN_YEARS))} years.",
                    )
                u = army_units(st)
                if u is not None and rec.first_units and (u < rec.first_units / 2.0):
                    add(
                        STRAIN_WEAK,
                        f"Your main army is down to {u} unit{('s' if u != 1 else '')}, from {rec.first_units}.",
                    )
                ac = aim_city(F, t, diplo) if WORLD["adj"] else "n/a"
                if ac != "n/a" and (ac is None or ac[1] == "sea"):
                    add(PEACE_NOREACH, f"No army of yours can reach {name_of(t)}'s cities by land.")
        elif k == "TAKE":
            aw = AGGRESSION_W.get(F, 0.0)
            if aw:
                add(aw, f"{name_of(F)} is an aggressive power.")
            own = o.get("owner")
            if own in st["at_war"]:
                v = PRESS_STUB * c["stubbornness"]
                add(
                    v,
                    f"You are at war with {name_of(own)} and you are {AXIS_ADJ['stubbornness'][1 if c['stubbornness'] > 0 else 0]}, and that {('favours' if v > 0 else 'weighs against')} pressing that war.",
                )
        if k in ("TAKE", "MARCH") and o.get("target"):
            rc, ry = (o.get("reach"), o.get("years")) if "reach" in o else reach_of(F, o["target"], diplo)
            if rc == "land" and ry and (ry > 1):
                add(
                    -REACH_YEAR_W * (ry - 1),
                    f"{region_name(o['target']) or 'That city'} is about {NUMBER_WORDS.get(ry, str(ry))} years' march away.",
                )
            elif rc == "sea":
                if ry and ry > 1:
                    add(
                        -REACH_YEAR_W * (ry - 1),
                        f"{region_name(o['target']) or 'That city'} is about {NUMBER_WORDS.get(ry, str(ry))} years' march away.",
                    )
                add(
                    -REACH_SEA_W,
                    f"{region_name(o['target']) or 'That city'} lies across the sea; "
                    + "your army must cross it by ship.",
                )
            if any(
                (
                    e["kind"] in ("order_no_move", "aim_stalled")
                    and e.get("key") == o["target"]
                    and (not e.get("detail") == "army_gone")
                    for e in st.get("events", [])
                )
            ):
                add(-STALL_W, f"Last year your army could not move against {region_name(o['target']) or 'that city'}.")
        if o.get("cont"):
            v = CONT_W + CONT_STUB * c["stubbornness"]
            add(
                v,
                f"Your army is already on its way to {region_name(t) or t}; {('you hold to what you chose' if c['stubbornness'] > 0.2 else 'turning it now would waste the march')}.",
            )
        if k == "KEEP":
            if o["putoff"]:
                add(-0.2 + 0.2 * c["patience"], None)
            else:
                qy = min(rec.quiet_years(turn), 3)
                if c["patience"] < 0 and qy:
                    add(
                        -0.5 * -c["patience"] * qy,
                        f"You have waited {NUMBER_WORDS.get(qy, str(qy))} year{('s' if qy != 1 else '')} and you hate waiting.",
                    )
        if t in RULERS and t != F:
            r = 0.02 * diplo.get_rel(F, t)
            if k in ("WAR", "MARCH"):
                r = -r
            add(r, None)
        o["score"] = round(s, 4)
        o["fired"] = sorted(fired, key=lambda x: -abs(x[0]))
    return opts


def pick_top(cand):
    """The option taken when the model is not asked: the top score; among ties, KEEP if it is one."""
    best = round(cand[0]["score"], 4)
    tied = [o for o in cand if round(o["score"], 4) == best]
    keep = next((o for o in tied if o["kind"] == "KEEP" and (not o["putoff"])), None)
    return keep or tied[0]


def edit_distance(a, b):
    prev = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        cur = [i]
        for j, y in enumerate(b, 1):
            cur.append(min(prev[j] + 1, cur[-1] + 1, prev[j - 1] + (x != y)))
        prev = cur
    return prev[-1]


NUM_WORDS_ALL = {
    "one": 1,
    "two": 2,
    "three": 3,
    "four": 4,
    "five": 5,
    "six": 6,
    "seven": 7,
    "eight": 8,
    "nine": 9,
    "ten": 10,
    "eleven": 11,
    "twelve": 12,
    "twice": 2,
    "thrice": 3,
}
NUM_NOUNS = "(battles?|years?|wars?|cities|city|armies|army|times|talents|men|legions|defeats?|victories|victory|turns?|peoples?)"
CLAIM_GROUPS = [
    ("won", "win", "beat", "defeat", "victor"),
    ("lost", "loss", "defeat"),
    ("took", "captur", "taken", "seiz"),
    ("burn",),
    ("betray",),
]
EXEMPT_RE = re.compile("\\b(if|would|might|should|could|may|perhaps|unless)\\b|\\?", re.I)
NEG_RE = re.compile("\\b(no|not|never|without|nor|neither)\\b", re.I)
CLAUSE_RE = re.compile("[,;:]\\s*|\\s+(?:and|but|so|while|because|as|yet|then)\\s+", re.I)
PEOPLE_ADJ = {
    "Roman",
    "Romans",
    "Punic",
    "Greek",
    "Greeks",
    "Macedonian",
    "Macedonians",
    "Carthaginian",
    "Carthaginians",
    "Italian",
    "Italians",
    "Italic",
    "Gallic",
    "Etruscan",
    "Etruscans",
    "Epirote",
    "Epirotes",
    "Sicilian",
    "Sicilians",
    "Syracusan",
    "Syracusans",
    "Spartan",
    "Spartans",
    "Athenian",
    "Athenians",
    "Libyan",
    "Libyans",
    "Iberian",
    "Iberians",
    "Thracian",
    "Thracians",
    "Illyrian",
    "Illyrians",
    "Samnite",
    "Samnites",
    "Celtic",
    "Latin",
    "Latins",
}
PEOPLE_MORE = {
    "Syrian",
    "Syrians",
    "Persian",
    "Persians",
    "Parthian",
    "Parthians",
    "Egyptian",
    "Egyptians",
    "Seleucids",
    "Rhodian",
    "Rhodians",
    "Baktrian",
    "Baktrians",
    "Bactrian",
    "Bactrians",
    "Mede",
    "Medes",
    "Median",
    "Medians",
    "Scythian",
    "Scythians",
    "Galatian",
    "Galatians",
    "Gaul",
    "Gauls",
    "Celt",
    "Celts",
    "Armenian",
    "Armenians",
    "Cappadocian",
    "Cappadocians",
    "Bithynian",
    "Bithynians",
    "Pontic",
    "Cretan",
    "Cretans",
    "Cypriot",
    "Cypriots",
    "Phoenician",
    "Phoenicians",
    "Numidian",
    "Numidians",
    "Arab",
    "Arabs",
    "Arabian",
    "Arabians",
    "Nabataean",
    "Nabataeans",
    "Babylonian",
    "Babylonians",
    "Indian",
    "Indians",
    "Odrysian",
    "Odrysians",
    "Getae",
    "Dacian",
    "Dacians",
    "Pergamene",
    "Pergamenes",
    "Thessalian",
    "Thessalians",
    "Aetolian",
    "Aetolians",
    "Achaean",
    "Achaeans",
    "Boeotian",
    "Boeotians",
    "Corinthian",
    "Corinthians",
    "Tarentine",
    "Tarentines",
    "Campanian",
    "Campanians",
    "Lucanian",
    "Lucanians",
    "Ligurian",
    "Ligurians",
    "Massilian",
    "Massilians",
    "Lusitanian",
    "Lusitanians",
    "Celtiberian",
    "Celtiberians",
    "Sardinian",
    "Sardinians",
    "Corsican",
    "Corsicans",
    "Hellene",
    "Hellenes",
    "Hellenic",
    "Ionian",
    "Ionians",
    "Dorian",
    "Dorians",
}
PEOPLE_ENDINGS = (
    "n",
    "ns",
    "an",
    "ans",
    "ian",
    "ians",
    "ite",
    "ites",
    "ic",
    "s",
    "es",
    "ese",
    "i",
    "ene",
    "enes",
    "ean",
    "eans",
)
_PEOPLE_CULTURE = {}


def people_word(w, names):
    """True if w names a people, not a person or a place."""
    if w in PEOPLE_MORE:
        return True
    if "packs" not in _PEOPLE_CULTURE:
        try:
            _PEOPLE_CULTURE["packs"] = {r.get("_culture_name") for r in culture_pack_rows() if r.get("_culture_name")}
        except Exception:
            _PEOPLE_CULTURE["packs"] = set()
    cn = _PEOPLE_CULTURE["packs"] | {m.get("culture_name") for m in RULER_META_FILE.values() if m.get("culture_name")}
    if w in {x for c in cn for x in (c, c + "s")}:
        return True
    lw = w.lower()
    for n in names:
        for part in str(n).split():
            if not part[:1].isupper():
                continue
            p = part.lower()
            stems = {p}
            for cut in ("ia", "os", "us", "on", "ae", "ea", "a", "e", "o", "y"):
                if p.endswith(cut) and len(p) - len(cut) >= 3:
                    stems.add(p[: -len(cut)])
            for s in stems:
                if len(s) >= 3 and lw.startswith(s) and (lw[len(s) :] in PEOPLE_ENDINGS):
                    return True
    return False


def why_check(text, ctx, kind="why"):
    """Checks a ruler's reason for names, numbers, claims and repeats, then for later history."""
    if not text:
        return (text, None)
    brief, names = (ctx["brief"], ctx["names"])
    out = text
    for m in list(re.finditer("(?<![.!?]\\s)(?<!^)\\b([A-Z][a-z]{3,})\\b", text)):
        w = m.group(1)
        if w in names or w.lower() in {x.lower() for x in names} or w in PEOPLE_ADJ or people_word(w, names):
            continue
        best = min(((edit_distance(w, n), n) for n in names), default=(99, None))
        lim = 1 if len(w) <= 4 else 2
        if best[0] <= lim and best[1]:
            out = out.replace(w, best[1])
            continue
        return (text, f"you named {w}, who was not told to you")
    for m in re.finditer("\\b(\\d+)\\b", text):
        if m.group(1) not in re.findall("\\d+", brief):
            return (text, f"you used the number {m.group(1)}, which was not told to you")
    for m in re.finditer("\\b(" + "|".join(NUM_WORDS_ALL) + ")\\b\\s+" + NUM_NOUNS, text, re.I):
        w = m.group(1).lower()
        if w not in brief.lower() and str(NUM_WORDS_ALL[w]) not in re.findall("\\d+", brief):
            return (text, f"you said '{m.group(0)}', which was not told to you")
    sents = re.split("(?<=[.!?])\\s+", text)
    bsents = re.split("(?<=[.!?])\\s+", brief)
    if ctx.get("sheet"):
        bsents += re.split("(?<=[.!?])\\s+", ctx["sheet"])
    allnames = {n for n in NAMES.values()} | {name_of(f) for f in RULERS}
    sents = [c for s in sents for c in CLAUSE_RE.split(s) if c and c.strip()]
    for s in sents:
        if EXEMPT_RE.search(s) or NEG_RE.search(s):
            continue
        low = s.lower()
        for grp in CLAIM_GROUPS:
            if any((v in low for v in grp)):
                for n in allnames:
                    if n and re.search("\\b" + re.escape(n) + "\\b", s):
                        if not any(
                            (
                                re.search("\\b" + re.escape(n) + "\\b", b) and any((v in b.lower() for v in grp))
                                for b in bsents
                            )
                        ):
                            return (text, f"you said something about {n} ({grp[0]}) that was not told to you")
    if kind == "message" and ctx.get("last_msg"):
        if difflib.SequenceMatcher(None, out.lower(), ctx["last_msg"].lower()).ratio() >= 0.9:
            return (text, "that is the same message you sent last time")
    h = history_check(ctx.get("F"), out if kind == "why" else "", out if kind == "message" else "", ctx)
    if h:
        return (text, h)
    return (out, None)


def allowed_names(F, brief, sheet=""):
    names = {n for n in NAMES.values()} | {name_of(k) for k in RULERS} | {name_of(F), MEN[F]["label"]}
    for w in re.findall("\\b[A-Z][a-z]{3,}\\b", sheet or ""):
        names.add(w)
    for w in re.findall("\\b[A-Z][a-z]{3,}\\b", brief):
        names.add(w)
    for lab in list(names):
        names.update(lab.split())
    return {n for n in names if n}


def brief_lines(st, bands, rec):
    F = name_of(st["faction"])
    parts = ["Before you choose, keep in mind:"]
    ml = list(brain_memory(st["faction"], rec, st) or [])
    rl = rec.lines(st["turn"], F)
    if ml:
        rl = [l for l in rl if not (l.startswith("Against ") or "times in a row" in l)]
    rl = rl + ml
    if rl:
        parts.append("What you remember, in short:")
        parts += [f"- {l}" for l in rl]
    shown = [rule_text(t, bands[t]) for t in AXES if bands[t] != "mid"]
    if shown:
        parts.append("How you are, in a choice like this:")
        parts += [f"- {l}" for l in shown]
    return parts


def message_for(st, opts, bands, rec, extra_war=0, diplo=None):
    F = name_of(st["faction"])
    wn = [w["text"] for w in (diplo.world_news if diplo else []) if w["turn"] == st["turn"]]
    news = news_lines(st) + wn + list(brain_news(st, st["faction"], diplo) or [])
    parts = [
        "This has just come before you.",
        f"A new year begins, and you are asked what {F} should do about war and peace.",
    ]
    if news:
        parts.append("News from the past year: " + " ".join(news))
    parts.append(wars_sentence(st, extra_war))
    if army_lines(st):
        parts.append(" ".join(army_lines(st)))
    wl = world_lines(st, diplo)
    if wl:
        parts.append(wl[0] + " " + " ".join(wl[1:]))
    pend = diplo.open_for(st["faction"]) if diplo else []
    if pend:
        p = pend[0]
        last = diplo.life_left(p) <= 1
        parts.append(
            f"{name_of(p['frm'])} offers you {('peace' if p['type'] == 'peace' else p['type'])}"
            + (f''': "{p['message']}"''' if p.get("message") else ".")
            + (" This is the last time you may answer." if last else " You may put off your answer once.")
        )
    parts.append("\n".join(brief_lines(st, bands, rec)))
    lines = "\n".join((f"- {o['text']}" for o in opts))
    return "\n\n".join(parts) + f"\n\nYour options:\n{lines}\n\n{INSTRUCTION}"


def skipped_out(st, reason, status):
    return {
        "turn": st["turn"],
        "faction": st["faction"],
        "skipped": True,
        "reason": reason,
        "options": [],
        "removed": [],
        "tries": [],
        "chosen": None,
        "chosen_text": None,
        "used_default": False,
        "orders": [],
        "check_status": status,
        "source": "skipped",
        "scores": [],
        "shown_pid": None,
    }


def sheet_age(system):
    """The age the character sheet states: "so you are about 52", or "a Roman noble of about 52" for a generated character."""
    m = re.search("\\bso you are about (\\d+)\\b", system or "") or re.search(
        "\\bYou are [^.\\n]*? of about (\\d+)\\b", system or ""
    )
    return int(m.group(1)) if m else None


SPLIT_INSTRUCTION = "Answer in JSON: war_and_peace (one option from list 1, copied exactly), army (one option from list 2, copied exactly), why (one or two sentences, only facts you were told), message (one sentence to the other ruler if your war-and-peace choice sends one, else empty). Your army choice must fit your war-and-peace choice."


def shuffled(opts):
    import random

    out = list(opts)
    seed = hashlib.sha256("|".join((o["text"] for o in out)).encode()).digest()
    random.Random(int.from_bytes(seed[:8], "big")).shuffle(out)
    return out


def schema_split(dl, al, F=None, st=None):

    def obj(dtexts, atexts):
        return {
            "type": "object",
            "properties": {
                "war_and_peace": {"type": "string", "enum": dtexts},
                "army": {"type": "string", "enum": atexts},
                "why": {"type": "string", "maxLength": 240},
                "message": {"type": "string", "maxLength": 160},
            },
            "required": ["war_and_peace", "army", "why", "message"],
            "additionalProperties": False,
        }

    if not (F is not None and st is not None):
        return obj([o["text"] for o in dl], [o["text"] for o in al])
    branches = []
    for d in dl:
        fit = [a["text"] for a in al if pair_problem(F, st, d, a, al) is None] or [a["text"] for a in al]
        branches.append(obj([d["text"]], fit))
    return {"anyOf": branches}


def parse_split(raw, dl, al):
    """-> (war and peace option or None, army option or None, why, message, problem)."""
    if raw is None or not str(raw).strip():
        return (None, None, "", "", "your reply was empty")
    s = re.sub("^```(?:json)?\\s*|\\s*```$", "", str(raw).strip()).strip()
    try:
        d = json.loads(s)
    except ValueError:
        m = re.search("\\{.*\\}", s, re.S)
        try:
            d = json.loads(m.group(0)) if m else None
        except ValueError:
            d = None
    if not isinstance(d, dict):
        return (None, None, "", "", "your reply was not the JSON asked for")
    norm = lambda x: re.sub("[\\s.]+$", "", str(x).strip().strip("\"'")).lower()
    dh = next((o for o in dl if norm(o["text"]) == norm(d.get("war_and_peace", ""))), None)
    ah = next((o for o in al if norm(o["text"]) == norm(d.get("army", ""))), None)
    why = str(d.get("why", "")).strip().strip("\"'")[:240]
    msg = str(d.get("message", "")).strip().strip("\"'")[:160]
    if dh is None or ah is None:
        which = "war and peace" if dh is None else "army"
        return (dh, ah, why, msg, f"your {which} choice was not one of the options in its list, copied exactly")
    return (dh, ah, why, msg, None)


def decide(chat, st, system, rec, diplo=None, force_code=None):
    F, turn = (st["faction"], st["turn"])
    diplo = diplo if diplo is not None else Diplo()
    diplo.cur.setdefault(F, st)
    status, extra = war_check(st)
    sk = diplo.misc["skips"]
    if status == "gone":
        return skipped_out(st, "check=gone", status)
    if status == "unknown":
        if sk.get(F, 0) < SKIP_LIMIT:
            sk[F] = sk.get(F, 0) + 1
            return skipped_out(st, f"check={st.get('check')}", status)
        status = "unknown_briefed"
    else:
        sk[F] = 0
    if status in ("ok_extra", "mismatch", "unknown_briefed"):
        extra = extra or 1
    rec.note_state(st)
    tr = traits_of(system)
    rec.sheet_traits, rec.sheet_age = (tr, sheet_age(system))
    c = centred(tr)
    bands = {t: band(tr[t]) for t in AXES}
    if f"{turn}.{F}" not in diplo.done:
        diplo.decay(F, c["stubbornness"])
    pend = diplo.open_for(F)
    dl, al, illegal = enumerate_split(st, rec, diplo, c)
    score_options(st, rec, diplo, c, dl + al)
    dl, al = (shuffled(dl), shuffled(al))
    base = message_for(st, [], bands, rec, extra, diplo).split("\n\nYour options:")[0]
    base = base.replace(
        "should do about war and peace.", "should do about war and peace, and where its army should go.", 1
    )
    local = local_context_lines(F, st, system, al)
    if local:
        base += "\n\nWhat you know of the places named below:\n" + "\n".join((f"- {x}" for x in local))
    brief = (
        base
        + "\n\nTwo choices this year.\n\n1. War and peace (choose one):\n"
        + "\n".join((f"- {o['text']}" for o in dl))
        + "\n\n2. Your army (choose one):\n"
        + "\n".join((f"- {o['text']}" for o in al))
        + "\n\n"
        + SPLIT_INSTRUCTION
    )
    code_only = force_code or chat is None or diplo.misc["code_only_until"].get(F, 0) >= turn
    source, tries, why, message, why_source, repair = ("code", [], "", "", "code", None)
    dch = ach = None
    code_reason = force_code or ("no model" if chat is None else "breaker" if code_only else None)
    if code_only:
        dch, ach = code_pair(F, st, dl, al)
    else:
        diplo.misc["asked"][F] = turn
        diplo.misc["wake_next"].pop(F, None)
        schema = schema_split(dl, al, F, st)
        t0 = time.time()
        ctx = {
            "brief": brief,
            "names": allowed_names(F, brief, system),
            "sheet": system,
            "F": F,
            "last_msg": diplo.misc["last_msg"].get(F, ""),
        }
        problem, got, last_cross = (None, None, None)
        for attempt in range(1, MAX_ATTEMPTS + 1):
            left = BUDGET_S - (time.time() - t0)
            if attempt > 1 and left <= 0:
                break
            user = brief if attempt == 1 else brief + f"\n\nIn your last answer, {problem}. Answer again."
            model_enter()
            try:
                res = chat(
                    system,
                    user,
                    attempt,
                    fmt=schema,
                    timeout=max(1.0, min(TIMEOUT_S, left)),
                    num_predict=NUM_PREDICT_SPLIT,
                )
            except Exception as e:
                res = {"answer": "", "wall_s": round(time.time() - t0, 3), "error": f"{type(e).__name__}: {e}"[:200]}
            finally:
                model_exit()
            d_o, a_o, w, m, problem = parse_split(res.get("answer"), dl, al)
            cross = None
            if d_o is not None and a_o is not None and (not problem):
                cross = pair_problem(F, st, d_o, a_o, al)
                if cross:
                    problem, last_cross = (cross, (d_o, a_o))
            if d_o is not None and a_o is not None and (not problem):
                w2, flag = why_check(w, ctx, "why")
                if flag is None and d_o["kind"].endswith("_OFFER") and m:
                    m, flag = why_check(m, ctx, "message")
                w = w2
                if flag:
                    problem = flag
            tr_ = {
                "attempt": attempt,
                "user": user,
                "answer": res.get("answer"),
                "choice": f"{(d_o['text'] if d_o else None)} | {(a_o['text'] if a_o else None)}",
                "check_failed": problem is not None,
                "problem": problem,
                "wall_s": res.get("wall_s"),
            }
            if res.get("error"):
                tr_["error"] = res["error"]
            if cross:
                tr_["cross_rule"] = cross
            tries.append(tr_)
            if d_o is not None and a_o is not None and (not cross):
                got = (d_o, a_o, w, m)
            if not problem:
                break
            if time.time() - t0 >= BUDGET_S:
                break
        if got is not None:
            dch, ach, why, message = got
            source = "model"
            why_source = "model" if not problem else "code"
            if problem:
                why, message = ("", "")
            diplo.misc["fails"][F] = 0
        else:
            source = "fallback"
            fixed = repair_pair(F, st, last_cross[0], last_cross[1], al) if last_cross else None
            if fixed is not None:
                dch, ach, repair = (
                    last_cross[0],
                    fixed,
                    f"army choice changed by code from '{last_cross[1]['text']}' to '{fixed['text']}'",
                )
            else:
                dch, ach = code_pair(F, st, dl, al)
            diplo.misc["fails"][F] = diplo.misc["fails"].get(F, 0) + 1
            if diplo.misc["fails"][F] >= BREAKER_FAILS:
                diplo.misc["code_only_until"][F] = turn + BREAKER_TURNS
                diplo.misc["fails"][F] = 0
            if time.time() - t0 >= BUDGET_S:
                code_reason = "budget"
    if not why:
        why = dch["fired"][0][1] if dch["fired"] else f"{name_of(F)} chooses this course."
        why_source = "code"
    k = dch["kind"]
    orders = list(dch["orders"])
    orders += list(ach["orders"])
    shown_pid = pend[0]["id"] if pend else None
    by_ = "model" if source == "model" else "code"
    if dch.get("answer") == "decline":
        diplo.answer(dch["prop"], False, by_, turn)
    if k.endswith("_ACCEPT"):
        diplo.answer(dch["prop"], True, by_, turn)
    elif k.endswith("_DECLINE"):
        diplo.answer(dch["prop"], False, by_, turn)
    elif k == "PEACE_OFFER" and (not dch["direct"]):
        msg = message or f"{name_of(F)} offers you peace."
        p, _ = diplo.propose("peace", F, dch["target"], turn, msg, why)
        diplo.misc["last_msg"][F] = msg
        rec.note_diplo(turn, dch["target"], f"You offered peace to {name_of(dch['target'])}.")
        if p is None:
            orders = [o for o in orders if o not in dch["orders"]]
    elif k == "WAR":
        if dch["brk"]:
            diplo.record_break(F, dch["target"], turn)
            rec.note_diplo(turn, dch["target"], f"You broke your word to {name_of(dch['target'])} and went to war.")
        for p in diplo.proposals:
            if p["status"] == "open" and {p["frm"], p["to"]} == {F, dch["target"]}:
                diplo._close(p, "void", "code", turn, "war declared")
    stand = diplo.misc.setdefault("standing", {})
    if ach["kind"] in ("MARCH", "TAKE", "GUARD"):
        old = stand.get(F) or {}
        stand[F] = {"verb": ach["kind"].lower(), "region": ach["target"], "turn": turn, "owner": ach.get("owner")}
        stand[F]["army"] = old.get("army") if ach.get("cont") and (not ach.get("reissue")) else ach.get("army")
        if ach["kind"] in ("MARCH", "TAKE"):
            a = next((a for a in armies_of(st) if a.get("cqi") is not None and a["cqi"] == stand[F].get("army")), None)
            if a is not None:
                stand[F]["tile"] = [a["x"], a["y"]]
    elif ach["kind"] == "DEFEND":
        stand.pop(F, None)
    elif k == "WAR" and dch.get("aim") and (ach["kind"] == "KEEP"):
        stand[F] = {"verb": "march", "region": dch["aim"], "turn": turn, "owner": dch["target"]}
    nk = "war" if k == "WAR" else "peace" if k == "PEACE_OFFER" and dch["direct"] else "keep"
    text = f"{dch['text']} {ach['text']}"
    rec.note_choice(turn, text, nk, dch["target"] if nk != "keep" else None)
    opts = [[f"d{i + 1}", o["text"], o["orders"]] for i, o in enumerate(dl)] + [
        [f"a{i + 1}", o["text"], o["orders"]] for i, o in enumerate(al)
    ]
    return {
        "turn": turn,
        "faction": F,
        "skipped": False,
        "bands": bands,
        "check_status": status,
        "extra_wars": extra,
        "options": opts,
        "removed": [],
        "illegal": illegal,
        "tries": tries,
        "chosen": f"d{dl.index(dch) + 1}+a{al.index(ach) + 1}",
        "chosen_text": text,
        "chosen_diplo": dch["text"],
        "chosen_army": ach["text"],
        "kind": f"{k}+{ach['kind']}",
        "army_order": {"cqi": ach.get("army"), "turns": ach.get("turns")} if ach.get("info") else None,
        "repair": repair,
        "local_context": local,
        "reason": why,
        "used_default": source == "fallback",
        "source": source,
        "why_source": why_source,
        "decided_by": by_,
        "code_reason": code_reason,
        "brief": brief,
        "shown_pid": shown_pid,
        "scores": [
            [o["text"], o["score"], [f[1] for f in o["fired"][:3]]] for o in sorted(dl + al, key=lambda o: -o["score"])
        ],
        "orders": [f"t{turn} {o}" for o in orders],
        "message": message,
    }


def demo_md(out, st):
    F = st["faction"]
    head = f"### {name_of(F)}: {MEN[F]['label']}"
    if out.get("skipped") and out.get("reason") == "check=gone":
        return f"{head}\n\n{name_of(F)} has fallen: it has no lands and no armies left in the game, so he gives no more orders.\n"
    if out.get("skipped"):
        return f"{head}\n\nSkipped ({out.get('reason')}).\n"
    told = (out.get("brief") or "").split("\n\nYour options:")[0].replace("This has just come before you.\n\n", "")
    s = [
        head,
        "",
        "**Prompt:**",
        "",
        "> " + told.replace("\n", "\n> "),
        "",
    ]
    s.append(f"**Choice:** {out.get('chosen_text') or 'none'}")
    s.append("")
    src = "" if out.get("why_source") == "model" else f" ({out.get('why_source')})"
    s.append(f"**Reason{src}:** {out.get('reason') or 'none given'}")
    s.append("")
    s.append("**Orders sent to the game:** " + (", ".join(out["orders"]) if out.get("orders") else "none (no change)"))
    return "\n".join(s) + "\n"


class OllamaClient:
    def __init__(self, base, tag, num_ctx=16384, post=None):
        self.base, self.tag, self.num_ctx = (base.rstrip("/"), tag, num_ctx)
        self.post = post or self._post
        self.calls, self.log = (0, [])

    @staticmethod
    def _post(url, payload, timeout):
        import urllib.request

        req = urllib.request.Request(
            url,
            data=json.dumps(payload).encode(),
            headers={"Content-Type": "application/json", "User-Agent": "rome2-ai"},
        )
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return json.loads(r.read().decode())

    def payload(self, system, user, fmt, seed, num_predict=160):
        p = {
            "model": self.tag,
            "stream": False,
            "think": False,
            "keep_alive": -1,
            "messages": [{"role": "system", "content": system}, {"role": "user", "content": user}],
            "options": {"temperature": 0.4, "seed": seed, "num_predict": num_predict, "num_ctx": self.num_ctx},
        }
        if fmt is not None:
            p["format"] = fmt
        return p

    def chat(self, system, user, attempt=1, fmt=None, timeout=TIMEOUT_S, seed=0, num_predict=160):
        t0 = time.time()
        pl = self.payload(system, user, fmt, seed, num_predict)
        r, err = (None, None)
        for k in (1, 2):
            try:
                self.calls += 1
                r = self.post(self.base + "/api/chat", pl, timeout)
                err = None
                break
            except (ConnectionRefusedError, ConnectionResetError) as e:
                err = f"{type(e).__name__}: {e}"
            except OSError as e:
                reason = getattr(e, "reason", e)
                if isinstance(reason, (ConnectionRefusedError, ConnectionResetError)) and k == 1:
                    err = f"{type(reason).__name__}: {reason}"
                    continue
                err = f"{type(e).__name__}: {e}"
                break
        out = {"answer": "", "wall_s": round(time.time() - t0, 3)}
        if r is None:
            out["error"] = err or "no reply"
            return out
        msg = r.get("message", {}) or {}
        out.update(
            {
                "answer": msg.get("content", "") or "",
                "done_reason": r.get("done_reason"),
                "prompt_tokens": r.get("prompt_eval_count"),
                "out_tokens": r.get("eval_count"),
                "prompt_eval_s": (r.get("prompt_eval_duration") or 0) / 1000000000.0,
                "load_s": (r.get("load_duration") or 0) / 1000000000.0,
                "total_s": (r.get("total_duration") or 0) / 1000000000.0,
            }
        )
        if not out["answer"].strip():
            out["error"] = "empty reply"
        return out

    def warm_up(self, system, timeout=90.0):
        """Loads the model before turn 1."""
        r = self.chat(system, "Say OK.", 1, None, timeout, 0, num_predict=1)
        self.log.append({"warm_up": True, "wall_s": r["wall_s"], "load_s": r.get("load_s"), "error": r.get("error")})
        return r


def check_model(base, tag, model_id):
    import urllib.request

    tags = json.load(urllib.request.urlopen(base.rstrip("/") + "/api/tags", timeout=60))
    hit = [m for m in tags.get("models", []) if m.get("name") == tag or m.get("model") == tag]
    if not hit or not hit[0].get("digest", "").startswith(model_id):
        print(
            f"model check failed: {tag} digest {(hit[0].get('digest') if hit else None)} does not start with {model_id}",
            flush=True,
        )
        sys.exit(4)
    ver = json.load(urllib.request.urlopen(base.rstrip("/") + "/api/version", timeout=60))
    return {"tag": tag, "digest": hit[0]["digest"], "details": hit[0].get("details"), "ollama": ver.get("version")}


def preload():
    """Loads the slow inputs before turn 1."""
    out = {}
    for name, fn in (("ppd_map", ppd_map), ("brain_modules", brain_modules), ("generator_rows", generator_rows)):
        t0 = time.time()
        try:
            fn()
            out[name] = round(time.time() - t0, 2)
        except Exception as e:
            out[name] = f"{type(e).__name__}: {e}"[:120]
    out["ppd_err"], out["brain_err"] = (_PPD.get("err"), _BRAIN_MODS.get("err"))
    return out


def seed_of(key):
    return int(hashlib.sha256(key.encode()).hexdigest()[:8], 16)


SHEET_SOURCES = {}


def load_systems(prompts, bp=None, rc=None):
    """One sheet per ruler in RULERS (and every other character in MEN whose id is in prompts)."""
    systems = {}
    PLACEHOLDER_USED.clear()
    SHEET_SOURCES.clear()
    PROMPT_IDS.clear()
    PROMPT_IDS.update(prompts)
    for F, m in MEN.items():
        if F not in RULERS and m["man"] not in prompts and (F not in RULER_SHEETS):
            continue
        if F in RULERS and RULER_SHEETS.get(F):
            s, src = (RULER_SHEETS[F], "rulers.json")
        elif prompts.get(m["man"]):
            s, src = (prompts[m["man"]], "prompts.json")
        elif RULER_SHEETS.get(F):
            s, src = (RULER_SHEETS[F], "rulers.json")
        else:
            s, src = (None, "placeholder")
        SHEET_SOURCES[F] = src
        if src == "rulers.json" and F in STUB_SHEETS:
            PLACEHOLDER_USED.add(F)
        if s is None:
            s = placeholder_sheet(F)
            PLACEHOLDER_USED.add(F)
        elif bp is not None and src == "prompts.json":
            s = s.replace(bp.SYSTEM_RULES, rc.RULES)
            if not s.startswith(rc.RULES):
                print(f"rules line not replaced for {m['man']}", flush=True)
                sys.exit(7)
        traits_of(s)
        systems[F] = s
    return systems


LOG_LOCK = threading.Lock()


def log_event(out_dir, rec):
    with LOG_LOCK:
        with open(os.path.join(out_dir, "bridge_log.jsonl"), "a") as f:
            f.write(json.dumps(rec, ensure_ascii=False) + "\n")


def atomic_write(path, text):
    path = os.path.abspath(path)
    d = os.path.dirname(path)
    tmp = os.path.splitext(path)[0] + ".tmp"
    with open(tmp, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)
    fd = os.open(d, os.O_RDONLY)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)


def order_id(turn, faction, i, action):
    """<turn>.<faction>.<i>.<h>, h = first 8 hex of sha1 of "<faction> <action...>"; i counts from 1 within a ruler."""
    return f"{turn}.{faction}.{i}.{hashlib.sha1(f'{faction} {action}'.encode('utf-8')).hexdigest()[:8]}"


def orders_text(turn, load, rulers, lines):
    return (
        f"ORDERS v2 turn={turn} load={load} rulers={rulers}\n"
        + "".join((l + "\n" for l in lines))
        + f"END {len(lines)}\n"
    )


def move_aside(game_dir, name, folder):
    """Moves game_dir/name into game_dir/folder/ (late or stale); a name taken there gets a time suffix."""
    src = os.path.join(game_dir, name)
    if not os.path.exists(src):
        return False
    os.makedirs(os.path.join(game_dir, folder), exist_ok=True)
    dst = os.path.join(game_dir, folder, name)
    if os.path.exists(dst):
        dst += time.strftime(".%H%M%S") + f".{int(time.time() * 1000) % 1000:03d}"
    os.replace(src, dst)
    return True


class Status:
    """Written to bridge_status.txt by the heartbeat thread."""

    def __init__(self):
        self.lock = threading.Lock()
        self.d = {"turn": 0, "phase": "idle", "last_written": "none"}

    def set(self, **kw):
        with self.lock:
            self.d.update(kw)

    def get(self):
        with self.lock:
            return dict(self.d)


def read_kv(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return dict((l.rstrip("\n").split("=", 1) for l in f if "=" in l))
    except OSError:
        return None


def read_game_status(game_dir):
    """game_status.txt, or the one of game_status_a.txt / game_status_b.txt with the higher seq."""
    ab = [d for d in (read_kv(os.path.join(game_dir, n)) for n in ("game_status_a.txt", "game_status_b.txt")) if d]
    if ab:
        return max(ab, key=lambda d: int(d["seq"]) if d.get("seq", "").lstrip("-").isdigit() else -1)
    return read_kv(os.path.join(game_dir, "game_status.txt"))


MODEL_GRACE_S = 30.0
MODEL_CALLS = {"inflight": 0, "last_end": None}
MODEL_LOCK = threading.Lock()


def model_enter():
    with MODEL_LOCK:
        MODEL_CALLS["inflight"] += 1


def model_exit():
    with MODEL_LOCK:
        MODEL_CALLS["inflight"] = max(0, MODEL_CALLS["inflight"] - 1)
        MODEL_CALLS["last_end"] = time.time()


def model_busy(now=None):
    """True while a model request is in flight, or within MODEL_GRACE_S after the last one ended."""
    now = time.time() if now is None else now
    with MODEL_LOCK:
        return MODEL_CALLS["inflight"] > 0 or (
            MODEL_CALLS["last_end"] is not None and now - MODEL_CALLS["last_end"] < MODEL_GRACE_S
        )


class ScriptWatch:
    """Reports a stalled game: poll has not risen for dead_after seconds."""

    def __init__(self, dead_after=20.0):
        self.dead_after, self.poll, self.t_change, self.reported = (dead_after, None, None, False)
        self.busy_seen, self.frozen, self.turn, self.phase = (False, [], None, None)

    def take_frozen(self):
        out, self.frozen = (self.frozen, [])
        return out

    def step(self, gs, now, busy=False):
        if not gs:
            return None
        if gs.get("poll") != self.poll or self.t_change is None:
            if (
                self.t_change is not None
                and self.busy_seen
                and (not self.reported)
                and (self.phase in ("waiting", "applying", "ending"))
                and (now - self.t_change >= self.dead_after)
            ):
                self.frozen.append({"turn": self.turn, "seconds": round(now - self.t_change, 1)})
            self.poll, self.t_change, self.reported, self.busy_seen = (gs.get("poll"), now, False, False)
            self.turn, self.phase = (gs.get("turn"), gs.get("phase"))
            return None
        self.busy_seen = self.busy_seen or busy
        self.turn, self.phase = (gs.get("turn"), gs.get("phase"))
        if busy:
            return None
        if (
            gs.get("phase") in ("waiting", "applying", "ending")
            and (not self.reported)
            and (now - self.t_change >= self.dead_after)
        ):
            self.reported = True
            return gs.get("turn")
        return None


def heartbeat_loop(game_dir, out_dir, status, period, dead_after):
    beat, watch = (0, ScriptWatch(dead_after))
    while True:
        beat += 1
        st = status.get()
        try:
            atomic_write(
                os.path.join(game_dir, "bridge_status.txt"),
                f"pid={os.getpid()}\nbeat={beat}\nturn={st['turn']}\nphase={st['phase']}\nlast_written={st['last_written']}\n",
            )
            t = watch.step(read_game_status(game_dir), time.time(), model_busy())
            for fz in watch.take_frozen():
                log_event(
                    out_dir, {"event": "game_frozen", "turn": fz["turn"], "seconds": fz["seconds"], "during": "model"}
                )
                print(f"game_frozen turn={fz['turn']} {fz['seconds']} s (model call)", flush=True)
            if t is not None:
                log_event(
                    out_dir,
                    {"event": "script_dead", "turn": t, "utc": time.strftime("%Y-%m-%d %H:%M:%S", time.gmtime())},
                )
                print(f"script dead at turn {t}", flush=True)
        except Exception as e:
            print("heartbeat error:", e, flush=True)
        time.sleep(period)


def order_lines_multi(turn, orders, counters):
    """A ruler's orders may name the partner's faction (an accepted peace writes the pair's lines as one unit)."""
    out = []
    for o in orders:
        m = re.match("t%d (\\S+) (.+)$" % turn, o)
        fac, act = (m.group(1), m.group(2))
        counters[fac] = counters.get(fac, 0) + 1
        out.append(f"{o} #{order_id(turn, fac, counters[fac], act)}")
    return out


def peace_now(p, states, decided, all_lines, diplo, turn):
    """Ruler A (p['to']) has accepted ruler B's (p['frm']) offer of peace this turn."""
    A, Bk = (p["to"], p["frm"])
    out = []
    view = owner_view(diplo)
    stB = next((s for s in states if s["faction"] == Bk), None)
    tg = {t["region"]: t["owner"] for t in (stB or {}).get("targets", [])}
    owner_of = lambda reg: tg.get(reg) or view.get(reg)
    if Bk in decided:
        gone = [
            l
            for l in all_lines
            if (lambda m: m and m.group(1) == Bk and (owner_of(m.group(3)) == A))(
                re.match("t%d (\\S+) (march|take) (\\S+)" % turn, l)
            )
        ]
        if gone:
            all_lines[:] = [l for l in all_lines if l not in gone]
            diplo.notes.append(
                [
                    Bk,
                    turn,
                    A,
                    f"Your army's order against {name_of(A)} was called off: {name_of(A)} accepted your offer of peace.",
                ]
            )
            out.append(
                {
                    "event": "orders_dropped",
                    "turn": turn,
                    "faction": Bk,
                    "lines": gone,
                    "why": f"{A} accepted his offer of peace this turn",
                }
            )
    elif stB is not None:
        if stB.get("march") and owner_of(stB["march"]) == A:
            stB["march"] = None
        stB["at_war"] = [k for k in stB["at_war"] if k != A]
        stB["targets"] = [t for t in stB.get("targets", []) if t["owner"] != A]
        out.append({"event": "peace_same_turn", "turn": turn, "faction": Bk, "with": A})
    stand = diplo.misc.setdefault("standing", {})
    s = stand.get(Bk)
    if s and (s.get("owner") == A or owner_of(s.get("region")) == A):
        stand.pop(Bk, None)
    return out


def handle_turn(
    states,
    systems,
    records,
    chat_for,
    game_dir,
    out_dir,
    chime=False,
    cache=None,
    save=None,
    status=None,
    skip_check=None,
    diplo=None,
    first_seen=None,
):
    """Answers each ruler's STATE line of a turn and writes orders_t<T>.txt once, after all rulers."""
    turn = states[0]["turn"]
    load = max((s.get("load", 0) for s in states))
    cache = {} if cache is None else cache
    diplo = diplo if diplo is not None else Diplo()
    diplo.begin_turn(turn, states)
    for ev in world_changes(states, systems, records, diplo, turn):
        log_event(out_dir, ev)
    if status:
        status.set(turn=turn, phase="deciding")
    partial = os.path.join(game_dir, f"orders_t{turn}.partial")
    if os.path.exists(partial):
        os.remove(partial)
    all_lines, outs, handled, counters = ([], [], 0, {})
    decided = []
    t_turn0 = time.time()
    md = [f"\n## Year {turn}\n"]
    for F in RULERS:
        st = next((s for s in states if s["faction"] == F), None)
        if st is None:
            log_event(
                out_dir,
                {
                    "event": "decision",
                    "turn": turn,
                    "faction": F,
                    "skipped": True,
                    "reason": "no_state",
                    "orders": [],
                    "tries": [],
                    "cache_hit": False,
                },
            )
            continue
        if skip_check and st["key"] not in cache and skip_check(turn, F):
            if war_check(st)[0] in ("ok", "ok_extra", "mismatch"):
                records[F].note_state(st)
            records[F].entries.append(
                {
                    "turn": turn,
                    "kind": "choice",
                    "key": None,
                    "text": f"No decision was made (turn {turn} was skipped).",
                }
            )
            log_event(
                out_dir,
                {
                    "event": "decision",
                    "turn": turn,
                    "faction": F,
                    "skipped": True,
                    "reason": "turn_skipped",
                    "orders": [],
                    "tries": [],
                    "cache_hit": False,
                },
            )
            md.append(f"### {name_of(F)}: {MEN[F]['label']}\n\nNo decision: the game skipped this year.\n")
            handled += 1
            if save:
                save()
            continue
        t0 = time.time()
        if st["key"] in cache:
            out = copy.deepcopy(cache[st["key"]])
            out["cache_hit"] = True
        else:
            capped = time.time() - t_turn0 >= TURN_CAP_S
            out = decide(
                None if capped else chat_for(F, turn),
                st,
                systems[F],
                records[F],
                diplo,
                force_code="turn_cap" if capped else None,
            )
            out["cache_hit"] = False
            if capped:
                log_event(
                    out_dir,
                    {"event": "turn_cap", "turn": turn, "faction": F, "after_s": round(time.time() - t_turn0, 1)},
                )
            cache[st["key"]] = copy.deepcopy(out)
        out["seconds"] = round(time.time() - t0, 1)
        if not out["skipped"]:
            diplo.receiver_decided(F, turn, out.get("shown_pid"))
        for ev in list(diplo.events):
            if ev.get("event") == "answer" and ev.get("answer") == "accepted" and (ev.get("by") == F):
                p = diplo.get(ev.get("proposal"))
                if p and p["type"] == "peace":
                    for x in peace_now(p, states, decided, all_lines, diplo, turn):
                        log_event(out_dir, x)
        diplo.drain_notes(records)
        for ev in REFLECT_LOG:
            log_event(out_dir, ev)
        del REFLECT_LOG[:]
        for ev in diplo.events:
            log_event(out_dir, ev)
        diplo.events = []
        lines = order_lines_multi(turn, out["orders"], counters)
        all_lines += lines
        decided.append(F)
        handled += 1
        with open(partial, "a") as o:
            o.write(f"RULER {F} n={len(lines)}\n" + "".join((l + "\n" for l in lines)))
        out.update({"event": "decision", "orders_written_utc": time.strftime("%Y-%m-%d %H:%M:%S", time.gmtime())})
        log_event(out_dir, out)
        md.append(demo_md(out, st))
        outs.append(out)
        print(
            f"turn {turn} {F}: "
            + ("skipped" if out["skipped"] else f"{out['chosen']} {out.get('chosen_text')} ({out['source']}, {out['seconds']} s)")
            + (" (cached)" if out["cache_hit"] else ""),
            flush=True,
        )
        if save:
            save()
    atomic_write(
        os.path.join(game_dir, f"orders_t{turn}.txt"),
        orders_text(turn, load, handled, all_lines),
    )
    if status:
        status.set(
            turn=turn,
            phase="written",
            last_written=f"t{turn} {time.strftime('%H:%M:%S')}.{int(time.time() * 1000) % 1000:03d}",
        )
    with open(os.path.join(out_dir, "demo_log.md"), "a") as f:
        f.write("\n".join(md))
    print(f"turn {turn}: orders written ({len(all_lines)} lines)", flush=True)
    log_event(
        out_dir,
        {
            "event": "turn_time",
            "turn": turn,
            "seconds": round(time.time() - (first_seen if first_seen is not None else t_turn0), 1),
        },
    )
    if chime:
        try:
            import subprocess

            subprocess.run(["afplay", "/System/Library/Sounds/Glass.aiff"], timeout=5)
        except Exception as e:
            print("chime failed:", e, flush=True)
    return outs


def read_new_states(game_log, pos, seen):
    """New records since pos (STATE lines and TURN_SKIPPED / RELOAD / APPLY / STATE_META lines), in log order."""
    if not os.path.exists(game_log):
        return (pos, [])
    with open(game_log, "rb") as g:
        g.seek(pos)
        data = g.read()
    cut = data.rfind(b"\n")
    if cut < 0:
        return (pos, [])
    pos += cut + 1
    got = []
    for line in data[: cut + 1].decode("utf-8", errors="replace").split("\n"):
        r = parse_state(line.rstrip("\r")) or parse_meta(line.rstrip("\r"))
        if r is None:
            continue
        if r["kind"] == "META":
            METAS[r["turn"], r["faction"]] = {"n_game": r["n_game"], "n_list": r["n_list"]}
            continue
        if r["kind"] == "STATE":
            key = (r["load"], r["turn"], r["faction"], r["seq"])
            if key in seen:
                continue
            seen.add(key)
        got.append(r)
    return (pos, got)


def fake_chat_for(pick):

    def chat_for(F, turn):

        def chat(s, u, attempt, fmt=None, timeout=None, **kw):
            sec = u.split("Two choices this year.")[1]
            dpart, apart = sec.split("2. Your army (choose one):")
            dopts = [l[2:] for l in dpart.split("\n") if l.startswith("- ")]
            aopts = [l[2:] for l in apart.split("\n") if l.startswith("- ")]
            keep1 = next((t for t in dopts if t.startswith(("No new war", "Keep"))), dopts[0])
            dh = next((t for t in dopts if t.startswith(pick[F])), keep1) if F in pick else keep1
            want = pick.get(F + ".army")
            if want is None:
                want = "March" if dh.startswith("Declare war") else "Keep your armies"
            ah = next((t for t in aopts if t.startswith(want)), aopts[0])
            if pick.get(F + ".army") is None and dh.startswith("Declare war on "):
                ah = next(
                    (
                        t
                        for t in aopts
                        if t.startswith("March")
                        and t.endswith(f"only together with a war on {dh[len('Declare war on '):]}")
                    ),
                    next((t for t in aopts if t.startswith("Keep your armies")), ah),
                )
            return {
                "answer": json.dumps({"war_and_peace": dh, "army": ah, "why": "Fake brain.", "message": ""}),
                "wall_s": 0.0,
            }

        return chat

    return chat_for


def parse_picks(picks):
    return dict((p.split("=", 1) for p in picks.split(";") if "=" in p))


def save_records(records):
    return {
        F: dict(
            {"entries": r.entries, "pending": r.pending, "first_units": r.first_units},
            **{"mem": r.brain_mem} if getattr(r, "brain_mem", None) else {},
        )
        for F, r in records.items()
    }


def load_records(d):
    records = {F: Record() for F in MEN}
    for F, x in (d or {}).items():
        records.setdefault(F, Record())
        records[F].entries, records[F].pending = (x["entries"], tuple(x["pending"]) if x["pending"] else None)
        if x.get("mem"):
            records[F].brain_mem = x["mem"]
        records[F].first_units = x.get("first_units")
    return records


def once_fake(prompts_json, game_log, orders_file, out_dir, picks):
    os.makedirs(out_dir, exist_ok=True)
    chat_for = fake_chat_for(parse_picks(picks))
    state_path = os.path.join(out_dir, "fake_state.json")
    saved = json.load(open(state_path)) if os.path.exists(state_path) else {"pos": 0, "seen": [], "records": {}}
    systems = load_systems(json.load(open(prompts_json)))
    load_region_names()
    apply_seat(os.path.dirname(os.path.abspath(orders_file)))
    records = load_records(saved["records"])
    diplo = Diplo.from_json(saved.get("diplo"))
    seen = {tuple(x) for x in saved["seen"]}
    pos, recs = read_new_states(game_log, saved["pos"], seen)
    by_turn = {}
    for st in recs:
        if st["kind"] == "STATE":
            by_turn.setdefault(st["turn"], []).append(st)
    for t in sorted(by_turn):
        handle_turn(
            by_turn[t], systems, records, chat_for, os.path.dirname(os.path.abspath(orders_file)), out_dir, diplo=diplo
        )
    json.dump(
        {"pos": pos, "seen": sorted(seen), "records": save_records(records), "diplo": diplo.to_json()},
        open(state_path, "w"),
    )


def load_region_names():
    path = os.path.join(GAME_FILES, "text", "text__db__regions.loc.tsv")
    if os.path.exists(path):
        for line in open(path, encoding="utf-8", errors="replace"):
            bits = line.rstrip("\n").split("\t")
            if len(bits) >= 2 and bits[0].startswith("regions_onscreen_"):
                REGION_NAMES[bits[0][len("regions_onscreen_") :]] = bits[1]


def find_prompts(out_dir=None, first=()):
    rj = os.environ.get("RULERS_JSON")
    tried = [
        p
        for p in list(first)
        + [
            os.environ.get("PROMPTS_JSON"),
            os.path.join(os.path.dirname(rj), "prompts.json") if rj else None,
            os.path.join(out_dir, "prompts.json") if out_dir else None,
            os.path.join(ROOT, "characters", "rulers", "prompts.json"),
        ]
        if p
    ]
    for p in tried:
        if os.path.exists(p):
            return (json.load(open(p, encoding="utf-8")), p)
    if RULERS and all((RULER_SHEETS.get(F) for F in RULERS)):
        return ({}, None)
    raise SystemExit("no prompts.json found (tried " + ", ".join(tried) + ")")


def replay(folder, mode, prompts=None):
    """Feeds a session's from_game.log through handle_turn and compares each orders file byte for byte."""
    pj, _ = find_prompts(None, [prompts, os.path.join(folder, "prompts.json")])
    systems = load_systems(pj)
    load_region_names()
    AUTOPLAY["on"] = os.path.exists(os.path.join(folder, "autoplay_on.txt"))
    apply_seat(folder)
    _, recs = read_new_states(os.path.join(folder, "from_game.log"), 0, set())
    by_turn = {}
    for st in recs:
        if st["kind"] == "STATE":
            by_turn.setdefault(st["turn"], []).append(st)
    mism = []
    no_decision = set()
    skip_check = None
    if mode == "cached":
        decisions = {}
        with open(os.path.join(folder, "bridge_log.jsonl")) as f:
            for line in f:
                r = json.loads(line)
                if r.get("event") == "decision" and r.get("tries"):
                    decisions.setdefault((r["turn"], r["faction"]), r)
                elif r.get("event") == "decision" and r.get("reason") == "turn_skipped":
                    no_decision.add((r["turn"], r["faction"]))
        skip_check = lambda t, F: (t, F) in no_decision and (t, F) not in decisions

        def chat_for(F, turn):

            def chat(s, u, attempt, fmt=None, timeout=None, **kw):
                rec = decisions[turn, F]["tries"][attempt - 1]
                if rec["user"] != u:
                    mism.append((turn, F, attempt))
                return {"answer": rec["answer"], "wall_s": rec.get("wall_s")}

            return chat

    else:
        chat_for = fake_chat_for({F: "Declare war" for F in RULERS})
    tmp = tempfile.mkdtemp(prefix="replay_")
    records = load_records(None)
    cache = {}
    diplo = Diplo()
    same = diff = 0
    for t in sorted(by_turn):
        handle_turn(by_turn[t], systems, records, chat_for, tmp, tmp, cache=cache, skip_check=skip_check, diplo=diplo)
        if mode != "cached":
            continue
        new = open(os.path.join(tmp, f"orders_t{t}.txt")).read()
        old = next(
            (
                open(p).read()
                for p in (os.path.join(folder, f"orders_t{t}.txt"), os.path.join(folder, "late", f"orders_t{t}.txt"))
                if os.path.exists(p)
            ),
            None,
        )
        if new == old:
            same += 1
            print(f"replay t{t}: same")
        else:
            diff += 1
            print(f"replay t{t}: DIFFERENT" + (" (no recorded file)" if old is None else ""))
            if old is not None:
                print("".join(difflib.unified_diff(old.splitlines(True), new.splitlines(True), "recorded", "replayed")))
    print(f"replay {mode}: turns={len(by_turn)} same={same} different={diff} brief_mismatches={len(mism)} out={tmp}")
    return (len(by_turn), same, diff, len(mism))


def names_check(game_log):
    keys = set()
    for line in open(game_log, encoding="utf-8", errors="replace"):
        m = re.search("FactionTurnStart (\\S+) ", line)
        if m:
            keys.add(m.group(1))
        m = re.search("\\| faction=(\\S+) \\| at_war=(\\S*)", line)
        if m:
            keys.add(m.group(1))
            keys.update((x for x in m.group(2).split(",") if x))
    bad = unnamed_keys(keys)
    print(
        f"names_check: {len(keys)} faction keys, names from {NAMES_SOURCE}, {len(bad)} without a real name"
        + (": " + ", ".join(bad[:40]) + (" ..." if len(bad) > 40 else "") if bad else "")
    )
    return len(bad)


def run(base, game_log, orders_file, out_dir, tag, model_id):
    game_dir = os.path.dirname(os.path.abspath(orders_file))
    os.makedirs(out_dir, exist_ok=True)
    meta = check_model(base, tag, model_id)
    try:
        sys.path.insert(0, BRAIN)
        import prompt as bp
        import recall as rc
    except ImportError:
        bp = rc = None
    systems = load_systems(find_prompts(out_dir)[0], bp, rc)
    load_region_names()
    client = OllamaClient(base, tag)

    def chat_for(F, turn):

        def chat(s, u, attempt, fmt=None, timeout=TIMEOUT_S, **kw):
            return client.chat(
                s,
                u,
                attempt,
                fmt,
                timeout,
                seed_of(f"v8|{MEN[F]['man']}|t{turn}|a{attempt}"),
                num_predict=kw.get("num_predict", 160),
            )

        return chat

    poll = float(os.environ.get("POLL_S", "2"))
    heartbeat = float(os.environ.get("HEARTBEAT_S", "2"))
    dead_after = float(os.environ.get("DEAD_AFTER_S", "20"))
    first_wait = float(os.environ.get("FIRST_WAIT_S", "20"))
    meta.update(
        {
            "started_utc": time.strftime("%Y-%m-%d %H:%M:%S", time.gmtime()),
            "men": MEN,
            "autoplay": None,
            "region_names": len(REGION_NAMES),
            "rulers": list(RULERS),
            "rulers_source": RULERS_SOURCE,
            "placeholder_sheets": sorted(PLACEHOLDER_USED),
            "names_source": NAMES_SOURCE,
            "budget_s": BUDGET_S,
            "bridge_md5": hashlib.md5(open(os.path.abspath(__file__), "rb").read()).hexdigest(),
        }
    )
    state_path = os.path.join(game_dir, "bridge_state.json")
    saved = None
    if os.path.exists(state_path):
        try:
            saved = json.load(open(state_path))
        except ValueError:
            saved = None
        if saved and saved.get("stopped"):
            saved = None
    records = load_records(None)
    cache, skipped, waiting = ({}, set(), {})
    diplo = Diplo()
    if saved:
        pos, seen = (saved["pos"], {tuple(x) for x in saved["seen"]})
        cache, skipped = (saved["cache"], set(saved["skipped"]))
        records = load_records(saved["records"])
        diplo = Diplo.from_json(saved.get("diplo"))
        for t, lines in saved["waiting"].items():
            waiting[int(t)] = [s for s in (parse_state(l) for l in lines) if s]
    else:
        pos, seen = (os.path.getsize(game_log) if os.path.exists(game_log) else 0, set())
        for name in sorted(os.listdir(game_dir)):
            if re.fullmatch("orders_t\\d+\\.txt", name):
                move_aside(game_dir, name, "stale")
    meta["warm"] = preload()
    meta["resumed"] = bool(saved)
    AUTOPLAY["on"] = os.path.exists(os.path.join(game_dir, "autoplay_on.txt"))
    meta["autoplay"] = AUTOPLAY["on"]
    meta["seat"] = apply_seat(game_dir)
    log_event(out_dir, {"event": "start", **meta, "sheet_sources": dict(SHEET_SOURCES)})
    with open(os.path.join(out_dir, "demo_log.md"), "a") as f:
        f.write(
            "# Campaign log\n"
        )
    print(
        "bridge ready",
        {k: meta[k] for k in ("rulers", "rulers_source", "names_source", "placeholder_sheets")},
        flush=True,
    )
    status = Status()
    threading.Thread(
        target=heartbeat_loop, args=(game_dir, out_dir, status, heartbeat, dead_after), daemon=True
    ).start()
    first = next(iter(systems.values()))
    w = client.warm_up(first)
    log_event(out_dir, {"event": "warm_up", "wall_s": w["wall_s"], "load_s": w.get("load_s"), "error": w.get("error")})
    S = {"pos": pos}

    def save_state(stopped=False):
        atomic_write(
            state_path,
            json.dumps(
                {
                    "pos": S["pos"],
                    "seen": sorted(seen),
                    "cache": cache,
                    "skipped": sorted(skipped),
                    "stopped": stopped,
                    "waiting": {str(t): [s["line"] for s in v] for t, v in waiting.items()},
                    "records": save_records(records),
                    "diplo": diplo.to_json(),
                }
            ),
        )
        atomic_write(os.path.join(out_dir, "diplo_state.json"), json.dumps(diplo.to_json(), indent=1))

    first_seen = {t: time.time() for t in waiting}

    def note_skip(r):
        skipped.add(r["turn"])
        log_event(
            out_dir,
            {
                "event": "skipped",
                "turn": r["turn"],
                "load": r["load"],
                "reason": r["reason"],
                "utc": time.strftime("%Y-%m-%d %H:%M:%S", time.gmtime()),
            },
        )
        moved = move_aside(game_dir, f"orders_t{r['turn']}.txt", "late")
        print(
            f"TURN_SKIPPED t{r['turn']} ({r['reason']})" + (": orders file moved to late/" if moved else ""), flush=True
        )

    def skip_check(turn, F):
        """Whether the game log already has TURN_SKIPPED for this turn."""
        _, rs = read_new_states(game_log, S["pos"], set(seen))
        for r in rs:
            if r["kind"] == "TURN_SKIPPED" and r["turn"] is not None and (r["turn"] not in skipped):
                note_skip(r)
        return turn in skipped

    while True:
        S["pos"], recs = read_new_states(game_log, S["pos"], seen)
        for r in recs:
            k = r["kind"]
            if k == "STATE":
                waiting.setdefault(r["turn"], []).append(r)
                first_seen.setdefault(r["turn"], time.time())
            elif k == "TURN_SKIPPED" and r["turn"] is not None:
                if r["turn"] not in skipped:
                    note_skip(r)
            elif k in ("RELOAD", "APPLY"):
                log_event(out_dir, {"event": k.lower(), **{a: b for a, b in r.items() if a != "kind"}})
        if recs:
            save_state()
        for t in sorted(waiting):
            if len({s["faction"] for s in waiting[t]}) == len(RULERS) or time.time() - first_seen[t] > first_wait:
                handle_turn(
                    waiting[t],
                    systems,
                    records,
                    chat_for,
                    game_dir,
                    out_dir,
                    chime=True,
                    cache=cache,
                    save=save_state,
                    status=status,
                    skip_check=skip_check,
                    diplo=diplo,
                    first_seen=first_seen.get(t),
                )
                del waiting[t], first_seen[t]
                if t in skipped:
                    move_aside(game_dir, f"orders_t{t}.txt", "late")
                save_state()
        if os.path.exists(os.path.join(game_dir, "stop.txt")) and (not waiting):
            status.set(phase="idle")
            save_state(stopped=True)
            log_event(out_dir, {"event": "stop"})
            print("stop.txt: bridge stops", flush=True)
            return
        time.sleep(poll)


if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "names_check":
        sys.exit(1 if names_check(sys.argv[2]) else 0)
    elif cmd == "once_fake":
        once_fake(*sys.argv[2:7])
    elif cmd == "run":
        run(*sys.argv[2:8])
    elif cmd == "replay":
        args = sys.argv[2:]
        pf = args[args.index("--prompts") + 1] if "--prompts" in args else None
        n, same, diff, bm = replay(args[0], "fake" if "--fake-brain" in args else "cached", pf)
        sys.exit(1 if diff or bm else 0)
