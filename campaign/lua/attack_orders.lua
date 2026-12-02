-- Attack orders: marches the army named by the bridge toward the target city, one step per turn, using the path helper.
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
local A = { dir = game_io_dir("@GAME_IO@"), out = nil, seq = 0 }
A.build_id = "ATTACK_ORDERS"

A.rulers = { rom_rome = true, rom_carthage = true, rom_macedon = true }
A.ordered = {}
A.turn = "?"
A.AT_AIM = 6
A.HOLD = true
A.DELAY = 2
A.STOP_SECS = 10
A.MAX_SECS = 20
A.BATTLE_SECS = 4
A.frozen = {}
A.side = "?"
A.n = 0
A.job = nil
A.STUCK_TURNS = 2
A.stuck = {}
A.prog = {}
A.crossing = {}
A.noeff = {}
A.STRONG = 2
A.STEP = 6
A.FREE_HEXES = 20
A.MAX_HEXES = 60
A.CAP_TURNS = 8
A.LAND_NEAR = 25
A.sea_kinds = { embark = true, sea = true, land_ashore = true }

A.watch = false
A.PATHD = true
A.OCC_R = 12
A.PATH_WAIT = 4
A.RESET = true
pcall(function() local f = io.open(A.dir .. "twprobe_watch_on.txt", "r"); if f then f:close(); A.watch = true end end)
local function watch(s)
	if not A.watch then return end
	pcall(function() local f = io.open(A.dir .. "twprobe_watch.txt", "w"); if f then f:write(s .. "\n"); f:close() end end)
end

