local HERE = string.match(arg[0] or "", "^(.*)/[^/]*$") or "."
local function q(s) return "'" .. (string.gsub(s, "'", "'\\''")) .. "'" end   -- shell-quote a path
local function fresh_dir(d)
	assert(string.find(d, "/tw_lua", 1, true), "work folder must hold /tw_lua")
	os.execute("rm -rf " .. q(d) .. " && mkdir -p " .. q(d))
end
local script, dir = arg[1], arg[2]
local handlers, calls, timers = {}, {}, {}
local fails, passes = 0, 0
local function check(c, msg) if c then passes = passes + 1 else fails = fails + 1; print("FAIL " .. msg) end end
local function obj(t) return setmetatable({}, { __index = function(_, k) local v = t[k]; if v == nil then error("no method " .. k) end; return function(_, ...) return v(...) end end }) end

local function char(fac, cqi, x, y, gen, ins, reg)
	local t = { cqi = function() return cqi end, logical_position_x = function() return x end, logical_position_y = function() return y end,
		in_settlement = function() return ins end, character_type = function(t) return gen end,
		faction = function() return obj({ name = function() return fac end }) end, won_battle = function() return true end }
	if reg ~= nil then t.has_region = function() return reg end end
	return obj(t)
end
local function force(c, units) return obj({ is_army = function() return true end, has_general = function() return true end, general_character = function() return c end,
	unit_list = function() return obj({ num_items = function() return units end }) end }) end
