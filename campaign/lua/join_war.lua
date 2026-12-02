-- Keeps rulers from being pulled into a war by a treaty unless they declared it.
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
local J = { dir = game_io_dir("@GAME_IO@"), out = nil, seq = 0 }
J.build_id = "JOINWAR"

J.rulers = { "rom_rome", "rom_carthage", "rom_macedon" }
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
J.rulers = rulers_read(J.dir) or J.rulers
pcall(function() local f = io.open(J.dir .. "diplo.log", "a"); if f then J.out = f end end)
local function log(msg)
	J.seq = J.seq + 1
	local t = "?"
	pcall(function() t = os.date("%H:%M:%S") end)
	if J.out then pcall(function() J.out:write("DIP " .. J.seq .. " " .. t .. " " .. tostring(msg) .. "\n"); J.out:flush() end) end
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
local function treaties(world, key, turn)
	local parts = {}
	local ok, err = pcall(function()
		local td = world:faction_by_key(key):treaty_details()
		for k, v in pairs(td) do
			if type(v) == "table" then
				local xs = {}
				for _, x in pairs(v) do xs[#xs + 1] = tostring(x) end
				if #xs > 0 then parts[#parts + 1] = tostring(k) .. "=" .. table.concat(xs, "/") end
			end
		end
	end)
	table.sort(parts)
	log("TREATIES t=" .. tostring(turn) .. " " .. key .. (ok and (" n=" .. #parts .. " " .. table.concat(parts, ",")) or (" failed: " .. tostring(err))))
end
J.cur = "?"
J.cur_turn = "?"
local function at_war_set(td)
	local out = {}
	for k, v in pairs(td) do
		if type(v) == "table" then
			for _, x in pairs(v) do if x == "current_treaty_at_war" then out[tostring(k)] = true end end
		end
	end
	return out
end
J.counts = {}
J.burst = nil
-- a rise this large in one turn is an uprising against every faction
J.UPRISING = 10
local function counts(world)
	local out = {}
	pcall(function()
		local list = world:faction_list()
		for i = 0, list:num_items() - 1 do
			local x = list:item_at(i)
			local okx, c = pcall(function() return x:num_factions_in_war_with() end)
			if okx then out[x:name()] = c end
		end
	end)
	return out
end
local function burst_check()
	local b = J.burst
	J.burst = nil
	if not b then return end
	local gi = scripting.game_interface
	local world = gi:model():world()
	local now = counts(world)
	local k = 0
	for _ in pairs(b.rulers) do k = k + 1 end
	local cand, rises = {}, {}
	for name, c in pairs(now) do
		local before = J.counts[name]
		if before and c - before >= 1 and not b.rulers[name] then rises[#rises + 1] = name .. "+" .. (c - before) end
		if before and c - before >= k and not b.rulers[name] then cand[name] = true end
	end
	pcall(function()
		local list = world:faction_list()
		for i = 0, list:num_items() - 1 do
			local x = list:item_at(i)
			local okx, tdx = pcall(function() return x:treaty_details() end)
			if okx and type(tdx) == "table" then
				for r, _ in pairs(b.rulers) do
					local own = at_war_set(world:faction_by_key(r):treaty_details())
					local e = tdx[r]
					if type(e) == "table" and not own[x:name()] then
						for _, v in pairs(e) do if v == "current_treaty_at_war" then cand[x:name()] = true end end
					end
				end
			end
		end
	end)
	local ordered = {}
	for r, _ in pairs(b.rulers) do
		pcall(function() local F = TW.BB.f[r]; if F and F.decl then for x in pairs(F.decl) do if cand[x] then ordered[#ordered + 1] = r .. ">" .. x; cand[x] = nil end end end end)
	end
	if #ordered > 0 then table.sort(ordered); log("UNNAMED_WAR ordered, not candidates: " .. table.concat(ordered, ",")) end
	local cl = {}
	for name, _ in pairs(cand) do cl[#cl + 1] = name end
	table.sort(cl); table.sort(rises)
	local rl = {}
	for r, _ in pairs(b.rulers) do rl[#rl + 1] = r .. "(" .. tostring(now[r]) .. " was " .. tostring(J.counts[r]) .. ")" end
	table.sort(rl)
	log("UNNAMED_WAR t=" .. tostring(b.turn) .. " during=" .. tostring(b.during) .. " rulers=" .. table.concat(rl, ",") .. " candidates=" .. (#cl > 0 and table.concat(cl, ",") or "none") ..
		" rises=" .. (#rises > 0 and table.concat(rises, ",") or "none"))
	if #cl ~= 1 or string.sub(cl[1], 1, 6) == "rebels" then return end
	local p = cl[1]
	local rise_p = (now[p] or 0) - (J.counts[p] or 0)
	if rise_p >= J.UPRISING then
		local okb = pcall(function() TW.BB.uprising = TW.BB.uprising or {}; TW.BB.uprising[p] = true end)
		log("UNNAMED_UPRISING " .. p .. " rose by " .. rise_p .. " block_told=" .. tostring(okb))
		J.counts = counts(world)
		return
	end
	for r, _ in pairs(b.rulers) do
		local a1 = pcall(function() gi:force_diplomacy(r, p, "peace", true, true) end)
		local a2 = pcall(function() gi:force_diplomacy(p, r, "peace", true, true) end)
		local okp, resp = pcall(function() return gi:force_make_peace(r, p) end)
		local w1 = pcall(function() gi:force_diplomacy(r, p, "war", false, false) end)
		local w2 = pcall(function() gi:force_diplomacy(p, r, "war", false, false) end)
		local q1 = pcall(function() gi:force_diplomacy(r, p, "peace", false, false) end)
		local q2 = pcall(function() gi:force_diplomacy(p, r, "peace", false, false) end)
		local after = "?"
		pcall(function() after = tostring(world:faction_by_key(r):num_factions_in_war_with()) end)
		log("UNNAMED_PEACE " .. r .. " and " .. p .. ": allow_peace=" .. tostring(a1 and a2) .. " make_peace=" .. tostring(okp) .. "/" .. tostring(resp) ..
			" block_war=" .. tostring(w1 and w2) .. " block_peace=" .. tostring(q1 and q2) .. " war count now " .. after)
	end
	J.counts = counts(world)
end
on("FactionLeaderDeclaresWar", function(context)
	local k = "?"
	pcall(function() k = context:character():faction():name() end)
	if k == "?" then pcall(function() k = context:faction():name() end) end
	local is_ruler = false
	for _, r in ipairs(J.rulers) do if r == k then is_ruler = true end end
	if not is_ruler then return end
	log("LEADER_WAR " .. k .. " t=" .. tostring(J.cur_turn) .. " during=" .. tostring(J.cur))
	if J.cur ~= k then
		if not J.burst then
			J.burst = { rulers = {}, turn = J.cur_turn, during = J.cur }
			pcall(function() scripting.game_interface:add_time_trigger("tw_jw_burst", 1) end)
		end
		J.burst.rulers[k] = true
	end
end)
on("TimeTrigger", function(context)
	if context.string == "tw_jw_burst" then
		local ok, err = pcall(burst_check)
		if not ok then log("UNNAMED_WAR check failed: " .. tostring(err)) end
	end
end)
on("FactionTurnStart", function(context)
	pcall(function() J.cur = context:faction():name(); J.cur_turn = context:faction():model():turn_number() end)
end)
on("FactionTurnStart", function(context)
	local human = false
	pcall(function() human = context:faction():is_human() end)
	if not human then return end
	local turn = "?"
	pcall(function() turn = context:faction():model():turn_number() end)
	local gi = scripting.game_interface
	local world = context:faction():model():world()
	local list = world:faction_list()
	local n, bad = 0, 0
	for _, me in ipairs(J.rulers) do
		for i = 0, list:num_items() - 1 do
			local other = list:item_at(i):name()
			if other ~= me then
				local ok1 = pcall(function() gi:force_diplomacy(me, other, "join war", false, false) end)
				local ok2 = pcall(function() gi:force_diplomacy(other, me, "join war", false, false) end)
				n = n + 2
				if not ok1 then bad = bad + 1 end
				if not ok2 then bad = bad + 1 end
			end
		end
	end
	log("JOINWAR_OFF t=" .. tostring(turn) .. " calls=" .. n .. " failed=" .. bad)
	for _, key in ipairs(J.rulers) do treaties(world, key, turn) end
	J.counts = counts(world)
end)
log("join war off loaded build_id=" .. J.build_id .. " rulers=" .. table.concat(J.rulers, ","))
end)()
