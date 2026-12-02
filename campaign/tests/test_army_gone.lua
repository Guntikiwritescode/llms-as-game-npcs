local HERE = string.match(arg[0] or "", "^(.*)/[^/]*$") or "."
local SCRIPT, ATK = arg[1], arg[2]
local F = dofile(HERE .. "/fake_game.lua")({ here = HERE, script = SCRIPT, atk = ATK, dir = arg[3], chain = true, parthia = true })
local key, nck, ncase, finish, count, loglines, take, atklines, seq_run =
	F.key, F.nck, F.ncase, F.finish, F.count, F.loglines, F.take, F.atklines, F.seq_run

local function state_line(t)
	for _, l in ipairs(loglines("STATE turn=" .. t .. " | faction=rom_macedon |")) do return l end
	return ""
end
local function field(l, k) return string.match(l, "| " .. k .. "=([^|]*)") or "" end
local function n(pat) return #atklines(pat) end
local T7 = { "march rom_macedonia_epeiros army=18 turns=5" }
local BRIDGE7 = { [7] = T7 }
local NEW_BRIDGE = { [7] = T7, [8] = { "march rom_macedonia_epeiros army=20 turns=7" } }

local function army_gone_checks()
	local s9, s10 = state_line(9), state_line(10)
	nck(n("ARMY_GONE t=8 fac=rom_macedon aim=rom_macedonia_epeiros army=18") == 1, "army gone t8: army 18 is gone, ARMY_GONE is logged once")
	nck(n("AIM_CLEARED t=8 fac=rom_macedon aim=rom_macedonia_epeiros army=18 why=army_gone cleared=true") == 1 and #loglines("MARCH ended rom_macedon: rom_macedonia_epeiros army_gone (army 18)") == 1,
		"army gone t8: aim cleared, MARCH ended army_gone")
	nck(count("cai_clear(rom_macedon,rom_epirus)") >= 1, "army gone: stance promotion cleared with the aim")
	nck(string.find(field(s9, "events"), "order_no_move:rom_macedonia_epeiros:army_gone", 1, true) ~= nil and string.match(s9, "| march=(%S+)") == "none",
		"army gone t9 STATE: order_no_move, march=none")
	nck(n("ARMY_GONE t=9 fac=rom_macedon") + n("ARMY_GONE t=10 fac=rom_macedon") == 0 and n("NOAIM t=9 fac=rom_macedon") == 1 and n("NOAIM t=10 fac=rom_macedon") == 1,
		"army gone t9-t10: no second ARMY_GONE")
	nck(string.match(s10, "| march=(%S+)") == "none" and not string.find(field(s10, "events"), "army_gone", 1, true), "army gone t10 STATE: march=none, no army_gone news repeated")
	nck(#loglines("handler error") == 0 and n("ERROR") == 0, "army gone no handler error")
end


ncase("army gone control", function()
	seq_run(SCRIPT, ATK, BRIDGE7)
	army_gone_checks()
	nck(n("FAR_ATTACK t=7 fac=rom_macedon aim=rom_macedonia_epeiros@400,357 cqi=18@417,356") == 1, "army gone control: at t7 army 18 is ordered as before")
end)

ncase("new order after army gone", function()
	seq_run(SCRIPT, ATK, NEW_BRIDGE)
	nck(#loglines("ORDER_NEW rom_macedon verb=march region=rom_macedonia_epeiros owner=rom_epirus army=20 turns=7") == 1, "new order after army gone t8: ORDER_NEW with army 20")
	nck(n("ARMY_GONE") == 0 and n("why=army_gone") == 0, "new order after army gone: no ARMY_GONE")
	nck(n("FAR_ATTACK t=8 fac=rom_macedon aim=rom_macedonia_epeiros@400,357 cqi=20@462,371") == 1 and string.find((atklines("FAR_ATTACK t=8 fac=rom_macedon")[1] or ""), "named=20 turns=7", 1, true) ~= nil,
		"new order after army gone t8: army 20 sent at Epirote force")

	nck(n("NO_EFFECT t=8 fac=rom_macedon cqi=20") == 1 and n("AIM_CLEARED t=8 fac=rom_macedon aim=rom_macedonia_epeiros army=20 why=no_effect cleared=true") == 1
		and n("FAR_ATTACK t=9 fac=rom_macedon") == 0 and n("NOAIM t=9 fac=rom_macedon") == 1,
		"new order after army gone t8: NO_EFFECT, no t9 order")
	nck(n("NOAIM t=10 fac=rom_macedon") == 1 and n("STUCK") + n("STUCK_AGAIN") + n("FAR_ATTACK t=10 fac=rom_macedon") == 0, "new order after army gone t10: no aim, no STUCK, no order")
	nck(count("move_to(character_cqi:20,") >= 1 or count("attack(character_cqi:20,") >= 1, "new order after army gone: move or attack for army 20")
	nck(n("NOAIM t=8 fac=rom_macedon") == 0 and #loglines("handler error") == 0 and n("ERROR") == 0, "new order after army gone no NOAIM at t8, no handler error")
	nck(not string.find(field(state_line(9), "events"), "army_gone", 1, true) and string.match(state_line(10), "| march=(%S+)") == "none"
		and string.find(field(state_line(10), "events"), "order_no_move:rom_macedonia_epeiros:", 1, true) ~= nil,
		"new order after army gone t10: march=none in STATE")
end)



local function weak_army_world()
	local have = false
	for _, k in ipairs(ALL) do if k == "rom_odryssia" then have = true end end
	if not have then ALL[#ALL + 1] = "rom_odryssia" end
	wars[key("rom_macedon", "rom_odryssia")] = true
	CITIES.rom_thracia_moesia = { owner = "rom_odryssia", x = 516, y = 410 }
	ARMIES.rom_macedon = { { cqi = 23, x = 476, y = 374, units = 15, ap = 100 }, { cqi = 650, x = 451, y = 367, units = 12, ap = 100 },
		{ cqi = 734, x = 481, y = 390, units = 4, ap = 100 } }
	ARMIES.rom_odryssia = { { cqi = 900, x = 516, y = 410, units = 9 } }
end
local function weak_army_each(t)
	local m = ARMIES.rom_macedon
	if t == 20 then m[1].x, m[1].y, m[2].x, m[2].y = 488, 385, 462, 382 end
	if t == 21 then m[1].x, m[1].y, m[2].x, m[2].y, m[3].x, m[3].y = 482, 394, 487, 404, 460, 371 end
end
local W19 = { [19] = { "take rom_thracia_moesia army=734 turns=5" } }
local W20 = { [19] = { "take rom_thracia_moesia army=734 turns=5" }, [20] = { "take rom_thracia_moesia army=23 turns=6" } }
local W = { t1 = 19, t2 = 21, world = weak_army_world, each = weak_army_each }
local function weak_army_checks()
	local s20 = state_line(20)
	nck(n("WEAK t=19 fac=rom_macedon cqi=734 units=4 vs 9") == 1 and n("AIM_CLEARED t=19 fac=rom_macedon aim=rom_thracia_moesia army=734 why=army_weak cleared=true") == 1,
		"weak army t19: WEAK once, AIM_CLEARED why=army_weak")
	nck(string.find(field(s20, "events"), "order_no_move:rom_thracia_moesia:army_weak", 1, true) ~= nil and string.match(s20, "| march=(%S+)") == "none",
		"weak army t20 STATE: order_no_move army_weak, march=none")
	nck(n("WEAK t=20 fac=rom_macedon") + n("WEAK t=21 fac=rom_macedon") == 0 and n("NOAIM t=20 fac=rom_macedon") == 1 and n("NOAIM t=21 fac=rom_macedon") == 1,
		"weak army t20-t21: no WEAK again")
	nck(#loglines("handler error") == 0 and n("ERROR") == 0, "weak army no handler error")
end
ncase("weak army", function()
	seq_run(SCRIPT, ATK, W19, W)
	weak_army_checks()
end)
ncase("weak army, bridge order", function()
	seq_run(SCRIPT, ATK, W20, W)
	nck(#loglines("ORDER_NEW rom_macedon verb=take region=rom_thracia_moesia owner=rom_odryssia army=23 turns=6") == 1
		and n("FAR_ATTACK t=20 fac=rom_macedon aim=rom_thracia_moesia@516,410 cqi=23@488,385 units=15") == 1 and n("WEAK t=20") == 0,
		"weak army, bridge order: army 23 sent at Odessos, no WEAK")
end)

local K = { t1 = 19, t2 = 23, world = weak_army_world, each = function() end }
local K19 = { [19] = { "take rom_thracia_moesia army=23 turns=6" } }
ncase("no-effect order", function()
	seq_run(SCRIPT, ATK, K19, K)
	local s22 = state_line(22)
	nck(n("NO_EFFECT t=19 fac=rom_macedon cqi=23") == 1 and n("AIM_CLEARED t=19 fac=rom_macedon aim=rom_thracia_moesia army=23 why=no_effect cleared=true") == 1
		and n("FAR_ATTACK t=20 fac=rom_macedon") + n("FAR_ATTACK t=21 fac=rom_macedon") + n("STUCK_AGAIN") == 0,
		"no-effect order: aim ends at once, no STUCK_AGAIN")
	local s21 = state_line(21)
	nck(n("NOAIM t=22 fac=rom_macedon") == 1 and n("NOAIM t=23 fac=rom_macedon") == 1 and string.match(s21, "| march=(%S+)") == "none" and string.match(s22, "| march=(%S+)") == "none"
		and string.find(field(s21, "events"), "order_no_move:rom_thracia_moesia:", 1, true) ~= nil, "no-effect order t20-t23: no aim, t21 STATE march=none")
	nck(#loglines("handler error") == 0 and n("ERROR") == 0, "no-effect order no handler error")
end)
finish("test_army_gone")