local function list(t) return obj({ num_items = function() return #t end, item_at = function(i) return t[i + 1] end }) end
local F, T, owner = {}, {}, { rom_baetica_baeturia = "rom_turdetani" }
local SX, SY = 85, 304
local turn = 3
local world = obj({ faction_list = function() local t = {} for k, _ in pairs(F) do t[#t + 1] = obj({ name = function() return k end, military_force_list = function() return list(F[k] or {}) end }) end return list(t) end,
	faction_by_key = function(k) return obj({ military_force_list = function() return list(F[k] or {}) end, treaty_details = function() return T[k] or {} end }) end,
	region_manager = function() return obj({ region_by_key = function(r) if not owner[r] then error("no region") end
		return obj({ settlement = function() return obj({ logical_position_x = function() return SX end, logical_position_y = function() return SY end }) end,
			owning_faction = function() return obj({ name = function() return owner[r] end }) end }) end }) end })
REACH = true
local model = obj({ turn_number = function() return turn end, world = function() return world end, character_can_reach_character = function(a, b) if type(REACH) == "function" then return REACH(a, b) end return REACH end })
local gi = obj({ model = function() return model end,
	replenish_action_points = function(s) calls[#calls + 1] = { "replenish", s } end,
	disable_movement_for_character = function(s) calls[#calls + 1] = { "cfreeze", s } end,
	enable_movement_for_character = function(s) calls[#calls + 1] = { "enable", s } end,
	attack = function(a, b, q) calls[#calls + 1] = { "attack", a, b, q } end,
	move_to = function(a, x, y, q) calls[#calls + 1] = { "move_to", a, x, y } end,
	force_character_force_into_stance = function(a, st) calls[#calls + 1] = { "stance", a, st } end,
	disable_end_turn = function(v) calls[#calls + 1] = { "hold", v } end,
	end_turn = function(v) calls[#calls + 1] = { "end_turn", v } end,
	add_time_trigger = function(name, t) calls[#calls + 1] = { "timer", name, t }; timers[#timers + 1] = name end })
scripting = { game_interface = gi, AddEventCallBack = function(e, f) handlers[e] = handlers[e] or {}; table.insert(handlers[e], f) end }
local function fire(e, ctx) for _, f in ipairs(handlers[e] or {}) do f(ctx) end end
local function ctx(k) return setmetatable({}, { __index = function(_, m) if m == "faction" then return function() return obj({ name = function() return k end, model = function() return model end }) end end end }) end
local function tctx(s) return { string = s } end
local function wr(n, txt) local f = io.open(dir .. n, "w"); f:write(txt); f:close() end
local function has(kind, a) for _, c in ipairs(calls) do if c[1] == kind and (a == nil or c[2] == a) then return true end end return false end
local function attack_by(cqi) for _, c in ipairs(calls) do if c[1] == "attack" and c[2] == "character_cqi:" .. cqi then return true end end return false end
local function attack_pair(a, b) for _, c in ipairs(calls) do if c[1] == "attack" and c[2] == "character_cqi:" .. a and c[3] == "character_cqi:" .. b then return true end end return false end
local function move_by(cqi, x, y) for _, c in ipairs(calls) do if c[1] == "move_to" and c[2] == "character_cqi:" .. cqi and (x == nil or (c[3] == x and c[4] == y)) then return true end end return false end
local function pop() local t = timers[1]; table.remove(timers, 1); return t end
local CLOCK = 0
local real_date = os.date
os.date = function(f) if f == "*t" then return { hour = 1, min = 0, sec = CLOCK } end return real_date(f) end
local B, LIVE
local function readlog() local f = io.open(dir .. "atk.log", "r"); if not f then return "" end local s = f:read("*a"); f:close(); return s end
local function has_news(key, text) for _, n in ipairs(B[key].news) do if n == text then return true end end return false end

local function setup(m, no_block)
	handlers, calls, timers, CLOCK = {}, {}, {}, 0
	fresh_dir(dir)
	wr("seat.txt", "rom_parthia\n")
	REACH = true
	turn = 3
	owner = { rom_baetica_baeturia = "rom_turdetani" }
	SX, SY = 85, 304
	T = { rom_carthage = { rom_turdetani = { "current_treaty_at_war" } } }
	F = { rom_carthage = {}, rom_turdetani = { force(char("rom_turdetani", 325, 85, 304, false, true), 4) } }
	B = { rom_carthage = { news = {}, march = m }, rom_rome = { news = {} }, rom_macedon = { news = {} } }
	LIVE = "rom_baetica_baeturia"
	if no_block then TW = nil else TW = { BB = { f = B }, aim_live = function(key) if key == "rom_carthage" then return LIVE end return nil end } end
	local src = io.open(script):read("*a"):gsub("@GAME_IO@", dir)
	assert(loadstring(src))()
end
local function seat_end() fire("FactionTurnEnd", ctx("rom_parthia")) end
local function cturn_end() fire("FactionTurnEnd", ctx("rom_carthage")) end
local function phase() fire("FactionTurnStart", ctx("rom_carthage")); fire("FactionBeginTurnPhaseNormal", ctx("rom_carthage")) end
local function drain() while #timers > 0 do CLOCK = CLOCK + 4; fire("TimeTrigger", tctx(pop())) end end
local function answer(x, y, kind, hexes, legs)
	local qf = io.open(dir .. "path_req.txt"); if not qf then return end
	local q = qf:read("*l"); qf:close(); local id = string.match(q, "^REQ (%S+)")
	wr("path_ans.txt", "ANS " .. tostring(id) .. " " .. x .. " " .. y .. " " .. kind .. " hexes=" .. hexes .. " legs=" .. (legs or "land" .. hexes) .. " path_to=" .. SX .. "," .. SY .. "\n")
end
local function wr_orders(t, text) wr("orders_t" .. t .. ".txt", "ORDERS v2 turn=" .. t .. " load=1 rulers=3\n" .. text .. "END 1\n") end

do

	setup({ verb = "march", region = "rom_baetica_baeturia", army = 12, turns = 2 })
	F.rom_carthage = { force(char("rom_carthage", 9, 100, 305, true, false), 8), force(char("rom_carthage", 12, 108, 305, true, false), 6) }
	seat_end(); phase(); drain()
	check(attack_by(12) and not attack_by(9), "army=12 (march table): cqi 12 ordered, cqi 9 not")
	check(has("cfreeze", "character_cqi:12") and not has("cfreeze", "character_cqi:9"), "the seat's turn end froze cqi 12 only")
	check(string.find(readlog(), "named=12 turns=2", 1, true) ~= nil, "the order line of the log carries named=12 turns=2")

	setup(nil, true)
	F.rom_carthage = { force(char("rom_carthage", 9, 100, 305, true, false), 8), force(char("rom_carthage", 12, 108, 305, true, false), 6) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia army=12 turns=2 #3.rom_carthage.1.aaaa1111\n")
	seat_end(); phase(); drain()
	check(attack_by(12) and not attack_by(9), "army=12 (orders file only): cqi 12 is ordered, cqi 9 is not")

	setup(nil, true)
	F.rom_carthage = { force(char("rom_carthage", 9, 100, 305, true, false), 8), force(char("rom_carthage", 12, 108, 305, true, false), 6) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.bbbb2222\n")
	seat_end(); phase(); drain()
	check(attack_by(9) and not attack_by(12), "no army= token: the nearest general, cqi 9")
end

do
	setup({ verb = "take", region = "rom_baetica_baeturia", army = 99, turns = 1 })
	F.rom_carthage = { force(char("rom_carthage", 9, 95, 305, true, false), 8) }
	seat_end(); phase(); drain()
	check(not has("attack") and not has("move_to"), "army=99 is gone: no attack and no move_to for any army")
	check(not has("cfreeze") and not has("hold", true), "nothing frozen, no hold of the turn")
	check(has_news("rom_carthage", "order_no_move:rom_baetica_baeturia:army_gone"), "ruler told order_no_move: army_gone")
	check(string.find(readlog(), "ARMY_GONE", 1, true) ~= nil, "ARMY_GONE is logged")

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 40, turns = 1 })
	F.rom_carthage = { force(char("rom_carthage", 40, 95, 305, false, true), 9), force(char("rom_carthage", 9, 96, 305, true, false), 8) }
	seat_end(); phase(); drain()
	check(not has("attack") and has_news("rom_carthage", "order_no_move:rom_baetica_baeturia:army_gone"), "a named colonel cannot be ordered: army_gone, no substitute")
end

do
	setup(nil, true)
	REACH = false

	F.rom_carthage = { force(char("rom_carthage", 20, 97, 304, true, false), 3), force(char("rom_carthage", 21, 253, 304, true, false), 8) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.cccc3333\n")
	seat_end()
	check(has("cfreeze", "character_cqi:20") and not has("cfreeze", "character_cqi:21"), "turn end freezes the near 3-unit general, not the far one")
	phase()
	answer(91, 304, "land", 12)
	drain()
	check(move_by(20) and not move_by(21) and not attack_by(21), "the near general is ordered, the far big army is not")

	setup({ verb = "march", region = "rom_baetica_baeturia" })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 21, 253, 304, true, false), 8) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.dddd4444\n")
	seat_end(); phase(); drain()
	check(not has("cfreeze") and not has("move_to") and not has("attack"), "general 168 tiles away: nothing frozen, no order")
	check(has_news("rom_carthage", "order_no_move:rom_baetica_baeturia:too_far"), "ruler told order_no_move: too_far")
end

do

	setup(nil, true)
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 30, 145, 304, true, false), 6) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.eeee5555\n")
	seat_end(); phase(); answer(139, 304, "land", 60); drain()
	check(move_by(30, 139, 304), "a general 60 tiles (the cap) away is ordered")
	check(string.find(readlog(), "route_hexes=60 route_turns=8", 1, true) ~= nil, "the order line logs route_hexes=60 route_turns=8")
	setup(nil, true)
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 31, 130, 304, true, false), 6) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.ffff6666\n")
	seat_end(); phase(); answer(124, 304, "land", 45); drain()
	check(move_by(31, 124, 304), "a general 45 route hexes away is ordered")
	check(string.find(readlog(), "route_hexes=45 route_turns=6 ", 1, true) ~= nil, "the order line logs route_hexes=45 route_turns=6")
	setup(nil, true)
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 34, 146, 304, true, false), 6) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.iiii9999\n")
	seat_end(); phase(); drain()
	check(not has("move_to") and not has("attack") and not has("cfreeze"), "a general 61 tiles away is not ordered and not frozen")
	check(string.find(readlog(), "NOARMY", 1, true) ~= nil and string.find(readlog(), "within 60 hexes, 8 turns", 1, true) ~= nil, "NOARMY names the cap: within 60 hexes, 8 turns")

	setup({ verb = "march", region = "rom_baetica_baeturia" })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 32, 100, 304, true, false), 6) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.gggg7777\n")
	seat_end(); phase(); answer(94, 304, "land", 61); drain()
	check(not has("move_to") and not has("attack"), "the helper's route is 61 hexes: no order is given")
	check(has("enable", "character_cqi:32") and has_news("rom_carthage", "order_no_move:rom_baetica_baeturia:too_far"), "army given back to the AI, ruler told too_far")
	check(not has("hold", true) or has("hold", false), "the held turn is released")
	check(string.find(readlog(), "ROUTE_TOO_FAR", 1, true) ~= nil and string.find(readlog(), "route_hexes=61 route_turns=8 max_hexes=60 max_turns=8", 1, true) ~= nil, "ROUTE_TOO_FAR logs route_hexes=61 route_turns=8")

	setup({ verb = "march", region = "rom_baetica_baeturia" })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 35, 100, 304, true, false), 6) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.jjjj1010\n")
	seat_end(); phase(); answer(94, 304, "land", 45); drain()
	check(move_by(35, 94, 304), "the helper's route is 45 hexes: the general is ordered")

	for _, rt in ipairs({ { 20, 1, 36 }, { 41, 5, 37 }, { 60, 8, 38 } }) do
		setup({ verb = "march", region = "rom_baetica_baeturia" })
		REACH = false
		F.rom_carthage = { force(char("rom_carthage", rt[3], 100, 304, true, false), 6) }
		wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.kkkk" .. rt[3] .. "\n")
		seat_end(); phase(); answer(94, 304, "land", rt[1]); drain()
		check(string.find(readlog(), "route_hexes=" .. rt[1] .. " route_turns=" .. rt[2] .. " ", 1, true) ~= nil, "the turns formula: " .. rt[1] .. " route hexes are logged as route_turns=" .. rt[2])
	end

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 39, turns = 8 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 39, 100, 304, true, false), 6) }
	seat_end(); phase(); answer(94, 304, "land", 62); drain()
	check(move_by(39, 94, 304), "named army ordered at any route length (62 hexes)")
	check(string.find(readlog(), "named=39 turns=8", 1, true) ~= nil and string.find(readlog(), "route_hexes=62 route_turns=8", 1, true) ~= nil, "named order line has named=39 turns=8 route_hexes=62")

	setup(nil, true)
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 29, 253, 304, true, false), 8) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.llll1111\n")
	seat_end(); phase(); drain()
	check(not has("move_to") and not has("attack") and not has("cfreeze"), "a general 168 hexes away is not ordered and not frozen")

	setup(nil, true)
	REACH = true
	F.rom_carthage = { force(char("rom_carthage", 33, 130, 304, true, false), 6) }
	wr_orders(3, "t3 rom_carthage march rom_baetica_baeturia #3.rom_carthage.1.hhhh8888\n")
	seat_end(); phase()
	check(io.open(dir .. "path_req.txt") == nil, "a strike in reach: no route request, no wait")
	local go = pop(); fire("TimeTrigger", tctx(go))
	check(attack_by(33), "a strike in reach is given at the first go timer")
	drain()
