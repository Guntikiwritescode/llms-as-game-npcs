# Scripted army movement

Addresses are unslid, in game/files/rome2_arm64 (unpacked from rome2_arm64.xz).

## 1. Script calls

The Lua bindings' method table is at 0x103fa3bc0-0x103fa52d8.

| Call | What it does | Code |
|---|---|---|
| disable_movement_for_character(s) | Sets one byte on the character, `char+0x930 = 1`. If he leads an army, the same is set on the character of every unit in it. | 0x101ea1540 -> 0x101dd51bc |
| enable_movement_for_character(s) | The same byte = 0 (and on his army's unit characters). | 0x101ea54b0 -> 0x101dd51bc |
| disable/enable_movement_for_faction(f) | Loops over the faction's character list (faction+0x900, count +0x8fc) and sets the same byte on each. There is no separate faction flag. | 0x101ea15d8, 0x101ea5548 |
| replenish_action_points(s) | Sets the character's action points to fraction 1.0 (full), and the same for characters embedded in his army. | 0x101ea70e0 -> 0x101dcf260(char, 1.0) |
| zero_action_points(s) | Sets them to 0. | 0x101ea7178 -> 0x101dceb24 |
| move_to(s, x, y, queue) | 1) Finds the character. 2) Asks the pathfinder (model+0x1dd0) whether the tile can be reached; if not, it does nothing and gives no error. 3) If queue is true, puts a command into the campaign command stream: CCQ_CHARACTER_LOCOMOTE_TO, or CCQ_CHARACTER_LEAVE_GARRISON when the character is in a settlement garrison. If queue is false, calls the same movement function at once. | 0x101ea4948 |

- The queue flag only changes when the order runs, not whether it works. The command's execute method (0x101a5e0fc) calls the same movement function (0x101e1de58) with the same arguments as the direct path.
- For a general inside a city, move_to is a "leave garrison to x,y" order. With queue true it sends CCQ_CHARACTER_LEAVE_GARRISON (0x101dd0b94), a different code branch from an army in the field.

## 2. The check every order passes

The check is 0x1019edca0. The movement function 0x101e1de58 and its garrison twin 0x101e1f354 run it unless their caller passes a "skip" flag. The script path (direct and queued) and the AI's manoeuvres (CAI_MANOEUVRE_* slot 22 -> 0x101bb3f64) both go through it. If it fails, the order is dropped without an error.

The order runs only if all of these hold at that moment:
- a. The character's movement byte is 0, and so is that of every unit character in his army (0x101dd50d8).
- b. No other character is walking. The movement system keeps the id of the character whose walk is in progress (movement manager +0x58, field +0x80). It is set when a WALK_ACTION or PATHED_ACTION runs (0x101b3e9f0). It is cleared at 0x101b3e0d0 and 0x101b3e32c, and at 0x101b3cd58 when the character leaves the set. While it is set, only that character can be given an order.
- c. The character's faction is the faction whose turn it is ([char+0x2f0] == [[model+0x2a88]+0x60], 0x101af1b20). Every order given during the human's turn does nothing.
- d. The WORLD's state value (world+0x50, read by 0x1017d2b54) is 0 or 12.
- e. A small model object (model+0x2aa8, made just after the WORLD) is empty.
- f. A float/int pair at model+0x2b80 does not say "limit reached".
- g. The command's extra check, if it has one.

## 3. The game AI

- The AI task system's resource allocator (CAI_TMS_RESOURCE_ALLOCATOR, slot 15 -> 0x1018fcd88) asks "is movement disabled" for each character. A frozen general is never given an AI task, so the AI does not move him.
- The AI moves armies with its manoeuvre classes (CAI_MANOEUVRE_MOVE_TO_POSITION, LEAVE_GARRISON, RAID, REINFORCE_MOBILE). These go through the same check (section 2).
- A separate turn-update path (0x1017ef048, reached from the campaign model update) calls the movement function with the skip flag set.

## 4. Reading action points

`action_points_remaining_percent()` (0x10175a8a8) computes 100 - 100 x (remaining / max), with an integer division before the x 100. It gives 0 when the army has full action points, and 100 whenever any point is spent (or none are left). A logged "ap=0" means full action points, and "ap=100" on a second leg means the army had already moved that turn.

## 5. move_to in detail

move_to (0x101ea4948) has three tile tests, picked by what the target region is and who moves:
- region+0x10 == 1 (sea): 0x10186ec18;
- the character has an army (char+0x300): 0x10186e930 (section 6);
- otherwise (agent): 0x10186ef94.

