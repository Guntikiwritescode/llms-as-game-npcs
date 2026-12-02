-- Offline test of frontend.lua on a fake front end: menu clicks, refusals and errors.
-- Usage: lua5.1 test_frontend.lua FRONTEND.lua WORK_DIR/
local script, dir = arg[1], arg[2]
local function q(s) return "'" .. (string.gsub(s, "'", "'\\''")) .. "'" end   -- shell-quote a path
local here = string.match(arg[0], "^(.*/)") or "./"
local F = dofile(here .. "fakeui.lua")
os.execute("rm -rf " .. q(dir) .. " && mkdir -p " .. q(dir))
local function wr(sub, name, s) os.execute("mkdir -p " .. q(dir .. sub)); local f = io.open(dir .. sub .. "/" .. name, "w"); f:write(s); f:close() end
local function log_of(sub)
	local t = {}
	local f = io.open(dir .. sub .. "/from_game.log", "r")
	if f then for l in f:lines() do t[#t + 1] = l end f:close() end
	return table.concat(t, "\n")
end
local src = io.open(script):read("*a")
local fn_total = 0
local function check(c, m) if not c then error("FAIL: " .. m, 2) end fn_total = fn_total + 1 end
local function has(s, pat) return string.find(s, pat, 1, true) ~= nil end

local function menu(opts)
	opts = opts or {}
	local root = F.node("root")
	local main = root:add(F.node("main_menu"))
	local hbpanel = root:add(F.node("hb_panel", { visible = false }))
	local S = { root = root }
	local hb = main:add(F.node("button_historical_battle", { visible = not opts.late_hb, on_click = function() hbpanel.visible = true; main.visible = false end }))
	S.hb = hb
	main:add(F.node("button_quit"))
	for _, nm in ipairs({ "Cannae", "Pydna", "Raphia" }) do hbpanel:add(F.node(nm, { on_click = function() S.picked = nm end })) end
	hbpanel:add(F.node("button_start", { on_click = function() S.battle_started = true end }))
	return root, S
end

local function scenario(name, mode_lines, opts, body)
	local sub = name
	F.install()
	_G.SA_TEST_DIR = dir .. sub .. "/"
	if mode_lines then wr(sub, "frontend_mode.txt", mode_lines) else os.execute("mkdir -p " .. q(dir .. sub)) end
	local root, S = menu(opts)
	local fn, err = loadstring(src); assert(fn, err)
	fn()
	F.fire("UICreated", { string = "FrontEnd UI", component = root })
	body(S, sub)
end

scenario("no_mode_file", nil, nil, function(S, sub)
	F.run(20000)
	check(#F.clicks == 0 and F.sim_calls == 0, "no click without a mode file")
end)

scenario("battle_click", "battle Pydna click", { late_hb = true }, function(S, sub)
	F.at(7000, function() S.hb.visible = true end)
	F.run(30000)
	check(F.clicks[1] == "button_historical_battle" and F.clicks[2] == "Pydna" and F.clicks[3] == "button_start" and #F.clicks == 3,
		"click order: " .. table.concat(F.clicks, ","))
	check(S.picked == "Pydna" and S.battle_started, "the menu saw Pydna picked, then start")
	local lg = log_of(sub)
	check(has(lg, "try=2"), "the late button was retried")
	check(has(lg, "CHAIN last click done"), "chain finished")
end)

scenario("gives_up", "battle Pydna click", { late_hb = true }, function(S, sub)
	F.run(120000)
	check(#F.clicks == 0, "no click without the button")
	check(has(log_of(sub), "gave up after 60 tries"), "gave up logged")
	local n = 0
	for _ in string.gmatch(log_of(sub), "CHAIN step 1 click button_historical_battle") do n = n + 1 end
	check(n == 60, "exactly 60 tries, got " .. n)
end)

scenario("unknown_mode", "dance", nil, function(S, sub)
	F.run(10000)
	check(#F.clicks == 0 and has(log_of(sub), "refused"), "refused")
end)

scenario("click_error", "battle Raphia click", nil, function(S, sub)
	F.click_error = true
	F.run(5000)
	F.click_error = false
	F.run(30000)
	check(has(log_of(sub), "pcall_ok=false"), "error logged")
	check(F.clicks[1] == "button_historical_battle", "after the error it went on")
	F.click_error = nil
end)

scenario("other_ui", "battle Cannae click", nil, function(S, sub)
	F.fire("UICreated", { string = "Campaign UI", component = S.root })
	F.run(10000)
	check(#F.clicks == 3, "clicked the chain once")
end)

print(fn_total .. " cases pass")
