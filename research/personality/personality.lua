-- Sets the AI personality of Carthage and Macedon on turn one, using the rows built by build_cai_pack.py.
local PERSONALITY_PLAN = {
	{ faction = "rom_carthage", ours = "tw_brain_carthage", fallback = "playable_carthaginian" },
	{ faction = "rom_macedon", ours = "tw_brain_macedon", fallback = "playable_greek" },
}
local personality_done = false
local function change(faction, key)
	return pcall(function() return scripting.game_interface:force_change_cai_faction_personality(faction, key) end)
end
function apply_personalities(log)   -- call once, at the player's first FactionTurnStart
	if personality_done then return end
	personality_done = true
	for i = 1, #PERSONALITY_PLAN do
		local p = PERSONALITY_PLAN[i]
		local ok, err = change(p.faction, p.ours)
		log("PERSONALITY " .. p.faction .. " " .. p.ours .. " ok=" .. tostring(ok) .. " " .. tostring(err))
		if not ok then
			local ok2, err2 = change(p.faction, p.fallback)
			log("PERSONALITY fallback " .. p.faction .. " " .. p.fallback .. " ok=" .. tostring(ok2) .. " " .. tostring(err2))
		end
	end
end
