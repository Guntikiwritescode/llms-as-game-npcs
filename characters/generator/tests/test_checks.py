"""Plant faults in generated characters and check that each is caught.

Usage: python3 test_checks.py
"""
import copy, pathlib, random, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
import generate as G
from checks import check_character, check_batch_ties
from run_batch import CULTURES, build_batch


def planted_broken(chars, packs, common, events, rng):
    fighting = ('soldier', 'officer', 'senior officer')
    by_id = {c['id']: c for c in chars}
    has_fight = lambda c: any(p['type'] == 'real' and p['role'] in fighting for p in c['past'])
    pool = [c for c in chars if has_fight(c)]
    pick = lambda cond: copy.deepcopy(next(c for c in pool if cond(c)))
    fp = lambda c: next(p for p in c['past'] if p['type'] == 'real' and p['role'] in fighting)
    birth = lambda c: c['year_bc'] + c['age']
    added = []

    def real_item(c, e, role):
        return {'type': 'real', 'entry': e['entry'], 'year_bc': e['year_bc'], 'age': birth(c) - e['year_bc'],
                'kind': e['kind'], 'size': e['size'], 'description': e['description'], 'role': role,
                'faction': None, 'side': None, 'region': e['region'],
                'army_switch': bool(e['switch_to']), 'ruler_died': bool(e['ruler_died']), 'hedged': False}

    def kin_pair(chars, cond):
        by = {c['id']: c for c in chars}
        for a in chars:
            if a['culture'] == 'roman':
                continue
            for t in a['ties']:
                b = by.get(t['with'])
                if b and 'kin' in t['tie'].split(' and ') and cond(a, b):
                    return a, b
        raise LookupError('no kin pair in this batch')

    def fake_event(entry, year):
        e = dict(events.by_entry[fp(pool[0])['entry']])
        e.update({'entry': entry, 'year_bc': year})
        events.by_entry[entry] = e
        added.append(entry)

    cases = []
    kinds = ['too_young', 'after_272', 'invented_event', 'score_out_of_range', 'leak_in_text', 'wrong_side',
             'both_sides', 'home_battle', 'dead_leader', 'two_theatres', 'rank_without_office',
             'side_flip', 'age_mismatch', 'overlap_spans', 'foreign_triumph', 'bad_father', 'bad_told_story',
             'too_old_soldier', 'office_too_young', 'unwitnessable_home', 'commoner_officer',
             'lesson_unlived', 'wrong_switch', 'leak_macedonian', 'neither_side',
             'kin_father_death_differs', 'kin_class_differs', 'kin_not_transitive', 'life_event_out_of_ages',
             'home_while_far', 'public_while_away', 'march_wrong_general', 'same_event_twice', 'fight_at_switch',
             'king_before_title', 'death_lesson_unfit', 'far_lands_at_home', 'comrades_opposite_sides',
             'father_tie_wrong', 'tribunal_no_war',
             'news_of_own_fight', 'handed_over_far_away', 'wrong_ruler_name', 'span_after_start', 'service_before_birth',
             'office_outside_band', 'offices_too_close', 'fought_at_non_fight', 'fight_at_switch_handover',
             'old_side_after_handover', 'home_for_triumph_after_fight',
             'roman_serves_other', 'hedge_mark_dropped', 'foreign_public_life', 'switch_without_record',
             'told_story_not_father', 'own_comrade', 'rank_name_mismatch', 'description_altered', 'house_end_wrong_year',
             'switch_far_away', 'two_changes_one_year',
             'two_roman_armies', 'lesson_wrong_outcome', 'outcome_mismatch', 'house_on_both_sides',
             'offices_out_of_order', 'join_house_last_year', 'pydna_wrong_way', 'old_man_with_army_text',
             'switch_not_serving', 'who_not_matching', 'own_general_triumph_home', 'unnamed_fight_with_named_army',
             'fight_not_serving', 'told_story_wrong_side', 'stayed_not_there',
             ] + ['near_copy'] * 20                     # near-copies
    for i, k in enumerate(kinds):
        c = copy.deepcopy(pool[i % len(pool)])
        text_extra, batch = '', None
        if k == 'too_young':
            p = fp(c); p['role'], p['age'] = 'officer', 12
        elif k == 'after_272':
            fake_event('271/99', 271)
            fake = dict(fp(c)); fake.update({'year_bc': 271, 'entry': '271/99', 'age': birth(c) - 271})
            c['past'].append(fake)
        elif k == 'invented_event':
            fake = dict(fp(c)); fake['entry'] = '999/1'; c['past'].append(fake)
        elif k == 'score_out_of_range':
            t = rng.choice(list(c['temperament'])); c['temperament'][t] = packs[c['culture']]['temperament_ranges'][t][1] + 2
        elif k == 'leak_in_text':
            c = pick(lambda x: x['culture'] == 'roman'); text_extra = '\nHe remembers the Punic War.\n'
        elif k == 'wrong_side':
            fp(c)['faction'] = 'gauls'
        elif k == 'both_sides':
            p = next(p for p in c['past'] if p['type'] == 'real' and p['role'] in fighting and p.get('side'))
            twin = dict(p); twin['side'] = 'b' if p['side'] == 'a' else 'a'; c['past'].append(twin)
        elif k == 'home_battle':
            p = next(p for p in c['past'] if p['type'] == 'real' and p['role'] in fighting and p['kind'] in ('battle', 'siege'))
            p['role'] = 'at home when it happened'
        elif k == 'dead_leader':
            c = pick(lambda x: x['culture'] == 'macedonian')
            c['allegiance'].insert(0, {'from_bc': 279, 'to_bc': 277, 'faction': 'lysimachus', 'how': 'planted'})
        elif k == 'two_theatres':
            for x in pool:
                p = fp(x)
                other = [e for e in events.by_year[p['year_bc']] if G.is_mine(packs[x['culture']], p['faction'], e)
                         and e['kind'] in G.FIGHTS and e['region'] != p['region']]
                if other:
                    c = copy.deepcopy(x); twin = dict(fp(c))
                    twin.update({'entry': other[0]['entry'], 'region': other[0]['region'], 'kind': other[0]['kind']})
                    c['past'].append(twin)
                    break
        elif k == 'rank_without_office':
            c = copy.deepcopy(next(x for x in chars if x['rank'] >= 1))
            c['past'] = [p for p in c['past'] if not p.get('rank_step')]
        elif k == 'side_flip':
            p = next(p for p in c['past'] if p['type'] == 'real' and p['role'] in fighting and p.get('side'))
            p['side'] = 'b' if p['side'] == 'a' else 'a'
        elif k == 'age_mismatch':
            fp(c)['age'] += 30
        elif k == 'overlap_spans':
            c = pick(lambda x: x['culture'] == 'macedonian' and len(x['allegiance']) >= 2)
            c['allegiance'][1]['from_bc'] = c['allegiance'][0]['to_bc'] + 2
        elif k == 'foreign_triumph':
            c = pick(lambda x: x['culture'] == 'macedonian')
            t = events.by_entry['274/1']
            c['past'].append({'type': 'real', 'entry': '274/1', 'year_bc': 274, 'age': birth(c) - 274, 'kind': 'triumph',
                              'size': t['size'], 'description': t['description'], 'role': 'marched in',
                              'faction': 'epirus', 'side': None, 'region': t['region']})
        elif k == 'bad_father':
            c = copy.deepcopy(next(x for x in chars if x['culture'] != 'roman'))
            wrong = next(x for x in chars if x['culture'] == c['culture'] and x['id'] != c['id']
                         and not G.could_be_father(x, c, common['ties']['father_gap']))
            c['father'] = wrong['id']
            batch = [c, wrong]
        elif k == 'bad_told_story':
            c['told_stories'] = [{'from': c['id'], 'entry': '999/9', 'year_bc': 300, 'kind': 'battle', 'description': 'x'}]
            batch = [c]
        elif k == 'too_old_soldier':
            c = pick(lambda x: x['culture'] == 'roman' and x['age'] >= 55)
            y = next(y for y in range(birth(c) - 50, c['year_bc'], -1)
                     if any('rome' in e['side_a'] and e['kind'] == 'battle' for e in events.by_year.get(y, [])))
            e = next(e for e in events.by_year[y] if 'rome' in e['side_a'] and e['kind'] == 'battle')
            c['past'].append({'type': 'real', 'entry': e['entry'], 'year_bc': y, 'age': birth(c) - y, 'kind': 'battle',
                              'size': e['size'], 'description': e['description'], 'role': 'officer', 'faction': 'rome',
                              'side': 'a', 'region': e['region']})
        elif k == 'office_too_young':
            c = copy.deepcopy(next(x for x in chars if x['rank'] >= 1))
            p = next(p for p in c['past'] if p.get('rank_step')); p['age'] = 5; p['year_bc'] = birth(c) - 5
        elif k == 'unwitnessable_home':
            e = next(e for e in events.rows if not e['witnessable'] and e['region'] == c['home_region']
                     and e['kind'] in common['attendance']['home_kinds'] and birth(c) - e['year_bc'] >= 12)
            c['past'].append({'type': 'real', 'entry': e['entry'], 'year_bc': e['year_bc'], 'age': birth(c) - e['year_bc'],
                              'kind': e['kind'], 'size': e['size'], 'description': e['description'],
                              'role': 'at home when it happened', 'faction': None, 'side': None, 'region': e['region']})
        elif k == 'commoner_officer':
            c = pick(lambda x: not G.is_noble(x)); fp(c)['role'] = 'officer'
        elif k == 'lesson_unlived':
            c['lessons'].append({'from_entry': '301/18', 'year_bc': 301, 'lesson': 'Courage and a hard first blow win the day.'})
            c['past'] = [p for p in c['past'] if p.get('entry') != '301/18']
        elif k == 'wrong_switch':
            c['past'].append({'type': 'allegiance', 'year_bc': 288, 'age': birth(c) - 288, 'entry': '288/17',
                              'how': 'army_switch', 'from': 'antigonid', 'to': 'epirus', 'text': 'his army went over'})
        elif k == 'leak_macedonian':
            c = pick(lambda x: x['culture'] == 'macedonian'); text_extra = '\nHe remembers the Pyrrhic War.\n'
        elif k == 'neither_side':
            for x in pool:
                f = fp(x)['faction']
                found = [e for e in events.rows if f in e['parties'] and e['side_a'] and e['side_b']
                         and f not in e['side_a'] | e['side_b'] and e['kind'] in G.FIGHTS]
                if found:
                    c, e = copy.deepcopy(x), found[0]
                    break
            c['past'].append({'type': 'real', 'entry': e['entry'], 'year_bc': e['year_bc'], 'age': birth(c) - e['year_bc'],
                              'kind': e['kind'], 'size': e['size'], 'description': e['description'], 'role': 'soldier',
                              'faction': f, 'side': None, 'region': e['region']})
        elif k == 'kin_father_death_differs':
            a, b = kin_pair(chars, lambda a, b: True)
            c, b = copy.deepcopy(a), copy.deepcopy(b)
            y = next(y for y in range(birth(c) - 1, c['year_bc'], -1) if y not in G.father_died(b) and birth(b) - y >= 0)
            c['past'] = [p for p in c['past'] if p.get('id') != 'father_dies']
            c['past'].append({'type': 'life', 'id': 'father_dies', 'year_bc': y, 'age': birth(c) - y, 'text': 'his father died'})
            batch = [c, b]
        elif k == 'kin_class_differs':
            a, b = kin_pair(chars, lambda a, b: True)
            c, b = copy.deepcopy(a), copy.deepcopy(b)
            b['class'] = next(x for x in packs[b['culture']]['classes'] if x != b['class'])
            batch = [c, b]
        elif k == 'kin_not_transitive':
            a, b = kin_pair(chars, lambda a, b: True)
            c, b = copy.deepcopy(a), copy.deepcopy(b)
            d = copy.deepcopy(b); d['id'] += '-twin'
            d['name'] = next(n for n in packs[d['culture']]['names']['given']
                             if n not in (G.given_name(c), G.given_name(b))) + ' son of ' + b['name'].split(' son of ')[-1]
            d['ties'] = [{'with': c['id'], 'name': c['name'], 'tie': 'kin'}]
            c['ties'].append({'with': d['id'], 'name': d['name'], 'tie': 'kin'})
            batch = [c, b, d]
        elif k == 'life_event_out_of_ages':
            c['past'] = [p for p in c['past'] if p.get('id') != 'marriage']
            c['past'].append({'type': 'life', 'id': 'marriage', 'year_bc': birth(c) - 6, 'age': 6, 'text': 'he married'})
        elif k == 'home_while_far':
            for x in chars:
                if x['culture'] != 'macedonian':
                    continue
                far = [p for p in x['past'] if p['type'] == 'real' and p['role'] in fighting and p['region'] != x['home_region']]
                for p in far:
                    home_e = [e for e in events.by_year.get(p['year_bc'], []) if e['region'] == x['home_region']
                              and e['witnessable'] and e['kind'] in common['attendance']['home_kinds'] and e['description']
                              and e['entry'] not in {q.get('entry') for q in x['past']}]
                    if home_e:
                        c = copy.deepcopy(x); e = home_e[0]
                        c['past'].append(real_item(c, e, 'at home when it happened'))
                        break
                else:
                    continue
                break
        elif k == 'public_while_away':
            x = next(x for x in chars if x['culture'] == 'carthaginian' and any(
                p['type'] == 'real' and p['role'] in fighting and p['region'] != x['home_region'] for p in x['past']))
            c = copy.deepcopy(x)
            y = next(p['year_bc'] for p in c['past'] if p['type'] == 'real' and p['role'] in fighting and p['region'] != c['home_region'])
            c['past'].append({'type': 'public', 'entry': f'public-planted-{y}', 'year_bc': y, 'age': birth(c) - y,
                              'kind': 'public', 'text': 'a great festival with sacrifices to Melqart', 'region': c['home_region']})
        elif k == 'march_wrong_general':
            for x in chars:
                if x['culture'] != 'roman':
                    continue
                mine = [events.by_entry[p['entry']] for p in x['past'] if p['type'] == 'real' and p['role'] in fighting]
                for f in mine:
                    foes = f['side_b'] if 'rome' in f['side_a'] else f['side_a']
                    tri = [t for t in events.by_year.get(f['year_bc'], []) + events.by_year.get(f['year_bc'] - 1, [])
                           if t['kind'] == 'triumph' and (t['parties'] - {'rome'}) & foes and t['generals']
                           and not any(G.led_by(g, t['generals']) for g in mine if g['year_bc'] in (t['year_bc'], t['year_bc'] + 1))
                           and t['entry'] not in {p.get('entry') for p in x['past']}]
                    if tri:
                        c = copy.deepcopy(x); item = real_item(c, tri[0], 'marched in'); item['faction'] = 'rome'
                        c['past'].append(item)
                        break
                else:
                    continue
                break
        elif k == 'same_event_twice':
            x = next(x for x in chars if any(p['type'] == 'real' and p['role'] in fighting for p in x['past']))
            c = copy.deepcopy(x); c['past'].append(dict(fp(c)))
        elif k == 'fight_at_switch':
            x = next(x for x in chars if any(p['type'] == 'allegiance' and p.get('how') == 'army_switch' for p in x['past']))
            c = copy.deepcopy(x)
            a = next(p for p in c['past'] if p['type'] == 'allegiance' and p.get('how') == 'army_switch')
            item = real_item(c, events.by_entry[a['entry']], 'soldier'); item['faction'] = a['to']
            c['past'].append(item)
        elif k == 'king_before_title':
            for x in chars:
                hit = [p for p in x['past'] if p['type'] == 'life' and x['culture'] == 'macedonian'
                       and any(r['name'] in p['text'] for r in packs['macedonian']['rulers'].values()
                               if isinstance(r, dict) and r.get('name') and r['name'] != 'the king')]
                if hit:
                    c = copy.deepcopy(x)
                    p = next(q for q in c['past'] if q.get('id') == hit[0]['id'] and q['year_bc'] == hit[0]['year_bc'])
                    for r in packs['macedonian']['rulers'].values():
                        if isinstance(r, dict) and r.get('name') and r['name'] in p['text']:
                            p['text'] = p['text'].replace(r['name'], 'the king')
                    break
        elif k == 'death_lesson_unfit':
            e = next(e for e in events.rows if e['kind'] == 'death' and not e['ruler_died'] and e['size'] != 'big'
                     and e['description'] and birth(c) - e['year_bc'] >= 12 and e['year_bc'] >= c['year_bc']
                     and e['region'] == c['home_region'] and e['witnessable'])
            c['past'].append(real_item(c, e, 'at home when it happened'))
            c['lessons'] = [{'from_entry': e['entry'], 'year_bc': e['year_bc'],
                             'lesson': 'When a great man dies, everything he held is fought over.'}]
        elif k == 'far_lands_at_home':
            x = next(x for x in chars if any(p['type'] == 'real' and p['kind'] == 'campaign' and p['region'] == x['home_region']
                                             for p in x['past']))
            c = copy.deepcopy(x)
            p = next(p for p in c['past'] if p['type'] == 'real' and p['kind'] == 'campaign' and p['region'] == c['home_region'])
            c['lessons'] = [{'from_entry': p['entry'], 'year_bc': p['year_bc'], 'lesson': 'Far lands are full of chances for a bold man.'}]
        elif k == 'comrades_opposite_sides':
            for x in chars:
                sx = {p['entry']: p['side'] for p in x['past'] if p['type'] == 'real' and p.get('side')}
                y = next((y for y in chars if y['culture'] == x['culture'] and y['id'] != x['id'] and any(
                    p['type'] == 'real' and p.get('side') and p['entry'] in sx and sx[p['entry']] != p['side'] for p in y['past'])), None)
                if y:
                    e = next(p['entry'] for p in y['past'] if p['type'] == 'real' and p.get('side') and p['entry'] in sx
                             and sx[p['entry']] != p['side'])
                    c, y = copy.deepcopy(x), copy.deepcopy(y)
                    c['ties'].append({'with': y['id'], 'name': y['name'], 'tie': 'comrade', 'shared': [e]})
                    y['ties'].append({'with': c['id'], 'name': c['name'], 'tie': 'comrade', 'shared': [e]})
                    batch = [c, y]
                    break
        elif k == 'father_tie_wrong':
            other = next(x for x in chars if x['culture'] == c['culture'] and x['id'] != c['id'] and x['id'] != c.get('father'))
            c['ties'].append({'with': other['id'], 'name': other['name'], 'tie': 'father'})
            batch = [c, copy.deepcopy(other)]
        elif k == 'tribunal_no_war':
            x = next(x for x in chars if x['culture'] == 'carthaginian' and x['age'] >= 45 and G.is_noble(x))
            c = copy.deepcopy(x)
            war = events.war_years.get('carthage', set())
            y = next(y for y in range(birth(c) - 30, c['year_bc'], -1) if y not in war and y + 1 not in war)
            c['past'].append({'type': 'life', 'id': 'tribunal', 'year_bc': y, 'age': birth(c) - y,
                              'text': 'he was called before the tribunal after a war'})
        elif k == 'news_of_own_fight':
            p = fp(c)
            c['past'].append({'type': 'news', 'entry': p['entry'], 'year_bc': p['year_bc'], 'age': p['age'], 'kind': p['kind'],
                              'description': p['description'], 'region': p['region'], 'distance': 'near'})
        elif k == 'handed_over_far_away':
            x = next(x for x in chars if any(a['type'] == 'allegiance' and a.get('how') == 'successor'
                                             and a.get('entry') in ('316/3', '316/12') for a in x['past']))
            c = copy.deepcopy(x)
            a = next(a for a in c['past'] if a['type'] == 'allegiance' and a.get('how') == 'successor' and a.get('entry') in ('316/3', '316/12'))
            if not any(q['year_bc'] in (316, 317) and (q['type'] == 'public' or q.get('role') in fighting + ('at home when it happened',))
                       for q in c['past']):
                c['past'].append({'type': 'public', 'entry': 'public-planted-316', 'year_bc': 316, 'age': birth(c) - 316,
                                  'kind': 'public', 'text': 'a new levy of Macedonian soldiers', 'region': 'MAC'})
            a['entry'] = '316/11'; a['to'] = 'antigonid'
            a['text'] = "when Eumenes' own army handed him over to Antigonus, he went into Antigonus' service"
        elif k == 'wrong_ruler_name':
            tmpl = {r['id']: r['text'] for r in packs['macedonian']['life_table'] + packs['macedonian']['rank_steps']}
            x = next(x for x in chars if x['culture'] == 'macedonian' and any(
                p['type'] == 'life' and '{ruler}' in tmpl.get(p['id'], '') for p in x['past']))
            c = copy.deepcopy(x)
            p = next(p for p in c['past'] if p['type'] == 'life' and '{ruler}' in tmpl.get(p['id'], ''))
            p['text'] = tmpl[p['id']].replace('{ruler}', 'Lysimachus' if 'Lysimachus' not in p['text'] else 'Cassander')
        elif k == 'span_after_start':
            c = pick(lambda x: x['culture'] == 'macedonian'); c['allegiance'][-1]['to_bc'] = c['year_bc'] - 4
        elif k == 'service_before_birth':
            c = pick(lambda x: x['culture'] == 'macedonian'); c['allegiance'][0]['from_bc'] = birth(c) + 5
        elif k == 'office_outside_band':
            step = packs['roman']['rank_steps'][0]
            c = copy.deepcopy(next(x for x in chars if x['culture'] == 'roman' and x['rank'] == 1 and x['age'] >= step['ages'][1] + 5))
            p = next(p for p in c['past'] if p.get('rank_step') == 1)
            p['age'] = step['ages'][1] + 5; p['year_bc'] = birth(c) - p['age']
        elif k == 'offices_too_close':
            c = copy.deepcopy(next(x for x in chars if x['culture'] == 'roman' and x['rank'] == 2))
            p1 = next(p for p in c['past'] if p.get('rank_step') == 1); p2 = next(p for p in c['past'] if p.get('rank_step') == 2)
            p2['year_bc'] = p1['year_bc'] - 1; p2['age'] = p1['age'] + 1
        elif k == 'fought_at_non_fight':
            e = next(e for e in events.rows if e['kind'] == 'office' and e['description'] and 'rome' in e['parties']
                     and birth(c) - e['year_bc'] >= 20 and e['year_bc'] >= c['year_bc'] and c['culture'] == 'roman') \
                if c['culture'] == 'roman' else None
            if e is None:
                c = pick(lambda x: x['culture'] == 'roman' and x['age'] >= 40)
                e = next(e for e in events.rows if e['kind'] == 'office' and e['description'] and 'rome' in e['parties']
                         and birth(c) - e['year_bc'] >= 20 and e['year_bc'] >= c['year_bc'])
            item = real_item(c, e, 'soldier'); item['faction'] = 'rome'; c['past'].append(item)
        elif k == 'fight_at_switch_handover':
            ok_a = lambda a: (a['type'] == 'allegiance' and a.get('how') == 'successor' and a.get('entry')
                              and events.by_entry[a['entry']]['switch_from'] and events.by_entry[a['entry']]['kind'] in G.FIGHTS
                              and events.by_entry[a['entry']]['year_bc'] == a['year_bc'])
            x = next(x for x in chars if any(ok_a(a) for a in x['past']))
            c = copy.deepcopy(x)
            a = next(a for a in c['past'] if ok_a(a))
            e = events.by_entry[a['entry']]
            item = real_item(c, e, 'soldier'); item['faction'] = a['from']
            item['side'] = 'a' if a['from'] in e['side_a'] else ('b' if a['from'] in e['side_b'] else None)
            c['past'].append(item)
        elif k == 'old_side_after_handover':
            for x in chars:
                for a in x['past']:
                    if a['type'] == 'allegiance' and a.get('how') == 'successor' and a.get('entry') and a.get('from'):
                        later = [e for e in events.by_year.get(a['year_bc'], []) if e['kind'] in G.FIGHTS and e['description']
                                 and G.entry_no(e['entry']) > G.entry_no(a['entry']) and a['from'] in e['side_a'] | e['side_b']
                                 and events.by_entry[a['entry']]['year_bc'] == a['year_bc']]
                        if later:
                            c = copy.deepcopy(x); e = later[0]
                            item = real_item(c, e, 'soldier'); item['faction'] = a['from']
                            item['side'] = 'a' if a['from'] in e['side_a'] else 'b'
                            c['past'].append(item)
                            break
                else:
                    continue
                break
        elif k == 'home_for_triumph_after_fight':
            for x in chars:
                if x['culture'] != 'roman':
                    continue
                mine = [(p, events.by_entry[p['entry']]) for p in x['past'] if p['type'] == 'real' and p['role'] in fighting]
                tri = [t for p, f in mine for t in events.by_year.get(p['year_bc'], []) + events.by_year.get(p['year_bc'] - 1, [])
                       if t['kind'] == 'triumph' and (t['parties'] - {'rome'}) & (f['side_b'] if p.get('side') == 'a' else f['side_a'])
                       and t['entry'] not in {q.get('entry') for q in x['past']}]
                if tri:
                    c = copy.deepcopy(x); c['past'].append(real_item(c, tri[0], 'at home when it happened'))
                    break
        elif k == 'roman_serves_other':
            c = pick(lambda x: x['culture'] == 'roman')
            c['allegiance'] = [dict(c['allegiance'][0], to_bc=301), {'from_bc': 300, 'to_bc': c['year_bc'], 'faction': 'samnites', 'how': 'planted'}] \
                if c['allegiance'][0]['from_bc'] > 300 else [dict(c['allegiance'][0], faction='samnites')]
        elif k == 'hedge_mark_dropped':
            x = next(x for x in chars if any(p['type'] == 'real' and p.get('hedged') for p in x['past']))
            c = copy.deepcopy(x)
            next(p for p in c['past'] if p['type'] == 'real' and p.get('hedged'))['hedged'] = False
        elif k == 'foreign_public_life':
            c = pick(lambda x: x['culture'] == 'carthaginian' and x['home_region'] == 'AFR' and x['age'] >= 30)
            y = c['year_bc'] + 5
            c['past'].append({'type': 'public', 'entry': f'public-roman-ROM-{y}-flood', 'year_bc': y, 'age': birth(c) - y,
                              'kind': 'public', 'text': 'the Tiber flooded', 'region': 'AFR'})
        elif k == 'switch_without_record':
            c = pick(lambda x: x['culture'] == 'macedonian' and any(a['faction'] == 'antigonid' and a['from_bc'] >= 274 >= a['to_bc']
                                                                    for a in x['allegiance']))
            c['past'].append({'type': 'allegiance', 'year_bc': 274, 'age': birth(c) - 274, 'entry': '274/17', 'how': 'army_switch',
                              'from': 'antigonid', 'to': 'epirus', 'text': 'his army went over to Pyrrhus, and he went with it'})
        elif k == 'told_story_not_father':
            x = next(x for x in chars if x.get('told_stories'))
            c = copy.deepcopy(x)
            other = next(o for o in chars if o['id'] not in (c['id'], c.get('father')) and any(
                p['type'] == 'real' and p['year_bc'] > birth(c) for p in o['past']))
            p = next(p for p in other['past'] if p['type'] == 'real' and p['year_bc'] > birth(c))
            c['told_stories'] = [{'from': other['id'], 'entry': p['entry'], 'year_bc': p['year_bc'], 'kind': p['kind'],
                                  'size': p['size'], 'region': p['region'], 'description': p['description'],
                                  'hedged': p.get('hedged')}]
            batch = [c, copy.deepcopy(other)]
        elif k == 'own_comrade':
            c['ties'].append({'with': c['id'], 'name': c['name'], 'tie': 'comrade', 'shared': []})
            batch = [c]
        elif k == 'rank_name_mismatch':
            c = copy.deepcopy(next(x for x in chars if x['culture'] == 'roman' and x['rank'] == 2))
            c['rank_name'] = packs['roman']['rank_names'][0]
        elif k == 'description_altered':
            p = fp(c); p['description'] = p['description'] + ' (and his side won)'
        elif k == 'house_end_wrong_year':
            x = next(x for x in chars if any(a['type'] == 'allegiance' and a.get('how') == 'successor' and a.get('from') == 'cassander'
                                             for a in x['past']))
            c = copy.deepcopy(x)
            a = next(a for a in c['past'] if a['type'] == 'allegiance' and a.get('how') == 'successor' and a.get('from') == 'cassander')
            a['year_bc'] = 297; a['age'] = birth(c) - 297
        elif k == 'switch_far_away':
            found = None
            for x in chars:
                for a in x['past']:
                    if a['type'] == 'allegiance' and a.get('how') == 'army_switch':
                        for yy in (a['year_bc'] + 1, a['year_bc'] + 2, a['year_bc'] + 3):
                            served = any(s['from_bc'] >= yy >= s['to_bc'] and s['faction'] == a['from'] for s in x['allegiance'])
                            far = [e for e in events.by_year.get(yy, []) if e['kind'] in G.FIGHTS and e['description']
                                   and e['region'] != events.by_entry[a['entry']]['region'] and a['from'] in e['side_a'] | e['side_b']
                                   and e['region'] in packs['macedonian']['war_regions'] and served and birth(x) - yy >= 18
                                   and e['entry'] not in {p.get('entry') for p in x['past']}]
                            if far:
                                found = (x, a, far[0], yy)
                                break
                    if found:
                        break
                if found:
                    break
            x, a0, far, yy = found
            c = copy.deepcopy(x)
            item = real_item(c, far, 'soldier'); item['faction'] = a0['from']
            item['side'] = 'a' if a0['from'] in far['side_a'] else 'b'
            c['past'] = [p for p in c['past'] if not (p['type'] == 'real' and a0['year_bc'] < p['year_bc'] <= yy
                                                     and p['role'] in fighting)] + [item]
        elif k == 'two_changes_one_year':
            c = pick(lambda x: x['culture'] == 'macedonian' and any(a['type'] == 'allegiance' and a.get('how') == 'by choice'
                                                                    for a in x['past']))
            a = next(a for a in c['past'] if a['type'] == 'allegiance' and a.get('how') == 'by choice')
            c['past'].append(dict(a, text='left them again', **{'from': a['to'], 'to': a['from']}))
        elif k == 'two_roman_armies':
            # Sentinum and Clusium, Etruria, 295
            c = pick(lambda x: x['culture'] == 'roman' and 50 <= x['age'] <= 70)
            c['past'] = [p for p in c['past'] if not (p['type'] == 'real' and p['year_bc'] in (295, 296))]
            for ent in ('295/16', '295/17'):
                e = events.by_entry[ent]; item = real_item(c, e, 'soldier'); item.update({'faction': 'rome', 'side': 'a',
                                                                                         'outcome': G.outcome(e, 'a')})
                c['past'].append(item)
        elif k == 'lesson_wrong_outcome':
            x = next(x for x in chars if any(p['type'] == 'real' and p['kind'] == 'battle' and p.get('outcome') == 'loss'
                                             for p in x['past']))
            c = copy.deepcopy(x)
            p = next(p for p in c['past'] if p['type'] == 'real' and p['kind'] == 'battle' and p.get('outcome') == 'loss')
            c['lessons'] = [{'from_entry': p['entry'], 'year_bc': p['year_bc'], 'lesson': 'Courage and a hard first blow win the day.'}]
        elif k == 'outcome_mismatch':
            x = next(x for x in chars if any(p['type'] == 'real' and p.get('outcome') == 'loss' for p in x['past']))
            c = copy.deepcopy(x)
            next(p for p in c['past'] if p['type'] == 'real' and p.get('outcome') == 'loss')['outcome'] = 'win'
        elif k == 'house_on_both_sides':
            c = pick(lambda x: x['culture'] == 'macedonian' and any(a['faction'] == 'cassander' and a['from_bc'] >= 294 >= a['to_bc']
                                                                    for a in x['allegiance']) and x['age'] + x['year_bc'] - 294 >= 18)
            e = events.by_entry['294/18']; item = real_item(c, e, 'soldier'); item.update({'faction': 'cassander', 'side': 'a'})
            c['past'] = [p for p in c['past'] if not (p['type'] == 'real' and p['year_bc'] == 294)] + [item]
        elif k == 'offices_out_of_order':
            c = copy.deepcopy(next(x for x in chars if x['culture'] == 'roman' and x['rank'] == 2))
            p1 = next(p for p in c['past'] if p.get('rank_step') == 1); p2 = next(p for p in c['past'] if p.get('rank_step') == 2)
            p1['year_bc'], p2['year_bc'] = p2['year_bc'], p1['year_bc']; p1['age'], p2['age'] = p2['age'], p1['age']
        elif k == 'join_house_last_year':
            c = copy.deepcopy(next(x for x in chars if x['culture'] == 'macedonian' and any(
                a['faction'] == 'cassander' and a['to_bc'] == 294 and a['from_bc'] > 294 for a in x['allegiance'])))
            al = c['allegiance']; i = next(i for i, a in enumerate(al) if a['faction'] == 'cassander')
            al[i]['from_bc'], al[i]['how'] = 294, 'by choice'
            if i > 0:
                al[i - 1]['to_bc'] = 295
        elif k == 'pydna_wrong_way':
            x = next((x for x in chars if any(p.get('entry') == '316/1a' and p['type'] == 'real' and p['role'] in fighting for p in x['past'])), None)
            if x is None:
                x = next(x for x in chars if any(a['type'] == 'allegiance' and a.get('how') == 'successor' and a.get('from') == 'regency'
                                                 for a in x['past']) and birth(x) - 316 >= 18)
                c = copy.deepcopy(x)
                item = real_item(c, events.by_entry['316/1a'], 'soldier'); item.update({'faction': 'regency', 'side': 'b',
                                                                                       'outcome': G.outcome(events.by_entry['316/1a'], 'b')})
                c['past'] = [p for p in c['past'] if not (p['type'] == 'real' and p['year_bc'] == 316 and p['role'] in fighting)] + [item]
            else:
                c = copy.deepcopy(x)
            a = next(a for a in c['past'] if a['type'] == 'allegiance' and a.get('how') == 'successor' and a.get('from') == 'regency')
            a.update({'entry': '316/3', 'to': 'cassander', 'text': "when the regents' cause collapsed, he went over to Cassander"})
        elif k == 'old_man_with_army_text':
            x = next(x for x in chars if any(a['type'] == 'allegiance' and a.get('entry') == '272/27' for a in x['past'])
                     and birth(x) - 272 > packs['macedonian']['serving']['ages'][1])
            c = copy.deepcopy(x)
            a = next(a for a in c['past'] if a['type'] == 'allegiance' and a.get('entry') == '272/27')
            a['text'] = "after Pyrrhus died at Argos, his army surrendered to Antigonus, and he went with it"
        elif k == 'switch_not_serving':
            x = next(x for x in chars if any(a['type'] == 'allegiance' and a.get('how') == 'army_switch' for a in x['past']))
            c = copy.deepcopy(x)
            a = next(a for a in c['past'] if a['type'] == 'allegiance' and a.get('how') == 'army_switch')
            c['serving_years'] = [y for y in c['serving_years'] if y != a['year_bc']]
        elif k == 'who_not_matching':
            c = pick(lambda x: x['culture'] == 'carthaginian' and not G.is_noble(x) and x['age'] >= 40)
            y = next(y for y in range(birth(c) - 30, c['year_bc'], -1) if y in events.war_years.get('carthage', set()))
            c['past'].append({'type': 'life', 'id': 'tribunal', 'year_bc': y, 'age': birth(c) - y,
                              'text': 'he was called before the tribunal after a war'})
        elif k == 'own_general_triumph_home':
            for x in chars:
                if x['culture'] != 'roman':
                    continue
                mine = [events.by_entry[p['entry']] for p in x['past'] if p['type'] == 'real' and p['role'] in fighting]
                tri = [t for f in mine for t in events.by_year.get(f['year_bc'], []) + events.by_year.get(f['year_bc'] - 1, [])
                       if t['kind'] == 'triumph' and G.led_by(f, t['generals']) and t['entry'] not in {q.get('entry') for q in x['past']}]
                if tri:
                    c = copy.deepcopy(x); c['past'].append(real_item(c, tri[0], 'at home when it happened'))
                    break
        elif k == 'unnamed_fight_with_named_army':
            # named and unnamed fight, same region and year
            rf = [e for e in events.rows if 'rome' in e['side_a'] | e['side_b'] and e['kind'] in G.FIGHTS and e['description']]
            romans = [x for x in pool if x['culture'] == 'roman']
            pair, x = next(((n, u), x) for n in rf if n['commanders'] for u in rf
                           if not u['commanders'] and u['year_bc'] == n['year_bc'] and u['region'] == n['region']
                           for x in romans if 20 <= birth(x) - n['year_bc'] <= 46)
            c = copy.deepcopy(x)
            c['past'] = [p for p in c['past'] if not (p['type'] == 'real' and p['year_bc'] in (pair[0]['year_bc'], pair[0]['year_bc'] - 1))]
            for e in pair:
                sd = 'a' if 'rome' in e['side_a'] else 'b'
                item = real_item(c, e, 'soldier'); item.update({'faction': 'rome', 'side': sd, 'outcome': G.outcome(e, sd)})
                c['past'].append(item)
        elif k == 'fight_not_serving':
            p = fp(c); c['serving_years'] = [y for y in c['serving_years'] if y != p['year_bc']]
        elif k == 'told_story_wrong_side':
            x = next(x for x in chars if any(s.get('side') in ('a', 'b') for s in x.get('told_stories', [])))
            c = copy.deepcopy(x)
            st = next(s for s in c['told_stories'] if s.get('side') in ('a', 'b'))
            st['side'] = 'b' if st['side'] == 'a' else 'a'
            batch = [c]
        elif k == 'stayed_not_there':
            # 'stayed loyal' in Macedonia, last fights elsewhere
            x = next(x for x in chars if x['culture'] == 'macedonian' and any(
                p['type'] == 'real' and p['role'] in fighting and 289 <= p['year_bc'] <= 291 and p['region'] != 'MAC'
                and p.get('faction') == 'antigonid' for p in x['past']) and not any(
                p['type'] == 'real' and p['role'] in fighting and p['year_bc'] in (289, 290, 291) and p['region'] == 'MAC'
                for p in x['past']))
            c = copy.deepcopy(x)
            c['past'] = [p for p in c['past'] if not (p['type'] == 'allegiance' and p.get('entry') == '288/17')]
            c['past'].append({'type': 'allegiance', 'year_bc': 288, 'age': birth(c) - 288, 'entry': '288/17', 'how': 'stayed',
                              'text': 'stayed loyal to the Antigonid kings when the army went over'})
        elif k == 'near_copy':
            src = pool[(i + 1) % len(pool)]
            c = copy.deepcopy(src); c['id'] += '-copy'; c['name'] = 'Copy of ' + c['name']
        pack = packs[c['culture']]
        others = [x for x in chars if x['id'] != c['id'].replace('-copy', '') or k == 'near_copy'] if k == 'near_copy' else []
        fails = check_character(c, G.write_sheet(c, pack) + text_extra, pack, common, events, others)
        if batch:
            # add the father and tied characters
            ids = {x['id'] for x in batch}
            for x in list(batch):
                for oid in [x.get('father')] + [t['with'] for t in x['ties']]:
                    if oid and oid not in ids and oid in by_id:
                        batch.append(copy.deepcopy(by_id[oid])); ids.add(oid)
            fails += check_batch_ties(batch, common, events).get(c['id'], [])
        cases.append({'case': k, 'id': c['id'], 'caught': bool(fails), 'fails': fails[:4]})
    for e in added:
        events.by_entry.pop(e, None)
    return cases


def main():
    common = G.load_common()
    packs = {c: G.load_pack(c) for c in CULTURES}
    events = G.load_events(str(pathlib.Path(__file__).resolve().parents[1] / 'events.csv'))
    chars = build_batch(events, common, packs, 400)[0]
    cases = planted_broken(chars, packs, common, events, random.Random(7))
    missed = [c for c in cases if not c['caught']]
    for c in missed:
        print('not caught:', c['case'], c['id'])
    print(f"planted faults caught: {len(cases) - len(missed)} of {len(cases)}")
    sys.exit(1 if missed else 0)


if __name__ == '__main__':
    main()
