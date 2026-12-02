-- Fake game environment the Lua tests run the scripts in.
return function(opt)
	local function q(s) return "'" .. (string.gsub(s, "'", "'\\''")) .. "'" end   -- shell-quote a path
	local HERE = opt.here
	local dir = opt.dir
	if string.sub(dir, -1) ~= "/" then dir = dir .. "/" end
	local game_io = opt.game_io and (dir .. opt.game_io) or dir
	SCRIPT_FILE, ATK_FILE = opt.script, opt.atk
	local function fresh_dir(d)
		assert(string.find(d, "/tw_lua", 1, true), "work folder must hold /tw_lua")
		os.execute("rm -rf " .. q(d) .. " && mkdir -p " .. q(d))
	end
	fresh_dir(dir)
	local real_rename = os.rename
	CLOCK = 40000
	os.time = function() error("os.time called by the script") end
	os.clock = function() error("os.clock called by the script") end
	os.date = function(fmt)
		local c = math.floor(CLOCK) % 86400
		if fmt == "*t" then return { hour = math.floor(c / 3600), min = math.floor((c % 3600) / 60), sec = c % 60 } end
		return string.format("%02d:%02d:%02d", math.floor(c / 3600), math.floor((c % 3600) / 60), c % 60)
	end

	local NP, NF = 0, 0
	local NCHK = 0
	local function ck(cond, msg)
		NCHK = NCHK + 1
		NP = NP + 1
		if not cond then error("CHECK FAILED #" .. NCHK .. ": " .. tostring(msg), 2) end
	end
	local function done(name, extra)
		print("scenario " .. name .. ": all cases pass (" .. NCHK .. " checks" .. (extra and (", " .. extra) or "") .. ")")
		NCHK = 0
	end
	local function nck(cond, msg) if cond then NP = NP + 1 else NF = NF + 1; print("FAIL " .. msg) end end
	local function ncase(name, fn) local ok, err = pcall(fn); if not ok then NF = NF + 1; print("FAIL " .. name .. ": stopped: " .. tostring(err)) end end
	local function finish(name)
		print((NF == 0 and (name .. " PASS") or (name .. " FAIL")) .. " (" .. NP .. " pass, " .. NF .. " fail)")
		os.exit(NF == 0 and 0 or 1)
	end
	local function atklines(pat) local t = {} local f = io.open(dir .. "atk.log", "r"); if not f then return t end for l in f:lines() do if string.find(l, pat, 1, true) then t[#t + 1] = l end end f:close() return t end
	local function wr(name, s) local f = assert(io.open(dir .. name, "w")); f:write(s); f:close() end
	local function readf(name) local f = io.open(dir .. name, "r"); if not f then return nil end local s = f:read("*a"); f:close(); return s end
	local function rmf(name) os.remove(dir .. name) end

	local function key(a, b) if a < b then return a .. "|" .. b else return b .. "|" .. a end end
	TREAS = {}
	local function setup()
		calls, handlers, pending = {}, {}, {}
		NAMED, SEEN = {}, {}
		wars = { [key("rom_rome", "rom_etruscan")] = true, [key("rom_carthage", "rom_turdetani")] = true, [key("rom_macedon", "rom_tylis")] = true }
		LEADERS = { rom_carthage = "names_name_100", rom_macedon = "names_name_200", rom_rome = "names_name_300" }
		ARMIES = {
			rom_macedon = { { cqi = 18, x = 100, y = 100, units = 15, ap = 100 } },
			rom_carthage = { { cqi = 5, x = 130, y = 295, units = 5, ap = 100 } },
			rom_rome = { { cqi = 77, x = 150, y = 150, units = 10, ap = 100 } },
			rom_tylis = { { cqi = 300, x = 104, y = 103, units = 8 } },
		}
		CITIES = { rom_thracia_byzantion = { owner = "rom_tylis", x = 150, y = 100 }, rom_macedonia_thessalia = { owner = "rom_athens", x = 100, y = 40 },
			rom_macedonia_makedonia = { owner = "rom_macedon", x = 95, y = 95 }, rom_baetica_baeturia = { owner = "rom_turdetani", x = 130, y = 250 },
			rom_latium_roma = { owner = "rom_rome", x = 200, y = 300 } }
	end
	setup()
	scripting = { game_interface = {} }
	local gi = scripting.game_interface
	local function rec(n, ...) local t = {} for i, v in ipairs({...}) do t[i] = tostring(v) end calls[#calls + 1] = n .. "(" .. table.concat(t, ",") .. ")" end
	function gi:force_declare_war(a, b) rec("force_declare_war", a, b); local c = "force_declare_war(" .. a .. "," .. b .. ")"; SEEN[c] = SEEN[c] or (readf("applied.txt") or ""); wars[key(a, b)] = true end
	function gi:force_make_peace(a, b) rec("force_make_peace", a, b); local c = "force_make_peace(" .. a .. "," .. b .. ")"; SEEN[c] = SEEN[c] or (readf("applied.txt") or ""); wars[key(a, b)] = nil end
	function gi:force_diplomacy() end
	function gi:treasury_mod(a, n) rec("treasury_mod", a, n) end
	function gi:add_time_trigger(id, t) if ARM_FAIL then error("arm failed") end pending[#pending + 1] = id end
	function gi:end_turn(x) rec("end_turn", x); SEEN.end_status = readf("game_status.txt") end
	function gi:disable_end_turn(x) rec("disable_end_turn", x) end
	function gi:disable_saving_game(x) rec("disable_saving_game", x) end
	function gi:enable_movement_for_character(s) rec("enable_movement_for_character", s) end
	function gi:disable_movement_for_character(s) rec("disable_movement_for_character", s) end
	function gi:disable_movement_for_faction(s) rec("disable_movement_for_faction", s) end
	function gi:enable_movement_for_faction(s) rec("enable_movement_for_faction", s) end
	function gi:move_to(s, x, y, b) rec("move_to", s, x, y, b) end

	function gi:replenish_action_points(s) rec("replenish_action_points", s) end
	function gi:add_circle_area_trigger(x, y, r, n, f, a, b, c) rec("add_circle_area_trigger", x, y, r, n, f, a, b, c) end
	function gi:remove_area_trigger(n) rec("remove_area_trigger", n) end
	function gi:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(a, b, c) rec("cai_promote", a, b, c) end
	function gi:cai_strategic_stance_manager_clear_all_promotions_between_factions(a, b) rec("cai_clear", a, b) end
	function gi:force_character_force_into_stance(s, st) rec("force_character_force_into_stance", s, st) end
	function gi:create_force(f, units, region, x, y, id, mp) rec("create_force", f, units, region, x, y, id, mp) end
	function gi:override_ui(n, v) rec("override_ui", n, v) end
	MODIFY_FAIL = false
	function gi:win_next_autoresolve_battle(f) rec("win_next_autoresolve_battle", f) end
	function gi:modify_next_autoresolve_battle(a, b, c, e, w) if MODIFY_FAIL then error("modify refused") end rec("modify_next_autoresolve_battle", a, b, c, e, w) end

	PERS_MODE = "ok"
	function gi:force_change_cai_faction_personality(f, k)
		rec("force_change_cai_faction_personality", f, k)
		if PERS_MODE == "reject_ours" and string.find(k, "^tw_brain") then error("unknown personality") end
		if PERS_MODE == "reject_all" then error("nope") end
	end
	function gi:set_general_offered_dilemma_permitted(v) rec("set_general_offered_dilemma_permitted", v) end
	function gi:set_event_generation_enabled(v) rec("set_event_generation_enabled", v) end
	function gi:enable_auto_generated_missions(v) rec("enable_auto_generated_missions", v) end
	function gi:save_named_value(n, v, c) rec("save_named_value", n); NAMED[n] = v end
	function gi:load_named_value(n, d, c) rec("load_named_value", n); if NAMED[n] ~= nil then return NAMED[n] end return d end
	function gi:model() return { world = function() return world end, turn_number = function() return CUR_TURN end, pending_battle = function() return PB end } end
	local function region_obj(r)
		return { name = function() return r end, owning_faction = function() return { name = function() return CITIES[r].owner end } end,
			settlement = function() return { logical_position_x = function() return CITIES[r].x end, logical_position_y = function() return CITIES[r].y end } end }
	end

	scripting.AddEventCallBack = function(ev, fn)
		local prev = handlers[ev]
		if opt.chain and prev then handlers[ev] = function(c) prev(c); fn(c) end else handlers[ev] = fn end
	end
	local function faction(k)
		local fac = { name = function() return k end }
		local function mine() local n = 0 for p in pairs(wars) do if string.find("|" .. p .. "|", "|" .. k .. "|", 1, true) then n = n + 1 end end return n end
		fac.region_list = function(self)
			local m = {}
			for r, c in pairs(CITIES) do if c.owner == k then m[#m + 1] = r end end
			table.sort(m)
			return { num_items = function() return #m end, item_at = function(_, i) return region_obj(m[i + 1]) end }
		end
		fac.military_force_list = function(self)
			local a = ARMIES[k] or {}
			return { num_items = function() return #a end,
				item_at = function(_, i) local x = a[i + 1]; return {
					is_army = function() return true end, has_general = function() return true end,
					general_character = function() return { cqi = function() return x.cqi end,
						get_forename = function() if x.nofn then return "" end return "names_fn_" .. x.cqi end, get_surname = function() return "" end,
						logical_position_x = function() return x.x end, logical_position_y = function() return x.y end,
						character_type = function(_, t) return t == "general" and x.gen ~= false end, in_settlement = function() return x.ins == true end,
						action_points_remaining_percent = function() return x.ap end,
						display_position_x = function() return x.dx end, display_position_y = function() return x.dy end,
						has_region = function() return x.reg ~= false end,
						region = function() if x.rname then return { name = function() return x.rname end } end end } end,
					unit_list = function() return { num_items = function() return x.units end,
						item_at = function(_, j) return { unit_key = function() return "unit_" .. j end } end } end } end }
		end
		fac.treasury = function(self) return TREAS[k] end
		fac.faction_leader = function(self)
			local l = LEADERS[k]
			if l == "error" then error("no leader") end
			if l == nil then return nil end
			return { get_forename = function() return l end }
		end
		fac.at_war = function(self) return mine() > 0 end
		fac.num_factions_in_war_with = function(self) return mine() end
		fac.treaty_details = function(self)
			if TD_FAIL == k then error("treaty_details refused") end
			local t = {}
			for _, o in ipairs(ALL) do if o ~= k then t[o] = { culture = "x" }; if wars[key(k, o)] then t[o][1] = "current_treaty_at_war" end end end
			return t
		end
		return fac
	end
	world = { faction_by_key = function(self, k) return faction(k) end,
		region_manager = function(self) return { region_by_key = function(_, r) return region_obj(r) end } end,
		faction_list = function(self) return { num_items = function() return #ALL end, item_at = function(_, i) return faction(ALL[i + 1]) end } end }
	local function ctx(name, human, turn)
		return { faction = function() return { name = function() return name end, is_human = function() return human end,
			model = function() return { turn_number = function() return turn end, world = function() return world end } end } end }
	end

	UIComponent = function(c) return c end
	local function mkui(id, vis, state)
		local o = { id = id, vis = (vis ~= false), clicks = 0, state = state or "active" }
		function o:Visible() return self.vis end
		function o:SimulateClick() self.clicks = self.clicks + 1; return true end
		function o:CurrentState() return self.state end
		UI[id] = o
		return o
	end
	scripting.m_root = { Find = function(_, id) return UI[id] end, InterfaceFunction = function(_, n) rec("InterfaceFunction", n) end }

	DEFAULT_SET = { id = "button_set_attack", vis = true }
	function DEFAULT_SET:Visible() return self.vis end
	function DEFAULT_SET:Find(id) return UI[id] end

	DEFAULT_PANELS = {}
	if opt.panels then
		for _, pid in ipairs({ "events", "event_ally_attacked", "radar_things" }) do
			local p = { id = pid, vis = true }
			function p:Visible() return self.vis end
			function p:Find(id) return UI[id] end
			DEFAULT_PANELS[pid] = p
		end
	end

	function mkendbtn(vis, state)
		local o = mkui("button_end_turn", vis, state)
		function o:SimulateClick() self.clicks = self.clicks + 1; rec("click", "button_end_turn"); SEEN.end_status = readf("game_status.txt"); return true end
		return o
	end

	local function mkch(fac, strength, n)
		return { cqi = function() return 1 end, faction = function() return { name = function() return fac end } end,
			military_force = function() return { unit_list = function() return { num_items = function() return n end,
				item_at = function() return { percentage_proportion_of_full_strength = function() return strength / n end } end } end } end }
	end
	local function mkpb(att_fac, att_s, def_fac, def_s)
		local a, d = mkch(att_fac, att_s, 4), mkch(def_fac, def_s, 4)
		return { has_attacker = function() return true end, has_defender = function() return true end, attacker = function() return a end, defender = function() return d end }
	end

	local function load_script()
		local src = io.open(SCRIPT_FILE):read("*a")
		if game_io ~= dir then os.execute("mkdir -p " .. q(game_io)) end
		src = string.gsub(src, "@GAME_IO@", game_io)
		assert(loadstring(src))()
		if ATK_FILE then
			local s2 = io.open(ATK_FILE):read("*a")
			s2 = string.gsub(s2, "@GAME_IO@", game_io)
			assert(loadstring(s2))()
		end
		return handlers
	end
	local function count(prefix) local n = 0 for _, c in ipairs(calls) do if string.sub(c, 1, #prefix) == prefix then n = n + 1 end end return n end
	local function loglines(pat) local t = {} local f = io.open(dir .. "from_game.log", "r"); if not f then return t end for l in f:lines() do if string.find(l, pat, 1, true) then t[#t + 1] = l end end f:close() return t end
	local function first_at(pat) local i = 0 local f = io.open(dir .. "from_game.log", "r"); if not f then return 1e9 end for l in f:lines() do i = i + 1; if string.find(l, pat, 1, true) then f:close(); return i end end f:close() return 1e9 end
	local function fire(Hh, id) Hh.TimeTrigger({ string = id }) end
	local function take(id) for i, p in ipairs(pending) do if p == id then table.remove(pending, i); return true end end return false end
	local function npend(id) local n = 0 for _, p in ipairs(pending) do if p == id then n = n + 1 end end return n end

	local function poll(n) for i = 1, (n or 1) do assert(take("tw_brain_poll"), "no poll armed"); CLOCK = CLOCK + 3; fire(H, "tw_brain_poll") end end
	local function status() local kv = {} for l in string.gmatch(readf("game_status.txt") or "", "[^\n]+") do local k, v = string.match(l, "^(%w+)=(.*)$"); if k then kv[k] = v end end return kv end
	local FIXTURE = table.concat({
		"rom_macedonia_makedonia macedonia 0 L11 95 95 60.0 70.0",
		"rom_thracia_byzantion thracia 1 L11 130 100 85.0 80.0",
		"rom_baetica_baeturia baetica 0 L12 130 250 85.0 190.0",
		"rom_baetica_turdetania baetica 1 L12 140 300 94.0 230.0",
		"rom_africa_carthago africa 1 L12 130 335 85.0 260.0",
		"rom_asia_phrygia asia 0 L13 300 100 200.0 80.0",
		"PROV macedonia L11", "PROV thracia L11", "PROV baetica L12", "PROV africa L12", "PROV asia L13",
		"CROSS L11 L13 rom_sea_x rom_thracia_byzantion rom_asia_phrygia 1", "" }, "\n")
	local REAL_REGIONS = HERE .. "/../regions.txt"
	local function fresh(turn, opts)
		opts = opts or {}
		setup(); CUR_TURN, PB, UI = turn or 1, nil, {}
		ENDBTN = mkendbtn()
		PERS_MODE = "ok"
		scripting.m_root.Find = function(_, id) if id == "button_set_attack" and UI[id] == nil then return DEFAULT_SET end if DEFAULT_PANELS[id] and UI[id] == nil then return DEFAULT_PANELS[id] end return UI[id] end
		os.rename = real_rename
		fresh_dir(dir)
		if not opts.noauto then wr("autoplay_on.txt", (opts.last or "11") .. "\n") end
		if opts.pers then wr("personality_on.txt", opts.pers) end
		if opts.seat then wr("seat.txt", opts.seat) end
		if opts.rulers then wr("rulers_on.txt", opts.rulers) end
		if opts.prep then opts.prep() end
		if opts.ares then wr("autoresolve_on.txt", "") end
		if opts.fixture then wr("regions.txt", FIXTURE) end
		if opts.real then os.execute("cp " .. q(REAL_REGIONS) .. " " .. q(dir .. "regions.txt")) end
		H = load_script()
		if not opts.nofirst then H.FirstTickAfterWorldCreated({}) end
		return H
	end
	local function oid(t, f, i, h) return t .. "." .. f .. "." .. i .. "." .. h end

	local function orders(turn, lines, o)
		o = o or {}
		local body = "ORDERS v2 turn=" .. turn .. " load=1 rulers=3\n"
		for _, l in ipairs(lines) do body = body .. l .. "\n" end
		if not o.noend then body = body .. "END " .. (o.m or #lines) .. "\n" end
		wr("orders_t" .. turn .. ".tmp", body)
		assert(real_rename(dir .. "orders_t" .. turn .. ".tmp", dir .. "orders_t" .. turn .. ".txt"))
	end
	local function human(t) H.FactionTurnStart(ctx("rom_rome", true, t)) end
	local function brain(n, t) H.FactionTurnStart(ctx(n, false, t)) end
	local function BBf() return TW.BB end
	local function army_gone_world()
		wars[key("rom_macedon", "rom_epirus")] = true
		CITIES.rom_macedonia_epeiros = { owner = "rom_epirus", x = 400, y = 357 }
		ARMIES.rom_macedon = { { cqi = 18, x = 417, y = 356, units = 8, ap = 100 }, { cqi = 23, x = 481, y = 393, units = 11, ap = 100 },
			{ cqi = 20, x = 462, y = 371, units = 6, ap = 100 } }
		ARMIES.rom_epirus = { { cqi = 389, x = 400, y = 357, units = 8 } }
	end

	local function seq_run(scriptf, atkf, orders_by_turn, opts)
		opts = opts or {}
		SCRIPT_FILE, ATK_FILE = scriptf, atkf
		gi.force_declare_war = REAL_FDW
		local t1, t2 = opts.t1 or 7, opts.t2 or 10
		fresh(t1, { seat = opts.seat or "rom_parthia\n", last = tostring(t2 + 5) })
		;(opts.world or army_gone_world)()
		for t = t1, t2 do
			CUR_TURN = t
			if opts.each then opts.each(t)
			elseif t == 8 then
				local keep = {}
				for _, a in ipairs(ARMIES.rom_macedon) do if a.cqi ~= 18 then keep[#keep + 1] = a end end
				ARMIES.rom_macedon = keep
			end
			H.FactionTurnStart(ctx("rom_parthia", true, t))
			local body = {}
			for i, l in ipairs(orders_by_turn[t] or {}) do body[#body + 1] = "t" .. t .. " rom_macedon " .. l .. " #" .. oid(t, "rom_macedon", i, string.format("%08x", i)) end
			orders(t, body)
			poll(6)
			H.FactionTurnEnd(ctx("rom_parthia", true, t))
			H.FactionTurnStart(ctx("rom_macedon", false, t))
			H.FactionBeginTurnPhaseNormal(ctx("rom_macedon", false, t))
			for _, l in ipairs(atklines("PATH_REQ t=" .. t .. " fac=rom_macedon job=")) do
				local job, req, x, y = string.match(l, "job=(%d+) req=(%S+) from %S+ to (%-?%d+),(%-?%d+)")
				if job then
					if opts.noroute then wr("path_ans.txt", "ANS " .. req .. " none - none why=no_path\n")
					else wr("path_ans.txt", "ANS " .. (opts.ansid or req) .. " " .. x .. " " .. y .. " " .. (opts.kind or "land") .. " hexes=40 legs=" .. ((opts.kind or "land") == "land" and "land40" or "land3/sea37") .. "\n") end
					for i = 1, 5 do
						if not take("tw_atk_go_" .. job) then break end
						CLOCK = CLOCK + 2
						fire(H, "tw_atk_go_" .. job)
					end
				end
			end
			H.FactionTurnEnd(ctx("rom_macedon", false, t))
			if opts.after then opts.after(t) end
		end
	end

	ALL = { "rom_etruscan", "rom_rome", "rom_carthage", "rom_epirus", "rom_athens", "rom_turdetani", "rom_macedon", "rom_sparta", "rom_tylis" }
	if opt.parthia then ALL[#ALL + 1] = "rom_parthia" end
	REAL_FDW = gi.force_declare_war
	return {
		dir = dir, gi = gi, rec = rec, key = key, ck = ck, done = done, nck = nck, ncase = ncase, finish = finish,
		wr = wr, readf = readf, rmf = rmf, ctx = ctx, mkui = mkui, mkpb = mkpb,
		fresh = fresh, fresh_dir = fresh_dir, load_script = load_script, count = count, loglines = loglines, first_at = first_at,
		fire = fire, take = take, npend = npend, poll = poll, status = status, oid = oid, orders = orders,
		atklines = atklines, seq_run = seq_run, human = human, brain = brain, BBf = BBf, real_rename = real_rename, setup = setup, REAL_REGIONS = REAL_REGIONS,
	}
end