end

local function head_lines(log)
	local n = 0
	for l in string.gmatch(log, "[^\n]+") do
		if string.find(l, "held=yes", 1, true) and (string.find(l, " ATTACK t=", 1, true) or string.find(l, " FAR_ATTACK t=", 1, true) or string.find(l, " ATTACK_BY_SEA t=", 1, true)) then n = n + 1 end
	end
	return n
end
do
	setup({ verb = "take", region = "rom_baetica_baeturia", army = 50, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 50, 160, 290, true, false, false), 8) }
	seat_end(); phase(); answer(154, 290, "sea", 40, "sea40")
	fire("TimeTrigger", tctx(pop()))
	F.rom_carthage = { force(char("rom_carthage", 50, 154, 290, true, false, false), 8) }
	drain()
	local lg = readlog()
	check(move_by(50, 154, 290), "the hop is given as move_to(154,290)")
	check(head_lines(lg) == 0, "no ATTACK/FAR_ATTACK head line for the hop")
	check(string.find(lg, "SEA_HOP t=3 fac=rom_carthage", 1, true) ~= nil, "the hop is logged as SEA_HOP")

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 51, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 51, 140, 304, true, false, true), 8) }
	seat_end(); phase(); answer(134, 304, "land", 55); fire("TimeTrigger", tctx(pop()))
	F.rom_carthage = { force(char("rom_carthage", 51, 134, 304, true, false, true), 8) }
	drain()
	check(head_lines(readlog()) == 1, "a land step is logged as an order (FAR_ATTACK head)")
