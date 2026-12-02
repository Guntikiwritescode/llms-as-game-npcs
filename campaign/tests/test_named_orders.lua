local HERE = string.match(arg[0] or "", "^(.*)/[^/]*$") or "."
local SCRIPT, ATK, ADD = arg[1], arg[2], arg[3]
local F = dofile(HERE .. "/fake_game.lua")({ here = HERE, script = SCRIPT, atk = ATK, dir = arg[4], chain = true, parthia = true })
local dir, key, nck, ncase, finish, wr, readf, rmf, ctx, mkui, fresh, fresh_dir, load_script, count, loglines, fire,
	take, poll, status, orders, atklines, setup, seq_run =
	F.dir, F.key, F.nck, F.ncase, F.finish, F.wr, F.readf, F.rmf, F.ctx, F.mkui, F.fresh, F.fresh_dir, F.load_script,
	F.count, F.loglines, F.fire, F.take, F.poll, F.status, F.orders, F.atklines, F.setup, F.seq_run

local function state_line(t)
	for _, l in ipairs(loglines("STATE turn=" .. t .. " | faction=rom_macedon |")) do return l end
	return ""
end
local function field(l, k) return string.match(l, "| " .. k .. "=([^|]*)") or "" end
local function n(pat) return #atklines(pat) end

local function w19()
	local have = false
	for _, k in ipairs(ALL) do if k == "rom_odryssia" then have = true end end
	if not have then ALL[#ALL + 1] = "rom_odryssia" end
	wars[key("rom_macedon", "rom_odryssia")] = true
	CITIES.rom_thracia_moesia = { owner = "rom_odryssia", x = 516, y = 410 }
	ARMIES.rom_macedon = { { cqi = 23, x = 476, y = 374, units = 15, ap = 100 }, { cqi = 650, x = 451, y = 367, units = 12, ap = 100 } }
	ARMIES.rom_odryssia = { { cqi = 900, x = 516, y = 410, units = 9 } }
end
local TAKE23 = "take rom_thracia_moesia army=23 turns=6"
local function a23() for _, a in ipairs(ARMIES.rom_macedon) do if a.cqi == 23 then return a end end end
local function gs() return readf("game_state.txt") or "" end
local function dl(pat) local t = {} local f = io.open(dir .. "diplo.log", "r"); if not f then return t end for l in f:lines() do if string.find(l, pat, 1, true) then t[#t + 1] = l end end f:close() return t end
local function first_line(pat) local i = 0 local f = io.open(dir .. "from_game.log", "r"); if not f then return nil end for l in f:lines() do i = i + 1; if string.find(l, pat, 1, true) then f:close(); return i end end f:close() return nil end

local function no_effect_checks()
	local s21 = state_line(21)
	nck(n("FAR_ATTACK t=19 fac=rom_macedon aim=rom_thracia_moesia@516,410 cqi=23@476,374") == 1 and n("NO_EFFECT t=19 fac=rom_macedon cqi=23") == 1, "army 23 ordered, held order moves nothing (NO_EFFECT)")
	nck(n("AIM_CLEARED t=19 fac=rom_macedon aim=rom_thracia_moesia army=23 why=no_effect cleared=true") == 1, "named army 23: aim ends (AIM_CLEARED why=no_effect)")
	nck(n("NOAIM t=20 fac=rom_macedon") == 1 and n("NOAIM t=21 fac=rom_macedon") == 1 and n("FAR_ATTACK t=20") + n("FAR_ATTACK t=21") == 0, "t20-t21: no aim and no order until he gives a new one")
	nck(string.match(s21, "| march=(%S+)") == "none" and string.find(field(s21, "events"), "order_no_move:rom_thracia_moesia:", 1, true) ~= nil, "t21 STATE: order_no_move, march=none, no Press on")
end
ncase("order with no effect", function()
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 } }, { t1 = 19, t2 = 21, world = w19, each = function() end })
	no_effect_checks()
	nck(#loglines("handler error") == 0 and n("ERROR") == 0, "no handler error")
end)

