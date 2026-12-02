local HERE = string.match(arg[0] or "", "^(.*)/[^/]*$") or "."
local FW_SCRIPT = arg[1]
local F = dofile(HERE .. "/fake_game.lua")({ here = HERE, script = FW_SCRIPT, dir = arg[2], chain = true, parthia = true })
local dir, gi, key, nck, ncase, finish, wr, ctx, fresh, count, loglines, fire, take, poll, oid, orders, atklines =
	F.dir, F.gi, F.key, F.nck, F.ncase, F.finish, F.wr, F.ctx, F.fresh, F.count, F.loglines, F.fire, F.take, F.poll, F.oid,
	F.orders, F.atklines

local function prep()
	wars[key("rom_epirus", "rom_sparta")] = true
	CITIES.rom_peloponnesus_laconia = { owner = "rom_sparta", x = 120, y = 60 }
	CITIES.rom_epirus_home = { owner = "rom_epirus", x = 100, y = 80 }
	ARMIES.rom_epirus = { { cqi = 500, x = 110, y = 70, units = 9, ap = 100 } }
	ARMIES.rom_sparta = { { cqi = 600, x = 120, y = 61, units = 6 } }
	LEADERS.rom_epirus = "names_name_400"
end

local function run4(script, rulers, seat, pers, lines, brains)
	SCRIPT_FILE, ATK_FILE = script, nil
	gi.force_declare_war = REAL_FDW
	fresh(2, { seat = seat .. "\n", pers = pers, rulers = rulers, prep = prep })
	H.FactionTurnStart(ctx(seat, true, 2))
	local body, nf = {}, {}
	for _, x in ipairs(lines or {}) do
		nf[x[1]] = (nf[x[1]] or 0) + 1
		body[#body + 1] = "t2 " .. x[1] .. " " .. x[2] .. " #" .. oid(2, x[1], nf[x[1]], string.format("%08x", #body + 1))
	end
	orders(2, body)
	poll(6)
	H.FactionTurnEnd(ctx(seat, true, 2))
	for _, b in ipairs(brains or {}) do
		H.FactionTurnStart(ctx(b, false, 2))
		H.FactionBeginTurnPhaseNormal(ctx(b, false, 2))
		for _, l in ipairs(atklines("PATH_REQ t=2 fac=" .. b .. " job=")) do
			local job, req, x, y = string.match(l, "job=(%d+) req=(%S+) from %S+ to (%-?%d+),(%-?%d+)")
			if job then
				wr("path_ans.txt", "ANS " .. req .. " " .. x .. " " .. y .. " land hexes=12 legs=land12\n")
				for i = 1, 5 do if not take("tw_atk_go_" .. job) then break end; CLOCK = CLOCK + 2; fire(H, "tw_atk_go_" .. job) end
			end
		end
		H.FactionTurnEnd(ctx(b, false, 2))
	end
end
local function lines_of(file, pat) local t = {} local f = io.open(dir .. file, "r"); if not f then return t end for l in f:lines() do if string.find(l, pat, 1, true) then t[#t + 1] = l end end f:close() return t end
local FOUR = "# four rulers\nrom_rome\nrom_carthage\n\nrom_macedon\nrom_epirus\nrom_epirus\n"
local PERS = "rom_parthia=tw_x_parthia\nrom_epirus=tw_x_epirus\nrom_rome=tw_x_rome\n"
local LINES = { { "rom_epirus", "allow_war rom_athens" }, { "rom_epirus", "declare_war rom_athens" }, { "rom_epirus", "march rom_peloponnesus_laconia army=500 turns=2" } }
local ALL4 = { "rom_rome", "rom_carthage", "rom_macedon", "rom_epirus" }

local function four_ruler_checks()
	local B = TW and TW.BB or {}
	nck(#loglines("RULERS source=rulers_on.txt rulers=rom_rome,rom_carthage,rom_macedon,rom_epirus brains=rom_rome,rom_carthage,rom_macedon,rom_epirus seat=rom_parthia") == 1,
		"RULERS logged: four rulers in file order, seat rom_parthia")
	nck(B.is_brain and B.is_brain.rom_epirus == true and B.is_ruler and B.is_ruler.rom_epirus == true and B.human_key == "rom_parthia" and B.f and B.f.rom_epirus ~= nil,
		"rom_epirus is ruler and brain, human key is the seat")
	nck(#loglines("STATE turn=2 | faction=rom_epirus |") == 1, "the seat's turn start writes a STATE line for rom_epirus")
	nck(count("force_declare_war(rom_epirus,rom_athens)") == 1, "Epirus' declare_war is carried out at his own turn start")
	nck(#loglines("ORDER_NEW rom_epirus verb=march region=rom_peloponnesus_laconia owner=rom_sparta army=500 turns=2") == 1, "Epirus' march order is taken (army=500 turns=2)")
	nck(#atklines("PATH_REQ t=2 fac=rom_epirus job=") + #atklines("ATTACK t=2 fac=rom_epirus") >= 1 and #atklines("cqi=500@110,70") >= 1,
		"attack orders serve rom_epirus: army 500 sent")
	nck(#lines_of("diplo.log", "join war off loaded build_id=JOINWAR rulers=rom_rome,rom_carthage,rom_macedon,rom_epirus") == 1
		and #lines_of("diplo.log", "JOINWAR_OFF t=2 calls=" .. (2 * 4 * (#ALL - 1)) .. " failed=0") == 1,
		"join_war.lua: 'join war' off both ways between all rulers (" .. (2 * 4 * (#ALL - 1)) .. " calls)")
	nck(#lines_of("probe.log", "LEADER faction=rom_epirus cqi=") == 1 and #lines_of("probe.log", "ARMY faction=rom_epirus cqi=500") == 1 and #lines_of("probe.log", "START world dump") == 1,
		"world dump runs once, reads Epirus' leader and army")
	nck(#loglines("PERSONALITY rom_parthia tw_x_parthia skipped: no personality call is ever made for the player's seat") == 1
		and count("force_change_cai_faction_personality(rom_epirus,tw_x_epirus)") == 1 and count("force_change_cai_faction_personality(rom_rome,tw_x_rome)") == 1
		and count("force_change_cai_faction_personality(rom_parthia") == 0,
		"personality: seat skipped, Epirus and Rome called")
	nck(#loglines("handler error") == 0 and #atklines("ERROR") == 0, "no handler error")
end

ncase("four rulers", function()
	run4(FW_SCRIPT, FOUR, "rom_parthia", PERS, LINES, ALL4)
	four_ruler_checks()
end)

ncase("Epirus in the seat", function()
	run4(FW_SCRIPT, FOUR, "rom_epirus", PERS, LINES, { "rom_rome", "rom_carthage", "rom_macedon", "rom_epirus" })
	local B = TW.BB
	nck(#loglines("RULERS source=rulers_on.txt rulers=rom_rome,rom_carthage,rom_macedon,rom_epirus brains=rom_rome,rom_carthage,rom_macedon seat=rom_epirus") == 1
		and B.human_key == "rom_epirus" and not B.is_brain.rom_epirus and B.is_ruler.rom_epirus and #loglines("STATE turn=2 | faction=rom_epirus |") == 1, "seat rom_epirus: other three are brains, Epirus a ruler")
	nck(#loglines("PERSONALITY rom_epirus tw_x_epirus skipped: no personality call is ever made for the player's seat") == 1 and count("force_change_cai_faction_personality(rom_epirus") == 0
		and count("force_change_cai_faction_personality(rom_parthia,tw_x_parthia)") == 1, "personality: seat rom_epirus skipped, Parthia called")
	nck(#atklines("fac=rom_epirus") == 0, "attack orders skip the seat (no rom_epirus atk.log line)")
	nck(#lines_of("probe.log", "START world dump") == 1, "the world dump runs once (the seat's turn start)")
	nck(#loglines("handler error") == 0 and #atklines("ERROR") == 0, "no handler error")
end)

ncase("rulers without the file", function()
	run4(FW_SCRIPT, nil, "rom_parthia", PERS, LINES, ALL4)
	local B = TW.BB
	nck(#loglines("RULERS source=built-in (no rulers_on.txt) rulers=rom_carthage,rom_macedon,rom_rome brains=rom_carthage,rom_macedon,rom_rome seat=rom_parthia") == 1,
		"no file: three built-in rulers, all brains, Parthia seat")
	nck(not B.is_ruler.rom_epirus and #loglines("STATE turn=2 | faction=rom_epirus |") == 0 and count("force_declare_war(rom_epirus") == 0 and #atklines("fac=rom_epirus") == 0,
		"no file: Epirus is not a ruler (no STATE, orders, attack)")
	nck(#loglines("PERSONALITY rom_rome tw_x_rome skipped: no personality call is ever made for rom_rome") == 1 and count("force_change_cai_faction_personality(rom_epirus,tw_x_epirus)") == 1,
		"no file: Rome is skipped (the file's other lines are called)")
	nck(#lines_of("diplo.log", "rulers=rom_rome,rom_carthage,rom_macedon") == 1 and #lines_of("diplo.log", "JOINWAR_OFF t=2 calls=" .. (2 * 3 * (#ALL - 1)) .. " failed=0") == 1,
		"no file: join_war.lua keeps its three rulers (" .. (2 * 3 * (#ALL - 1)) .. " calls)")
	nck(#lines_of("probe.log", "LEADER faction=rom_epirus") == 0 and #lines_of("probe.log", "LEADER faction=rom_rome") == 1, "no file: the world dump reads the three built-in rulers")
end)

ncase("built-in rulers in the file", function()
	run4(FW_SCRIPT, "rom_rome\nrom_carthage\nrom_macedon\n", "rom_parthia", nil, {}, {})
	local B = TW.BB
	local same = true
	for _, k in ipairs({ "rom_rome", "rom_carthage", "rom_macedon" }) do if not (B.is_brain[k] and B.is_ruler[k]) then same = false end end
	nck(same and #B.brains == 3 and #B.rulers == 3 and B.human_key == "rom_parthia", "built-in three in rulers_on.txt: same as without the file")
end)

finish("test_rulers")
