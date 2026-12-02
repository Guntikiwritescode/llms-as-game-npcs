"""Battle cultures from a JSON config (like mods/templates/battle/battle_doctrine.json), for commander/hq.py.

Usage: python3 cultures.py check CONFIG.json            (validate; print each culture's merged doc and doctrine word count)
       python3 cultures.py run CONFIG.json HQ_ARGS...   (install, then run hq.main(HQ_ARGS))
"""

import copy
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
COMMANDER = os.path.join(HERE, "commander")
sys.path.insert(0, COMMANDER)
import personas
from personas import LEAD, MAX_ADDED

CHOICES = {"second": ("behind", "flanks")}
TRAIT_KEYS = ("initiative", "boldness", "discipline")
BUILTIN = ("rome", "macedon", "carthage")
BUILTIN_SIDES = tuple(personas.MD)
_SAVED = {}
_NAMES = {}


def display(f):
    if not _NAMES:
        try:
            _NAMES.update(json.load(open(os.path.join(ROOT, "game", "data", "names.json"), encoding="utf-8"))["names"])
        except (OSError, ValueError, KeyError):
            _NAMES["-"] = "-"
    return _NAMES.get(f) or " ".join(w.capitalize() for w in str(f).replace("rom_", "", 1).split("_") if w)


def builtin_doctrine(culture):
    """Doctrine of a built-in culture, or None."""
    p = os.path.join(personas.DOCTRINE_DIR, "%s.md" % culture)
    return doctrine_text(p) if os.path.exists(p) else None


def _mods():
    import hq_wings, hq_general

    return hq_wings, hq_general


class ConfigError(ValueError):
    pass


def doctrine_text(path):
    """Doctrine text of a file; ConfigError if empty or too long."""
    body = [l.strip() for l in open(path, encoding="utf-8").read().splitlines() if l.strip() and not l.startswith("#")]
    text = " ".join(body)
    if not text:
        raise ConfigError(f"doctrine {path} is empty")
    n = len((LEAD + text).split())
    if n > MAX_ADDED:
        raise ConfigError(
            f"doctrine {path} adds {n} words (limit {MAX_ADDED}: at most {MAX_ADDED - len(LEAD.split())} words of text)"
        )
    return text


def load_config(path):
    W, G = _mods()
    try:
        d = json.load(open(path, encoding="utf-8"))
    except (OSError, ValueError) as e:
        raise ConfigError(f"{path}: {e}")
    base_dir = os.path.dirname(os.path.abspath(path))
    out = {"cultures": {}, "factions": {}, "personas": {}, "source": os.path.abspath(path)}
    builtin = set(_SAVED.get("culture_keys") or W.CULTURE)
    for c, e in (d.get("cultures") or {}).items():
        if not isinstance(e, dict) or not c.isidentifier() or c in builtin:
            raise ConfigError(f"culture {c!r}: must be a new name (not one of {sorted(builtin)}) with an object")
        base = e.get("base", "rome")
        if base not in builtin:
            raise ConfigError(f"culture {c}: base {base!r} is not one of {sorted(builtin)}")
        doc = copy.deepcopy((_SAVED.get("CULTURE") or W.CULTURE)[base])
        for k, v in (e.get("doc") or {}).items():
            if k not in doc:
                raise ConfigError(f"culture {c}: unknown doc field {k!r} (fields: {sorted(doc)})")
            old = doc[k]
            if isinstance(old, bool):
                if not isinstance(v, bool):
                    raise ConfigError(f"culture {c}: {k} must be true or false")
            elif isinstance(old, (int, float)):
                if isinstance(v, bool) or not isinstance(v, (int, float)) or v < 0:
                    raise ConfigError(f"culture {c}: {k} must be a number of 0 or more")
                v = float(v)
            elif k in CHOICES and v not in CHOICES[k]:
                raise ConfigError(f"culture {c}: {k} must be one of {CHOICES[k]}")
            doc[k] = v
        mean = dict((_SAVED.get("MEAN") or W.Traits.MEAN).get(base, W.Traits.MEAN["rome"]))
        for k, v in (e.get("traits_mean") or {}).items():
            if k not in TRAIT_KEYS or isinstance(v, bool) or not isinstance(v, (int, float)) or not 0 <= v <= 1:
                raise ConfigError(f"culture {c}: traits_mean {k} must be one of {TRAIT_KEYS} with a value from 0 to 1")
            mean[k] = float(v)
        plan_from = e.get("plan_from", "rome")
        if plan_from not in ("rome", "macedon", "carthage"):
            raise ConfigError(f"culture {c}: plan_from must be rome, macedon or carthage")
        plan = dict(e.get("plan") or {})
        for k, v in plan.items():
            if k == "contingencies":
                if not isinstance(v, list) or len(v) > 4 or any(x not in G.CONTINGENCIES for x in v):
                    raise ConfigError(f"culture {c}: contingencies must be at most 4 of {sorted(G.CONTINGENCIES)}")
            elif k == "say":
                if not isinstance(v, str) or len(v) > 120:
                    raise ConfigError(f"culture {c}: say must be text of at most 120 characters")
            elif k not in G.PLAN_FIELDS or v not in G.PLAN_FIELDS[k]:
                raise ConfigError(f"culture {c}: plan {k}={v!r} is not allowed (fields: {G.PLAN_FIELDS})")
        dt = None
        if e.get("doctrine"):
            p = e["doctrine"] if os.path.isabs(e["doctrine"]) else os.path.join(base_dir, e["doctrine"])
            if not os.path.exists(p):
                raise ConfigError(f"culture {c}: doctrine file {p} not found")
            dt = doctrine_text(p)
        out["cultures"][c] = {
            "doc": doc,
            "mean": mean,
            "plan_from": plan_from,
            "plan": plan,
            "doctrine_text": dt,
            "base": base,
        }
    for f, c in (d.get("factions") or {}).items():
        if c not in out["cultures"] and c not in builtin:
            raise ConfigError(f"faction {f}: culture {c!r} is neither in the config nor built in")
        out["factions"][f] = c
    for f, p in (d.get("personas") or {}).items():
        if not isinstance(p, str) or not p.strip():
            raise ConfigError(f"persona of {f} must be text")
        out["personas"][f] = p.strip()
    return out


