-- Campaign script: reports each ruler's STATE line, reads the bridge's orders and applies them.
-- camp_cmd.txt in game_io holds a line "click <button id>"; the script clicks that button once for each new line.
local function game_io_dir(default)
	local d = nil
	pcall(function() d = os.getenv("TW_GAME_IO") end)
	if type(d) == "string" and d ~= "" then
		if string.sub(d, -1) ~= "/" then d = d .. "/" end
		return d
	end
	return default
end
local BB = { dir = game_io_dir("@GAME_IO@"), out = nil, early = {}, done = {} }
BB.build_id = "BUILD_ID_PLACEHOLDER"
BB.auto_last = nil

BB.diplo_types = { "trade agreement", "hard military access", "cancel hard military access", "military alliance",
	"regions", "technology", "state gift", "payments", "vassal", "peace", "war", "join war", "break trade",
	"break alliance", "hostages", "marriage", "non aggression pact", "soft military access",
	"cancel soft military access", "defensive alliance", "client state", "form confederation",
	"break non aggression pact", "break soft military access", "break defensive alliance", "break vassal",
	"break client state", "state gift unilateral" }
BB.player_start_wars = { "rom_etruscan" }

BB.brains = { "rom_carthage", "rom_macedon" }
BB.human_key = "rom_rome"
BB.rulers = { "rom_carthage", "rom_macedon", "rom_rome" }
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
BB.rulers_file = rulers_read(BB.dir)
if BB.rulers_file then BB.rulers = BB.rulers_file end
BB.is_brain = {}
for _, k in ipairs(BB.brains) do BB.is_brain[k] = true end
BB.is_ruler = {}
for _, k in ipairs(BB.rulers) do BB.is_ruler[k] = true end

local START_WARS = { rom_carthage = { "rom_turdetani" }, rom_macedon = { "rom_tylis" }, rom_rome = { "rom_etruscan" } }
BB.f = {}
for _, k in ipairs(BB.rulers) do
	local tr = {}
	for _, w in ipairs(START_WARS[k] or {}) do tr[w] = true end
	BB.f[k] = { tracked = tr, news = {}, last_wars = nil, ordered = {}, leader_events = 0 }
end
BB.ext = {}

BB.load_id = 0
BB.seq = 0
BB.poll = 0
BB.poll_pending = false
BB.phase = "idle"
BB.turn = nil
BB.max_turn = nil
BB.wait_start_sod = nil
BB.calm_polls = 0
BB.rename_ok = nil
BB.max_wait_timeout, BB.max_wait_hard, BB.fresh_polls = 600, 1200, 7
BB.calm_needed = 3
BB.poll_secs = 3

BB.stall_max = 3
BB.guard_near = 3
BB.snap_max = 6
BB.walk_cap = 600
BB.sea = true

BB.take_stance = "CAI_STRATEGIC_STANCE_BITTER_ENEMIES"

BB.hold_stance = "CAI_STRATEGIC_STANCE_VERY_UNFRIENDLY"

BB.rome = { spend = true, floor = 2000, army_full = 20, army_keep = 18, unit_price = 400, recruit_max = 4, reinf = 0 }

BB.budget_generic = { peace = { 30, 50 }, tension = { 35, 35 }, war = { 40, 25 }, total_war = { 45, 15 }, last_stand = { 65, 5 } }
BB.budget_step = { peace = "war", tension = "total_war", war = "total_war", total_war = "last_stand", last_stand = "last_stand" }

BB.landmass_region = {}
BB.landmass_province = {}
BB.region_province = {}
BB.region_port = {}
BB.region_tab = {}

BB.sea_routes = {}
BB.posdiff_logged = {}
BB.walk = {}
BB.walk_n, BB.walk_dirty = 0, false

local function bb_sod()
	local v = 0
	pcall(function() local t = os.date("*t"); v = t.hour * 3600 + t.min * 60 + t.sec end)
	return v
end
local function bb_el(now, start) return (now - start) % 86400 end

local function bb_now()
	local s = "?"
	pcall(function() s = os.date("%H:%M:%S") end)
	return s
end

local function bb_seat_read()
	local key = nil
	pcall(function()
		local f = io.open(BB.dir .. "seat.txt", "r")
		if f then key = string.match(f:read("*l") or "", "^%s*([%w_]+)%s*$"); f:close() end
	end)
	return key
