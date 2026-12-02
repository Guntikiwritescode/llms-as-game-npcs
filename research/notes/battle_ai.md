# Battle AI

The game's Lua is in game/files/lua/data_rome2.pack and its db tables are in game/files/db_extract/data_rome2.pack/db. Addresses are unslid, in game/files/rome2_arm64 (unpacked from rome2_arm64.xz).

## 1. Who commands a unit

| Layer | What it is | Source |
|---|---|---|
| Player or script control | `uc:take_control()` hands a unit to the script; `release_control()` gives it back (to the player on side 1, to the native AI on side 2). | lib_script_unit, lib_generated_battle.lua:452-459 |
| Engine planner | `alliance:create_ai_unit_planner()`. It has only six Lua methods: `add_units`, `remove_units`, `defend_position(pos, radius)`, `attack_unit(unit)`, `move_to_position(pos)`, `clear_objective`. | method table 0x103f398b8-0x103f39930 |
| Inside the engine planner | The script planner is an `AI_SCRIPTED_CONTROLLER` with objectives `ATTACK_UNIT`, `DEFEND_POSITION`, `MOVE_TO_POSITION`, `DEFEND_LINE`, `CAPTURE_SETTLEMENT`, `DEFEND_SETTLEMENT`. The last three have no Lua method. | class names in the program |
| The game's Lua planner | `script_ai_planner` wraps the engine planner. `add_sunits` calls `take_control` and adds the unit to the engine planner 400 ms later. The game's Capua prologue also keeps units under take_control while the engine planner commands them, so take_control does not stop a planner. | lib_script_ai_planner.lua:201, :205; pa_declarations.lua:1128-1137 |
| Native battle AI (side 2 only) | Battle groups, detachments, tactics (`AI_TACTIC_*`: attack battlegroup, defend line, outflank, double envelopment, stop and shoot, skirmish, general support, ...), melee analysers (attack, brace, capture, missile, outflank, retreat, use deployable, area-effect avoidance). Army-level calls: `force_ai_plan_type_attack`, `force_ai_plan_type_defend`, `force_snap_ai_to_hint_lines`. | class names and army method table in the program |
| Unit tasks (every unit, any controller) | `SQUAD_TASK_*` state machines, including `ATTACK_UNIT_MELEE` (charge, pursue, find new target), `ATTACK_UNIT_PIKE_WALL` (start, intercept, attack-move), `PIKE_WALL_INTERCEPT`, `FIRE_AND_ADVANCE`, `IDLE` (reform, reload). | class names in the program |

The scripted objectives sit in their own code block (around 0x10164b000), apart from the tactic code (around 0x1014a0000).

## 2. The game's script planner

All of these are in lib_script_ai_planner.lua (data_rome2.pack):

- `reorder_interval` is 30000 ms. `defend_position` and `move_to_position` re-send their order every 30 s while any unit stands. Defend re-sends only while its destination is unchanged (:343-354, :466-477).
- `attack_force_reorder_interval` is 15000 ms. `attack_force` re-picks the enemy closest to the planner's units every 15 s (:581-698). It moves to that enemy's position (:681) and follows it if it moves more than 25 m (:532-541). It re-targets when its target routs (:685-694).
- When none of the planner's units stands, `attack_force` hits a nil index (:599-615). The check at :599 returns only in debug mode.
- `merge_distance` 120, `enemy_distance` 100 (patrol), `waypoint_distance` 75. `merge_into` tracks every 10 s.
- `remove_sunits` cancels a pending add (:264), then removes the unit from the engine planner (:282).
- Each new order clears the planner's earlier callbacks (`bm:remove_process(self.name)`).

The game's whole-army pattern (lib_generated_battle.lua:445-571):
- attack = `attack_force(enemy_force)`;
- defend = `defend_position(v(x, y), radius)`;
- release = remove the units from the planner, then `release_control`.

The game's Pydna battle uses planners for Macedon (py_main.lua:57, 416, 437, 642).

## 3. Formations (the pike wall)

Formations are special abilities. The land unit keys are the ones in Pydna:

| Unit (land unit key) | Ability |
|---|---|
| Gre_Pike (6), Gre_Foot_Companions (1) | `form_pike_wall` -> `pike_phalanx_formation` |
| Gre_Hoplites (2) | `form_hoplite_phalanx` |
| Gre_Thureos_Spears (2) | `form_pike_square` |
| Gre_Companion_Cav, Gre_Thessalian_Cav (2) | `form_diamond` |
| Rom_Hastati (5), Rom_Principes (4) | `form_testudo` |
| Rom_Triarii (2) | `form_pike_square`, `form_testudo_defensive` |
| Rom_Equites (2) | `form_cavalry_testudo`, `form_flying_wedge` |
| Mer_Gre_Cretan_Archers | `quick_reload` |
| Peltasts, Javelinmen, Agrianian Axemen, Gallic Warriors, Velites, Legatus, Equites Extraordinarii | none |

The abilities come from the db tables land_units_to_unit_abilites_junctions and unit_special_abilities. The blocking flags come from special_ability_to_invalid_usage_flags.