end

do

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 52, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 52, 160, 290, true, false, false), 8) }
	seat_end(); phase(); answer(154, 290, "sea", 40, "sea40")
	fire("TimeTrigger", tctx(pop()))
	F.rom_carthage = { force(char("rom_carthage", 52, 154, 290, true, false, false), 8) }
	drain()
	check(string.find(readlog(), "CROSSING t=3 fac=rom_carthage cqi=52 step=sea .* outcome=at_sea") ~= nil, "a hop that ends at sea: CROSSING ... outcome=at_sea")

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 53, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 53, 140, 300, true, false, false), 8) }
	seat_end(); phase(); answer(138, 301, "land_ashore", 60, "sea3/land57")
	fire("TimeTrigger", tctx(pop()))
	F.rom_carthage = { force(char("rom_carthage", 53, 138, 301, true, false, true), 8) }
	drain()
	check(string.find(readlog(), "CROSSING t=3 fac=rom_carthage cqi=53 step=land_ashore .* outcome=landed") ~= nil, "a landing that puts the army on land: outcome=landed")

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 54, turns = 3 })
	REACH = false
	local c54 = char("rom_carthage", 54, 140, 300, true, false, false)
	F.rom_carthage = { force(c54, 8) }
	F.rom_turdetani = { force(char("rom_turdetani", 325, 85, 304, false, true), 4), force(char("rom_turdetani", 327, 139, 301, false, false), 3) }
	seat_end(); phase(); answer(138, 301, "land_ashore", 60, "sea3/land57")
	REACH = true
	fire("TimeTrigger", tctx(pop()))
	local pb = setmetatable({}, { __index = function(_, m) if m == "pending_battle" then return function() return obj({ attacker = function() return c54 end, defender = function() return char("rom_turdetani", 327, 139, 301, false, false) end }) end end end })
	fire("PendingBattle", pb)
	drain()
	check(string.find(readlog(), "CROSSING t=3 fac=rom_carthage cqi=54 step=land_ashore .* outcome=fought") ~= nil, "a landing that starts a battle: outcome=fought")
