local HERE = string.match(arg[0] or "", "^(.*)/[^/]*$") or "."
local F = dofile(HERE .. "/fake_game.lua")({ here = HERE, script = arg[1], atk = arg[3], dir = arg[2], chain = true, parthia = true })
local gi, rec, key, nck, ncase, finish, wr, readf, ctx, fresh, count, loglines, fire, take, poll, oid, orders, atklines,
	BBf =
	F.gi, F.rec, F.key, F.nck, F.ncase, F.finish, F.wr, F.readf, F.ctx, F.fresh, F.count, F.loglines, F.fire, F.take,
	F.poll, F.oid, F.orders, F.atklines, F.BBf

local function one_turn(t, lines, opts)
	opts = opts or {}
	gi.force_declare_war, CALLS_BEFORE_GO = REAL_FDW, nil
	fresh(t, { seat = "rom_parthia\n", nofirst = false })
	ARMIES.rom_athens = { { cqi = 400, x = 100, y = 45, units = 6 } }
	if opts.nowar then gi.force_declare_war = function(self, x, y) rec("force_declare_war", x, y) end end
	LATE = {}
	if opts.latewar then gi.force_declare_war = function(self, x, y) rec("force_declare_war", x, y); LATE[#LATE + 1] = key(x, y) end end
	H.FactionTurnStart(ctx("rom_parthia", true, t))
	local body = {}
	for i, l in ipairs(lines) do body[#body + 1] = "t" .. t .. " rom_macedon " .. l .. " #" .. oid(t, "rom_macedon", i, string.format("%08x", i)) end
	orders(t, body)
	poll(6)
	H.FactionTurnEnd(ctx("rom_parthia", true, t))
	local after_end = BBf().f.rom_macedon.march
	H.FactionTurnStart(ctx("rom_macedon", false, t))
	local after_start = BBf().f.rom_macedon.march
	H.FactionBeginTurnPhaseNormal(ctx("rom_macedon", false, t))
	if opts.go then
		CALLS_BEFORE_GO = #calls
		for _, p in ipairs(LATE) do wars[p] = true end
		local rq = readf("path_req.txt")
		wr("path_ans.txt", "ANS " .. ((rq and string.match(rq, "^REQ (%S+)")) or ("1_" .. t)) .. " 100 45 land hexes=55 legs=land55\n")
		for i = 1, 5 do
			if not take("tw_atk_go_1") then break end
			CLOCK = CLOCK + 2
			fire(H, "tw_atk_go_1")
		end
	end
	return after_end, after_start
end
local function calls_from(i, prefix) local n = 0 for k = i + 1, #calls do if string.sub(calls[k], 1, #prefix) == prefix then n = n + 1 end end return n end
local MARCH = "march rom_macedonia_thessalia army=18 turns=8"

ncase("war declared the same turn", function()
	local e, s = one_turn(2, { "allow_war rom_athens", "declare_war rom_athens", "block_peace rom_athens", MARCH })
	nck(#loglines("APPLIED: rom_macedon march rom_macedonia_thessalia army=18 turns=8") == 1, "the march is applied in the player's turn (before the war)")
	nck(#loglines("MARCH kept rom_macedon: not yet at war with rom_athens") == 1, "script keeps the march at Parthia's turn end")
	nck(#loglines("MARCH ended rom_macedon") == 0, "no MARCH ended line")
	nck(e ~= nil and e.region == "rom_macedonia_thessalia", "the march table survives Parthia's turn end")
	nck(#atklines("PREFREEZE_WAR_ORDERED t=2 fac=rom_macedon aim=rom_macedonia_thessalia owner=rom_athens") == 1, "prefreeze reads the declare_war in orders_t2.txt")
	nck(#atklines("PREFREEZE t=2 fac=rom_macedon aim=rom_macedonia_thessalia cqi=18@") == 1 and count("disable_movement_for_character(character_cqi:18)") >= 1, "PREFREEZE freezes army 18")
	nck(#atklines("UNFREEZE fac=rom_macedon cqi=18 why=not at war") == 0, "army 18 is not given back as 'not at war'")
	nck(count("force_declare_war(rom_macedon,rom_athens)") == 1 and s ~= nil and s.region == "rom_macedonia_thessalia", "his turn start declares the war, march stands")
	nck(#atklines("NOAIM t=2 fac=rom_macedon") == 0 and #atklines("AIM_NOWAR t=2 fac=rom_macedon") == 0, "order_turn finds the aim and the war")
	nck(#atklines("PATH_REQ t=2 fac=rom_macedon job=1 req=1_2_rom_macedon_18_1 from 100,100 to 100,45") == 1 and #atklines("HOLD t=2 fac=rom_macedon job=1") == 1, "order_turn sends army 18: route request, held job")
	nck(#loglines("handler error") == 0 and #atklines("ERROR") == 0, "no handler error")
end)

ncase("no war order", function()
	one_turn(2, { MARCH })
	nck(#loglines("MARCH kept rom_macedon") == 0 and #loglines("MARCH ended rom_macedon: no longer at war with rom_athens") == 1, "no war order: the march is ended as before")
	nck(#atklines("PREFREEZE_WAR_ORDERED") == 0 and #atklines("PREFREEZE t=2 fac=rom_macedon") == 0, "no war order: nothing frozen")
	nck(#atklines("PATH_REQ t=2 fac=rom_macedon") + #atklines("HOLD t=2 fac=rom_macedon") + #atklines("ATTACK t=2 fac=rom_macedon") == 0, "no war order: no job, no attack")
end)

ncase("declare war then peace", function()
	one_turn(2, { "declare_war rom_athens", "make_peace rom_athens", MARCH })
	nck(#loglines("MARCH kept rom_macedon") == 0, "declare_war then make_peace: march not kept")
	nck(#atklines("PREFREEZE_WAR_ORDERED") == 0, "declare_war then make_peace: prefreeze sees no war")
end)

ncase("war that does not happen", function()
	one_turn(2, { "declare_war rom_athens", MARCH }, { nowar = true, go = true })
	nck(#loglines("MARCH kept rom_macedon: not yet at war with rom_athens, but declare_war on him is in this turn's orders, not yet applied") == 1, "before his turn the march is kept (the war is still to come)")
	nck(count("attack(character_cqi:18") + count("move_to(character_cqi:18") == 0 and #atklines("held=yes") + #atklines("held=no") == 0, "no war: no attack or move for army 18")
	nck(#atklines("NOWAR_AT_GO t=2 fac=rom_macedon job=1 owner=rom_athens") == 1 and #atklines("NO_ORDER t=2 fac=rom_macedon cqi=18") == 1 and #atklines(": not_at_war, given back to the AI") == 1, "job_go reads the war again: NOWAR_AT_GO, no order")
	nck(calls_from(CALLS_BEFORE_GO, "enable_movement_for_character(character_cqi:18)") >= 1, "army 18 is given back to the AI")
	nck(#loglines("handler error") == 0 and #atklines("ERROR") == 0, "no handler error")
end)

ncase("war shows late", function()
	local e, s = one_turn(2, { "allow_war rom_athens", "declare_war rom_athens", "block_peace rom_athens", MARCH }, { latewar = true, go = true })
	nck(#loglines("MARCH kept rom_macedon: not yet at war with rom_athens, but declare_war on him is in this turn's orders, not yet applied") == 1 and e ~= nil, "Parthia's turn end: march kept (declare_war not applied)")
	nck(#loglines("MARCH kept rom_macedon: not yet at war with rom_athens; his declare_war on him was applied this turn, the game does not show the war yet") == 1, "his phase: war applied but not yet visible, march kept once")
	nck(#loglines("MARCH ended rom_macedon") == 0 and s ~= nil and s.region == "rom_macedonia_thessalia", "no MARCH ended line, march stands after his turn start")
	nck(#atklines("PREFREEZE_WAR_ORDERED t=2 fac=rom_macedon") == 1 and #atklines("PREFREEZE t=2 fac=rom_macedon aim=rom_macedonia_thessalia cqi=18@") == 1, "prefreeze freezes army 18 for the ordered war")
	nck(#atklines("NOAIM t=2 fac=rom_macedon") + #atklines("AIM_NOWAR t=2 fac=rom_macedon") == 0 and #atklines("WAR_ORDERED t=2 fac=rom_macedon aim=rom_macedonia_thessalia owner=rom_athens: not at war yet") == 1
		and #atklines("HOLD t=2 fac=rom_macedon job=1") == 1, "order_turn plans held job on ordered war (WAR_ORDERED, HOLD)")
	nck(CALLS_BEFORE_GO ~= nil and count("attack(character_cqi:18") + count("move_to(character_cqi:18") == calls_from(CALLS_BEFORE_GO, "attack(character_cqi:18") + calls_from(CALLS_BEFORE_GO, "move_to(character_cqi:18"), "nothing is sent before the war shows")
	nck(calls_from(CALLS_BEFORE_GO, "move_to(character_cqi:18,100,45") == 1 and #atklines("FAR_ATTACK t=2 fac=rom_macedon aim=rom_macedonia_thessalia") == 1 and #atklines("held=yes") == 1, "war shows: job_go sends army 18 (held=yes)")
	nck(#atklines("NOWAR_AT_GO") + #atklines("NO_ORDER") == 0, "no NOWAR_AT_GO, no NO_ORDER")
	nck(#loglines("handler error") == 0 and #atklines("ERROR") == 0, "no handler error")
end)
finish("test_same_turn")