ncase("named army with no effect", function()
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 }, [20] = { TAKE23 } }, { t1 = 19, t2 = 20, world = w19, each = function() end })
	nck(n("PREFREEZE_NONE t=20 fac=rom_macedon aim=rom_thracia_moesia army=23 had no effect from 476,374") == 1, "seat's turn end t20 does not freeze army 23")
	nck(n("NAMED_NOEFF t=20 fac=rom_macedon aim=rom_thracia_moesia army=23 at 476,374: no_effect") == 1 and n("FAR_ATTACK t=20") == 0, "NAMED_NOEFF for army 23, no other army ordered")
	nck(n("AIM_CLEARED t=20 fac=rom_macedon aim=rom_thracia_moesia army=23 why=no_effect cleared=true") == 1, "the aim ends again")
	nck(#loglines("handler error") == 0 and n("ERROR") == 0, "no handler error")
	nck(n("NOARMY t=20 fac=rom_macedon aim=rom_thracia_moesia army=23: no_effect") == 1, "NOARMY line also logged for the t20 order")
end)

local function no_target_each(t)
	if t == 20 then a23().x = 477; ARMIES.rom_odryssia = {} end
end
ncase("named army with no target", function()
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 } }, { t1 = 19, t2 = 21, world = w19, each = no_target_each })
	local s21 = state_line(21)
	nck(n("NOTARGET t=20 fac=rom_macedon aim=rom_thracia_moesia owner=rom_odryssia") == 1 and n("NOTARGET t=21") == 0, "NOTARGET once (the Odrysians have no army)")
	nck(n("AIM_CLEARED t=20 fac=rom_macedon aim=rom_thracia_moesia army=23 why=no_target cleared=true") == 1 and n("NOAIM t=21 fac=rom_macedon") == 1, "aim ends (AIM_CLEARED why=no_target), none at t21")
	nck(string.find(field(s21, "events"), "order_no_move:rom_thracia_moesia:no_target", 1, true) ~= nil and string.match(s21, "| march=(%S+)") == "none", "t21 STATE: order_no_move no_target, march=none")
	nck(n("REFREEZE fac=rom_macedon cqi=23") == 1, "army 23 frozen again only at t19 turn end")
end)

local function step_each(t)
	if t == 20 then a23().y = 375 elseif t == 21 then a23().y = 376 elseif t == 22 then a23().y = 377 end
end
ncase("order effect by route step", function()
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 } }, { t1 = 19, t2 = 22, world = w19, each = step_each, noroute = true })
	nck(n("STEP_NONE t=19 fac=rom_macedon cqi=23") == 1 and n("NO_EFFECT") == 0, "army moved, no route step (STEP_NONE)")
	nck(n("PROGRESS t=20 fac=rom_macedon aim=rom_thracia_moesia cqi=23 dist was 40 now 40 flat=1") == 1, "judged by distance (not stepped): 40 hexes again, flat=1")
	nck(n("STUCK t=21 fac=rom_macedon aim=rom_thracia_moesia cqi=23") == 1 and n("AIM_CLEARED t=21 fac=rom_macedon aim=rom_thracia_moesia army=23 why=army_stuck cleared=true") == 1
		and n("FAR_ATTACK t=21") == 0, "no closer for 2 turns: STUCK, the aim ends, no order")
	nck(n("NOAIM t=22 fac=rom_macedon") == 1, "no aim")
	nck(n("NOARMY t=21 fac=rom_macedon aim=rom_thracia_moesia army=23: the named army is stuck") == 1, "a NOARMY line too (check_run march_range report tag)")
end)