end

do
	setup({ verb = "take", region = "rom_baetica_baeturia", army = 55, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 55, 140, 288, true, false, false), 8) }
	F.rom_turdetani = { force(char("rom_turdetani", 325, 85, 304, false, true), 4), force(char("rom_turdetani", 327, 70, 304, false, false), 3) }
	seat_end(); phase(); answer(134, 291, "land_ashore", 62, "sea4/land58")
	fire("TimeTrigger", tctx(pop()))
	check(move_by(55, 134, 291) and not has("attack"), "no enemy in reach: move_to(134,291), no attack()")
	check(string.find(readlog(), "LAND_STEP t=3 fac=rom_carthage cqi=55 method=move_to branch=c_move_to landing_tile=134,291", 1, true) ~= nil, "LAND_STEP method=move_to branch=c_move_to is logged")
	drain()

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 56, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 56, 140, 288, true, false, false), 8) }
	F.rom_turdetani = { force(char("rom_turdetani", 325, 85, 304, false, true), 4), force(char("rom_turdetani", 327, 132, 292, false, false), 3) }
	seat_end(); phase(); answer(134, 291, "land_ashore", 62, "sea4/land58")
	REACH = true
	fire("TimeTrigger", tctx(pop()))
	check(attack_pair(56, 327) and not has("move_to"), "an enemy force in reach: attack() on cqi 327, no move_to")
	check(string.find(readlog(), "LAND_STEP t=3 fac=rom_carthage cqi=56 method=attack branch=a_reach", 1, true) ~= nil, "branch (a) is logged: method=attack branch=a_reach")
	drain()

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 57, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 57, 140, 288, true, false, false), 8) }
	F.rom_turdetani = { force(char("rom_turdetani", 325, 85, 304, false, true), 4), force(char("rom_turdetani", 327, 132, 292, false, false), 3), force(char("rom_turdetani", 328, 114, 291, false, false), 3) }
	seat_end(); phase(); answer(134, 291, "land_ashore", 62, "sea4/land58")
	REACH = function(a, b) return b:cqi() == 328 end
	fire("TimeTrigger", tctx(pop()))
	check(attack_pair(57, 328) and not attack_pair(57, 327) and not has("move_to"), "force in reach (cqi 328) attacked, not nearer cqi 327")
	check(string.find(readlog(), "cqi=57 method=attack branch=a_reach", 1, true) ~= nil, "branch a_reach is logged")
	drain()

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 58, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 58, 140, 288, true, false, false), 8) }
	F.rom_turdetani = { force(char("rom_turdetani", 325, 85, 304, false, true), 4), force(char("rom_turdetani", 329, 109, 291, false, false), 3) }
	seat_end(); phase(); answer(134, 291, "land_ashore", 62, "sea4/land58")
	fire("TimeTrigger", tctx(pop()))
	check(attack_pair(58, 329) and not has("move_to"), "force 25 hexes from landing: attack(), no move_to")
	check(string.find(readlog(), "LAND_STEP t=3 fac=rom_carthage cqi=58 method=attack branch=b_near25", 1, true) ~= nil, "branch b_near25 is logged")
	drain()

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 59, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 59, 140, 288, true, false, false), 8) }
	F.rom_turdetani = { force(char("rom_turdetani", 325, 120, 291, false, true), 4), force(char("rom_turdetani", 329, 112, 291, false, false), 3), force(char("rom_turdetani", 330, 90, 291, false, false), 3) }
	seat_end(); phase(); answer(134, 291, "land_ashore", 62, "sea4/land58")
	fire("TimeTrigger", tctx(pop()))
	check(attack_pair(59, 325) and not attack_pair(59, 329) and not attack_pair(59, 330) and not has("move_to"), "nearest within 25 hexes attacked: garrison cqi 325")
	drain()

	setup({ verb = "take", region = "rom_baetica_baeturia", army = 62, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 62, 140, 288, true, false, false), 8) }
	F.rom_turdetani = { force(char("rom_turdetani", 325, 85, 304, false, true), 4), force(char("rom_turdetani", 331, 108, 291, false, false), 3) }
	seat_end(); phase(); answer(134, 291, "land_ashore", 62, "sea4/land58")
	fire("TimeTrigger", tctx(pop()))
	check(move_by(62, 134, 291) and not has("attack"), "nearest force 26 hexes away: move_to(134,291), no attack()")
	check(string.find(readlog(), "LAND_STEP t=3 fac=rom_carthage cqi=62 method=move_to branch=c_move_to", 1, true) ~= nil, "branch c_move_to is logged")
	drain()
