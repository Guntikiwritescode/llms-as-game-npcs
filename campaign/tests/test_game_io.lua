local HERE = string.match(arg[0] or "", "^(.*)/[^/]*$") or "."
local FW_SCRIPT, FE_SCRIPT = arg[1], arg[2]
local F = dofile(HERE .. "/fake_game.lua")({ here = HERE, script = FW_SCRIPT, dir = arg[3], game_io = "default/", chain = true, parthia = true })
local dir, gi, nck, ncase, finish, ctx, fresh, fresh_dir, loglines, poll, oid, orders =
	F.dir, F.gi, F.nck, F.ncase, F.finish, F.ctx, F.fresh, F.fresh_dir, F.loglines, F.poll, F.oid, F.orders

local DEFAULT_DIR = dir .. "default/"
local ENVD = string.sub(dir, 1, -2)
local real_getenv = os.getenv
local function env_on() os.getenv = function(k) if k == "TW_GAME_IO" then return ENVD end return real_getenv(k) end end
local function env_off() os.getenv = function(k) if k == "TW_GAME_IO" then return nil end return real_getenv(k) end end
local function lines_of(file, pat) local t = {} local f = io.open(dir .. file, "r"); if not f then return t end for l in f:lines() do if string.find(l, pat, 1, true) then t[#t + 1] = l end end f:close() return t end
local function exists(file) local f = io.open(dir .. file, "r"); if f then f:close(); return true end return false end
local function one_round(script, light)
	SCRIPT_FILE, ATK_FILE = script, nil
	gi.force_declare_war = REAL_FDW
	fresh(2, { seat = "rom_parthia\n", rulers = "rom_rome\nrom_carthage\nrom_macedon\n" })
	H.FactionTurnStart(ctx("rom_parthia", true, 2))
	if light then return end
	orders(2, { "t2 rom_macedon march rom_macedonia_thessalia army=18 turns=3 #" .. oid(2, "rom_macedon", 1, "00000001") })
	poll(6)
	H.FactionTurnEnd(ctx("rom_parthia", true, 2))
	H.FactionTurnStart(ctx("rom_macedon", false, 2))
	H.FactionBeginTurnPhaseNormal(ctx("rom_macedon", false, 2))
end
ncase("game folder from the environment", function()
	env_on()
	one_round(FW_SCRIPT)
	nck(TW.BB.dir == dir and #loglines("RULERS source=rulers_on.txt rulers=rom_rome,rom_carthage,rom_macedon") == 1,
		"TW_GAME_IO=" .. ENVD .. " (no last '/'): folder is " .. tostring(TW.BB.dir) .. " and it reads rulers_on.txt there")
	nck(#loglines("STATE turn=2 | faction=rom_macedon |") == 1 and #loglines("APPLIED: rom_macedon march rom_macedonia_thessalia army=18 turns=3") == 1,
		"writes from_game.log and runs the orders file there")
	nck(exists("atk.log") and #lines_of("atk.log", "ATTACK_ORDERS") >= 1, "the attack orders write atk.log there (build ATTACK_ORDERS)")
	nck(#lines_of("diplo.log", "join war off loaded build_id=JOINWAR") == 1, "joinwar writes diplo.log there")
	nck(#lines_of("probe.log", "world dump loaded") == 1, "the probe tail writes probe.log there")
	nck(#loglines("handler error") == 0, "no handler error")
end)
ncase("no game folder in the environment", function()
	env_off()
	one_round(FW_SCRIPT, true)
	nck(TW.BB.dir == DEFAULT_DIR and not exists("from_game.log") and not exists("atk.log") and not exists("diplo.log") and not exists("probe.log"),
		"no TW_GAME_IO: scripts use the compiled-in folder")
end)
ncase("front end", function()
	env_on()
	fresh_dir(dir)
	FC_TEST_DIR = nil
	AddEventCallBack = AddEventCallBack or function() end
	local src = io.open(FE_SCRIPT):read("*a")
	assert(loadstring(src))()
	nck(#lines_of("from_game.log", "FC 1 ") == 1 and #lines_of("from_game.log", "BUILD_ID") == 1, "frontend.lua writes FC lines to TW_GAME_IO's from_game.log")
end)
os.getenv = real_getenv
finish("test_game_io")