ncase("seat not served", function()
	SCRIPT_FILE, ATK_FILE = SCRIPT, ATK
	fresh(19, { seat = "rom_macedon\n" })
	w19()
	local B = TW.BB
	nck(B.human_key == "rom_macedon" and not B.is_brain.rom_macedon and B.is_brain.rom_carthage and B.is_brain.rom_rome, "seat.txt rom_macedon: the seat is no brain (brains " .. table.concat(B.brains, ",") .. ")")
	nck(n("SEAT rom_macedon is the player's seat: no attack orders for it") == 1, "the attack orders: the seat is not served")
	B.f.rom_macedon.march = { verb = "take", region = "rom_thracia_moesia", owner = "rom_odryssia", army = 23, turns = 6 }
	H.FactionTurnEnd(ctx("rom_macedon", true, 19))
	H.FactionBeginTurnPhaseNormal(ctx("rom_macedon", true, 19))
	nck(n("PREFREEZE t=19 fac=rom_macedon") + n("ATTACK t=19 fac=rom_macedon") + n("HOLD t=19 fac=rom_macedon") == 0 and count("end_turn(") == 0, "no prefreeze, order, held turn or end_turn for the seat")
	SCRIPT_FILE, ATK_FILE = SCRIPT, ATK
	fresh(19, {})
	w19()
	TW.BB.f.rom_macedon.march = { verb = "take", region = "rom_thracia_moesia", owner = "rom_odryssia", army = 23, turns = 6 }
	H.FactionTurnEnd(ctx("rom_parthia", false, 19))
	local after_parthia = n("PREFREEZE t=19 fac=rom_macedon")
	H.FactionTurnEnd(ctx("rom_rome", true, 19))
	nck(n("SEAT rom_rome is the player's seat: no attack orders for it") == 1 and after_parthia == 0 and n("PREFREEZE t=19 fac=rom_macedon aim=rom_thracia_moesia cqi=23") == 1,
		"no seat.txt: seat rom_rome, prefreeze at its turn end")
end)

ncase("frozen army across a reload", function()
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 } }, { t1 = 19, t2 = 19, world = w19, each = function() end })
	nck(string.find(gs(), "ext.atk_frozen=rom_macedon:23", 1, true) ~= nil, "game_state.txt keeps ext.atk_frozen=rom_macedon:23")
	H = load_script()
	H.FirstTickAfterWorldCreated({})
	nck(n("FROZEN_RESTORED fac=rom_macedon cqi=23 (first tick)") == 1, "after a reload the attack orders read army 23 back as frozen")
end)

ncase("path request id", function()
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 } }, { t1 = 19, t2 = 19, world = w19, each = function() end, ansid = "1_19" })
	nck(n("PATH_REQ t=19 fac=rom_macedon job=1 req=1_19_rom_macedon_23_1 ") == 1, "request id is job_turn_faction_army_load (1_19_rom_macedon_23_1)")
	nck(n("STEP_NONE t=19 fac=rom_macedon cqi=23") == 1 and n("STEP t=19") == 0, "answer with id 1_19 only is not taken: no step")
end)

local function bystander_run(scriptf, atkf)
	SCRIPT_FILE, ATK_FILE = scriptf, atkf
	fresh(1, { seat = "rom_parthia\n" })
	H.FactionTurnStart(ctx("rom_parthia", true, 1))
	local b, s = first_line("AUTOPLAY bystander"), first_line("STATE turn=1 |")
	H = load_script()
	H.FirstTickAfterWorldCreated({})
	H.FactionTurnStart(ctx("rom_parthia", true, 1))
	return b, s, #loglines("AUTOPLAY bystander")
end
ncase("bystander step once", function()
	local b, s, nb = bystander_run(SCRIPT, ATK)
	nck(b and s and b < s, "bystander step before the first turn-1 STATE (lines " .. tostring(b) .. ", " .. tostring(s) .. ")")
	nck(nb == 1 and string.find(gs(), "bystander_done=1", 1, true) ~= nil, "bystander_done=1 kept in game_state.txt, not rerun after reload (" .. nb .. " runs)")
end)

local function treaty_run(scriptf, atkf)
	SCRIPT_FILE, ATK_FILE = scriptf, atkf
	fresh(19, { seat = "rom_parthia\n" })
	w19()
	TW.BB.f.rom_macedon.tracked.rom_odryssia = true
	TD_FAIL = "rom_macedon"
	H.FactionTurnStart(ctx("rom_parthia", true, 19))
	TD_FAIL = nil
	return field(state_line(19), "at_war")
end
ncase("treaty details failure", function()
	local aw = treaty_run(SCRIPT, ATK)
	nck(aw == "rom_odryssia,rom_tylis ", "treaty_details failed: tracked list is rom_odryssia, rom_tylis (at_war=" .. aw .. ")")
end)

