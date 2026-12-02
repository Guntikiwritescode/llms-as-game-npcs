# End Turn button

Addresses are unslid, in game/files/rome2_arm64 (unpacked from rome2_arm64.xz).

## 1. The UI's end-turn request

The UI's end-turn request (0x102c77750) calls 0x101ae9af8, which returns 1 when its two arguments are the same pointer and 0 otherwise. It compares two things:
- `[[[[ui+8]+0x98]+0x2a88]+0x60]`, the faction whose turn the model is on;
- `[[ui+8]+0x1b8]`, the UI's local faction. The UI's start-of-turn code (0x102c70838, at 0x102c70880-0x102c70888) compares it with the faction whose turn has just begun.

At 0x102c77790 the request stops early only when it is not the local faction's turn in the model.

## 2. What sets the button "inactive"

0x102ccd730 holds the string `"inactive"` (at 0x102ccd818). It computes one yes/no value and writes the button's state only when that value differs from the value it saved last time (byte `+0xf8`). When the value is yes, it calls 0x102958404 (the button's normal state). When it is no, it sets the state to "inactive".

The value is yes only when all four of these are true:
1. `0x102c77888(ui)`. This calls 0x1019eab70(model `[[ui+8]+0x98]`, local faction `[[ui+8]+0x1b8]`), which calls 0x1019e9d0c(model, faction, 0), the model's "can this faction end its turn now" test (section 3).
2. A UI part held at `[ui+0x1b40]` is neither shown nor busy:
   - 0x102c6b2b4 reads byte `+0x104` of `[[ui+0x1b40]+0x240]`;
   - 0x10291dc50(part, 0) reads byte `+0x181`.
3. At least 0.1 s has passed since a time kept at `+0xfec` (fadd 0.1 at 0x102ccd760-0x102ccd76c).
4. override_ui `disable_end_turn` is off. 0x101eb75e8(overrides, 0) reads byte `+0x159+0`. Index 0 is `disable_end_turn`: 0x101eb5424 builds the name table, which gives `disable_end_turn` 0, `disable_event_panel_auto_open` 1 and `disable_end_of_turn_warnings` 0x38.

Setting the button to "active" from a script (`SetDisabled(false)` and `SetState("active")`) changes only how it looks. The saved value stays no, and 0x102ccd730 does not write the state again until that value changes.

## 3. The model's "can end turn" test

0x1019e9d0c, called with the third argument 0, returns 0 (cannot end the turn) when any one of these holds. Otherwise it returns 1.

| # | Check (model = m) | Code |
|---|---|---|
| 1 | the turn phase `[[m+0x2a88]+0xac]` is not 1 | 0x1019e9d44 |
| 2 | the list at `[m+0x2a90]` is not empty (0x101e1dc44: `[x+0x28] == x+0x30`) | 0x1019e9d4c-0x1019e9d54 |
| 3 | the faction asked about is not the faction whose turn it is (0x101aeb554: `x0 != x1`) | 0x1019e9d58-0x1019e9d68 |
| 4 | the state `[[m+0x2aa0]+0x50+8]` is neither 0 nor 12 (0x1017d2b54) | 0x1019e9d6c-0x1019e9da0 |
| 5 | the pointer `[[m+0x2aa8]]` is not null (0x101b7a5ec) | 0x1019e9da4-0x1019e9dac |
| 6 | the byte `m+0x2b61` or the byte `m+0x2b62` is not 0 | 0x1019e9db0-0x1019e9dc4 |

- 0x101b7a5ec (check 5) is in the same code area as a class whose name method (0x101b7bc54) returns `"pending_dilemma"`. The UI's start-of-turn code (0x102c6ece8) also checks `[m+0x2aa8]`.
- The bytes `m+0x2b61` and `m+0x2b62` are written only in the model's end-turn code (0x1019eab78, 0x1019eb13c, 0x1019eb420, 0x1019ef4d0, 0x1019ef500, 0x1019f1084, 0x1019f1380).

## 4. disable_event_panel_auto_open (override 1)

It is read at 0x102af1188 and 0x102af2620.

The function at 0x102af25e0 holds a list of waiting events (entries of 0xb8 bytes). The UI's end-turn request calls it with the second argument 0, at 0x102c77834, after the end-turn command. It picks the next waiting event to open:
- With the switch on, every waiting entry is marked seen (`+0xb0 = 1`), and only an entry with byte `+0x50` set is opened.
- With the switch off and the second argument 0, the first entry that has `+0x50` set, or that has `+0x68` set and is not yet marked seen, is opened.

The game's scripts turn the switch on only around cinematics and off again afterwards (main_rome/scripting.lua:44 and :54; lib_campaign_ui.lua:534 and :537; lib_campaign_cutscene.lua:10 and :15). A script that turns it on at load and never off leaves waiting events unopened.

## 5. The events panel layout

The layout is `ui/campaign ui/events` in data_rome2.pack. One panel, `events` (EventMessagePanel), holds one part per kind of event. It also has one shared button set:
- `events > button_set > accept > button_accept` (first in the file);
- `accept_decline > button_decline`;
- `grp_gw_cancel_close > button_accept` (a second `button_accept`).

Among the parts:
- `event_ally_attacked` (EventAllyAttacked) has `assist_button1`, `assist_button2` and `decline_button`.
- `event_dilemma` (EventDilemma) has `dilemma1_window > dilemma_template > dilemma_button`, then `dilemma2_window`, `dilemma3_window` and `dilemma4_window`. The game program has the strings `dilemma%d_template` and `dilemma%d_window`: the template is copied into each window at run time.

A search from the root returns the first match in the whole UI, and Visible() reads only the part's own flag (crash.md section 4). A button of a hidden part can report "visible".

The radar is in `ui/campaign ui/layout`: `radar_things > tab_events`, whose list is `events_dropdown` (PanelTabEvents). The list has `row` entries (EventMessageIcon) with the states `unread` and `read`. `button_end_turn` sits in `end_turn_docker`. The game's scripts set tab_events' state at lib_campaign_ui.lua:212 and :222, and lib_misc_campaign.lua:679.
