# Sea crossings

Paths are in game/files/lua/data_rome2.pack unless marked data.pack. `gi` is scripting.game_interface.

## 1. Basics

- move_to takes logical tile numbers, not display coordinates. Move_NPC_Army passes `to_log` to move_to (script/_lib/lib_misc_campaign.lua:733) and `to_real` only to the arrival trigger (:738). The same spot is display 102.7,149.9 and logical 154,194 (campaigns/prologue_01/t1.lua:450-453). A conversion that fits that pair: logical x = 1.4961 * display x + 0.07, logical y = 1.2959 * display y - 0.29. Display numbers go to area triggers, markers, the "x:..,y:.." lookup (lib_misc_campaign.lua:756) and leave_garrison.
- There is no campaign `teleport_to`. `teleport_to_location` exists only in battle (`unit_controller`/`script_unit`/`teleport_squad`), and the game's scripts use it only in battle cutscenes (e.g. script/py_pydna/py_cutscenes.lua:101). The nearest campaign calls are create_force on the far shore, and hide_character followed by unhide_character at the new spot.
- seek_exchange does not cross the sea. Its one use (campaigns/prologue_03/p3_roman_turn_start.lua:1700) merges the player's army, already at sea, with a navy the script made next to it with create_force.

## 2. Armies at sea