local function hold_run(scriptf, atkf)
	SCRIPT_FILE, ATK_FILE = scriptf, atkf
	fresh(2, { seat = "rom_parthia\n" })
	H.FactionTurnStart(ctx("rom_parthia", true, 1))
	orders(1, {})
	poll(4)
	H.FactionTurnEnd(ctx("rom_parthia", true, 1))
	CLOCK = CLOCK + 600
	wr("hold.txt", "")
	H.FactionTurnStart(ctx("rom_parthia", true, 2))
	poll(2)
	rmf("hold.txt")
	poll(1)
	return status().phase, #loglines("TURN_SKIPPED")
end
ncase("hold file at the turn start", function()
	local ph, sk = hold_run(SCRIPT, ATK)
	nck(ph == "waiting" and sk == 0, "hold.txt over turn start, then removed: still waiting, no TURN_SKIPPED (phase " .. tostring(ph) .. ")")
end)

ncase("camp_cmd at load", function()
	SCRIPT_FILE, ATK_FILE = SCRIPT, ATK
	fresh(2, { seat = "rom_parthia\n", nofirst = true })
	mkui("old_button"); mkui("new_button")
	wr("camp_cmd.txt", "click old_button\n")
	H.FirstTickAfterWorldCreated({})
	H.FactionTurnStart(ctx("rom_parthia", true, 2))
	poll(1)
	nck(#loglines("CAMP_CMD at load: click old_button") == 1 and #loglines("CAMP_CMD click old_button") == 0 and UI.old_button.clicks == 0, "the line in camp_cmd.txt at the load is not clicked")
	wr("camp_cmd.txt", "click new_button\n")
	poll(1)
	nck(UI.new_button.clicks == 1 and TW.BB.keeper_clicked_poll == TW.BB.poll, "a new line is clicked and counted as a pop-up click")
end)

ncase("Rome not a ruler", function()
	SCRIPT_FILE, ATK_FILE = SCRIPT, ATK
	setup(); fresh_dir(dir)
	fresh(2, { seat = "rom_rome\n", nofirst = true })
	wr("rulers_on.txt", "rom_carthage\nrom_macedon\n")
	H = load_script()
	nck(TW.BB.rome.spend == false and #loglines("SPEND off: rom_rome is not a ruler") == 1 and TW.BB.f.rom_rome == nil, "rom_rome is no ruler: SPEND off")
	rmf("rulers_on.txt")
	H = load_script()
	nck(TW.BB.rome.spend == true and TW.BB.f.rom_rome ~= nil, "control: without the file the spending is on")
end)

ncase("march saved at once", function()
	SCRIPT_FILE, ATK_FILE = SCRIPT, ATK
	fresh(19, { seat = "rom_parthia\n" })
	TW.BB.f.rom_macedon.march = { verb = "take", region = "rom_thracia_moesia", owner = "rom_odryssia", army = 23, turns = 6 }
	TW.state_save()
	local before = string.find(gs(), "march.rom_macedon.region=rom_thracia_moesia", 1, true) ~= nil
	local ok = TW.march_clear("rom_macedon", "test")
	nck(before and ok and string.find(gs(), "march.rom_macedon.", 1, true) == nil, "game_state.txt loses the march at once")
end)

local function carried_out_run(addf)
	SCRIPT_FILE, ATK_FILE = addf, nil
	fresh(19, { seat = "rom_parthia\n" })
	w19()
	wars[key("rom_macedon", "rom_odryssia")] = nil
	H.FactionTurnStart(ctx("rom_parthia", true, 19))
	wars[key("rom_macedon", "rom_odryssia")] = true
	TW.BB.f.rom_macedon.decl = { rom_odryssia = true }
	H.FactionLeaderDeclaresWar({ character = function() return { faction = function() return { name = function() return "rom_macedon" end } end } end })
	if take("tw_jw_burst") then fire(H, "tw_jw_burst") end
end
ncase("war carried out by the script", function()
	carried_out_run(ADD)
	nck(#dl("UNNAMED_WAR ordered, not candidates: rom_macedon>rom_odryssia") == 1 and count("force_make_peace(rom_macedon,rom_odryssia)") == 0,
		"carried-out war is no candidate: no peace forced")
end)

local function lineno(pat) local i = 0 local f = io.open(dir .. "atk.log", "r"); if not f then return nil end for l in f:lines() do i = i + 1; if string.find(l, pat, 1, true) then f:close(); return i end end f:close() return nil end
ncase("order with no step", function()
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 } }, { t1 = 19, t2 = 21, world = w19, each = step_each })
	nck(n(" STEP_PROGRESS t=20 fac=rom_macedon aim=rom_thracia_moesia cqi=23") == 1 and n(" PROGRESS t=20 fac=rom_macedon") == 0,
		"stepped order line is STEP_PROGRESS, not PROGRESS")
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 } }, { t1 = 19, t2 = 21, world = w19, each = step_each, noroute = true })
	nck(n(" PROGRESS t=20 fac=rom_macedon aim=rom_thracia_moesia cqi=23") == 1 and n("STEP_PROGRESS") == 0, "an order with no step keeps PROGRESS")
