local HERE = string.match(arg[0] or "", "^(.*)/[^/]*$") or "."
local function q(s) return "'" .. (string.gsub(s, "'", "'\\''")) .. "'" end   -- shell-quote a path
local script_file = arg[1]
local F = dofile(HERE .. "/fake_game.lua")({ here = HERE, script = script_file, dir = arg[2], panels = true })
local dir, gi, rec, key, ck, done, nck, ncase, finish, wr, readf, rmf, ctx, mkui, mkpb, fresh, load_script, count,
	loglines, first_at, fire, take, npend, poll, status, oid, orders, human, brain, BBf, real_rename, REAL_REGIONS =
	F.dir, F.gi, F.rec, F.key, F.ck, F.done, F.nck, F.ncase, F.finish, F.wr, F.readf, F.rmf, F.ctx, F.mkui, F.mkpb,
	F.fresh, F.load_script, F.count, F.loglines, F.first_at, F.fire, F.take, F.npend, F.poll, F.status, F.oid, F.orders,
	F.human, F.brain, F.BBf, F.real_rename, F.REAL_REGIONS

fresh(1)
do
	local first = io.open(dir .. "from_game.log"):read("*l")
	ck(string.find(first, "BUILD_ID BUILD_ID_PLACEHOLDER", 1, true), "BUILD_ID is not the first log line: " .. tostring(first))
	ck(#loglines("RELOAD load=1 turn=1 phase=idle rollback=0") == 1, "RELOAD line for a new game")
	ck(#loglines("RENAME ok") == 1, "RENAME ok not logged once")
	ck(#loglines("SWITCHES deferred") == 1 and count("override_ui") == 0, "switches must wait for the intro at a new game")
	ck(npend("tw_brain_poll") == 1, "FirstTick did not arm exactly one poll")
	ck(readf("game_state.txt") and string.find(readf("game_state.txt"), "load_id=1", 1, true), "game_state.txt not written at FirstTick")
	human(1)
	ck(count("treasury_mod") == 0, "no treasury_mod call")
	ck(#loglines("| STATE turn=1") == 3, "expected 3 STATE lines (2 brains + Rome), got " .. #loglines("| STATE turn=1"))
	ck(#loglines("faction=rom_rome | at_war= |") == 1 and first_at("AUTOPLAY bystander") < first_at("| STATE turn=1"), "Rome's STATE line")
	local s = loglines("faction=rom_carthage | at_war")[1]
	ck(s and string.find(s, "| load=1 | seq=1", 1, true), "Carthage STATE: load=1 seq=1 expected: " .. tostring(s))
	ck(string.find(loglines("faction=rom_rome | at_war")[1], "| load=1 | seq=3", 1, true), "Rome STATE seq=3")
	ck(#loglines("rom_epirus") == 0, "rom_epirus in the log")
	ck(count("disable_saving_game") == 0, "disable_saving_game was called")
	ck(count("force_make_peace(rom_rome,rom_etruscan)") == 1, "bystander peace for Rome not made")
	ck(npend("tw_brain_poll") == 1, "FactionTurnStart armed a second poll")
	local st = status()
	ck(st.phase == "waiting" and st.turn == "1" and st.load == "1" and st.poll == "0" and st.sod, "game_status.txt after the turn start")
	local gs = readf("game_state.txt")
	ck(string.find(gs, "phase=waiting", 1, true) and string.find(gs, "wait_start_sod=40000", 1, true) and string.find(gs, "max_turn=1", 1, true), "game_state.txt keys after the turn start")

	local R, C, M = oid(1, "rom_rome", 1, "aaaaaaaa"), oid(1, "rom_carthage", 1, "bbbbbbbb"), oid(1, "rom_macedon", 1, "cccccccc")
	orders(1, { "t1 rom_rome declare_war rom_tylis #" .. R, "t1 rom_carthage declare_war rom_athens #" .. C, "t1 rom_macedon make_peace rom_tylis #" .. M })
	poll(3)
	ck(count("force_declare_war") == 0 and count("click(button_end_turn)") == 0, "work done before the intro ended")
	ck(#loglines("INTRO waiting") == 1 and #loglines("ORDERS loaded") == 0, "intro-wait line once, the file is not read during the intro")
	ck(status().poll == "3", "poll counter does not rise: " .. tostring(status().poll))
	ck(npend("tw_brain_poll") == 1, "poll not re-armed")

	H.TimeTrigger({ string = "rom_intro_mission_rome" })
	ck(#loglines("INTRO marker rom_intro_mission_rome") == 1, "marker not noted")
	poll(1)
	ck(count("override_ui") == 0 and count("force_declare_war") == 0, "applied one poll after the marker")
	poll(1)
	ck(#loglines("INTRO over") == 1 and #loglines("ORDERS loaded t1 n=3") == 1, "intro over not logged, or the file not loaded after it")
	ck(count("override_ui(disable_event_panel_auto_open,true)") == 1 and count("override_ui(disable_end_of_turn_warnings,true)") == 1 and
		count("set_general_offered_dilemma_permitted") == 0 and count("set_event_generation_enabled") == 0 and
		count("enable_auto_generated_missions") == 0, "override_ui switches set once, others not called")
	ck(#loglines("SWITCH ") == 2, "each of the two switches logged once")
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 1, "Rome's order not applied from the poll")
	ck(count("force_declare_war(rom_carthage") == 0, "a brain's order applied in Rome's poll")
	ck(string.find(SEEN["force_declare_war(rom_rome,rom_tylis)"], R, 1, true), "applied.txt did not hold the id before the order ran")
	local ls = loglines("APPLY ")
	ck(#ls == 2 and string.find(ls[1], "APPLY start " .. R, 1, true) and string.find(ls[2], "APPLY done " .. R, 1, true), "APPLY start/done lines")
	ck(status().phase == "applying", "phase applying")
	poll(2)
	ck(count("click(button_end_turn)") == 0, "turn ended before 3 calm polls")
	poll(1)
	ck(count("click(button_end_turn)") == 1, "turn not ended after 3 calm polls")
	ck(string.find(SEEN.end_status, "phase=ending", 1, true), "phase was not ending when end_turn ran")
	H.FactionTurnEnd(ctx("rom_rome", true, 1))
	brain("rom_carthage", 1)
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 1 and string.find(SEEN["force_declare_war(rom_carthage,rom_athens)"], C, 1, true), "Carthage's order at its own turn start")
	brain("rom_macedon", 1)
	ck(count("force_make_peace(rom_macedon,rom_tylis)") == 1 and string.find(SEEN["force_make_peace(rom_macedon,rom_tylis)"], M, 1, true), "Macedon's order at its own turn start")
	local ids = {}
	for l in string.gmatch(readf("applied.txt"), "[^\n]+") do ids[#ids + 1] = l end
	ck(#ids == 3 and ids[1] == R and ids[2] == C and ids[3] == M, "applied.txt content")

	CUR_TURN = 2
	human(2)
	poll(2)
	ck(count("override_ui") == 2 and count("enable_auto_generated_missions") == 0, "switches set again in the same load")
	ck(status().phase == "waiting" and status().turn == "2", "turn 2 status")
	ck(string.find(readf("game_state.txt"), "max_turn=2", 1, true), "max_turn not saved")
	ck(#loglines("handler error") == 0 and #loglines("POLL error") == 0, "an error was logged")
end
done("new game start")

fresh(11)
do
	human(11)
	ck(status().phase == "waiting", "turn 11 is the last turn")
	CUR_TURN = 12
	H.FactionTurnEnd(ctx("rom_rome", true, 11))
	human(12)
	ck(#loglines("AUTOPLAY stopped: turn 12 is past the last turn 11") == 1, "stop not logged")
	ck(status().phase == "done", "phase not done")
	poll(1)
	ck(npend("tw_brain_poll") == 0, "the poll re-armed after phase done")
	ck(count("click(button_end_turn)") == 0, "the script ended a turn past the last")
end
done("last turn")

fresh(2)
do
	human(2)
	local R, CAR1, CAR2 = oid(2, "rom_rome", 1, "11111111"), oid(2, "rom_carthage", 1, "22222222"), oid(2, "rom_carthage", 2, "33333333")
	orders(2, { "t2 rom_rome declare_war rom_tylis #" .. R, "t2 rom_carthage declare_war rom_athens #" .. CAR1, "t2 rom_carthage march rom_baetica_baeturia #" .. CAR2 })
	ck(count("override_ui") == 2, "switches at FirstTick of turn 2 (a turn after the intro)")
	poll(2)
	local poll_before = tonumber(status().poll)
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 1, "Rome's order not applied")
	brain("rom_carthage", 2)
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 1, "Carthage's war order")
	local gs = readf("game_state.txt")
	ck(string.find(gs, "march.rom_carthage.region=rom_baetica_baeturia", 1, true), "march table not in game_state.txt")
	local sw_before = { count("override_ui(disable_event_panel_auto_open"), count("override_ui(disable_end_of_turn_warnings"), count("set_general_offered_dilemma_permitted"),
		count("set_event_generation_enabled"), count("enable_auto_generated_missions") }
	local mv_before = count("move_to(")

	pending = {}
	H = load_script()
	ck(BBf().load_id == 0 and next(BBf().done) == nil and BBf().f.rom_carthage.march == nil, "a new script starts empty")
	H.FirstTickAfterWorldCreated({})
	ck(BBf().load_id == 2, "load_id not old + 1: " .. tostring(BBf().load_id))
	ck(npend("tw_brain_poll") == 1, "poll not re-armed after the reload")
	ck(BBf().done[R] and BBf().done[CAR1] and BBf().done[CAR2] and not BBf().done[oid(2, "rom_macedon", 1, "x")], "BB.done not rebuilt from applied.txt")
	local sw_after = { count("override_ui(disable_event_panel_auto_open"), count("override_ui(disable_end_of_turn_warnings"), count("set_general_offered_dilemma_permitted"),
		count("set_event_generation_enabled"), count("enable_auto_generated_missions") }
	for i = 1, 2 do ck(sw_after[i] == sw_before[i] + 1, "switch " .. i .. " must be called exactly once at the reload") end
	for i = 3, 5 do ck(sw_after[i] == 0, "switch " .. i .. " is never called") end
	ck(#loglines("RELOAD load=2 turn=2 phase=applying rollback=0") == 1, "RELOAD line: " .. tostring(loglines("RELOAD load=2")[1]))
	ck(BBf().f.rom_carthage.march and BBf().f.rom_carthage.march.region == "rom_baetica_baeturia", "march table not restored")
	ck(BBf().max_turn == 2 and BBf().turn == 2 and BBf().phase == "applying", "state not restored")
	ck(string.find(readf("game_state.txt"), "load_id=2", 1, true), "load_id=2 not saved")
	ck(tonumber(status().poll) >= poll_before, "poll counter went down over the reload")
	ck(count("move_to(") == mv_before, "a march order was given at the reload")

	poll(1)
	ck(tonumber(status().poll) > poll_before, "poll counter must keep rising: " .. status().poll .. " vs " .. poll_before)
	ck(count("click(button_end_turn)") == 0, "ended too early after the reload")
	poll(1)
	ck(count("click(button_end_turn)") == 1, "turn not ended after the reload")
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 1, "Rome's order applied twice over a reload")

	brain("rom_carthage", 2)
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 1, "Carthage's order applied twice over a reload")
	ck(#loglines("RENAME ok") == 2, "RENAME decided once per load")
end
done("orders and reload")

fresh(3)
do
	human(3)
	poll(1)
	local R = oid(3, "rom_rome", 1, "d1d1d1d1")
	orders(3, { "t3 rom_rome declare_war rom_tylis #" .. R }, { noend = true })
	poll(3)
	ck(count("click(button_end_turn)") == 0 and count("force_declare_war") == 0, "a file without END was used")
	ck(#loglines("ORDERS incomplete t3") == 1, "ORDERS incomplete logged once, got " .. #loglines("ORDERS incomplete t3"))

	wr("orders_t3.txt", "ORDERS v2 turn=3 load=1 rulers=3\nt3 rom_rome declare_war rom_ty")
	poll(1)
	wr("orders_t3.txt", "ORDERS v2 turn=3 load=1 rulers=3\nt3 rom_rome declare_war rom_tylis #" .. R .. "\nEND 2\n")
	poll(1)
	ck(count("force_declare_war") == 0 and count("click(button_end_turn)") == 0, "a file with a wrong count was used")
	ck(#loglines("ORDERS loaded") == 0, "loaded must not be logged for a bad file")

	orders(3, { "t3 rom_rome declare_war rom_tylis #" .. R })
	poll(1)
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 1 and #loglines("ORDERS loaded t3 n=1") == 1, "whole file not applied")
	ck(count("click(button_end_turn)") == 0, "ended in the apply poll")
	poll(3)
	ck(count("click(button_end_turn)") == 1, "end_turn once after the file")
	ck(#loglines("ORDERS incomplete t3") == 1, "incomplete logged again")
end
done("incomplete orders file")

fresh(5)
do
	human(5)
	wr("bridge_status.txt", "pid=1\nbeat=7\nturn=5\nphase=deciding\n")
	local n = 0
	while #loglines("TURN_SKIPPED") == 0 and n < 400 do poll(1); n = n + 1 end
	ck(#loglines("TURN_SKIPPED t5 load=1 reason=timeout") == 1, "timeout skip: " .. tostring(loglines("TURN_SKIPPED")[1]))
	ck(n >= 200 and n <= 202, "skipped at poll " .. n .. ", expected about 201 (601-603 s)")
	ck(count("click(button_end_turn)") == 1 and status().phase == "skipped", "skip: end_turn once and phase skipped")
	ck(status().phase == "skipped", "status phase after the skip")

	H.FactionTurnEnd(ctx("rom_rome", true, 5))
	local C = oid(5, "rom_carthage", 1, "e5e5e5e5")
	orders(5, { "t5 rom_rome declare_war rom_tylis #" .. oid(5, "rom_rome", 1, "e4e4e4e4"), "t5 rom_carthage declare_war rom_athens #" .. C })
	poll(3)
	brain("rom_carthage", 5)
	ck(count("force_declare_war") == 0, "a late file was applied")
	ck(#loglines("ORDERS not applied for rom_carthage: turn 5 was skipped") == 1, "skip not noted at the brain's turn")
	ck(count("click(button_end_turn)") == 1, "end_turn again after the skip")

	CUR_TURN = 6
	human(6)
	orders(6, { "t6 rom_rome declare_war rom_tylis #" .. oid(6, "rom_rome", 1, "e6e6e6e6") })
	poll(1)
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 1, "turn 6 not applied after a skip")
	poll(3)
	ck(count("click(button_end_turn)") == 2, "turn 6 not ended")

	H.FactionTurnEnd(ctx("rom_rome", true, 6))
	CUR_TURN = 7
	human(7)
	local m = 0
	while #loglines("TURN_SKIPPED t7") == 0 and m < 600 do
		m = m + 1
		wr("bridge_status.txt", "pid=1\nbeat=" .. (100 + m) .. "\nturn=7\nphase=deciding\n")
		poll(1)
	end
	ck(#loglines("TURN_SKIPPED t7 load=1 reason=hard_cap") == 1, "hard cap skip: " .. tostring(loglines("TURN_SKIPPED t7")[1]))
	ck(m >= 400 and m <= 402, "hard cap at poll " .. m .. ", expected about 401 (1201-1203 s)")

	H.FactionTurnEnd(ctx("rom_rome", true, 7))
	CUR_TURN = 8
	CLOCK = 86400 - 100
	human(8)
	wr("bridge_status.txt", "pid=1\nbeat=1\nturn=8\nphase=idle\n")
	local k = 0
	while #loglines("TURN_SKIPPED t8") == 0 and k < 400 do poll(1); k = k + 1 end
	ck(#loglines("TURN_SKIPPED t8 load=1 reason=timeout") == 1 and k >= 200 and k <= 202, "timeout across midnight at poll " .. k)
	ck(status().sod and tonumber(status().sod) < 86400, "sod must stay under 86400")
	ck(#loglines("POLL error") == 0, "poll error")

	H.FactionTurnEnd(ctx("rom_rome", true, 8))
	CUR_TURN = 9
	human(9)
	local q = 0
	while #loglines("TURN_SKIPPED t9") == 0 and q < 600 do
		q = q + 1
		if q <= 185 then wr("bridge_status.txt", "pid=1\nbeat=" .. (500 + q) .. "\nturn=9\nphase=deciding\n") end
		poll(1)
	end
	ck(#loglines("TURN_SKIPPED t9 load=1 reason=timeout") == 1 and q >= 200 and q <= 202, "stale-beat timeout at poll " .. q)

	ARM_FAIL = true
	poll(1)
	ARM_FAIL = false
	ck(npend("tw_brain_poll") == 0, "the failed re-arm left a poll pending")
	brain("rom_carthage", 9)
	ck(npend("tw_brain_poll") == 1, "FactionTurnStart must arm a poll when none is pending")
	brain("rom_macedon", 9)
	ck(npend("tw_brain_poll") == 1, "FactionTurnStart armed a second poll while one was pending")
end
done("order wait timeout")

fresh(4)
do
	human(4)
	local CAR1 = oid(4, "rom_carthage", 1, "f1f1f1f1")
	local line = "t4 rom_carthage declare_war rom_athens #" .. CAR1
	orders(4, { line })
	brain("rom_carthage", 4)
	brain("rom_carthage", 4)
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 1, "applied twice in one load")
	orders(4, { line }); orders(4, { line })
	brain("rom_carthage", 4)
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 1, "applied after the file was delivered again")
	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	brain("rom_carthage", 4)
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 1, "applied again after a reload")

	local CAR2 = oid(4, "rom_carthage", 1, "f2f2f2f2")
	orders(4, { "t4 rom_carthage declare_war rom_syracuse #" .. CAR2 })
	brain("rom_carthage", 4)
	ck(count("force_declare_war(rom_carthage,rom_syracuse)") == 1 and count("force_declare_war(rom_carthage,rom_athens)") == 1, "changed answer not applied once")
	local n = 0
	for l in string.gmatch(readf("applied.txt"), "[^\n]+") do n = n + 1 end
	ck(n == 2, "applied.txt must hold 2 ids, holds " .. n)

	orders(4, { "t4 rom_macedon make_peace rom_tylis #" .. oid(4, "rom_macedon", 1, "f3f3f3f3") })
	brain("rom_carthage", 4)
	ck(count("force_make_peace(rom_macedon") == 0, "a line of another faction was applied")

	orders(4, { "t9 rom_carthage declare_war rom_sparta #" .. oid(9, "rom_carthage", 1, "f4f4f4f4") })
	brain("rom_carthage", 4)
	ck(count("force_declare_war(rom_carthage,rom_sparta)") == 0, "a line of another turn was applied")
end
done("orders applied once")

fresh(2)
do
	human(2)
	local dil = mkui("button_dismiss_results")
	poll(1)
	ck(dil.clicks == 1, "one click per poll expected, got " .. dil.clicks)
	poll(1)
	ck(dil.clicks == 2, "second poll click")
	poll(18)
	ck(dil.clicks == 20, "20 clicks expected at the cap, got " .. dil.clicks)
	poll(5)
	ck(dil.clicks == 20, "clicked after the cap: " .. dil.clicks)
	ck(#loglines("KEEPER cap of 20 clicks reached") == 1, "cap must be logged once")
	ck(#loglines("action=click button_dismiss_results") == 20, "20 KEEPER click lines")
	H.FactionTurnEnd(ctx("rom_rome", true, 2))
	CUR_TURN = 3
	brain("rom_carthage", 3)
	poll(1)
	ck(dil.clicks == 21, "no click in the new turn: " .. dil.clicks)

	dil.vis = false
	poll(2)
	ck(dil.clicks == 21, "a hidden button was clicked")
end
done("pop-up click cap")

fresh(2)
do
	human(2)
	local R2, K2 = oid(2, "rom_rome", 1, "a2a2a2a2"), oid(2, "rom_carthage", 1, "k2k2k2k2")
	orders(2, { "t2 rom_rome declare_war rom_tylis #" .. R2, "t2 rom_carthage declare_war rom_athens #" .. K2 })
	poll(1); poll(3)
	ck(count("click(button_end_turn)") == 1, "turn 2 not played")
	H.FactionTurnEnd(ctx("rom_rome", true, 2))
	brain("rom_carthage", 2)
	CUR_TURN = 3
	human(3)
	local R3, K3 = oid(3, "rom_rome", 1, "a3a3a3a3"), oid(3, "rom_carthage", 1, "k3k3k3k3")
	orders(3, { "t3 rom_rome make_peace rom_etruscan #" .. R3, "t3 rom_carthage declare_war rom_sparta #" .. K3 })
	poll(1); poll(3)
	H.FactionTurnEnd(ctx("rom_rome", true, 3))
	brain("rom_carthage", 3)
	ck(count("force_declare_war(rom_carthage,rom_sparta)") == 1, "Carthage's turn-3 order")
	CUR_TURN = 4
	human(4)
	local R4 = oid(4, "rom_rome", 1, "a4a4a4a4")
	orders(4, { "t4 rom_rome declare_war rom_athens #" .. R4 })
	poll(1)
	ck(string.find(readf("game_state.txt"), "max_turn=4", 1, true), "max_turn 4 not saved")
	local peace_before = count("force_make_peace(rom_rome,rom_etruscan)")

	pending = {}
	CUR_TURN = 3
	H = load_script()
	H.FirstTickAfterWorldCreated({})
	ck(#loglines("RELOAD load=2 turn=3 phase=waiting rollback=1") == 1, "RELOAD rollback line: " .. tostring(loglines("RELOAD load=2")[1]))
	ck(BBf().done[R2] == true and BBf().done[K2] == true and BBf().done[R3] == nil and BBf().done[K3] == nil and BBf().done[R4] == nil, "rollback drops turn 3+ ids, keeps earlier")
	ck(BBf().max_turn == 3 and BBf().turn == 3 and BBf().phase == "waiting", "state after a rollback")
	ck(string.find(readf("game_state.txt"), "max_turn=3", 1, true), "max_turn not lowered in the file")
	ck(npend("tw_brain_poll") == 1, "poll not armed after a rollback")
	poll(1)
	ck(count("force_make_peace(rom_rome,rom_etruscan)") == peace_before + 1, "turn 3's order must be applied again after a rollback")
	poll(3)
	ck(count("click(button_end_turn)") == 3, "turn 3 not ended again")
	brain("rom_carthage", 3)
	ck(count("force_declare_war(rom_carthage,rom_sparta)") == 2, "Carthage's turn-3 order not applied again after the rollback")

	orders(2, { "t2 rom_rome declare_war rom_tylis #" .. R2, "t2 rom_carthage declare_war rom_athens #" .. K2 })
	brain("rom_carthage", 2)
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 1, "turn 2's id was dropped")

	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	ck(#loglines("rollback=1") == 1 and #loglines("RELOAD load=3 turn=3") == 1, "a reload at the same turn must not be a rollback")
	ck(BBf().done[R3] == true and BBf().done[K3] == true, "ids lost over a plain reload")

	local ap = readf("applied.txt")
	ck(string.find(ap, R2, 1, true) and string.find(ap, K2, 1, true) and not string.find(ap, R4, 1, true), "applied.txt after rollback: turn 2 kept, turn 4 gone")
	ck(not io.open(dir .. "applied.tmp", "r"), "applied.tmp left behind")

	local R4b = oid(4, "rom_rome", 2, "b4b4b4b4")
	H.FactionTurnEnd(ctx("rom_rome", true, 3))
	CUR_TURN = 4
	human(4)
	orders(4, { "t4 rom_rome declare_war rom_athens #" .. R4 })
	local wars_before = count("force_declare_war(rom_rome,rom_athens)")
	poll(1)
	ck(count("force_declare_war(rom_rome,rom_athens)") == wars_before + 1, "turn-4 id applied again in the new timeline")
	ck(string.find(readf("applied.txt"), R4, 1, true), "the applied id was not written to applied.txt")

	CUR_TURN = 3
	pending = {}
	H.FirstTickAfterWorldCreated({})
	orders(3, { "t3 rom_rome make_peace rom_etruscan #" .. R3 })
	poll(1)
	ck(string.find(readf("applied.txt"), R3, 1, true) and not string.find(readf("applied.txt"), R4, 1, true), "applied.txt holds R3, not R4, after second rollback")
end
done("several turns")

fresh(6)
do
	human(6)
	local R1, R2 = oid(6, "rom_rome", 1, "b1b1b1b1"), oid(6, "rom_rome", 2, "b2b2b2b2")
	ck(count("click(button_end_turn)") == 0, "end_turn at the turn start")

	poll(2)
	ck(status().phase == "waiting" and count("click(button_end_turn)") == 0, "waiting for the file")
	orders(6, { "t6 rom_rome march rom_macedonia_makedonia #" .. R1, "t6 rom_rome declare_war rom_tylis #" .. R2 })
	local a = ARMIES.rom_rome[1]
	poll(1)
	ck(count("move_to(faction:rom_rome,forename:77") == 1, "Rome's march not ordered once: " .. count("move_to("))
	ck(count("disable_movement_for_faction(rom_rome)") == 0, "Rome's faction moves were switched off")
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 1, "Rome's second order")
	ck(status().phase == "applying" and BBf().calm_polls == 0, "phase applying after the apply poll")
	a.x = a.x + 5
	poll(1)
	ck(BBf().calm_polls == 0, "a moving army is not calm")
	a.x = a.x + 5
	poll(1)
	ck(BBf().calm_polls == 0 and count("click(button_end_turn)") == 0, "still moving")
	poll(1); ck(BBf().calm_polls == 1 and count("click(button_end_turn)") == 0, "calm 1")
	poll(1); ck(BBf().calm_polls == 2 and count("click(button_end_turn)") == 0, "calm 2")
	poll(1); ck(count("click(button_end_turn)") == 1, "end_turn after the third calm poll")
	ck(string.find(SEEN.end_status, "phase=ending", 1, true), "phase ending before end_turn")
	ck(count("move_to(") == 1, "a second move order")

	H.FactionTurnEnd(ctx("rom_rome", true, 6))
	CUR_TURN = 7
	human(7)
	orders(7, { "t7 rom_rome declare_war rom_athens #" .. oid(7, "rom_rome", 1, "b3b3b3b3") })
	BBf().f.rom_rome.march = nil
	poll(1)
	ck(count("force_declare_war(rom_rome,rom_athens)") == 1 and count("click(button_end_turn)") == 1, "apply poll of turn 7")
	poll(2)
	ck(count("click(button_end_turn)") == 1, "ended after 2 polls")
	poll(1)
	ck(count("click(button_end_turn)") == 2, "end_turn after 3 calm polls with no moves")

	H.FactionTurnEnd(ctx("rom_rome", true, 7))
	CUR_TURN = 8
	human(8)
	orders(8, { "t8 rom_carthage march rom_baetica_baeturia #" .. oid(8, "rom_carthage", 1, "b4b4b4b4"), "t8 rom_carthage declare_war rom_athens #" .. oid(8, "rom_carthage", 2, "b5b5b5b5") })
	local mv = count("move_to(faction:rom_carthage")
	poll(1)

	ck(count("move_to(faction:rom_carthage") == mv and #loglines("ORDER queued rom_carthage verb=march region=rom_baetica_baeturia (now)") == 1, "the brain's march must be queued, not given, in Rome's poll")
	ck(#loglines("ORDER queued rom_carthage") == 1, "exactly one queue line")
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 0, "a brain's war order applied in Rome's poll")
	brain("rom_carthage", 8)
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 1, "the brain's war order at its own turn")
	ck(#loglines("handler error") == 0 and #loglines("POLL error") == 0, "errors logged")
end
done("Rome march order")

fresh(2)
do
	human(2)
	local before = tonumber(status().poll)
	BBf().fail_next_poll = true
	ck(take("tw_brain_poll")); CLOCK = CLOCK + 3
	fire(H, "tw_brain_poll")
	ck(npend("tw_brain_poll") == 1, "the poll was not re-armed before the error")
	ck(#loglines("POLL error: ") == 1 and string.find(loglines("POLL error: ")[1], "injected poll error", 1, true), "error not logged")
	ck(tonumber(status().poll) == before + 1, "the heartbeat must still be written after an error")
	orders(2, { "t2 rom_rome declare_war rom_tylis #" .. oid(2, "rom_rome", 1, "c1c1c1c1") })
	poll(1)
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 1, "the poll did not work after the error")
	poll(3)
	ck(count("click(button_end_turn)") == 1, "turn not ended after the error")

	H.FactionTurnStart({})
	ck(#loglines("FactionTurnStart handler error") == 1, "handler error not logged")
end
done("error in a poll")

do
	local text = io.open(script_file):read("*a")
	ck(not string.find(text, "os.time", 1, true), "script text contains os.time")
	ck(not string.find(text, "os.clock", 1, true), "script text contains os.clock")
	ck(not string.find(text, "rom_epirus", 1, true), "rom_epirus is not in the script")
	local _, n = string.gsub(text, 'BB%.build_id = "BUILD_ID_PLACEHOLDER"', "")
	ck(n == 1, "the placeholder line must be there once")
	local code = {}
	for l in string.gmatch(text, "[^\n]+") do code[#code + 1] = (string.gsub(l, "%-%-.*$", "")) end
	code = table.concat(code, "\n")
	ck(not string.find(code, "disable_saving_game", 1, true), "disable_saving_game in the code")
	ck(not string.find(code, "to_game.txt", 1, true) and not string.find(code, "ready.txt", 1, true), "script does not use to_game.txt or ready.txt")

	local bad_h, big = nil, nil
	for l in string.gmatch(text, "[^\n]+") do
		local c = string.gsub(l, "%-%-.*$", "")
		if string.find(c, "is_human", 1, true) and not string.find(c, "pcall(function() human = context:faction():is_human() end)", 1, true) then bad_h = l end
		for num in string.gmatch(c, "%d+") do if tonumber(num) > 1000000 then big = l end end
	end
	ck(bad_h == nil, "is_human outside the two turn-start reads: " .. tostring(bad_h))
	ck(big == nil, "number above 1,000,000: " .. tostring(big))
end
done("script source text")

local vec_path = HERE .. "/records/orders_vectors.json"
local have_vec = io.open(vec_path, "r")
if have_vec then have_vec:close() end
fresh(9, { nofirst = true })
do
	local H1 = "ORDERS v2 turn=9 load=1 rulers=3\n"
	local O1, O2 = "t9 rom_rome declare_war rom_tylis #9.rom_rome.1.aaaaaaaa\n", "t9 rom_carthage declare_war rom_athens #9.rom_carthage.1.bbbbbbbb\n"
	local cases = {
		{ "complete, 2 orders", H1 .. O1 .. O2 .. "END 2\n", 2 },
		{ "complete, 0 orders", H1 .. "END 0\n", 0 },
		{ "no END", H1 .. O1 .. O2, nil },
		{ "END too high", H1 .. O1 .. O2 .. "END 3\n", nil },
		{ "END too low", H1 .. O1 .. O2 .. "END 1\n", nil },
		{ "cut order line, no END", H1 .. O1 .. "t9 rom_carthage decl", nil },
		{ "END with no count", H1 .. O1 .. "END\n", nil },
		{ "END with a letter", H1 .. O1 .. "END x\n", nil },
		{ "empty file", "", nil },
		{ "END only", "END 0\n", nil },
		{ "no header line", O1 .. O2 .. "END 2\n", nil },
		{ "CRLF line ends", "ORDERS v2 turn=9 load=1 rulers=3\r\n" .. O1:gsub("\n", "\r\n") .. "END 1\r\n", 1 },
		{ "blank lines after END", H1 .. O1 .. "END 1\n\n\n", 1 },
		{ "a line after END", H1 .. O1 .. "END 1\n" .. O2, nil },
		{ "order line with no id (counted, not applied)", H1 .. O1 .. "t9 rom_carthage declare_war rom_athens\n" .. "END 2\n", 2 },
	}
	for _, c in ipairs(cases) do
		wr("orders_t9.txt", c[2])
		local list, why = TW.load_orders(9)
		if c[3] == nil then ck(list == nil, "must reject: " .. c[1])
		else ck(list ~= nil and #list == c[3], "must accept with " .. c[3] .. " lines: " .. c[1]) end
	end
	wr("orders_t9.txt", H1 .. O1 .. "t9 rom_carthage declare_war rom_athens\nEND 2\n")
	local list = TW.load_orders(9)
	ck(list[1].id == "9.rom_rome.1.aaaaaaaa" and list[1].faction == "rom_rome" and list[1].turn == 9 and list[1].rest == "rom_rome declare_war rom_tylis", "parsed fields")
	ck(list[2].bad == true, "a line with no id is marked bad")
	ck(TW.load_orders(10) == nil, "a missing file is not ready")

	local nvec = 0
	if have_vec then
		wr("vec_convert.py", [[
import json, sys
d = json.load(open(sys.argv[1]))
for v in d['file_vectors']:
    print('F|%s|%d|%d|%s|%s' % (v['name'], v['turn'], 1 if v['accept'] else 0, ','.join(v['ids']), v['text'].encode().hex()))
for v in d['id_vectors']:
    print('I|%d|%s|%s|%s' % (v['turn'], v['faction'], v['action'], v['expected_id']))
]])
		local p = assert(io.popen("python3 -I " .. q(dir .. "vec_convert.py") .. " " .. q(vec_path)))
		local nf, ni = 0, 0
		for l in p:lines() do
			local k, rest = string.match(l, "^(%a)|(.*)$")
			if k == "F" then
				local name, turn, acc, ids, hex = string.match(rest, "^([^|]*)|(%d+)|(%d)|([^|]*)|(%x*)$")
				local text = string.gsub(hex, "%x%x", function(h) return string.char(tonumber(h, 16)) end)
				wr("orders_t" .. turn .. ".txt", text)
				local list = TW.load_orders(tonumber(turn))
				if acc == "0" then
					ck(list == nil, "vector " .. name .. ": must be rejected")
				else
					ck(list ~= nil, "vector " .. name .. ": must be accepted")
					local got = {}
					for _, it in ipairs(list) do if not it.bad then got[#got + 1] = it.id end end
					ck(table.concat(got, ",") == ids, "vector " .. name .. ": ids " .. table.concat(got, ",") .. " expected " .. ids)
				end
				nf = nf + 1
			elseif k == "I" then
				local turn, fac, action, eid = string.match(rest, "^(%d+)|([^|]*)|([^|]*)|(.*)$")
				wr("orders_t" .. turn .. ".txt", "ORDERS v2 turn=" .. turn .. " load=1 rulers=1\nt" .. turn .. " " .. fac .. " " .. action .. " #" .. eid .. "\nEND 1\n")
				local list = TW.load_orders(tonumber(turn))
				ck(list and list[1] and list[1].id == eid and list[1].faction == fac and list[1].rest == fac .. " " .. action and list[1].turn == tonumber(turn), "id vector " .. eid)
				ni = ni + 1
			end
		end
		p:close()
		ck(nf > 0 and ni > 0, "no vectors read")
		nvec = nf + ni
		rmf("vec_convert.py")
	end
	done("orders file parsing", have_vec and (nvec .. " vectors from records/orders_vectors.json, plus hand-written files") or "records/orders_vectors.json does not exist: hand-written files only")
end

fresh(8)
do
	human(8)
	wr("bridge_status.txt", "pid=1\nbeat=1\nturn=8\nphase=idle\n")
	wr("hold.txt", "hold\n")
	poll(300)
	ck(#loglines("TURN_SKIPPED") == 0, "the wait was counted while hold.txt existed")
	local el = (TW.sod() - BBf().wait_start_sod) % 86400
	ck(el < 10, "elapsed after the hold should be under 10 s, is " .. el)
	rmf("hold.txt")
	local n = 0
	while #loglines("TURN_SKIPPED") == 0 and n < 400 do poll(1); n = n + 1 end
	ck(n >= 195 and n <= 205, "after the hold the wait counts again (skip at poll " .. n .. ")")

	H.FactionTurnEnd(ctx("rom_rome", true, 8))
	CUR_TURN = 9
	human(9)
	wr("stop.txt", "stop\n")
	local e0 = count("click(button_end_turn)")
	local s0 = count("end_turn(")
	poll(1)
	ck(#loglines("STOP stop.txt seen") == 1, "STOP not logged")
	ck(count("click(button_end_turn)") == e0 and count("end_turn(") == s0 and count("InterfaceFunction(QuitForScript)") == 1, "QuitForScript without ending the turn")
	ck(status().phase == "done", "phase done not written: " .. tostring(status().phase))
	poll(1)
	ck(npend("tw_brain_poll") == 0, "the poll re-armed after done")

	fresh(3)
	human(3)
	poll(1)
	BBf().phase = "ending"
	wr("stop.txt", "stop\n")
	poll(2)
	ck(count("InterfaceFunction") == 0 and BBf().phase == "ending", "stopped outside the human's turn")
	H.FactionTurnEnd(ctx("rom_rome", true, 3))
	CUR_TURN = 4
	human(4)
	ck(#loglines("STOP stop.txt at the turn start") == 1 and count("InterfaceFunction(QuitForScript)") == 1 and BBf().phase == "done", "stop at the next human turn start")
	ck(#loglines("| STATE turn=4") == 0, "STATE lines written for a turn that never starts")

	rmf("stop.txt")
	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	ck(BBf().phase == "idle" and npend("tw_brain_poll") == 1, "phase done must be cleared at FirstTick without stop.txt")
end
done("hold file")

fresh(2, { nofirst = true })
do
	os.rename = function() return nil, "denied" end
	H.FirstTickAfterWorldCreated({})
	ck(#loglines("RENAME failed") == 1, "RENAME failed not logged")
	human(2)
	poll(3)
	ck(readf("game_status.txt") == nil and readf("game_state.txt") == nil, "plain files written although rename failed")
	local a, b = readf("game_status_a.txt"), readf("game_status_b.txt")
	ck(a and b, "both status files expected after several writes")
	local sa, sb = tonumber(string.match(a, "seq=(%d+)")), tonumber(string.match(b, "seq=(%d+)"))
	ck(sa and sb and sa ~= sb and math.abs(sa - sb) == 1, "seq must differ by 1: " .. tostring(sa) .. " " .. tostring(sb))
	local hi = (sa > sb) and a or b
	ck(string.find(hi, "poll=3", 1, true) and string.find(hi, "phase=waiting", 1, true), "the higher seq must hold the latest poll")
	ck(readf("game_state_a.txt") or readf("game_state_b.txt"), "game_state a/b files missing")

	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	ck(BBf().load_id == 2 and BBf().turn == 2 and BBf().phase == "waiting", "state not restored from the a/b pair")
	local a2, b2 = readf("game_status_a.txt"), readf("game_status_b.txt")
	local s2 = math.max(tonumber(string.match(a2, "seq=(%d+)")), tonumber(string.match(b2, "seq=(%d+)")))
	ck(s2 > math.max(sa, sb), "seq must keep rising over a reload: " .. s2)
	os.rename = real_rename
end
done("failed rename")

fresh(2)
do
	human(2)

	H.PanelOpenedCampaign({ string = "mystery_panel" })
	H.PanelOpenedCampaign({ string = "mystery_panel" })
	ck(#loglines("KEEPER panel=mystery_panel known_buttons_visible=") == 0, "the buttons report ran inside the panel event")
	poll(1)
	ck(#loglines("KEEPER panel=mystery_panel action=logged turn=2") == 1, "panel kind must be logged once")
	ck(#loglines("KEEPER panel=mystery_panel known_buttons_visible=") == 1, "buttons line once")
	ck(count("InterfaceFunction") == 0, "no QuitForScript expected")

	local dis = mkui("button_dismiss_results")
	H.PanelOpenedCampaign({ string = "popup_battle_results" })
	ck(dis.clicks == 0, "clicked inside the panel event")
	poll(1)
	ck(dis.clicks == 1 and #loglines("KEEPER panel=popup_battle_results action=click button_dismiss_results turn=2") == 1, "results not dismissed")
	ck(#loglines("known_buttons_visible=button_dismiss_results") == 1, "visible known button not reported")
	dis.vis = false
	H.PanelClosedCampaign({ string = "popup_battle_results" })
	ck(#loglines("KEEPER panel=popup_battle_results action=closed turn=2") == 1, "closed not logged")

	local stray = mkui("options_bar1")
	poll(2)
	ck(stray.clicks == 0, "options_bar1 outside its panel was clicked")
	local evo = mkui("enemy_vassal_options")
	local ob1 = { id = "options_bar1", vis = true, clicks = 0, state = "active" }
	function ob1:Visible() return self.vis end
	function ob1:SimulateClick() self.clicks = self.clicks + 1; return true end
	function ob1:CurrentState() return self.state end
	function evo:Find(id) if id == "options_bar1" then return ob1 end return nil end
	UI["options_bar1"] = nil
	H.PanelOpenedCampaign({ string = "enemy_vassal_options" })
	poll(1)
	ck(ob1.clicks == 1 and #loglines("KEEPER panel=enemy_vassal_options action=click options_bar1") == 1, "the satrapy pop-up's options_bar1 not clicked once")
	evo.vis = false; ob1.vis = false
	H.PanelClosedCampaign({ string = "enemy_vassal_options" })
	UI["enemy_vassal_options"] = nil

	local other = mkui("button_something_else")
	poll(3)
	ck(other.clicks == 0, "an id outside the table was clicked")
	H.FactionTurnEnd(ctx("rom_rome", true, 2))

	local function prebattle(att_s, def_s, retreat_state, pb_ok)
		UI = {}
		local atk, ret, ar = mkui("button_attack"), mkui("button_retreat", retreat_state ~= nil, retreat_state), mkui("button_autoresolve")
		if pb_ok == false then PB = nil else PB = mkpb("rom_carthage", att_s, "rom_rome", def_s) end
		BBf().panel_acted = {}; BBf().keeper_clicks = 0
		H.PanelOpenedCampaign({ string = "popup_pre_battle" })
		ck(atk.clicks + ret.clicks + ar.clicks == 0, "pre-battle clicked inside the panel event")
		poll(1)
		local res = atk.clicks .. "/" .. ret.clicks .. "/" .. ar.clicks
		H.PanelClosedCampaign({ string = "popup_pre_battle" })
		return res
	end
	CUR_TURN = 2
	brain("rom_carthage", 2)
	ck(prebattle(10, 12) == "0/0/1", "ours 12 vs 10: autoresolve")
	ck(prebattle(15, 12) == "0/0/1", "ours 12 vs 15 = 0.8: autoresolve")
	ck(prebattle(20, 12, "active") == "0/1/0", "ours 12 vs 20: retreat when enabled")
	ck(prebattle(20, 12, "inactive") == "0/0/1", "retreat disabled: autoresolve")
	ck(prebattle(20, 12) == "0/0/1", "no retreat button: autoresolve")
	local rr = prebattle(10, 12, nil, false); ck(rr == "0/0/1", "no strength read: autoresolve, got " .. rr)
	ck(#loglines("KEEPER prebattle rule: autoresolve (stronger)") == 2, "rule lines")

	UI = {}
	mkui("button_attack"); mkui("button_retreat")
	local ar2 = mkui("button_autoresolve")
	PB = mkpb("rom_carthage", 10, "rom_rome", 12)
	BBf().panel_acted = {}
	H.PanelOpenedCampaign({ string = "popup_pre_battle" })
	poll(3)
	ck(ar2.clicks == 1, "pre-battle clicked more than once per opening: " .. ar2.clicks)
	H.PanelClosedCampaign({ string = "popup_pre_battle" })

	H.FactionTurnEnd(ctx("rom_carthage", false, 2))
	CUR_TURN = 3
	human(3)
	H.FactionTurnEnd(ctx("rom_rome", true, 3))
	brain("rom_carthage", 3)
	UI = {}
	local ar3 = mkui("button_autoresolve", false)
	PB = mkpb("rom_carthage", 10, "rom_rome", 12)
	BBf().panel_acted = {}; BBf().keeper_clicks = 0
	H.PanelOpenedCampaign({ string = "popup_pre_battle" })
	poll(12)
	ck(ar3.clicks == 0, "no click while the button is hidden")
	ar3.vis = true
	poll(1)
	ck(ar3.clicks == 1 and #loglines("30 s without a click") == 1, "autoresolve after 30 s, clicks " .. ar3.clicks)
	H.PanelClosedCampaign({ string = "popup_pre_battle" })

	fresh(2)
	human(2)
	local function pb2(att_s, def_s, retreat_state)
		UI = {}
		local atk, ret, ar = mkui("button_attack"), mkui("button_retreat", retreat_state ~= nil, retreat_state), mkui("button_autoresolve")
		PB = mkpb("rom_carthage", att_s, "rom_rome", def_s)
		BBf().panel_acted = {}; BBf().keeper_clicks = 0
		H.PanelOpenedCampaign({ string = "popup_pre_battle" })
		ck(atk.clicks + ret.clicks + ar.clicks == 0, "pre-battle clicked inside the panel event")
		poll(1)
		local res = atk.clicks .. "/" .. ret.clicks .. "/" .. ar.clicks
		H.PanelClosedCampaign({ string = "popup_pre_battle" })
		return res
	end
	ck(pb2(10, 12) == "0/0/1", "Rome's own turn, stronger: autoresolve")
	ck(pb2(15, 12) == "0/0/1", "Rome's own turn, 0.8: autoresolve")
	ck(pb2(20, 12, "active") == "0/1/0", "Rome's own turn, weaker: retreat")
	ck(pb2(20, 12, "inactive") == "0/0/1", "Rome's own turn, weaker, retreat disabled: autoresolve")
	H.FactionTurnEnd(ctx("rom_rome", true, 2))
	brain("rom_carthage", 2)
	ck(pb2(10, 12) == "0/0/1", "computer turn, stronger: autoresolve")
	ck(pb2(20, 12, "active") == "0/1/0", "computer turn, weaker: retreat")
	ck(pb2(20, 12) == "0/0/1", "computer turn, weaker, no retreat button: autoresolve")
	ck(#loglines("KEEPER prebattle rule: autoresolve (stronger)") == 3, "rule lines for the stronger case")

	fresh(2)
	human(2)
	CUR_TURN = 2
	H.PanelOpenedCampaign({ string = "character_dies_commanding_replace" })
	poll(20)
	ck(#loglines("KEEPER stuck panel=character_dies_commanding_replace") == 0 and not readf("stop.txt"), "stuck too early")
	poll(1)
	ck(#loglines("KEEPER stuck panel=character_dies_commanding_replace") == 1, "stuck not logged")
	ck(readf("stop.txt") ~= nil, "stop.txt not created for a stuck panel")
	ck(#loglines("STOP stop.txt seen") == 1 and BBf().phase == "done" and count("InterfaceFunction(QuitForScript)") == 1, "the stuck panel must end the run")
	poll(1)
	ck(#loglines("KEEPER stuck panel=character_dies_commanding_replace") == 1 and npend("tw_brain_poll") == 0, "stuck logged more than once, or the poll went on")

	fresh(2)
	human(2)
	CUR_TURN = 2
	H.PanelOpenedCampaign({ string = "units_panel" })
	poll(20)
	ck(#loglines("KEEPER long open panel=units_panel") == 0, "long open logged too early")
	poll(1)
	ck(#loglines("KEEPER long open panel=units_panel s=63") == 1, "long open not logged (with its seconds)")
	ck(#loglines("KEEPER stuck") == 0 and not readf("stop.txt"), "units_panel stopped the run")
	poll(5)
	ck(#loglines("KEEPER long open panel=units_panel") == 1, "long open logged more than once")
	ck(#loglines("STOP stop.txt seen") == 0 and BBf().phase ~= "done" and npend("tw_brain_poll") == 1, "the run must go on")
	H.PanelClosedCampaign({ string = "units_panel" })
	H.PanelOpenedCampaign({ string = "units_panel" })
	poll(21)
	ck(#loglines("KEEPER long open panel=units_panel") == 2, "a new opening of the panel not logged again")
	ck(#loglines("KEEPER stuck") == 0 and not readf("stop.txt"), "units_panel stopped the run on its second opening")

	fresh(2)
	human(2)
	CUR_TURN = 2
	H.PanelOpenedCampaign({ string = "popup_pre_battle" })
	poll(21)
	ck(#loglines("KEEPER stuck panel=popup_pre_battle") == 1 and readf("stop.txt") ~= nil, "a stuck pre-battle box did not stop the run")
	ck(#loglines("STOP stop.txt seen") == 1 and BBf().phase == "done", "the stuck pre-battle box must end the run")

	fresh(2)
	human(2)
	H.PanelOpenedCampaign({ string = "short_panel" })
	poll(10)
	H.PanelClosedCampaign({ string = "short_panel" })
	poll(15)
	ck(#loglines("KEEPER stuck") == 0, "a closed panel was reported stuck")

	H.SavingGame({})
	ck(count("save_named_value(tw_brain_state)") == 1 and #loglines("SAVING named value tw_brain_state: ok=true") == 1, "named value not saved")
	ck(not string.find(NAMED.tw_brain_state, "\n", 1, true), "the named value must be one line")
	pending = {}
	H = load_script()
	H.LoadingGame({})
	H.FirstTickAfterWorldCreated({})
	ck(#loglines("NAMED value compared with game_state.txt: same") == 1, "the named value must equal the file: " .. tostring(loglines("NAMED value")[1]))
	ck(#loglines("LOADING named value tw_brain_state: ok=true") == 1, "named value not loaded")
end
done("panel buttons report")

local function phase(n, t) H.FactionBeginTurnPhaseNormal(ctx(n, false, t)) end
local function idx(prefix, from) for i = (from or 1), #calls do if string.sub(calls[i], 1, #prefix) == prefix then return i end end return nil end
local function order_line(t, f, rest, n) return "t" .. t .. " " .. f .. " " .. rest .. " #" .. oid(t, f, n or 1, string.format("%08d", t * 100 + (n or 1))) end

local function brain_turn(f, t, lines)
	if lines then orders(t, lines) end
	CUR_TURN = t
	brain(f, t)
	phase(f, t)
end
local function lastlog(pat) local l = loglines(pat); return l[#l] end

fresh(3)
do
	ARMIES.rom_macedon[2] = { cqi = 19, x = 96, y = 96, units = 6, ap = 100 }
	human(3)
	ck(#loglines("ROSTER rom_carthage turn=3 n=1 cqis=5") == 1 and #loglines("ROSTER rom_macedon turn=3 n=2 cqis=18,19") == 1 and #loglines("ROSTER rom_rome turn=3 n=1 cqis=77") == 1, "a roster line for every ruler")
	ck(string.find(readf("game_state.txt"), "roster.rom_macedon=18/100/100/15;19/96/96/6", 1, true), "the roster must be saved in game_state.txt")

	orders(4, { order_line(4, "rom_macedon", "march rom_thracia_byzantion") })
	CUR_TURN = 4
	brain("rom_macedon", 4)
	BBf().f.rom_macedon.march.cqi = 18
	table.remove(ARMIES.rom_macedon, 1)
	CUR_TURN = 5
	human(5)
	local g = lastlog("FORCE_GONE rom_macedon")
	ck(g and string.find(g, "cqi=18", 1, true) and string.find(g, "last=100,100", 1, true) and string.find(g, "why=destroyed_or_left_without_general", 1, true), "FORCE_GONE line: " .. tostring(g))
	ck(BBf().f.rom_macedon.march and BBf().f.rom_macedon.march.cqi == 19, "the order must move to the next general")
	ck(#loglines("ORDER_MOVED rom_macedon") == 1 and string.find(lastlog("ORDER_MOVED"), "from cqi=18 to cqi=19", 1, true), "ORDER_MOVED line")
	ck(string.find(lastlog("faction=rom_macedon | at_war"), "order_moved:rom_thracia_byzantion:", 1, true) and string.find(lastlog("faction=rom_macedon | at_war"), "force_gone:18:", 1, true), "the ruler is told: " .. tostring(lastlog("faction=rom_macedon | at_war")))

	table.remove(ARMIES.rom_macedon, 1)
	CUR_TURN = 6
	human(6)
	ck(BBf().f.rom_macedon.march == nil and #loglines("ORDER_CANCELLED rom_macedon") == 1 and string.find(lastlog("ORDER_CANCELLED"), "why=no_general_left", 1, true), "no general left: cancelled")

	table.remove(ARMIES.rom_rome, 1)
	CUR_TURN = 7
	human(7)
	ck(#loglines("FORCE_GONE rom_rome cqi=77") == 1, "Rome's force gone")
	ck(#loglines("handler error") == 0, "errors")
end
fresh(3)
do
	ARMIES.rom_macedon[2] = { cqi = 19, x = 101, y = 100, units = 6, ap = 100 }
	human(3)
	table.remove(ARMIES.rom_macedon, 2); ARMIES.rom_macedon[1].units = 21
	CUR_TURN = 4; human(4)
	ck(string.find(lastlog("FORCE_GONE rom_macedon"), "cqi=19", 1, true) and string.find(lastlog("FORCE_GONE rom_macedon"), "why=merged_into:18", 1, true), "merged: " .. tostring(lastlog("FORCE_GONE rom_macedon")))
	ARMIES.rom_macedon[1] = { cqi = 576, x = 100, y = 101, units = 15, ap = 100 }
	CUR_TURN = 5; human(5)
	ck(string.find(lastlog("FORCE_GONE rom_macedon"), "cqi=18", 1, true) and string.find(lastlog("FORCE_GONE rom_macedon"), "why=replaced_by:576", 1, true), "replaced: " .. tostring(lastlog("FORCE_GONE rom_macedon")))
end
fresh(3)
do
	human(3)
	pending = {}
	table.remove(ARMIES.rom_carthage, 1)
	H = load_script()
	H.FirstTickAfterWorldCreated({})
	ck(BBf().f.rom_carthage.roster and BBf().f.rom_carthage.roster[5] and BBf().f.rom_carthage.roster[5].x == 130, "roster not restored")
	CUR_TURN = 4; human(4)
	ck(#loglines("FORCE_GONE rom_carthage cqi=5") == 1, "FORCE_GONE across a reload")
end
done("ruler roster")

fresh(5)
do
	brain_turn("rom_carthage", 5, { order_line(5, "rom_carthage", "take rom_baetica_baeturia") })
	ck(count("cai_promote(rom_carthage,rom_turdetani,CAI_STRATEGIC_STANCE_BITTER_ENEMIES)") == 1, "the stance promote, once")
	ck(BBf().f.rom_carthage.march.verb == "take" and BBf().f.rom_carthage.march.promoted == 1, "order record")
	CUR_TURN = 6
	orders(6, { order_line(6, "rom_carthage", "hold -") })
	brain("rom_carthage", 6)
	ck(BBf().f.rom_carthage.march == nil and count("cai_clear(rom_carthage,rom_turdetani)") == 1, "hold: order gone, promotion cleared")
	ck(#loglines("ORDER hold rom_carthage") >= 1, "hold line")

	brain_turn("rom_carthage", 9, { order_line(9, "rom_carthage", "take rom_baetica_baeturia") })
	ck(count("cai_promote") == 2, "promote again")
	TW.BB.f.rom_carthage.march.stall = 2
	TW.order_check("rom_carthage", TW.BB.f.rom_carthage, { x = 130, y = 270, reg = true }, "elsewhere")
	ck(BBf().f.rom_carthage.march == nil and count("cai_clear") == 2, "a stalled order is cancelled and the promotion cleared")
	ck(#loglines("ORDER_CANCELLED rom_carthage") == 1 and string.find(lastlog("ORDER_CANCELLED"), "why=stalled", 1, true), "cancel line")
	CUR_TURN = 10
	human(10)
	ck(string.find(lastlog("faction=rom_carthage | at_war"), "order_cancelled:rom_baetica_baeturia:stalled", 1, true), "the ruler is told in his next STATE line")
end
done("march stance")

fresh(5, { nofirst = true })
do

	wr("regions.txt", "rom_x_foo macedonia 1 L11 10 20 5.5 6.5\nrom_y_bar baetica 0 L12 30 40 7.5 8.5\nrom_z_baz macedonia 0 - 50 60 1.0 2.0\nrom_w_none nowhere 0 - 1 1 1.0 1.0\nbad line\nPROV macedonia L11\nPROV baetica L12\nCROSS L11 L12 rom_sea_q rom_x_foo rom_y_bar 3\n")
	H.FirstTickAfterWorldCreated({})
	ck(#loglines("REGIONS regions.txt rows=4 landmasses=2 positions=4 province_fallbacks=2 crossing_candidates=1 landmass_pairs=1") == 1, "loader counts logged: " .. tostring(lastlog("REGIONS")))
	ck(TW.lm_region("rom_x_foo") == "L11" and TW.lm_region("rom_y_bar") == "L12" and BBf().region_port.rom_x_foo == true and TW.lm_region("rom_unknown_q") == nil, "loader: landmass from the component column")
	ck(TW.lm_region("rom_z_baz") == "L11", "province fallback only where the region has no component")
	ck(TW.lm_region("rom_w_none") == nil, "no component and no province landmass: unknown")
	ck(BBf().region_tab.rom_x_foo.lx == 10 and BBf().region_tab.rom_x_foo.ly == 20 and BBf().region_tab.rom_x_foo.dx == 5.5, "positions loaded from the file")
	ck(BBf().sea_routes["L11>L12"] and BBf().sea_routes["L12>L11"] and BBf().sea_routes["L11>L12"].sea == nil and BBf().sea_routes["L11>L12"].via == "rom_sea_q", "crossing candidates: both directions, no sea tile")
	local r, k = TW.reach("L11", "L12")
	ck(r == "sea" and k == "L11>L12" and TW.reach("L11", "L11") == "same" and TW.reach(nil, "L12") == "unknown" and TW.reach("sea", "L12") == "unknown", "reach table")
	ck(TW.reach("L11", "L13") == "none", "no crossing candidate: none")
end
fresh(5)
do
	ck(#loglines("REGIONS regions.txt rows=0 ") == 1 and string.find(lastlog("REGIONS"), "reach=unknown", 1, true), "missing file logged and all tables empty")
	ck(TW.lm_region("rom_baetica_baeturia") == nil, "no stub table is left in the script")
end
fresh(5, { fixture = true })
do
	CITIES.rom_baetica_turdetania = { owner = "rom_tylis", x = 140, y = 300 }
	ARMIES.rom_macedon[1].rname = "rom_macedonia_makedonia"
	human(6)
	local st = lastlog("faction=rom_macedon | at_war")
	ck(string.find(st, "rom_thracia_byzantion:rom_tylis", 1, true) and not string.find(st, "rom_baetica_turdetania", 1, true), "targets: no city with no land route: " .. st)
	ARMIES.rom_macedon[1].rname = nil
	CUR_TURN = 7; human(7)
	ck(string.find(lastlog("faction=rom_macedon | at_war"), "rom_baetica_turdetania:rom_tylis", 1, true), "an army of unknown landmass is offered every city")
end
fresh(5, { fixture = true })
do
	TW.walk_note(130, 252, "L12")
	local x, y, s = TW.snap(130, 254, "L12")
	ck(x == 130 and y == 252 and s == true, "snapped to a walked tile 2 away")
	x, y, s = TW.snap(130, 262, "L12")
	ck(x == 130 and y == 262 and s == false, "no walked tile within 6: the aim stays")
	TW.walk_note(131, 255, "africa")
	x, y, s = TW.snap(130, 255, "L12")
	ck(x == 130 and y == 252 and s == true, "a tile of another landmass is not used")

	brain_turn("rom_carthage", 5, { order_line(5, "rom_carthage", "march rom_baetica_baeturia") })
	TW.walk_note(130, 253, "L12")
	ck(readf("walk_tiles.txt") ~= nil and string.find(readf("walk_tiles.txt"), "t_130_295=", 1, true), "walk tiles saved in walk_tiles.txt")
	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	ck(BBf().walk["130,295"] ~= nil and #loglines("WALK tiles loaded: ") >= 1, "walk tiles restored over a reload")
end
done("regions loader")

fresh(5, { fixture = true })
do
	ck(H.CharacterEmbarksNavy == nil and H.CharacterDisembarksNavy == nil, "no embark/disembark listener (needs a probe)")
end
done("no embark listener")

local function rome_turn(t)
	CUR_TURN = t
	human(t)
	orders(t, {})
	poll(1)
	H.FactionTurnEnd(ctx("rom_rome", true, t))
end
fresh(2)
do
	TREAS.rom_rome = 10000
	local split = { TW.BB.rome_split(0) }
	ck(split[1] == "peace" and split[2] == "war" and split[3] == 40 and split[4] == 25, "peace uses the war split")
	split = { TW.BB.rome_split(1) }
	ck(split[1] == "tension" and split[2] == "total_war" and split[3] == 45 and split[4] == 15, "tension uses the total-war split")
	CUR_TURN = 2
	human(2); wars[key("rom_rome", "rom_etruscan")] = true
	orders(2, {}); poll(1)
	ck(string.find(lastlog("SPEND turn=2 treasury"), "treasury=10000 floor=2000 state=tension militaristic_uses=total_war army%=45 building%=15 spendable=8000", 1, true), "SPEND line: " .. tostring(lastlog("SPEND turn=2 treasury")))
	ck(count("create_force(rom_rome,unit_0,unit_1,unit_2,unit_3,rom_latium_roma,200,300,tw_rc_2,true)") == 1, "recruit 4 units by create_force at Rome's city: " .. tostring(calls[idx("create_force")]))
	ck(count("treasury_mod(rom_rome,-1600)") == 1 and BBf().rome.reinf == 4, "charged 4 x 400")
	poll(1)
	ck(count("create_force") == 1 and #loglines("SPEND turn=2 treasury") == 1, "once a turn")
	ck(string.find(readf("game_state.txt"), "rome_reinf=4", 1, true) and string.find(readf("game_state.txt"), "spend_turn=2", 1, true), "spending state saved")
	pending = {}; H = load_script(); H.FirstTickAfterWorldCreated({})
	ck(BBf().rome.reinf == 4 and BBf().spend_turn == 2, "restored over a reload")
	H.FactionTurnEnd(ctx("rom_rome", true, 2))
	rome_turn(3)
	ck(count("create_force") == 2 and count("treasury_mod(rom_rome,-1600)") == 2 and BBf().rome.reinf == 8, "turn 3: 4 more")
	rome_turn(4)
	ck(count("create_force") == 3 and count("treasury_mod(rom_rome,-800)") == 1 and BBf().rome.reinf == 10, "turn 4: 2 more")
	rome_turn(5)
	ck(count("create_force") == 3 and #loglines("SPEND main army near full: 20 of 20") == 1, "full: no recruit")
	ck(#loglines("handler error") == 0 and #loglines("POLL error") == 0, "errors")
end
fresh(2)
do
	TREAS.rom_rome = 2000
	rome_turn(2)
	ck(#loglines("SPEND floor: nothing spent") == 1 and count("create_force") == 0 and count("treasury_mod") == 0, "at the floor nothing is spent")
	TREAS.rom_rome = 1500
	rome_turn(3)
	ck(count("create_force") == 0, "below the floor nothing is spent")
	for k in pairs(wars) do wars[k] = nil end
	TREAS.rom_rome = 10000
	rome_turn(4)
	ck(string.find(lastlog("SPEND turn=4 treasury"), "state=peace militaristic_uses=war army%=40 building%=25", 1, true) and count("create_force(rom_rome,unit_0,unit_1,unit_2,unit_3") == 1, "peace: the war split: " .. tostring(lastlog("SPEND turn=4 treasury")))
	TREAS.rom_rome = 2500
	BBf().rome.reinf = 0
	rome_turn(5)
	ck(#loglines("SPEND army budget 200 buys no unit at 400") == 1 and count("create_force") == 1, "a small budget buys nothing")
	TREAS.rom_rome = nil
	rome_turn(6)
	ck(#loglines("SPEND turn=6 skipped: the treasury is not readable") == 1, "unreadable treasury")
end
fresh(2)
do
	ARMIES.rom_rome[1].units = 5
	TREAS.rom_rome = 10000
	BBf().rome.spend = false
	rome_turn(2)
	ck(count("create_force") == 0 and #loglines("SPEND turn=2") == 0, "BB.rome.spend = false: nothing")
end
done("Rome spending")

fresh(5)
do
	local seen = {}
	function gi:force_diplomacy(a, b, k, c, d) seen[a .. "|" .. b .. "|" .. k .. "|" .. tostring(c) .. "|" .. tostring(d)] = (seen[a .. "|" .. b .. "|" .. k .. "|" .. tostring(c) .. "|" .. tostring(d)] or 0) + 1 end
	human(5)
	ck(seen["rom_carthage|rom_athens|join war|false|false"] == 1 and seen["rom_athens|rom_carthage|join war|false|false"] == 1, "join war off, both ways, for Carthage")
	ck(seen["rom_macedon|rom_sparta|join war|false|false"] == 1 and seen["rom_sparta|rom_macedon|join war|false|false"] == 1, "join war off, both ways, for Macedon")
	ck(seen["rom_carthage|rom_athens|war|false|false"] == 1 and seen["rom_carthage|rom_athens|peace|false|false"] == 1, "war and peace are still switched off")
	local f = loglines("FREEZE war and peace off for")[1]
	ck(f and string.find(f, "calls=96", 1, true), "96 calls: " .. tostring(f))
	function gi:force_diplomacy() end
end
done("join war off")

fresh(5)
do
	ck(TW.lookup("rom_carthage", { fn = "names_name_2147341182", sn = nil, x = 10, y = 20, cqi = 5 }) == "faction:rom_carthage,forename:2147341182", "bare numbers when the name is known")
	ck(TW.lookup("rom_carthage", { x = 214, y = 202, dx = 142.9, dy = 156, cqi = 5 }) == "faction:rom_carthage,x:142.9,y:156,r:2", "no name: the position form takes DISPLAY coordinates")
	ck(TW.lookup("rom_carthage", { x = 214, y = 202, cqi = 5 }) == "character_cqi:5", "no name and no display position: the cqi form, never tiles")
	local text = io.open(script_file):read("*a")
	local code = {}
	for l in string.gmatch(text, "[^\n]+") do code[#code + 1] = (string.gsub(l, "%-%-.*$", "")) end
	code = table.concat(code, "\n")
	ck(string.find(code, "scripting.game_interface:force_change_cai_faction_personality(", 1, true), "personality command is a game interface method")
	ck(not string.find(code, "pcall(force_change_cai_faction_personality", 1, true) and not string.find(code, " force_change_cai_faction_personality(", 1, true), "no bare call of the personality command")
	ck(string.find(code, "clear_all_promotions", 1, true), "the stance clear command is in the code")
	for _, bad in ipairs({ "grant_unit", ":attack(", "is_carrying_troops", "seek_exchange", "kill_character", "hide_character", "leave_garrison", "join_garrison", "teleport", "adjust_treasury" }) do
		ck(not string.find(code, bad, 1, true), "the code must not use " .. bad)
	end
	ck(string.find(code, "create_force", 1, true) and string.find(code, "treasury_mod", 1, true), "create_force and treasury_mod are the game-used ones")
end
done("army reference forms")

fresh(5, { real = true })
do
	local want = 'REGIONS regions.txt rows=173 landmasses=10 positions=173 province_fallbacks='
	ck(string.find(lastlog("REGIONS"), want, 1, true) and string.find(lastlog("REGIONS"), "crossing_candidates=16 landmass_pairs=13", 1, true), "real file loads (173 regions, 10 landmasses): " .. tostring(lastlog("REGIONS")))
	local lm = TW.lm_region
	ck(lm("rom_italia_latium") == lm("rom_italia_etruria") and lm("rom_italia_latium") == "L1", "Latium and Etruria: the same landmass (L1)")
	ck(lm("rom_magna_graecia_sirako") == "L3" and lm("rom_magna_graecia_lilybaion") == "L3" and lm("rom_italia_latium") ~= lm("rom_magna_graecia_sirako"), "Latium and Sicily (Sirako): different landmasses")
	ck(lm("rom_italia_latium") == lm("rom_africa_zeugitana"), "Latium and Zeugitana share a landmass")
	ck(lm("rom_thracia_byzantion") == "L1" and lm("rom_asia_phrygia") == "L1", "Thrace and Anatolia are on the mainland too")
	ck(TW.reach("L1", "L1") == "same" and TW.reach(lm("rom_italia_latium"), lm("rom_magna_graecia_sirako")) == "sea", "L1 land route, Italy-Sicily crossing candidate")
	ck(BBf().sea_routes["L1>L3"] and BBf().sea_routes["L3>L1"] and BBf().sea_routes["L1>L3"].sea == nil, "Italy-Sicily candidate both ways, no sea tile")
	local f = io.open(REAL_REGIONS):read("*a")
	ck(string.find(f, "CROSS L1 L3 rom_sea_mare_ionium rom_magna_graecia_bruttium rom_magna_graecia_sirako", 1, true) ~= nil, "Bruttium-Sirako triple through the Ionian sea")
	local n = 0
	for _ in pairs(BBf().sea_routes) do n = n + 1 end
	ck(n == 26, "13 landmass pairs, both directions: " .. n)

	ck(lm("rom_corsica_et_sardinia_corsica") == "L8" and lm("rom_corsica_et_sardinia_sardinia") == "L9", "island provinces are separate landmasses")
end
fresh(5, { real = true })
do
	local lx, ly = 313, 379
	local t = BBf().region_tab.rom_italia_latium
	ck(t and t.lx == lx and t.ly == ly and math.abs(t.dx - 209.232) < 0.001, "Latium tile and display position from the file")
	local p = TW.region_pos(TW.world(), "rom_italia_latium")
	ck(p and p.x == lx and p.y == ly and p.from_file == true and p.owner == "?", "failed runtime read uses the file's tile")
	CITIES.rom_italia_latium = { owner = "rom_rome", x = lx, y = ly }
	p = TW.region_pos(TW.world(), "rom_italia_latium")
	ck(p.x == lx and p.owner == "rom_rome" and not p.from_file and #loglines("POSDIFF") == 0, "same tile: runtime read, nothing logged")
	CITIES.rom_italia_latium = { owner = "rom_rome", x = 330, y = 379 }
	p = TW.region_pos(TW.world(), "rom_italia_latium")
	ck(p.x == 330 and not p.from_file, "different tile: the runtime read wins")
	ck(#loglines("POSDIFF rom_italia_latium runtime=330,379 map_file=313,379") == 1, "both positions logged when they differ: " .. tostring(lastlog("POSDIFF")))
	TW.region_pos(TW.world(), "rom_italia_latium")
	ck(#loglines("POSDIFF rom_italia_latium") == 1, "logged once per region")
end
do
	local gen = HERE .. "/../make_regions.py"
	local ok1 = os.execute("PYTHONHASHSEED=11 python3 " .. q(gen) .. " " .. q(dir .. "gen1.txt") .. " > /dev/null")
	local ok2 = os.execute("PYTHONHASHSEED=99 python3 " .. q(gen) .. " " .. q(dir .. "gen2.txt") .. " > /dev/null")
	ck(ok1 == 0 and ok2 == 0, "generator runs")
	ck(readf("gen1.txt") == readf("gen2.txt") and readf("gen1.txt") == io.open(REAL_REGIONS):read("*a"), "the generator is deterministic and regions.txt is its output")
end
done("real regions file")

fresh(2)
do
	human(2)
	H.FactionTurnEnd(ctx("rom_rome", true, 2))
	brain("rom_carthage", 2)
	local function pbk(att_s, def_s, retreat_state)
		UI = {}
		local atk, ret, ar = mkui("button_attack"), mkui("button_retreat", retreat_state ~= nil, retreat_state), mkui("button_autoresolve")
		PB = mkpb("rom_carthage", att_s, "rom_rome", def_s)
		BBf().panel_acted = {}; BBf().keeper_clicks = 0
		H.PanelOpenedCampaign({ string = "popup_pre_battle" })
		ck(atk.clicks + ret.clicks + ar.clicks == 0, "pre-battle clicked inside the panel event")
		poll(1)
		local res = atk.clicks .. "/" .. ret.clicks .. "/" .. ar.clicks
		H.PanelClosedCampaign({ string = "popup_pre_battle" })
		return res
	end
	ck(pbk(20, 12, "active") == "0/1/0", "weaker, retreat enabled: retreat")
	ck(pbk(10, 12) == "0/0/1", "stronger: autoresolve, not attack")
	ck(#loglines("handler error") == 0, "errors")
end
done("pre-battle rule")

local PF = "rom_carthage=key_c\nrom_macedon = key_m\n"

fresh(2)
do
	ck(force_change_cai_faction_personality == nil, "no global force_change_cai_faction_personality")
	ck(count("force_change_cai_faction_personality") == 0, "file absent: no personality calls, got " .. count("force_change_cai_faction_personality"))
	ck(#loglines("| PERSONALITY off source=default (no personality_on.txt)") == 1, "one off line")
	ck(#loglines("PERSONALITY") == 1, "no other PERSONALITY line when off")
	ck(#loglines("tw_brain") == 0 and #loglines("playable_") == 0, "no built-in key anywhere in the log")
	ck(#loglines("RELOAD load=1") == 1 and #loglines("handler error") == 0, "FirstTick ran normally")
end
done("personality off by default")

fresh(2, { pers = PF })
do
	ck(count("force_change_cai_faction_personality") == 2, "two calls, got " .. count("force_change_cai_faction_personality"))
	local i1, i2 = idx("force_change_cai_faction_personality(rom_carthage,key_c)"), idx("force_change_cai_faction_personality(rom_macedon,key_m)")
	ck(i1 and i2 and i1 < i2, "the file's keys, in file order")
	ck(#loglines("| PERSONALITY on source=file keys=2") == 1 and #loglines("PERSONALITY off") == 0, "on line")
	ck(#loglines("| PERSONALITY rom_carthage key_c ok=true") == 1 and #loglines("| PERSONALITY rom_macedon key_m ok=true") == 1, "one result line per faction")
	for _, l in ipairs(loglines("PERSONALITY")) do ck(string.match(l, "^%d%d:%d%d:%d%d | PERSONALITY ") ~= nil, "a PERSONALITY line must start with PERSONALITY: " .. l) end
	ck(#loglines("tw_brain") == 0 and #loglines("playable_") == 0 and #loglines("PERSONALITY fallback") == 0, "no built-in key, no fallback")
	for _, c in ipairs(calls) do
		local f, k = string.match(c, "^force_change_cai_faction_personality%(([^,]+),([^)]+)%)$")
		if f then ck(k == "key_c" or k == "key_m", "only file keys sent, got " .. k) end
	end
	local f = io.open(dir .. "from_game.log"):read("*a")
	local ri, pi = string.find(f, "RELOAD load=1", 1, true), string.find(f, "PERSONALITY rom_carthage", 1, true)
	ck(ri and pi and ri < pi, "personalities after the RELOAD line")
end

fresh(2, { pers = "rom_carthage=only_one\n# comment\nrom macedon=bad key\n\n" })
do
	ck(count("force_change_cai_faction_personality") == 1 and idx("force_change_cai_faction_personality(rom_carthage,only_one)"), "only the valid line is used")
end
fresh(2, { pers = "" })
do
	ck(count("force_change_cai_faction_personality") == 0 and #loglines("| PERSONALITY on source=file keys=0") == 1, "empty file: on, zero keys, zero calls")
end
done("personality on with the file's keys only")

for _, mode in ipairs({ "reject_all", "missing" }) do
	fresh(2, { nofirst = true, pers = PF })
	local saved = gi.force_change_cai_faction_personality
	if mode == "missing" then gi.force_change_cai_faction_personality = nil else PERS_MODE = mode end
	H.FirstTickAfterWorldCreated({})
	gi.force_change_cai_faction_personality = saved
	local okf = 0
	for _, l in ipairs(loglines("| PERSONALITY rom_")) do if string.find(l, "ok=false", 1, true) then okf = okf + 1 end end
	ck(okf == 2 and #loglines("handler error") == 0 and #loglines("RELOAD load=1") == 1, mode .. ": two ok=false lines, no crash")
	if mode == "reject_all" then ck(count("force_change_cai_faction_personality") == 2, "no second try with another key") end
	ck(readf("game_status.txt") ~= nil and readf("game_state.txt") ~= nil and npend("tw_brain_poll") == 1, mode .. ": FirstTick completed")
	human(2)
	ck(#loglines("| STATE turn=2") == 3, mode .. ": the game goes on")
end
done("personality rejected, no crash")

fresh(2, { pers = PF })
do
	ck(count("force_change_cai_faction_personality") == 2, "first FirstTick: 2 calls")
	H.FirstTickAfterWorldCreated({})
	ck(count("force_change_cai_faction_personality") == 2 and #loglines("| PERSONALITY rom_carthage") == 1, "a second FirstTick in the same load: no second call")
	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	ck(count("force_change_cai_faction_personality") == 4 and #loglines("| PERSONALITY rom_carthage") == 2, "a new load: once more")
	rmf("personality_on.txt")
	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	ck(count("force_change_cai_faction_personality") == 4 and #loglines("PERSONALITY off source=default") == 1, "file removed, new load: off again, no call")
end
done("personality once per load")

fresh(2, { nofirst = true, pers = PF })
do
	BBf().fail_next_personality = true
	H.FirstTickAfterWorldCreated({})
	ck(#loglines("PERSONALITY error: ") == 1 and string.find(lastlog("PERSONALITY error: "), "injected personality error", 1, true), "the error is logged on a PERSONALITY line")
	ck(#loglines("handler error") == 0, "no FirstTick handler error")
	ck(readf("game_status.txt") ~= nil and readf("game_state.txt") ~= nil and npend("tw_brain_poll") == 1, "the rest of FirstTick ran (status, state, poll)")
	ck(count("force_change_cai_faction_personality") == 0, "no personality call was made in the failed run")
end
done("personality pcall")

fresh(2)
do
	human(2)
	local c = loglines("faction=rom_carthage | at_war")[1]
	ck(string.find(c, "| load=1 | seq=1 | leader=names_name_100", 1, true) and string.sub(c, -#"| leader=names_name_100") == "| leader=names_name_100", "leader= is the last field of Carthage's STATE line: " .. tostring(c))
	ck(string.sub(loglines("faction=rom_macedon | at_war")[1], -#"| leader=names_name_200") == "| leader=names_name_200" and string.sub(loglines("faction=rom_rome | at_war")[1], -#"| leader=names_name_300") == "| leader=names_name_300", "Macedon's and Rome's lines end with their leaders")
	ck(#loglines("LEADER_CHANGED") == 0, "the first sight of a leader is not a change")
	ck(string.find(readf("game_state.txt"), "leader.rom_carthage=names_name_100", 1, true), "the last leader seen is kept in game_state.txt")
	H.FactionTurnEnd(ctx("rom_rome", true, 2))
	CUR_TURN = 3; human(3)
	ck(#loglines("LEADER_CHANGED") == 0, "same leader: nothing")
	LEADERS.rom_carthage = "names_name_101"
	H.FactionTurnEnd(ctx("rom_rome", true, 3))
	CUR_TURN = 4; human(4)
	ck(#loglines("LEADER_CHANGED faction=rom_carthage old=names_name_100 new=names_name_101 turn=4") == 1 and #loglines("LEADER_CHANGED") == 1, "LEADER_CHANGED once, with the exact shape: " .. tostring(lastlog("LEADER_CHANGED")))
	ck(string.find(lastlog("LEADER_CHANGED"), "^%d%d:%d%d:%d%d | LEADER_CHANGED faction=") ~= nil, "the line starts with LEADER_CHANGED after the time")
	for _, f in ipairs({ "rom_carthage", "rom_macedon", "rom_rome" }) do
		local l = lastlog("faction=" .. f .. " | at_war")
		ck(string.find(l, "leader_changed:rom_carthage:names_name_101", 1, true), f .. "'s STATE news holds leader_changed: " .. l)
	end
	H.FactionTurnEnd(ctx("rom_rome", true, 4))
	CUR_TURN = 5; human(5)
	ck(#loglines("LEADER_CHANGED") == 1 and not string.find(lastlog("faction=rom_macedon | at_war"), "leader_changed", 1, true), "once only: not fired again and the news is not repeated")

	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	ck(BBf().f.rom_carthage.leader == "names_name_101", "the last leader is restored from game_state.txt")
	H.FactionTurnEnd(ctx("rom_rome", true, 5))
	CUR_TURN = 6; human(6)
	ck(#loglines("LEADER_CHANGED") == 1, "a reload does not fire the change again")

	LEADERS.rom_macedon = "names_name_201"
	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	H.FactionTurnEnd(ctx("rom_rome", true, 6))
	CUR_TURN = 7; human(7)
	ck(#loglines("LEADER_CHANGED faction=rom_macedon old=names_name_200 new=names_name_201 turn=7") == 1, "a change across a reload fires once")
end
done("leader changed")

fresh(2)
do
	LEADERS.rom_macedon = "error"
	human(2)
	ck(string.sub(loglines("faction=rom_macedon | at_war")[1], -#"| leader=?") == "| leader=?", "a failed read gives leader=?")
	LEADERS.rom_carthage = nil
	H.FactionTurnEnd(ctx("rom_rome", true, 2)); CUR_TURN = 3; human(3)
	ck(string.sub(lastlog("faction=rom_carthage | at_war"), -#"| leader=?") == "| leader=?" and #loglines("LEADER_CHANGED") == 0 and #loglines("handler error") == 0, "no leader object: leader=?, no change, no error")
	ck(BBf().f.rom_carthage.leader == "names_name_100" or BBf().f.rom_carthage.leader == nil, "no invented leader")
	LEADERS.rom_carthage = "names_name_100"; LEADERS.rom_macedon = "names_name_200"
	H.FactionTurnEnd(ctx("rom_rome", true, 3)); CUR_TURN = 4; human(4)
	ck(#loglines("LEADER_CHANGED") == 0, "back to the same leader after a failed read: no change")
	LEADERS.rom_rome = "names_name_300 x"
	H.FactionTurnEnd(ctx("rom_rome", true, 4)); CUR_TURN = 5; human(5)
	ck(string.sub(lastlog("faction=rom_rome | at_war"), -#"| leader=names_name_300_x") == "| leader=names_name_300_x", "a forename with a space is joined with _")
end
done("leader read gives a question mark")

fresh(2)
do
	ARMIES.rom_carthage = {}
	human(2)
	ck(#loglines("RULER_FELL faction=rom_carthage turn=2") == 1 and #loglines("RULER_FELL") == 1, "RULER_FELL once, exact shape: " .. tostring(lastlog("RULER_FELL")))
	ck(string.find(lastlog("RULER_FELL"), "^%d%d:%d%d:%d%d | RULER_FELL faction=") ~= nil, "starts with RULER_FELL after the time")
	ck(string.find(lastlog("faction=rom_carthage | at_war"), "check=gone", 1, true), "Carthage's own line says check=gone")
	ck(not string.find(lastlog("faction=rom_carthage | at_war"), "ruler_fell", 1, true), "the fallen ruler is not told his own fall")
	ck(string.find(lastlog("faction=rom_macedon | at_war"), "ruler_fell:rom_carthage:", 1, true) and string.find(lastlog("faction=rom_rome | at_war"), "ruler_fell:rom_carthage:", 1, true), "other rulers hear ruler_fell:<faction> in STATE")
	H.FactionTurnEnd(ctx("rom_rome", true, 2))
	CUR_TURN = 3; human(3)
	ck(#loglines("RULER_FELL") == 1 and not string.find(lastlog("faction=rom_macedon | at_war"), "ruler_fell", 1, true), "still once at turn 3, and the news is not repeated")
	H.FactionTurnEnd(ctx("rom_rome", true, 3))
	CUR_TURN = 4; human(4)
	ck(#loglines("RULER_FELL") == 1 and not string.find(lastlog("faction=rom_macedon | at_war"), "ruler_fell", 1, true), "once only: no repeat and the news is not repeated")
	pending = {}
	H = load_script(); H.FirstTickAfterWorldCreated({})
	ck(BBf().f.rom_carthage.fell == true and string.find(readf("game_state.txt"), "fell.rom_carthage=1", 1, true), "the fall is kept over a reload")
	H.FactionTurnEnd(ctx("rom_rome", true, 4))
	CUR_TURN = 5; human(5)
	ck(#loglines("RULER_FELL") == 1, "a reload does not fire RULER_FELL again")
end
done("ruler fell")

fresh(2)
do
	human(2)
	local acc = mkui("button_accept")
	acc.SimulateClick = function(self) self.clicks = self.clicks + 1; H.PanelClosedCampaign({ string = "events" }); return true end
	H.PanelOpenedCampaign({ string = "events" })
	ck(acc.clicks == 0, "clicked inside PanelOpenedCampaign")
	ck(#loglines("KEEPER panel=events action=logged turn=2") == 1, "events panel not logged")

	assert(take("tw_brain_poll")); fire(H, "tw_brain_poll")
	ck(acc.clicks == 0, "clicked in the same second as the panel opening")

	CLOCK = CLOCK + 1
	assert(take("tw_brain_poll")); fire(H, "tw_brain_poll")
	ck(acc.clicks == 0, "clicked 1 s after the panel opening")
	CLOCK = CLOCK + 1
	assert(take("tw_brain_poll")); fire(H, "tw_brain_poll")
	ck(acc.clicks == 1 and #loglines("KEEPER panel=events action=click button_accept turn=2") == 1, "no click 2 s after the opening, clicks " .. acc.clicks)
	ck(#loglines("KEEPER panel=events action=closed turn=2") == 1, "a close fired during the click is not logged")
	ck(BBf().panel_open["events"] == nil and BBf().kept["events"] == nil, "panel state not cleared by the close")

	local dil = mkui("dilemma_button")
	H.PanelOpenedCampaign({ string = "events" })
	assert(take("tw_brain_poll")); fire(H, "tw_brain_poll")
	ck(dil.clicks == 0, "dilemma clicked in the second of its opening")
	poll(1)
	ck(dil.clicks == 1, "dilemma not clicked at the next poll")

	H.FactionTurnEnd(ctx("rom_rome", true, 2))
	brain("rom_carthage", 2)
	UI = {}
	local ar = mkui("button_autoresolve")
	PB = mkpb("rom_carthage", 10, "rom_rome", 12)
	BBf().panel_acted = {}; BBf().keeper_clicks = 0
	H.PanelOpenedCampaign({ string = "popup_pre_battle" })
	ck(ar.clicks == 0, "pre-battle acted inside the panel event")
	assert(take("tw_brain_poll")); fire(H, "tw_brain_poll")
	ck(ar.clicks == 0, "pre-battle acted in the second of its opening")
	poll(1)
	ck(ar.clicks == 1, "pre-battle not acted at the poll")
	ck(#loglines("handler error") == 0, "errors")
end
done("pop-up clicks only from the poll")

fresh(1)
do
	human(1)
	local R = oid(1, "rom_rome", 1, "dddddddd")
	orders(1, { "t1 rom_rome declare_war rom_tylis #" .. R })
	H.TimeTrigger({ string = "rom_intro_mission_rome" })
	poll(2)
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 1, "order not applied")
	poll(2)
	ck(count("click(button_end_turn)") == 0, "ended before 3 calm polls")

	local acc = mkui("button_accept")
	H.PanelOpenedCampaign({ string = "events" })

	poll(1)
	ck(acc.clicks == 1, "pop-up clicker did not click at the poll")
	ck(count("click(button_end_turn)") == 0, "turn ended in the poll of a click")
	ck(#loglines("AUTOPLAY turn end waits one poll: the keeper clicked in this poll") == 1, "wait not logged")
	acc.vis = false
	poll(1)
	ck(count("click(button_end_turn)") == 1, "turn not ended at the poll after the click")

	H.FactionTurnEnd(ctx("rom_rome", true, 1))
	CUR_TURN = 2; human(2)
	local R2 = oid(2, "rom_rome", 1, "eeeeeeee")
	orders(2, { "t2 rom_rome declare_war rom_athens #" .. R2 })
	poll(3)
	ck(count("click(button_end_turn)") == 1, "turn 2 ended too early")
	H.PanelOpenedCampaign({ string = "quiet_panel" })
	assert(take("tw_brain_poll")); fire(H, "tw_brain_poll")
	ck(count("click(button_end_turn)") == 1, "turn ended in the second a panel opened")
	ck(#loglines("a panel opened under 2 s ago") == 1, "the panel wait is not logged")
	poll(1)
	ck(count("click(button_end_turn)") == 2, "turn 2 not ended 3 s after the panel opened")
	ck(#loglines("handler error") == 0, "errors")
end
done("no turn end in the poll of a click")

fresh(1)
do
	human(1)
	local R = oid(1, "rom_rome", 1, "f1f1f1f1")
	orders(1, { "t1 rom_rome declare_war rom_tylis #" .. R })
	H.TimeTrigger({ string = "rom_intro_mission_rome" })
	poll(2)
	poll(3)
	ck(ENDBTN.clicks == 1 and count("end_turn(") == 0, "one click, no end_turn(): clicks " .. ENDBTN.clicks .. " end_turn " .. count("end_turn("))
	ck(#loglines("AUTOPLAY ending turn 1 (orders applied, 3 calm polls") == 1, "the old ending line is kept for the bridge and the facts")
	ck(#loglines("AUTOPLAY end turn button click ok=true res=true try=1 (first)") == 1, "the click line")
	ck(string.find(SEEN.end_status, "phase=ending", 1, true), "phase ending before the click")

	poll(1)
	ck(ENDBTN.clicks == 1, "clicked again after one poll")
	poll(1)
	ck(ENDBTN.clicks == 2 and #loglines("try=2 (retry)") == 1, "no retry after two polls")

	H.FactionTurnEnd(ctx("rom_rome", true, 1))
	ck(#loglines("AUTOPLAY turn 1 ended after 2 End Turn button tries") == 1 and BBf().end_wait == nil, "turn end not noted")
	poll(4)
	ck(ENDBTN.clicks == 2, "clicked after the turn ended")

	ck(count("end_turn(") == 0, "end_turn() called in the human's turn")

	CUR_TURN = 2; human(2)
	ck(BBf().end_wait == nil, "a stale wait at the new turn")
	orders(2, { "t2 rom_rome declare_war rom_athens #" .. oid(2, "rom_rome", 1, "f2f2f2f2") })
	ENDBTN.state = "inactive"
	poll(4)
	ck(ENDBTN.clicks == 2 and #loglines("AUTOPLAY end turn button not ready: visible=true state=inactive (first)") == 1, "an inactive button was clicked")
	ENDBTN.state = "active"; ENDBTN.vis = false
	poll(2)
	ck(ENDBTN.clicks == 2 and #loglines("AUTOPLAY end turn button not ready: visible=false") == 1, "a hidden button was clicked")
	UI["button_end_turn"] = nil
	local n = 0
	while #loglines("STOP end turn button failed") == 0 and n < 40 do poll(1); n = n + 1 end
	ck(#loglines("AUTOPLAY end turn button not found (retry)") >= 1, "a missing button not logged")
	ck(#loglines("AUTOPLAY end turn button did not end turn 2 after 10 tries") == 1, "the 10-try stop line")
	ck(#loglines("STOP end turn button failed") == 1 and readf("stop.txt") ~= nil and count("InterfaceFunction(QuitForScript)") == 1, "the run did not stop after 10 tries")
	ck(count("end_turn(") == 0, "end_turn() used as a fallback")
	poll(1)
	ck(npend("tw_brain_poll") == 0, "the poll went on after the stop")
	ck(#loglines("handler error") == 0 and #loglines("POLL error") == 0, "errors")
end
done("human turn ends by the End Turn button")

fresh(1)
do
	human(1)
	orders(1, { "t1 rom_rome declare_war rom_tylis #" .. oid(1, "rom_rome", 1, "a1a1a1a1") })
	H.TimeTrigger({ string = "rom_intro_mission_rome" })
	poll(2)
	poll(3)
	ck(ENDBTN.clicks == 1, "first click")
	poll(1)
	local acc = mkui("button_accept")
	H.PanelOpenedCampaign({ string = "events" })
	poll(1)
	ck(acc.clicks == 1, "pop-up clicker did not click")
	ck(ENDBTN.clicks == 1, "End Turn retried after a pop-up click")
	acc.vis = false
	poll(1)
	ck(ENDBTN.clicks == 2, "no retry after the pop-up click")
	ck(count("end_turn(") == 0, "end_turn() used")
end
done("no End Turn retry after a pop-up click")

fresh(2)
do
	human(2)
	H.FactionTurnEnd(ctx("rom_rome", true, 2))
	brain("rom_carthage", 2)
	UI = {}
	local finds = 0
	local function mkset(id, vis)
		local set = { id = id, vis = vis, kids = {} }
		function set:Visible() return self.vis end
		function set:Find(cid) return self.kids[cid] end
		UI[id] = set
		return set
	end
	local function kid(set, cid)
		local o = { id = cid, vis = true, clicks = 0, state = "active" }
		function o:Visible() return self.vis end
		function o:SimulateClick() self.clicks = self.clicks + 1; return true end
		function o:CurrentState() return self.state end
		set.kids[cid] = o
		return o
	end
	local siege, attack = mkset("button_set_siege", false), mkset("button_set_attack", true)
	local s_ar, a_ar = kid(siege, "button_autoresolve"), kid(attack, "button_autoresolve")
	UI["button_autoresolve"] = s_ar
	local real_find = scripting.m_root.Find
	scripting.m_root.Find = function(r, id) finds = finds + 1; return real_find(r, id) end
	PB = mkpb("rom_etruscan", 3, "rom_rome", 10)
	BBf().panel_acted = {}; BBf().keeper_clicks = 0
	H.PanelOpenedCampaign({ string = "popup_pre_battle" })
	ck(finds == 0, "UI Find called inside the panel event: " .. finds)
	poll(1)
	ck(a_ar.clicks == 1 and s_ar.clicks == 0, "clicked the wrong set's button: attack set " .. a_ar.clicks .. ", siege set " .. s_ar.clicks)
	ck(#loglines("-> button_autoresolve in button_set_attack") == 1, "the set is not logged")
	ck(#loglines("KEEPER panel=popup_pre_battle sets button_set_attack=true button_set_siege=false") == 1, "the sets report")

	poll(3)
	ck(a_ar.clicks == 1, "clicked again before 10 s")
	poll(1)
	ck(a_ar.clicks == 2 and #loglines("(again: the panel is still open") == 1, "no second click after 10 s")
	poll(4)
	ck(a_ar.clicks == 3, "no third click")
	poll(8)
	ck(a_ar.clicks == 3, "more than 3 clicks in one opening")
	H.PanelClosedCampaign({ string = "popup_pre_battle" })

	attack.vis = false
	H.PanelOpenedCampaign({ string = "popup_pre_battle" })
	poll(3)
	ck(a_ar.clicks == 3 and s_ar.clicks == 0, "clicked with no visible set")
	ck(#loglines("not found in a visible set (button_set_attack,button_set_siege)") == 1, "missing set not logged once")

	siege.vis = true
	poll(1)
	ck(s_ar.clicks == 1, "the siege set's button was not clicked")
	scripting.m_root.Find = real_find
	ck(#loglines("handler error") == 0 and #loglines("POLL error") == 0, "errors")
end
done("pre-battle button in the visible set")

do
	local oldALL = ALL
	ALL = { "rom_etruscan", "rom_rome", "rom_carthage", "rom_epirus", "rom_athens", "rom_turdetani", "rom_macedon", "rom_sparta", "rom_tylis", "rom_parthia" }
	fresh(1, { seat = "rom_parthia\n" })
	wars[key("rom_parthia", "rom_sparta")] = true
	local B = BBf()
	ck(B.human_key == "rom_parthia" and B.is_brain.rom_rome == true and B.rome.spend == false and B.seat_moved == true, "seat: keys not set")
	ck(table.concat(B.brains, ",") == "rom_carthage,rom_macedon,rom_rome" and table.concat(B.rulers, ",") == "rom_carthage,rom_macedon,rom_rome", "brains or rulers wrong")
	ck(#loglines("SEAT the player's seat is rom_parthia; it sits out; brains rom_carthage,rom_macedon,rom_rome") == 1, "SEAT line")
	H.FactionTurnStart(ctx("rom_parthia", true, 1))
	ck(#loglines("SEAT mismatch") == 0 and not readf("stop.txt"), "the right player was called a mismatch")
	ck(#loglines("AUTOPLAY the player's wars at the start: rom_sparta") == 1 and count("force_make_peace(rom_parthia,rom_sparta)") == 1, "the player's own war not ended")
	ck(count("force_make_peace(rom_rome,rom_etruscan)") == 0, "Rome's start war ended as if Rome were the player")
	ck(count("force_make_peace(rom_parthia,") == 1, "the player made peace with a faction it was not at war with")
	local n = (#ALL - 1) * #B.diplo_types * 2
	ck(#loglines("AUTOPLAY bystander: every diplomacy type off between rom_parthia and every other faction: calls=" .. n .. " failed=0") == 1, "bystander line for the player")
	ck(#loglines("FREEZE war and peace off for rom_carthage,rom_macedon,rom_rome with every other faction") == 1, "Rome not frozen like the brains")
	ck(#loglines("| STATE turn=1") == 3 and #loglines("faction=rom_rome | at_war=rom_etruscan") == 1 and #loglines("faction=rom_parthia |") == 0, "STATE lines: the 3 rulers only")
	local R, R2 = oid(1, "rom_rome", 1, "e1e1e1e1"), oid(1, "rom_rome", 2, "e2e2e2e2")
	orders(1, { "t1 rom_rome declare_war rom_tylis #" .. R, "t1 rom_rome march rom_macedonia_makedonia #" .. R2 })
	H.TimeTrigger({ string = "rom_intro_mission_parthia" })
	ck(#loglines("INTRO marker rom_intro_mission_parthia") == 1, "another faction's intro marker not noted")
	poll(2)
	ck(#loglines("INTRO over: intro marker rom_intro_mission_parthia seen, 2 polls later") == 1 and #loglines("ORDERS loaded t1 n=2") == 1, "intro over and file loaded after 2 polls")
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 0, "Rome's war order applied in the player's turn")
	ck(#loglines("ORDER queued rom_rome verb=march region=rom_macedonia_makedonia") == 1 and count("move_to(faction:rom_rome") == 0, "Rome's march must be queued like a brain's")
	poll(3)
	ck(count("click(button_end_turn)") == 1, "turn ended by the button after 3 calm polls")
	ck(#loglines("SPEND") == 0 and count("create_force") == 0, "SPEND ran with Rome as a computer faction")
	H.FactionTurnEnd(ctx("rom_parthia", true, 1))
	brain("rom_rome", 1)
	ck(count("force_declare_war(rom_rome,rom_tylis)") == 1 and string.find(SEEN["force_declare_war(rom_rome,rom_tylis)"], R, 1, true), "Rome's order not applied at Rome's own turn start")
	ck(#loglines("handler error") == 0 and #loglines("POLL error") == 0, "errors logged")

	CUR_TURN = 2
	H.FactionTurnStart(ctx("rom_parthia", true, 2))
	ck(#loglines("AUTOPLAY bystander:") == 1 and count("force_make_peace(rom_parthia,rom_sparta)") == 1, "the bystander step ran twice")

	fresh(1, { seat = "rom_parthia\n" })
	H.FactionTurnStart(ctx("rom_rome", true, 1))
	ck(#loglines("SEAT mismatch: the player is rom_rome, expected rom_parthia") == 1 and readf("stop.txt") ~= nil, "mismatch not caught")
	ck(#loglines("STOP stop.txt at the turn start") == 1 and BBf().phase == "done" and count("InterfaceFunction(QuitForScript)") == 1, "the mismatch did not stop the run")

	fresh(1)
	ck(BBf().human_key == "rom_rome" and not BBf().is_brain.rom_rome and BBf().rome.spend == true and not BBf().seat_moved, "no seat.txt: Rome stays the player's seat")
	ck(#loglines("SEAT the player's seat is rom_rome") == 1, "SEAT line (no seat.txt)")
	H.FactionTurnStart(ctx("rom_parthia", true, 1))
	ck(#loglines("SEAT mismatch: the player is rom_parthia, expected rom_rome") == 1 and BBf().phase == "done", "no file: another player not stopped")

	fresh(1, { seat = "rom_rome\n" })
	ck(BBf().human_key == "rom_rome" and not BBf().seat_moved, "seat.txt rom_rome must keep Rome as the seat")
	fresh(1, { seat = "rom parthia; x\n" })
	ck(BBf().human_key == "rom_rome" and not BBf().seat_moved and BBf().seat_expected == "rom_rome", "a bad seat line must be ignored")
	ALL = oldALL
end
done("seat moved")

do
	local real_random = math.random
	local DRAW = 500
	math.random = function(a, b) if a == 1 and b == 1000 then return DRAW end return real_random(a, b) end
	local function pb(att, att_s, def, def_s, stronger)
		local p = mkpb(att, att_s, def, def_s)
		p.battle_type = function() return "land_normal" end
		if stronger == "error" then p.attacker_is_stronger = function() error("no read") end
		else p.attacker_is_stronger = function() return stronger end end
		return p
	end
	local function mods() local t = {} for _, c in ipairs(calls) do if string.sub(c, 1, 30) == "modify_next_autoresolve_battle" then t[#t + 1] = c end end return t end

	fresh(2)
	ck(#loglines("ARES off source=default") == 1, "ARES off line")
	PB = pb("rom_rome", 10, "rom_etruscan", 5, true)
	H.PendingBattle({})
	ck(#mods() == 0 and #loglines("ARES turn=") == 0, "shaped with the switch off")

	fresh(2, { ares = true })
	PB = pb("rom_rome", 10, "rom_etruscan", 5, true)
	H.PendingBattle({})
	ck(#mods() == 0 and #loglines("ARES skip turn=? att=rom_rome def=rom_etruscan (player)") == 1, "Rome as the player: its battle must not be shaped")

	local oldALL = ALL
	ALL = { "rom_etruscan", "rom_rome", "rom_carthage", "rom_epirus", "rom_athens", "rom_turdetani", "rom_macedon", "rom_sparta", "rom_tylis", "rom_parthia" }
	fresh(2, { ares = true, seat = "rom_parthia\n" })
	CUR_TURN = 2
	H.FactionTurnStart(ctx("rom_parthia", true, 2))
	ck(#loglines("ARES on source=file") == 1 and BBf().ares_on == true, "ARES on line")
	PB = pb("rom_rome", 10, "rom_etruscan", 5, true); DRAW = 852
	H.PendingBattle({})
	ck(mods()[1] == "modify_next_autoresolve_battle(1,0,1.16,1,false)", "Rome wins: " .. tostring(mods()[1]))
	ck(calls[#calls] == "modify_next_autoresolve_battle(1,0,1.16,1,false)" and calls[#calls - 1] == "win_next_autoresolve_battle(rom_rome)", "win_next(winner) right before modify: " .. tostring(calls[#calls - 1]))
	ck(#loglines("ARES turn=2 type=land_normal att=rom_rome def=rom_etruscan stronger=att (unit strength 10 vs 5) f_att=0.24 f_def=0.35 p_att=0.85 draw=852 winner=att loss_att=1.16 loss_def=1 wipe=false ok=true") == 1, "ARES line for Rome's win")
	DRAW = 854
	H.PendingBattle({})
	ck(mods()[2] == "modify_next_autoresolve_battle(0,1,1.16,1,false)", "draw 854: the Etruscans win: " .. tostring(mods()[2]))
	ck(calls[#calls - 1] == "win_next_autoresolve_battle(rom_etruscan)", "win_next for the defender: " .. tostring(calls[#calls - 1]))

	PB = pb("rom_macedon", 10, "rom_etruscan", 5, true); DRAW = 1
	H.PendingBattle({})
	ck(mods()[3] == "modify_next_autoresolve_battle(1,0,1.23,1,true)", "Macedon wins and wipes out: " .. tostring(mods()[3]))
	ck(#loglines("p_att=0.88 draw=1 winner=att loss_att=1.23 loss_def=1 wipe=true ok=true") == 1, "Macedon's line")

	PB = pb("rom_etruscan", 10, "rom_macedon", 5, true); DRAW = 900
	H.PendingBattle({})
	ck(mods()[4] == "modify_next_autoresolve_battle(0,1,1,1.23,true)", "Macedon defends and wins: " .. tostring(mods()[4]))

	PB = pb("rom_rome", 3, "rom_carthage", 8, "error"); DRAW = 147
	H.PendingBattle({})
	ck(#loglines("att=rom_rome def=rom_carthage stronger=def (unit strength 3 vs 8) f_att=0.24 f_def=0.14 p_att=0.15 draw=147 winner=att") == 1, "fallback to unit strength")
	ck(mods()[5] == "modify_next_autoresolve_battle(1,0,1.16,1.32,false)", "losses of Rome and Carthage: " .. tostring(mods()[5]))

	PB = pb("rom_rome", 10, "rom_etruscan", 5, false); DRAW = 852
	H.PendingBattle({})
	ck(mods()[6] == "modify_next_autoresolve_battle(1,0,1.16,1,false)", "attacker_is_stronger used: " .. tostring(mods()[6]))

	BBf().ares_base = 0.95
	PB = pb("rom_carthage", 10, "rom_etruscan", 5, true); DRAW = 951
	H.PendingBattle({})
	ck(#loglines("p_att=0.95 draw=951 winner=def") == 1, "p not kept at 0.95")
	BBf().ares_base = 0.8

	local n = #mods()
	PB = pb("rom_etruscan", 10, "rom_sparta", 5, true)
	H.PendingBattle({})
	ck(#mods() == n and #loglines("def=rom_sparta") == 0, "a battle with no ruler was shaped")
	ck(count("win_next_autoresolve_battle") == #mods(), "one win_next per modify")

	MODIFY_FAIL = true
	PB = pb("rom_rome", 10, "rom_etruscan", 5, true); DRAW = 10
	H.PendingBattle({})
	MODIFY_FAIL = false
	ck(#loglines("ok=false") == 1 and #loglines("handler error") == 0 and #loglines("ARES error") == 0, "a refused call must be logged as ok=false only")
	ck(#loglines("handler error") == 0 and #loglines("POLL error") == 0, "errors logged")

	fresh(2, { seat = "rom_parthia\n", ares = true })
	n = #mods()
	PB = pb("rom_rome", 10, "rom_parthia", 5, true)
	H.PendingBattle({})
	ck(#mods() == n and #loglines("ARES skip turn=") == 1 and #loglines("(player)") == 1, "a battle of the player's seat was shaped")
	PB = pb("rom_rome", 10, "rom_etruscan", 5, true); DRAW = 500
	H.PendingBattle({})
	ck(#mods() == n + 1, "Rome as a brain: its battle not shaped")
	ALL = oldALL
	math.random = real_random
end
done("rulers' automatic battles")

local BITTER, VUNF = "CAI_STRATEGIC_STANCE_BITTER_ENEMIES", "CAI_STRATEGIC_STANCE_VERY_UNFRIENDLY"

fresh(5)
do
	brain_turn("rom_carthage", 5, { order_line(5, "rom_carthage", "take rom_baetica_baeturia") })
	ck(count("cai_promote(rom_carthage,rom_turdetani," .. BITTER .. ")") == 1, "bitter enemies promoted toward the owner")
	ck(count("disable_movement_for_faction") == 0 and count("move_to(") == 0 and count("disable_end_turn(true)") == 0, "no freeze, no move, no held turn")
	ck(#loglines("ARMIES rom_carthage turn=5 n=1 5:5@130,295:") == 1, "ARMIES line: " .. tostring(lastlog("ARMIES")))
	ck(#loglines("AIM rom_carthage rom_baetica_baeturia owner=rom_turdetani nearest=45 best=45 turns_without_progress=0") == 1, "AIM line: " .. tostring(lastlog("AIM")))
	local gs = readf("game_state.txt") or ""
	ck(string.find(gs, "march.rom_carthage.region=rom_baetica_baeturia", 1, true), "march saved")
end
done("take order")

fresh(5)
do
	wars[key("rom_macedon", "rom_athens")] = true
	brain_turn("rom_macedon", 5, { order_line(5, "rom_macedon", "take rom_thracia_byzantion") })
	brain_turn("rom_macedon", 6, { order_line(6, "rom_macedon", "march rom_macedonia_thessalia") })
	local ic, ip = idx("cai_clear(rom_macedon,rom_tylis)"), idx("cai_promote(rom_macedon,rom_athens," .. BITTER .. ")")
	ck(ic and ip and ic < ip, "clear the old main enemy, then promote the new one")
	ck(count("cai_promote(rom_macedon,rom_tylis,") == 1, "the first enemy promoted once")
	brain_turn("rom_macedon", 7, { order_line(7, "rom_macedon", "march rom_macedonia_thessalia") })
	ck(count("cai_promote(rom_macedon,rom_athens,") == 1 and count("cai_clear") == 1, "the same aim again: nothing new")
end
done("new main enemy")

fresh(5)
do
	brain_turn("rom_carthage", 5, { order_line(5, "rom_carthage", "take rom_baetica_baeturia") })
	for t = 6, 9 do ARMIES.rom_carthage[1].y = ARMIES.rom_carthage[1].y - 5; brain_turn("rom_carthage", t) end
	ck(count("move_to(") == 0, "an army getting closer: no move")
	brain_turn("rom_carthage", 10, { order_line(10, "rom_carthage", "guard rom_latium_roma") })
	local ic, ip = idx("cai_clear(rom_carthage,rom_turdetani)"), idx("cai_promote(rom_carthage,rom_turdetani," .. VUNF .. ")")
	ck(ic and ip and ic < ip, "hold: clear, then very unfriendly")
	ck(TW.BB.f.rom_carthage.march == nil and #loglines("HOLD rom_carthage") == 1, "aim dropped, HOLD logged")
end
done("progress and hold")

fresh(5)
do
	CITIES.rom_africa_carthago = { owner = "rom_carthage", x = 300, y = 200 }
	brain_turn("rom_carthage", 5, { order_line(5, "rom_carthage", "take rom_macedonia_thessalia") })
	ck(#loglines("ORDER_REFUSED rom_carthage verb=take region=rom_macedonia_thessalia why=not_at_war_with_owner") == 1, "take without war refused")
	brain_turn("rom_carthage", 6, { order_line(6, "rom_carthage", "march rom_africa_carthago") })
	ck(#loglines("why=own_city") == 1 and count("cai_promote") == 0, "own city refused, no stance")
end
done("order refusals")

fresh(2)
do
	human(2)
	local dec = mkui("decline_button")
	dec.SimulateClick = function(self) self.clicks = self.clicks + 1; self.vis = false; H.PanelClosedCampaign({ string = "events" }); return true end
	H.PanelOpenedCampaign({ string = "events" })
	CLOCK = CLOCK + 3
	poll(2)
	ck(dec.clicks == 1, "decline clicked once by the pop-up clicker: " .. dec.clicks)
	local x = mkui("button_close_x")
	wr("camp_cmd.txt", "click button_close_x\n")
	poll(1)
	ck(x.clicks == 1 and #loglines("CAMP_CMD click button_close_x found=true ok=true") == 1, "camp_cmd click")
	poll(2)
	ck(x.clicks == 1, "the same line is not run twice")
end
done("pop-up decline and camp_cmd")

fresh(2)
do
	human(2)
	ck(#loglines("faction_gone:") == 0, "nobody gone at turn 2")
	CITIES.rom_baetica_baeturia.owner = "rom_carthage"
	CUR_TURN = 3; human(3)
	ck(#loglines("FACTION_GONE rom_turdetani: no regions and no armies left, turn=3") == 1, "FACTION_GONE logged once")
	local c3 = loglines("| STATE turn=3 | faction=rom_carthage")[1] or ""
	local m3 = loglines("| STATE turn=3 | faction=rom_macedon")[1] or ""
	ck(string.find(c3, "faction_gone:rom_turdetani:", 1, true) and string.find(m3, "faction_gone:rom_turdetani:", 1, true), "Carthage and Macedon told at turn 3: " .. c3)
	ck(#loglines("faction_gone:rom_athens") == 0 and #loglines("faction_gone:rom_epirus") == 0, "factions with nothing from the start are never told")
	CUR_TURN = 4; human(4)
	ck(not string.find(loglines("| STATE turn=4 | faction=rom_carthage")[1] or "x", "faction_gone", 1, true), "told once only")
	ARMIES.rom_turdetani = { { cqi = 901, x = 10, y = 10, units = 3 } }
	CUR_TURN = 5; human(5)
	ck(#loglines("FACTION_BACK rom_turdetani") == 1 and string.find(loglines("| STATE turn=5 | faction=rom_carthage")[1] or "", "faction_back:rom_turdetani:", 1, true), "back told once")
end
done("destroyed factions told")

fresh(4)
do
	local real = gi.force_declare_war
	gi.force_declare_war = function(self, a, b) rec("force_declare_war", a, b) end
	brain_turn("rom_carthage", 4, { order_line(4, "rom_carthage", "declare_war rom_athens") })
	ck(count("force_declare_war(rom_carthage,rom_athens)") == 1, "the call was made")
	CUR_TURN = 5; human(5)
	local c5 = loglines("| STATE turn=5 | faction=rom_carthage")[1] or ""
	ck(string.find(c5, "war_failed:rom_athens:", 1, true) and not string.find(c5, "war_declared:", 1, true), "war_failed, not war_declared: " .. c5)
	ck(#loglines("DECLARE_FAILED rom_carthage on rom_athens") == 1, "DECLARE_FAILED logged")
	gi.force_declare_war = real
	brain_turn("rom_carthage", 5, { order_line(5, "rom_carthage", "declare_war rom_sparta") })
	CUR_TURN = 6; human(6)
	local c6 = loglines("| STATE turn=6 | faction=rom_carthage")[1] or ""
	ck(string.find(c6, "war_declared:rom_sparta:", 1, true) and string.find(c6, "rom_sparta", 1, true) and not string.find(c6, "war_failed", 1, true), "a war the game holds is war_declared: " .. c6)
	ck(not string.find(c6, "war_begun:rom_sparta", 1, true), "an ordered war is not also war_begun")
	CUR_TURN = 7; human(7)
	ck(not string.find(loglines("| STATE turn=7 | faction=rom_carthage")[1] or "x", "war_", 1, true), "news once only")
end
done("declarations confirmed by the game")

fresh(4)
do
	wars[key("rom_macedon", "rom_rome")] = true
	human(4)
	BBf().f.rom_macedon.march = { verb = "take", region = "rom_latium_roma", owner = "rom_rome", state = "AIM", hybrid = true }
	orders(4, { order_line(4, "rom_rome", "make_peace rom_macedon") })
	poll(2)
	ck(count("force_make_peace(rom_rome,rom_macedon)") == 1, "Rome's peace order applied")
	ck(#loglines("MARCH ended rom_macedon: peace with rom_rome, the owner of rom_latium_roma") == 1 and BBf().f.rom_macedon.march == nil, "Macedon's aim on Rome's city ended at once")
end
done("peace ends both aims")

fresh(2)
do
	wars[key("rom_carthage", "rom_slave")] = true
	ARMIES.rom_slave = { { cqi = 950, x = 300, y = 300, units = 6 } }
	human(2)
	ck(string.find(loglines("| STATE turn=2 | faction=rom_carthage")[1] or "", "check=mismatch", 1, true), "count differs without the uprising named")
	BBf().uprising = { rom_slave = true }
	CUR_TURN = 3; human(3)
	local s = loglines("| STATE turn=3 | faction=rom_carthage")[1] or ""
	ck(string.find(s, "rom_slave", 1, true) and string.find(s, "check=ok", 1, true), "rom_slave in the war list, check=ok: " .. s)
	ARMIES.rom_slave = nil
	wars[key("rom_carthage", "rom_slave")] = nil
	CUR_TURN = 4; human(4)
	s = loglines("| STATE turn=4 | faction=rom_carthage")[1] or ""
	ck(not string.find(s, "at_war=[^|]*rom_slave") and string.find(s, "check=ok", 1, true), "a gone uprising leaves the list: " .. s)
end
done("uprisings in the war list")

fresh(3)
do
	human(3)
	local F = BBf().f.rom_carthage
	F.march = { verb = "take", region = "rom_baetica_baeturia", owner = "rom_turdetani", state = "AIM", hybrid = true }
	ck(TW.aim_live("rom_carthage") == "rom_baetica_baeturia", "a live aim is returned")
	CITIES.rom_baetica_baeturia.owner = "rom_carthage"
	ck(TW.aim_live("rom_carthage") == nil and F.march ~= nil, "own city: no aim, march left to bb_state")
	CITIES.rom_baetica_baeturia.owner = "rom_athens"
	ck(TW.aim_live("rom_carthage") == nil and F.march == nil and #loglines("rom_baetica_baeturia changed hands to rom_athens") == 1, "changed hands: ended now")
	CITIES.rom_baetica_baeturia.owner = "rom_turdetani"
	F.march = { verb = "take", region = "rom_baetica_baeturia", owner = "rom_turdetani", state = "AIM", hybrid = true }
	wars[key("rom_carthage", "rom_turdetani")] = nil
	ck(TW.aim_live("rom_carthage") == nil and F.march == nil and #loglines("no longer at war with rom_turdetani") == 1, "not at war: ended now")
	F.march = { verb = "guard", region = "rom_africa_carthago", owner = "rom_carthage" }
	ck(TW.aim_live("rom_carthage") == nil, "a guard order is no aim")
end
done("live aim check")


ncase("armies in the STATE line", function()
	fresh(3)
	ARMIES.rom_carthage = {
		{ cqi = 5, x = 130, y = 295, units = 5 }, { cqi = 21, x = 10, y = 20, units = 9 }, { cqi = 22, x = 11, y = 21, units = 9 }, { cqi = 23, x = 12, y = 22, units = 15 },
		{ cqi = 24, x = 1, y = 1, units = 13, gen = false, ins = true }, { cqi = 25, x = 2, y = 2, units = 1 }, { cqi = 26, x = 3, y = 3, units = 2 },
		{ cqi = 27, x = 4, y = 4, units = 3 }, { cqi = 28, x = 5, y = 5, units = 4 }, { cqi = 29, x = 6, y = 6, units = 6 }, { cqi = 30, x = 7, y = 7, units = 7 } }
	human(3)
	local s = loglines("| STATE turn=3 | faction=rom_carthage")[1] or ""
	local want = "armies=23:15@12,22;21:9@10,20;22:9@11,21;30:7@7,7;29:6@6,6;5:5@130,295;28:4@5,5;27:3@4,4 | targets="
	nck(string.find(s, " | army=15@12,22 | " .. want, 1, true) ~= nil, "STATE armies= lists generals only, up to 8: " .. s)
	nck(string.find(s, "armies=[^|]*:13@") == nil, "the 13-unit garrison colonel (cqi 24) is not listed")
	ARMIES.rom_carthage = { { cqi = 24, x = 1, y = 1, units = 13, gen = false, ins = true } }
	CUR_TURN = 4; human(4)
	s = loglines("| STATE turn=4 | faction=rom_carthage")[1] or ""
	nck(string.find(s, " | army=none | armies=none | targets=", 1, true) ~= nil, "only a garrison colonel: army=none | armies=none: " .. s)
	ARMIES.rom_carthage = { { cqi = 5, x = 130, y = 295, units = 5 } }
	CUR_TURN = 5; human(5)
	s = loglines("| STATE turn=5 | faction=rom_carthage")[1] or ""
	nck(string.find(s, " | army=5@130,295 | armies=5:5@130,295 | targets=", 1, true) ~= nil, "one army: armies=5:5@130,295: " .. s)
end)

ncase("march army and turns", function()
	fresh(2)
	human(2)
	local C, M = oid(2, "rom_carthage", 1, "a1a1a1a1"), oid(2, "rom_macedon", 1, "b2b2b2b2")
	orders(2, { "t2 rom_carthage march rom_baetica_baeturia army=5 turns=3 #" .. C, "t2 rom_macedon march rom_thracia_byzantion #" .. M })
	poll(2)
	local mc, mm = BBf().f.rom_carthage.march, BBf().f.rom_macedon.march
	nck(mc ~= nil and mc.region == "rom_baetica_baeturia" and mc.army == 5 and mc.turns == 3, "standing march keeps army 5 and turns 3")
	nck(mm ~= nil and mm.region == "rom_thracia_byzantion" and mm.army == nil and mm.turns == nil, "an order with no tokens: no army, no turns")
	nck(string.find(readf("game_state.txt") or "", "march.rom_carthage.army=5", 1, true) ~= nil, "the army is saved with the march table")
	nck(TW.aim_live("rom_carthage") == "rom_baetica_baeturia", "aim_live still names the region")
end)

ncase("personality file", function()
	local pf = io.open(HERE .. "/../personality.txt", "r")
	local ptxt = pf and pf:read("*a") or nil
	if pf then pf:close() end
	nck(ptxt == "rom_carthage=pun_rome\nrom_macedon=inv_gauls_warlike_aggressive\n", "campaign/personality.txt holds exactly the two lines")
	fresh(1, { pers = "rom_rome=pun_rome\nrom_carthage=pun_rome\nrom_macedon=inv_gauls_warlike_aggressive\n" })
	nck(count("force_change_cai_faction_personality(rom_rome") == 0, "a file that lists rom_rome: no personality call for rom_rome")
	nck(count("force_change_cai_faction_personality(rom_carthage,pun_rome)") == 1 and count("force_change_cai_faction_personality(rom_macedon,inv_gauls_warlike_aggressive)") == 1, "Carthage and Macedon are called once each")
	nck(#loglines("PERSONALITY rom_rome pun_rome skipped") == 1, "the skip is logged")
	fresh(1, { pers = ptxt or "" })
	nck(count("force_change_cai_faction_personality(") == 2 and count("force_change_cai_faction_personality(rom_rome") == 0, "campaign/personality.txt: two calls, none for Rome")
end)

local function sim24(mode)
	fresh(24, { last = "25" })
	local HOLD, OVR, BTN_OFF, LOCKED = false, false, false, false
	if mode == "hold" then HOLD = true elseif mode == "override" then OVR = true elseif mode == "button" then BTN_OFF = true else LOCKED = true end
	local old_hold, old_ovr = gi.disable_end_turn, gi.override_ui
	function gi:disable_end_turn(x) rec("disable_end_turn", x); HOLD = x end
	function gi:override_ui(n, v) rec("override_ui", n, v); if n == "disable_end_turn" then OVR = v end end
	function ENDBTN:CurrentState() if HOLD or OVR or BTN_OFF or LOCKED then return "inactive" end return "active" end
	function ENDBTN:SetDisabled(v) end
	function ENDBTN:SetState(st) if st == "active" and not LOCKED then BTN_OFF = false end end
	human(24)
	local dil, acc = mkui("dilemma_button"), mkui("button_accept")
	function dil:SimulateClick() self.clicks = self.clicks + 1; self.vis = false; return true end
	function acc:SimulateClick() self.clicks = self.clicks + 1; self.vis = false; H.PanelClosedCampaign({ string = "events" }); return true end
	H.PanelOpenedCampaign({ string = "dilemma" })
	H.PanelOpenedCampaign({ string = "events" })
	orders(24, {})
	local n, ended = 0, false
	while npend("tw_brain_poll") > 0 and n < 80 and not ended do
		poll(1); n = n + 1
		if count("click(button_end_turn)") >= 1 then H.FactionTurnEnd(ctx("rom_rome", true, 24)); ended = true end
	end
	local r = { clicks = ENDBTN.clicks, ended = ended, stopped = #loglines("STOP end turn button failed") > 0, quit = count("InterfaceFunction(QuitForScript)"),
		dil = dil.clicks, acc = acc.clicks, recover = loglines("END_TURN_RECOVER"), blocked = loglines("END_TURN_BLOCKED"), panel_lines = loglines("KEEPER_PANEL"),
		endline = loglines("AUTOPLAY turn 24 ended after"), loaded = #loglines("ORDERS loaded t24 n=0") }
	gi.disable_end_turn, gi.override_ui = old_hold, old_ovr
	return r
end
ncase("End Turn recovery", function()
	for _, g in ipairs({ "hold", "override", "button" }) do
		local r = sim24(g)
		nck(r.loaded == 1 and r.dil == 1 and r.acc == 1, g .. ": orders n=0, one click per panel")
		nck(r.clicks == 1 and r.ended and not r.stopped and r.quit == 0, g .. ": End Turn clicked, turn ended, no stop, no QuitForScript")
		nck(#r.endline == 1, g .. ": turn end is noted")
	end
	local r = sim24("hold")
	nck(#r.recover >= 1 and string.find(r.recover[1], "step=disable_end_turn(false)", 1, true) ~= nil and #r.blocked == 1, "hold: END_TURN_BLOCKED once, then disable_end_turn(false)")
	r = sim24("override")
	nck(#r.recover == 2 and string.find(r.recover[2], "step=override_ui(disable_end_turn,false)", 1, true) ~= nil, "override: the second step clears it")
	r = sim24("button")
	nck(#r.recover == 5 and string.find(r.recover[5], "step=button SetDisabled(false)+SetState(active)", 1, true) ~= nil, "button: the fifth step clears it")
	r = sim24("locked")
	nck(r.clicks == 0 and r.stopped and r.quit == 1 and not r.ended, "locked: the run still stops after 10 tries")
	nck(#r.blocked == 1 and #r.recover == 5, "locked: END_TURN_BLOCKED once, five steps tried once")
	r = sim24("hold")
	nck(#r.panel_lines == 3, "pop-up opens and closes logged: " .. #r.panel_lines)
end)

local function simK(o)
	o = o or {}
	fresh(23, { last = "25" })
	local LOCKED = o.locked
	local old_ovr = gi.override_ui
	function gi:override_ui(n, v) rec("override_ui", n, v) end
	function ENDBTN:CurrentState() if LOCKED then return "inactive" end return "active" end
	function ENDBTN:SetDisabled(v) end
	function ENDBTN:SetState(st) end
	human(23)
	local dil, acc, dec = mkui("dilemma_button"), mkui("button_accept"), mkui("decline_button")
	local tab = mkui("tab_events", true, o.tab_state or "active")
	if o.ally_hidden then DEFAULT_PANELS.event_ally_attacked.vis = false end
	if o.only_dec then dil.vis = false; acc.vis = false end
	local per_poll, clicked_after_close = {}, 0
	local closed = false
	function dil:SimulateClick() self.clicks = self.clicks + 1; return true end
	function acc:SimulateClick() self.clicks = self.clicks + 1; if o.keep_open then return true end; closed = true; H.PanelClosedCampaign({ string = "events" }); return true end
	function dec:SimulateClick() self.clicks = self.clicks + 1; if closed then clicked_after_close = clicked_after_close + 1 end; return true end
	if not o.no_events then H.PanelOpenedCampaign({ string = "events" }) end
	CLOCK = CLOCK + 3
	orders(23, {})
	local n = 0
	while npend("tw_brain_poll") > 0 and n < (o.polls or 6) do
		local before = dil.clicks + acc.clicks + dec.clicks
		poll(1); n = n + 1
		per_poll[#per_poll + 1] = dil.clicks + acc.clicks + dec.clicks - before
	end
	if o.until_stop then
		while npend("tw_brain_poll") > 0 and n < 80 and #loglines("STOP end turn button failed") == 0 do poll(1); n = n + 1 end
	end
	local maxpp = 0
	for _, c in ipairs(per_poll) do if c > maxpp then maxpp = c end end
	local r = { dil = dil.clicks, acc = acc.clicks, dec = dec.clicks, maxpp = maxpp, after_close = clicked_after_close, tab = tab.clicks,
		recover = loglines("END_TURN_RECOVER"), autoopen = count("override_ui(disable_event_panel_auto_open,false)") }
	gi.override_ui = old_ovr
	DEFAULT_PANELS.event_ally_attacked.vis = true
	return r
end
ncase("pop-up clicks", function()
	local r = simK({})
	nck(r.maxpp == 1, "at most one click per poll: max " .. r.maxpp)
	nck(r.dil == 1 and r.acc == 1, "dilemma choice, then events panel accept: dilemma " .. r.dil .. ", accept " .. r.acc)
	nck(r.dec == 0 and r.after_close == 0, "decline_button not clicked once events panel closed: " .. r.dec)
	r = simK({ no_events = true })
	nck(r.dil + r.acc + r.dec == 0, "no events panel open: none of its buttons clicked")
	r = simK({ ally_hidden = true, only_dec = true })
	nck(r.dec == 0, "event_ally_attacked hidden: decline_button not clicked (" .. r.dec .. ")")
	r = simK({ only_dec = true, polls = 3 })
	nck(r.dec == 1, "ally_attacked visible: decline clicked once (" .. r.dec .. ")")
	r = simK({ locked = true, no_events = true, polls = 1, until_stop = true })
	local names = {}
	for _, l in ipairs(r.recover) do names[#names + 1] = string.match(l, "step=(.-) ok=") or "?" end
	local want = { "disable_end_turn(false)", "override_ui(disable_end_turn,false)", "override_ui(disable_event_panel_auto_open,false)", "click tab_events", "button SetDisabled(false)+SetState(active)" }
	nck(table.concat(names, "|") == table.concat(want, "|"), "recovery order (no events panel open): " .. table.concat(names, "|"))
	nck(r.autoopen == 1 and r.tab == 1, "auto-open turned on once, tab_events clicked once: " .. r.autoopen .. ", " .. r.tab)
	nck(string.find(r.recover[4] or "", "try=5", 1, true) ~= nil and string.find(r.recover[5] or "", "try=6", 1, true) ~= nil, "tab_events at try 5, the reset at try 6")
	r = simK({ locked = true, no_events = true, polls = 1, until_stop = true, tab_state = "inactive" })
	nck(r.tab == 0 and string.find(r.recover[4] or "", "state=inactive", 1, true) ~= nil, "inactive tab_events not clicked: " .. tostring(r.recover[4]))
	r = simK({ locked = true, keep_open = true, polls = 1, until_stop = true })
	names = {}
	for _, l in ipairs(r.recover) do names[#names + 1] = string.match(l, "step=(.-) ok=") or "?" end
	nck(r.autoopen == 0 and r.tab == 0 and table.concat(names, "|") == "disable_end_turn(false)|override_ui(disable_end_turn,false)|button SetDisabled(false)+SetState(active)",
		"events panel always open: tries 4, 5 left out (" .. table.concat(names, "|") .. ")")
end)

finish("test_main")