end

do
	setup({ verb = "take", region = "rom_baetica_baeturia", army = 60, turns = 1 })
	REACH = true
	F.rom_turdetani = { force(char("rom_turdetani", 325, 85, 304, false, true), 15) }
	F.rom_carthage = { force(char("rom_carthage", 60, 95, 305, true, false), 4), force(char("rom_carthage", 61, 96, 305, true, false), 9) }
	seat_end(); phase(); drain()
	check(not has("attack") and not has("move_to"), "4-unit army named against 15: no order, no substitute")
	check(has_news("rom_carthage", "order_no_move:rom_baetica_baeturia:army_weak"), "the ruler is told army_weak")
end

do
	setup({ verb = "take", region = "rom_baetica_baeturia", army = 70, turns = 1 })
	REACH = true
	F.rom_carthage = { force(char("rom_carthage", 70, 99, 305, true, false), 8), force(char("rom_carthage", 71, 100, 305, true, false), 8) }
	seat_end(); phase(); drain()
	cturn_end()
	turn = 4; calls = {}; timers = {}
	seat_end(); phase(); drain()
	check(string.find(readlog(), "AIM_CLEARED t=3 fac=rom_carthage aim=rom_baetica_baeturia army=70 why=no_effect", 1, true) ~= nil, "turn 3: held order of army 70 moved nothing, aim ended")
	check(not attack_by(70) and not attack_by(71) and has_news("rom_carthage", "order_no_move:rom_baetica_baeturia:no_effect"),
		"turn 4: army 70 not ordered again, cqi 71 not used")