end)
ncase("HOLD before PATH_REQ", function()
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 } }, { t1 = 19, t2 = 19, world = w19, each = function() end })
	local h, r = lineno("HOLD t=19 fac=rom_macedon"), lineno("PATH_REQ t=19 fac=rom_macedon")
	nck(h and r and h < r, "HOLD before PATH_REQ: HOLD " .. tostring(h) .. ", PATH_REQ " .. tostring(r))
end)
local function to_sea(t) if t == 19 then local a = a23(); a.x, a.y, a.reg = 478, 376, false end end
local function to_sea2(t) to_sea(t); if t == 20 then local a = a23(); a.x, a.y = 490, 390 end end
local function embark_run(scriptf, atkf, t20, after)
	seq_run(scriptf, atkf, { [19] = { TAKE23 }, [20] = t20 }, { t1 = 19, t2 = 21, world = w19, each = function() end, kind = "embark", after = after or to_sea })
end
ncase("embark crossing", function()
	embark_run(SCRIPT, ATK, { "hold" })
	nck(n("CROSSING t=19 fac=rom_macedon cqi=23 step=embark") == 1 and n("outcome=at_sea") == 1, "the embark step ends at sea (CROSSING ... outcome=at_sea)")
	nck(n("CROSSING t=20 fac=rom_macedon cqi=23 aim=rom_thracia_moesia outcome=abandoned at_sea_since=t19 why=no_order_on_it") == 1,
		"t20 hold: the crossing is logged abandoned")
	nck(string.find(field(state_line(21), "events"), "crossing_failed:rom_thracia_moesia:", 1, true) ~= nil, "t21 STATE: crossing_failed is told")
	embark_run(SCRIPT, ATK, {}, to_sea2)
	nck(n("outcome=abandoned") == 0 and n("FAR_ATTACK t=20 fac=rom_macedon aim=rom_thracia_moesia") == 1 and n("FAR_ATTACK t=21 fac=rom_macedon aim=rom_thracia_moesia") == 1,
		"no new order at t20: same army, same city, no abandoned line")
	seq_run(SCRIPT, ATK, { [19] = { TAKE23 } }, { t1 = 19, t2 = 21, world = w19, each = function() end, kind = "embark",
		after = function(t) if t == 19 then ARMIES.rom_macedon = { ARMIES.rom_macedon[2] } end end })

	nck(n("CROSSING t=19 fac=rom_macedon cqi=23 step=embark") == 1 and n("outcome=gone") == 1
		and string.find(field(state_line(21), "events"), "crossing_failed:rom_thracia_moesia:army_gone", 1, true) ~= nil, "army gone at embark end: crossing_failed:...:army_gone told")
	nck(#loglines("handler error") == 0 and n("ERROR") == 0, "no handler error")
	embark_run(SCRIPT, ATK, { "take rom_thracia_moesia army=650 turns=6" })
	nck(n("CROSSING t=20 fac=rom_macedon cqi=23 aim=rom_thracia_moesia outcome=abandoned at_sea_since=t19 why=other_order new_aim=rom_thracia_moesia new_army=650") == 1,
		"t20 army 650 sent: crossing of army 23 abandoned")
end)
finish("test_named_orders")