- An army can be at sea with no navy, and the prologue relies on it. p3_roman_turn_start.lua:1406-1412 looks for a general with no region (`not curr_char:has_region()`) at logical x 135-220, y 100-180, which is a player army that walked into the sea. Line 1450 calls it "the embarked army", and lines 1532-1535 whitelist it so the player can select "army at sea". Only after that does the script spawn a navy and merge (:1507, :1700).
- The game's manual says a transport ship is supplied automatically when an army crosses the sea. Transports are slower and fragile. To land, the player selects the transport and right-clicks on the coast ([manual](https://r2enc.totalwar.com/en/manual/single-player/0019_enc_page_campaign_play_military_movement)).
- An army on a transport at sea cannot enter a stance ([manual](https://r2enc.totalwar.com/en/manual/single-player/0018_enc_page_campaign_play_military_stances)).
- The game raises `CharacterEmbarksNavy` when a general embarks and `CharacterDisembarksNavy` when he lands (lua_scripts/events.lua:72-73). The "Coastal Assault" advice handles the first only for a general carrying troops (export_advice.lua:1244-1253).

## 3. Walking an army into the sea

The army walks into the sea with move_to (queue true), in two legs and in logical tile numbers. The first leg goes to a sea tile off the coast, where the army embarks. The next turn, the second leg goes to a land tile on the far shore. Section 6 shows how to tell that the army has embarked and landed.

- move_to runs only in the turn of the army's faction (campaign_moves.md section 2).
- The game's pattern for ordering one army is `gi:disable_movement_for_faction(fkey)`, then `gi:enable_movement_for_character(lookup)`, then move_to (campaigns/prologue_01/p1_start.lua:274-290, lib_misc_campaign.lua:725-770).
- The lookup string `"faction:<key>,forename:<digits>"` finds a character, with bare digits and no surname if he has none. `"character_cqi:<n>"` is the form in lib_campaign_defense.lua:248.
- Garrison "colonels" never leave their city, and leave_garrison fails on them. The army needs a real general (`char:character_type("general")`).
- A city tile does not work as the end point. A land tile next to the city does, e.g. 514,386 for a city at 517,386.
- If the army sits at sea with no movement left, `gi:replenish_action_points(lookup)` gives it full movement. The prologue does this to fix a "cannot reach" case (p3_roman_turn_start.lua:1591-1594, 1736-1737).

## 4. Calls the game's scripts use

| Call | Where |
|---|---|
| move_to (land army, logical tiles) | script/_lib/lib_misc_campaign.lua:733 (Move_NPC_Army 725-770); campaigns/prologue_01/t1.lua:525 |
| enable/disable_movement_for_character, disable_movement_for_faction | lib_misc_campaign.lua:732, 760; prologue_01/p1_start.lua:286; lib_campaign_defense.lua:249, 257 |
| create_force (incl. at a sea position) | p3_roman_turn_start.lua:1507; lib_campaign_manager.lua:587-665; lib_campaign_defense.lua:338; greeks.pack/campaigns/main_greek/persian_escalation.lua:269 |
| seek_exchange (army + navy) | p3_roman_turn_start.lua:1700 |
| character_can_reach_character | p3_roman_turn_start.lua:1591 |
| replenish_action_points | p3_roman_turn_start.lua:1593, 1736-1737; prologue_01/p1_start.lua:471 |
| char:has_region() as an at-sea test | p3_roman_turn_start.lua:1408 |
| char:in_port() | lua_scripts/export_ancillaries.lua:1663 |
| military_force():is_navy() / is_army() | lua_scripts/lib_export_triggers.lua:40-48 |
| char:action_points_remaining_percent() | lua_scripts/export_triggers.lua:1456 in data.pack (the value is inverted, see campaign_moves.md section 4) |
| military_force_list(), unit_list(), unit:unit_key(), region_manager():region_list(), region_by_key(), settlement():logical_position_x() | p3_roman_turn_start.lua:966; p3_common.lua:260; lib_campaign_defense.lua:420 |
| events CharacterEmbarksNavy / CharacterDisembarksNavy (listen) | events.lua:72-73; export_advice.lua:1247, 2805 |
| make_sea_region_visible_in_shroud("pro_sea_mare_tyrrhenum") | prologue_01/p1_start.lua:367 |

`gi:create_force(fkey, unit_list_string, home_region_key, x, y, id, true)` makes a new army on the exact tile asked, led by a real general, and the AI uses it. The wrapper is script/_lib/lib_campaign_manager.lua:587-665. At p3_roman_turn_start.lua:1507 the game calls it at a sea position with a list of land units, and the script's output line calls the result a "naval force" (:1505).

## 5. Map facts

- The settlement and port positions of every region are in game/data/positions.json (made by game/esf_extract.py). The full region list with owners, ports and adjacency is in game/data/regions.json, owners.json and adjacency.json.
- Grand Campaign region keys have the rom_ prefix, e.g. rom_italia_latium or rom_magna_graecia_sirako (Syracuse). They appear in the conditions of lua_scripts/export_ancillaries.lua.
- The `pun_sicilia_*` and `pun_corsica_et_sardinia_*` keys (export_ancillaries.lua:9398, :9160) belong to another campaign (the `pun_` prefix).
- Sea regions are keyed `<prefix>_sea_<name>`: rom_sea_sinus_aquitanus (export_ancillaries.lua:2108), pel_sea_arkipelago and pel_sea_kritiko_pelgao (greeks.pack/campaigns/main_greek/factions/pel_korinthos_intro.lua:88-90), pro_sea_mare_tyrrhenum (prologue_01/p1_start.lua:367), emp_sea_* (export_ancillaries.lua:558).
- A landing next to an enemy army starts a battle on a beach map ("must_be_beach_landing", p3_roman_pre_battle.lua:27-37). The game's check for enemy proximity at a landing spot is `position_near_enemy_units` (p3_roman_turn_start.lua:1470-1489).
- `CampaignUI.GetCameraPosition()` (p3_roman_turn_start.lua:1519) returns display numbers.
- The sea route file is game/files/pathfinding.ppd, read by campaign/sea.

## 6. Telling where a crossing army is

In the Emperor campaign an at-sea character has a region whose name contains "emp_sea_" (`string.find(region():name(), "emp_sea_")`). In the prologue an embarked general has no region (p3:1408).

- Embarked when any of these holds: an EmbarksNavy event for this cqi, `is_carrying_troops()`, `not has_region()`, or a region name that contains "_sea_".
- Landed when DisembarksNavy has fired, `is_carrying_troops()` is false and the position is within a few tiles of the target (or in the target region).
- The game's scripts use the engine condition `IsCarryingTroops` (export_advice.lua:1244).

## 7. Database tables

The extracted tables are in game/files/db (tsv) and game/files/db_extract. The rest are in the game's data packs or only in the Assembly Kit. Field names are from the RPFM schema (schema_rom2.ron).

- `regions_tables` (key, r, g, b, owner_bundle, faction_swapping_id) is the master list of region keys. The sea regions (`*_sea_*`) are in game/files/db/regions.tsv.
- `campaign_map_regions_tables` (campaign_map, region), `campaign_map_settlements_tables`, `start_pos_region_slot_templates_tables` (campaign, id, region, slot_template, slot_type), `slots_tables` (slot, is_farm, is_town, is_port, ...) and `building_chain_to_slots_tables` give which regions have a port slot.
- `region_to_province_junctions_tables` and `provinces_tables` group regions into provinces.
- `campaign_ground_types_tables` (type, movement_cost, is_sea, icon, ...) and `unit_ground_type_movement_modifiers_tables` (category, ground_type, speed_modifier) hold the movement cost and speed of sea ground and land ground.
- `campaign_map_attritions_tables` (damage, key, type, message_event_association, is_snow), `campaign_map_attrition_damages_tables` (key, percent_unit_damage), `campaign_map_attrition_faction_immunities_tables` and `campaign_map_attrition_unit_immunities_tables` cover sea attrition.
- The start-position tables are normally in the campaign start file (game/files/main_rome_startpos.esf, decoded by game/esf_extract.py) rather than in data packs. They are `start_pos_settlements_tables` (settlement_id, region id, building1..5, roads, fortifications, primary_building, port_building, onscreen_name), `start_pos_regions_tables` (id, region, campaign, owning_faction, ...), `start_pos_characters_tables` (ID, faction, Name, Surname, Age, Type, startx, starty, ...) and `start_pos_naval_units_tables` (ID, unit_type, admiral).
- `campaign_map_playable_areas_tables` (index, sea_trade, mapname, campaign_key, ...) is in game/files/db/campaign_map_playable_areas.tsv.
- Which tile is sea is in the map files' ground-type raster, not in a table.
