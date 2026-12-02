-- Front end of the stand-alone battle, appended to a copy of the game's data.pack/lua_scripts/frontend_scripted.lua.
-- Inactive unless game_io/frontend_mode.txt exists; its first line "battle <Name> click" (Cannae, Pydna, Raphia) clicks button_historical_battle, <Name>, button_start.
-- Log: game_io/from_game.log, lines "front end <seq> <HH:MM:SS> text"; the first line is "BUILD_ID <id>".
local SA = { dir = rawget(_G, "SA_TEST_DIR") or "@GAME_IO@", out = nil, seq = 0, root = nil,
	i = 1, tries = 0, max_tries = 60 }

local SA_BUILD_ID = "SA_BUILD_ID_PLACEHOLDER"

pcall(function()
	local f = io.open(SA.dir .. "from_game.log", "a")
	if f then SA.out = f end
end)

local function sa_log(msg)
	SA.seq = SA.seq + 1
	local t = "?"
	pcall(function() t = os.date("%H:%M:%S") end)
	local line = "front end " .. tostring(SA.seq) .. " " .. t .. " " .. tostring(msg)
	if SA.out then pcall(function() SA.out:write(line .. "\n"); SA.out:flush() end) end
	pcall(function() out.ting(line) end)
end
sa_log("BUILD_ID " .. SA_BUILD_ID)

local function sa_trim(s) s = string.gsub(s, "^%s+", ""); s = string.gsub(s, "%s+$", ""); return s end

local function sa_read_lines(name)
	local lines = {}
	local fh = io.open(SA.dir .. name, "r")
	if not fh then return nil end
	for l in fh:lines() do lines[#lines + 1] = sa_trim(l) end
	fh:close()
	return lines
end

local function sa_build_steps(words)
	if words[1] ~= "battle" then return nil, "unknown mode " .. tostring(words[1]) end
	local name = words[2]
	if not name or name == "" then return nil, "battle needs a name" end
	return { name = name, list = {
		{ id = "button_historical_battle", after = 1500 }, { id = name, after = 1500 }, { id = "button_start", after = 0 } } }
end

local function sa_find(id)
	local ok, c = pcall(function() return SA.root:Find(id) end)
	if not ok then return nil, "find_error:" .. tostring(c) end
	return c
end

local function sa_step()
	local st = SA.plan.list[SA.i]
	if not st then sa_log("CHAIN done"); return end
	SA.tries = SA.tries + 1
	local c, ferr = sa_find(st.id)
	local res, ok = nil, false
	if c ~= nil then
		ok, res = pcall(function() return UIComponent(c):SimulateClick() end)
	end
	sa_log("CHAIN step " .. SA.i .. " click " .. st.id .. " try=" .. SA.tries .. " found=" .. tostring(c ~= nil) ..
		" pcall_ok=" .. tostring(ok) .. " result=" .. tostring(res) .. (ferr and (" " .. ferr) or ""))
	if c ~= nil and ok and res ~= false then
		SA.i = SA.i + 1
		SA.tries = 0
		if SA.plan.list[SA.i] then Timers.register_singleshot("sa_step", st.after) else sa_log("CHAIN last click done") end
	elseif SA.tries < SA.max_tries then
		Timers.register_singleshot("sa_step", 1000)
	else
		sa_log("CHAIN step " .. SA.i .. " (" .. st.id .. ") gave up after " .. SA.max_tries .. " tries")
	end
end

local function sa_on_ui_created(context)
	if context.string ~= "FrontEnd UI" then return end
	SA.root = UIComponent(context.component)
	sa_log("UICreated FrontEnd UI")
	local lines = sa_read_lines("frontend_mode.txt")
	if not lines or not lines[1] or lines[1] == "" then return end
	local words = {}
	for w in string.gmatch(lines[1], "%S+") do words[#words + 1] = w end
	local plan, why = sa_build_steps(words)
	if not plan then sa_log("MODE " .. lines[1] .. " refused: " .. tostring(why)); return end
	SA.plan = plan
	sa_log("MODE " .. lines[1])

	Timers.register_singleshot("sa_step", 3000)
end

local function sa_on_timer(context)
	if context.string == "sa_step" then sa_step() end
end

AddEventCallBack("UICreated", function(context)
	local ok, err = pcall(sa_on_ui_created, context)
	if not ok then sa_log("ERROR UICreated handler: " .. tostring(err)) end
end)
AddEventCallBack("TimeTrigger", function(context)
	local ok, err = pcall(sa_on_timer, context)
	if not ok then sa_log("ERROR TimeTrigger handler: " .. tostring(err)) end
end)
