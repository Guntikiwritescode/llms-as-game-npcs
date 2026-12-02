-- Map dump and probes.
-- Switch files in game_io: attack_probe.txt, sea_probe.txt.
-- keeps the last line of the file before this one from being read as a call
do end
(function()
local function game_io_dir(default)
	local d = nil
	pcall(function() d = os.getenv("TW_GAME_IO") end)
	if type(d) == "string" and d ~= "" then
		if string.sub(d, -1) ~= "/" then d = d .. "/" end
		return d
	end
	return default
end
local P = { dir = game_io_dir("@GAME_IO@"), out = nil, seq = 0, done = false }
local BB = {}
BB.build_id = "BUILD_ID_PLACEHOLDER"
P.keys = { "rom_rome", "rom_carthage", "rom_macedon" }
local function rulers_read(dir)
	local list = nil
	pcall(function()
		local f = io.open(dir .. "rulers_on.txt", "r")
		if not f then return end
		local seen = {}
		for l in f:lines() do
			local k = string.match(l, "^%s*([%w_]+)%s*$")
			if k and not seen[k] then seen[k] = true; list = list or {}; list[#list + 1] = k end
		end
		f:close()
	end)
	return list
end
P.keys_file = rulers_read(P.dir)
if P.keys_file then P.keys = P.keys_file end
P.seat = "rom_rome"
pcall(function() local f = io.open(P.dir .. "seat.txt", "r"); if f then P.seat = string.match(f:read("*l") or "", "^%s*([%w_]+)%s*$") or P.seat; f:close() end end)
pcall(function() local f = io.open(P.dir .. "probe.log", "a"); if f then P.out = f end end)
local function log(msg)
	P.seq = P.seq + 1
	local t = "?"
	pcall(function() t = os.date("%H:%M:%S") end)
	if P.out then pcall(function() P.out:write("WORLD " .. P.seq .. " " .. t .. " " .. tostring(msg) .. "\n"); P.out:flush() end) end
end
local function exists(name)
	local hit = false
	pcall(function() local f = io.open(P.dir .. name, "r"); if f then hit = true; f:close() end end)
	return hit
end
local function g(fn)
	local ok, v = pcall(fn)
	if ok and v ~= nil then return tostring(v) end
	return "none"
end
local function world() return scripting.game_interface:model():world() end

local function dump_regions()
	local n, nosett = 0, 0
	local list = world():region_manager():region_list()
	for i = 0, list:num_items() - 1 do
		local r = list:item_at(i)
		local key = g(function() return r:name() end)
		local owner = g(function() return r:owning_faction():name() end)
		local s = nil
		pcall(function() s = r:settlement() end)
		local lx, ly, dx, dy = "none", "none", "none", "none"
		if s then
			lx = g(function() return s:logical_position_x() end); ly = g(function() return s:logical_position_y() end)
			dx = g(function() return s:display_position_x() end); dy = g(function() return s:display_position_y() end)
		end
		if lx == "none" then nosett = nosett + 1 end
		n = n + 1
		log("REGION key=" .. key .. " owner=" .. owner .. " lx=" .. lx .. " ly=" .. ly .. " dx=" .. dx .. " dy=" .. dy)
	end
	return n, nosett
end
local function dump_people()
	local nl, na = 0, 0
	for _, fk in ipairs(P.keys) do
		local f = nil
		pcall(function() f = world():faction_by_key(fk) end)
		if not f then log("LEADER faction=" .. fk .. " missing=faction") else
			local ok, ch = pcall(function() return f:faction_leader() end)
			if ok and ch then
				nl = nl + 1
				log("LEADER faction=" .. fk .. " cqi=" .. g(function() return ch:cqi() end) .. " forename=" .. g(function() return ch:get_forename() end)
					.. " surname=" .. g(function() local v = ch:get_surname(); if v == "" then return "none" end return v end)
					.. " lx=" .. g(function() return ch:logical_position_x() end) .. " ly=" .. g(function() return ch:logical_position_y() end)
					.. " dx=" .. g(function() return ch:display_position_x() end) .. " dy=" .. g(function() return ch:display_position_y() end)
					.. " forename_len=" .. g(function() return #ch:get_forename() end) .. " surname_len=" .. g(function() return #ch:get_surname() end)
					.. " surname_type=" .. g(function() return type(ch:get_surname()) end))
			else
				log("LEADER faction=" .. fk .. " missing=leader err=" .. tostring(ch))
			end
			local list = nil
			pcall(function() list = f:military_force_list() end)
			if list then
				for i = 0, list:num_items() - 1 do
					pcall(function()
						local mf = list:item_at(i)
						if not mf:is_army() or not mf:has_general() then return end
						local c = mf:general_character()
						na = na + 1
						log("ARMY faction=" .. fk .. " cqi=" .. g(function() return c:cqi() end) .. " forename=" .. g(function() return c:get_forename() end)
							.. " surname=" .. g(function() local v = c:get_surname(); if v == "" then return "none" end return v end)
							.. " lx=" .. g(function() return c:logical_position_x() end) .. " ly=" .. g(function() return c:logical_position_y() end)
							.. " dx=" .. g(function() return c:display_position_x() end) .. " dy=" .. g(function() return c:display_position_y() end)
							.. " units=" .. g(function() return mf:unit_list():num_items() end)
							.. " general=" .. g(function() return c:character_type("general") end)
							.. " in_settlement=" .. g(function() return c:in_settlement() end))
					end)
				end
			end
		end
	end
	return nl, na
end
local function run()
	if P.done or exists("world_dump_done.txt") then log("SKIP world dump already done"); return end
	P.done = true
	local t = g(function() return scripting.game_interface:model():turn_number() end)
	log("START world dump turn=" .. t .. " build_id=" .. BB.build_id)
	local ok, a, b = pcall(dump_regions)
	if not ok then log("ERROR regions: " .. tostring(a)); a, b = 0, 0 end
	local ok2, nl, na = pcall(dump_people)
	if not ok2 then log("ERROR people: " .. tostring(nl)); nl, na = 0, 0 end
		log("DONE regions=" .. a .. " without_settlement=" .. b .. " leaders=" .. nl .. " armies=" .. na)
	pcall(function() local f = io.open(P.dir .. "world_dump_done.txt", "w"); if f then f:write("done\n"); f:close() end end)
end
local ok, err = pcall(function()
	scripting.AddEventCallBack("FactionTurnStart", function(context)
		local ok2, err2 = pcall(function()
			local n = context:faction():name()
			local go = (n == "rom_rome")
			if P.keys_file then
				go = (n == P.seat)
				for _, k in ipairs(P.keys) do if k == n then go = true end end
			end
			if go then run() end
		end)
		if not ok2 then log("ERROR FactionTurnStart handler: " .. tostring(err2)) end
	end)
end)
log("world dump loaded build_id=" .. BB.build_id .. " listen FactionTurnStart: " .. (ok and "ok" or tostring(err)))
end)()

do end
(function()
local function game_io_dir(default)
	local d = nil
	pcall(function() d = os.getenv("TW_GAME_IO") end)
	if type(d) == "string" and d ~= "" then
		if string.sub(d, -1) ~= "/" then d = d .. "/" end
		return d
	end
	return default
end
local P = { dir = game_io_dir("@GAME_IO@"), out = nil, seq = 0 }
local BB = {}
BB.build_id = "BUILD_ID_PLACEHOLDER"
P.rome = "rom_rome"
P.rulers = { rom_rome = true, rom_carthage = true, rom_macedon = true }
local function rulers_read(dir)
	local list = nil
	pcall(function()
		local f = io.open(dir .. "rulers_on.txt", "r")
		if not f then return end
		local seen = {}
		for l in f:lines() do
			local k = string.match(l, "^%s*([%w_]+)%s*$")
			if k and not seen[k] then seen[k] = true; list = list or {}; list[#list + 1] = k end
		end
		f:close()
	end)
	return list
end
do local l = rulers_read(P.dir); if l then P.rulers_list = l; P.rulers = {}; for _, k in ipairs(l) do P.rulers[k] = true end end end
P.turn, P.side = "?", nil
P.cfg = nil
P.st = { stage = "0", enemy = "", ecqi = "", created_turn = "", attempt = "0", battle = "0", saved_turn = "0", rome_cqi = "", rx = "", ry = "", froze = "0" }
P.panel_open = {}
P.n_panel, P.n_evt = 0, 0
P.cap = 400

pcall(function()
	local f = io.open(P.dir .. "probe.log", "a")
	if f then P.out = f end
end)
local function sod()
	local v = 0
	pcall(function() local t = os.date("*t"); v = t.hour * 3600 + t.min * 60 + t.sec end)
	return v
end
local function log(msg)
	P.seq = P.seq + 1
	local t = "?"
	pcall(function() t = os.date("%H:%M:%S") end)
	if P.out then pcall(function() P.out:write("ATTACK " .. P.seq .. " " .. t .. " " .. tostring(msg) .. "\n"); P.out:flush() end) end
end
local function try(fn)
	local ok, v = pcall(fn)
	if ok then return tostring(v) end
	return "ERR:" .. tostring(v)
end
local function on(event, fn)
	local ok, err = pcall(function()
		scripting.AddEventCallBack(event, function(context)
			local ok2, err2 = pcall(fn, context)
			if not ok2 then log("ERROR " .. event .. " handler: " .. tostring(err2)) end
		end)
	end)
	log("listen " .. event .. ": " .. (ok and "ok" or ("failed: " .. tostring(err))))
end
local function arm(id, secs)
	local ok, err = pcall(function() scripting.game_interface:add_time_trigger(id, secs) end)
	if not ok then log("ERROR arm " .. id .. ": " .. tostring(err)) end
	return ok
end

local function kv_read(name)
	local f = nil
	pcall(function() f = io.open(P.dir .. name, "r") end)
	if not f then return nil end
	local t = {}
	for l in f:lines() do
		local k, v = string.match(l, "^%s*([%w_]+)%s*=%s*(.-)%s*$")
		if k then t[k] = v end
	end
	f:close()
	return t
end
local function state_save()
	local keys = { "stage", "enemy", "ecqi", "created_turn", "attempt", "battle", "saved_turn", "rome_cqi", "rx", "ry", "froze" }
	pcall(function()
		local f = io.open(P.dir .. "attack_probe_state.txt", "w")
		if f then
			for _, k in ipairs(keys) do f:write(k .. "=" .. tostring(P.st[k]) .. "\n") end
			f:close()
		end
	end)
end
local function state_load()
	local t = kv_read("attack_probe_state.txt")
	if t then
		for k, v in pairs(t) do P.st[k] = v end
		log("STATE restored from attack_probe_state.txt: stage=" .. P.st.stage .. " enemy=" .. P.st.enemy .. " ecqi=" .. P.st.ecqi .. " attempt=" .. P.st.attempt .. " battle=" .. P.st.battle .. " saved_turn=" .. P.st.saved_turn)
	end
end
local function refuse(msg) if P.last_refusal ~= msg then P.last_refusal = msg; log(msg) end end
local function cfg_load()
	local t = kv_read("attack_probe.txt")
	if not t then P.cfg = nil; return end
	P.cfg = {
		turn = tonumber(t.turn) or 3, faction = t.faction or "rom_etruscan", case = t.case or "weak", units = tonumber(t.units) or 2,
		order_from = tonumber(t.order_from) or 2, max_attempts = tonumber(t.max_attempts) or 3, peace = (t.peace ~= "0"),
		save_turn = tonumber(t.save_turn) or 6,
	}
	if P.rulers[P.cfg.faction] then refuse("CONFIG refused: faction " .. P.cfg.faction .. " is a ruler seat; the enemy must be a computer faction"); P.cfg.refused = true end
end

local function world() return scripting.game_interface:model():world() end
local function armies(key)
	local out = {}
	pcall(function()
		local list = world():faction_by_key(key):military_force_list()
		for i = 0, list:num_items() - 1 do
			local ok, info = pcall(function()
				local mf = list:item_at(i)
				if not mf:is_army() or not mf:has_general() then return nil end
				local ch = mf:general_character()
				local fn, sn = nil, nil
				pcall(function() fn = ch:get_forename(); sn = ch:get_surname() end)
				local gen, ins = false, false
				pcall(function() gen = (ch:character_type("general") == true) end)
				pcall(function() ins = (ch:in_settlement() == true) end)
				local keys = {}
				local ul = mf:unit_list()
				for j = 0, ul:num_items() - 1 do
					local k = nil
					pcall(function() k = ul:item_at(j):unit_key() end)
					if k then keys[#keys + 1] = k end
				end
				return { cqi = ch:cqi(), x = ch:logical_position_x(), y = ch:logical_position_y(), units = ul:num_items(), keys = keys, gen = gen, ins = ins, fn = fn, sn = sn }
			end)
			if ok and info then out[#out + 1] = info end
		end
	end)
	return out
end
local function digits(k)
	if k == nil then return nil end
	k = tostring(k)
	if k == "" then return nil end
	return string.match(k, "(%d+)$") or k
end
local function lookup(key, a)
	local fn, sn = digits(a.fn), digits(a.sn)
	if not fn then return "faction:" .. key .. ",x:" .. tostring(a.x) .. ",y:" .. tostring(a.y) end
	local s = "faction:" .. key .. ",forename:" .. fn
	if sn then s = s .. ",surname:" .. sn end
	return s
end
local function dist(x1, y1, x2, y2) return math.floor(math.sqrt((x1 - x2) ^ 2 + (y1 - y2) ^ 2) + 0.5) end
local function by_cqi(key, cqi)
	for _, a in ipairs(armies(key)) do if tostring(a.cqi) == tostring(cqi) then return a end end
	return nil
end

local function rome_army()
	local best = nil
	for _, a in ipairs(armies(P.rome)) do
		if a.gen then
			if not best then best = a
			elseif best.ins and not a.ins then best = a
			elseif best.ins == a.ins and a.units > best.units then best = a end
		end
	end
	return best
end

local function at_war_with(me, other)
	local r = "?"
	pcall(function()
		local td = world():faction_by_key(me):treaty_details()
		r = "false"
		local e = td[other]
		if type(e) == "table" then for _, x in pairs(e) do if x == "current_treaty_at_war" then r = "true" end end end
	end)
	return r
end

local function sample(where)
	local e = by_cqi(P.st.enemy, P.st.ecqi)
	local r = by_cqi(P.rome, P.st.rome_cqi)
	local d = "?"
	if e and r then d = dist(e.x, e.y, r.x, r.y) end
	log("SAMPLE where=" .. where .. " turn=" .. tostring(P.turn) .. " enemy_cqi=" .. P.st.ecqi .. " enemy_at=" .. (e and (e.x .. "," .. e.y) or "gone") .. " enemy_units=" .. (e and e.units or "?")
		.. " rome_cqi=" .. P.st.rome_cqi .. " rome_at=" .. (r and (r.x .. "," .. r.y) or "gone") .. " rome_units=" .. (r and r.units or "?") .. " dist=" .. tostring(d)
		.. " at_war=" .. at_war_with(P.rome, P.st.enemy))
end

local function cleanup(why)
	local gi = scripting.game_interface
	if P.cfg and P.cfg.peace and P.st.enemy ~= "" then
		local ok, res = pcall(function() return gi:force_make_peace(P.rome, P.st.enemy) end)
		log("CLEANUP peace with " .. P.st.enemy .. " (" .. why .. "): ok=" .. tostring(ok) .. " " .. tostring(res) .. " at_war_now=" .. at_war_with(P.rome, P.st.enemy))
	end
	if P.st.froze == "1" then
		local ok = pcall(function() gi:enable_movement_for_faction(P.st.enemy) end)
		P.st.froze = "0"
		log("CLEANUP enemy moves back on: ok=" .. tostring(ok))
	end
	P.st.stage = "3"
	state_save()
	log("DONE attack test (" .. why .. ") battle=" .. P.st.battle .. " attempts=" .. P.st.attempt)
end

local OFFSETS = { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 2, 2 }, { -2, -2 }, { 3, 0 }, { 0, 3 } }
local function create_enemy()
	local gi = scripting.game_interface
	local cfg = P.cfg
	local ra = rome_army()
	if not ra then log("NO_ROME_ARMY"); P.st.stage = "3"; state_save(); return end
	log("ROME_ARMY cqi=" .. ra.cqi .. " at " .. ra.x .. "," .. ra.y .. " units=" .. ra.units .. " in_city=" .. tostring(ra.ins))
	local enemy = cfg.faction

	local keys = {}
	for _, a in ipairs(armies(enemy)) do for _, k in ipairs(a.keys) do keys[#keys + 1] = k end end
	local src = "enemy's own army"
	if #keys == 0 then keys = ra.keys; src = "Rome's army (the enemy has none)" end
	if #keys == 0 then log("CREATE_FAILED: no unit keys readable"); P.st.stage = "3"; state_save(); return end
	local n = cfg.units
	if cfg.case == "strong" then n = math.min(20, math.ceil(ra.units * 1.5)) end
	local list = {}
	for i = 1, n do list[i] = keys[((i - 1) % #keys) + 1] end
	local ulist = table.concat(list, ",")
	local home = nil
	pcall(function() home = world():faction_by_key(enemy):region_list():item_at(0):name() end)
	if not home then pcall(function() home = world():faction_by_key(P.rome):region_list():item_at(0):name() end) end
	log("CREATE plan: case=" .. cfg.case .. " enemy=" .. enemy .. " units=" .. n .. " (from " .. src .. ") rome_units=" .. ra.units .. " home_region=" .. tostring(home) .. " list=" .. ulist)
	if not home then log("CREATE_FAILED: no home region"); P.st.stage = "3"; state_save(); return end

	log("WAR before: at_war=" .. at_war_with(P.rome, enemy))
	local o1 = pcall(function() gi:force_diplomacy(enemy, P.rome, "war", true, true) end)
	local o2 = pcall(function() gi:force_diplomacy(P.rome, enemy, "war", true, true) end)
	local o3, e3 = pcall(function() gi:force_declare_war(enemy, P.rome) end)
	log("WAR calls: force_diplomacy ok=" .. tostring(o1) .. "," .. tostring(o2) .. " force_declare_war ok=" .. tostring(o3) .. (o3 and "" or (" " .. tostring(e3))) .. " | after: at_war=" .. at_war_with(P.rome, enemy))
	local before = {}
	for _, a in ipairs(armies(enemy)) do before[tostring(a.cqi)] = true end
	local made = nil
	local fails = 0
	for i, off in ipairs(OFFSETS) do
		local x, y = ra.x + off[1], ra.y + off[2]
		local ok, err = pcall(function() gi:create_force(enemy, ulist, home, x, y, "attack_enemy_" .. i, true) end)
		local new = nil
		for _, a in ipairs(armies(enemy)) do if not before[tostring(a.cqi)] then new = a end end
		log("CREATE try " .. i .. " at " .. x .. "," .. y .. ": call ok=" .. tostring(ok) .. (ok and "" or (" " .. tostring(err))) .. " new_force=" .. (new and ("cqi=" .. new.cqi .. " at " .. new.x .. "," .. new.y .. " units=" .. new.units .. " gen=" .. tostring(new.gen)) or "none"))
		if new then made = new; break end
		if not ok then fails = fails + 1; if fails >= 2 then break end end
	end
	if not made then
		log("CREATE_FAILED: no enemy force appeared")
		P.st.enemy = enemy
		cleanup("create failed")
		return
	end
	P.st.enemy, P.st.ecqi, P.st.created_turn, P.st.attempt, P.st.stage = enemy, tostring(made.cqi), tostring(P.turn), "0", "1"
	P.st.rome_cqi, P.st.rx, P.st.ry = tostring(ra.cqi), tostring(ra.x), tostring(ra.y)
	state_save()
	log("CREATED enemy force cqi=" .. made.cqi .. " at " .. made.x .. "," .. made.y .. " dist_to_rome=" .. dist(made.x, made.y, ra.x, ra.y) .. " turn=" .. tostring(P.turn))
end

local function rome_step(turn)
	local cfg = P.cfg
	if not cfg or cfg.refused then return end
	local gi = scripting.game_interface
	local st = P.st
	if cfg.save_turn and cfg.save_turn > 0 and tonumber(turn) == cfg.save_turn and st.saved_turn ~= tostring(turn) then
		st.saved_turn = tostring(turn)
		state_save()
		local ok, err = pcall(function() gi:autosave_at_next_opportunity() end)
		log("SAVE autosave requested turn=" .. tostring(turn) .. " ok=" .. tostring(ok) .. (ok and "" or (" " .. tostring(err))))
	end
	if st.stage == "0" and tonumber(turn) and tonumber(turn) >= cfg.turn and tonumber(turn) >= 2 then
		create_enemy()
	elseif st.stage == "1" then
		sample("rome_turn_start")
		if st.battle == "1" or tonumber(st.attempt) >= cfg.max_attempts then

			local e, r = by_cqi(st.enemy, st.ecqi), by_cqi(P.rome, st.rome_cqi)
			log("AFTER battle=" .. st.battle .. " enemy_force=" .. (e and "alive" or "gone") .. " rome_force=" .. (r and "alive" or "gone"))
			cleanup(st.battle == "1" and "battle seen" or "no battle in " .. st.attempt .. " enemy turns")
		end
	end
end

on("FactionTurnStart", function(context)
	local f = context:faction()
	local name = f:name()
	P.turn = try(function() return f:model():turn_number() end)
	P.side = name
	if name == P.rome then
		log("ROME_TURN turn=" .. tostring(P.turn))
		if P.cfg == nil then cfg_load() end
		if P.cfg and not P.cfg.refused then arm("attack_rome_" .. tostring(P.turn), 12) end
	elseif P.cfg and name == P.st.enemy and P.st.stage == "1" then
		P.st.attempt = tostring((tonumber(P.st.attempt) or 0) + 1)
		state_save()
		sample("enemy_turn_start attempt=" .. P.st.attempt)
	end
end)
on("FactionBeginTurnPhaseNormal", function(context)
	local name = context:faction():name()
	if not (P.cfg and name == P.st.enemy and P.st.stage == "1") then return end
	local gi = scripting.game_interface
	local attempt = tonumber(P.st.attempt) or 0
	if P.st.battle == "1" or attempt < P.cfg.order_from then
		log("ENEMY_TURN attempt=" .. attempt .. ": no order (the AI alone)" .. (P.st.battle == "1" and ", battle already seen" or ""))
		sample("enemy_phase attempt=" .. attempt)
		return
	end
	local e, r = by_cqi(name, P.st.ecqi), by_cqi(P.rome, P.st.rome_cqi)
	if not e or not r then log("ENEMY_TURN attempt=" .. attempt .. ": cannot order (enemy " .. tostring(e ~= nil) .. ", rome " .. tostring(r ~= nil) .. ")"); return end
	local s = lookup(name, e)
	local ok0, e0 = pcall(function() gi:disable_movement_for_faction(name) end)
	P.st.froze = "1"
	state_save()
	local ok1, e1 = pcall(function() gi:enable_movement_for_character(s) end)
	local ok2, e2 = pcall(function() gi:move_to(s, r.x, r.y, true) end)
	log("ENEMY_ORDER attempt=" .. attempt .. " cqi=" .. e.cqi .. " at " .. e.x .. "," .. e.y .. " -> Rome tile " .. r.x .. "," .. r.y .. " lookup=" .. s .. " faction_off ok=" .. tostring(ok0)
		.. " enable ok=" .. tostring(ok1) .. " move ok=" .. tostring(ok2) .. ((ok2 == false) and (" " .. tostring(e2)) or ""))
	sample("enemy_phase attempt=" .. attempt)
end)
on("FactionTurnEnd", function(context)
	local name = context:faction():name()
	if P.side == name then P.side = nil end
	if not (P.cfg and name == P.st.enemy and P.st.stage == "1") then return end
	sample("enemy_turn_end")
	if P.st.froze == "1" then
		local ok = pcall(function() scripting.game_interface:enable_movement_for_faction(name) end)
		P.st.froze = "0"
		state_save()
		log("ENEMY moves back on: ok=" .. tostring(ok))
	end
end)

on("PanelOpenedCampaign", function(context)
	local panel = tostring(context.string)
	P.panel_open[panel] = sod()
	P.n_panel = P.n_panel + 1
	if P.cfg and P.n_panel <= P.cap then log("PANEL open " .. panel .. " sod=" .. sod() .. " turn=" .. tostring(P.turn) .. " side=" .. tostring(P.side or "none")) end
end)
on("PanelClosedCampaign", function(context)
	local panel = tostring(context.string)
	local t0 = P.panel_open[panel]
	P.panel_open[panel] = nil
	P.n_panel = P.n_panel + 1
	if P.cfg and P.n_panel <= P.cap then log("PANEL close " .. panel .. " sod=" .. sod() .. " open_for=" .. (t0 and tostring((sod() - t0) % 86400) or "?") .. " turn=" .. tostring(P.turn) .. " side=" .. tostring(P.side or "none")) end
end)
on("PendingBattle", function(context)
	local pb = context:pending_battle()
	local bt = try(function() return pb:battle_type() end)
	local att = try(function() if pb:has_attacker() then return pb:attacker():faction():name() end return "none" end)
	local def = try(function() if pb:has_defender() then return pb:defender():faction():name() end return "none" end)
	local cg = try(function() return pb:has_contested_garrison() end)
	log("PENDING_BATTLE type=" .. bt .. " attacker=" .. att .. " defender=" .. def .. " contested_garrison=" .. cg .. " sod=" .. sod() .. " turn=" .. tostring(P.turn) .. " side=" .. tostring(P.side or "none"))
	if P.cfg and P.st.stage == "1" and ((att == P.rome and def == P.st.enemy) or (def == P.rome and att == P.st.enemy)) then
		P.st.battle = "1"
		state_save()
		log("ENGINEERED_BATTLE seen: attacker=" .. att .. " defender=" .. def .. " in_enemy_turn=" .. tostring(P.side == P.st.enemy))
	end
end)
on("CharacterCompletedBattle", function(context)
	P.n_evt = P.n_evt + 1
	if P.n_evt > 60 then return end
	local c = context:character()
	local fk = try(function() return c:faction():name() end)
	local won = try(function() return c:won_battle() end)
	log("BATTLE_DONE faction=" .. fk .. " won=" .. won .. " turn=" .. tostring(P.turn))
end)
on("SavingGame", function(context) if P.cfg then log("EVT SavingGame turn=" .. tostring(P.turn)) end end)
on("LoadingGame", function(context) if P.cfg then log("EVT LoadingGame") end end)
on("FirstTickAfterWorldCreated", function(context)
	local t = try(function() return scripting.game_interface:model():turn_number() end)
	state_load()
	cfg_load()
	log("EVT FirstTickAfterWorldCreated turn=" .. t .. " stage=" .. P.st.stage)
end)
on("TimeTrigger", function(context)
	local s = context.string
	if type(s) == "string" and string.sub(s, 1, 12) == "attack_rome_" then
		local ok, err = pcall(rome_step, string.sub(s, 13))
		if not ok then log("ERROR rome_step: " .. tostring(err)) end
	end
end)

state_load()
cfg_load()
log("attack probe loaded build_id=" .. BB.build_id .. " " .. (P.cfg and ("cfg: turn=" .. P.cfg.turn .. " faction=" .. P.cfg.faction .. " case=" .. P.cfg.case .. " order_from=" .. P.cfg.order_from .. " max_attempts=" .. P.cfg.max_attempts .. " save_turn=" .. P.cfg.save_turn) or "no attack_probe.txt"))
end)()

do end
(function()
local function game_io_dir(default)
	local d = nil
	pcall(function() d = os.getenv("TW_GAME_IO") end)
	if type(d) == "string" and d ~= "" then
		if string.sub(d, -1) ~= "/" then d = d .. "/" end
		return d
	end
	return default
end
local P = { dir = game_io_dir("@GAME_IO@"), out = nil, seq = 0 }
local BB = {}
BB.build_id = "BUILD_ID_PLACEHOLDER"
P.rome = "rom_rome"
P.rulers = { rom_rome = true, rom_carthage = true, rom_macedon = true }
local function rulers_read(dir)
	local list = nil
	pcall(function()
		local f = io.open(dir .. "rulers_on.txt", "r")
		if not f then return end
		local seen = {}
		for l in f:lines() do
			local k = string.match(l, "^%s*([%w_]+)%s*$")
			if k and not seen[k] then seen[k] = true; list = list or {}; list[#list + 1] = k end
		end
		f:close()
	end)
	return list
end
do local l = rulers_read(P.dir); if l then P.rulers_list = l; P.rulers = {}; for _, k in ipairs(l) do P.rulers[k] = true end end end
P.turn, P.side, P.cfg = "?", nil, nil
P.st = { survey_done = "0", stage = "0", cqi = "", turns = "0", leg = "A", legturns = "0", froze = "0", halt = "0" }
pcall(function() local f = io.open(P.dir .. "probe.log", "a"); if f then P.out = f end end)
local function log(msg)
	P.seq = P.seq + 1
	local t = "?"
	pcall(function() t = os.date("%H:%M:%S") end)
	if P.out then pcall(function() P.out:write("SEA " .. P.seq .. " " .. t .. " " .. tostring(msg) .. "\n"); P.out:flush() end) end
end
local function g(fn)
	local ok, v = pcall(fn)
	if ok and v ~= nil then return tostring(v) end
	return "none"
end
local function rd(what, fn)
	local v = fn()
	local t = type(v)
	if v == nil then return "none" end
	if t == "string" or t == "number" or t == "boolean" then return tostring(v) end
	error("unexpected type " .. t .. " from " .. what, 0)
end
local function rdn(what, fn)
	local v = tonumber(rd(what, fn))
	if v == nil then error("not a number from " .. what, 0) end
	return v
end
local state_save
local function halt(where, err)
	if P.halted then return end
	P.halted = true
	P.st.halt = "1"
	log("ERROR " .. where .. ": " .. tostring(err))
	log("HALT sea probe makes no more game calls (state halt=1)")
	if state_save then pcall(state_save) end
end
local function on(event, fn)
	local ok, err = pcall(function()
		scripting.AddEventCallBack(event, function(context)
			if P.halted then return end
			local ok2, err2 = pcall(fn, context)
			if not ok2 then halt(event .. " handler", err2) end
		end)
	end)
	log("listen " .. event .. ": " .. (ok and "ok" or ("failed: " .. tostring(err))))
end
local function arm(id, secs)
	local ok, err = pcall(function() scripting.game_interface:add_time_trigger(id, secs) end)
	if not ok then log("ERROR arm " .. id .. ": " .. tostring(err)) end
end
local function kv_read(name)
	local f = nil
	pcall(function() f = io.open(P.dir .. name, "r") end)
	if not f then return nil end
	local t = {}
	for l in f:lines() do local k, v = string.match(l, "^%s*([%w_]+)%s*=%s*(.-)%s*$"); if k then t[k] = v end end
	f:close()
	return t
end
local KEYS = { "survey_done", "stage", "cqi", "turns", "leg", "legturns", "froze", "halt" }
function state_save()
	pcall(function()
		local f = io.open(P.dir .. "sea_probe_state.txt", "w")
		if f then for _, k in ipairs(KEYS) do f:write(k .. "=" .. tostring(P.st[k]) .. "\n") end f:close() end
	end)
end
local function state_load()
	local t = kv_read("sea_probe_state.txt")
	if t then for k, v in pairs(t) do P.st[k] = v end if P.st.halt == "1" then P.halted = true end log("STATE restored: survey_done=" .. P.st.survey_done .. " stage=" .. P.st.stage .. " cqi=" .. P.st.cqi .. " turns=" .. P.st.turns .. " leg=" .. P.st.leg) end
end
local function refuse(msg) if P.last_refusal ~= msg then P.last_refusal = msg; log(msg) end end
local function cfg_load()
	local t = kv_read("sea_probe.txt")
	if not t then P.cfg = nil; return end
	local n = function(k) return tonumber(t[k]) end
	P.cfg = { mode = t.mode or "survey", survey_turn = n("survey_turn") or 2, faction = t.faction or "", ax = n("ax"), ay = n("ay"), bx = n("bx"), by = n("by"),
		sx = n("sx"), sy = n("sy"), route = t.route or "1b", turn = n("turn") or 7, units = n("units") or 2, replenish = (t.replenish == "1") }
	P.cfg.max_turns = n("max_turns") or ((P.cfg.route == "2leg") and 5 or 3)
	P.cfg.cross = (P.cfg.mode == "cross" or P.cfg.mode == "both")
	P.cfg.survey = (P.cfg.mode == "survey" or P.cfg.mode == "both")
	if P.cfg.cross then
		if P.rulers[P.cfg.faction] or P.cfg.faction == "" then refuse("CONFIG refused: faction '" .. P.cfg.faction .. "' must be a computer faction other than the three ruler seats"); P.cfg.cross = false end
		if not (P.cfg.ax and P.cfg.ay and P.cfg.bx and P.cfg.by) then refuse("CONFIG refused: ax ay bx by (logical tiles) are required for the crossing"); P.cfg.cross = false end
		if P.cfg.route == "2leg" and not (P.cfg.sx and P.cfg.sy) then refuse("CONFIG refused: route=2leg needs sx sy"); P.cfg.cross = false end
	end
end
local function world() return scripting.game_interface:model():world() end
local function dist(x1, y1, x2, y2) return math.floor(math.sqrt((x1 - x2) ^ 2 + (y1 - y2) ^ 2) * 10 + 0.5) / 10 end

local function force_line(kind, fk, mf, ch)
	local hr = rd("has_region", function() return ch:has_region() end)
	local reg = "none"
	if hr == "true" then reg = rd("region:name", function() return ch:region():name() end) end
	log(kind .. " faction=" .. fk .. " cqi=" .. rd("cqi", function() return ch:cqi() end) .. " lx=" .. rd("logical_position_x", function() return ch:logical_position_x() end)
		.. " ly=" .. rd("logical_position_y", function() return ch:logical_position_y() end)
		.. " has_region=" .. hr .. " region=" .. reg .. " in_port=" .. rd("in_port", function() return ch:in_port() end)
		.. " in_settlement=" .. rd("in_settlement", function() return ch:in_settlement() end) .. " is_navy=" .. rd("is_navy", function() return mf:is_navy() end)
		.. " is_army=" .. rd("is_army", function() return mf:is_army() end)
		.. " units=" .. rd("unit_list:num_items", function() return mf:unit_list():num_items() end)
		.. " ap=" .. rd("action_points_remaining_percent", function() return ch:action_points_remaining_percent() end))
end
local function survey()
	local nreg, nsea, nnavy = 0, 0, 0
	local list = world():region_manager():region_list()
	local n = rdn("region_list:num_items", function() return list:num_items() end)
	for i = 0, n - 1 do
		local r = list:item_at(i)
		local key = rd("region:name", function() return r:name() end)
		local owner = rd("region:owning_faction:name", function() return r:owning_faction():name() end)
		local st = r:settlement()
		local lx = rd("settlement:logical_position_x", function() return st:logical_position_x() end)
		local ly = rd("settlement:logical_position_y", function() return st:logical_position_y() end)
		nreg = nreg + 1
		if string.find(key, "_sea_", 1, true) then nsea = nsea + 1 end
		log("SURVEY_REGION key=" .. key .. " owner=" .. owner .. " lx=" .. lx .. " ly=" .. ly)
	end
	local fl = world():faction_list()
	local nf = rdn("faction_list:num_items", function() return fl:num_items() end)
	for i = 0, nf - 1 do
		local f = fl:item_at(i)
		local fk = rd("faction:name", function() return f:name() end)
		local ml = f:military_force_list()
		local nm = rdn("military_force_list:num_items", function() return ml:num_items() end)
		for j = 0, nm - 1 do
			local mf = ml:item_at(j)
			if rd("is_navy", function() return mf:is_navy() end) == "true" and rd("has_general", function() return mf:has_general() end) == "true" then
				nnavy = nnavy + 1
				if nnavy <= 120 then force_line("SURVEY_NAVY", fk, mf, mf:general_character()) end
			end
		end
	end
	for _, fk in ipairs(P.rulers_list or { "rom_rome", "rom_carthage", "rom_macedon" }) do
		local ml = world():faction_by_key(fk):military_force_list()
		local nm = rdn("military_force_list:num_items", function() return ml:num_items() end)
		for j = 0, nm - 1 do
			local mf = ml:item_at(j)
			if rd("has_general", function() return mf:has_general() end) == "true" then force_line("SURVEY_RULER_FORCE", fk, mf, mf:general_character()) end
		end
	end
	log("SURVEY_DONE regions=" .. nreg .. " sea_keyed=" .. nsea .. " navies=" .. nnavy)
end

local function probe_force()
	local found = nil
	pcall(function()
		local ml = world():faction_by_key(P.cfg.faction):military_force_list()
		for j = 0, ml:num_items() - 1 do
			local mf = ml:item_at(j)
			if mf:has_general() then
				local ch = mf:general_character()
				if tostring(ch:cqi()) == P.st.cqi then found = { mf = mf, ch = ch } end
			end
		end
	end)
	return found
end
local function target()
	if P.cfg.route == "2leg" and P.st.leg == "A" then return P.cfg.sx, P.cfg.sy, "S" end
	return P.cfg.bx, P.cfg.by, "B"
end
local function sample(where)
	local pf = probe_force()
	if not pf then log("SAMPLE where=" .. where .. " turn=" .. tostring(P.turn) .. " cqi=" .. P.st.cqi .. " army_not_found"); return end
	local ch, mf = pf.ch, pf.mf
	local x, y = rdn("logical_position_x", function() return ch:logical_position_x() end), rdn("logical_position_y", function() return ch:logical_position_y() end)
	local hr = rd("has_region", function() return ch:has_region() end)
	local reg = "none"
	if hr == "true" then reg = rd("region:name", function() return ch:region():name() end) end
	local dS = (P.cfg.sx and P.cfg.sy) and tostring(dist(x, y, P.cfg.sx, P.cfg.sy)) or "none"
	log("SAMPLE where=" .. where .. " turn=" .. tostring(P.turn) .. " leg=" .. P.st.leg .. " cqi=" .. P.st.cqi .. " x=" .. x .. " y=" .. y .. " dA=" .. dist(x, y, P.cfg.ax, P.cfg.ay)
		.. " dB=" .. dist(x, y, P.cfg.bx, P.cfg.by) .. " dS=" .. dS .. " has_region=" .. hr .. " region=" .. reg
		.. " in_port=" .. rd("in_port", function() return ch:in_port() end) .. " in_settlement=" .. rd("in_settlement", function() return ch:in_settlement() end)
		.. " is_navy=" .. rd("is_navy", function() return mf:is_navy() end) .. " is_army=" .. rd("is_army", function() return mf:is_army() end)
		.. " units=" .. rd("unit_list:num_items", function() return mf:unit_list():num_items() end)
		.. " ap=" .. rd("action_points_remaining_percent", function() return ch:action_points_remaining_percent() end))
end
local function lookup_of(ch)
	local fn, sn = tostring(ch:get_forename() or ""), tostring(ch:get_surname() or "")
	fn = string.match(fn, "(%d+)$") or fn
	sn = string.match(sn, "(%d+)$") or sn
	if fn == "" then return "faction:" .. P.cfg.faction .. ",x:" .. ch:logical_position_x() .. ",y:" .. ch:logical_position_y() end
	local s = "faction:" .. P.cfg.faction .. ",forename:" .. fn
	if sn ~= "" then s = s .. ",surname:" .. sn end
	return s
end
local function order(why, freeze)
	local pf = probe_force()
	if not pf then log("ORDER " .. why .. ": probe army not found"); return end
	local gi = scripting.game_interface
	local tx, ty, which = target()
	local s = lookup_of(pf.ch)
	local ok0, ok1 = "skip", "skip"
	if freeze then
		ok0 = pcall(function() gi:disable_movement_for_faction(P.cfg.faction) end)
		P.st.froze = "1"; state_save()
		ok1 = pcall(function() gi:enable_movement_for_character(s) end)
	end
	local ok2, e2 = pcall(function() gi:move_to(s, tx, ty, true) end)
	log("ORDER " .. why .. " leg=" .. P.st.leg .. " target=" .. which .. " tile=" .. tx .. "," .. ty .. " lookup=" .. s .. " faction_off ok=" .. tostring(ok0) .. " enable ok=" .. tostring(ok1) .. " move ok=" .. tostring(ok2) .. ((ok2 == false) and (" " .. tostring(e2)) or ""))
	if P.cfg.replenish and not freeze then
		local ok3 = pcall(function() gi:replenish_action_points(s) end)
		log("ORDER replenish_action_points ok=" .. tostring(ok3))
	end
end
local OFFS = { { 0, 0 }, { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 } }
local function create_probe()
	local cfg, gi = P.cfg, scripting.game_interface
	local keys, home = {}, nil
	pcall(function()
		local ml = world():faction_by_key(cfg.faction):military_force_list()
		for j = 0, ml:num_items() - 1 do
			local ul = ml:item_at(j):unit_list()
			for k = 0, ul:num_items() - 1 do keys[#keys + 1] = ul:item_at(k):unit_key() end
		end
	end)
	pcall(function() home = world():faction_by_key(cfg.faction):region_list():item_at(0):name() end)
	if #keys == 0 or not home then log("CREATE_FAILED: faction " .. cfg.faction .. " has no readable unit keys (" .. #keys .. ") or home region (" .. tostring(home) .. ")"); P.st.stage = "3"; state_save(); return end
	local list = {}
	for i = 1, cfg.units do list[i] = keys[((i - 1) % #keys) + 1] end
	local before = {}
	pcall(function()
		local ml = world():faction_by_key(cfg.faction):military_force_list()
		for j = 0, ml:num_items() - 1 do if ml:item_at(j):has_general() then before[tostring(ml:item_at(j):general_character():cqi())] = true end end
	end)
	local fails = 0
	for i, o in ipairs(OFFS) do
		local x, y = cfg.ax + o[1], cfg.ay + o[2]
		local ok, err = pcall(function() gi:create_force(cfg.faction, table.concat(list, ","), home, x, y, "sea_probe_" .. i, true) end)
		local new = nil
		pcall(function()
			local ml = world():faction_by_key(cfg.faction):military_force_list()
			for j = 0, ml:num_items() - 1 do
				local mf = ml:item_at(j)
				if mf:has_general() and not before[tostring(mf:general_character():cqi())] then new = mf:general_character() end
			end
		end)
		log("CREATE try " .. i .. " at " .. x .. "," .. y .. ": call ok=" .. tostring(ok) .. (ok and "" or (" " .. tostring(err))) .. " new_force=" .. (new and ("cqi=" .. tostring(new:cqi())) or "none"))
		if new then P.st.cqi, P.st.stage, P.st.turns, P.st.leg, P.st.legturns = tostring(new:cqi()), "1", "0", "A", "0"; state_save(); log("CREATED probe army cqi=" .. P.st.cqi .. " faction=" .. cfg.faction .. " route=" .. cfg.route); return end
		if not ok then fails = fails + 1; if fails >= 2 then break end end
	end
	log("CREATE_FAILED: no probe army appeared; stage over")
	P.st.stage = "3"; state_save()
end
local function finish(why)
	if P.st.froze == "1" then
		local ok = pcall(function() scripting.game_interface:enable_movement_for_faction(P.cfg.faction) end)
		P.st.froze = "0"
		log("DONE crossing probe: moves back on ok=" .. tostring(ok))
	end
	P.st.stage = "3"; state_save()
	log("DONE crossing probe (" .. why .. ") turns=" .. P.st.turns .. " leg=" .. P.st.leg)
end

local function rome_step(turn)
	local cfg = P.cfg
	if not cfg then return end
	local t = tonumber(turn)
	if cfg.survey and P.st.survey_done ~= "1" and t and t >= cfg.survey_turn then
		P.st.survey_done = "1"; state_save()
		local ok, err = pcall(survey)
		if not ok then halt("survey", err); return end
	end
	if not cfg.cross or P.halted then return end
	if P.st.stage == "0" and t and t >= cfg.turn and (cfg.mode ~= "both" or P.st.survey_done == "1") then
		create_probe()
		if P.st.stage == "1" then sample("created"); order("rome_turn(plain)", false); arm("sea_sample_1", 2) end
	elseif P.st.stage == "1" then
		sample("rome_turn_start")
		order("rome_turn(plain)", false)
		arm("sea_sample_1", 2)
	end
end
local SAMPLES = 8
local function samp(n)
	if P.st.stage ~= "1" then return end
	sample("t+" .. (n * 2) .. "s")
	if n < SAMPLES then arm("sea_sample_" .. (n + 1), 2) end
end

on("FactionTurnStart", function(context)
	local f = context:faction()
	local name = f:name()
	P.turn = g(function() return f:model():turn_number() end)
	P.side = name
	if name == P.rome then
		cfg_load()
		log("ROME_TURN turn=" .. P.turn .. (P.cfg and "" or " (no sea_probe.txt: idle)"))
		if P.cfg then arm("sea_rome_" .. P.turn, 12) end
	end
end)
on("FactionBeginTurnPhaseNormal", function(context)
	if not (P.cfg and P.cfg.cross and P.st.stage == "1" and context:faction():name() == P.cfg.faction) then return end
	sample("faction_phase")
	order("faction_phase(freeze,enable)", true)
	arm("sea_sample_1", 2)
end)
on("FactionTurnEnd", function(context)
	local name = context:faction():name()
	if P.side == name then P.side = nil end
	if not (P.cfg and P.cfg.cross and P.st.stage == "1" and name == P.cfg.faction) then return end
	sample("faction_turn_end")
	if P.st.froze == "1" then
		local ok = pcall(function() scripting.game_interface:enable_movement_for_faction(name) end)
		P.st.froze = "0"
		log("moves back on: ok=" .. tostring(ok))
	end
	P.st.turns = tostring((tonumber(P.st.turns) or 0) + 1)
	P.st.legturns = tostring((tonumber(P.st.legturns) or 0) + 1)
	local pf = probe_force()
	if P.cfg.route == "2leg" and P.st.leg == "A" and pf then
		local d = dist(pf.ch:logical_position_x(), pf.ch:logical_position_y(), P.cfg.sx, P.cfg.sy)
		if d <= 1.5 or (tonumber(P.st.legturns) or 0) >= 2 then log("LEG switch to B (distance to the sea tile " .. d .. ", turns on leg A " .. P.st.legturns .. ")"); P.st.leg, P.st.legturns = "B", "0" end
	end
	state_save()
	if (tonumber(P.st.turns) or 0) >= P.cfg.max_turns then finish("max_turns") end
end)

on("FirstTickAfterWorldCreated", function(context)
	state_load(); cfg_load()
	log("EVT FirstTickAfterWorldCreated stage=" .. P.st.stage)
end)
on("TimeTrigger", function(context)
	local s = context.string
	if type(s) ~= "string" then return end
	if string.sub(s, 1, 9) == "sea_rome_" then
		local ok, err = pcall(rome_step, string.sub(s, 10))
		if not ok then halt("rome_step", err) end
	elseif string.sub(s, 1, 11) == "sea_sample_" then
		local ok, err = pcall(samp, tonumber(string.sub(s, 12)) or 1)
		if not ok then halt("samp", err) end
	end
end)
state_load()
cfg_load()
log("sea probe loaded build_id=" .. BB.build_id .. " " .. (P.cfg and ("cfg: mode=" .. P.cfg.mode .. " faction=" .. P.cfg.faction .. " route=" .. P.cfg.route) or "no sea_probe.txt: idle"))
end)()
