#!/usr/bin/env python3
r"""Builds the cai_personalities table with two extra rows (tw_brain_carthage, tw_brain_macedon; none for Rome).
Usage: build_cai_pack.py --schema schema_rom2.ron [--db DIR] [--out DIR]
  schema_rom2.ron: RPFM's Rome II schema, https://github.com/Frodo45127/rpfm-schemas/blob/master/schema_rom2.ron
  DIR (--db, default game/files/db_extract/data_rome2.pack/db): the game's cai_* tables, extracted with
    python3 game/pack_read.py extract ".../Total War Rome II/TotalWarRome2Data/data/data_rome2.pack" 'db\cai_' game/files/db_extract/data_rome2.pack
  --out (default research/personality/out): writes tw_brain_cai_personalities (a db file)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import db_tables

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DB = os.path.join(ROOT, 'game', 'files', 'db_extract', 'data_rome2.pack', 'db')
SCHEMA = None
TABLE = 'cai_personalities_tables'
VERSION = 10

# field -> (linked table, its key column). None = no linked table; the value must already occur in a base-game row.
LINKS = {
    'agent_distribution_profile_key': ('cai_agent_distribution_profiles', 'key'),
    'agent_recruitment_profile_key': ('cai_agent_recruitment_profiles', 'key'),
    'budget_policy_key': ('cai_personalities_budget_policies', 'key'),
    'character_skill_tree_manager_key': None,
    'military_aggressiveness_policy': ('cai_military_aggressiveness_policies', 'key'),
    'military_behaviour_policy': ('cai_military_behaviour_policies', 'key'),
    'reliability_policy_key': ('cai_personalities_reliability_policies', 'key'),
    'religious_conversion_policy': ('cai_personalities_religious_conversion_policies', 'key'),
    'technology_manager_key': None,
    'diplomatic_component': ('cai_personality_diplomatic_components', 'id'),
    'strategic_component': ('cai_personality_strategic_components', 'id'),
    'cultural_component': ('cai_personality_cultural_components', 'id'),
    'deal_evaluation_component': ('cai_personality_deal_evaluation_components', 'id'),
    'deal_generation_component': ('cai_personality_deal_generation_components', 'id'),
    'construction_system_policy': ('cai_personalities_construction_system_policies', 'key'),
    'task_management_system_task_generation_profile': ('cai_personalities_task_management_system_task_generator_profiles', 'key'),
    'negotiation_component': ('cai_personality_negotiation_components', 'id'),
    'income_allocation_policy': ('cai_personalities_income_allocation_policies', 'key'),
    'occupation_decision_component': ('cai_personality_occupation_decision_components', 'id'),
}


# New row key -> (base-game row to copy, fields to override).
MIXES = {
    'tw_brain_carthage': ('playable_carthaginian', {
        'strategic_component': 'strategic_opportunist', 'diplomatic_component': 'historian',
        'reliability_policy_key': 'cai_prp_medium', 'budget_policy_key': 'militaristic',
        'deal_evaluation_component': 'strength_driven', 'military_aggressiveness_policy': 'cai_pmap_very_high'}),
    'tw_brain_macedon': ('playable_greek', {
        'strategic_component': 'reckless', 'diplomatic_component': 'default',
        'reliability_policy_key': 'cai_prp_medium', 'budget_policy_key': 'militaristic',
        'deal_evaluation_component': 'warlike', 'military_aggressiveness_policy': 'cai_pmap_very_high'}),
}


def table_file(db, table):
    d = os.path.join(db, table)
    files = sorted(os.listdir(d))
    name = table[:-len('_tables')]
    return os.path.join(d, name if name in files else files[0])


def base_path():
    return table_file(DB, TABLE)


def load_base():
    ron = open(SCHEMA).read()
    vs = db_tables.schema_versions(ron, TABLE)
    version, names, rows = db_tables.read(base_path(), vs)
    assert version == VERSION, version
    return vs[version], names, rows


def make_rows(names, base_rows):
    k = names.index('key')
    by = {r[k]: r for r in base_rows}
    out = []
    for key, (src, over) in MIXES.items():
        assert key not in by, 'key already in base table: ' + key
        row = list(by[src])
        for f, v in over.items():
            row[names.index(f)] = v
        row[k] = key
        row[names.index('allowed_for_random_selection')] = False
        out.append(row)
    return out


def link_keys(table, col):
    ron = open(SCHEMA).read()
    vs = db_tables.schema_versions(ron, table + '_tables')
    _, names, rows = db_tables.read(table_file(DB, table + '_tables'), vs)
    return {r[names.index(col)] for r in rows}


def check_links(names, rows, base_rows):
    """Returns a list of problems (empty = every key exists in its linked table)."""
    bad = []
    cache = {}
    for f, link in LINKS.items():
        i = names.index(f)
        if link:
            if link not in cache:
                cache[link] = link_keys(*link)
            valid = cache[link]
            where = link[0] + '.' + link[1]
        else:
            valid = {r[i] for r in base_rows}
            where = 'a base-game cai_personalities row'
        for r in rows:
            if r[i] not in valid:
                bad.append('%s: %s=%r not in %s' % (r[names.index('key')], f, r[i], where))
    return bad


def main():
    global SCHEMA, DB
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out')
    args = sys.argv[1:]
    for flag in ('--schema', '--db', '--out'):
        if flag in args:
            v = args[args.index(flag) + 1]
            if flag == '--schema': SCHEMA = v
            elif flag == '--db': DB = v
            else: out = v
    if not SCHEMA:
        raise SystemExit(__doc__)
    os.makedirs(out, exist_ok=True)
    fields, names, base_rows = load_base()
    rows = make_rows(names, base_rows)
    bad = check_links(names, rows, base_rows)
    if bad:
        print('link check failed')
        for b in bad: print('  ' + b)
        sys.exit(1)
    path = os.path.join(out, 'tw_brain_cai_personalities')
    db_tables.write(path, VERSION, b'', rows, fields)


if __name__ == '__main__':
    main()
