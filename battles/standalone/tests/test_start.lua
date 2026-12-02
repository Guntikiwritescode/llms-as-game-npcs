-- Offline test of start_template.lua with a stand-in battle manager: set-up, phase callbacks and battle.lua's callbacks.
-- Usage: lua5.1 test_start.lua START_TEMPLATE.lua
local tpl = io.open(arg[1]):read("*a")
local total = 0
local function check(c, m) if not c then error("FAIL: " .. m, 2) end total = total + 1 end
local function run(block_text)
	local phases, ev = {}, {}
	local battle = { suspend_contextual_advice = function(s, b) ev[#ev + 1] = "advice_" .. tostring(b) end,
		suppress_unit_voices = function(s, b) ev[#ev + 1] = "voices_" .. tostring(b) end, suppress_unit_musicians = function() end,
		steal_input_focus = function() ev[#ev + 1] = "steal" end, release_input_focus = function() ev[#ev + 1] = "release" end }
	local bm = { battle = battle, out = function() end,
		camera = function() return { fade = function(self, a, b) ev[#ev + 1] = "fade_" .. tostring(a) .. "_" .. tostring(b) end } end,
		register_phase_change_callback = function(self, ph, fn) phases[ph] = phases[ph] or {}; table.insert(phases[ph], fn) end }
	function bm:end_deployment() self.battle:release_input_focus(); self.battle:suppress_unit_voices(false); self.battle:suppress_unit_musicians(false) end
	function bm:suspend_contextual_advice(v) self.battle:suspend_contextual_advice(v) end
	function bm:setup_battle(cb)
		self.battle:suspend_contextual_advice(true); self.battle:suppress_unit_voices(true); self.battle:suppress_unit_musicians(true)
		self.battle:steal_input_focus()
		self:register_phase_change_callback("Deployed", function() self:end_deployment() end)
		self:register_phase_change_callback("Deployed", cb)
		self:register_phase_change_callback("Complete", function() self:suspend_contextual_advice(false) end)
	end
	_G.system = { ClearRequiredFiles = function() end }; _G.require = function() end
	_G.battle_manager = { new = function() return bm end }; _G.empire_battle = { new = function() return {} end }
	_G.STARTED, _G.cam = nil, nil
	local text = string.gsub(tpl, "%-%-@@BATTLE_BLOCK@@", function() return block_text end)
	local fn, err = loadstring(text); assert(fn, err); fn()
	local function fire(ph) for _, f in ipairs(phases[ph] or {}) do f() end end
	return phases, ev, fire
end
local function has(ev, x) for _, e in ipairs(ev) do if e == x then return true end end return false end
local function count(ev, x) local n = 0; for _, e in ipairs(ev) do if e == x then n = n + 1 end end return n end
do
	local phases, ev, fire = run("")
	check(has(ev, "advice_true") and has(ev, "steal"), "at load: advisor stopped, input taken (setup_battle)")
	check(not has(ev, "fade_false_0.5") and not has(ev, "release"), "no fade and no release before the battle starts")
	fire("Deployment"); check(not has(ev, "release"), "nothing given back at deployment")
	fire("Deployed")
	check(count(ev, "release") == 1 and count(ev, "fade_false_0.5") == 1, "at Deployed: input given back once, one fade-in")
	fire("Complete"); check(has(ev, "advice_false"), "advisor back at Complete")
end
do
	local phases, ev, fire = run('bm:register_phase_change_callback("Deployed", function() STARTED = 1 end);')
	check(#phases["Deployed"] == 3, "Deployed callbacks: script, end_deployment, fade")
	fire("Deployed"); check(STARTED == 1 and count(ev, "fade_false_0.5") == 1 and count(ev, "release") == 1, "all three run")
end
print(total .. " cases pass")
