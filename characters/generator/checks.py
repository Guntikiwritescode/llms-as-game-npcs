import re
from collections import Counter
from generate import (value_range, faction_active, home_rulers, FIGHTS, FIGHTING_ROLES, is_mine, side_of,
                      party_name, is_noble, could_be_father, could_be_brothers, led_by, entry_no, ruler,
                      home_ruler_word, lesson_pool, hedged, outcome)


def named_entries(ch, types=('real',)):
    return {p['entry'] for p in ch['past'] if p['type'] in types}


def life_signature(ch):
    """Ordinary and local events, matched by kind and five-year age band."""
    return {(p['id'], p['age'] // 5) for p in ch['past'] if p['type'] in ('life', 'local')}


def full_overlap(a, b):
    sa, sb = named_entries(a) | life_signature(a), named_entries(b) | life_signature(b)
    return len(sa & sb) / len(sa | sb) if sa | sb else 0.0


def overlap(a, b):
    sa, sb = named_entries(a), named_entries(b)
    if not sa and not sb:
        return 0.0
    return len(sa & sb) / len(sa | sb)


def same_band(a, b, band):
    return (a['culture'] == b['culture'] and a['class'] == b['class']
            and abs(a['age'] - b['age']) <= band)


def faction_at(ch, year):
    for a in ch.get('allegiance', []):
        if a['from_bc'] >= year >= a['to_bc']:
            return a['faction']
    return None


def check_character(ch, sheet_text, pack, common, events, others=()):
    fails = []
    # years away with an army all year (service_away_all_year cultures)
    away_years = set()
    if pack.get('service_away_all_year'):
        away_years = {q['year_bc'] for q in ch['past'] if q['type'] == 'real' and q.get('role') in FIGHTING_ROLES
                      and q['kind'] in FIGHTS and q['region'] != ch['home_region']}
    rule = common['age_rule']
    birth = ch['year_bc'] + ch['age']
    srv_max = pack['serving']['ages'][1]
    for p in ch['past']:
        if 'year_bc' in p and 'age' in p and p['age'] != birth - p['year_bc']:
            fails.append(f"{p.get('entry') or p.get('id')}: age {p['age']} does not match birth year {birth} BC")
        if p.get('year_bc', 10**6) < ch['year_bc']:
            fails.append(f"{p.get('entry') or p.get('id')} ({p['year_bc']} BC) is after he appears ({ch['year_bc']} BC)")
        if p.get('rank_step'):
            step = next((s for s in pack.get('rank_steps', []) if s['rank'] == p['rank_step']), None)
            if step and p['age'] < step['ages'][0]:
                fails.append(f"office or command at age {p['age']}, below the youngest age {step['ages'][0]}")
            if step and p['age'] > step['ages'][1]:
                fails.append(f"office or command at age {p['age']}, above the oldest age {step['ages'][1]}")
        if p['type'] == 'allegiance' and p.get('how') == 'army_switch':
            if faction_at(ch, p['year_bc']) != p['to'] or faction_at(ch, p['year_bc'] + 1) != p['from']:
                fails.append(f"'army went over' at {p['entry']} does not match who he served before and after")
        if p['type'] not in ('real', 'news'):
            continue
        e = events.by_entry.get(p['entry'])
        if e is None:
            fails.append(f"event {p['entry']} does not exist")
            continue
        if e['year_bc'] != p['year_bc']:
            fails.append(f"event {p['entry']} has the wrong year")
        if p['age'] < 0:
            fails.append(f"not yet born at {p['entry']}")
        if p['type'] == 'news':
            if p['age'] < common['news']['min_age']:
                fails.append(f"too young ({p['age']}) to remember news of {p['entry']}")
            continue
        if p['role'] in ('soldier', 'officer', 'senior officer') and e['kind'] not in FIGHTS:
            fails.append(f"'{p['role']}' at {p['entry']}, which is a {e['kind']}, not a fight")
        if p['role'] == 'marched in' and e['kind'] != 'triumph':
            fails.append(f"marched in {p['entry']}, which is not a triumph")
        if p['role'] not in FIGHTING_ROLES + ('at home when it happened', 'travelling there when it happened'):
            fails.append(f"role '{p['role']}' at {p['entry']} is not allowed (generated men never command recorded battles)")
            continue
        need = {'at home when it happened': 10, 'travelling there when it happened': 10}.get(p['role'], rule.get(p['role'], rule['soldier']))
        if p['age'] < need:
            fails.append(f"too young ({p['age']}) to be a {p['role']} at {p['entry']}")
        if p.get('region') and p['region'] != e['region']:
            fails.append(f"{p['entry']} placed in {p['region']}, but it happened in {e['region']}")
        att = common['attendance']
        if p['role'] in ('at home when it happened', 'travelling there when it happened') and not e['witnessable']:
            fails.append(f"saw {p['entry']}, which is marked as not witnessable")
        if p['role'] in FIGHTING_ROLES and p['role'] != 'marched in' and p['age'] > srv_max:
            fails.append(f"fought at {p['entry']} aged {p['age']}, past his culture's service age ({srv_max})")
        if p['role'] in ('officer', 'senior officer') and not is_noble(ch):
            fails.append(f"{ch['class']} as {p['role']} at {p['entry']}: only nobles are officers")
        if p['role'] == 'officer' and p['age'] >= rule['senior officer'] \
                and sum(1 for q in ch['past'] if q.get('rank_step') and q['year_bc'] >= p['year_bc']) >= 2:
            fails.append(f"plain officer at {p['entry']} after his second office or command")
        if e.get('no_survivors') and p['role'] in FIGHTING_ROLES and party_name(pack, p['faction'], e) == e['no_survivors']:
            fails.append(f"fought at {p['entry']}, where his side had no survivors")
        if p['role'] == 'at home when it happened':
            if e['kind'] not in att['home_kinds']:
                fails.append(f"'saw from home' a {e['kind']} ({p['entry']}): only civic events can be seen from home")
            if e['region'] != ch['home_region']:
                fails.append(f"'at home' for {p['entry']}, which was not in his home region")
            if 'home_rulers' in pack and faction_at(ch, p['year_bc']) and \
                    faction_at(ch, p['year_bc']) not in home_rulers(pack, p['year_bc']):
                fails.append(f"'at home' for {p['entry']} while serving abroad")
            if p['year_bc'] in away_years:
                fails.append(f"'at home' for {p['entry']} in a year he was fighting abroad")
        if p['role'] == 'at home when it happened' and e['kind'] == 'triumph':
            for q in ch['past']:
                qe = events.by_entry.get(q.get('entry')) if q['type'] == 'real' and q['role'] in ('soldier', 'officer', 'senior officer') else None
                if qe and q['year_bc'] in (p['year_bc'], p['year_bc'] + 1):
                    foes = qe['side_b'] if q.get('side') == 'a' else qe['side_a'] if q.get('side') == 'b' else set()
                    if (e['parties'] - {q['faction']}) & foes:
                        fails.append(f"watched the triumph {p['entry']} from home, though he had just fought that people ({q['entry']})")
                        break
        if p['role'] == 'travelling there when it happened' and (e['kind'] not in att['home_kinds'] or e['kind'] == 'triumph'):
            fails.append(f"'saw while travelling' a {e['kind']} ({p['entry']}): only civic events")
        if p['role'] == 'senior officer' and sum(1 for q in ch['past'] if q.get('rank_step') and q['year_bc'] >= p['year_bc']) < 2:
            fails.append(f"senior officer at {p['entry']} before he held senior rank")
        if p['role'] == 'marched in':
            if not pack.get('triumphs'):
                fails.append(f"marched in the triumph {p['entry']}: triumphs were Roman, and he is not")
            fought = [q for q in ch['past'] if q['type'] == 'real' and q['kind'] in FIGHTS
                      and q['year_bc'] in (p['year_bc'], p['year_bc'] + 1)]
            ok = False
            for q in fought:
                qe = events.by_entry.get(q['entry'])
                if not qe:
                    continue
                foes = qe['side_b'] if q.get('side') == 'a' else qe['side_a'] if q.get('side') == 'b' else set()
                if (e['parties'] - {p['faction']}) & foes and led_by(qe, e['generals']):
                    ok = True
            if not ok:
                fails.append(f"marched in the triumph {p['entry']} without fighting that people, that year or the year before, in a fight led by the general who triumphed")
        if p['role'] in FIGHTING_ROLES:
            if not is_mine(pack, p['faction'], e):
                fails.append(f"fought at {p['entry']} for {p['faction']}, who was not part of it")
            elif p['role'] != 'marched in' and (e['side_a'] or e['side_b']):
                if side_of(pack, p['faction'], e) is None:
                    fails.append(f"fought at {p['entry']} for {p['faction']}, who was on neither side")
                elif p.get('side') != side_of(pack, p['faction'], e):
                    fails.append(f"at {p['entry']} put on side {p.get('side')}, but his house was on side {side_of(pack, p['faction'], e)}")
            served = {faction_at(ch, p['year_bc']), faction_at(ch, p['year_bc'] + 1)}
            if p['faction'] not in served:
                fails.append(f"fought at {p['entry']} for {p['faction']}, but did not serve them that year")
        if p['role'] == 'travelling there when it happened':
            trips = [q for q in ch['past'] if q['type'] == 'life' and q.get('region') == p['region']
                     and q['year_bc'] == p['year_bc']]
            if not trips:
                fails.append(f"saw {p['entry']} while travelling, but made no journey there that year")
    by_year = {}
    for p in ch['past']:
        if p['type'] == 'real' and p['role'] in FIGHTING_ROLES:
            by_year.setdefault(p['year_bc'], []).append(p)
    for y, ps in by_year.items():
        regions = {p['region'] for p in ps if p['kind'] in FIGHTS}
        if len(regions) > 1:
            fails.append(f"fought in {len(regions)} different regions in {y} BC ({', '.join(sorted(regions))})")
        if sum(p['kind'] in FIGHTS for p in ps) > common['attendance']['max_military_per_year']:
            fails.append(f"too many fights in {y} BC")
        if sum(p['kind'] == 'triumph' for p in ps) > 1:
            fails.append(f"marched in more than one triumph in {y} BC")
    al = ch.get('allegiance', [])
    for a in al:
        if a['to_bc'] is None or a['from_bc'] < a['to_bc']:
            fails.append(f"service span {a['from_bc']}-{a['to_bc']} BC ({a['faction']}) runs backwards")
    if al and al[-1]['to_bc'] != ch['year_bc']:
        fails.append(f"service runs to {al[-1]['to_bc']} BC, but he appears in {ch['year_bc']} BC")
    if al and al[0]['from_bc'] > ch['year_bc'] + ch['age']:
        fails.append(f"service starts in {al[0]['from_bc']} BC, before his birth")
    for a, b in zip(al, al[1:]):
        if a['to_bc'] is not None and b['from_bc'] != a['to_bc'] - 1:
            fails.append(f"service spans overlap or leave a gap: {a['faction']} to {a['to_bc']}, then {b['faction']} from {b['from_bc']}")
    if 'faction_spans' in pack:
        for a in ch.get('allegiance', []):
            bad = [y for y in range(a['from_bc'], a['to_bc'] - 1, -1)
                   if not faction_active(pack, events, a['faction'], y)]
            if bad:
                fails.append(f"served {a['faction']} in {max(bad)}-{min(bad)} BC, when that house no longer took men")
    step_years = sorted((p['year_bc'] for p in ch['past'] if p.get('rank_step')), reverse=True)
    if any(a - b < 3 for a, b in zip(step_years, step_years[1:])):
        fails.append(f"offices or commands less than 3 years apart ({step_years})")
    for p in ch['past']:
        if p['type'] == 'life' and p['id'] == 'election' and p['year_bc'] in step_years:
            fails.append(f"lost an election in {p['year_bc']} BC, the year he won office")
    steps = sum(1 for p in ch['past'] if p.get('rank_step'))
    need_steps = sum(1 for s in pack.get('rank_steps', []) if s['rank'] <= ch['rank'])
    if steps < need_steps:
        fails.append(f"rank {ch['rank']} ({ch['rank_name']}) but only {steps} of {need_steps} offices or commands in his past")
    rows = {r['id']: r for r in pack['life_table']}
    lr = common['life_rules']
    for rid, row in rows.items():
        ys = sorted((p['year_bc'] for p in ch['past'] if p['type'] == 'life' and p['id'] == rid and not p.get('note')),
                    reverse=True)
        limit = 1 if row.get('once') else row.get('max_times')
        if limit and len(ys) > limit:
            fails.append(f"life event '{rid}' happened {len(ys)} times (limit {limit})")
        for other in row.get('not_same_year_as', []):
            oys = {p['year_bc'] for p in ch['past'] if p['type'] == 'life' and p['id'] == other}
            if set(ys) & oys:
                fails.append(f"life events '{rid}' and '{other}' in the same year")
        cool = row.get('cooldown', lr['cooldown'].get(rid, lr['default_cooldown']))
        if any(a - b < cool for a, b in zip(ys, ys[1:])):
            fails.append(f"life event '{rid}' repeats within {cool} years")
        if row.get('travel'):
            if any(p.get('region') == ch['home_region'] for p in ch['past'] if p['type'] == 'life' and p['id'] == rid):
                fails.append("a journey to his own home region")
    if not ch.get('fears'):
        fails.append('no fears')
    if not ch.get('lessons') and ch['age'] >= 16:
        fails.append('no lessons')
    lived = {p['entry'] for p in ch['past'] if p.get('entry')}
    told = {s['entry'] for s in ch.get('told_stories', [])}
    for l in ch.get('lessons', []):
        src = l['from_entry']
        if not (src in lived or src.startswith('his own life') or
                (src.startswith('told by his father, ') and src.split(', ', 1)[1] in told)):
            fails.append(f"lesson '{l['lesson']}' comes from {src}, which is not in his past")
    alive = 0
    for p in sorted([p for p in ch['past'] if p['type'] == 'life' and p['id'] in ('child_born', 'child_lost')],
                    key=lambda p: (-p['year_bc'], p['id'] != 'child_born')):
        alive += 1 if p['id'] == 'child_born' else -1
        if alive < 0:
            fails.append(f"a child died in {p['year_bc']} BC, but no child of his was alive")
            break
    sides = {}
    for p in ch['past']:
        if p['type'] == 'real' and p['role'] in FIGHTING_ROLES and p.get('side'):
            if sides.setdefault(p['entry'], p['side']) != p['side']:
                fails.append(f"on both sides of {p['entry']}")
    for p in ch['past']:
        row = rows.get(p.get('id')) if p['type'] == 'life' else None
        if row:
            if not row['ages'][0] <= p['age'] <= row['ages'][1]:
                fails.append(f"life event '{p['id']}' at age {p['age']}, outside its ages {row['ages']}")
            if row.get('after_war'):
                wy = events.war_years.get(faction_at(ch, p['year_bc']), set())
                if p['year_bc'] not in wy and p['year_bc'] + 1 not in wy:
                    fails.append(f"life event '{p['id']}' in {p['year_bc']} BC, with no war that year or the year before")
    for p in ch['past']:
        if p['type'] != 'public':
            continue
        if p['year_bc'] in away_years:
            fails.append(f"public life at home in {p['year_bc']} BC, a year he was fighting abroad")
        f = faction_at(ch, p['year_bc'])
        if 'home_rulers' in pack and f and f not in home_rulers(pack, p['year_bc']):
            fails.append(f"public life at home in {p['year_bc']} BC while serving abroad")
    for entry, n in Counter(p['entry'] for p in ch['past'] if p['type'] == 'real').items():
        if n > 1:
            fails.append(f"{entry} appears {n} times in his past")
    for a in ch['past']:
        if a['type'] == 'allegiance' and a.get('how') == 'army_switch':
            for p in ch['past']:
                if p['type'] == 'real' and p['role'] in FIGHTING_ROLES and p['year_bc'] == a['year_bc'] and (
                        p['entry'] == a['entry'] or (p['faction'] == a['to'] and entry_no(p['entry']) < entry_no(a['entry']))):
                    fails.append(f"fought at {p['entry']} for {p['faction']}, but his army went over only at {a['entry']}")
    stayed = {a['entry'] for a in ch['past'] if a['type'] == 'allegiance' and a.get('how') == 'stayed'}
    for a in ch['past']:
        if a['type'] == 'allegiance' and a.get('how') in ('army_switch', 'successor') and a.get('entry') in stayed:
            fails.append(f"stayed loyal when the army went over at {a['entry']}, but also went over through it")
    templates = {r['id']: r['text'] for r in pack['life_table'] if not r.get('travel')}
    templates.update({r['id']: r['text'] for r in pack.get('rank_steps', [])})
    pub_templates = {r['id']: r['text'] for r in pack.get('public_life', [])}
    for p in ch['past']:
        if p['type'] == 'life' and '{ruler}' in templates.get(p['id'], ''):
            f = faction_at(ch, p['year_bc'])
            word = ruler(pack, f, p['year_bc']) if f else home_ruler_word(pack, None, p['year_bc'])
            if p['text'] != templates[p['id']].replace('{ruler}', word):
                fails.append(f"'{p['text']}' in {p['year_bc']} BC: he would have said '{word}'")
        if p['type'] == 'public':
            rid = p['entry'].rsplit('-', 1)[-1]
            if '{ruler}' in pub_templates.get(rid, ''):
                word = home_ruler_word(pack, faction_at(ch, p['year_bc']), p['year_bc'])
                if p['text'] != pub_templates[rid].replace('{ruler}', word):
                    fails.append(f"'{p['text']}' in {p['year_bc']} BC: he would have said '{word}'")
    for p in ch['past'] + ch.get('told_stories', []):
        if p.get('type', 'told') in ('real', 'news', 'told'):
            e = events.by_entry.get(p.get('entry'))
            if e and p.get('description') != e['description']:
                fails.append(f"{p['entry']}: description differs from the event list")
            if e and bool(p.get('hedged')) != hedged(common, e['description']):
                fails.append(f"{p['entry']}: the 'sources unsure' mark does not match the record")
    pub_rows = {r['id']: r for r in pack.get('public_life', [])}
    for p in ch['past']:
        if p['type'] == 'public':
            row = pub_rows.get(p['entry'].rsplit('-', 1)[-1])
            if row is None or not p['entry'].startswith(f"public-{pack['culture']}-{ch['home_region']}-"):
                fails.append(f"public life '{p['text']}' is not from his own city's list")
            elif ch['home_region'] not in row.get('regions', [ch['home_region']]):
                fails.append(f"public life '{p['text']}' does not happen in his home region")
            elif '{ruler}' not in row['text'] and p['text'] != row['text']:
                fails.append(f"public life text '{p['text']}' differs from its list")
    if pack['allegiance']['type'] == 'fixed' and any(a['faction'] != pack['allegiance']['fixed'] for a in al):
        fails.append(f"served someone other than {pack['allegiance']['fixed']}")
    changes = Counter()
    for a in ch['past']:
        if a['type'] != 'allegiance' or a.get('how') == 'stayed':
            continue
        y = a['year_bc']
        span_from = pack.get('faction_spans', {}).get(a.get('from'), {})
        late = a.get('how') == 'successor' and span_from.get('handover') != 'start' and y != ch['year_bc']
        changes[y - 1 if late else y] += 1
        if a.get('how') == 'army_switch':
            ev = events.by_entry.get(a.get('entry'))
            if ev is None or ev['switch_from'] != a.get('from') or ev['switch_to'] != a.get('to'):
                fails.append(f"army went over at {a.get('entry')}, but the event list records no such switch")
            elif 'home_rulers' in pack:
                last = sorted([q for q in ch['past'] if q['type'] == 'real' and q.get('role') in FIGHTING_ROLES
                               and q['kind'] in FIGHTS and y < q['year_bc'] <= y + 3], key=lambda q: q['year_bc'])
                if last:
                    where = last[0]['region']
                elif a.get('from') in home_rulers(pack, y):
                    where = ch['home_region']
                else:
                    where = None
                if where is None or where != ev['region']:
                    fails.append(f"went over with the army at {a['entry']} ({ev['region']}), but he was not with that army")
        if a.get('how') in ('by choice', 'gone', 'joined the game faction', 'army_switch'):
            if faction_at(ch, y) != a.get('to') or faction_at(ch, y + 1) not in (a.get('from'), None):
                fails.append(f"change of service in {y} BC ({a.get('from')} to {a.get('to')}) does not match his spans")
        if a.get('how') == 'successor':
            spans = pack.get('faction_spans', {})
            if spans.get(a.get('from'), {}).get('to') != y:
                fails.append(f"{a.get('from')}'s house did not end in {y} BC")
            if a.get('from') not in (faction_at(ch, y), faction_at(ch, y + 1)) or \
                    a.get('to') not in (faction_at(ch, y), faction_at(ch, y - 1)):
                fails.append(f"hand-over in {y} BC ({a.get('from')} to {a.get('to')}) does not match his spans")
    for y, n in changes.items():
        if n > 1:
            fails.append(f"{n} changes of service in {y} BC (one house a year)")
    want = pack['rank_names'][ch['rank']] if is_noble(ch) else ch['class']
    if ch['rank_name'] != want:
        fails.append(f"rank name '{ch['rank_name']}' does not match rank {ch['rank']} ('{want}')")
    if sum(1 for p in ch['past'] if p.get('rank_step')) > sum(1 for x in pack.get('rank_steps', []) if x['rank'] <= ch['rank']):
        fails.append(f"more offices or commands in his past than rank {ch['rank']} has")
    for p in ch['past'] + ch.get('told_stories', []):
        e = events.by_entry.get(p.get('entry'))
        if e and (p.get('type') == 'real' or 'from' in p) and p.get('outcome', 'unclear') != outcome(e, p.get('side')):
            fails.append(f"{p['entry']}: outcome '{p.get('outcome')}' does not match the record")
    if pack.get('armies_by_commander'):
        per_year = {}
        for p in ch['past']:
            if p['type'] == 'real' and p['role'] in ('soldier', 'officer', 'senior officer') and p['entry'] in events.by_entry:
                per_year.setdefault(p['year_bc'], []).append(events.by_entry[p['entry']])
        for y, es in per_year.items():
            named = [set(e['commanders']) for e in es if e['commanders']]
            if named and not set.intersection(*named):
                fails.append(f"in {y} BC he fought in armies under different commanders ({'; '.join(sorted('/'.join(sorted(n)) for n in named))})")
            if named and any(not e['commanders'] for e in es):
                fails.append(f"in {y} BC he fought both under a named commander and in fights that name none (two armies)")
    serving = set(ch.get('serving_years', []))
    who_rows = {r['id']: r for r in pack['life_table'] + pack.get('local_events', [])}
    marriages = [p['year_bc'] for p in ch['past'] if p['type'] == 'life' and p['id'] == 'marriage']
    for p in ch['past']:
        row = who_rows.get(p.get('id')) if p['type'] in ('life', 'local') and not p.get('note') else None
        if not row:
            continue
        who, y = row['who'], p['year_bc']
        if who in ('serving', 'serving_officer') and 'serving_years' in ch and y not in serving:
            fails.append(f"'{p['text']}' in {y} BC, a year he was not serving")
        if who in ('noble', 'serving_officer') and not is_noble(ch):
            fails.append(f"'{p['text']}' is for nobles only")
        if who == 'married' and not any(m >= y for m in marriages):
            fails.append(f"'{p['text']}' in {y} BC, before he married")
        if who.startswith('rank>=') and ch['rank'] < int(who[6:]):
            fails.append(f"'{p['text']}' needs rank {who[6:]} or above")
    for a in ch['past']:
        if a['type'] == 'allegiance' and a.get('how') == 'army_switch':
            if birth - a['year_bc'] > srv_max or ('serving_years' in ch and a['year_bc'] not in serving):
                fails.append(f"went over with the army at {a['entry']}, but he was not serving that year")
    order = [p['rank_step'] for p in sorted((p for p in ch['past'] if p.get('rank_step')), key=lambda p: -p['year_bc'])]
    if order != sorted(order):
        fails.append(f"offices or commands out of order ({order})")
    for s in al:
        span = pack.get('faction_spans', {}).get(s['faction'], {})
        if span.get('to') is not None and s['from_bc'] == span['to'] and not str(s['how']).startswith(('his leader was gone [', 'went over with the army', 'joined')):
            fails.append(f"joined {s['faction']} in {s['from_bc']} BC, the year that house ended")
    for p in ch['past']:
        if p['type'] == 'real' and p['role'] == 'at home when it happened' and p['kind'] == 'triumph':
            gens = events.by_entry[p['entry']]['generals'] if p['entry'] in events.by_entry else []
            if any(led_by(events.by_entry[q['entry']], gens) for q in ch['past'] if q['type'] == 'real'
                   and q['role'] in ('soldier', 'officer', 'senior officer') and q['entry'] in events.by_entry
                   and q['year_bc'] in (p['year_bc'], p['year_bc'] + 1)):
                fails.append(f"watched from home the triumph {p['entry']} of a general he had just fought under")
    if 'serving_years' in ch:
        for p in ch['past']:
            if p['type'] == 'real' and p['role'] in ('soldier', 'officer', 'senior officer') and p['year_bc'] not in serving:
                fails.append(f"fought at {p['entry']} in {p['year_bc']} BC, a year he was not serving")
    for a in ch['past']:
        if a['type'] == 'allegiance' and a.get('how') == 'stayed' and a.get('entry') in events.by_entry:
            ev = events.by_entry[a['entry']]; y = a['year_bc']
            recent = sorted([q for q in ch['past'] if q['type'] == 'real' and q.get('role') in FIGHTING_ROLES
                             and q['kind'] in FIGHTS and y < q['year_bc'] <= y + 3], key=lambda q: q['year_bc'])
            where = recent[0]['region'] if recent else (ch['home_region'] if ev['switch_from'] in home_rulers(pack, y) else None)
            if where != ev['region'] or birth - y > srv_max or ('serving_years' in ch and y not in serving):
                fails.append(f"'stayed loyal' at {a['entry']} ({ev['region']}), but he was not with that army")
    lived_real = {p['entry'] for p in ch['past'] if p['type'] == 'real'}
    for p in ch['past']:
        if p['type'] == 'news' and p['entry'] in lived_real:
            fails.append(f"heard as news {p['entry']}, an event he was at")
    for a in ch['past']:
        if a['type'] != 'allegiance' or a.get('how') != 'successor' or not a.get('entry'):
            continue
        ev = events.by_entry.get(a['entry'])
        if ev is None:
            fails.append(f"passed to a new house through {a['entry']}, which does not exist")
            continue
        y = a['year_bc']
        for p in ch['past']:
            if p['type'] == 'real' and p['role'] in FIGHTING_ROLES and p['year_bc'] == y and p.get('faction') == a.get('from'):
                if p['entry'] == a['entry'] and ev['switch_from']:
                    fails.append(f"fought at {p['entry']}, the event through which his army went over")
                elif ev['year_bc'] == y and entry_no(p['entry']) > entry_no(a['entry']):
                    fails.append(f"fought for {a.get('from')} at {p['entry']}, after he had passed on at {a['entry']}")
        tup = next((t for t in pack.get('faction_spans', {}).get(a.get('from'), {}).get('successors', [])
                    if t[3] == a['entry'] and t[0] == a.get('to')), None)
        if tup is None:
            fails.append(f"passed from {a.get('from')} to {a.get('to')} through {a['entry']}, which is not one of that house's ends")
            continue
        if a['text'] not in tup[2:3] + tup[4:5]:
            fails.append(f"hand-over text at {a['entry']} is not one of the pack's texts")
        with_army = a['text'] == tup[2] and len(tup) >= 5
        if ev['switch_from'] and with_army:
            recent = sorted([p for p in ch['past'] if p['type'] == 'real' and p['role'] in FIGHTING_ROLES and p['kind'] in FIGHTS
                             and y <= p['year_bc'] <= y + 3], key=lambda p: p['year_bc'])
            if recent:
                where = recent[0]['region']
            elif any(p['year_bc'] in (y, y + 1) and (p['type'] == 'public' or p.get('role') == 'at home when it happened')
                     for p in ch['past']) or a.get('from') in home_rulers(pack, y) | home_rulers(pack, y + 1):
                where = ch['home_region']
            else:
                where = None
            if where != ev['region'] or birth - y > srv_max:
                fails.append(f"went over with the army at {a['entry']} ({ev['region']}), but he was not with it (last known in {where}, aged {birth - y})")
        linked = [k for k, v in pack.get('faction_spans', {}).get(a.get('from'), {}).get('successor_if_fought', {}).items()
                  if set(v) & {p['entry'] for p in ch['past'] if p['type'] == 'real' and p['role'] in FIGHTING_ROLES and p['year_bc'] == y}]
        if linked and a['entry'] not in linked:
            fails.append(f"fought at {', '.join(pack['faction_spans'][a['from']]['successor_if_fought'][linked[0]])}, so he passed on through {linked[0]}, not {a['entry']}")
    real_by = {p['entry']: p for p in ch['past'] if p['type'] == 'real'}
    stories = {s['entry']: s for s in ch.get('told_stories', [])}
    for l in ch.get('lessons', []):
        src = l['from_entry']
        if src in real_by:
            allowed = {o['text'] for o in lesson_pool(common, real_by[src], ch['home_region'])}
        elif src.startswith('told by his father, ') and src.split(', ', 1)[1] in stories:
            allowed = {o['text'] for o in lesson_pool(common, stories[src.split(', ', 1)[1]], ch['home_region'])}
        elif src.startswith('his own life'):
            m = re.search(r'(\d+) BC', src)
            y = int(m.group(1)) if m else None
            allowed = {o['text'] for p in ch['past'] if p['type'] == 'life' and p['year_bc'] == y
                       for o in common['life_lessons'].get(p['id'], [])}
        else:
            allowed = set()
        if l['lesson'] not in allowed:
            fails.append(f"lesson '{l['lesson']}' does not fit {src}")
    goal = pack['allegiance'].get('game_faction') or pack['allegiance'].get('fixed')
    if ch.get('allegiance') and ch['allegiance'][-1]['faction'] != goal:
        fails.append(f"does not serve {goal} at the game start")
    for k, v in ch['temperament'].items():
        lo, hi = pack['temperament_ranges'][k]
        if not lo <= v <= hi:
            fails.append(f"{k} {v} outside {lo}-{hi}")
    for k, v in ch['values'].items():
        lo, hi = value_range(pack, k, ch['class'], ch['rank'])
        if not lo <= v <= hi:
            fails.append(f"{k} {v} outside {lo}-{hi}")
    low = sheet_text.lower()
    for term in pack['text_screen_terms'] + common.get('text_screen_terms_all', []):
        if term.lower() in low:
            fails.append(f"sheet mentions something he cannot know: {term}")
    v = common['variety']
    for o in others:
        if o['id'] != ch['id'] and same_band(ch, o, v['age_band']):
            ov = full_overlap(ch, o)
            if min(len(named_entries(ch)), len(named_entries(o))) >= v.get('min_named_for_overlap', 0):
                ov = max(ov, overlap(ch, o))
            if ov > v['max_named_overlap']:
                fails.append(f"past too close to {o['id']} ({ov:.2f})")
                break
    return fails


def check_batch_ties(chars, common, events):
    """Checks that need the whole batch: fathers, brothers and the stories fathers told."""
    fails = {}
    by_id = {c['id']: c for c in chars}
    gap = common['ties']['father_gap']
    for c in chars:
        f = []
        if c.get('father'):
            father = by_id.get(c['father'])
            if father is None or not could_be_father(father, c, gap):
                f.append(f"father {c['father']} cannot be his father (name, house, class, age or marriage)")
            for b in chars:
                if b is not c and b.get('father') and b['father'] != c['father'] and could_be_brothers(b, c) \
                        and any(t['with'] == b['id'] and 'kin' in t['tie'] for t in c['ties']):
                    f.append(f"kinsman {b['id']} has a different father")
        for t in c['ties']:
            other = by_id.get(t['with'])
            if 'kin' in t['tie'].split(' and ') and other and not could_be_brothers(c, other):
                f.append(f"kin tie with {other['id']}, but their names, ages or fathers' deaths rule out brothers")
        kin = [t['with'] for t in c['ties'] if 'kin' in t['tie'].split(' and ')]
        for i, x in enumerate(kin):
            for y in kin[i + 1:]:
                if x in by_id and y in by_id and not any(t['with'] == y and 'kin' in t['tie'].split(' and ')
                                                         for t in by_id[x]['ties']):
                    f.append(f"his kinsmen {x} and {y} are not kin of each other")
        for t in c['ties']:
            ties = t['tie'].split(' and ')
            other = by_id.get(t['with'])
            if 'father' in ties and c.get('father') != t['with']:
                f.append(f"tie 'father' with {t['with']}, who is not his father")
            if 'son' in ties and (other is None or other.get('father') != c['id']):
                f.append(f"tie 'son' with {t['with']}, who is not his son")
            if 'comrade' in ties and other is not None:
                mine = {p['entry']: p.get('side') for p in c['past'] if p['type'] == 'real'}
                theirs = {p['entry']: p.get('side') for p in other['past'] if p['type'] == 'real'}
                for e in t.get('shared', []):
                    if e not in mine or e not in theirs or mine[e] != theirs[e]:
                        f.append(f"comrade of {t['with']} at {e}, but they were not on the same side there")
        if any(t['with'] == c['id'] for t in c['ties']):
            f.append('has a tie with himself')
        if any(s['from'] != c.get('father') for s in c.get('told_stories', [])):
            f.append('told a story by someone who is not his father')
        born = c['year_bc'] + c['age']
        for s in c.get('told_stories', []):
            father = by_id.get(s['from'])
            e = events.by_entry.get(s['entry'])
            if e is None or s['year_bc'] <= born or father is None or not any(
                    p.get('entry') == s['entry'] and p['type'] == 'real' for p in father['past']):
                f.append(f"told story {s['entry']} is not a real event his father lived before his birth")
                continue
            fp = next(p for p in father['past'] if p.get('entry') == s['entry'] and p['type'] == 'real')
            if s['year_bc'] != e['year_bc'] or s.get('side') != fp.get('side') or s.get('outcome') != fp.get('outcome') \
                    or s.get('description') != fp.get('description'):
                f.append(f"told story {s['entry']} differs from his father's own record of it (year, side, outcome or wording)")
        if f:
            fails[c['id']] = f
    return fails