pcall(function() local f = io.open(A.dir .. "atk.log", "a"); if f then A.out = f end end)
local function log(msg)
	A.seq = A.seq + 1
	local t = "?"
	pcall(function() t = os.date("%H:%M:%S") end)
	if A.out then pcall(function() A.out:write("ATK " .. A.seq .. " " .. t .. " " .. tostring(msg) .. "\n"); A.out:flush() end) end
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
local function armies(world, key)
	local out = {}
	pcall(function()
		local list = world:faction_by_key(key):military_force_list()
		for i = 0, list:num_items() - 1 do
			local ok, info = pcall(function()
				local mf = list:item_at(i)
				if not mf:is_army() or not mf:has_general() then return nil end
				local ch = mf:general_character()
				local gen, ins = false, false
				pcall(function() gen = (ch:character_type("general") == true) end)
				pcall(function() ins = (ch:in_settlement() == true) end)
				local reg = nil
				pcall(function() reg = (ch:has_region() == true) end)
				return { ch = ch, cqi = ch:cqi(), x = ch:logical_position_x(), y = ch:logical_position_y(), units = mf:unit_list():num_items(), gen = gen, ins = ins, atsea = (reg == false), reg = reg }
			end)
			if ok and info then out[#out + 1] = info end
		end
	end)
	return out
end
local function near_forces(world, x, y, r)
	local out = {}
	pcall(function()
		local fl = world:faction_list()
		for i = 0, fl:num_items() - 1 do
			pcall(function()
				local ml = fl:item_at(i):military_force_list()
				for k = 0, ml:num_items() - 1 do
					pcall(function()
						local mf = ml:item_at(k)
						if mf:has_general() then
							local ch = mf:general_character()
							local cx, cy = ch:logical_position_x(), ch:logical_position_y()
							if math.abs(cx - x) <= r and math.abs(cy - y) <= r then out[#out + 1] = cx .. "," .. cy end
						end
					end)
				end
			end)
		end
	end)
	return table.concat(out, ";")
end
local function path_request(j, world, ax, ay, tx, ty)
	local occ = near_forces(world, ax, ay, A.OCC_R)
	local load = "0"
	pcall(function() if TW and TW.BB and TW.BB.load_id then load = tostring(TW.BB.load_id) end end)
	local id = j.n .. "_" .. tostring(j.turn) .. "_" .. j.key .. "_" .. tostring(j.cqi) .. "_" .. load
	local line = "REQ " .. id .. " " .. j.key .. " " .. j.cqi .. " " .. ax .. " " .. ay .. " " .. tx .. " " .. ty .. " occ " .. (occ ~= "" and occ or "-")
	local ok = pcall(function() local f = io.open(A.dir .. "path_req.txt", "w"); f:write(line .. "\n"); f:close() end)
	j.req = id
	return ok
end
local function path_answer(j)
	local line = nil
	pcall(function() local f = io.open(A.dir .. "path_ans.txt", "r"); if f then line = f:read("*l"); f:close() end end)
	if not line then return nil, nil, nil, "no answer file" end
	local id, wx, wy, kind = string.match(line, "^ANS (%S+) (%S+) (%S+) (%S+)")
	if id ~= j.req then return nil, nil, nil, "answer is for " .. tostring(id) end
	wx, wy = tonumber(wx), tonumber(wy)
	if not wx or not wy then return nil, nil, nil, "none: " .. tostring(string.match(line, "why=(%S+)")) end
	return wx, wy, kind, string.match(line, "hexes=(%d+)") or "?", string.match(line, "legs=(%S+)") or ""
end
local function at_war(world, key, other)
	local yes = false
	pcall(function()
		local v = world:faction_by_key(key):treaty_details()[other]
		if type(v) == "table" then
			for _, x in pairs(v) do if x == "current_treaty_at_war" then yes = true end end
		end
	end)
	return yes
end
local function dist(x1, y1, x2, y2)
	local dx, dy = x1 - x2, y1 - y2
	if dx < 0 then dx = -dx end
	if dy < 0 then dy = -dy end
	return (dx > dy) and dx or dy
end
local function turns_of(hexes)
	local over = hexes - A.FREE_HEXES
	if over < 0 then over = 0 end
	return 1 + math.ceil(over / A.STEP)
end
local function turns_str(hexes)
	local n = tonumber(hexes)
	if n then return tostring(turns_of(n)) end
	return "?"
end
local function cqi_tile(world, key, cqi)
	for _, a in ipairs(armies(world, key)) do
		if a.cqi == cqi then return a.x .. "," .. a.y end
	end
	return "gone"
end

local function frozen_save()
	pcall(function()
		local ks = {}
		for k in pairs(A.frozen) do ks[#ks + 1] = k end
		table.sort(ks)
		local parts = {}
		for _, k in ipairs(ks) do parts[#parts + 1] = k .. ":" .. tostring(A.frozen[k]) end
		if TW and TW.ext_set then TW.ext_set("atk_frozen", (#parts > 0) and table.concat(parts, ";") or nil) end
	end)
end
local function frozen_restore(why)
	if A.frozen_restored then return end
	local v, loaded = nil, false
	pcall(function() if TW and TW.ext_get then loaded = (TW.ext_loaded == true); v = TW.ext_get("atk_frozen") end end)
	if not loaded then return end
	A.frozen_restored = true
	local n = 0
	for k, c in string.gmatch(tostring(v or ""), "([%w_]+):(%d+)") do
		if A.rulers[k] and not A.frozen[k] then A.frozen[k] = tonumber(c); n = n + 1; log("FROZEN_RESTORED fac=" .. k .. " cqi=" .. c .. " (" .. why .. ")") end
	end
	log("FROZEN_RESTORE " .. why .. ": " .. n .. " from game_state.txt")
end
local function release_army(key, why)
	local old = A.frozen[key]
	if not old then return end
	A.frozen[key] = nil
	frozen_save()
	log("UNFREEZE fac=" .. key .. " cqi=" .. old .. " why=" .. why .. " enable=" .. try(function() return scripting.game_interface:enable_movement_for_character("character_cqi:" .. tostring(old)) end))
end

local function file_aim(key, t1, t2)
	local aim, seen, army, nturns = nil, false, nil, nil
	for t = t1, t2 do
		local f = nil
		pcall(function() f = io.open(A.dir .. "orders_t" .. t .. ".txt", "r") end)
		if f then
			for l in f:lines() do
				local fac, verb, arg, rest = string.match(l, "^t%d+%s+(%S+)%s+(%S+)%s+(%S+)(.*)$")
				if fac == key then
					if verb == "march" or verb == "take" then
						aim, seen = arg, true
						army, nturns = tonumber(string.match(rest or "", "%sarmy=(%d+)")), tonumber(string.match(rest or "", "%sturns=(%d+)"))
					elseif verb == "hold" or verb == "guard" then aim, seen, army, nturns = nil, true, nil, nil end
				end
			end
			f:close()
		end
	end
	return aim, seen, army, nturns
end
local function block_aim(key)
	local fs = nil
	pcall(function() if TW and TW.BB and TW.BB.f then fs = TW.BB.f end end)
	if not fs then return nil, false end
	local live = nil
	pcall(function() if TW.aim_live then live = TW.aim_live end end)
	if live then
		local ok, r = pcall(live, key)
		if ok then return r, true end
	end
	local F = fs[key]
	local m = F and F.march
	if m and (m.verb == "march" or m.verb == "take") and m.region then return m.region, true end
	return nil, true
end
local function block_army(key)
	local m = nil
	pcall(function() m = TW.BB.f[key].march end)
	if m and (m.verb == "march" or m.verb == "take") and m.region then return m.army, m.turns end
	return nil, nil
end

local function aim_full(key, turn, after)
	local b, have = block_aim(key)
	if not have then
		local fa, _, fz, ft = file_aim(key, 1, turn)
		return fa, fz, ft
	end
	local ba, bt = nil, nil
	if b then ba, bt = block_army(key) end
	if after then return b, ba, bt end
	local fa, seen, fz, ft = file_aim(key, turn, turn)
	if seen then return fa, fz, ft end
	return b, ba, bt
end
local function stuck_for(key, a, region)
	if A.stuck[key] ~= nil and A.stuck[key][a.cqi] == region then return true end
	return A.noeff[key] ~= nil and A.noeff[key][a.cqi] == region .. "@" .. a.x .. "," .. a.y
end

A.pre = {}

A.war_ordered = function(key, owner, turn)
	local w = false
	pcall(function()
		local f = io.open(A.dir .. "orders_t" .. turn .. ".txt", "r")
		if not f then return end
		for l in f:lines() do
			local t, fac, verb, other = string.match(l, "^t(%d+)%s+(%S+)%s+(%S+)%s+(%S+)")
			if tonumber(t) == turn and fac == key and other == owner then
				if verb == "declare_war" then w = true elseif verb == "make_peace" then w = false end
			end
		end
		f:close()
	end)
	return w
end
A.seat = "rom_rome"
pcall(function() local f = io.open(A.dir .. "seat.txt", "r"); if f then local k = string.match(f:read("*l") or "", "^%s*([%w_]+)%s*$"); f:close(); if k then A.seat = k end end end)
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
A.rulers_file = rulers_read(A.dir)
if A.rulers_file then
	A.rulers = {}
	for _, k in ipairs(A.rulers_file) do if k ~= A.seat then A.rulers[k] = true end end
end
if A.rulers[A.seat] then
	A.rulers[A.seat] = nil
	log("SEAT " .. A.seat .. " is the player's seat: no attack orders for it")
end

local function prefreeze(context)
	local gi = scripting.game_interface
	local world = context:faction():model():world()
	local turn = -1
	pcall(function() turn = gi:model():turn_number() end)
	for key, _ in pairs(A.rulers) do
		local region, named = aim_full(key, turn, false)
		A.pre[key] = nil
		if not region then release_army(key, "no aim") end
		if region then
			local sx, sy, owner = nil, nil, "?"
			pcall(function()
				local reg = world:region_manager():region_by_key(region)
				local s = reg:settlement(); sx, sy = s:logical_position_x(), s:logical_position_y(); owner = reg:owning_faction():name()
			end)
			if not (sx and owner ~= key) then release_army(key, "aim is his own or unknown") end
			if sx and owner ~= key and not at_war(world, key, owner) then
				if A.war_ordered(key, owner, turn) then
					log("PREFREEZE_WAR_ORDERED t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " owner=" .. owner)
				else
					release_army(key, "not at war with " .. owner); sx = nil
				end
			end
			if sx and owner ~= key then
				local mine, att = armies(world, key), nil
				local prev = A.ordered[key]
				if named then
					local stuck_a = nil
					for _, a in ipairs(mine) do if a.cqi == named and a.gen then if stuck_for(key, a, region) then stuck_a = a else att = a end end end
					if stuck_a then log("PREFREEZE_NONE t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " army=" .. tostring(named) .. " had no effect from " .. stuck_a.x .. "," .. stuck_a.y .. " or was given back as stuck for this aim: not frozen")
					elseif not att then log("PREFREEZE_NONE t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " army=" .. tostring(named) .. " is gone or not a general's army: no other army is frozen") end
				else
					if prev and prev.region == region then for _, a in ipairs(mine) do if a.cqi == prev.cqi and a.gen and not stuck_for(key, a, region) and dist(a.x, a.y, sx, sy) <= A.MAX_HEXES then att = a end end end
					if not att then
						for _, a in ipairs(mine) do
							if a.gen and not stuck_for(key, a, region) then
								local d = dist(a.x, a.y, sx, sy)
								if d <= A.MAX_HEXES and (not att or d < att.dd) then att = a; att.dd = d end
							end
						end
					end
				end
				if not att then release_army(key, "no attacker") end
				if att and A.frozen[key] and A.frozen[key] ~= att.cqi then release_army(key, "new attacker " .. att.cqi) end
				if att then
					A.pre[key] = att.cqi
					A.frozen[key] = att.cqi
					frozen_save()
					log("PREFREEZE t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " cqi=" .. att.cqi .. "@" .. att.x .. "," .. att.y .. " units=" .. att.units .. " disable=" ..
						try(function() return gi:disable_movement_for_character("character_cqi:" .. tostring(att.cqi)) end))
				end
			end
		end
	end
end

local function aim_clear(key, turn, region, named, why)
	local cleared = false
	pcall(function() cleared = TW.march_clear(key, why) end)
	log("AIM_CLEARED t=" .. tostring(turn) .. " fac=" .. key .. " aim=" .. tostring(region) .. " army=" .. tostring(named) .. " why=" .. why .. " cleared=" .. tostring(cleared))
end
local function order_turn_body(context)
	local key = context:faction():name()
	if not A.rulers[key] then return end
	local gi = scripting.game_interface
	local turn = -1
	pcall(function() turn = gi:model():turn_number() end)
	A.turn = turn
	local world = context:faction():model():world()
	local region, named, nturns = aim_full(key, turn, true)
	if not region then log("NOAIM t=" .. turn .. " fac=" .. key); A.ordered[key] = nil; release_army(key, "no order this turn"); return end
	local sx, sy, owner = nil, nil, "?"
	pcall(function()
		local reg = world:region_manager():region_by_key(region)
		local s = reg:settlement()
		sx, sy = s:logical_position_x(), s:logical_position_y()
		owner = reg:owning_faction():name()
	end)
	if not sx then log("NOREGION t=" .. turn .. " fac=" .. key .. " aim=" .. region); A.ordered[key] = nil; release_army(key, "no order this turn"); return end
	if owner == key then log("AIM_OWN t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " is his own now: no order"); A.ordered[key] = nil; release_army(key, "no order this turn"); return end
	local war_wait = false
	if not at_war(world, key, owner) then
		if A.war_ordered(key, owner, turn) then
			war_wait = true
			log("WAR_ORDERED t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " owner=" .. owner .. ": not at war yet")
		else
			log("AIM_NOWAR t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " owner=" .. owner .. ": not at war, no order"); A.ordered[key] = nil; release_army(key, "no order this turn"); return
		end
	end
	local foes, mine = armies(world, owner), armies(world, key)
	if #foes == 0 then
		log("NOTARGET t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " owner=" .. owner)
		pcall(function() local F = TW.BB.f[key]; F.news[#F.news + 1] = "order_no_move:" .. region .. ":no_target" end)
		aim_clear(key, turn, region, named, "no_target")
		A.ordered[key] = nil; release_army(key, "no order this turn")
		return
	end
	for _, b in ipairs(foes) do b.d = dist(b.x, b.y, sx, sy) end
	table.sort(foes, function(p, q) return p.d < q.d end)
	local prev = A.ordered[key]
	local function clear_aim(why) aim_clear(key, turn, region, named, why) end
	local stuck_named = false
	if prev and (prev.region ~= region or not prev.far) then A.prog[key] = nil end
	if prev and prev.region == region and prev.far then
		for _, a in ipairs(mine) do
			if a.cqi == prev.cqi then
				local d1, d0 = dist(a.x, a.y, sx, sy), dist(prev.x, prev.y, sx, sy)
				local P = A.prog[key]
				if not P or P.cqi ~= a.cqi or P.region ~= region then P = { cqi = a.cqi, region = region, flat = 0 }; A.prog[key] = P end
				local same_tile = (a.x == prev.x and a.y == prev.y)
				if prev.step then
					if same_tile and d1 > A.AT_AIM then P.flat = P.flat + 1 else P.flat = 0 end
				elseif d1 >= d0 and d1 > A.AT_AIM then P.flat = P.flat + 1 else P.flat = 0 end
				log((prev.step and "STEP_PROGRESS" or "PROGRESS") .. " t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " cqi=" .. a.cqi .. " dist was " .. d0 .. " now " .. d1 .. " flat=" .. P.flat)
				if P.flat >= A.STUCK_TURNS and named and a.cqi == named then
					stuck_named = true
					A.stuck[key] = A.stuck[key] or {}
					A.stuck[key][a.cqi] = region
					log("STUCK t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " cqi=" .. a.cqi .. " at " .. a.x .. "," .. a.y .. " dist=" .. d1 .. ": no closer for " .. P.flat .. " turns, the order names this army")
					if A.frozen[key] == a.cqi then release_army(key, "stuck") end
					if A.pre[key] == a.cqi then A.pre[key] = nil end
					pcall(function() local F = TW.BB.f[key]; F.news[#F.news + 1] = "aim_stalled:" .. region .. ":" end)
				elseif P.flat >= A.STUCK_TURNS then
					P.told = true
					A.stuck[key] = A.stuck[key] or {}
					A.stuck[key][a.cqi] = region
					log("STUCK t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " cqi=" .. a.cqi .. " at " .. a.x .. "," .. a.y .. " dist=" .. d1 .. ": no closer for " .. P.flat .. " turns")
					if A.frozen[key] == a.cqi then release_army(key, "stuck") end
					if A.pre[key] == a.cqi then A.pre[key] = nil end
					pcall(function() local F = TW.BB.f[key]; F.news[#F.news + 1] = "aim_stalled:" .. region .. ":" end)
				end
			end
		end
	end
	if stuck_named then
		log("NOARMY t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " army=" .. tostring(named) .. ": the named army is stuck")
		clear_aim("army_stuck")
		A.ordered[key] = nil; A.prog[key] = nil; release_army(key, "army stuck")
		return
	end
	local att, target, reach = nil, nil, "false"
	local pf = A.pre[key]
	local function told(why)
		pcall(function() local F = TW.BB.f[key]; F.news[#F.news + 1] = "order_no_move:" .. region .. ":" .. why end)
	end
	local function pick_target()
		for _, b in ipairs(foes) do
			local r = false
			pcall(function() r = (gi:model():character_can_reach_character(att.ch, b.ch) == true) end)
			if r and not target and b.units <= A.STRONG * att.units then target, reach = b, "true" end
		end
		if not target and foes[1].units <= A.STRONG * att.units then target = foes[1] end
	end
	if named then
		for _, a in ipairs(mine) do if a.cqi == named and a.gen then att = a end end
		if att and stuck_for(key, att, region) then
			local why = (A.stuck[key] ~= nil and A.stuck[key][att.cqi] == region) and "army_stuck" or "no_effect"
			log("NAMED_NOEFF t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " army=" .. tostring(named) .. " at " .. att.x .. "," .. att.y .. ": " .. why)
			log("NOARMY t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " army=" .. tostring(named) .. ": " .. why)
			told(why)
			clear_aim(why)
			A.ordered[key] = nil; release_army(key, "army had no effect")
			return
		end
		if not att then
			log("ARMY_GONE t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " army=" .. tostring(named) .. ": gone or not a general's army")
			told("army_gone")
			clear_aim("army_gone")
			A.ordered[key] = nil; release_army(key, "army gone")
			return
		end
		pick_target()
		if not target then
			log("WEAK t=" .. turn .. " fac=" .. key .. " cqi=" .. att.cqi .. " units=" .. att.units .. " vs " .. foes[1].units)
			told("army_weak")
			clear_aim("army_weak")
			A.ordered[key] = nil; release_army(key, "army too weak")
			return
		end
	elseif pf then
		for _, a in ipairs(mine) do if a.cqi == pf and a.gen and not stuck_for(key, a, region) then att = a end end
		if att then
			pick_target()
			if not target then log("WEAK t=" .. turn .. " fac=" .. key .. " cqi=" .. att.cqi .. " units=" .. att.units .. " vs " .. foes[1].units); att = nil end
		end
	end
	if not att and not named then for _, b in ipairs(foes) do
		for _, a in ipairs(mine) do
			if a.gen and not att and not stuck_for(key, a, region) and b.units <= A.STRONG * a.units then
				local r = false
				pcall(function() r = (gi:model():character_can_reach_character(a.ch, b.ch) == true) end)
				if r then att, target, reach = a, b, "true" end
			end
		end
		if att then break end
	end end
	local mode = (reach == "true") and "ATTACK" or "FAR_ATTACK"
	if not att then
		mode = "FAR_ATTACK"
		target = foes[1]
		if prev and prev.region == region then
			for _, a in ipairs(mine) do if a.cqi == prev.cqi and a.gen and not stuck_for(key, a, region) and target.units <= A.STRONG * a.units and dist(a.x, a.y, target.x, target.y) <= A.MAX_HEXES then att = a end end
		end
		if not att then
			for _, a in ipairs(mine) do
				if a.gen and not stuck_for(key, a, region) and target.units <= A.STRONG * a.units then
					local d = dist(a.x, a.y, target.x, target.y)
					if d <= A.MAX_HEXES and (not att or d < att.dd) then att = a; att.dd = d end
				end
			end
		end
	end
	if not att then
		local far_only = false
		for _, a in ipairs(mine) do
			if a.gen and not stuck_for(key, a, region) and target.units <= A.STRONG * a.units and dist(a.x, a.y, target.x, target.y) > A.MAX_HEXES then far_only = true end
		end
		log("NOARMY t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " (no general within " .. A.MAX_HEXES .. " hexes, " .. A.CAP_TURNS .. " turns)" .. (far_only and " too_far" or ""))
		if far_only then told("too_far") end
		A.ordered[key] = nil
		release_army(key, "no order this turn")
		return
	end
	local d = dist(att.x, att.y, target.x, target.y)
	local sa, sb = "character_cqi:" .. tostring(att.cqi), "character_cqi:" .. tostring(target.cqi)
	if A.frozen[key] and A.frozen[key] ~= att.cqi then release_army(key, "attacker is " .. att.cqi) end
	A.frozen[key] = att.cqi
	frozen_save()
	A.ordered[key] = { cqi = att.cqi, e = owner, ecqi = target.cqi, turn = turn, x = att.x, y = att.y, region = region, sx = sx, sy = sy, far = (mode ~= "ATTACK"), named = named }
	local head = mode .. " t=" .. turn .. " fac=" .. key .. " aim=" .. region .. "@" .. sx .. "," .. sy .. " cqi=" .. att.cqi .. "@" .. att.x .. "," .. att.y .. " units=" .. att.units ..
		" ins=" .. tostring(att.ins) .. " -> " .. owner .. " cqi=" .. target.cqi .. "@" .. target.x .. "," .. target.y .. " units=" .. target.units .. " from_city=" .. target.d ..
		" d=" .. d .. " can_reach=" .. reach .. (named and (" named=" .. named .. " turns=" .. tostring(nturns)) or "")
	local held = false
	if A.HOLD then
		held = pcall(function() gi:disable_end_turn(true) end)
		if held then
			A.n = A.n + 1
			A.job = { key = key, sa = sa, sb = sb, cqi = att.cqi, n = A.n, polls = 0, last = nil, same = 0, battle = false, done = false, head = head, turn = turn,
				start = att.x .. "," .. att.y, region = region, far = (mode ~= "ATTACK"), owner = owner, ecqi = target.cqi, named = named, capped = (named == nil) }
			local okt = pcall(function() gi:add_time_trigger("tw_atk_go_" .. A.n, A.DELAY) end)
			log("HOLD t=" .. turn .. " fac=" .. key .. " job=" .. A.n .. " timer ok=" .. tostring(okt))
			if not okt then pcall(function() gi:disable_end_turn(false) end); A.job = nil; held = false
			elseif A.PATHD and mode ~= "ATTACK" then
				local okq = path_request(A.job, world, att.x, att.y, target.x, target.y)
				log("PATH_REQ t=" .. turn .. " fac=" .. key .. " job=" .. A.n .. " req=" .. tostring(A.job.req) .. " from " .. att.x .. "," .. att.y .. " to " .. target.x .. "," .. target.y .. " written=" .. tostring(okq))
			end
		end
	end
	if not held and war_wait then
		log("AIM_NOWAR t=" .. turn .. " fac=" .. key .. " aim=" .. region .. " owner=" .. owner .. ": not at war and the turn could not be held, no order"); A.ordered[key] = nil; release_army(key, "no order this turn"); return
	end
	if not held then
		local ok1 = try(function() return gi:replenish_action_points(sa) end)
		local ok2 = try(function() return gi:enable_movement_for_character(sa) end)
		local ok3 = try(function() return gi:attack(sa, sb, true) end)
		log(head .. " replenish=" .. ok1 .. " enable=" .. ok2 .. " order=" .. ok3 .. " held=no")
	end
end

local function sod()
	local v = 0
	pcall(function() local t = os.date("*t"); v = t.hour * 3600 + t.min * 60 + t.sec end)
	return v
end
local function el(now, start) return (now - start) % 86400 end
local function crossing_abandon(key, why)
	local X = A.crossing[key]
	A.crossing[key] = nil
	log("CROSSING t=" .. tostring(A.turn) .. " fac=" .. key .. " cqi=" .. tostring(X.cqi) .. " aim=" .. tostring(X.aim) .. " outcome=abandoned at_sea_since=t" .. tostring(X.turn) .. " " .. why)
	pcall(function() local F = TW.BB.f[key]; F.news[#F.news + 1] = "crossing_failed:" .. tostring(X.aim) .. ":" end)
end
local function job_end(why)
	local j = A.job
	if not j or j.done then return end
	j.done = true
	A.job = nil
	local gi = scripting.game_interface
	local pos0 = "?"
	pcall(function() pos0 = cqi_tile(gi:model():world(), j.key, j.cqi) end)
	local noeff = j.noorder or (pos0 ~= "gone" and pos0 ~= "?" and pos0 == j.start and not j.battle)
	local okf
	if noeff then
		okf = "enable " .. try(function() return gi:enable_movement_for_character(j.sa) end)
		A.noeff[j.key] = A.noeff[j.key] or {}
		A.noeff[j.key][j.cqi] = j.region .. "@" .. pos0
		if A.frozen[j.key] == j.cqi then A.frozen[j.key] = nil; frozen_save() end
		if A.ordered[j.key] and A.ordered[j.key].cqi == j.cqi then A.ordered[j.key].noeff = true end
		if j.noorder then
			log("NO_ORDER t=" .. tostring(j.turn) .. " fac=" .. j.key .. " cqi=" .. j.cqi .. " at " .. pos0 .. " aim=" .. tostring(j.region) .. ": " .. j.noorder .. ", given back to the AI")
			pcall(function() local F = TW.BB.f[j.key]; F.news[#F.news + 1] = "order_no_move:" .. j.region .. ":" .. j.noorder end)
		else
			log("NO_EFFECT t=" .. tostring(j.turn) .. " fac=" .. j.key .. " cqi=" .. j.cqi .. " at " .. pos0 .. " aim=" .. tostring(j.region) .. ": no move and no battle, given back to the AI")
			pcall(function() local F = TW.BB.f[j.key]; F.news[#F.news + 1] = "order_no_move:" .. j.region .. ":" end)
		end
		if j.named then aim_clear(j.key, j.turn, j.region, j.named, j.noorder or "no_effect") end
		local X = A.crossing[j.key]
		if j.noorder and X and tostring(X.cqi) == tostring(j.cqi) then crossing_abandon(j.key, "why=" .. j.noorder) end
	else
		okf = try(function() return gi:disable_movement_for_character(j.sa) end)
	end
	if j.kind and A.sea_kinds[j.kind] and not j.noorder then
		local atsea, known = false, false
		pcall(function()
			for _, a in ipairs(armies(gi:model():world(), j.key)) do
				if a.cqi == j.cqi and a.reg ~= nil then atsea, known = a.atsea, true end
			end
		end)
		local outcome = "unknown"
		if j.battle then outcome = "fought"
		elseif pos0 == "gone" then outcome = "gone"
		elseif known then
			if atsea then outcome = "at_sea" elseif j.kind == "embark" then outcome = "on_land" else outcome = "landed" end
		end
		log("CROSSING t=" .. tostring(j.turn) .. " fac=" .. j.key .. " cqi=" .. j.cqi .. " step=" .. j.kind .. " from " .. tostring(j.start) .. " now " .. pos0 .. " route_hexes=" .. tostring(j.hexes) .. " route_turns=" .. turns_str(j.hexes) .. " outcome=" .. outcome)
		if outcome == "at_sea" then
			A.crossing[j.key] = { cqi = j.cqi, aim = j.region, turn = j.turn }
		else
			A.crossing[j.key] = nil
			if outcome == "gone" then pcall(function() local F = TW.BB.f[j.key]; F.news[#F.news + 1] = "crossing_failed:" .. tostring(j.region) .. ":army_gone" end) end
		end
	end
	watch("end " .. tostring(j.cqi) .. " " .. (noeff and "no_effect" or (j.battle and "battle" or (pos0 == "gone" and "gone" or "moved"))))
	local okr = tostring(pcall(function() gi:disable_end_turn(false) end))
	local oke = "skipped (another side's turn)"
	if A.side == j.key and j.key == A.seat then oke = "refused (the seat's turn)"
	elseif A.side == j.key then oke = tostring(pcall(function() gi:end_turn(true) end)) end
	local pos = "?"
	pcall(function() pos = cqi_tile(gi:model():world(), j.key, j.cqi) end)
	log("RELEASE t=" .. tostring(j.turn) .. " fac=" .. j.key .. " job=" .. j.n .. " why=" .. why .. " cqi=" .. j.cqi .. " now " .. pos .. " polls=" .. j.polls .. " freeze=" .. okf .. " release ok=" .. okr .. " end_turn ok=" .. oke)
end

local function job_go(n)
	local j = A.job
	if not j or j.n ~= n then return end
	local gi = scripting.game_interface
	if A.side ~= j.key then log("LATE job=" .. n .. " fac=" .. j.key .. " side now " .. tostring(A.side) .. ": no order"); job_end("late"); return end
	if not at_war(gi:model():world(), j.key, j.owner) then
		log("NOWAR_AT_GO t=" .. tostring(j.turn) .. " fac=" .. j.key .. " job=" .. n .. " owner=" .. tostring(j.owner) .. ": the game is not at war with the owner, no order")
		j.noorder = "not_at_war"
		job_end("not at war")
		return
	end
	if A.PATHD and j.req then
		if not j.wait0 then j.wait0 = sod() end
		local wx0, _, _, why0 = path_answer(j)
		if not wx0 and string.sub(tostring(why0), 1, 5) ~= "none:" and el(sod(), j.wait0) < A.PATH_WAIT then
			j.waits = (j.waits or 0) + 1
			pcall(function() gi:add_time_trigger("tw_atk_go_" .. n, 0.2) end)
			return
		end
		j.waited = el(sod(), j.wait0) .. "s/" .. tostring(j.waits or 0)
	end
	if A.PATHD and j.req and j.capped and j.far then
		local wxc, _, _, hxc = path_answer(j)
		local hn = tonumber(hxc)
		if wxc and hn and hn > A.MAX_HEXES then
			log("ROUTE_TOO_FAR t=" .. tostring(j.turn) .. " fac=" .. j.key .. " cqi=" .. j.cqi .. " route_hexes=" .. hn .. " route_turns=" .. turns_of(hn) .. " max_hexes=" .. A.MAX_HEXES .. " max_turns=" .. A.CAP_TURNS .. ": no order")
			j.noorder = "too_far"
			job_end("route too far")
			return
		end
	end
	if A.PATHD and j.req and not j.far then
		local wx1, _, _, _, legs1 = path_answer(j)
		if wx1 and string.sub(tostring(legs1), 1, 4) == "land" and string.find(tostring(legs1), "sea", 1, true) then
			j.far = true
			j.head = string.gsub(j.head, "^ATTACK ", "ATTACK_BY_SEA ")
			log("BY_SEA t=" .. tostring(j.turn) .. " fac=" .. j.key .. " cqi=" .. j.cqi .. " legs=" .. tostring(legs1) .. ": the strike is stepped")
		end
	end
	watch("go " .. tostring(j.cqi) .. " " .. tostring(j.turn) .. " " .. tostring(j.key))
	local arm, okr = 0, "-"
	if A.RESET then arm = 1; okr = try(function() return gi:force_character_force_into_stance(j.sa, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_DEFAULT") end) end
	j.head = j.head .. " arm=" .. arm .. " reset=" .. okr
	local ok1 = try(function() return gi:replenish_action_points(j.sa) end)
	local ok2 = try(function() return gi:enable_movement_for_character(j.sa) end)
	local ok3
	if A.PATHD and j.far then
		local wx, wy, kind, info = path_answer(j)
		if wx then j.kind, j.hexes = kind, info end
		local o = A.ordered[j.key]
		if o and o.cqi == j.cqi then o.step = (wx ~= nil) or nil end
		if wx and kind == "sea" then
			j.head = (string.gsub(j.head, "^%S+ ", "SEA_HOP ", 1))
		end
		if wx and kind == "land_ashore" then
			local sbl, near, branch, sbl2, near2 = nil, nil, nil, nil, nil
			pcall(function()
				local world = gi:model():world()
				local me = nil
				for _, a in ipairs(armies(world, j.key)) do if a.cqi == j.cqi then me = a end end
				for _, b in ipairs(armies(world, j.owner)) do
					local r = false
					local dd = dist(b.x, b.y, wx, wy)
					if me then pcall(function() r = (gi:model():character_can_reach_character(me.ch, b.ch) == true) end) end
					if r and (not near or dd < near) then near = dd; sbl = "character_cqi:" .. tostring(b.cqi) end
					if dd <= A.LAND_NEAR and (not near2 or dd < near2) then near2 = dd; sbl2 = "character_cqi:" .. tostring(b.cqi) end
				end
			end)
			local method
			if sbl then
				method, branch = "attack", "a_reach"
			elseif sbl2 then
				method, branch = "attack", "b_near" .. A.LAND_NEAR
				sbl, near = sbl2, near2
			else
				method, branch = "move_to", "c_move_to"
			end
			if sbl then
				j.sb = sbl
				ok3 = "attack(landing) " .. try(function() return gi:attack(j.sa, j.sb, true) end)
			else
				ok3 = "move_to(" .. wx .. "," .. wy .. ") landing " .. try(function() return gi:move_to(j.sa, wx, wy, true) end)
			end
			j.head = j.head .. " step=" .. method .. " kind=land_ashore branch=" .. branch .. " route_hexes=" .. tostring(info) .. " route_turns=" .. turns_str(info)
			log("LAND_STEP t=" .. tostring(j.turn) .. " fac=" .. j.key .. " cqi=" .. j.cqi .. " method=" .. method .. " branch=" .. branch .. " landing_tile=" .. wx .. "," .. wy ..
				" target=" .. (sbl and (sbl .. " d=" .. tostring(near)) or "none"))
			log("STEP t=" .. tostring(j.turn) .. " fac=" .. j.key .. " cqi=" .. j.cqi .. " from " .. j.start .. " to " .. (sbl and "attack" or (wx .. "," .. wy)) .. " kind=land_ashore route_hexes=" .. tostring(info) .. " route_turns=" .. turns_str(info))
		elseif wx then
			ok3 = "move_to(" .. wx .. "," .. wy .. ") " .. try(function() return gi:move_to(j.sa, wx, wy, true) end)
			j.head = j.head .. " step=" .. wx .. "," .. wy .. " kind=" .. tostring(kind) .. " route_hexes=" .. tostring(info) .. " route_turns=" .. turns_str(info)
			log((kind == "sea" and "SEA_HOP_STEP" or "STEP") .. " t=" .. tostring(j.turn) .. " fac=" .. j.key .. " cqi=" .. j.cqi .. " from " .. j.start .. " to " .. wx .. "," .. wy .. " kind=" .. tostring(kind) .. " route_hexes=" .. tostring(info) .. " route_turns=" .. turns_str(info) .. " waited=" .. tostring(j.waited))
		else
			ok3 = "attack " .. try(function() return gi:attack(j.sa, j.sb, true) end)
			log("STEP_NONE t=" .. tostring(j.turn) .. " fac=" .. j.key .. " cqi=" .. j.cqi .. " why=" .. tostring(info) .. " waited=" .. tostring(j.waited) .. ": attack()")
		end
	else
		ok3 = try(function() return gi:attack(j.sa, j.sb, true) end)
	end
	j.t0 = sod()
	log(j.head .. " replenish=" .. ok1 .. " enable=" .. ok2 .. " order=" .. ok3 .. " held=yes")
	pcall(function() gi:add_time_trigger("tw_atk_poll_" .. n, 2) end)
end

local function job_poll(n)
	local j = A.job
	if not j or j.n ~= n then return end
	j.polls = j.polls + 1
	local pos = "?"
	pcall(function() pos = cqi_tile(scripting.game_interface:model():world(), j.key, j.cqi) end)
	if pos == j.last then j.same = j.same + 1 else j.same = 0 end
	j.last = pos
	local secs = el(sod(), j.t0 or sod())
	if j.battle and not j.tb then j.tb = sod() end
	if pos == "gone" then job_end("army gone after " .. secs .. " s"); return end
	if j.battle_done then job_end("battle done after " .. secs .. " s"); return end
	if j.battle and el(sod(), j.tb) >= A.BATTLE_SECS then job_end("battle started, " .. A.BATTLE_SECS .. " s"); return end
	if not j.battle and secs >= A.STOP_SECS and j.same >= 3 then job_end("stopped at " .. pos .. " after " .. secs .. " s"); return end
	if secs >= A.MAX_SECS then job_end("time " .. secs .. " s"); return end
	pcall(function() scripting.game_interface:add_time_trigger("tw_atk_poll_" .. n, 2) end)
end

on("TimeTrigger", function(context)
	local s = context.string
	if type(s) ~= "string" then return end
	if string.sub(s, 1, 10) == "tw_atk_go_" then job_go(tonumber(string.sub(s, 11))); return end
	if string.sub(s, 1, 12) == "tw_atk_poll_" then job_poll(tonumber(string.sub(s, 13))); return end
end)
on("FactionTurnStart", function(context)
	local k = "?"
	pcall(function() k = context:faction():name() end)
	A.side = k
	if A.job and A.job.key ~= k then job_end("next side started") end
	frozen_restore("turn start")
end)
on("FirstTickAfterWorldCreated", function(context) frozen_restore("first tick") end)

local function order_turn(context)
	order_turn_body(context)
	local key = nil
	pcall(function() key = context:faction():name() end)
	local X = key and A.crossing[key]
	if not X or type(A.turn) ~= "number" or X.turn >= A.turn then return end
	local O = A.ordered[key]
	if O and O.turn == A.turn and O.cqi == X.cqi and O.region == X.aim then return end
	crossing_abandon(key, (O and O.turn == A.turn) and ("why=other_order new_aim=" .. tostring(O.region) .. " new_army=" .. tostring(O.cqi)) or "why=no_order_on_it")
end
on("FactionBeginTurnPhaseNormal", order_turn)
on("FactionTurnEnd", function(context)
	local key = context:faction():name()
	local o = A.ordered[key]
	if A.rulers[key] and o and o.noeff then log("NO_REFREEZE fac=" .. key .. " cqi=" .. o.cqi .. ": its order had no effect, it stays with the AI") end
	if A.rulers[key] and o and not o.noeff then A.frozen[key] = o.cqi; frozen_save() end
	if A.rulers[key] and o and not o.noeff then log("REFREEZE fac=" .. key .. " cqi=" .. o.cqi .. " disable=" .. try(function() return scripting.game_interface:disable_movement_for_character("character_cqi:" .. tostring(o.cqi)) end)) end
	if key == A.seat then pcall(prefreeze, context) end
	if not o or o.turn ~= A.turn then return end
	local world = context:faction():model():world()
	log("TURN_END t=" .. tostring(A.turn) .. " fac=" .. key .. " ordered cqi=" .. o.cqi .. " was " .. o.x .. "," .. o.y .. " now " .. cqi_tile(world, key, o.cqi) ..
		" target " .. o.e .. " cqi=" .. o.ecqi .. " now " .. cqi_tile(world, o.e, o.ecqi))
end)
on("PendingBattle", function(context)
	local pb = context:pending_battle()
	local af = try(function() return pb:attacker():faction():name() end)
	local ac = try(function() return pb:attacker():cqi() end)
	local ax = try(function() return pb:attacker():logical_position_x() .. "," .. pb:attacker():logical_position_y() end)
	local df = try(function() return pb:defender():faction():name() end)
	local dc = try(function() return pb:defender():cqi() end)
	local dxs = try(function() return pb:defender():logical_position_x() .. "," .. pb:defender():logical_position_y() end)
	local ours = "no"
	for k, o in pairs(A.ordered) do
		if tostring(o.cqi) == ac and o.e == df then
			local near = false
			pcall(function() near = dist(pb:defender():logical_position_x(), pb:defender():logical_position_y(), o.sx, o.sy) <= A.AT_AIM end)
			ours = "YES ruler=" .. k .. " aim=" .. o.region .. " at_aim=" .. tostring(near or tostring(o.ecqi) == dc) .. (tostring(o.ecqi) == dc and " exact_target" or "")
		end
	end
	if A.job and tostring(A.job.cqi) == ac then A.job.battle = true end
	if A.rulers[af] or A.rulers[df] or ours ~= "no" then
		log("PENDING t=" .. tostring(A.turn) .. " attacker=" .. af .. " cqi=" .. ac .. "@" .. ax .. " defender=" .. df .. " cqi=" .. dc .. "@" .. dxs .. " ordered=" .. ours)
	end
end)
on("CharacterCompletedBattle", function(context)
	local c = context:character()
	local fk = try(function() return c:faction():name() end)
	if A.rulers[fk] then
		log("BATTLE_DONE t=" .. tostring(A.turn) .. " faction=" .. fk .. " cqi=" .. try(function() return c:cqi() end) .. " won=" .. try(function() return c:won_battle() end))
		if A.job and tostring(A.job.cqi) == try(function() return c:cqi() end) then A.job.battle_done = true end
	end
end)

log("attack orders loaded build_id=" .. A.build_id)
end)()