end
BB.seat = bb_seat_read()
BB.seat_expected = BB.seat or "rom_rome"
if BB.rulers_file or (BB.seat and BB.seat ~= "rom_rome") then
	local pool = BB.rulers_file and BB.rulers or { "rom_carthage", "rom_macedon", "rom_rome" }
	BB.human_key = BB.seat_expected
	BB.brains = {}
	for _, k in ipairs(pool) do if k ~= BB.seat_expected then BB.brains[#BB.brains + 1] = k end end
	BB.is_brain = {}
	for _, k in ipairs(BB.brains) do BB.is_brain[k] = true end
	if BB.seat_expected ~= "rom_rome" then
		BB.player_start_wars = {}
		BB.rome.spend = false
		BB.seat_moved = true
	end
end
local function bb_log(msg)
	local line = bb_now() .. " | " .. tostring(msg)
	if BB.out then
		pcall(function() BB.out:write(line .. "\n"); BB.out:flush() end)
	else
		BB.early[#BB.early + 1] = line
	end
end
bb_log("BUILD_ID " .. tostring(BB.build_id))
if BB.rome.spend and not BB.f["rom_rome"] then
	BB.rome.spend = false
	bb_log("SPEND off: rom_rome is not a ruler")
end
bb_log("RULERS source=" .. (BB.rulers_file and "rulers_on.txt" or "built-in (no rulers_on.txt)") .. " rulers=" .. table.concat(BB.rulers, ",") .. " brains=" .. table.concat(BB.brains, ",") .. " seat=" .. tostring(BB.seat_expected))

pcall(function()
	local f = io.open(BB.dir .. "from_game.log", "a")
	if f then
		BB.out = f
		for _, l in ipairs(BB.early) do pcall(function() f:write(l .. "\n") end) end
		BB.early = {}
		pcall(function() f:flush() end)
	end
end)

local function bb_exists(name)
	local hit = false
	pcall(function() local f = io.open(BB.dir .. name, "r"); if f then hit = true; f:close() end end)
	return hit
end
local function bb_autoplay_last()
	local n = nil
	pcall(function()
		local f = io.open(BB.dir .. "autoplay_on.txt", "r")
		if f then n = tonumber((f:read("*l") or ""):match("%d+")) or 0; f:close() end
	end)
	return n
end

local function bb_kv_read_file(path)
	local kv = nil
	pcall(function()
		local f = io.open(path, "r")
		if not f then return end
		kv = {}
		for l in f:lines() do
			local k, v = string.match(l, "^([%w_%.]+)=(.*)$")
			if k then kv[k] = v end
		end
		f:close()
	end)
	return kv
end

local function bb_kv_read(base)
	local best, bseq = nil, -1
	for _, nm in ipairs({ base .. ".txt", base .. "_a.txt", base .. "_b.txt" }) do
		local kv = bb_kv_read_file(BB.dir .. nm)
		if kv then
			local s = tonumber(kv.seq or "") or 0
			if s > bseq then best, bseq = kv, s end
		end
	end
	return best, bseq
end

local function bb_rename_decide()
	if BB.rename_ok ~= nil then return end
	local ok = false
	pcall(function()
		local a, b = BB.dir .. "rename_test.tmp", BB.dir .. "rename_test.txt"
		local f = io.open(a, "w")
		if not f then return end
		f:write("x\n"); f:close()
		ok = (os.rename(a, b) == true)
		pcall(os.remove, a)
		pcall(os.remove, b)
	end)
	BB.rename_ok = ok
	bb_log("RENAME " .. (ok and "ok" or "failed"))
end

local function bb_atomic(base, text)
	if BB.rename_ok == nil then bb_rename_decide() end
	local ok = false
	if BB.rename_ok then
		pcall(function()
			local tmp = BB.dir .. base .. ".tmp"
			local f = io.open(tmp, "w")
			if not f then return end
			f:write(text); f:flush(); f:close()
			ok = (os.rename(tmp, BB.dir .. base .. ".txt") == true)
		end)
	else
		pcall(function()
			BB.ab = BB.ab or {}
			local st = BB.ab[base]
			if not st then
				local _, s = bb_kv_read(base)
				st = { n = math.max(s, 0), side = 0 }
				BB.ab[base] = st
			end
			st.n = st.n + 1
			st.side = 1 - st.side
			local f = io.open(BB.dir .. base .. (st.side == 0 and "_a" or "_b") .. ".txt", "w")
			if not f then return end
			f:write("seq=" .. st.n .. "\n" .. text); f:flush(); f:close()
			ok = true
		end)
	end
	return ok
end

local function bb_state_text()
	local t = {}
	local function put(k, v) if v ~= nil then t[#t + 1] = k .. "=" .. tostring(v) end end
	put("load_id", BB.load_id)
	put("turn", BB.turn)
	put("max_turn", BB.max_turn)
	put("phase", BB.phase)
	put("wait_start_sod", BB.wait_start_sod)
	put("calm_polls", BB.calm_polls)
	for _, key in ipairs(BB.rulers) do
		local m = BB.f[key].march
		if m then
			local fields = {}
			for k in pairs(m) do fields[#fields + 1] = k end
			table.sort(fields)
			for _, k in ipairs(fields) do put("march." .. key .. "." .. k, m[k]) end
		end
	end
	local fk = {}
	for k in pairs(BB.follow or {}) do fk[#fk + 1] = k end
	table.sort(fk)
	for _, k in ipairs(fk) do put("follow." .. k, BB.follow[k]) end
	for _, key in ipairs(BB.rulers) do
		local F = BB.f[key]
		if F.roster then
			local ids = {}
			for cqi in pairs(F.roster) do ids[#ids + 1] = cqi end
			table.sort(ids)
			local parts = {}
			for _, cqi in ipairs(ids) do local r = F.roster[cqi]; parts[#parts + 1] = cqi .. "/" .. r.x .. "/" .. r.y .. "/" .. r.units end
			if #parts > 0 then put("roster." .. key, table.concat(parts, ";")) end
		end
	end
	put("rome_reinf", BB.rome.reinf)
	for _, key in ipairs(BB.rulers) do
		put("leader." .. key, BB.f[key].leader)
		put("fell." .. key, BB.f[key].fell and 1 or nil)
	end
	put("spend_turn", BB.spend_turn)
	put("bystander_done", BB.bystander_done and 1 or nil)
	local ek = {}
	for k in pairs(BB.ext) do ek[#ek + 1] = k end
	table.sort(ek)
	for _, k in ipairs(ek) do put("ext." .. k, BB.ext[k]) end
	return table.concat(t, "\n") .. "\n"
end
local function bb_state_save()
	local ok, err = pcall(function()
		local txt = bb_state_text()
		if txt == BB.state_last then return end
		if bb_atomic("game_state", txt) then BB.state_last = txt end
	end)
	if not ok then bb_log("state save failed: " .. tostring(err)) end
end
local function bb_decode(v)
	if v == "true" then return true end
	if v == "false" then return false end
	return tonumber(v) or v
end
local function bb_state_restore(kv)
	BB.turn = tonumber(kv.turn)
	BB.max_turn = tonumber(kv.max_turn)
	BB.phase = kv.phase or "idle"
	BB.wait_start_sod = tonumber(kv.wait_start_sod)
	BB.calm_polls = tonumber(kv.calm_polls) or 0
	for k, v in pairs(kv) do
		local key, field = string.match(k, "^march%.([%w_]+)%.([%w_]+)$")
		if key and BB.f[key] then
			BB.f[key].march = BB.f[key].march or {}
			BB.f[key].march[field] = bb_decode(v)
		end
		local fol = string.match(k, "^follow%.([%w_]+)$")
		if fol then BB.follow[fol] = tonumber(v) or 0 end
		local lk = string.match(k, "^leader%.([%w_]+)$")
		if lk and BB.f[lk] then BB.f[lk].leader = v end
		local fk2 = string.match(k, "^fell%.([%w_]+)$")
		if fk2 and BB.f[fk2] then BB.f[fk2].fell = (v == "1") end
		local ek = string.match(k, "^ext%.([%w_]+)$")
		if ek then BB.ext[ek] = v end
		local rk = string.match(k, "^roster%.([%w_]+)$")
		if rk and BB.f[rk] then
			BB.f[rk].roster = {}
			for cqi, x, y, u in string.gmatch(tostring(v), "(%d+)/(%-?%d+)/(%-?%d+)/(%d+)") do
				BB.f[rk].roster[tonumber(cqi)] = { x = tonumber(x), y = tonumber(y), units = tonumber(u) }
			end
		end
	end
	BB.rome.reinf = tonumber(kv.rome_reinf) or 0
	BB.spend_turn = tonumber(kv.spend_turn)
	BB.bystander_done = (kv.bystander_done == "1") or nil
end

local function bb_status_write()
	pcall(function()
		local txt = "load=" .. tostring(BB.load_id) .. "\nturn=" .. tostring(BB.turn or "?") .. "\nphase=" .. tostring(BB.phase) ..
			"\npoll=" .. tostring(BB.poll) .. "\nsod=" .. tostring(bb_sod()) .. "\n"
		bb_atomic("game_status", txt)
	end)
end

local function bb_applied_load()
	local ids = {}
	pcall(function()
		local f = io.open(BB.dir .. "applied.txt", "r")
		if not f then return end
		for l in f:lines() do
			local id = string.match(l, "^%s*(%S+)")
			if id then ids[#ids + 1] = id end
		end
		f:close()
	end)
	return ids
end
local function bb_applied_add(id)
	pcall(function()
		if not BB.applied_out then BB.applied_out = io.open(BB.dir .. "applied.txt", "a") end
		if BB.applied_out then BB.applied_out:write(id .. "\n"); BB.applied_out:flush() end
	end)
end
local function bb_id_turn(id) return tonumber(string.match(id, "^(%d+)%.")) end

local function bb_applied_rewrite(this_turn)
	pcall(function() if BB.applied_out then BB.applied_out:close() end end)
	BB.applied_out = nil
	local keep = {}
	for _, id in ipairs(bb_applied_load()) do
		local t = bb_id_turn(id)
		if t and t < this_turn then keep[#keep + 1] = id end
	end
	local text = table.concat(keep, "\n") .. (#keep > 0 and "\n" or "")
	local ok = false
	if BB.rename_ok == nil then bb_rename_decide() end
	if BB.rename_ok then ok = bb_atomic("applied", text) end
	if not ok then
		pcall(function()
			local f = io.open(BB.dir .. "applied.txt", "w")
			if f then f:write(text); f:close(); ok = true end
		end)
	end
	bb_log("APPLIED rewritten for rollback: kept " .. #keep .. " ids below turn " .. tostring(this_turn) .. " ok=" .. tostring(ok))
end

local function bb_read_orders(turn)
	local lines = nil
	pcall(function()
		local f = io.open(BB.dir .. "orders_t" .. tostring(turn) .. ".txt", "r")
		if not f then return end
		lines = {}
		for l in f:lines() do lines[#lines + 1] = (string.gsub(l, "\r$", "")) end
		f:close()
	end)
	if not lines then return nil, "missing" end
	local n = #lines
	while n > 0 and lines[n] == "" do n = n - 1 end
	if n < 2 then return nil, "short" end
	local m = string.match(lines[n], "^END (%d+)$")
	if not m or tonumber(m) ~= n - 2 then return nil, "no_end" end
	if not string.match(lines[1], "^ORDERS v2 ") then return nil, "no_header" end
	local out = {}
	for i = 2, n - 1 do
		local t, rest, id = string.match(lines[i], "^t(%d+)%s+(.-)%s+#(%S+)$")
		if t then
			out[#out + 1] = { turn = tonumber(t), faction = string.match(rest, "^(%S+)"), rest = rest, id = id, line = lines[i] }
		else
			out[#out + 1] = { bad = true, line = lines[i] }
		end
	end
	return out
end
BB.logged = {}
local function bb_orders_get(turn)
	local list, reason = bb_read_orders(turn)
	if list then
		if not BB.logged["L" .. tostring(turn)] then
			BB.logged["L" .. tostring(turn)] = true
			bb_log("ORDERS loaded t" .. tostring(turn) .. " n=" .. #list)
			for _, it in ipairs(list) do bb_log("ORDER LINE " .. it.line) end
		end
	elseif reason ~= "missing" then
		if not BB.logged["I" .. tostring(turn)] then
			BB.logged["I" .. tostring(turn)] = true
			bb_log("ORDERS incomplete t" .. tostring(turn))
		end
	end
	return list
end

local function bb_dist(x1, y1, x2, y2) return math.floor(math.sqrt((x1 - x2) ^ 2 + (y1 - y2) ^ 2) + 0.5) end
local function bb_world() return scripting.game_interface:model():world() end

local function bb_armies(world, key)
	local out = {}
	pcall(function()
		local list = world:faction_by_key(key):military_force_list()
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
				local ap = nil
				pcall(function() ap = ch:action_points_remaining_percent() end)
				local dx, dy = nil, nil
				pcall(function() dx = ch:display_position_x(); dy = ch:display_position_y() end)
				local reg, rname = nil, nil
				pcall(function() reg = (ch:has_region() == true) end)
				pcall(function() rname = ch:region():name() end)
				return { cqi = ch:cqi(), x = ch:logical_position_x(), y = ch:logical_position_y(), units = mf:unit_list():num_items(), fn = fn, sn = sn, gen = gen, ins = ins, ap = ap,
					dx = dx, dy = dy, reg = reg, rname = rname }
			end)
			if ok and info then out[#out + 1] = info end
		end
	end)
	return out
end

local function bb_armies_field(world, key)
	local list = {}
	for _, a in ipairs(bb_armies(world, key)) do
		if a.gen then list[#list + 1] = a end
	end
	table.sort(list, function(p, q) if p.units ~= q.units then return p.units > q.units end return p.cqi < q.cqi end)
	local parts = {}
	for i = 1, math.min(#list, 8) do
		local a = list[i]
		parts[#parts + 1] = tostring(a.cqi) .. ":" .. tostring(a.units) .. "@" .. tostring(a.x) .. "," .. tostring(a.y)
	end
	if #parts == 0 then return "none" end
	return table.concat(parts, ";")
end
local function bb_main_army(world, key)
	local best = nil
	for _, a in ipairs(bb_armies(world, key)) do
		if a.gen then
			if not best or a.units > best.units or (a.units == best.units and best.ins and not a.ins) then best = a end
		end
	end
	return best
end

local function bb_num(k)
	if k == nil then return nil end
	k = tostring(k)
	if k == "" then return nil end
	return string.match(k, "(%d+)$") or k
end
local function bb_lookup(key, a)
	local fn, sn = bb_num(a.fn), bb_num(a.sn)
	if not fn then
		if a.dx and a.dy then return "faction:" .. key .. ",x:" .. tostring(a.dx) .. ",y:" .. tostring(a.dy) .. ",r:2" end
		return "character_cqi:" .. tostring(a.cqi)
	end
	local s = "faction:" .. key .. ",forename:" .. fn
	if sn then s = s .. ",surname:" .. sn end
	return s
end
local function bb_region_pos(world, region)
	local r = nil
	pcall(function()
		local reg = world:region_manager():region_by_key(region)
		local s = reg:settlement()
		local owner = "?"
		pcall(function() owner = reg:owning_faction():name() end)
		r = { x = s:logical_position_x(), y = s:logical_position_y(), owner = owner }
	end)
	local t = BB.region_tab[region]
	if r and t and (math.abs(r.x - t.lx) > 1 or math.abs(r.y - t.ly) > 1) and not BB.posdiff_logged[region] then
		BB.posdiff_logged[region] = true
		bb_log("POSDIFF " .. region .. " runtime=" .. r.x .. "," .. r.y .. " map_file=" .. t.lx .. "," .. t.ly)
	end
	if not r and t then
		r = { x = t.lx, y = t.ly, owner = "?", from_file = true }
	end
	return r
end

local bb_wars
local function bb_lm_region(r)
	if not r then return nil end
	local lm = BB.landmass_region[r]
	if lm then return lm end
	local pv = BB.region_province[r]
	if pv then return BB.landmass_province[pv] end
	return nil
end
local function bb_lm_army(a)
	if a.reg == false then return "sea" end
	return bb_lm_region(a.rname)
end

local function bb_reach(a_lm, r_lm)
	if not a_lm or not r_lm or a_lm == "sea" then return "unknown" end
	if a_lm == r_lm then return "same" end
	local k = a_lm .. ">" .. r_lm
	if BB.sea and BB.sea_routes[k] then return "sea", k end
	return "none"
end

local function bb_targets(world, wars, army)
	local all = {}
	for _, k in ipairs(wars) do
		pcall(function()
			local rl = world:faction_by_key(k):region_list()
			for i = 0, rl:num_items() - 1 do
				pcall(function()
					local reg = rl:item_at(i)
					local s = reg:settlement()
					if bb_reach(bb_lm_army(army), bb_lm_region(reg:name())) ~= "none" then
						all[#all + 1] = { region = reg:name(), owner = k, d = bb_dist(army.x, army.y, s:logical_position_x(), s:logical_position_y()) }
					end
				end)
			end
		end)
	end
	table.sort(all, function(a, b) return a.d < b.d end)
	local out = {}
	for i = 1, math.min(5, #all) do out[i] = all[i] end
	return out
end

BB.march_steps = { 3, 5, 8 }
BB.march_near, BB.march_far = 6, 12
BB.follow = { orders = 0, reached = 0, closer = 0, elsewhere = 0 }

local function bb_march_tile(army, pos, try)
	local dx, dy = army.x - pos.x, army.y - pos.y
	local d = math.sqrt(dx * dx + dy * dy)
	if d < 0.5 then return pos.x, pos.y end
	local step = BB.march_steps[((try or 0) % #BB.march_steps) + 1]
	if step > d then step = d end
	return math.floor(pos.x + dx / d * step + 0.5), math.floor(pos.y + dy / d * step + 0.5)
end

local bb_march_issue

local function bb_news(key, item)
	local F = BB.f[key]
	if F then F.news[#F.news + 1] = item end
end

local function bb_walk_note(x, y, lm)
	if not x or not y or lm == "sea" then return end
	local k = tostring(x) .. "," .. tostring(y)
	if BB.walk[k] == nil then
		if BB.walk_n >= BB.walk_cap then return end
		BB.walk_n = BB.walk_n + 1
		BB.walk[k] = lm or "?"
		BB.walk_dirty = true
	elseif BB.walk[k] == "?" and lm then
		BB.walk[k] = lm
		BB.walk_dirty = true
	end
end

local function bb_snap(tx, ty, lm)
	local best, bx, by, bk = nil, nil, nil, nil
	for k, l in pairs(BB.walk) do
		if lm == nil or l == lm or l == "?" then
			local x, y = string.match(k, "^(%-?%d+),(%-?%d+)$")
			if x then
				x, y = tonumber(x), tonumber(y)
				local d = bb_dist(tx, ty, x, y)
				if d <= BB.snap_max and (not best or d < best or (d == best and k < bk)) then best, bx, by, bk = d, x, y, k end
			end
		end
	end
	if best then return bx, by, true end
	return tx, ty, false
end

local function bb_snap_for(army, tx, ty, lm)
	local sx, sy, sn = bb_snap(tx, ty, lm)
	if sn and bb_dist(sx, sy, army.x, army.y) <= 1 and bb_dist(tx, ty, army.x, army.y) > 1 then return tx, ty, false end
	return sx, sy, sn
end
local function bb_walk_save()
	if not BB.walk_dirty then return end
	local keys = {}
	for k in pairs(BB.walk) do keys[#keys + 1] = k end
	table.sort(keys)
	local t = {}
	for _, k in ipairs(keys) do
		local x, y = string.match(k, "^(%-?%d+),(%-?%d+)$")
		if x then t[#t + 1] = "t_" .. x .. "_" .. y .. "=" .. BB.walk[k] end
	end
	if bb_atomic("walk_tiles", table.concat(t, "\n") .. "\n") then BB.walk_dirty = false end
end
local function bb_walk_load()
	local kv = bb_kv_read("walk_tiles")
	local n = 0
	if kv then
		for k, v in pairs(kv) do
			local x, y = string.match(k, "^t_(%d+)_(%d+)$")
			if x and BB.walk_n < BB.walk_cap then BB.walk[x .. "," .. y] = v; BB.walk_n = BB.walk_n + 1; n = n + 1 end
		end
	end
	bb_log("WALK tiles loaded: " .. n)
end

local function bb_regions_load()
	local n, nlm, nprov, ncross, npos, npairs = 0, 0, 0, 0, 0, 0
	local seen = {}
	pcall(function()
		local f = io.open(BB.dir .. "regions.txt", "r")
		if not f then return end
		for l in f:lines() do
			local w = {}
			for x in string.gmatch(l, "%S+") do w[#w + 1] = x end
			if w[1] == "PROV" and w[3] then
				BB.landmass_province[w[2]] = w[3]; nprov = nprov + 1
			elseif w[1] == "CROSS" and w[6] then
				local k = w[2] .. ">" .. w[3]
				local r = { sea = nil, via = w[4], a = w[5], b = w[6], n = tonumber(w[7]) or 1 }
				ncross = ncross + 1
				if not BB.sea_routes[k] then BB.sea_routes[k] = r; npairs = npairs + 1 end
				local k2 = w[3] .. ">" .. w[2]
				if not BB.sea_routes[k2] then BB.sea_routes[k2] = { sea = nil, via = w[4], a = w[6], b = w[5], n = r.n } end
			elseif w[1] and w[3] and string.match(w[3], "^%d$") then
				BB.region_province[w[1]] = w[2]
				if w[3] == "1" then BB.region_port[w[1]] = true end
				if w[4] and w[4] ~= "-" then BB.landmass_region[w[1]] = w[4]; if not seen[w[4]] then seen[w[4]] = true; nlm = nlm + 1 end end
				if tonumber(w[5]) and tonumber(w[6]) then
					BB.region_tab[w[1]] = { lx = tonumber(w[5]), ly = tonumber(w[6]), dx = tonumber(w[7]), dy = tonumber(w[8]) }
					npos = npos + 1
				end
				n = n + 1
			end
		end
		f:close()
	end)
	bb_log("REGIONS regions.txt rows=" .. n .. " landmasses=" .. nlm .. " positions=" .. npos .. " province_fallbacks=" .. nprov .. " crossing_candidates=" .. ncross .. " landmass_pairs=" .. npairs ..
		((n == 0) and " (file missing or empty: every order is allowed, reach=unknown)" or ""))
end

local function bb_promote(key, owner, stance)
	local ok, err = pcall(function() scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(key, owner, stance) end)
	bb_log("STANCE promote " .. key .. " -> " .. owner .. " " .. stance .. " ok=" .. tostring(ok) .. (ok and "" or (" " .. tostring(err))))
	return ok
end
local function bb_stance_on(key, M)
	if not M or not BB.is_brain[key] or (M.verb ~= "take" and M.verb ~= "march") or not M.owner or M.owner == "?" or M.promoted == 1 then return end
	if bb_promote(key, M.owner, BB.take_stance) then M.promoted = 1 end
end
local function bb_stance_off(key, M)
	if M and M.promoted == 1 and M.owner and M.owner ~= "?" then
		M.promoted = 0
		local ok, err = pcall(function() scripting.game_interface:cai_strategic_stance_manager_clear_all_promotions_between_factions(key, M.owner) end)
		bb_log("STANCE clear " .. key .. " -> " .. M.owner .. " ok=" .. tostring(ok) .. (ok and "" or (" " .. tostring(err))))
	end
end
local function bb_order_cancel(key, why)
	local F = BB.f[key]
	if not F or not F.march then return end
	local M = F.march
	bb_stance_off(key, M)
	bb_news(key, "order_cancelled:" .. tostring(M.region) .. ":" .. why)
	bb_log("ORDER_CANCELLED " .. key .. " verb=" .. tostring(M.verb) .. " region=" .. tostring(M.region) .. " cqi=" .. tostring(M.cqi) .. " why=" .. why)
	F.march = nil
end

local function bb_order_reassign(key, gone_cqi, why)
	local F = BB.f[key]
	local M = F and F.march
	if not M then return false end
	local best = nil
	for _, a in ipairs(bb_armies(bb_world(), key)) do
		if a.gen and a.cqi ~= gone_cqi and a.reg ~= false then
			if not best then best = a
			elseif best.ins and not a.ins then best = a
			elseif best.ins == a.ins and a.units > best.units then best = a end
		end
	end
	if not best then bb_order_cancel(key, "no_general_left"); return false end
	bb_log("ORDER_MOVED " .. key .. " verb=" .. tostring(M.verb) .. " region=" .. tostring(M.region) .. " from cqi=" .. tostring(gone_cqi) .. " to cqi=" .. best.cqi .. " why=" .. tostring(why))
	bb_news(key, "order_moved:" .. tostring(M.region) .. ":")
	M.cqi, M.stall, M.state, M.tx, M.ty, M.d0, M.counted = best.cqi, 0, "NEW", nil, nil, nil, true
	return true
end

local function bb_roster(key, turn)
	local F = BB.f[key]
	if not F then return end
	local tk = tostring(turn)
	if F.roster_turn == tk then return end
	F.roster_turn = tk
	local now, arm, ids = {}, bb_armies(bb_world(), key), {}
	for _, a in ipairs(arm) do
		now[a.cqi] = { x = a.x, y = a.y, units = a.units, gen = a.gen }
		ids[#ids + 1] = a.cqi
		bb_walk_note(a.x, a.y, bb_lm_army(a))
	end
	table.sort(ids)
	local gone = {}
	if F.roster then
		for cqi in pairs(F.roster) do if not now[cqi] then gone[#gone + 1] = cqi end end
		table.sort(gone)
	end
	for _, cqi in ipairs(gone) do
		local old = F.roster[cqi]
		local why = "destroyed_or_left_without_general"
		for ncqi, n in pairs(now) do
			if bb_dist(old.x, old.y, n.x, n.y) <= 2 then
				local was = F.roster[ncqi]
				if was and n.units > was.units then why = "merged_into:" .. ncqi; break end
				if not was then why = "replaced_by:" .. ncqi; break end
			end
		end
		bb_log("FORCE_GONE " .. key .. " cqi=" .. cqi .. " last=" .. old.x .. "," .. old.y .. " units=" .. old.units .. " why=" .. why .. " turn=" .. tk)
		bb_news(key, "force_gone:" .. cqi .. ":" .. why)
		if F.march and F.march.cqi == cqi then bb_order_reassign(key, cqi, why) end
	end
	F.roster = now
	bb_log("ROSTER " .. key .. " turn=" .. tk .. " n=" .. #ids .. " cqis=" .. table.concat(ids, ","))
	bb_walk_save()
end

local function bb_order_aim(key, why)
	local F = BB.f[key]
	if not F or not F.march then return nil, "no march" end
	local M = F.march
	local world = bb_world()
	local pos = bb_region_pos(world, M.region)
	if not pos then bb_log("MARCH " .. why .. " " .. key .. ": no position for " .. M.region); return nil, "no position" end
	local army = nil
	if M.cqi then
		for _, a in ipairs(bb_armies(world, key)) do if a.cqi == M.cqi and a.gen then army = a end end
		if not army then
			bb_log("ORDER general missing " .. key .. " cqi=" .. tostring(M.cqi))
			if not bb_order_reassign(key, M.cqi, "missing_at_issue") then return nil, "cancelled" end
			M = F.march
			for _, a in ipairs(bb_armies(world, key)) do if a.cqi == M.cqi and a.gen then army = a end end
		end
	else
		army = bb_main_army(world, key)
	end
	if not army then bb_log("MARCH " .. why .. " " .. key .. ": no general's army"); return nil, "no army" end
	M.cqi = army.cqi
	local dcity = bb_dist(army.x, army.y, pos.x, pos.y)
	local near = (M.verb == "guard") and BB.guard_near or BB.march_near
	if M.arrived and dcity > math.max(BB.march_far, near) then
		M.arrived = false
		bb_log("MARCH resumed " .. key .. " army cqi=" .. tostring(army.cqi) .. " is " .. dcity .. " from " .. M.region)
	end
	if not M.arrived and dcity <= near and army.reg ~= false then
		M.arrived = true
		M.state = "ARRIVED"
		bb_log("MARCH arrived " .. key .. " army cqi=" .. tostring(army.cqi) .. " is " .. dcity .. " from " .. M.region .. ": no more orders (" .. tostring(M.verb) .. ")")
	end
	if M.arrived then return nil, "arrived" end
	local tx, ty = bb_march_tile(army, pos, (M.verb == "guard") and 0 or M.try)
	local sx, sy, snapped = bb_snap_for(army, tx, ty, bb_lm_region(M.region))
	return { army = army, pos = pos, dcity = dcity, tx = sx, ty = sy, s = bb_lookup(key, army), snapped = snapped }
end

local function bb_homes(world, key)
	local out = {}
	pcall(function()
		local rl = world:faction_by_key(key):region_list()
		for i = 0, rl:num_items() - 1 do
			pcall(function()
				local reg = rl:item_at(i)
				local s = reg:settlement()
				out[#out + 1] = { region = reg:name(), x = s:logical_position_x(), y = s:logical_position_y() }
			end)
		end
	end)
	return out
end
local bb_h_phase
local function bb_side_phase(key)
	if not BB.f[key] then return end
	local turn = BB.cur_turn
	bb_roster(key, turn)
	pcall(bb_h_phase, key, turn)
end

local function bb_order_check(key, F, a, v)
	local M = F.march
	if not M then return end
	if v == "elsewhere" then M.stall = (M.stall or 0) + 1 else M.stall = 0 end
	if M.stall >= BB.stall_max then
		bb_order_cancel(key, "stalled")
		return
	end
	M.state = (v == "elsewhere") and "STALLED" or "LEG"
	bb_log("ORDER " .. key .. " verb=" .. tostring(M.verb) .. " region=" .. tostring(M.region) .. " turn_end " .. v .. " state=" .. M.state .. " stall=" .. tostring(M.stall))
end

bb_march_issue = function(key, why, plain)
	local F = BB.f[key]
	if not F or not F.march then return "no march" end
	if BB.is_brain[key] and why ~= "phase" then
		if F.q_turn ~= BB.turn then
			F.q_turn = BB.turn
			bb_log("ORDER queued " .. key .. " verb=" .. tostring(F.march.verb) .. " region=" .. tostring(F.march.region) .. " (" .. why .. ")")
		end
		return "queued"
	end
	local aim, reason = bb_order_aim(key, why)
	if not aim then return reason end
	local M = F.march
	local army, pos, dcity, tx, ty, s = aim.army, aim.pos, aim.dcity, aim.tx, aim.ty, aim.s
	M.d0, M.tx, M.ty, M.counted, M.state = bb_dist(army.x, army.y, tx, ty), tx, ty, false, "LEG"
	if plain then F.march_now_turn = BB.turn end
	local ok2, e2 = pcall(function() scripting.game_interface:move_to(s, tx, ty, true) end)
	bb_log("MARCH " .. why .. " " .. key .. " army cqi=" .. tostring(army.cqi) .. " units=" .. tostring(army.units) .. " in_city=" .. tostring(army.ins) .. " at " .. army.x .. "," .. army.y ..
		" -> " .. M.region .. " at " .. pos.x .. "," .. pos.y .. " owner=" .. pos.owner .. " dist=" .. dcity .. " aim=" .. tx .. "," .. ty .. " snapped=" .. tostring(aim.snapped) ..
		" lookup=" .. s .. " move ok=" .. tostring(ok2) .. (ok2 and "" or (" " .. tostring(e2))))
	return ok2
end

local function bb_h_order(key, F, verb, region, words)
	local world = bb_world()
	local pos = bb_region_pos(world, region)
	local owner = pos and pos.owner or "?"
	if verb == "guard" then
		local M = F.march
		if M then
			bb_stance_off(key, M)
			if M.owner and M.owner ~= "?" then bb_promote(key, M.owner, BB.hold_stance) end
			bb_log("HOLD " .. key .. ": main enemy " .. tostring(M.owner) .. " kept at " .. BB.hold_stance .. "; aim " .. tostring(M.region) .. " dropped")
			F.march = nil
		else
			bb_log("HOLD " .. key .. ": no main enemy")
		end
		return "hold"
	end
	if owner == "?" or owner == key then
		bb_log("ORDER_REFUSED " .. key .. " verb=" .. verb .. " region=" .. region .. " why=" .. (owner == key and "own_city" or "no_such_region"))
		bb_news(key, "order_refused:" .. region .. ":" .. (owner == key and "own_city" or "no_such_region"))
		return "refused"
	end
	if verb == "take" then
		local at = false
		for _, k in ipairs((bb_wars(world, key))) do if k == owner then at = true end end
		if not at then
			bb_log("ORDER_REFUSED " .. key .. " verb=take region=" .. region .. " why=not_at_war_with_owner")
			bb_news(key, "order_refused:" .. region .. ":not_at_war_with_owner")
			return "refused"
		end
	end
	local old = F.march
	if old and old.owner ~= owner then bb_stance_off(key, old) end
	local M = { verb = verb, region = region, owner = owner, state = "AIM", since = BB.cur_turn }
	for i = 4, #(words or {}) do
		local a = string.match(words[i], "^army=(%d+)$")
		local t = string.match(words[i], "^turns=(%d+)$")
		if a then M.army = tonumber(a) end
		if t then M.turns = tonumber(t) end
	end
	if old and old.region == region then M.best, M.still = old.best, old.still end
	if old and old.owner == owner then M.promoted = old.promoted end
	F.march = M
	F.march_turn = (not BB.plain_now) and BB.cur_turn or nil
	bb_log("ORDER_NEW " .. key .. " verb=" .. verb .. " region=" .. region .. " owner=" .. owner .. ((M.army or M.turns) and (" army=" .. tostring(M.army) .. " turns=" .. tostring(M.turns)) or ""))
	bb_stance_on(key, M)
	return "aim"
end
function bb_h_phase(key, turn)
	local F = BB.f[key]
	local world = bb_world()
	local list = bb_armies(world, key)
	local parts = {}
	for _, a in ipairs(list) do
		local own = "?"
		if a.rname then local p = bb_region_pos(world, a.rname); own = p and p.owner or "?" end
		parts[#parts + 1] = a.cqi .. ":" .. a.units .. "@" .. a.x .. "," .. a.y .. ":" .. tostring(a.rname) .. ":" .. own .. ":" .. (a.ins and "city" or "field") .. (a.gen and "" or ":colonel")
	end
	bb_log("ARMIES " .. key .. " turn=" .. tostring(turn) .. " n=" .. #list .. " " .. table.concat(parts, ";"))
	local M = F.march
	if not M then return end
	local pos = bb_region_pos(world, M.region)
	if not pos then return end
	local dmin = nil
	for _, a in ipairs(list) do
		if a.gen then
			local d = bb_dist(a.x, a.y, pos.x, pos.y)
			if not dmin or d < dmin then dmin = d end
		end
	end
	if not dmin then bb_log("AIM " .. key .. " " .. M.region .. ": no general's army"); return end
	if M.best == nil or dmin < M.best then M.best, M.still = dmin, 0 else M.still = (M.still or 0) + 1 end
	bb_log("AIM " .. key .. " " .. M.region .. " owner=" .. M.owner .. " nearest=" .. dmin .. " best=" .. M.best .. " turns_without_progress=" .. M.still)
end
local function bb_order_new(w, verb)
	local key, region = w[1], w[3]
	local F = BB.f[key or ""]
	if not F then return "not a ruler" end
	if not region then return "no region" end
	return bb_h_order(key, F, verb, region, w)
end

local function bb_apply(line)
	local w = {}
	for x in string.gmatch(line, "%S+") do w[#w + 1] = x end
	local gi = scripting.game_interface
	local calls = {
		declare_war = function() return gi:force_declare_war(w[1], w[3]) end,
		make_peace = function() return gi:force_make_peace(w[1], w[3]) end,
		march = function() return bb_order_new(w, "march") end,
		take = function() return bb_order_new(w, "take") end,
		guard = function() return bb_order_new(w, "guard") end,
		hold = function()
			local F = BB.f[w[1] or ""]
			if not F then return "not a ruler" end
			if F.march then
				bb_stance_off(w[1], F.march)
				bb_log("ORDER hold " .. w[1] .. ": the standing " .. tostring(F.march.verb) .. " order to " .. tostring(F.march.region) .. " is cancelled")
				F.march = nil
			else
				bb_log("ORDER hold " .. w[1] .. ": no standing order")
			end
			return "held"
		end,
		block_peace = function() local a = gi:force_diplomacy(w[1], w[3], "peace", false, false); local b = gi:force_diplomacy(w[3], w[1], "peace", false, false); return tostring(a) .. "/" .. tostring(b) end,
		allow_peace = function() local a = gi:force_diplomacy(w[1], w[3], "peace", true, true); local b = gi:force_diplomacy(w[3], w[1], "peace", true, true); return tostring(a) .. "/" .. tostring(b) end,
		block_war = function() local a = gi:force_diplomacy(w[1], w[3], "war", false, false); local b = gi:force_diplomacy(w[3], w[1], "war", false, false); return tostring(a) .. "/" .. tostring(b) end,
		allow_war = function() local a = gi:force_diplomacy(w[1], w[3], "war", true, true); local b = gi:force_diplomacy(w[3], w[1], "war", true, true); return tostring(a) .. "/" .. tostring(b) end,
	}
	local fn = calls[w[2] or ""]
	if not fn then bb_log("unknown action: " .. line); return end
	local ok, res = pcall(fn)
	bb_log("APPLIED: " .. line .. " | ok=" .. tostring(ok) .. " result=" .. tostring(res))
	local F = BB.f[w[1] or ""]
	if ok and F and w[3] then
		if w[2] == "declare_war" then F.tracked[w[3]] = true; F.ordered[w[3]] = true; F.decl = F.decl or {}; F.decl[w[3]] = true end
		if w[2] == "make_peace" then F.tracked[w[3]] = nil; F.ordered[w[3]] = true; F.news[#F.news + 1] = "peace_signed:" .. w[3] .. ":" end
		if w[2] == "make_peace" and F.march and F.march.owner == w[3] then
			bb_log("MARCH ended " .. w[1] .. ": peace with " .. w[3] .. ", the owner of " .. F.march.region); bb_stance_off(w[1], F.march); F.march = nil
		end
		local G = BB.f[w[3]]
		if w[2] == "make_peace" and G and G.march and G.march.owner == w[1] then
			bb_log("MARCH ended " .. w[3] .. ": peace with " .. w[1] .. ", the owner of " .. G.march.region); bb_stance_off(w[3], G.march); G.march = nil
		end
	end
end

local function bb_apply_item(it, plain)
	if BB.done[it.id] then return false end
	BB.done[it.id] = true
	bb_applied_add(it.id)
	bb_log("APPLY start " .. it.id)
	BB.plain_now = plain and true or false
	local ok, err = pcall(bb_apply, it.rest)
	BB.plain_now = false
	if ok then bb_log("APPLY done " .. it.id) else bb_log("APPLY failed " .. it.id .. ": " .. tostring(err)) end
	return true
end

bb_wars = function(world, key)
	local F = BB.f[key]
	local me = world:faction_by_key(key)
	local game, n_game = "?", "?"
	pcall(function() game = tostring(me:at_war()) end)
	pcall(function() n_game = tostring(me:num_factions_in_war_with()) end)
	local wars = {}
	local ok, err = pcall(function()
		local td = me:treaty_details()
		if type(td) ~= "table" then error("treaty_details gave " .. type(td)) end
		for k, v in pairs(td) do
			if type(v) == "table" then
				for _, x in pairs(v) do
					if x == "current_treaty_at_war" then wars[#wars + 1] = tostring(k); break end
				end
			end
		end
	end)
	local source = "game"
	if ok and BB.uprising and n_game ~= "?" then
		local have = {}
		for _, k in ipairs(wars) do have[k] = true end
		local ups = {}
		for u, _ in pairs(BB.uprising) do ups[#ups + 1] = u end
		table.sort(ups)
		for _, u in ipairs(ups) do
			if not have[u] and #wars < tonumber(n_game) then
				local alive = false
				pcall(function() local fu = world:faction_by_key(u); alive = (fu:region_list():num_items() > 0) or (fu:military_force_list():num_items() > 0) end)
				if alive then wars[#wars + 1] = u; have[u] = true; source = "game+uprising" end
			end
		end
	end
	if not ok then
		bb_log("treaty_details failed for " .. key .. ", using the tracked list: " .. tostring(err))
		wars = {}
		for k, v in pairs(F.tracked) do if v then wars[#wars + 1] = k end end
		source = "tracked"
	end
	table.sort(wars)
	local count_ok = (n_game == "?") or (tostring(#wars) == n_game)
	local yesno_ok = (game == "?") or ((#wars > 0) == (game == "true"))
	local check = (count_ok and yesno_ok) and "ok" or "mismatch"
	return wars, source, game, n_game, check
end

local function bb_state(context, turn, key)
	local ok, err = pcall(function()
		local F = BB.f[key]
		local world = context:faction():model():world()
		local wars, source, game, n_game, check = bb_wars(world, key)
		if BB.gone_turn ~= turn then
			BB.gone_turn = turn
			BB.alive = BB.alive or {}
			BB.gone_now = BB.gone_now or {}
			local seen, okl, errl = {}, nil, nil
			okl, errl = pcall(function()
				local fl = world:faction_list()
				for i = 0, fl:num_items() - 1 do
					local fx = fl:item_at(i)
					local nm, nr, nf = fx:name(), nil, nil
					seen[nm] = true
					pcall(function() nr = fx:region_list():num_items() end)
					pcall(function() nf = fx:military_force_list():num_items() end)
					if nr ~= nil and nf ~= nil then
						if nr > 0 or nf > 0 then
							if BB.gone_now[nm] then
								BB.gone_now[nm] = nil
								bb_log("FACTION_BACK " .. nm .. " regions=" .. nr .. " forces=" .. nf .. " turn=" .. tostring(turn))
								for _, rk in ipairs(BB.rulers) do bb_news(rk, "faction_back:" .. nm .. ":") end
							end
							BB.alive[nm] = true
						elseif BB.alive[nm] and not BB.gone_now[nm] then
							BB.gone_now[nm] = true
							bb_log("FACTION_GONE " .. nm .. ": no regions and no armies left, turn=" .. tostring(turn))
							for _, rk in ipairs(BB.rulers) do bb_news(rk, "faction_gone:" .. nm .. ":") end
						end
					end
				end
			end)
			if okl then
				for nm, _ in pairs(BB.alive) do
					if not seen[nm] and not BB.gone_now[nm] then
						BB.gone_now[nm] = true
						bb_log("FACTION_GONE " .. nm .. ": no longer in the world's faction list, turn=" .. tostring(turn))
						for _, rk in ipairs(BB.rulers) do bb_news(rk, "faction_gone:" .. nm .. ":") end
					end
				end
			else
				bb_log("FACTION_SCAN failed: " .. tostring(errl))
			end
		end
		local n_regions, n_forces = "?", "?"
		pcall(function() n_regions = world:faction_by_key(key):region_list():num_items() end)
		pcall(function() n_forces = world:faction_by_key(key):military_force_list():num_items() end)
		if n_regions == 0 and n_forces == 0 then
			check = "gone"
			if not F.gone_logged then F.gone_logged = true; bb_log("FACTION_GONE " .. key .. ": no regions and no armies left") end
		end
		local ldr = "?"
		pcall(function()
			local fn = world:faction_by_key(key):faction_leader():get_forename()
			if fn ~= nil and tostring(fn) ~= "" then ldr = string.gsub(tostring(fn), "%s", "_") end
		end)
		if ldr ~= "?" then
			if F.leader and F.leader ~= ldr then
				bb_log("LEADER_CHANGED faction=" .. key .. " old=" .. F.leader .. " new=" .. ldr .. " turn=" .. tostring(turn))
				for _, rk2 in ipairs(BB.rulers) do bb_news(rk2, "leader_changed:" .. key .. ":" .. ldr) end
			end
			F.leader = ldr
		end
		if check == "gone" and not F.fell then
			F.fell = true
			bb_log("RULER_FELL faction=" .. key .. " turn=" .. tostring(turn))
			for _, rk2 in ipairs(BB.rulers) do if rk2 ~= key then bb_news(rk2, "ruler_fell:" .. key .. ":") end end
		end
		local now = {}
		for _, k in ipairs(wars) do now[k] = true end
		if F.decl then
			for k, _ in pairs(F.decl) do
				if now[k] then
					F.news[#F.news + 1] = "war_declared:" .. k .. ":"
				else
					F.news[#F.news + 1] = "war_failed:" .. k .. ":"
					F.tracked[k] = nil
					bb_log("DECLARE_FAILED " .. key .. " on " .. k .. ": not in the game's war list (source=" .. source .. ")")
				end
			end
			F.decl = nil
		end
		if F.last_wars and check == "ok" then
			for _, k in ipairs(wars) do
				if not F.last_wars[k] and not F.ordered[k] then F.news[#F.news + 1] = "war_begun:" .. k .. ":" end
			end
			local ended = {}
			for k, _ in pairs(F.last_wars) do if not now[k] and not F.ordered[k] then ended[#ended + 1] = k end end
			table.sort(ended)
			for _, k in ipairs(ended) do F.news[#F.news + 1] = "war_ended:" .. k .. ":" end
		end
		if F.march and check ~= "gone" and F.march.verb ~= "guard" then
			local pos = bb_region_pos(world, F.march.region)
			if pos and pos.owner == key then
				F.news[#F.news + 1] = "city_taken:" .. F.march.region .. ":"
				bb_log("MARCH done " .. key .. ": " .. F.march.region .. " is now its own"); bb_stance_off(key, F.march); F.march = nil
			elseif pos and pos.owner ~= F.march.owner then
				bb_log("MARCH ended " .. key .. ": " .. F.march.region .. " changed hands to " .. pos.owner); bb_stance_off(key, F.march); F.march = nil
			elseif not now[F.march.owner] then
				bb_log("MARCH ended " .. key .. ": no longer at war with " .. F.march.owner); bb_stance_off(key, F.march); F.march = nil
			end
		end
		local army_s, tg = "none", {}
		local armies_s = "none"
		if check ~= "gone" then
			local okA, vA = pcall(bb_armies_field, world, key)
			if okA then armies_s = vA else bb_log("armies field failed for " .. key .. ": " .. tostring(vA)) end
			local army = bb_main_army(world, key)
			if army then
				army_s = army.units .. "@" .. army.x .. "," .. army.y
				bb_log("ARMY " .. key .. " main army cqi=" .. tostring(army.cqi) .. " units=" .. army.units .. " at " .. army.x .. "," .. army.y .. " in_city=" .. tostring(army.ins))
				if #wars > 0 then tg = bb_targets(world, wars, army) end
				if F.march then
					local pos = bb_region_pos(world, F.march.region)
					local mine = nil
					for _, a in ipairs(bb_armies(world, key)) do if a.cqi == F.march.cqi then mine = a end end
					if pos and mine then bb_log("MARCH status " .. key .. " army cqi=" .. mine.cqi .. " at " .. mine.x .. "," .. mine.y .. " dist to " .. F.march.region .. "=" .. bb_dist(mine.x, mine.y, pos.x, pos.y)) end
				end
			end
		end
		local ts = {}
		for _, t in ipairs(tg) do ts[#ts + 1] = t.region .. ":" .. t.owner .. ":" .. t.d end
		local ev = {}
		for _, e in ipairs(F.news) do ev[#ev + 1] = e end
		BB.seq = BB.seq + 1
		bb_log("STATE turn=" .. tostring(turn) .. " | faction=" .. key .. " | at_war=" .. table.concat(wars, ",") .. " | events=" .. table.concat(ev, ";") ..
			" | army=" .. army_s .. " | armies=" .. armies_s .. " | targets=" .. table.concat(ts, ",") .. " | march=" .. (F.march and F.march.region or "none") .. " | check=" .. check ..
			" | load=" .. tostring(BB.load_id) .. " | seq=" .. tostring(BB.seq) .. " | leader=" .. ldr)
		bb_log("STATE_META turn=" .. tostring(turn) .. " faction=" .. key .. " wars_source=" .. source .. " game_at_war=" .. game .. " n_game=" .. n_game .. " n_list=" .. tostring(#wars) .. " leader_events=" .. tostring(F.leader_events) .. " regions=" .. tostring(n_regions) .. " forces=" .. tostring(n_forces))
		if check ~= "gone" then
			F.news = {}
		end
		if check == "ok" then
			F.last_wars = now
			F.ordered = {}
		end
		F.leader_events = 0
	end)
	if not ok then bb_log("state failed for " .. key .. ": " .. tostring(err)) end
end

local function bb_freeze(context)
	local n, bad = 0, 0
	local gi = scripting.game_interface
	local list = context:faction():model():world():faction_list()
	for _, me in ipairs(BB.brains) do
		for i = 0, list:num_items() - 1 do
			local other = list:item_at(i):name()
			if other ~= me then
				for _, kind in ipairs({ "war", "peace", "join war" }) do
					local ok1 = pcall(function() gi:force_diplomacy(me, other, kind, false, false) end)
					local ok2 = pcall(function() gi:force_diplomacy(other, me, kind, false, false) end)
					n = n + 2
					if not ok1 then bad = bad + 1 end
					if not ok2 then bad = bad + 1 end
				end
			end
		end
	end
	bb_log("FREEZE war and peace off for " .. table.concat(BB.brains, ",") .. " with every other faction: calls=" .. n .. " failed=" .. bad)
end

local function bb_bystander(context, me)
	local gi = scripting.game_interface
	local ends = {}
	for _, k in ipairs(BB.player_start_wars) do ends[#ends + 1] = k end
	if BB.seat_moved then
		local okw, wars = pcall(function() return (bb_wars(context:faction():model():world(), me)) end)
		if okw and type(wars) == "table" then
			for _, k in ipairs(wars) do ends[#ends + 1] = k end
			bb_log("AUTOPLAY the player's wars at the start: " .. (#wars > 0 and table.concat(wars, ",") or "none"))
		else
			bb_log("AUTOPLAY the player's wars could not be read: " .. tostring(wars))
		end
	end
	for _, k in ipairs(ends) do
		local ok, res = pcall(function() return gi:force_make_peace(me, k) end)
		bb_log("AUTOPLAY peace for the player with " .. k .. ": ok=" .. tostring(ok) .. " " .. tostring(res))
	end
	local n, bad = 0, 0
	local list = context:faction():model():world():faction_list()
	for i = 0, list:num_items() - 1 do
		local other = list:item_at(i):name()
		if other ~= me then
			for _, kind in ipairs(BB.diplo_types) do
				local ok1 = pcall(function() gi:force_diplomacy(other, me, kind, false, false) end)
				local ok2 = pcall(function() gi:force_diplomacy(me, other, kind, false, false) end)
				n = n + 2
				if not ok1 then bad = bad + 1 end
				if not ok2 then bad = bad + 1 end
			end
		end
	end
	bb_log("AUTOPLAY bystander: every diplomacy type off between " .. me .. " and every other faction: calls=" .. n .. " failed=" .. bad)
end

local function bb_on(event, fn)
	local ok, err = pcall(function()
		scripting.AddEventCallBack(event, function(context)
			local ok2, err2 = pcall(fn, context)
			if not ok2 then bb_log(event .. " handler error: " .. tostring(err2)) end
		end)
	end)
	bb_log("listen " .. event .. ": " .. (ok and "ok" or ("failed: " .. tostring(err))))
end

local function bb_faction_of(c)
	local ok, v = pcall(function() return c:faction():name() end)
	return ok and v or "?"
end

BB.switches = {
	{ name = "override_ui disable_event_panel_auto_open", fn = function(gi) return gi:override_ui("disable_event_panel_auto_open", true) end },
	{ name = "override_ui disable_end_of_turn_warnings", fn = function(gi) return gi:override_ui("disable_end_of_turn_warnings", true) end },
}
BB.sw_logged = {}
local function bb_switches(why)
	local gi = scripting.game_interface
	for _, s in ipairs(BB.switches) do
		local ok, err = pcall(s.fn, gi)
		if not BB.sw_logged[s.name] then
			BB.sw_logged[s.name] = true
			bb_log("SWITCH " .. s.name .. ": ok=" .. tostring(ok) .. (ok and "" or (" " .. tostring(err))) .. " (" .. why .. ")")
		end
	end
end

local function bb_intro_check()
	if BB.intro_done then return true end
	if not BB.intro_t0 then BB.intro_t0 = BB.poll end
	local turn = tonumber(BB.turn)
	local why = nil
	if turn and turn > 1 then why = "turn " .. tostring(turn)
	elseif BB.intro_marker and BB.poll - BB.intro_marker >= 2 then why = "intro marker " .. tostring(BB.intro_marker_name) .. " seen, 2 polls later"
	elseif BB.intro_check_poll and not BB.intro_marker and BB.poll - BB.intro_check_poll >= 25 then why = "check_intro_runs seen, no pan marker in 25 polls"
	elseif BB.poll - BB.intro_t0 >= 40 then why = "no intro marker in 40 polls"
	end
	if why then
		BB.intro_done = true
		bb_log("INTRO over: " .. why)
		bb_switches("intro ended")
		return true
	end
	if not BB.intro_wait_logged then BB.intro_wait_logged = true; bb_log("INTRO waiting for the turn-1 intro to end") end
	return false
end

local function bb_root()
	local r = nil
	pcall(function() r = scripting.m_root end)
	if r then return r end
	return BB.root
end
local function bb_ui_find(id)
	local root = bb_root()
	if not root then return nil end
	local c = nil
	pcall(function() c = root:Find(id) end)
	if not c then return nil end
	local u = nil
	pcall(function() u = UIComponent(c) end)
	return u
end
local function bb_ui_visible(u)
	local v = false
	pcall(function() v = (u:Visible() == true) end)
	return v
end
local function bb_ui_state(u)
	local s = nil
	pcall(function() s = u:CurrentState() end)
	return s
end

-- Pop-ups the script closes so a turn can end.
BB.keeper_table = {
	{ id = "button_dismiss_results", panel = "popup_battle_results" },  -- lua_scripts/autorun.lua
	{ id = "dilemma_button", panel = "dilemma", parent = "events", open_panel = "events" },  -- events > event_dilemma > dilemma1_window
	{ id = "button_accept", panel = "events", parent = "events", open_panel = "events" },  -- events > button_set > accept
	{ id = "decline_button", panel = "events", parent = "event_ally_attacked", open_panel = "events" },  -- inside event_ally_attacked
	{ id = "button_hire", panel = "character_dies_commanding_replace" },

	{ id = "options_bar1", panel = "enemy_vassal_options", parent = "enemy_vassal_options" },  -- ui/campaign ui/enemy_vassal_options
}

BB.keeper_report_ids = { "button_attack", "button_retreat", "button_autoresolve", "button_release", "button_kill", "button_enslave",
	"button_occupy", "button_loot", "button_sack", "button_raze", "button_liberate", "button_make_vassal" }
BB.keeper_max = 20
BB.keeper_stuck_s = 60
BB.stuck_watch = { popup_pre_battle = true }
for _, e in ipairs(BB.keeper_table) do BB.stuck_watch[e.panel] = true end
BB.keeper_repeat_s = 10
BB.keeper_last = {}
BB.keeper_min_open_s = 2
BB.panel_last_open = nil
BB.keeper_clicked_poll = nil
BB.end_click_max = 10
BB.end_retry_polls = 2
BB.end_wait = nil
BB.keeper_ratio = 0.8

-- Autoresolved battles follow the rulers' traits; on when autoresolve_on.txt exists.
BB.ares_on = false
BB.ares_traits = { rom_rome = { risk = 4, stub = 9, temper = 3 }, rom_carthage = { risk = 8, stub = 8, temper = 4 }, rom_macedon = { risk = 9, stub = 5, temper = 8 } }
BB.ares_retreat_ratio = { 0.50, 0.35, 0.20 }
BB.ares_retreat_mult = { 1.2, 1.0, 0.7 }
BB.ares_rage = { 0, 0, 1 }
BB.ares_base, BB.ares_shift, BB.ares_lo, BB.ares_hi, BB.ares_f_mid = 0.8, 0.5, 0.05, 0.95, 0.35
BB.prebattle_sets = { "button_set_attack", "button_set_siege" }
BB.prebattle_retry_s = 10
BB.prebattle_clicks_max = 3
BB.panel_report = {}
BB.keeper_clicks = 0
BB.panel_open, BB.panel_seen, BB.stuck, BB.kept, BB.panel_acted = {}, {}, {}, {}, {}
local function bb_kturn() return tostring(BB.cur_turn or BB.turn or "?") end
local function bb_keeper_click(u, id, panel)
	if BB.keeper_clicks >= BB.keeper_max then
		if not BB.keeper_cap_logged then
			BB.keeper_cap_logged = true
			bb_log("KEEPER cap of " .. BB.keeper_max .. " clicks reached turn=" .. bb_kturn())
		end
		return false
	end
	BB.keeper_clicks = BB.keeper_clicks + 1
	BB.kept[tostring(panel)] = true
	BB.keeper_clicked_poll = BB.poll
	local ok, res = pcall(function() return u:SimulateClick() end)
	bb_log("KEEPER panel=" .. tostring(panel) .. " action=click " .. id .. " turn=" .. bb_kturn())
	bb_log("KEEPER click result id=" .. id .. " ok=" .. tostring(ok) .. " res=" .. tostring(res))
	return true
end

local function bb_panel_recent(sod)
	if not BB.panel_last_open then return false end
	return bb_el(sod or bb_sod(), BB.panel_last_open) < BB.keeper_min_open_s
end
local function bb_keeper_scan(sod)
	if bb_panel_recent(sod) then return end
	if BB.keeper_clicked_poll == BB.poll then return end
	for _, e in ipairs(BB.keeper_table) do
		local u = nil
		local waiting = e.open_panel and (not BB.panel_open[e.open_panel] or (BB.keeper_last[e.id] and bb_el(sod or bb_sod(), BB.keeper_last[e.id]) < BB.keeper_repeat_s))
		if not waiting and e.parent then
			local p = bb_ui_find(e.parent)
			if p and bb_ui_visible(p) then
				local c = nil
				pcall(function() c = p:Find(e.id) end)
				if c then pcall(function() u = UIComponent(c) end) end
			end
		elseif not waiting then
			u = bb_ui_find(e.id)
		end
		if u and bb_ui_visible(u) then
			if bb_keeper_click(u, e.id, e.panel) and e.open_panel then BB.keeper_last[e.id] = sod or bb_sod() end
			return
		end
	end
end

local function bb_ui_find_in(parent_id, id)
	local p = bb_ui_find(parent_id)
	if not p or not bb_ui_visible(p) then return nil end
	local c = nil
	pcall(function() c = p:Find(id) end)
	if not c then return nil end
	local u = nil
	pcall(function() u = UIComponent(c) end)
	return u
end
local function bb_prebattle_button(id)
	for _, set in ipairs(BB.prebattle_sets) do
		local u = bb_ui_find_in(set, id)
		if u and bb_ui_visible(u) then return u, set end
	end
	return nil, nil
end

local function bb_force_strength(ch)
	local s = 0
	local ul = ch:military_force():unit_list()
	for j = 0, ul:num_items() - 1 do s = s + ul:item_at(j):percentage_proportion_of_full_strength() end
	return s
end

local function bb_ares_band(v) v = tonumber(v) or 5; if v <= 3 then return 1 elseif v <= 6 then return 2 end return 3 end

local function bb_ares_side(key)
	local t = BB.ares_traits[key]
	if not t then return BB.ares_f_mid, 0, false end
	return BB.ares_retreat_ratio[bb_ares_band(t.risk)] * BB.ares_retreat_mult[bb_ares_band(t.stub)], BB.ares_rage[bb_ares_band(t.temper)], true
end
local function bb_r2(x) return math.floor(x * 100 + 0.5) / 100 end

local function bb_ares(context)
	if not BB.ares_on then return end
	local gi = scripting.game_interface
	local pb = gi:model():pending_battle()
	if not (pb:has_attacker() and pb:has_defender()) then return end
	local a, d = pb:attacker(), pb:defender()
	local fa_key, fd_key = bb_faction_of(a), bb_faction_of(d)
	local turn = BB.cur_turn or BB.turn or "?"
	if fa_key == BB.human_key or fd_key == BB.human_key then bb_log("ARES skip turn=" .. tostring(turn) .. " att=" .. fa_key .. " def=" .. fd_key .. " (player)"); return end
	if not (BB.is_ruler[fa_key] or BB.is_ruler[fd_key]) then return end
	local btype = "?"
	pcall(function() btype = tostring(pb:battle_type()) end)
	local stronger, src = true, "none (attacker taken as stronger)"
	local ok2, sa, sd = pcall(function() return bb_force_strength(a), bb_force_strength(d) end)
	if ok2 and type(sa) == "number" and type(sd) == "number" then stronger = (sa >= sd); src = "unit strength " .. bb_r2(sa) .. " vs " .. bb_r2(sd) end
	local f_a, rage_a = bb_ares_side(fa_key)
	local f_d, rage_d = bb_ares_side(fd_key)
	local p = (stronger and BB.ares_base or (1 - BB.ares_base)) + BB.ares_shift * (f_d - f_a)
	if p < BB.ares_lo then p = BB.ares_lo elseif p > BB.ares_hi then p = BB.ares_hi end
	local draw = math.random(1, 1000)
	local att_wins = draw <= math.floor(p * 1000 + 0.5)
	local la, ld = bb_r2((1 - f_a) / (1 - BB.ares_f_mid)), bb_r2((1 - f_d) / (1 - BB.ares_f_mid))
	local wipe = (att_wins and rage_a == 1) or ((not att_wins) and rage_d == 1)
	local wkey = att_wins and fa_key or fd_key
	local okw, errw = pcall(function() gi:win_next_autoresolve_battle(wkey) end)
	local ok, err = pcall(function() gi:modify_next_autoresolve_battle(att_wins and 1 or 0, att_wins and 0 or 1, la, ld, wipe) end)
	if not okw then ok, err = false, "win_next: " .. tostring(errw) .. (ok and "" or ("; modify: " .. tostring(err))) end
	bb_log("ARES turn=" .. tostring(turn) .. " type=" .. btype .. " att=" .. fa_key .. " def=" .. fd_key .. " stronger=" .. (stronger and "att" or "def") ..
		" (" .. src .. ") f_att=" .. bb_r2(f_a) .. " f_def=" .. bb_r2(f_d) .. " p_att=" .. bb_r2(p) .. " draw=" .. draw .. " winner=" .. (att_wins and "att" or "def") ..
		" loss_att=" .. la .. " loss_def=" .. ld .. " wipe=" .. tostring(wipe) .. " ok=" .. tostring(ok) .. (ok and "" or (" " .. tostring(err))))
end
local function bb_prebattle_choice()
	local ours, theirs = nil, nil
	pcall(function()
		local pb = scripting.game_interface:model():pending_battle()
		if not (pb:has_attacker() and pb:has_defender()) then return end
		local a, d = pb:attacker(), pb:defender()
		local sa, sd = bb_force_strength(a), bb_force_strength(d)
		if bb_faction_of(d) == BB.human_key then ours, theirs = sd, sa
		elseif bb_faction_of(a) == BB.human_key then ours, theirs = sa, sd end
	end)
	if ours == nil then return "button_autoresolve", "no strength read" end
	if ours >= BB.keeper_ratio * theirs then return "button_autoresolve", "autoresolve (stronger): ours=" .. tostring(ours) .. " theirs=" .. tostring(theirs) end
	local r = bb_prebattle_button("button_retreat")
	if r and bb_ui_state(r) ~= "inactive" then return "button_retreat", "retreat: ours=" .. tostring(ours) .. " theirs=" .. tostring(theirs) end
	return "button_autoresolve", "autoresolve: ours=" .. tostring(ours) .. " theirs=" .. tostring(theirs)
end

local function bb_prebattle_act(sod)
	local since = BB.panel_open["popup_pre_battle"]
	if not since then return end
	if bb_panel_recent(sod) then return end
	local now = sod or bb_sod()
	local A = BB.panel_acted["popup_pre_battle"]
	if A then
		if A.n >= BB.prebattle_clicks_max or bb_el(now, A.t) < BB.prebattle_retry_s then return end
	end
	local id, why = bb_prebattle_choice()
	if not A and bb_el(now, since) >= 30 then id, why = "button_autoresolve", "30 s without a click" end
	if A then why = why .. " (again: the panel is still open " .. bb_el(now, A.t) .. " s after click " .. A.n .. ")" end
	local u, set = bb_prebattle_button(id)
	if not u then
		if not BB.prebattle_noset_logged then BB.prebattle_noset_logged = true; bb_log("KEEPER prebattle: " .. id .. " not found in a visible set (" .. table.concat(BB.prebattle_sets, ",") .. ")") end
		return
	end
	if bb_ui_state(u) == "inactive" then return end
	bb_log("KEEPER prebattle rule: " .. why .. " -> " .. id .. " in " .. set)
	if bb_keeper_click(u, id, "popup_pre_battle") then BB.panel_acted["popup_pre_battle"] = { n = (A and A.n or 0) + 1, t = now } end
end
local function bb_keeper_stuck(sod)
	for name, since in pairs(BB.panel_open) do
		if not BB.stuck[name] and bb_el(sod, since) > BB.keeper_stuck_s then
			BB.stuck[name] = true
			if BB.stuck_watch[name] then
				bb_log("KEEPER stuck panel=" .. name)
				pcall(function()
					local f = io.open(BB.dir .. "stop.txt", "w")
					if f then f:write("KEEPER stuck panel=" .. name .. "\n"); f:close() end
				end)
			else
				bb_log("KEEPER long open panel=" .. name .. " s=" .. bb_el(sod, since))
			end
		end
	end
end

local function bb_panel_report_poll(sod)
	if bb_panel_recent(sod) then return end
	for name, _ in pairs(BB.panel_report) do
		BB.panel_report[name] = nil
		local vis = {}
		local function look(id) local u = bb_ui_find(id); if u and bb_ui_visible(u) then vis[#vis + 1] = id end end
		for _, e in ipairs(BB.keeper_table) do look(e.id) end
		for _, id in ipairs(BB.keeper_report_ids) do look(id) end
		bb_log("KEEPER panel=" .. name .. " known_buttons_visible=" .. table.concat(vis, ","))
		if name == "popup_pre_battle" then
			local sets = {}
			for _, set in ipairs({ "button_set_attack", "button_set_siege", "button_set_win", "button_set_mp", "button_set_settlement_captured" }) do
				local u = bb_ui_find(set)
				sets[#sets + 1] = set .. "=" .. (u and tostring(bb_ui_visible(u)) or "none")
			end
			bb_log("KEEPER panel=popup_pre_battle sets " .. table.concat(sets, " "))
		end
	end
end
local function bb_keeper_poll(sod)
	bb_keeper_stuck(sod)
	pcall(bb_panel_report_poll, sod)
	bb_prebattle_act(sod)
	bb_keeper_scan(sod)
end

local function bb_rome_pos()
	local F = BB.f[BB.human_key]
	local cqi = F and F.march and F.march.cqi
	if not cqi then return nil end
	for _, a in ipairs(bb_armies(bb_world(), BB.human_key)) do
		if a.cqi == cqi then return tostring(a.x) .. "," .. tostring(a.y) end
	end
	return nil
end

local function bb_arm()
	if BB.poll_pending then return end
	local ok = pcall(function() scripting.game_interface:add_time_trigger("tw_brain_poll", BB.poll_secs) end)
	if ok then BB.poll_pending = true else bb_log("poll arm failed") end
end

local function bb_no_events_open() return BB.panel_open["events"] == nil end
BB.end_steps = {
	{ at = 2, name = "disable_end_turn(false)", fn = function(gi, u) return gi:disable_end_turn(false) end },
	{ at = 3, name = "override_ui(disable_end_turn,false)", fn = function(gi, u) return gi:override_ui("disable_end_turn", false) end },
	{ at = 4, name = "override_ui(disable_event_panel_auto_open,false)", when = bb_no_events_open, fn = function(gi, u) return gi:override_ui("disable_event_panel_auto_open", false) end },
	{ at = 5, name = "click tab_events", when = bb_no_events_open, fn = function(gi, u)
		local t = bb_ui_find_in("radar_things", "tab_events")
		if not t then return "tab_events not found in a visible radar_things" end
		if not bb_ui_visible(t) or bb_ui_state(t) == "inactive" then return "tab_events visible=" .. tostring(bb_ui_visible(t)) .. " state=" .. tostring(bb_ui_state(t)) end
		local r = t:SimulateClick()
		BB.keeper_clicked_poll = BB.poll
		return "clicked res=" .. tostring(r)
	end },
	{ at = 6, name = "button SetDisabled(false)+SetState(active)", fn = function(gi, u) u:SetDisabled(false); u:SetState("active"); return "done" end },
}
local function bb_end_diag(W, u)
	if W.diag then return end
	W.diag = true
	local open = {}
	for name, since in pairs(BB.panel_open) do open[#open + 1] = name .. ":" .. tostring(bb_el(bb_sod(), since)) .. "s" end
	table.sort(open)
	local vis = {}
	for _, e in ipairs(BB.keeper_table) do local b = bb_ui_find(e.id); if b and bb_ui_visible(b) then vis[#vis + 1] = e.id end end
	for _, id in ipairs(BB.keeper_report_ids) do local b = bb_ui_find(id); if b and bb_ui_visible(b) then vis[#vis + 1] = id end end
	bb_log("END_TURN_BLOCKED turn=" .. tostring(W.turn) .. " tries=" .. tostring(W.tries) .. " panels_open=" .. (#open > 0 and table.concat(open, ",") or "none") ..
		" keeper_buttons_visible=" .. (#vis > 0 and table.concat(vis, ",") or "none") .. " keeper_clicks=" .. tostring(BB.keeper_clicks) .. " cur_human=" .. tostring(BB.cur_human))
end
local function bb_end_recover(W, u)
	local gi = scripting.game_interface
	local ran = false
	for _, st in ipairs(BB.end_steps) do
		if W.tries >= st.at and not (W.done_steps and W.done_steps[st.name]) and (not st.when or st.when()) then
			W.done_steps = W.done_steps or {}
			W.done_steps[st.name] = true
			local ok, res = pcall(st.fn, gi, u)
			bb_log("END_TURN_RECOVER turn=" .. tostring(W.turn) .. " try=" .. tostring(W.tries) .. " step=" .. st.name .. " ok=" .. tostring(ok) .. ((ok and type(res) ~= "string") and "" or (" " .. tostring(res))) ..
				" state_after=" .. tostring(bb_ui_state(u)) .. " visible=" .. tostring(bb_ui_visible(u)))
			ran = true
			break
		end
	end
	return ran
end
local function bb_click_end_turn(why)
	local W = BB.end_wait
	if W then W.tries = W.tries + 1; W.poll = BB.poll end
	local u = bb_ui_find("button_end_turn")
	if not u then bb_log("AUTOPLAY end turn button not found (" .. why .. ")"); return false end
	local vis, st = bb_ui_visible(u), bb_ui_state(u)
	if W and vis and st == "inactive" and W.tries >= 2 then
		pcall(bb_end_diag, W, u)
		if bb_end_recover(W, u) then vis, st = bb_ui_visible(u), bb_ui_state(u) end
	end
	if not vis or st == "inactive" then
		bb_log("AUTOPLAY end turn button not ready: visible=" .. tostring(vis) .. " state=" .. tostring(st) .. " (" .. why .. ")")
		return false
	end
	local ok, res = pcall(function() return u:SimulateClick() end)
	bb_log("AUTOPLAY end turn button click ok=" .. tostring(ok) .. " res=" .. tostring(res) .. " try=" .. tostring(W and W.tries or "?") .. " (" .. why .. ")")
	return ok
end
local function bb_end_turn(why)
	BB.phase = "ending"
	bb_state_save()
	bb_status_write()
	bb_log("AUTOPLAY ending turn " .. tostring(BB.turn) .. " (" .. why .. ", poll " .. tostring(BB.poll) .. ")")
	BB.end_wait = { turn = BB.turn, tries = 0 }
	bb_click_end_turn("first")
end
local function bb_skip(reason)
	bb_log("TURN_SKIPPED t" .. tostring(BB.turn) .. " load=" .. tostring(BB.load_id) .. " reason=" .. reason)
	BB.phase = "skipped"
	bb_state_save()
	bb_status_write()
	BB.end_wait = { turn = BB.turn, tries = 0 }
	bb_click_end_turn("skip")
end

local function bb_quit()
	local root = bb_root()
	local ok, err = pcall(function() root:InterfaceFunction("QuitForScript") end)
	bb_log("QUIT QuitForScript: ok=" .. tostring(ok) .. (ok and "" or (" " .. tostring(err))))
end
local function bb_stop_now(why)
	bb_log("STOP " .. why .. " turn=" .. tostring(BB.turn) .. " poll=" .. tostring(BB.poll))
	BB.phase = "done"
	bb_state_save()
	bb_status_write()
	BB.end_wait = nil
	bb_quit()
end

local function bb_rome_state(n)
	if n <= 0 then return "peace" elseif n == 1 then return "tension" elseif n == 2 then return "war" end
	return "total_war"
end
function BB.rome_split(nwars)
	local st = bb_rome_state(nwars)
	local mil = BB.budget_step[st]
	return st, mil, BB.budget_generic[mil][1], BB.budget_generic[mil][2]
end
local function bb_unit_keys(key, cqi)
	local keys = {}
	pcall(function()
		local list = bb_world():faction_by_key(key):military_force_list()
		for i = 0, list:num_items() - 1 do
			local mf = list:item_at(i)
			if mf:has_general() and mf:general_character():cqi() == cqi then
				local ul = mf:unit_list()
				for j = 0, ul:num_items() - 1 do keys[#keys + 1] = ul:item_at(j):unit_key() end
			end
		end
	end)
	return keys
end
local function bb_rome_recruit(world, key, main, n, turn)
	local keys = bb_unit_keys(key, main.cqi)
	if #keys == 0 then bb_log("SPEND recruit skipped: no unit keys readable from the main army"); return 0 end
	local homes, home = bb_homes(world, key), nil
	for _, c in ipairs(homes) do
		local d = bb_dist(main.x, main.y, c.x, c.y)
		if not home or d < home.d then home = { d = d, x = c.x, y = c.y, region = c.region } end
	end
	if not home then bb_log("SPEND recruit skipped: Rome has no city to raise a force in"); return 0 end
	local list = {}
	for i = 1, n do list[i] = keys[((i - 1) % #keys) + 1] end
	local id = "tw_rc_" .. tostring(turn)
	local ok, err = pcall(function() scripting.game_interface:create_force(key, table.concat(list, ","), home.region, home.x, home.y, id, true) end)
	if not ok then bb_log("SPEND recruit failed: " .. tostring(err)); return 0 end
	local okc = pcall(function() scripting.game_interface:treasury_mod(key, -(n * BB.rome.unit_price)) end)
	BB.rome.reinf = BB.rome.reinf + n
	bb_log("SPEND recruit " .. n .. " units (" .. table.concat(list, ",") .. ") in " .. home.region .. " id=" .. id .. " cost=" .. (n * BB.rome.unit_price) .. " charge ok=" .. tostring(okc) .. " reinforcements waiting=" .. BB.rome.reinf)
	return n
end
local function bb_rome_spend(turn)
	local R = BB.rome
	BB.spend_turn = tonumber(turn) or BB.spend_turn
	if not R.spend then return end
	local key, world, treasury = BB.human_key, bb_world(), nil
	pcall(function() treasury = world:faction_by_key(key):treasury() end)
	if type(treasury) ~= "number" then bb_log("SPEND turn=" .. tostring(turn) .. " skipped: the treasury is not readable"); return end
	local st, mil, a_pct, b_pct = BB.rome_split(#(bb_wars(world, key)))
	local spendable = treasury - R.floor
	bb_log("SPEND turn=" .. tostring(turn) .. " treasury=" .. treasury .. " floor=" .. R.floor .. " state=" .. st .. " militaristic_uses=" .. mil .. " army%=" .. a_pct .. " building%=" .. b_pct .. " spendable=" .. spendable)
	if spendable <= 0 then bb_log("SPEND floor: nothing spent"); return end
	local army_budget = math.floor(spendable * a_pct / 100)
	local main = bb_main_army(world, key)
	if not main then
		bb_log("SPEND no main army")
	else
		local eff = main.units + R.reinf
		if eff <= R.army_keep then
			local n = math.min(R.army_full - eff, R.recruit_max, math.floor(army_budget / R.unit_price))
			if n > 0 then bb_rome_recruit(world, key, main, n, turn) else bb_log("SPEND army budget " .. army_budget .. " buys no unit at " .. R.unit_price) end
		else
			bb_log("SPEND main army near full: " .. eff .. " of " .. R.army_full)
		end
	end
end

local function bb_human_poll(sod, fresh)
	local turn = BB.turn
	if not turn then return end
	if not BB.wait_start_sod then BB.wait_start_sod = sod end
	if bb_exists("hold.txt") then
		if BB.last_sod then BB.wait_start_sod = (BB.wait_start_sod + bb_el(sod, BB.last_sod)) % 86400 end
		return
	end
	if not bb_intro_check() then return end
	local elapsed = bb_el(sod, BB.wait_start_sod)
	local list = bb_orders_get(turn)
	if not list then
		if BB.phase == "waiting" then
			if elapsed > BB.max_wait_hard then bb_skip("hard_cap")
			elseif elapsed > BB.max_wait_timeout and not fresh then bb_skip("timeout") end
		end
		return
	end
	local first = false
	if BB.phase == "waiting" then BB.phase = "applying"; first = true end
	local n_new = 0
	for _, it in ipairs(list) do
		if not it.bad and it.turn == turn then
			if it.faction == BB.human_key then
				if bb_apply_item(it, true) then n_new = n_new + 1 end
			elseif BB.is_brain[it.faction] and string.match(it.rest, "^%S+%s+(%S+)") == "march" then
				if bb_apply_item(it, true) then n_new = n_new + 1 end
			end
		end
	end
	if BB.now_turn ~= turn then
		BB.now_turn = turn
		for _, key in ipairs(BB.rulers) do
			local F = BB.f[key]
			if F and F.march and F.march_now_turn ~= turn then pcall(bb_march_issue, key, "now", true) end
		end
	end
	if BB.spend_turn ~= tonumber(turn) then pcall(bb_rome_spend, turn) end
	local pos = bb_rome_pos()
	if first or n_new > 0 then
		BB.calm_polls = 0
		BB.calm_last = pos
	else
		if pos == BB.calm_last then BB.calm_polls = BB.calm_polls + 1 else BB.calm_polls = 0; BB.calm_last = pos end
		if (BB.calm_polls >= BB.calm_needed or elapsed > BB.max_wait_hard) and (BB.keeper_clicked_poll == BB.poll or bb_panel_recent(sod)) then
			bb_log("AUTOPLAY turn end waits one poll: " .. (BB.keeper_clicked_poll == BB.poll and "the keeper clicked in this poll" or "a panel opened under " .. BB.keeper_min_open_s .. " s ago"))
		elseif BB.calm_polls >= BB.calm_needed then
			bb_end_turn("orders applied, " .. BB.calm_polls .. " calm polls")
		elseif elapsed > BB.max_wait_hard then
			bb_end_turn("calm cap: moves still running after " .. tostring(elapsed) .. " s")
		end
	end
end

local function bb_poll_work()
	if BB.fail_next_poll then BB.fail_next_poll = nil; error("injected poll error") end
	local sod = bb_sod()
	local kv = bb_kv_read_file(BB.dir .. "bridge_status.txt")
	local beat = kv and kv.beat or nil
	if beat ~= BB.beat then
		BB.beat = beat
		if beat then BB.beat_poll = BB.poll end
	end
	local fresh = (BB.beat_poll ~= nil) and ((BB.poll - BB.beat_poll) <= BB.fresh_polls)
	pcall(bb_keeper_poll, sod)
	pcall(function()
		local f = io.open(BB.dir .. "camp_cmd.txt", "r")
		if not f then return end
		local l = f:read("*l"); f:close()
		if not l or l == BB.camp_cmd_last then return end
		BB.camp_cmd_last = l
		local id = string.match(l, "^%s*click%s+([%w_]+)%s*$")
		local u = id and bb_ui_find(id) or nil
		local ok, res = false, nil
		if u then ok, res = pcall(function() return u:SimulateClick() end) end
		if u then BB.keeper_clicked_poll = BB.poll end
		bb_log("CAMP_CMD " .. l .. " found=" .. tostring(u ~= nil) .. " ok=" .. tostring(ok) .. " result=" .. tostring(res))
	end)
	if BB.end_wait then
		local W = BB.end_wait
		if BB.keeper_clicked_poll ~= BB.poll and not bb_panel_recent(sod) and (not W.poll or (BB.poll - W.poll) >= BB.end_retry_polls) then
			if W.tries >= BB.end_click_max then
				bb_log("AUTOPLAY end turn button did not end turn " .. tostring(W.turn) .. " after " .. W.tries .. " tries")
				pcall(function() local f = io.open(BB.dir .. "stop.txt", "w"); if f then f:write("end turn button failed\n"); f:close() end end)
				bb_stop_now("end turn button failed")
			else
				bb_click_end_turn("retry")
			end
		end
	end
	if BB.phase == "waiting" or BB.phase == "applying" then
		if bb_exists("stop.txt") then
			bb_stop_now("stop.txt seen")
		else
			bb_human_poll(sod, fresh)
		end
	end
	BB.last_sod = sod
	bb_state_save()
end

local function bb_poll()
	BB.poll_pending = false
	if not BB.auto_last then return end
	BB.poll = BB.poll + 1
	if BB.phase ~= "done" then bb_arm() end
	local ok, err = pcall(bb_poll_work)
	if not ok then bb_log("POLL error: " .. tostring(err)) end
	bb_status_write()
end
bb_on("FactionTurnStart", function(context)
	local name = context:faction():name()
	local human = false
	pcall(function() human = context:faction():is_human() end)
	local turn = "?"
	pcall(function() turn = context:faction():model():turn_number() end)
	bb_log("FactionTurnStart " .. name .. " human=" .. tostring(human) .. " turn=" .. tostring(turn))
	BB.cur_turn = turn
	BB.cur_human = human
	if BB.keeper_turn ~= turn then BB.keeper_turn = turn; BB.keeper_clicks = 0; BB.keeper_cap_logged = false end
	if BB.auto_last then bb_arm() end
	if human then
		BB.end_wait = nil
		BB.last_sod = bb_sod()
		if name ~= BB.seat_expected then
			bb_log("SEAT mismatch: the player is " .. name .. ", expected " .. BB.seat_expected)
			pcall(function() local f = io.open(BB.dir .. "stop.txt", "w"); if f then f:write("SEAT mismatch " .. name .. "\n"); f:close() end end)
		end
		if bb_exists("stop.txt") then bb_stop_now("stop.txt at the turn start"); return end
		BB.auto_last = bb_autoplay_last()
		local okf, errf = pcall(bb_freeze, context)
		if not okf then bb_log("freeze failed: " .. tostring(errf)) end
		if BB.auto_last and not BB.bystander_done then
			BB.bystander_done = true
			local okb, errb = pcall(bb_bystander, context, name)
			if not okb then bb_log("bystander failed: " .. tostring(errb)) end
		end
		for _, key in ipairs(BB.rulers) do pcall(bb_roster, key, turn); bb_state(context, turn, key) end
		local tn = tonumber(turn)
		local prev = BB.turn
		BB.turn = tn or turn
		if tn and (not BB.max_turn or tn > BB.max_turn) then BB.max_turn = tn end
		if BB.auto_last then
			if tn and tn > BB.auto_last then
				bb_log("AUTOPLAY stopped: turn " .. tostring(turn) .. " is past the last turn " .. tostring(BB.auto_last))
				BB.phase = "done"
			else
				local keep = (prev == tn) and (BB.phase == "waiting" or BB.phase == "applying") and BB.wait_start_sod ~= nil
				if not keep then BB.wait_start_sod = bb_sod(); BB.calm_polls = 0 end
				BB.phase = "waiting"
				bb_arm()
				bb_log("AUTOPLAY waiting for the bridge (turn " .. tostring(turn) .. ", poll pending=" .. tostring(BB.poll_pending) .. ")")
			end
		end
		bb_state_save()
		bb_status_write()
		return
	end
	if not BB.is_brain[name] then return end
	local tn = tonumber(turn)
	if BB.phase == "skipped" and BB.turn == tn then
		bb_log("ORDERS not applied for " .. name .. ": turn " .. tostring(turn) .. " was skipped")
	else
		local list = bb_orders_get(tn)
		for _, it in ipairs(list or {}) do
			if not it.bad and it.turn == tn and it.faction == name then bb_apply_item(it, false) end
		end
	end
	local F = BB.f[name]
	if F and F.march and F.march_turn ~= turn then pcall(bb_march_issue, name, "continue") end
	bb_state_save()
end)
bb_on("FactionTurnEnd", function(context)
	local human = false
	pcall(function() human = context:faction():is_human() end)
	if human and BB.phase == "waiting" and BB.turn then
		if not bb_orders_get(BB.turn) then
			bb_log("ORDERS missing t" .. tostring(BB.turn))
			BB.phase = "skipped"
		end
	end
	if human and BB.end_wait then
		bb_log("AUTOPLAY turn " .. tostring(BB.end_wait.turn) .. " ended after " .. tostring(BB.end_wait.tries) .. " End Turn button tries")
		BB.end_wait = nil
	end
	local key = context:faction():name()
	local F = BB.f[key]
	if F and F.march and F.march.cqi then
		local world = bb_world()
		local pos = bb_region_pos(world, F.march.region)
		for _, a in ipairs(bb_armies(world, key)) do
			if a.cqi == F.march.cqi and pos then
				bb_log("MARCH turn_end " .. key .. " army cqi=" .. a.cqi .. " at " .. a.x .. "," .. a.y .. " dist to " .. F.march.region .. "=" .. bb_dist(a.x, a.y, pos.x, pos.y))
				if F.march.tx and F.march.d0 and not F.march.counted then
					F.march.counted = true
					local dn = bb_dist(a.x, a.y, F.march.tx, F.march.ty)
					local v = "elsewhere"
					if dn <= 1 then v = "reached" elseif dn <= F.march.d0 - 3 then v = "closer" end
					BB.follow.orders = BB.follow.orders + 1
					BB.follow[v] = BB.follow[v] + 1
					if v == "elsewhere" then F.march.try = (F.march.try or 0) + 1 end
					pcall(bb_order_check, key, F, a, v)
					bb_log("MARCH follow " .. key .. " cqi=" .. a.cqi .. " aim=" .. F.march.tx .. "," .. F.march.ty .. " dist_before=" .. F.march.d0 .. " dist_now=" .. dn .. " in_city=" .. tostring(a.ins) .. " " .. v ..
						" | so far: orders=" .. BB.follow.orders .. " reached=" .. BB.follow.reached .. " closer=" .. BB.follow.closer .. " elsewhere=" .. BB.follow.elsewhere)
				end
				if not F.march then break end
			end
		end
	end
	bb_state_save()
end)
bb_on("FactionBeginTurnPhaseNormal", function(context)
	local key = context:faction():name()
	local F = BB.f[key]
	if BB.is_brain[key] then pcall(bb_side_phase, key)
	elseif F and F.march then pcall(bb_march_issue, key, "phase") end
end)
bb_on("CharacterCompletedBattle", function(context)
	local c = context:character()
	local fac = bb_faction_of(c)
	local won, region, enemy = "?", "?", "?"
	pcall(function()
		local pb = c:model():pending_battle()
		local a, d = "?", "?"
		if pb:has_attacker() then a = pb:attacker():faction():name() end
		if pb:has_defender() then d = pb:defender():faction():name() end
		if a == fac and d ~= fac then enemy = d elseif d == fac and a ~= fac then enemy = a end
	end)
	if not BB.f[fac] and not BB.f[enemy] then return end
	pcall(function() won = tostring(c:won_battle()) end)
	pcall(function() region = tostring(c:region():name()) end)
	if won == "true" or won == "false" then
		local winner, loser = fac, enemy
		if won == "false" then winner, loser = enemy, fac end
		local function add(k, item)
			local F = BB.f[k]
			if not F then return end
			for _, e in ipairs(F.news) do if e == item then return end end
			F.news[#F.news + 1] = item
		end
		add(winner, "battle_won:" .. loser .. ":" .. region)
		add(loser, "battle_lost:" .. winner .. ":" .. region)
	end
	bb_log("BATTLE " .. fac .. " won=" .. won .. " enemy=" .. enemy .. " region=" .. region)
end)
bb_on("FactionLeaderDeclaresWar", function(context)
	local F = BB.f[bb_faction_of(context:character())]
	if not F then return end
	F.leader_events = F.leader_events + 1
	bb_log("WAR DECLARED by the leader of " .. bb_faction_of(context:character()))
end)
bb_on("FactionLeaderSignsPeaceTreaty", function(context)
	local F = BB.f[bb_faction_of(context:character())]
	if not F then return end
	F.leader_events = F.leader_events + 1
	bb_log("PEACE SIGNED by the leader of " .. bb_faction_of(context:character()))
end)

bb_on("PendingBattle", function(context)
	local oka, erra = pcall(bb_ares, context)
	if not oka then bb_log("ARES error: " .. tostring(erra)) end
end)

bb_on("UICreated", function(context)
	BB.root = UIComponent(context.component)
end)

bb_on("PanelOpenedCampaign", function(context)
	local name = tostring(context.string)
	BB.panel_open[name] = bb_sod()
	BB.stuck[name] = nil
	BB.panel_acted[name] = nil
	for _, e in ipairs(BB.keeper_table) do if e.open_panel == name then BB.keeper_last[e.id] = nil end end
	if not BB.panel_seen[name] then
		BB.panel_seen[name] = true
		bb_log("KEEPER panel=" .. name .. " action=logged turn=" .. bb_kturn())
		BB.panel_report[name] = true
	end
	if name == "popup_pre_battle" then BB.prebattle_noset_logged = nil end
	BB.panel_last_open = bb_sod()
	if BB.stuck_watch[name] then bb_log("KEEPER_PANEL open name=" .. name .. " turn=" .. bb_kturn()) end
end)
bb_on("PanelClosedCampaign", function(context)
	local name = tostring(context.string)
	if BB.stuck_watch[name] then bb_log("KEEPER_PANEL close name=" .. name .. " turn=" .. bb_kturn() .. " clicked_by_keeper=" .. tostring(BB.kept[name] == true) .. " was_open=" .. tostring(BB.panel_open[name] ~= nil)) end
	if BB.panel_open[name] and BB.kept[name] then
		bb_log("KEEPER panel=" .. name .. " action=closed turn=" .. bb_kturn())
	end
	BB.kept[name] = nil
	BB.panel_open[name] = nil
	BB.stuck[name] = nil
	BB.panel_acted[name] = nil
end)

local function bb_flat(txt) return (string.gsub(txt, "\n", ";")) end
bb_on("SavingGame", function(context)
	local txt = bb_flat(BB.state_last or bb_state_text())
	local ok, err = pcall(function() scripting.game_interface:save_named_value("tw_brain_state", txt, context) end)
	bb_log("SAVING named value tw_brain_state: ok=" .. tostring(ok) .. " chars=" .. #txt .. (ok and "" or (" " .. tostring(err))))
end)
bb_on("LoadingGame", function(context)
	local v = nil
	local ok, err = pcall(function() v = scripting.game_interface:load_named_value("tw_brain_state", "", context) end)
	BB.named_loaded = ok and v or nil
	bb_log("LOADING named value tw_brain_state: ok=" .. tostring(ok) .. " chars=" .. tostring(type(v) == "string" and #v or "?") .. (ok and "" or (" " .. tostring(err))))
end)

local function bb_battles_switch()
	BB.ares_on = bb_exists("autoresolve_on.txt")
	bb_log("ARES " .. (BB.ares_on and "on source=file" or "off source=default"))
end

local personality_done = false
local function bb_personality_file()
	local list = nil
	pcall(function()
		local f = io.open(BB.dir .. "personality_on.txt", "r")
		if not f then return end
		list = {}
		for l in f:lines() do
			local fk, key = string.match(l, "^%s*([%w_]+)%s*=%s*([%w_]+)%s*$")
			if fk then list[#list + 1] = { faction = fk, key = key } end
		end
		f:close()
	end)
	return list
end
local function apply_personalities(log)
	if personality_done then return end
	personality_done = true
	local plan = bb_personality_file()
	if not plan then log("PERSONALITY off source=default (no personality_on.txt)"); return end
	log("PERSONALITY on source=file keys=" .. #plan)
	for i = 1, #plan do
		local p = plan[i]
		local skip = "rom_rome"
		if BB.rulers_file then skip = BB.seat_expected end
		if p.faction == skip then
			log("PERSONALITY " .. p.faction .. " " .. p.key .. " skipped: " .. (BB.rulers_file and "no personality call is ever made for the player's seat" or "no personality call is ever made for rom_rome"))
		else
			local ok, err = pcall(function() return scripting.game_interface:force_change_cai_faction_personality(p.faction, p.key) end)
			log("PERSONALITY " .. p.faction .. " " .. p.key .. " ok=" .. tostring(ok) .. " " .. tostring(err))
		end
	end
end
local function bb_personality_do()
	if BB.fail_next_personality then BB.fail_next_personality = nil; error("injected personality error") end
	apply_personalities(function(msg) bb_log(msg) end)
end
local function bb_personality_run()
	local ok, err = pcall(bb_personality_do)
	if not ok then bb_log("PERSONALITY error: " .. tostring(err)) end
end

bb_on("FirstTickAfterWorldCreated", function(context)
	local gi = scripting.game_interface
	bb_rename_decide()
	bb_battles_switch()
	bb_regions_load()
	bb_walk_load()
	bb_log("SEAT the player's seat is " .. BB.seat_expected .. (BB.seat_moved and "; it sits out; brains " .. table.concat(BB.brains, ",") or ""))
	local st = bb_kv_read("game_state")
	local prev_load = st and tonumber(st.load_id) or 0
	BB.load_id = prev_load
	BB.seq = 0
	BB.poll_pending = false
	local ss = bb_kv_read("game_status")
	BB.poll = math.max(BB.poll, (ss and tonumber(ss.poll)) or 0)
	local this_turn = nil
	pcall(function() this_turn = tonumber(gi:model():turn_number()) end)
	if st then bb_state_restore(st) end
	TW.ext_loaded = true
	pcall(function()
		local f = io.open(BB.dir .. "camp_cmd.txt", "r")
		if f then BB.camp_cmd_last = f:read("*l"); f:close(); bb_log("CAMP_CMD at load: " .. tostring(BB.camp_cmd_last)) end
	end)
	local restored = bb_flat(bb_state_text())
	BB.load_id = prev_load + 1
	BB.done = {}
	for _, id in ipairs(bb_applied_load()) do BB.done[id] = true end
	local rollback = false
	if st and this_turn and BB.max_turn and this_turn < BB.max_turn then
		rollback = true
		for id in pairs(BB.done) do
			local t = bb_id_turn(id)
			if t and t >= this_turn then BB.done[id] = nil end
		end
		bb_applied_rewrite(this_turn)
		BB.max_turn = this_turn
		BB.turn = this_turn
		BB.phase = "waiting"
		BB.wait_start_sod = bb_sod()
		BB.calm_polls = 0
	end
	if BB.phase == "done" and not bb_exists("stop.txt") then BB.phase = "idle" end
	BB.auto_last = bb_autoplay_last()
	if st or (this_turn and this_turn > 1) then
		BB.intro_done = true
		bb_switches("FirstTick")
	else
		bb_log("SWITCHES deferred until the turn-1 intro has ended")
	end
	if BB.auto_last and BB.phase ~= "done" then bb_arm() end
	bb_log("RELOAD load=" .. tostring(BB.load_id) .. " turn=" .. tostring(this_turn or BB.turn) .. " phase=" .. tostring(BB.phase) .. " rollback=" .. (rollback and 1 or 0))
	if BB.named_loaded ~= nil then
		bb_log("NAMED value compared with game_state.txt: " .. ((BB.named_loaded == restored) and "same" or ((BB.named_loaded == "") and "empty" or "different")))
	end
	bb_personality_run()
	bb_state_save()
	bb_status_write()
end)

bb_on("TimeTrigger", function(context)
	local s = context.string
	if type(s) ~= "string" then return end
	if string.sub(s, 1, 18) == "rom_intro_mission_" then
		BB.intro_marker = BB.poll
		BB.intro_marker_name = s
		bb_log("INTRO marker " .. s)
		return
	end
	if s == "check_intro_runs" then
		BB.intro_check_poll = BB.poll
		bb_log("INTRO marker " .. s)
		return
	end
	if s ~= "tw_brain_poll" then return end
	bb_poll()
end)

TW = { BB = BB, log = bb_log, armies = bb_armies, main_army = bb_main_army, world = bb_world, region_pos = bb_region_pos,
	lookup = bb_lookup, num = bb_num, dist = bb_dist, march_issue = bb_march_issue,
	state_save = bb_state_save, state_text = bb_state_text, load_orders = bb_read_orders, status = bb_status_write,
	poll = bb_poll, keeper_scan = bb_keeper_scan, sod = bb_sod,

	roster = bb_roster, side_phase = bb_side_phase, order_new = bb_order_new, order_aim = bb_order_aim,
	order_check = bb_order_check, snap = bb_snap, walk_note = bb_walk_note, reach = bb_reach, lm_region = bb_lm_region, rome_spend = bb_rome_spend,
	targets = bb_targets, regions_load = bb_regions_load,

	battles_switch = bb_battles_switch, personality_run = bb_personality_run }
bb_log("campaign script loaded (rulers: " .. table.concat(BB.rulers, ",") .. ")")

TW.march_clear = function(key, why)
	local F = BB.f[key]
	local M = F and F.march
	if not M then return false end
	bb_log("MARCH ended " .. key .. ": " .. tostring(M.region) .. " " .. tostring(why) .. " (army " .. tostring(M.army) .. ")")
	bb_stance_off(key, M); F.march = nil
	bb_state_save()
	return true
end
TW.ext_set = function(k, v)
	BB.ext[k] = v
	bb_state_save()
end
TW.ext_get = function(k) return BB.ext[k] end

TW.aim_live = function(key)
	local F = BB.f[key]
	local M = F and F.march
	if not M or (M.verb ~= "march" and M.verb ~= "take") or not M.region then return nil end
	local world = bb_world()
	local pos = bb_region_pos(world, M.region)
	if not pos then return M.region end
	if pos.owner == key then return nil end
	if M.owner and M.owner ~= "?" and pos.owner ~= M.owner then
		bb_log("MARCH ended " .. key .. ": " .. M.region .. " changed hands to " .. tostring(pos.owner)); bb_stance_off(key, M); F.march = nil
		return nil
	end
	local at = false
	pcall(function() for _, k in ipairs((bb_wars(world, key))) do if k == pos.owner then at = true end end end)
	if not at then
		local war, peace, applied = false, false, false
		pcall(function()
			for _, it in ipairs(bb_orders_get(BB.turn) or {}) do
				if not it.bad and it.faction == key then
					local verb, other = string.match(it.rest, "^%S+%s+(%S+)%s+(%S+)")
					if other == pos.owner and verb == "declare_war" then war = true; if BB.done[it.id] then applied = true end end
					if other == pos.owner and verb == "make_peace" then peace = true end
				end
			end
		end)
		if war and not peace then
			if not applied and not BB.logged["WK" .. key .. "." .. tostring(BB.turn)] then
				BB.logged["WK" .. key .. "." .. tostring(BB.turn)] = true
				bb_log("MARCH kept " .. key .. ": not yet at war with " .. tostring(pos.owner) .. ", but declare_war on him is in this turn's orders, not yet applied")
			end
			if applied and not BB.logged["WKA" .. key .. "." .. tostring(BB.turn)] then
				BB.logged["WKA" .. key .. "." .. tostring(BB.turn)] = true
				bb_log("MARCH kept " .. key .. ": not yet at war with " .. tostring(pos.owner) .. "; his declare_war on him was applied this turn, the game does not show the war yet")
			end
			return M.region
		end
		bb_log("MARCH ended " .. key .. ": no longer at war with " .. tostring(pos.owner)); bb_stance_off(key, M); F.march = nil
		return nil
	end
	return M.region
end
