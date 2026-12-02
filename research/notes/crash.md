# End-of-turn crash

Addresses are unslid, in game/files/rome2_arm64 (unpacked from rome2_arm64.xz). A crash report from the Mac shows them with the load address 0x1000b0000 (slide 0xb0000) added.

## 1. Where the game crashes

| Frame | Function start | What the function holds |
|---|---|---|
| 0 (crash) | 0x1029e3bec | Walks a list of open panels. For each panel it reads the panel's name (object +0xe0), looks the name up in a hash table, and uses the entry. If the name is not found, the entry is null and `ldr x0, [x19, #0x38]` with x19 = 0 faults at address 0x38, the crash address. |
| 1 | 0x102c705c0 | Asks the same manager whether the panel `"campaign_victory"` is open; if not, calls frame 0 with (manager, 1). |
| 2 | 0x102c70838 | The UI's start-of-turn handling. It uses the string `"start_of_turn"`. |
| 4 | 0x1019eb584 | Uses the string `"CAMPAIGN_MODEL::advance_turn_after_all_end_turn_phases_handled"`. |

The manager is a singleton built at 0x1029de3bc. It registers named panels with their layout files: `"PanelManager"`, `"events"` (`ui/campaign ui/events`), `"units_panel"`, `"mission_active"`, `"campaign_victory"`, `"popup_pre_battle"`, `"popup_battle_results"`, and about 40 more.

The crash comes when the game moves to the next faction's turn. The UI closes all open panels, and one panel in its open list has a name that is not in its table.

## 2. Clicking inside a panel event

Clicking `button_accept` inside the `PanelOpenedCampaign` event of the `events` panel closes the panel while the game is still sending its "opened" event. This is one cause of the crash.

The game's scripts click from timers. data.pack/lua_scripts/autorun.lua:70-79 `TryClick` calls `SimulateClick`, and it is called only from `onTimerTrigger` (lines 101-127), on timers set 1000 ms or more after the event.

## 3. end_turn() for the human faction

The crash chain, bottom to top:
- 0x1019e9eb0 turn processing, then 0x1019ead20, the model's end-turn handler (args: model, faction, skip flag). When the faction is human and the skip flag is off, it gathers pending end-turn warnings (0x1019eb8e8). If there are any, it reports them to the UI and the turn does not end.
- 0x102c6d998 `CAMPAIGN_UI::notify(REPORT_PENDING_END_TURN_WARNINGS)` (`DialogueEndTurnWarning` in the program's symbol strings). It opens the `dialogue_box` panel with up to 3 warnings. The program's warning texts are: bankrupt, character skill to be picked, legacy skill to be picked, not researching, unused edicts.
- 0x10299de68 PanelManager open, then 0x1022c55ec, the Lua event dispatcher (`events[...]`, context fields `component` and `string`), then the Lua VM.
- 0x101d076d0 (crash): a Lua-callable C function that reads an object from its argument, calls a string getter on it and compares that with a string argument. The object was null. This shape matches `conditions.IsComponentType(...)`, which the game's advisor handlers call first (export_advice.lua:417-418, the first PanelOpenedCampaign handler).

The end-turn warning box:
- `end_turn` is binding 0x101ea5888, with the help text "End the turn, optionally force at next opportunity". With true it only sets a "force" byte on the model. With false it sends the end-turn command with the skip flag 0. It never reads any override.
- `override_ui("disable_end_of_turn_warnings", true)` is override flag 0x38. It is read only at 0x102c777a4, inside the UI's end-turn request 0x102c77750 (skip = override OR confirm).
- The model's end-turn command 0x101ead9e0 has two callers: that UI request and the end_turn binding.
- The override works only when the turn is ended through the UI (the End Turn button). A script `end_turn()` for the human faction goes around it. With a pending warning, the game builds the warning box from inside the turn change and crashes.

The game's scripts call `end_turn()` only in computer factions' turns (prologue_01 t1-t4.lua). For those factions the warning check is skipped because the faction is not human. The player's turn ends with a click on `button_end_turn` (prologue_03/p3_turn_start.lua:173; the id is also used in episodicscripting.lua:648-683). The campaign script does the same when the button is visible and not "inactive", and ends computer turns with `end_turn(true)`. end_turn.md covers what keeps that button inactive.

## 4. Pre-battle box buttons

The pre-battle box holds one button set per battle kind. data_rome2.pack has `button_set_attack`, `button_set_siege`, `button_set_win`, `button_set_mp` and `button_set_settlement_captured`, and each set has its own `button_autoresolve`, `button_attack` and `button_retreat`.

The game's scripts reach these through the set: `UIComponent(UIComponent(scripting.m_root:Find("button_set_attack")):Find("button_autoresolve"))` (p3_roman_turn_one.lua:1273, :1276; p2_gameplay.lua:310, :312).

A bare root `Find` returns the first match, which can sit in a hidden set. `Visible()` reads only the component's own flag, so post-battle buttons (release, kill, enslave, occupy, loot, sack, ...) report "visible" in a pre-battle box. A click on such a button does nothing and the box stays open.
