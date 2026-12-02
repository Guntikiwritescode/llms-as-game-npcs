-- Usage: lua5.1 tests/test_personality.lua personality.lua   (prints one line per failed scenario; exit code 1 on failure)
local path = arg[1]
local function run(mode)
	local calls, logs = {}, {}
	scripting = { game_interface = { force_change_cai_faction_personality = function(self, f, k)
		calls[#calls + 1] = f .. ":" .. k
		if mode == "reject_ours" and k:find("^tw_brain") then error("unknown personality") end
		if mode == "reject_all" then error("nope") end
	end } }
	dofile(path)
	local log = function(s) logs[#logs + 1] = s end
	apply_personalities(log); apply_personalities(log)   -- the second call must do nothing
	return calls, logs
end
local fails = 0
local function expect(name, cond) if not cond then fails = fails + 1; print("FAIL " .. name) end end
local c = run("ok")
expect("accepted", #c == 2 and c[1] == "rom_carthage:tw_brain_carthage" and c[2] == "rom_macedon:tw_brain_macedon")
local c2 = run("reject_ours")
expect("rejected, base keys used", #c2 == 4 and c2[2] == "rom_carthage:playable_carthaginian" and c2[4] == "rom_macedon:playable_greek")
local c3, l3 = run("reject_all")
expect("everything rejected, no crash", #c3 == 4 and #l3 == 4)
local no_rome = true
for _, k in ipairs(c) do if k:find("rom_rome") then no_rome = false end end
for _, k in ipairs(c2) do if k:find("rom_rome") then no_rome = false end end
expect("no call for Rome", no_rome)
expect("once only", #run("ok") == 2)
os.exit(fails == 0 and 0 or 1)