end

do
	setup({ verb = "take", region = "rom_baetica_baeturia", army = 52, turns = 3 })
	REACH = false
	F.rom_carthage = { force(char("rom_carthage", 52, 160, 290, true, false, false), 8) }
	seat_end(); phase(); answer(154, 290, "sea", 40, "sea40")
	fire("TimeTrigger", tctx(pop()))
	F.rom_carthage = { force(char("rom_carthage", 52, 154, 290, true, false, false), 8) }
	drain()
	check(string.find(readlog(), "CROSSING t=3 fac=rom_carthage cqi=52 step=sea .* outcome=at_sea") ~= nil, "turn 3: army 52 ends the hop at sea")
	cturn_end()
	turn = 4; calls = {}; timers = {}
	seat_end(); phase()
	T = { rom_carthage = { rom_turdetani = {} } }
	drain()
	local lg = readlog()
	check(string.find(lg, "NOWAR_AT_GO t=4 fac=rom_carthage", 1, true) ~= nil, "turn 4: peace before the order goes out: NOWAR_AT_GO")
	check(string.find(lg, "CROSSING t=4 fac=rom_carthage cqi=52 aim=rom_baetica_baeturia outcome=abandoned at_sea_since=t3 why=not_at_war", 1, true) ~= nil,
		"turn 4: the crossing ends the same turn as abandoned, why=not_at_war")
	check(has_news("rom_carthage", "crossing_failed:rom_baetica_baeturia:"), "the ruler is told crossing_failed")
	cturn_end()
	turn = 5; calls = {}; timers = {}
	local n4 = select(2, string.gsub(readlog(), "outcome=abandoned", ""))
	seat_end(); phase(); drain()
	check(select(2, string.gsub(readlog(), "outcome=abandoned", "")) == n4, "turn 5: no second abandoned line")
end

check(string.find(readlog(), "ERROR", 1, true) == nil, "no handler errors")
print((fails == 0 and "test_attack_orders PASS" or "test_attack_orders FAIL") .. " (" .. passes .. " pass, " .. fails .. " fail)")
os.exit(fails == 0 and 0 or 1)