def install(cfg, hq=None):
    """Add the config's cultures to hq; cfg is a path or a loaded config."""
    if isinstance(cfg, str):
        cfg = load_config(cfg)
    uninstall()
    W, G = _mods()
    if hq is None:
        hq = sys.modules.get("hq")
        if hq is None:
            import hq
    _SAVED.update(
        CULTURE=copy.deepcopy(W.CULTURE),
        culture_keys=set(W.CULTURE),
        MEAN=copy.deepcopy(W.Traits.MEAN),
        w_culture_of=W.culture_of,
        g_default_plan=G.default_plan,
        hq=hq,
        cfg=cfg,
    )
    if hq is not None:
        _SAVED.update(hq_culture_of=hq.culture_of, hq_default_plan=hq.default_plan, hq_load_personas=hq.load_personas)
    orig_culture_of, orig_plan = W.culture_of, G.default_plan
    for c, e in cfg["cultures"].items():
        W.CULTURE[c] = copy.deepcopy(e["doc"])
        W.Traits.MEAN[c] = dict(e["mean"])

    def culture_of(faction):
        return cfg["factions"].get(faction) or orig_culture_of(faction)

    def default_plan(culture, traits):
        e = cfg["cultures"].get(culture)
        if e is None:
            return orig_plan(culture, traits)
        p = orig_plan(e["plan_from"], traits)
        p.update(copy.deepcopy(e["plan"]))
        return p

    W.culture_of, G.default_plan = culture_of, default_plan
    if hq is not None:
        orig_personas = hq.load_personas

        def load_personas(rulers_dir, f1, f2):
            mine = {f for f in (f1, f2) if f in cfg["factions"] or f in cfg["personas"]}
            if not mine:
                return orig_personas(rulers_dir, f1, f2)
            out = {}
            for a, me, foe in ((1, f1, f2), (2, f2, f1)):
                c = cfg["factions"].get(me)
                if me in mine and (cfg["personas"].get(me) or me not in BUILTIN_SIDES or c in cfg["cultures"]):
                    e = cfg["cultures"].get(c)
                    dt = e["doctrine_text"] if e else (builtin_doctrine(c) if c in BUILTIN else None)
                    p = cfg["personas"].get(me) or f"You command the army of {display(me)}."
                    out[a] = p + ((LEAD + dt) if dt else "")
                else:  # the other side, or a built-in ruler with no config persona
                    out[a] = _ruler_persona(rulers_dir, me, foe) or f"You command the army of {display(me)}."
            return out

        hq.culture_of, hq.default_plan, hq.load_personas = culture_of, default_plan, load_personas
    return cfg


def _ruler_persona(rulers_dir, me, foe):
    try:
        return personas.persona(rulers_dir, me, foe, enemy_name=None if foe in personas.MD else display(foe))
    except Exception as e:
        print("personas: %s (plain one used)" % e, file=sys.stderr)
        return None


def uninstall():
    if not _SAVED:
        return
    W, G = _mods()
    W.CULTURE.clear()
    W.CULTURE.update(_SAVED["CULTURE"])
    W.Traits.MEAN.clear()
    W.Traits.MEAN.update(_SAVED["MEAN"])
    W.culture_of, G.default_plan = _SAVED["w_culture_of"], _SAVED["g_default_plan"]
    hq = _SAVED.get("hq")
    if hq is not None:
        hq.culture_of, hq.default_plan, hq.load_personas = (
            _SAVED["hq_culture_of"],
            _SAVED["hq_default_plan"],
            _SAVED["hq_load_personas"],
        )
    _SAVED.clear()


def main(argv):
    if len(argv) < 2 or argv[0] not in ("check", "run"):
        print(__doc__)
        return 2
    try:
        cfg = load_config(argv[1])
    except ConfigError as e:
        print("refused:", e)
        return 1
    if argv[0] == "check":
        for c, e in cfg["cultures"].items():
            print(
                f"culture {c} (base {e['base']}, plan from {e['plan_from']}): doc {json.dumps(e['doc'], sort_keys=True)}"
            )
            print(
                f"  traits mean {e['mean']}; plan overrides {e['plan']}; doctrine "
                + (f"{len(e['doctrine_text'].split())} words" if e["doctrine_text"] else "none")
            )
        print("factions", cfg["factions"])
        print("config ok")
        return 0
    _mods()
    import hq

    install(cfg, hq)
    return hq.main(argv[2:])


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