- Blocking flags. `form_pike_wall` cannot be used while `enemy_in_proximity`, `defending_a_zone`, `embarked_on_a_ship` or `manning_equipment` holds. The other foot formations (hoplite phalanx, pike square, hollow square, shield wall, shield screen, both testudos) have the same four flags. The cavalry formations (diamond, flying wedge, cavalry testudo) have `dismounted` in place of `defending_a_zone`. `form_wedge` has neither of those two. `phase_is_deployment` is not among them. The wall has to be formed before contact.
- Duration. All `form_*` rows hold -1 for active time and -1 for recharge. Timed abilities hold real values; `warcry`, for example, holds 20 and 150.
- The script call is a toggle. `uc:perform_special_ability(name)`:
  1. checks that the name is a real ability, and errors if any unit in the controller lacks it;
  2. sends one order with mode 2.

  The order's handler:
  - with mode 0, sends the ability only if it is not active (switch on);
  - with mode 1, sends it only if it is active (switch off);
  - with mode 2, sends it unconditionally (toggle).

  The player's command path uses 0 or 1. A second script call on a unit already in the wall switches it off. The binding is 0x1014d6b64, the order builder 0x100fa23f0 and the handler 0x1015cf070.
- When the game will not allow the call:
  - The binding's check that ends in the error "does not support this special ability" (0x1012b8bd8) is two tests: the unit has the ability, and a "can use it now" check (0x1012b8c58). That second check reads the recharge, the unit's state, the ability's type, ammunition and groups.
  - The error path (0x1026faa34) is the Lua library's argument error (it uses the strings "method" and "bad argument #%d to '%s' (%s)"). It is a real Lua error, so a pcall around the call catches it and the caller knows the call failed.
  - The function that issues the order (0x101602390) runs the same "can use now" check again before it issues.
- Lua cannot read whether a formation is on.
  - `unit:current_special_ability()` ignores the unit and returns a value built from fixed inputs (0x1014d1fb4).
  - `unit:can_perform_special_ability(name)` (0x1014d1eb0) only tests that the unit has the ability (the ability manager's slot 0). It does not say whether it is on, or whether it may be used now.
  - The `BattlePlayerUnitCurrentFormation` checks in the program are advisor conditions, not Lua methods.
- The engine has an attack task made for units in the wall (`SQUAD_TASK_ATTACK_UNIT_PIKE_WALL`), so attack orders keep it.
- The game's AI does send abilities. The attack, outflank and brace analysers reach the code that sends an ability to a unit. The brace analyser reads a unit's ability state first (0x1014507ec, 0x1014508ec before 0x101450894).
- The one game script that uses `perform_special_ability` calls "dismount" on a ship (data.pack e3_common.lua:30).

## 4. Morale and other rules

Values as stored in the db tables `_kv_rules` and `_kv_morale`:

- General's aura: 75 m.
- Open flanks affect morale within 200 m.
- A routing unit affects others within 75 m in front and 100 m on the flanks. Routing friends weigh 2.5 and routing enemies 1.2, counting up to 9 of each.
- Attacked in the rear: -30.
- General died recently: -30 (-15 for the AI side). General dead: -15 (-10 for the AI side).
- No rout for 45 s after a rally.
- Charge cool-down: 10 s.
- Missile chance to hit halves at 50 m.

The full lists are in `_kv_rules`, `_kv_morale` and `_kv_fatigue`. The morale states in the program's strings are impetuous, eager, confident, steady, shaken, broken and shattered. Lua has only `is_routing` and `is_shattered`.

## 5. Unit and controller calls

From the method tables in the program:

- Unit reads:
  - state: `is_routing`, `is_shattered`, `is_idle`, `is_moving`, `is_moving_fast`, `is_under_missile_attack`, `is_hidden`, `is_visible_to_alliance`, `is_valid_target`, `is_leaving_battle`, `is_behaviour_active`;
  - position and order: `position`, `ordered_position`, `ordered_width`, `bearing`, `unit_distance`, `unit_in_range`;
  - men and ammunition: `number_of_men_alive`, `initial_number_of_men`, `number_of_enemies_killed`, `missile_range`, `ammo_left`, `starting_ammo`;
  - type: `is_cavalry`, `is_infantry`, `is_artillery`;
  - abilities: `can_perform_special_ability`, `current_special_ability` (the second is a constant).
- Unit controller: `add_units`, `add_all_units`, `add_group`, `take_control`, `release_control`, `clear_all`, `halt`, `withdraw_q`, `fire_at_will`, `kill`, `attack_unit(_q)`, `rotate(_q)`, `step_forward`, `step_backward`, `change_move_speed`, `increment/decrement_formation_width`, `change_current_walk_speed`, `change_behaviour_active`, `change_group_formation(_q)`, `perform_special_ability(_q)`, `change_fatigue_amount`, `change_shot_type(_q)`, `melee`, `goto_location(_q)`, `attack_location(_q)`, `attack_line(_q)`, `goto_location_angle_width(_q)`, `teleport_to_location`, `morale_behavior_default/fearless/rout`, `set_invincible`, and others.