Then, with the queue flag: garrisoned -> command 0x101eacc10 (object vtable 0x103d519c8), else command 0x101eacdc8 (0x103d51848). Without it: garrisoned -> 0x101e1f354, else 0x101e1de58.

The tile is first mapped to its region (0x10187f0c4: tile -> 9-bit region index -> region object). If the tile has no region, the order stops there with no error.

For an army it then calls 0x10186e930(tile, the character's FACTION, 0, empty tile set). This is a query on the pathfinder at [faction+0x18]->+0x98->+0x1dd0, from the tile to itself. It is not a path from the army.
- 0x101870888 builds a movement context from the faction. It reads faction flags (for example +0x9e8) and lists from the helper functions 0x101ff56f0 and 0x101ff5954.
- 0x101870a6c then searches from the target for a valid tile.
- If it finds one, it replaces the target with that tile. If it finds none, move_to stops with no error.

## 6. The tile test

The chain is 0x10186e930 -> 0x101870554 -> search 0x101870cac / 0x101870e48 -> per-tile test 0x10186e538.

- The flag words are set at start-up (0x102fc37c8): 0 = stop, 1 = found, 2 = rejected, 6 = rejected and dead end.
- Per-tile test 0x10186e538(faction, 0, 0, tile, 0, excluded tiles):
  1. tile in the excluded set -> 2 (move_to passes an empty set);
  2. tile with no region, or region+0x10 != 0 -> 6 (dead end);
  3. 0x1020218f4(pathfinder, tile, faction) false -> 2. It is false when:
     - the tile's cell is impassable (cell u16 at +6 >= 0x1000; 0x101f04f50), or
     - 0x102021958 finds a blocking character near the tile. A character standing in a garrison is skipped. A character counts if it stands on the tile or 1 tile away and the faction can see it (0x101af0c28: own, allied with shared sight, or in the faction's seen list at faction+0x9d8; this includes the faction's own armies). Further out, it counts if it belongs to a faction that is not friendly (0x101aeb560 reads the diplomacy record, +0x18 -> +0x20 == 0) and the tile is in that character's zone of control (sorted tile list at char+0x290, 0x1019c9340);
  4. otherwise -> 1 (found).
- The search (0x101870cac) is a shortest-path spread from the target over linked tiles (0x101870fc0: 6 neighbour links, plus cost-500 links for special cells of type 5). It has no distance limit (0x1018713d4).
  - A tile that returns 2 spreads to its neighbours.
  - A tile that returns 6 does not spread.
  - The first tile that returns 1 replaces the target.
- A target blocked by armies or zones of control is not a failure: the target moves to the nearest free tile. The test can fail only at the start tile, on a region problem (6) or an impassable cell with no links. Both are fixed map data.

## 7. The march

The chain is 0x101e1de58 -> 0x101ded238 -> 0x101ded354 -> 0x101b7bdac.

- After that check passes, the march function 0x101e1de58 runs two more checks before it asks for a route (0x101e1dff8):
  - 0x101dd6e78: the army's object at force+0x5f8 -> [+0x90] -> current state object O. If O's virtual +0x58 says yes, or O+0x150 holds a pending entry, there is no march.
  - 0x101dd6ec4: the object at [force+0x680] -> [+0x78] -> current state object, with virtual +0x68 and pending entry +0x160.
  - Either check failing sets the result to 0 at 0x101e1e010. The order is dropped before any route query, with no error.
  - The UI code (0x1029d4930) uses the same two checks to choose a cursor state (0xb).
- 0x101ded354 asks the pathfinder for a route from the army's tile to the target (0x101b7bdac). The route uses the character's movement context (0x101a9e310, built from about ten lists: 0x101a9e5bc, 0x1017a7938 x2, 0x101ff5954, 0x1017a7a24, 0x1017a7c40, 0x1017a7d7c, 0x101ff6028, 0x101ff68e8, 0x101ff6efc, 0x101ff6138). It then runs the search 0x1017a95bc. Different landmasses need a link in the list at pathfinder+0x70.
- If there is a route, 0x101ded238 makes a 0x88-byte march object (vtable 0x103d6ad50) and hands it to the character. When the order works, the character's fields +0x8e0, +0x8f0 and +0x8f8 change first, then the position fields.
- If there is no route, it returns 0 and makes no object. Nothing on the general changes and there is no error. When faction+0x850 is set, it also posts an object to model+0x2aa8.
