-- Clicks the menu buttons named in game_io/fe_cmd.txt to start a campaign.
local function game_io_dir(default)
	local d = nil
	pcall(function() d = os.getenv("TW_GAME_IO") end)
	if type(d) == "string" and d ~= "" then
		if string.sub(d, -1) ~= "/" then d = d .. "/" end
		return d
	end
	return default
end
local FC = { dir = rawget(_G, "FC_TEST_DIR") or game_io_dir("@GAME_IO@"), out = nil, seq = 0, root = nil, last = nil, polls = 0, started = false }
pcall(function() local f = io.open(FC.dir .. "from_game.log", "a"); if f then FC.out = f end end)
local function fc_log(msg)
	FC.seq = FC.seq + 1
	local t = "?"
	pcall(function() t = os.date("%H:%M:%S") end)
	local line = "FC " .. tostring(FC.seq) .. " " .. t .. " " .. tostring(msg)
	if FC.out then pcall(function() FC.out:write(line .. "\n"); FC.out:flush() end) end
end
local FC_BUILD_ID = "BUILD_ID_PLACEHOLDER"
fc_log("BUILD_ID " .. FC_BUILD_ID)

local function fc_find(parent, id)
	local base = FC.root
	if parent then
		local okp, pp = pcall(function() return FC.root:Find(parent) end)
		if not okp or pp == nil then return nil, "parent " .. parent .. " not found" end
		base = UIComponent(pp)
	end
	local ok, c = pcall(function() return base:Find(id) end)
	if not ok or c == nil then return nil, "not found" end
	return c
end

local function fc_run(cmd)
	local w = {}
	for x in string.gmatch(cmd, "%S+") do w[#w + 1] = x end
	if w[1] == "click" and (#w == 2 or #w == 3) then
		local parent, id = nil, w[2]
		if #w == 3 then parent, id = w[2], w[3] end
		local c, why = fc_find(parent, id)
		local ok, res = false, nil
		if c ~= nil then ok, res = pcall(function() return UIComponent(c):SimulateClick() end) end
		fc_log("CLICK " .. cmd .. " found=" .. tostring(c ~= nil) .. " pcall_ok=" .. tostring(ok) .. " result=" .. tostring(res) .. (why and (" " .. why) or ""))
	else
		fc_log("UNKNOWN " .. cmd)
	end
end

local function fc_poll()
	FC.polls = FC.polls + 1
	local want = nil
	pcall(function() local f = io.open(FC.dir .. "fe_cmd.txt", "r"); if f then want = f:read("*l"); f:close() end end)
	if want then want = string.gsub(string.gsub(want, "^%s+", ""), "%s+$", "") end
	if want == "" then FC.last = nil end
	if want and want ~= "" and want ~= FC.last and FC.root then
		FC.last = want
		local ok, err = pcall(fc_run, want)
		if not ok then fc_log("ERROR " .. tostring(err)) end
	end
	if FC.polls < 1800 then Timers.register_singleshot("fc_poll", 2000) end
end

AddEventCallBack("UICreated", function(context)
	pcall(function()
		FC.root = UIComponent(context.component)
		fc_log("UICreated string=" .. tostring(context.string))
		if not FC.started then FC.started = true; Timers.register_singleshot("fc_poll", 1000) end
	end)
end)
AddEventCallBack("TimeTrigger", function(context)
	if context.string ~= "fc_poll" then return end
	local ok, err = pcall(fc_poll)
	if not ok then fc_log("ERROR poll: " .. tostring(err)) end
end)
