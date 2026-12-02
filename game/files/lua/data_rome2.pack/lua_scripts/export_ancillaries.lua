--[[
Automatically generated via export from C:/Users/Aleksandar.Georgiev.CA\DaVE_local\branches/rome2/invasion/rome2/raw_data/db
Edit manually at your own risk
--]]

module(..., package.seeall)

events = require "data.lua_scripts.events"
-- Ancillary Declarations

--[[ ed_3c_event_sassanian_sculptor ]]--

function ed_3c_event_sassanian_sculptor_impl (context)
		return context:character():character_type("general") and context:character():has_trait("3c_event_sculptor_ancillary") and not context:character():has_ancillary("3c_event_sassanian_sculptor")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if ed_3c_event_sassanian_sculptor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("3c_event_sassanian_sculptor", 100,  context)
		end
		return true
	end
	return false
end

--[[ inv_brennus_sword ]]--

function inv_brennus_sword_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():has_ancillary("inv_brennus_sword") and context:character():has_region() and context:character():region():name() == "inv_senonia_ariminum" and not context:character():model():campaign_name("prologue_01") and context:character():faction():name() == "inv_senones"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_brennus_sword_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("inv_brennus_sword", 0,  context)
		end
		return true
	end
	return false
end

--[[ inv_dionysius_poetry ]]--

function inv_dionysius_poetry_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():has_region() and context:character():region():name() == "inv_sikelia_syracuse" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_dionysius_poetry_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("inv_dionysius_poetry", 0,  context)
		end
		return true
	end
	return false
end

--[[ inv_horned_helmet ]]--

function inv_horned_helmet_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():has_ancillary("inv_horned_helmet") and not context:character():model():campaign_name("prologue_01") and not context:character():faction():subculture() == "sc_rom_nuragic"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_horned_helmet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("inv_horned_helmet", 0,  context)
		end
		return true
	end
	return false
end

--[[ inv_illyrian_captain ]]--

function inv_illyrian_captain_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():has_ancillary("inv_illyrian_pirate") and not context:character():has_ancillary("inv_illyrian_deckhand") and not context:character():has_ancillary("inv_illyrian_traitor") and char_has_navy(context:character()) and context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_illyrian_captain_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("inv_illyrian_captain", 0,  context)
		end
		return true
	end
	return false
end

--[[ inv_illyrian_deckhand ]]--

function inv_illyrian_deckhand_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():has_ancillary("inv_illyrian_captain") and not context:character():has_ancillary("inv_illyrian_pirate") and not context:character():has_ancillary("inv_illyrian_traitor") and char_has_navy(context:character()) and context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_illyrian_deckhand_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("inv_illyrian_deckhand", 0,  context)
		end
		return true
	end
	return false
end

--[[ inv_illyrian_pirate ]]--

function inv_illyrian_pirate_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():has_ancillary("inv_illyrian_captain") and not context:character():has_ancillary("inv_illyrian_deckhand") and not context:character():has_ancillary("inv_illyrian_traitor") and char_has_navy(context:character()) and context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_illyrian_pirate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("inv_illyrian_pirate", 0,  context)
		end
		return true
	end
	return false
end

--[[ inv_illyrian_traitor ]]--

function inv_illyrian_traitor_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():has_ancillary("inv_illyrian_pirate") and not context:character():has_ancillary("inv_illyrian_deckhand") and not context:character():has_ancillary("inv_illyrian_captain") and char_has_navy(context:character()) and context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_illyrian_traitor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("3c_event_sassanian_sculptor", 0,  context)
		end
		return true
	end
	return false
end

--[[ inv_statue_of_baal_hammon ]]--

function inv_statue_of_baal_hammon_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():has_ancillary("inv_statue_of_baal_hammon") and context:character():has_region() and context:character():region():name() == "inv_carthago_carthago" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_statue_of_baal_hammon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("inv_statue_of_baal_hammon", 0,  context)
		end
		return true
	end
	return false
end

--[[ inv_statue_of_juno ]]--

function inv_statue_of_juno_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():has_ancillary("inv_statue_of_juno") and context:character():has_region() and context:character():region():name() == "inv_vei_vei" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_statue_of_juno_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("inv_statue_of_juno", 0,  context)
		end
		return true
	end
	return false
end

--[[ inv_weighted_scale ]]--

function inv_weighted_scale_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():has_ancillary("inv_weighted_scale") and context:character():has_region() and context:character():region():name() == "inv_roma_roma" and not context:character():model():campaign_name("prologue_01")  and context:character():faction():name() == "inv_rome"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if inv_weighted_scale_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("inv_weighted_scale", 0,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_hero_berber ]]--

function r2_sp_anc_all_army_hero_berber_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and (context:character():region():name() == "rom_mauretania_tingitana" or context:character():region():name() == "rom_mauretania_numidia" or context:character():region():name() == "rom_mauretania_atlas" or context:character():region():name() == "rom_mauretania_gaetulia") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_army_hero_berber_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_hero_berber", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_hero_berber_raider ]]--

function r2_sp_anc_all_army_hero_berber_raider_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and (context:character():region():name() == "rom_mauretania_tingitana" or context:character():region():name() == "rom_mauretania_numidia" or context:character():region():name() == "rom_mauretania_atlas" or context:character():region():name() == "rom_mauretania_gaetulia") and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_army_hero_berber_raider_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_hero_berber_raider", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_hero_saviour ]]--

function r2_sp_anc_all_army_hero_saviour_impl (context)
		return char_is_general_with_army(context:character()) and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_hero_saviour_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_hero_saviour", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_armourer ]]--

function r2_sp_anc_all_army_master_armourer_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():has_technology("rom_greek_civil_agriculture_iron_tools") or context:character():faction():has_technology("rom_roman_civil_agriculture_iron_tools")) and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_army_master_armourer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_armourer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_beast ]]--

function r2_sp_anc_all_army_master_beast_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():faction():culture() == "rom_Hellenistic" and (character_has_unit_in_list_by_class(context:character(), elephants_class_list) or character_has_unit_in_list_by_name(context:character(), dogs_and_pigs_class_list)) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_master_beast_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_beast", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_horse_archer ]]--

function r2_sp_anc_all_army_master_horse_archer_impl (context)
		return char_is_general_with_army(context:character()) and context:character():model():pending_battle():has_attacker() and (char_is_defender(context:character()) and context:character():model():pending_battle():attacker():faction():subculture() == "sc_rom_parthian") or (char_is_defender(context:character()) and context:character():model():pending_battle():defender():faction():subculture() == "sc_rom_parthian") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_master_horse_archer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_horse_archer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_horse_numidian ]]--

function r2_sp_anc_all_army_master_horse_numidian_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():has_region() and (context:character():region():name() == "rom_mauretania_tingitana" or context:character():region():name() == "rom_mauretania_numidia" or context:character():region():name() == "rom_mauretania_atlas" or context:character():region():name() == "rom_mauretania_gaetulia" or context:character():region():name() == "rom_africa_byzacium" or context:character():region():name() == "rom_africa_syrtis" or context:character():region():name() == "rom_africa_tripolis" or context:character():region():name() == "rom_africa_zeugitana") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_master_horse_numidian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_horse_numidian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_horses ]]--

function r2_sp_anc_all_army_master_horses_impl (context)
		return char_is_general_with_army(context:character()) and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_army_master_horses_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_horses", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_hunter ]]--

function r2_sp_anc_all_army_master_hunter_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():won_battle() and not context:character():has_ancillary("r2_sp_anc_all_army_master_hunter_trouble") and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_master_hunter_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_hunter", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_hunter_trouble ]]--

function r2_sp_anc_all_army_master_hunter_trouble_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():won_battle() and not context:character():has_ancillary("r2_sp_anc_all_army_master_hunter") and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_master_hunter_trouble_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_hunter_trouble", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_mercenary ]]--

function r2_sp_anc_all_army_master_mercenary_impl (context)
		return char_is_general_with_army(context:character()) and context:character():battles_fought() >= 5 and context:character():military_force():contains_mercenaries() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_army_master_mercenary_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_mercenary", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_siege_engineer ]]--

function r2_sp_anc_all_army_master_siege_engineer_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():has_technology("pun_roman_engineering_siege_armoured_siege_engines") or context:character():faction():has_technology("pun_roman_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("pun_roman_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_briton_engineering_siege_armoured_siege_engineers") or context:character():faction():has_technology("rom_briton_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_briton_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_carthage_engineering_siege_armoured_siege_engineers") or context:character():faction():has_technology("rom_carthage_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_carthage_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_eastern_engineering_siege_armoured_siege_engineers") or context:character():faction():has_technology("rom_eastern_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_eastern_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_egypt_engineering_siege_armoured_siege_engineers") or context:character():faction():has_technology("rom_egypt_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_egypt_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_gaul_engineering_siege_armoured_siege_engineers") or context:character():faction():has_technology("rom_gaul_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_gaul_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_german_engineering_siege_armoured_siege_engineers") or context:character():faction():has_technology("rom_german_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_german_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_greek_engineering_siege_armoured_siege_engineers") or context:character():faction():has_technology("rom_greek_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_greek_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_greek_engineering_siege_helepolis") or context:character():faction():has_technology("rom_iberian_engineering_siege_armoured_siege_engineers") or context:character():faction():has_technology("rom_iberian_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_iberian_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_nomad_military_siege_armoured_siege_units") or context:character():faction():has_technology("rom_nomad_military_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_nomad_military_siege_siege_tower") or context:character():faction():has_technology("rom_pontus_military_siege_armoured_siege_engineers") or context:character():faction():has_technology("rom_pontus_military_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_pontus_military_siege_engineering") or context:character():faction():has_technology("rom_pontus_military_siege_helepolis") or context:character():faction():has_technology("rom_pontus_military_siege_siege_tower") or context:character():faction():has_technology("rom_roman_engineering_siege_armoured_siege_engines") or context:character():faction():has_technology("rom_roman_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_roman_engineering_siege_siege_tower") or context:character():faction():has_technology("rom_syracuse_engineering_siege_torsion_power")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_army_master_siege_engineer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_siege_engineer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_smith ]]--

function r2_sp_anc_all_army_master_smith_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():has_technology("rom_greek_civil_agriculture_iron_tools") or context:character():faction():has_technology("rom_roman_civil_agriculture_iron_tools")) and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_army_master_smith_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_smith", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_scout_british_chav ]]--

function r2_sp_anc_all_army_scout_british_chav_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():faction():culture() == "rom_Barbarian" and context:character():has_region() and (context:character():region():name() == "rom_britannia_dumnonia" or context:character():region():name() == "rom_britannia_brigantia" or context:character():region():name() == "rom_britannia_britannia" or context:character():region():name() == "rom_britannia_demetia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_scout_british_chav_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_scout_british_chav", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_scout_desert ]]--

function r2_sp_anc_all_army_scout_desert_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():faction():culture() == "rom_Eastern" and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), eastern_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), eastern_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_parthia_astauene" or context:character():region():name() == "rom_parthia_hyrcania" or context:character():region():name() == "rom_parthia_parthia" or context:character():region():name() == "rom_parthia_traxiane") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_scout_desert_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_scout_desert", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_scout_desert_arabian ]]--

function r2_sp_anc_all_army_scout_desert_arabian_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and (context:character():region():name() == "rom_arabia_felix_himyar" or context:character():region():name() == "rom_arabia_felix_maka" or context:character():region():name() == "rom_arabia_felix_saba" or context:character():region():name() == "rom_arabia_magna_dilmun" or context:character():region():name() == "rom_arabia_magna_kedar" or context:character():region():name() == "rom_arabia_magna_lathrippa") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_army_scout_desert_arabian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_scout_desert_arabian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_scout_german ]]--

function r2_sp_anc_all_army_scout_german_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():faction():culture() == "rom_Barbarian" and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), barbarian_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), barbarian_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_germania_minor_germania_inferior" or context:character():region():name() == "rom_germania_minor_germania_superior" or context:character():region():name() == "rom_magna_germania_frisia" or context:character():region():name() == "rom_magna_germania_silva_bacenis" or context:character():region():name() == "rom_magna_germania_silva_nigra") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_scout_german_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_scout_german", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_shieldbearer ]]--

function r2_sp_anc_all_army_shieldbearer_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_shieldbearer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_shieldbearer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_slaver ]]--

function r2_sp_anc_all_army_slaver_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():offensive_sieges_won() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterPostBattleEnslave[#events.CharacterPostBattleEnslave+1] =
function (context)
	if r2_sp_anc_all_army_slaver_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_slaver", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_steed ]]--

function r2_sp_anc_all_army_steed_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_steed_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_army_steed", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_auxiliary_philosopher ]]--

function r2_sp_anc_all_auxiliary_philosopher_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_auxiliary_philosopher_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_auxiliary_philosopher", 2,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_barbarian_pirate ]]--

function r2_sp_anc_all_barbarian_pirate_impl (context)
		return context:character():has_region() and context:character():model():campaign_name("main_3c") and string.find(context:character():region():name(), "emp_sea_") 
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_barbarian_pirate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_barbarian_pirate", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_booze_companion ]]--

function r2_sp_anc_all_booze_companion_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():battles_won() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_booze_companion_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_booze_companion", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_brazen_bull ]]--

function r2_sp_anc_all_brazen_bull_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c")
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if r2_sp_anc_all_brazen_bull_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_brazen_bull", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_christian_priest ]]--

function r2_sp_anc_all_christian_priest_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():defensive_sieges_fought() > 0
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_christian_priest_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_christian_priest", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_crisis_manager ]]--

function r2_sp_anc_all_crisis_manager_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():turns_in_own_regions() > 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_crisis_manager_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_crisis_manager", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_dignitary_poisoner ]]--

function r2_sp_anc_all_dignitary_poisoner_impl (context)
		return context:character():character_type("dignitary") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_dignitary_poisoner_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_spy_poisoner", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_east_eunuch_authority ]]--

function r2_sp_anc_all_east_eunuch_authority_impl (context)
		return context:character():faction():has_technology("3c_sassanid_civil_culture_expand_your_royal_harems")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_east_eunuch_authority_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_east_eunuch_authority", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_east_eunuch_subterfuge ]]--

function r2_sp_anc_all_east_eunuch_subterfuge_impl (context)
		return context:character():faction():has_technology("3c_sassanid_civil_culture_expand_your_royal_harems")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_east_eunuch_subterfuge_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_east_eunuch_subterfuge", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_east_eunuch_zeal ]]--

function r2_sp_anc_all_east_eunuch_zeal_impl (context)
		return context:character():faction():has_technology("3c_sassanid_civil_culture_expand_your_royal_harems")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_east_eunuch_zeal_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_east_eunuch_zeal", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_ex_slum_lord ]]--

function r2_sp_anc_all_ex_slum_lord_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():battles_fought() > 5
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_ex_slum_lord_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_ex_slum_lord", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_govt_goldsmith ]]--

function r2_sp_anc_all_govt_goldsmith_impl (context)
		return context:character():character_type("dignitary") and char_in_owned_region(context:character()) and (context:character():region():building_exists("rom_BARBARIAN_artisans_major_gold_2") or context:character():region():building_exists("barb_gold_2")) and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_govt_goldsmith_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_govt_goldsmith", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_govt_merchant_adventurer ]]--

function r2_sp_anc_all_govt_merchant_adventurer_impl (context)
		return context:character():character_type("champion") and char_in_owned_region(context:character()) and context:character():model():turn_number() >= 60 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_govt_merchant_adventurer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_govt_merchant_adventurer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_govt_money_treasurer ]]--

function r2_sp_anc_all_govt_money_treasurer_impl (context)
		return context:character():character_type("general") and (context:character():faction():has_technology("rom_gaul_civil_tribal_council_mint") or context:character():faction():has_technology("rom_german_civil_tribal_council_mint") or context:character():faction():has_technology("rom_iberian_civil_tribal_council_mint") or context:character():faction():has_technology("rom_nomad_civil_tribal_council_mint") or context:character():faction():has_technology("pun_carthage_civil_laws_military_mint") or context:character():faction():has_technology("rom_briton_civil_tribal_council_mint") or context:character():faction():has_technology("rom_carthage_civil_economy_military_mint") or context:character():faction():has_technology("rom_carthage_civil_philosophy_military_mint") or context:character():faction():has_technology("rom_eastern_civil_economy_mint")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_govt_money_treasurer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_govt_money_treasurer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_govt_trader_parthia ]]--

function r2_sp_anc_all_govt_trader_parthia_impl (context)
		return context:character():character_type("dignitary") and context:character():is_deployed() and char_in_owned_region(context:character()) and (context:character():region():name() == "rom_parthia_astauene" or context:character():region():name() == "rom_parthia_hyrcania" or context:character():region():name() == "rom_parthia_parthia" or context:character():region():name() == "rom_parthia_traxiane") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_govt_trader_parthia_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_govt_trader_parthia", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_govt_translator_polite ]]--

function r2_sp_anc_all_govt_translator_polite_impl (context)
		return context:character():character_type("dignitary") and (context:is_military_access() or context:is_trade_agreement() or context:is_alliance()) and not context:character():model():campaign_name("prologue_01")
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if r2_sp_anc_all_govt_translator_polite_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_govt_translator_polite", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_bard_gallic ]]--

function r2_sp_anc_all_house_bard_gallic_impl (context)
		return context:character():character_type("general") and context:character():in_settlement() and context:character():turns_in_own_regions() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_bard_gallic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_house_bard_gallic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_healer_quack ]]--

function r2_sp_anc_all_house_healer_quack_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_house_healer_quack_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_house_healer_quack", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_honest_man ]]--

function r2_sp_anc_all_house_honest_man_impl (context)
		return context:character():character_type("general") and context:character():has_trait("r2_sp_trait_all_agent_deployed_foreign_corrupt") and not context:character():has_ancillary("r2_sp_anc_all_house_old_man_2") and not context:character():has_ancillary("r2_sp_anc_all_house_old_man_1") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_honest_man_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_house_honest_man", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_old_man_1 ]]--

function r2_sp_anc_all_house_old_man_1_impl (context)
		return context:character():character_type("general") and not context:character():has_ancillary("r2_sp_anc_all_house_honest_man") and not context:character():has_ancillary("r2_sp_anc_all_house_old_man_1") and context:character():model():turn_number() >= 35 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_old_man_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_house_old_man_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_old_man_2 ]]--

function r2_sp_anc_all_house_old_man_2_impl (context)
		return context:character():character_type("general") and not context:character():has_ancillary("r2_sp_anc_all_house_honest_man") and not context:character():has_ancillary("r2_sp_anc_all_house_old_man_2") and context:character():model():turn_number() >= 55 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_old_man_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_house_old_man_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_tutor ]]--

function r2_sp_anc_all_house_tutor_impl (context)
		return context:character():character_type("general") and not context:character():has_ancillary("r2_sp_anc_all_house_tutor_latin") and not context:character():has_ancillary("r2_sp_anc_all_house_wise_man") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCreated[#events.CharacterCreated+1] =
function (context)
	if r2_sp_anc_all_house_tutor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_house_tutor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_tutor_latin ]]--

function r2_sp_anc_all_house_tutor_latin_impl (context)
		return context:character():character_type("general") and not context:character():faction():culture() == "rom_Roman" and not context:character():faction():culture() == "rom_Barbarian" and not context:character():has_ancillary("r2_sp_anc_all_house_tutor") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCreated[#events.CharacterCreated+1] =
function (context)
	if r2_sp_anc_all_house_tutor_latin_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_house_tutor_latin", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_wise_man ]]--

function r2_sp_anc_all_house_wise_man_impl (context)
		return context:character():character_type("general") and context:character():faction():culture() == "rom_Barbarian" and not context:character():has_ancillary("r2_sp_anc_all_house_tutor") and not context:character():has_ancillary("r2_sp_anc_all_house_wise_man") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_wise_man_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_house_wise_man", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_immortal_retiree ]]--

function r2_sp_anc_all_immortal_retiree_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():faction():name() == "3c_sassanid" and (context:character():military_force():unit_list():has_unit("3c_sas_immortal_infantry") or context:character():military_force():unit_list():has_unit("3c_sas_zhayedan_immortals"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_immortal_retiree_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_immortal_retiree", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_armour_cuirass_moon ]]--

function r2_sp_anc_all_item_armour_cuirass_moon_impl (context)
		return context:character():character_type("champion") and context:character():is_deployed() and not char_in_owned_region(context:character()) and context:character():has_trait("r2_sp_trait_all_mad") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_item_armour_cuirass_moon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_item_armour_cuirass_moon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_army_bow_parthian ]]--

function r2_sp_anc_all_item_army_bow_parthian_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():has_technology("pun_roman_military_tactics_weapon_proficiency") or context:character():faction():has_technology("rom_carthage_military_tactics_weapon_proficiency") or context:character():faction():has_technology("rom_egypt_military_tactics_weapon_proficiency") or context:character():faction():has_technology("rom_greek_military_tactics_weapon_proficiency") or context:character():faction():has_technology("rom_roman_military_tactics_weapon_proficiency") or context:character():faction():has_technology("rom_roman_military_tactics_advanced_cavalry_tactics") or context:character():faction():has_technology("rom_egypt_military_tactics_advanced_cavalry_tactics") or context:character():faction():has_technology("rom_greek_military_tactics_advanced_cavalry_tactics") or context:character():faction():has_technology("rom_seleucid_military_tactics_advanced_cavalry_tactics")) and context:character():has_region() and (context:character():region():name() == "rom_parthia_astauene" or context:character():region():name() == "rom_parthia_hyrcania" or context:character():region():name() == "rom_parthia_parthia" or context:character():region():name() == "rom_parthia_traxiane") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_item_army_bow_parthian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_item_army_bow_parthian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_disguise_leper ]]--

function r2_sp_anc_all_item_disguise_leper_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():has_ancillary("r2_sp_anc_all_item_disguise_vestal") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_item_disguise_leper_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_item_disguise_leper", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_disguise_leper_2 ]]--

function r2_sp_anc_all_item_disguise_leper_2_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():has_ancillary("r2_sp_anc_all_item_disguise_vestal") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_all_item_disguise_leper_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_item_disguise_leper", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_disguise_vestal ]]--

function r2_sp_anc_all_item_disguise_vestal_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and context:character():has_region() and (context:character():region():name() == "rom_italia_latium" or context:character():region():name() == "pun_latium_et_campania_capua" or context:character():region():name() == "pun_latium_et_campania_roma" or context:character():region():name() == "pun_latium_et_campania_tarracina") and not context:character():has_ancillary("r2_sp_anc_all_item_disguise_leper") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_item_disguise_vestal_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_item_disguise_vestal", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_disguise_vestal_2 ]]--

function r2_sp_anc_all_item_disguise_vestal_2_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and context:character():has_region() and (context:character():region():name() == "rom_italia_latium" or context:character():region():name() == "pun_latium_et_campania_capua" or context:character():region():name() == "pun_latium_et_campania_roma" or context:character():region():name() == "pun_latium_et_campania_tarracina") and not context:character():has_ancillary("r2_sp_anc_all_item_disguise_leper") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_all_item_disguise_vestal_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_item_disguise_vestal", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_falx ]]--

function r2_sp_anc_all_item_falx_impl (context)
		return context:character():character_type("champion") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province") and (context:mission_result_success() or context:mission_result_critial_success()) and context:character():has_region() and (context:character():region():name() == "rom_dacia_bastarnia" or context:character():region():name() == "rom_dacia_dacia_inferior" or context:character():region():name() == "rom_dacia_dacia_superior") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_all_item_falx_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_item_falx", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_glasses ]]--

function r2_sp_anc_all_item_glasses_impl (context)
		return context:character():character_type("general") and not context:character():faction():culture() == "rom_Barbarian" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_item_glasses_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_item_glasses", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_shield_practice ]]--

function r2_sp_anc_all_item_shield_practice_impl (context)
		return context:character():character_type("champion") and context:character():is_deployed() and char_in_owned_region(context:character()) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_item_shield_practice_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_item_shield_practice", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_local_bandit ]]--

function r2_sp_anc_all_local_bandit_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():has_recruited_mercenaries()
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_local_bandit_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_local_bandit", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_magician ]]--

function r2_sp_anc_all_magic_magician_impl (context)
		return context:character():has_trait("r2_sp_trait_all_agent_deployed_foreign_corrupt") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_magician_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_magician", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_magus_east ]]--

function r2_sp_anc_all_magic_magus_east_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and not context:character():faction():name() == "rom_rome" and context:character():is_deployed() and not char_in_owned_region(context:character()) and (context:character():region():name() == "rom_parthia_astauene" or context:character():region():name() == "rom_parthia_hyrcania" or context:character():region():name() == "rom_parthia_parthia" or context:character():region():name() == "rom_parthia_traxiane") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_magus_east_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_magus_east", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_soothsayer_1 ]]--

function r2_sp_anc_all_magic_soothsayer_1_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_soothsayer_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_soothsayer_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_soothsayer_2 ]]--

function r2_sp_anc_all_magic_soothsayer_2_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and not context:character():has_ancillary("r2_sp_anc_all_magic_soothsayer_1") and context:character():model():turn_number() >= 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_soothsayer_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_soothsayer_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_1_medical ]]--

function r2_sp_anc_all_magic_witch_1_medical_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_magic_witch_1_medical_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_1_medical", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_1_medical_2 ]]--

function r2_sp_anc_all_magic_witch_1_medical_2_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_all_magic_witch_1_medical_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_1_medical", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_3_advisor ]]--

function r2_sp_anc_all_magic_witch_3_advisor_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_magic_witch_3_advisor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_3_advisor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_3_advisor_3 ]]--

function r2_sp_anc_all_magic_witch_3_advisor_3_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_all_magic_witch_3_advisor_3_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_3_advisor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_4_celt ]]--

function r2_sp_anc_all_magic_witch_4_celt_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion"))  and context:character():faction():culture() == "rom_Barbarian" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_magic_witch_4_celt_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_4_celt", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_5_killer ]]--

function r2_sp_anc_all_magic_witch_5_killer_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_magic_witch_5_killer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_5_killer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_6_fake ]]--

function r2_sp_anc_all_magic_witch_6_fake_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and context:mission_result_failure() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_magic_witch_6_fake_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_6_fake", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_6_fake_2 ]]--

function r2_sp_anc_all_magic_witch_6_fake_2_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and context:mission_result_failure() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_all_magic_witch_6_fake_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_6_fake", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_master_baiter ]]--

function r2_sp_anc_all_master_baiter_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c")
end 

events.CharacterAttacksAlly[#events.CharacterAttacksAlly+1] =
function (context)
	if r2_sp_anc_all_master_baiter_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_master_baiter", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_medic_heal_all ]]--

function r2_sp_anc_all_medic_heal_all_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion") or context:character():character_type("general")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_all_medic_heal_all_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_medic_heal_all", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_medic_herbalist ]]--

function r2_sp_anc_all_medic_herbalist_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion") or context:character():character_type("general")) and not context:character():faction():subculture() == "sc_rom_egyptian" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_all_medic_herbalist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_medic_herbalist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mediocre_prophet ]]--

function r2_sp_anc_all_mediocre_prophet_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_mediocre_prophet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_mediocre_prophet", 2,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_misc_who ]]--

function r2_sp_anc_all_misc_who_impl (context)
		return context:character():is_faction_leader() and context:character():has_trait("r2_sp_trait_all_mad") and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_misc_who_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_misc_who", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_barbarian ]]--

function r2_sp_anc_all_mistress_barbarian_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and (context:character():region():name() == "rom_germania_minor_germania_inferior" or context:character():region():name() == "rom_germania_minor_germania_superior" or context:character():region():name() == "rom_magna_germania_frisia" or context:character():region():name() == "rom_magna_germania_silva_bacenis" or context:character():region():name() == "rom_magna_germania_silva_nigra") and not context:character():has_ancillary("r2_sp_anc_all_mistress_civilized") and not context:character():has_ancillary("r2_sp_anc_all_mistress_berber") and not context:character():has_ancillary("r2_sp_anc_all_mistress_floozy") and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_mistress_barbarian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_barbarian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_berber ]]--

function r2_sp_anc_all_mistress_berber_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and (context:character():region():name() == "rom_mauretania_atlas" or context:character():region():name() == "rom_mauretania_gaetulia" or context:character():region():name() == "rom_mauretania_numidia" or context:character():region():name() == "rom_mauretania_tingitana") and not context:character():has_ancillary("r2_sp_anc_all_mistress_civilized") and not context:character():has_ancillary("r2_sp_anc_all_mistress_barbarian") and not context:character():has_ancillary("r2_sp_anc_all_mistress_floozy") and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_mistress_berber_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_berber", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_civilized ]]--

function r2_sp_anc_all_mistress_civilized_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and not context:character():has_ancillary("r2_sp_anc_all_mistress_berber") and not context:character():has_ancillary("r2_sp_anc_all_mistress_barbarian") and not context:character():has_ancillary("r2_sp_anc_all_mistress_floozy") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_mistress_civilized_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_civilized", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_dancer ]]--

function r2_sp_anc_all_mistress_dancer_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():is_male() and not context:character():has_ancillary("r2_sp_anc_all_mistress_skilled") and not context:character():has_ancillary("r2_sp_anc_all_mistress_tart") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_mistress_dancer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_dancer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_floozy ]]--

function r2_sp_anc_all_mistress_floozy_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():has_ancillary("r2_sp_anc_all_mistress_civilized") and not context:character():has_ancillary("r2_sp_anc_all_mistress_berber") and not context:character():has_ancillary("r2_sp_anc_all_mistress_barbarian") and context:character():model():turn_number() >= 150 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_mistress_floozy_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_floozy", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_skilled ]]--

function r2_sp_anc_all_mistress_skilled_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():is_male() and not context:character():has_ancillary("r2_sp_anc_all_mistress_dancer") and not context:character():has_ancillary("r2_sp_anc_all_mistress_tart") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_mistress_skilled_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_skilled", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_tart ]]--

function r2_sp_anc_all_mistress_tart_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():is_male() and not context:character():has_ancillary("r2_sp_anc_all_mistress_dancer") and not context:character():has_ancillary("r2_sp_anc_all_mistress_skilled") and (context:character():has_trait("r2_sp_trait_civilized_girls") or context:character():has_trait("r2_sp_trait_barbarian_girls")) and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_mistress_tart_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_tart", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_myrrh ]]--

function r2_sp_anc_all_myrrh_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():turns_in_own_regions() >= 15
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_myrrh_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_myrrh", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_fisherman_wise ]]--

function r2_sp_anc_all_navy_fisherman_wise_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterEmbarksNavy[#events.CharacterEmbarksNavy+1] =
function (context)
	if r2_sp_anc_all_navy_fisherman_wise_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_navy_fisherman_wise", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_master_pilot ]]--

function r2_sp_anc_all_navy_master_pilot_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and context:character():turns_at_sea() >= 10 and not context:character():has_ancillary("r2_sp_anc_all_navy_master_pilot_1") and not context:character():has_ancillary("r2_sp_anc_all_navy_master_seaman") and (context:character():faction():has_technology("pun_roman_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_carthage_military_management_naval_manoeuvres") or context:character():faction():has_technology("rom_eastern_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_egypt_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_greek_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_pontus_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_roman_military_navy_naval_manoeuvres")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_navy_master_pilot_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_navy_master_pilot", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_master_pilot_1 ]]--

function r2_sp_anc_all_navy_master_pilot_1_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and context:character():turns_at_sea() >= 10 and not context:character():has_ancillary("r2_sp_anc_all_navy_master_pilot") and not context:character():has_ancillary("r2_sp_anc_all_navy_master_seaman") and (context:character():faction():has_technology("pun_roman_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_carthage_military_management_naval_manoeuvres") or context:character():faction():has_technology("rom_eastern_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_egypt_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_greek_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_pontus_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_roman_military_navy_naval_manoeuvres")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_navy_master_pilot_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_navy_master_pilot_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_master_seaman ]]--

function r2_sp_anc_all_navy_master_seaman_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and context:character():turns_at_sea() >= 10 and not context:character():has_ancillary("r2_sp_anc_all_navy_master_pilot") and not context:character():has_ancillary("r2_sp_anc_all_navy_master_pilot_1") and (context:character():faction():has_technology("pun_roman_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_carthage_military_management_naval_manoeuvres") or context:character():faction():has_technology("rom_eastern_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_egypt_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_greek_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_pontus_military_navy_naval_manoeuvres") or context:character():faction():has_technology("rom_roman_military_navy_naval_manoeuvres")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_navy_master_seaman_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_navy_master_seaman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_pirate ]]--

function r2_sp_anc_all_navy_pirate_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and not context:character():has_region() and not context:character():region():name() == "rom_asia_rhodes" and not context:character():has_ancillary("r2_sp_anc_all_navy_pirate_reformed") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterEmbarksNavy[#events.CharacterEmbarksNavy+1] =
function (context)
	if r2_sp_anc_all_navy_pirate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_navy_pirate", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_pirate_reformed ]]--

function r2_sp_anc_all_navy_pirate_reformed_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and context:character():has_region() and context:character():region():name() == "rom_asia_rhodes" and not context:character():has_ancillary("r2_sp_anc_all_navy_pirate") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterEmbarksNavy[#events.CharacterEmbarksNavy+1] =
function (context)
	if r2_sp_anc_all_navy_pirate_reformed_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_navy_pirate_reformed", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_shipwright ]]--

function r2_sp_anc_all_navy_shipwright_impl (context)
		return char_is_general(context:character()) and context:character():in_port() and (context:character():faction():has_technology("pun_roman_military_navy_double_plank_construction") or context:character():faction():has_technology("rom_eastern_military_navy_double_plank_construction") or context:character():faction():has_technology("rom_greek_military_navy_double_plank_construction") or context:character():faction():has_technology("rom_pontus_military_navy_double_plank_construction") or context:character():faction():has_technology("rom_roman_military_navy_double_plank_construction") or context:character():faction():has_technology("rom_egypt_military_navy_epic_naval_architecture")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_navy_shipwright_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_navy_shipwright", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_obscure_priest ]]--

function r2_sp_anc_all_obscure_priest_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_obscure_priest_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_obscure_priest", 2,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_oil_lamp ]]--

function r2_sp_anc_all_oil_lamp_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and context:character():model():campaign_name("main_3c") and string.find(context:character():region():name(), "emp_arabia_")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_oil_lamp_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_oil_lamp", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_one_armed_bowman ]]--

function r2_sp_anc_all_one_armed_bowman_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and ((context:character() == context:pending_battle():attacker() and context:pending_battle():attacker_battle_result() == "pyrrhic_victory") or (context:character() == context:pending_battle():defender() and context:pending_battle():defender_battle_result() == "pyrrhic_victory"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_one_armed_bowman_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_one_armed_bowman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_one_eyed_veteran ]]--

function r2_sp_anc_all_one_eyed_veteran_impl (context)
		return char_is_general_with_army(context:character()) and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_one_eyed_veteran_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_one_eyed_veteran", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pannonian_herder_dog ]]--

function r2_sp_anc_all_pannonian_herder_dog_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:ability() == "passive_ability"
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_pannonian_herder_dog_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_pannonian_herder_dog", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_bear ]]--

function r2_sp_anc_all_pet_bear_impl (context)
		return context:character():character_type("champion") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_all_pet_bear_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_pet_bear", 5,  context)
		end
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_pet_bear", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_monkey_escape ]]--

function r2_sp_anc_all_pet_monkey_escape_impl (context)
		return context:character():character_type("spy") and not context:character():faction():culture() == "rom_Barbarian" and not context:character():has_ancillary("r2_sp_anc_all_pet_monkey_thief") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_pet_monkey_escape_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_pet_monkey_escape", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_monkey_escape_2 ]]--

function r2_sp_anc_all_pet_monkey_escape_2_impl (context)
		return context:character():character_type("spy") and not context:character():faction():culture() == "rom_Barbarian" and not context:character():has_ancillary("r2_sp_anc_all_pet_monkey_thief") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_all_pet_monkey_escape_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_pet_monkey_escape", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_monkey_thief ]]--

function r2_sp_anc_all_pet_monkey_thief_impl (context)
		return context:character():character_type("spy") and not context:character():faction():culture() == "rom_Barbarian" and not context:character():has_ancillary("r2_sp_anc_all_pet_monkey_escape") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_pet_monkey_thief_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_pet_monkey_thief", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_monkey_thief_2 ]]--

function r2_sp_anc_all_pet_monkey_thief_2_impl (context)
		return context:character():character_type("spy") and not context:character():faction():culture() == "rom_Barbarian" and not context:character():has_ancillary("r2_sp_anc_all_pet_monkey_escape") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_all_pet_monkey_thief_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_pet_monkey_thief", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_sheep ]]--

function r2_sp_anc_all_pet_sheep_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():has_region() and (context:character():region():name() == "rom_britannia_demetia" or context:character():region():name() == "rom_britannia_brigantia") and context:character():model():turn_number() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_pet_sheep_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_pet_sheep", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_snake ]]--

function r2_sp_anc_all_pet_snake_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():turns_in_own_regions() >= 10 and context:character():model():turn_number() >= 75 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_pet_snake_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_pet_snake", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_portable_loom ]]--

function r2_sp_anc_all_portable_loom_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():number_of_traits() >= 2
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_portable_loom_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_portable_loom", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_religion_cultist_secret ]]--

function r2_sp_anc_all_religion_cultist_secret_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():is_deployed() and context:character():is_hidden() and (context:character():faction():has_technology("rom_greek_civil_philosophy_cultism") or context:character():faction():has_technology("rom_egypt_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_pontus_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_seleucid_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_baktria_civil_philosophy_cult_of_alexander")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_religion_cultist_secret_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_religion_cultist_secret", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_religion_prophet_desert_1 ]]--

function r2_sp_anc_all_religion_prophet_desert_1_impl (context)
		return context:character():character_type("champion") and context:character():has_region() and (context:character():region():name() == "rom_arabia_felix_himyar" or context:character():region():name() == "rom_arabia_felix_maka" or context:character():region():name() == "rom_arabia_felix_saba" or context:character():region():name() == "rom_arabia_magna_dilmun" or context:character():region():name() == "rom_arabia_magna_kedar" or context:character():region():name() == "rom_arabia_magna_lathrippa") and not context:character():has_ancillary("r2_sp_anc_all_religion_prophet_desert_2") and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_religion_prophet_desert_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_religion_prophet_desert_1", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_religion_prophet_desert_2 ]]--

function r2_sp_anc_all_religion_prophet_desert_2_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and (context:character():region():name() == "rom_arabia_felix_himyar" or context:character():region():name() == "rom_arabia_felix_maka" or context:character():region():name() == "rom_arabia_felix_saba" or context:character():region():name() == "rom_arabia_magna_dilmun" or context:character():region():name() == "rom_arabia_magna_kedar" or context:character():region():name() == "rom_arabia_magna_lathrippa") and not context:character():has_ancillary("r2_sp_anc_all_religion_prophet_desert_1") and context:character():model():turn_number() >= 80 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_religion_prophet_desert_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_religion_prophet_desert_2", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_religion_secret_dreadful ]]--

function r2_sp_anc_all_religion_secret_dreadful_impl (context)
		return context:character():character_type("spy") and context:character():turns_at_sea() >= 5 and (context:character():faction():has_technology("rom_greek_civil_philosophy_cultism") or context:character():faction():has_technology("rom_egypt_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_pontus_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_seleucid_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_baktria_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_briton_civil_druidism_sacrificial_rites") or context:character():faction():has_technology("rom_german_civil_druidism_sacrificial_rites")) and context:character():model():turn_number() >= 80 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_religion_secret_dreadful_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_religion_secret_dreadful", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_resourceful_beggar ]]--

function r2_sp_anc_all_resourceful_beggar_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:mission_result_critial_success()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_all_resourceful_beggar_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_resourceful_beggar", 2,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_slave_exotic ]]--

function r2_sp_anc_all_slave_exotic_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():faction():culture() == "rom_Eastern" and (char_is_defender(context:character()) or char_is_defender(context:character())) and is_in_state_list(context:character():model():pending_battle():attacker(), eastern_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), eastern_states_factions) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_slave_exotic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_slave_exotic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_slave_girl_barbarian ]]--

function r2_sp_anc_all_slave_girl_barbarian_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():faction():culture() == "rom_Barbarian" and (char_is_defender(context:character()) or char_is_defender(context:character())) and is_in_state_list(context:character():model():pending_battle():attacker(), barbarian_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), barbarian_states_factions) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_slave_girl_barbarian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_slave_girl_barbarian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_spy_mentat_1 ]]--

function r2_sp_anc_all_spy_mentat_1_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and (context:character():region():name() == "rom_arabia_felix_himyar" or context:character():region():name() == "rom_arabia_felix_maka" or context:character():region():name() == "rom_arabia_felix_saba" or context:character():region():name() == "rom_arabia_magna_dilmun" or context:character():region():name() == "rom_arabia_magna_kedar" or context:character():region():name() == "rom_arabia_magna_lathrippa") and not context:character():has_ancillary("r2_sp_anc_all_spy_mentat_2") and context:character():model():turn_number() >= 75 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_spy_mentat_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_spy_mentat_1", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_spy_mentat_2 ]]--

function r2_sp_anc_all_spy_mentat_2_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and(context:character():region():name() == "rom_arabia_felix_himyar" or context:character():region():name() == "rom_arabia_felix_maka" or context:character():region():name() == "rom_arabia_felix_saba" or context:character():region():name() == "rom_arabia_magna_dilmun" or context:character():region():name() == "rom_arabia_magna_kedar" or context:character():region():name() == "rom_arabia_magna_lathrippa") and not context:character():has_ancillary("r2_sp_anc_all_spy_mentat_1") and context:character():model():turn_number() >= 175 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_spy_mentat_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_spy_mentat_2", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_thinker_barbarian ]]--

function r2_sp_anc_all_thinker_barbarian_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Barbarian" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_thinker_barbarian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_thinker_barbarian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_trade_expert ]]--

function r2_sp_anc_all_trade_expert_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():has_technology("pun_carthage_civil_laws_trade_language") or context:character():faction():has_technology("rom_carthage_civil_economy_trade_language") or context:character():faction():has_technology("rom_dlc_gaul_roman_politics_caesar_2_trade_concession_olives") or context:character():faction():has_technology("rom_dlc_gaul_roman_politics_crassus_1_trade_concession_silk") or context:character():faction():has_technology("rom_eastern_civil_economy_trade_language") or context:character():faction():has_technology("rom_pontus_civil_economy_trade_language") or context:character():faction():has_technology("rom_carthage_civil_economy_fixed_tarrifs")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_all_trade_expert_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_trade_expert", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_barbarian_barb_iberian ]]--

function r2_sp_anc_all_traitor_barbarian_barb_iberian_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_celtiberian" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), barbarian_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), barbarian_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_lusitania_celtica" or context:character():region():name() == "rom_lusitania_lusitania" or context:character():region():name() == "rom_baetica_baeturia" or context:character():region():name() == "rom_baetica_turdetania" or context:character():region():name() == "rom_tarraconensis_callaecia" or context:character():region():name() == "rom_tarraconensis_cantabria" or context:character():region():name() == "rom_tarraconensis_tarraconensis" or context:character():region():name() == "rom_cartaginensis_baleareis" or context:character():region():name() == "rom_cartaginensis_bastetania" or context:character():region():name() == "rom_cartaginensis_celtiberia" or context:character():region():name() == "rom_cartaginensis_edetania") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_barbarian_barb_iberian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_barbarian_barb_iberian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_barbarian_celt ]]--

function r2_sp_anc_all_traitor_barbarian_celt_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_celtic" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), barbarian_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), barbarian_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_provincia_narbonensis" or context:character():region():name() == "rom_provincia_transalpina" or context:character():region():name() == "rom_aquitania_aquitania" or context:character():region():name() == "rom_aquitania_gergovia" or context:character():region():name() == "rom_aquitania_pictavis" or context:character():region():name() == "rom_sea_sinus_aquitanus" or context:character():region():name() == "rom_tarraconensis_tarraconensis" or context:character():region():name() == "rom_cartaginensis_baleareis" or context:character():region():name() == "rom_cartaginensis_bastetania" or context:character():region():name() == "rom_cartaginensis_celtiberia" or context:character():region():name() == "rom_cartaginensis_edetania" or context:character():region():name() == "rom_belgica_arduenna_silva" or context:character():region():name() == "rom_belgica_silva_carbonaria" or context:character():region():name() == "rom_britannia_brigantia" or context:character():region():name() == "rom_britannia_britannia" or context:character():region():name() == "rom_britannia_demetia" or context:character():region():name() == "rom_britannia_dumnonia" or context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_barbarian_celt_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_barbarian_celt", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_barbarian_gaul ]]--

function r2_sp_anc_all_traitor_barbarian_gaul_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_gaul" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), barbarian_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), barbarian_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_lusitania_celtica" or context:character():region():name() == "rom_lusitania_lusitania" or context:character():region():name() == "rom_baetica_baeturia" or context:character():region():name() == "rom_baetica_turdetania" or context:character():region():name() == "rom_tarraconensis_callaecia" or context:character():region():name() == "rom_tarraconensis_cantabria" or context:character():region():name() == "rom_tarraconensis_tarraconensis" or context:character():region():name() == "rom_cartaginensis_baleareis" or context:character():region():name() == "rom_cartaginensis_bastetania" or context:character():region():name() == "rom_cartaginensis_celtiberia" or context:character():region():name() == "rom_cartaginensis_edetania") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_barbarian_gaul_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_barbarian_gaul", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_barbarian_german ]]--

function r2_sp_anc_all_traitor_barbarian_german_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_germanic" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), barbarian_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), barbarian_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_germania_minor_germania_inferior" or context:character():region():name() == "rom_germania_minor_germania_superior" or context:character():region():name() == "rom_magna_germania_frisia" or context:character():region():name() == "rom_magna_germania_silva_bacenis" or context:character():region():name() == "rom_magna_germania_silva_nigra") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_barbarian_german_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_barbarian_german", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_briton ]]--

function r2_sp_anc_all_traitor_briton_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_british" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), barbarian_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), barbarian_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_britannia_brigantia" or context:character():region():name() == "rom_britannia_britannia" or context:character():region():name() == "rom_britannia_demetia" or context:character():region():name() == "rom_britannia_dumnonia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_briton_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_briton", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_eastern_generic ]]--

function r2_sp_anc_all_traitor_eastern_generic_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_eastern" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), eastern_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), eastern_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_arabia_felix_himyar" or context:character():region():name() == "rom_arabia_felix_maka" or context:character():region():name() == "rom_arabia_felix_saba" or context:character():region():name() == "rom_arabia_magna_dilmun" or context:character():region():name() == "rom_arabia_magna_kedar" or context:character():region():name() == "rom_arabia_magna_lathrippa" or context:character():region():name() == "rom_parthia_astauene" or context:character():region():name() == "rom_parthia_hyrcania" or context:character():region():name() == "rom_parthia_parthia" or context:character():region():name() == "rom_parthia_traxiane") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_eastern_generic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_eastern_generic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_eastern_parthia ]]--

function r2_sp_anc_all_traitor_eastern_parthia_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_parthian" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), eastern_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), eastern_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_parthia_astauene" or context:character():region():name() == "rom_parthia_hyrcania" or context:character():region():name() == "rom_parthia_parthia" or context:character():region():name() == "rom_parthia_traxiane") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_eastern_parthia_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_eastern_parthia", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_egypt ]]--

function r2_sp_anc_all_traitor_egypt_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_egyptian" and not context:character():faction():subculture() == "sc_rom_greek" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and (char_is_defender(context:character()) and context:character():model():pending_battle():attacker():faction():subculture() == "sc_rom_egyptian") or (char_is_defender(context:character()) and context:character():model():pending_battle():defender():faction():subculture() == "sc_rom_egyptian") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_egypt_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_egypt", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_greek ]]--

function r2_sp_anc_all_traitor_greek_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_greek" and not is_in_state_list((context:character()), successor_states_factions) and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), greek_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), greek_states_factions) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_greek_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_greek", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_greek_macedonia ]]--

function r2_sp_anc_all_traitor_greek_macedonia_impl (context)
		return char_is_general_with_army(context:character()) and not is_in_state_list((context:character()), successor_states_factions) and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), successor_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), successor_states_factions) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_greek_macedonia_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_greek_macedonia", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_punic ]]--

function r2_sp_anc_all_traitor_punic_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_carthaginian" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and (char_is_defender(context:character()) and context:character():model():pending_battle():attacker():faction():subculture() == "sc_rom_carthaginian") or (char_is_defender(context:character()) and context:character():model():pending_battle():defender():faction():subculture() == "sc_rom_carthaginian") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_punic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_punic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_roman_equestrian ]]--

function r2_sp_anc_all_traitor_roman_equestrian_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_roman" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), roman_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), roman_states_factions) and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_exile") and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_patrician") and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_plebian") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_roman_equestrian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_roman_equestrian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_roman_exile ]]--

function r2_sp_anc_all_traitor_roman_exile_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_roman" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), roman_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), roman_states_factions) and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_equestrian") and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_patrician") and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_plebian") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_roman_exile_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_roman_exile", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_roman_patrician ]]--

function r2_sp_anc_all_traitor_roman_patrician_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_roman" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), roman_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), roman_states_factions) and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_equestrian") and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_exile") and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_plebian") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_roman_patrician_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_roman_patrician", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_roman_plebian ]]--

function r2_sp_anc_all_traitor_roman_plebian_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "sc_rom_roman" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), roman_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), roman_states_factions) and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_equestrian") and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_exile") and not context:character():has_ancillary("r2_sp_anc_all_traitor_roman_patrician") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_roman_plebian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_roman_plebian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_trinket_merchant ]]--

function r2_sp_anc_all_trinket_merchant_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():model():campaign_name("main_invasion") and context:character():faction():treasury() <= 200
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_trinket_merchant_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_trinket_merchant", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_wise_rabbi ]]--

function r2_sp_anc_all_wise_rabbi_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and not context:character():faction():culture() == "rom_Barbarian" and context:character():model():campaign_name("main_3c") and context:character():faction():tax_level() >= 60
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_wise_rabbi_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_wise_rabbi", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_armenian_religion_vahakan ]]--

function r2_sp_anc_armenian_religion_vahakan_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():has_region() and (context:character():region():name() == "rom_armenia_armenia" or context:character():region():name() == "rom_armenia_corduene" or context:character():region():name() == "rom_armenia_sophene") and (context:character():region():building_exists("rom_BARBARIAN_commons_public_3") or context:character():region():building_exists("east_religious_royal_3")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_armenian_religion_vahakan_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_armenian_religion_vahakan", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_ambassador ]]--

function r2_sp_anc_barbarian_ambassador_impl (context)
		return context:character():is_faction_leader() and context:character():faction():culture() == "rom_Barbarian" and (context:is_military_access() or context:is_trade_agreement() or context:is_alliance()) and not context:character():model():campaign_name("prologue_01")
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if r2_sp_anc_barbarian_ambassador_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_ambassador", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_guard ]]--

function r2_sp_anc_barbarian_army_guard_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():won_battle() and context:character():fought_in_battle() and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_celt") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_guard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_guard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_hero_celt ]]--

function r2_sp_anc_barbarian_army_hero_celt_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():won_battle() and context:character():fought_in_battle() and not context:character():has_ancillary("r2_sp_anc_barbarian_army_guard") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_hero_celt_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_hero_celt", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_hero_chris_knight ]]--

function r2_sp_anc_barbarian_army_hero_chris_knight_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_germanic" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_gian") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_old") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_will") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_tim") and context:character():model():turn_number() >= 45 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_hero_chris_knight_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_hero_chris_knight", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_hero_gian ]]--

function r2_sp_anc_barbarian_army_hero_gian_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_germanic" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_chris_knight") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_old") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_will") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_tim") and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_hero_gian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_hero_gian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_hero_old ]]--

function r2_sp_anc_barbarian_army_hero_old_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_germanic" or context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_gian") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_chris_knight") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_will") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_tim") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_hero_old_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_hero_old", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_hero_tim ]]--

function r2_sp_anc_barbarian_army_hero_tim_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_germanic" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and char_in_owned_region(context:character()) and (context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_gian") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_chris_knight") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_old") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_will") and context:character():model():turn_number() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_hero_tim_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_hero_tim", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_hero_will ]]--

function r2_sp_anc_barbarian_army_hero_will_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_germanic" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and char_in_owned_region(context:character()) and (context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_gian") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_chris_knight") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_old") and not context:character():has_ancillary("r2_sp_anc_barbarian_army_hero_tim") and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_hero_will_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_hero_will", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_sword ]]--

function r2_sp_anc_barbarian_army_sword_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_sword_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_sword", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_swordbearer ]]--

function r2_sp_anc_barbarian_army_swordbearer_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_swordbearer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_swordbearer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_warrior_famous ]]--

function r2_sp_anc_barbarian_army_warrior_famous_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_warrior_famous_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_warrior_famous", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_arts_bard ]]--

function r2_sp_anc_barbarian_arts_bard_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_arts_bard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_arts_bard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_arts_bard_biographer ]]--

function r2_sp_anc_barbarian_arts_bard_biographer_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_arts_bard_biographer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_arts_bard_biographer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_arts_menhir ]]--

function r2_sp_anc_barbarian_arts_menhir_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_gaul" and context:character():faction():has_technology("rom_gaul_engineering_construction_dry_stone_construction") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_arts_menhir_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_arts_menhir", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_astrologer ]]--

function r2_sp_anc_barbarian_astrologer_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_druidism_stargazing") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_3_stargazing") or context:character():faction():has_technology("rom_gaul_civil_druidism_stargazing") or context:character():faction():has_technology("rom_german_civil_druidism_stargazing") or context:character():faction():has_technology("rom_nomad_civil_tribal_council_stargazing")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_astrologer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_astrologer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_astronomer ]]--

function r2_sp_anc_barbarian_astronomer_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_druidism_stargazing") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_3_stargazing") or context:character():faction():has_technology("rom_gaul_civil_druidism_stargazing") or context:character():faction():has_technology("rom_german_civil_druidism_stargazing") or context:character():faction():has_technology("rom_nomad_civil_tribal_council_stargazing")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_astronomer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_astronomer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_bard ]]--

function r2_sp_anc_barbarian_bard_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_bard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_bard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_black_cauldron ]]--

function r2_sp_anc_barbarian_black_cauldron_impl (context)
		return context:character():is_faction_leader() and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_druidism_druidic_doctrine") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_3_druidic_doctrine") or context:character():faction():has_technology("rom_gaul_civil_druidism_druidic_doctrine")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_black_cauldron_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_black_cauldron", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_childhood_friend ]]--

function r2_sp_anc_barbarian_childhood_friend_impl (context)
		return context:character():is_faction_leader() and context:character():faction():culture() == "rom_Barbarian" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterAttacksAlly[#events.CharacterAttacksAlly+1] =
function (context)
	if r2_sp_anc_barbarian_childhood_friend_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_childhood_friend", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_govt_scribe ]]--

function r2_sp_anc_barbarian_govt_scribe_impl (context)
		return context:character():character_type("dignitary") and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_dlc_gaul_development_culture_1_multilingual") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_german_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_nomad_civil_tribal_council_multilingual")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_govt_scribe_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_govt_scribe", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_govt_translator ]]--

function r2_sp_anc_barbarian_govt_translator_impl (context)
		return context:character():is_faction_leader() and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_dlc_gaul_development_culture_1_multilingual") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_german_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_nomad_civil_tribal_council_multilingual")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_govt_translator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_govt_translator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_hazel_shells ]]--

function r2_sp_anc_barbarian_hazel_shells_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_druidism_knowledge_of_the_oak") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_1_knowldege_of_the_oak") or context:character():faction():has_technology("rom_gaul_civil_druidism_knowledge_of_the_oak") or context:character():faction():has_technology("rom_german_civil_druidism_knowledge_of_the_oak")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_hazel_shells_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_hazel_shells", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_historian ]]--

function r2_sp_anc_barbarian_historian_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_tribal_council_celtic_calendar") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_1_celtic_calendar") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_celtic_calendar") or context:character():faction():has_technology("rom_german_civil_tribal_council_celtic_calendar")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_historian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_historian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_house_musician ]]--

function r2_sp_anc_barbarian_house_musician_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and not context:character():faction():subculture() == "sc_rom_celtiberian" and not context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_house_musician_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_house_musician", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_house_musician_gallic ]]--

function r2_sp_anc_barbarian_house_musician_gallic_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and not context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_house_musician_gallic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_house_musician_gallic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_house_old_man ]]--

function r2_sp_anc_barbarian_house_old_man_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():has_trait("r2_sp_trait_all_ambusher_bad") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_barbarian_house_old_man_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_house_old_man", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_bracelet ]]--

function r2_sp_anc_barbarian_item_bracelet_impl (context)
		return context:character():character_type("champion") and context:character():faction():culture() == "rom_Barbarian" and context:character():is_deployed() and char_in_owned_region(context:character()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if r2_sp_anc_barbarian_item_bracelet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_bracelet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_bronze_mirror ]]--

function r2_sp_anc_barbarian_item_bronze_mirror_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_tribal_council_craft_specialisation") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_craft_specialisation") or context:character():faction():has_technology("rom_german_civil_tribal_council_craft_specialisation") or context:character():faction():has_technology("rom_nomad_civil_tribal_economy_craft_specialisation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_item_bronze_mirror_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_bronze_mirror", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_chainmail_shirt ]]--

function r2_sp_anc_barbarian_item_chainmail_shirt_impl (context)
		return context:character():character_type("champion") and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_military_warrior_code_infantry_chainmail") or context:character():faction():has_technology("rom_gaul_military_warrior_code_infantry_chainmail") or context:character():faction():has_technology("rom_german_military_warrior_code_infantry_chainmail")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_item_chainmail_shirt_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_chainmail_shirt", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_drinking_horn ]]--

function r2_sp_anc_barbarian_item_drinking_horn_impl (context)
		return context:character():character_type("champion") and context:character():faction():culture() == "rom_Barbarian" and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_commons_public_3") or context:character():region():building_exists("barb_military_buff_tavern_3")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_barbarian_item_drinking_horn_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_drinking_horn", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_excalibur ]]--

function r2_sp_anc_barbarian_item_excalibur_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():culture() == "rom_Barbarian" or context:character():faction():culture() == "rom_Roman") and context:character():won_battle() and context:character():has_region() and context:character():region():name() == "rom_britannia_dumnonia" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_item_excalibur_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_excalibur", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_fish_sauce ]]--

function r2_sp_anc_barbarian_item_fish_sauce_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), roman_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), roman_states_factions) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_item_fish_sauce_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_fish_sauce", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_god_hearth ]]--

function r2_sp_anc_barbarian_item_god_hearth_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():is_besieging() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_barbarian_item_god_hearth_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_god_hearth", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_heart ]]--

function r2_sp_anc_barbarian_item_heart_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if r2_sp_anc_barbarian_item_heart_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_heart", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_horn ]]--

function r2_sp_anc_barbarian_item_horn_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and not context:character():has_ancillary("r2_sp_anc_all_house_tutor") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_barbarian_item_horn_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_horn", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_limed_head ]]--

function r2_sp_anc_barbarian_item_limed_head_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_item_limed_head_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_limed_head", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_potion ]]--

function r2_sp_anc_barbarian_item_potion_impl (context)
		return context:character():character_type("spy") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_barbarian_item_potion_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_potion", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_potion_2 ]]--

function r2_sp_anc_barbarian_item_potion_2_impl (context)
		return context:character():character_type("spy") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_barbarian_item_potion_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_potion", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_skull_cup ]]--

function r2_sp_anc_barbarian_item_skull_cup_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if r2_sp_anc_barbarian_item_skull_cup_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_skull_cup", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_solar_wheel_amulet ]]--

function r2_sp_anc_barbarian_item_solar_wheel_amulet_impl (context)
		return context:character():character_type("champion") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_barbarian_item_solar_wheel_amulet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_solar_wheel_amulet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_solar_wheel_amulet_2 ]]--

function r2_sp_anc_barbarian_item_solar_wheel_amulet_2_impl (context)
		return context:character():character_type("champion") and (context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_barbarian_item_solar_wheel_amulet_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_solar_wheel_amulet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_spear_wotan ]]--

function r2_sp_anc_barbarian_item_spear_wotan_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_suebi" or context:character():faction():name() == "gaul_suebi" or context:character():faction():name() == "emp_marcomanni") and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_item_spear_wotan_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_spear_wotan", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_torc ]]--

function r2_sp_anc_barbarian_item_torc_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and (context:character():faction():has_technology("rom_briton_civil_tribal_council_cupellation_furnace") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_cupellation_furnace")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_item_torc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_torc", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_item_war_helmet ]]--

function r2_sp_anc_barbarian_item_war_helmet_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_item_war_helmet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_item_war_helmet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_jeweller ]]--

function r2_sp_anc_barbarian_jeweller_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():faction():has_technology("rom_gaul_civil_tribal_council_intensified_production") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_jeweller_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_jeweller", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_kate ]]--

function r2_sp_anc_barbarian_kate_impl (context)
		return context:character():character_type("general") and context:character():faction():subculture() == "sc_rom_british" and context:character():has_ancillary("r2_sp_anc_barbarian_pet_raven") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_barbarian_kate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_kate", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_magic_crone ]]--

function r2_sp_anc_barbarian_magic_crone_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_germanic" or context:character():faction():subculture() == "sc_rom_barb_east") and context:character():has_region() and (context:character():region():name() == "rom_scythia_scythia" or context:character():region():name() == "rom_scythia_turan" or context:character():region():name() == "rom_scythia_usturt") and (context:character():region():building_exists("rom_BARBARIAN_religious_nomad_1") or context:character():region():building_exists("barb_religious_nomad_1") or context:character():region():building_exists("barb_religious_german_1")) and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_barbarian_magic_crone_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_magic_crone", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_magic_crone_bsc ]]--

function r2_sp_anc_barbarian_magic_crone_bsc_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():has_region() and (context:character():region():name() == "rom_scythia_scythia" or context:character():region():name() == "rom_scythia_turan" or context:character():region():name() == "rom_scythia_usturt") and context:character():region():building_exists("rom_HELLENIC_temple_1") and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_barbarian_magic_crone_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_magic_crone", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_metalworker ]]--

function r2_sp_anc_barbarian_metalworker_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_farming_iron_tools") or context:character():faction():has_technology("rom_gaul_civil_farming_iron_tools") or context:character():faction():has_technology("rom_german_civil_farming_iron_tools") or context:character():faction():has_technology("rom_nomad_civil_tribal_economy_iron_tools")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_metalworker_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_metalworker", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_midwife ]]--

function r2_sp_anc_barbarian_midwife_impl (context)
		return context:character():character_type("general") and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_dlc_gaul_development_culture_1_land_and_community_laws") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_land_and_community_laws") or context:character():faction():has_technology("rom_german_civil_tribal_council_land_and_community_laws") or context:character():faction():has_technology("rom_nomad_civil_tribal_council_land_and_community_laws")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_midwife_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_midwife", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_pelt_white_stag ]]--

function r2_sp_anc_barbarian_pelt_white_stag_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_dlc_gaul_development_culture_1_land_and_community_laws") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_1_knowldege_of_the_oak") or context:character():faction():has_technology("rom_briton_civil_druidism_knowledge_of_the_oak") or context:character():faction():has_technology("rom_gaul_civil_druidism_knowledge_of_the_oak") or context:character():faction():has_technology("rom_german_civil_druidism_knowledge_of_the_oak")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_pelt_white_stag_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_pelt_white_stag", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_pet_raven ]]--

function r2_sp_anc_barbarian_pet_raven_impl (context)
		return context:character():character_type("general") and context:character():faction():subculture() == "sc_rom_british" and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_barbarian_pet_raven_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_pet_raven", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_playwright_1 ]]--

function r2_sp_anc_barbarian_playwright_1_impl (context)
		return context:character():character_type("dignitary") and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_dlc_gaul_development_culture_1_multilingual") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_german_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_nomad_civil_tribal_council_multilingual")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_playwright_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_playwright_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_playwright_2 ]]--

function r2_sp_anc_barbarian_playwright_2_impl (context)
		return context:character():character_type("dignitary") and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_dlc_gaul_development_culture_1_multilingual") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_german_civil_tribal_council_multilingual") or context:character():faction():has_technology("rom_nomad_civil_tribal_council_multilingual")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_playwright_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_playwright_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_poet ]]--

function r2_sp_anc_barbarian_poet_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and not context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), roman_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), roman_states_factions) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_poet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_poet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_religion_britannia ]]--

function r2_sp_anc_barbarian_religion_britannia_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():has_region() and context:character():region():building_exists("rom_BARBARIAN_religious_celtic_Britannia_4") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_barbarian_religion_britannia_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_religion_britannia", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_religion_druid_shaman ]]--

function r2_sp_anc_barbarian_religion_druid_shaman_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():faction():has_technology("rom_briton_civil_druidism_druidic_judgement") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_religion_druid_shaman_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_religion_druid_shaman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_religion_mabon ]]--

function r2_sp_anc_barbarian_religion_mabon_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():faction():has_technology("rom_briton_civil_tribal_council_celtic_calendar") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_religion_mabon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_religion_mabon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_religion_shaman ]]--

function r2_sp_anc_barbarian_religion_shaman_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_druidism_sacrificial_rites") or context:character():faction():has_technology("rom_german_civil_druidism_sacrificial_rites")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_religion_shaman_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_religion_shaman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_religion_taranis ]]--

function r2_sp_anc_barbarian_religion_taranis_impl (context)
		return context:character():character_type("champion") and (context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and (context:character():faction():has_technology("rom_briton_military_war_exercises_battle_fury") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_people_2_battle_fury")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_religion_taranis_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_religion_taranis", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_religion_wise_salmon ]]--

function r2_sp_anc_barbarian_religion_wise_salmon_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():faction():has_technology("rom_briton_civil_druidism_knowledge_of_the_oak") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_religion_wise_salmon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_religion_wise_salmon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_road_builder ]]--

function r2_sp_anc_barbarian_road_builder_impl (context)
		return context:character():character_type("general") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():faction():has_technology("rom_gaul_civil_tribal_council_timber_trackway") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_road_builder_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_road_builder", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_sheep ]]--

function r2_sp_anc_barbarian_sheep_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():faction():has_technology("rom_briton_civil_farming_animal_husbandry") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_sheep_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_sheep", 5,  context)
		end
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_sheep", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_storyteller ]]--

function r2_sp_anc_barbarian_storyteller_impl (context)
		return context:character():character_type("general") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and (context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_1_sacred_grove") or context:character():faction():has_technology("rom_gaul_civil_druidism_sacred_grove")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_storyteller_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_storyteller", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_wheelwright ]]--

function r2_sp_anc_barbarian_wheelwright_impl (context)
		return context:character():character_type("general") and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_military_war_exercises_trimarcisia") or context:character():faction():has_technology("rom_gaul_military_war_exercises_trimarcisia") or context:character():faction():has_technology("rom_german_military_war_exercises_trimarcisia")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_wheelwright_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_wheelwright", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_woodworker ]]--

function r2_sp_anc_barbarian_woodworker_impl (context)
		return context:character():character_type("general") and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_tribal_council_timber_trackway") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_timber_trackway") or context:character():faction():has_technology("rom_german_civil_tribal_council_timber_trackway")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_barbarian_woodworker_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_barbarian_woodworker", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_briton_army_hero_young_irish ]]--

function r2_sp_anc_briton_army_hero_young_irish_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():has_region() and (context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and context:character():faction():has_technology("rom_briton_military_warrior_code_war_dance") and not context:character():has_ancillary("r2_sp_anc_barbarian_item_horn") and not context:character():has_ancillary("r2_sp_anc_briton_army_trumpet_irish") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_briton_army_hero_young_irish_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_briton_army_hero_young_irish", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_briton_army_trumpet_irish ]]--

function r2_sp_anc_briton_army_trumpet_irish_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():has_region() and (context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and context:character():faction():has_technology("rom_briton_military_war_exercises_massed_charge") and not context:character():has_ancillary("r2_sp_anc_barbarian_item_horn") and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_briton_army_trumpet_irish_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_briton_army_trumpet_irish", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_briton_army_young_warrior_2 ]]--

function r2_sp_anc_briton_army_young_warrior_2_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():has_region() and (context:character():region():name() == "rom_britannia_brigantia" or context:character():region():name() == "rom_britannia_britannia") and context:character():model():turn_number() >= 25 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_briton_army_young_warrior_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_briton_army_young_warrior_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_briton_champion ]]--

function r2_sp_anc_briton_champion_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():faction():has_technology("rom_briton_military_war_exercises_battle_fury") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_briton_champion_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_briton_champion", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_briton_judge_irish ]]--

function r2_sp_anc_briton_judge_irish_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():has_region() and context:character():region():name() == "rom_caledonia_et_hibernia_hibernia" and context:character():faction():has_technology("rom_briton_civil_druidism_druidic_judgement") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_briton_judge_irish_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_briton_judge_irish", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_briton_religion_belenus ]]--

function r2_sp_anc_briton_religion_belenus_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_british" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian") and context:character():has_region() and context:character():region():name() == "rom_britannia_dumnonia" and (context:character():region():building_exists("rom_BARBARIAN_religious_celtic_1") or context:character():region():building_exists("barb_religious_gaul_1")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_briton_religion_belenus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_briton_religion_belenus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_briton_religion_druid_1 ]]--

function r2_sp_anc_briton_religion_druid_1_impl (context)
		return char_is_general_with_army and context:character():faction():subculture() == "sc_rom_british" and context:character():has_region() and context:character():faction():has_technology("rom_briton_civil_druidism_druidic_judgement") and not context:character():region():name() == "rom_britannia_dumnonia" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_briton_religion_druid_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_briton_religion_druid_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_briton_religion_druid_2 ]]--

function r2_sp_anc_briton_religion_druid_2_impl (context)
		return char_is_general_with_army and context:character():faction():subculture() == "sc_rom_british" and context:character():has_region() and context:character():region():name() == "rom_britannia_dumnonia" and context:character():faction():has_technology("rom_briton_civil_druidism_druidic_judgement") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_briton_religion_druid_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_briton_religion_druid_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_celtic_army_trumpet ]]--

function r2_sp_anc_celtic_army_trumpet_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_british" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian" or context:character():faction():subculture() == "sc_rom_daco_thracian") and (context:character():faction():has_technology("rom_briton_military_warrior_code_war_horn") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_aristocracy_1_war_horn") or context:character():faction():has_technology("rom_gaul_military_warrior_code_war_horn") or context:character():faction():has_technology("rom_dacian_military_war_exercises_dacian_courage") or context:character():faction():has_technology("rom_iberian_military_warrior_code_war_dance")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_celtic_army_trumpet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_celtic_army_trumpet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_celtic_army_young_warrior ]]--

function r2_sp_anc_celtic_army_young_warrior_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_british" or context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_celtic" or context:character():faction():subculture() == "sc_rom_celtiberian") and (context:character():faction():has_technology("rom_briton_military_war_exercises_battle_fury") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_people_2_battle_fury") or context:character():faction():has_technology("rom_iberian_military_war_exercises_massed_charge")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_celtic_army_young_warrior_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_celtic_army_young_warrior", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_antikythera_device ]]--

function r2_sp_anc_civilised_antikythera_device_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and not context:character():faction():culture() == "rom_Barbarian" and context:character():offensive_sieges_won() >=5
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_antikythera_device_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_antikythera_device", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_baldrick ]]--

function r2_sp_anc_civilised_army_baldrick_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():faction():has_technology("rom_briton_engineering_siege_emergency_siege_measures") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_army_baldrick_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_baldrick", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_brigand ]]--

function r2_sp_anc_civilised_army_brigand_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():has_technology("rom_briton_military_war_exercises_massed_charge") or context:character():faction():has_technology("rom_gaul_military_war_exercises_massed_charge") or context:character():faction():has_technology("inv_tarchuna_military_strategy_raid_and_pillage") or context:character():faction():has_technology("inv_samnites_military_via_strategematum_ambush") or context:character():faction():has_technology("rom_german_military_war_exercises_massed_charge") or context:character():faction():has_technology("rom_iberian_military_war_exercises_massed_charge") or context:character():faction():has_technology("rom_nomad_military_war_exercises_massed_charge")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_army_brigand_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_brigand", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_diarist ]]--

function r2_sp_anc_civilised_army_diarist_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():fought_in_battle() and context:character():battles_fought() >= 20 and context:character():battles_won() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_civilised_army_diarist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_diarist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_explorer ]]--

function r2_sp_anc_civilised_army_explorer_impl (context)
		return context:character():character_type("champion") and not context:character():faction():culture() == "rom_Barbarian" and context:character():model():turn_number() > 50 and not context:character():model():campaign_name("prologue_01")
end 

events.MultiTurnMove[#events.MultiTurnMove+1] =
function (context)
	if r2_sp_anc_civilised_army_explorer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_explorer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_hero ]]--

function r2_sp_anc_civilised_army_hero_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():won_battle() and not context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_civilised_army_hero_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_hero", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_inventor ]]--

function r2_sp_anc_civilised_army_inventor_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_engineering_top_engineering") or context:character():faction():has_technology("rom_carthage_engineering_top_engineering") or context:character():faction():has_technology("inv_tarchuna_civil_piety_the_miracle_of_the_crane") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_the_miracle_of_the_crane") or context:character():faction():has_technology("rom_egypt_engineering_top_engineering") or context:character():faction():has_technology("rom_greek_engineering_top_engineering") or context:character():faction():has_technology("rom_roman_engineering_top_engineering")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_army_inventor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_inventor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_inventor_2 ]]--

function r2_sp_anc_civilised_army_inventor_2_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():has_technology("rom_greek_engineering_siege_helepolis") or context:character():faction():has_technology("rom_pontus_military_siege_helepolis") or context:character():faction():has_technology("inv_tarchuna_civil_piety_urban_development") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_libri_fatales") or context:character():faction():has_technology("inv_veneti_civil_productivity_libri_fatales")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_army_inventor_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_inventor_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_master_artillery ]]--

function r2_sp_anc_civilised_army_master_artillery_impl (context)
		return char_is_general_with_army(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("pun_roman_engineering_siege_reinforced_artillery") or context:character():faction():has_technology("rom_carthage_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_eastern_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_egypt_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_greek_engineering_siege_improved_defensive_artillery") or context:character():faction():has_technology("rom_pontus_military_siege_improved_defensive_artillery") or context:character():faction():has_technology("inv_tarchuna_military_strategy_to_borrow_a_catapult") or context:character():faction():has_technology("inv_samnites_military_via_strategematum_to_borrow_a_catapult") or context:character():faction():has_technology("inv_veneti_military_dominance_to_borrow_a_catapult") or context:character():faction():has_technology("rom_roman_engineering_siege_improved_defensive_artillery")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_army_master_artillery_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_master_artillery", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_master_drill ]]--

function r2_sp_anc_civilised_army_master_drill_impl (context)
		return char_is_general_with_army(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_military_tactics_tactical_drills") or context:character():faction():has_technology("rom_carthage_military_tactics_tactical_drills") or context:character():faction():has_technology("inv_tarchuna_military_strength_tactical_drills") or context:character():faction():has_technology("inv_samnites_military_via_exercitae_tactical_drills") or context:character():faction():has_technology("inv_veneti_military_strength_tactical_drills") or context:character():faction():has_technology("rom_dlc_gaul_development_military_2_tactical_drills") or context:character():faction():has_technology("rom_eastern_military_tactics_tactical_drills") or context:character():faction():has_technology("rom_egypt_military_tactics_tactical_drills") or context:character():faction():has_technology("rom_greek_military_tactics_tactical_drills") or context:character():faction():has_technology("rom_pontus_military_tactics_tactical_drills") or context:character():faction():has_technology("rom_roman_military_tactics_tactical_drills")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_army_master_drill_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_master_drill", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_messenger_galloper ]]--

function r2_sp_anc_civilised_army_messenger_galloper_impl (context)
		return char_is_general_with_army(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and not (context:character():faction():has_technology("rom_eastern_military_management_signalling")) and context:character():model():turn_number() >= 20  and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_army_messenger_galloper_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_messenger_galloper", 2,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_messenger_runner ]]--

function r2_sp_anc_civilised_army_messenger_runner_impl (context)
		return char_is_general_with_army(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and not (context:character():faction():has_technology("rom_eastern_military_management_signalling")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_army_messenger_runner_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_messenger_runner", 2,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_quartermaster ]]--

function r2_sp_anc_civilised_army_quartermaster_impl (context)
		return char_is_general_with_army(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_baktria_military_management_organised_supply") or context:character():faction():has_technology("rom_carthage_military_management_organised_supply") or context:character():faction():has_technology("inv_tarchuna_military_dominance_logistics") or context:character():faction():has_technology("inv_samnites_military_via_strategematum_logistic_efforts") or context:character():faction():has_technology("rom_eastern_military_management_organised_supply") or context:character():faction():has_technology("rom_greek_military_management_organised_supply") or context:character():faction():has_technology("rom_pontus_military_management_organised_supply") or context:character():faction():has_technology("rom_seleucid_military_management_organised_supply") or context:character():faction():has_technology("pun_roman_military_management_supply_chain") or context:character():faction():has_technology("rom_carthage_military_management_supply_reforms") or context:character():faction():has_technology("rom_egypt_military_management_supply_reforms") or context:character():faction():has_technology("rom_greek_military_management_supply_reforms") or context:character():faction():has_technology("rom_pontus_military_management_supply_reforms") or context:character():faction():has_technology("rom_roman_military_management_supply_reforms")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_army_quartermaster_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_quartermaster", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_army_warrior_veteran ]]--

function r2_sp_anc_civilised_army_warrior_veteran_impl (context)
		return char_is_general_with_army(context:character()) and context:character():battles_fought() >= 20 and context:character():battles_won() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_civilised_army_warrior_veteran_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_army_warrior_veteran", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_arts_biographer ]]--

function r2_sp_anc_civilised_arts_biographer_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():fought_in_battle() and context:character():battles_fought() >= 30 and context:character():battles_won() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_civilised_arts_biographer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_arts_biographer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_arts_comedian ]]--

function r2_sp_anc_civilised_arts_comedian_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "pun_syracuse" or context:character():faction():name() == "rom_syracuse") and context:character():has_region() and (context:character():region():building_exists("pun_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("greek_city_centre_theatre_5_pun") or context:character():region():building_exists("greek_city_centre_theatre_5") or context:character():region():building_exists("rom_HELLENIC_agora_Syracuse_5")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_arts_comedian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_arts_comedian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_arts_historian ]]--

function r2_sp_anc_civilised_arts_historian_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():fought_in_battle() and context:character():battles_fought() >= 40 and context:character():battles_won() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_civilised_arts_historian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_arts_historian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_arts_jeweller ]]--

function r2_sp_anc_civilised_arts_jeweller_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if r2_sp_anc_civilised_arts_jeweller_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_arts_jeweller", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_arts_librarian ]]--

function r2_sp_anc_civilised_arts_librarian_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_agora_research_5") or context:character():region():building_exists("greek_city_centre_library_5")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_arts_librarian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_arts_librarian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_arts_playwright ]]--

function r2_sp_anc_civilised_arts_playwright_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "pun_syracuse" or context:character():faction():name() == "rom_syracuse") and context:character():has_region() and (context:character():region():building_exists("pun_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("rom_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("greek_religious_zeus_5_syracuse") or context:character():region():building_exists("greek_religious_zeus_5_syracuse_pun")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_arts_playwright_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_arts_playwright", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_arts_satire ]]--

function r2_sp_anc_civilised_arts_satire_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "pun_syracuse" or context:character():faction():name() == "rom_syracuse") and context:character():has_region() and (context:character():region():building_exists("pun_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("rom_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("greek_religious_zeus_5_syracuse") or context:character():region():building_exists("greek_religious_zeus_5_syracuse_pun")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_arts_satire_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_arts_satire", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_booze_merchant ]]--

function r2_sp_anc_civilised_booze_merchant_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():has_region() and (context:character():region():building_exists("rom_EASTERN_city_minor_wine_4") or context:character():region():building_exists("east_wine_4") or context:character():region():building_exists("rom_HELLENIC_city_minor_wine_4") or context:character():region():building_exists("greek_wine_4") or context:character():region():building_exists("rom_ROMAN_city_minor_wine_4") or context:character():region():building_exists("rome_wine_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_booze_merchant_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_booze_merchant", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_bull_leaper_statuette ]]--

function r2_sp_anc_civilised_bull_leaper_statuette_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and not context:character():faction():culture() == "rom_Barbarian" and context:character():region():name() == "emp_achaia_gortyna" and context:character():model():turn_number() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_bull_leaper_statuette_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_bull_leaper_statuette", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_creative_accountant ]]--

function r2_sp_anc_civilised_creative_accountant_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and not context:character():faction():culture() == "rom_Barbarian" and context:character():faction():tax_level() > 10 and context:character():faction():tax_level() <= 30
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_creative_accountant_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_creative_accountant", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_dioptra ]]--

function r2_sp_anc_civilised_dioptra_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and not context:character():faction():culture() == "rom_Barbarian" and context:character():region():name() == "emp_latium_roma" and context:character():model():turn_number() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_dioptra_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_dioptra", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_glassblower ]]--

function r2_sp_anc_civilised_glassblower_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():has_region() and (context:character():region():building_exists("rom_EASTERN_city_minor_glass_4") or context:character():region():building_exists("east_glass_4") or context:character():region():building_exists("rom_HELLENIC_city_minor_glass_4") or context:character():region():building_exists("greek_glass_4") or context:character():region():building_exists("rom_ROMAN_city_minor_glass_4") or context:character():region():building_exists("rome_glass_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_glassblower_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_glassblower", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_build_architect ]]--

function r2_sp_anc_civilised_govt_build_architect_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_carthage_civil_improvements_monumental_architecture") or context:character():faction():has_technology("rom_carthage_engineering_construction_monumental_architecture") or context:character():faction():has_technology("rom_egypt_engineering_construction_monumental_architecture") or context:character():faction():has_technology("inv_tarchuna_civil_piety_libri_fatales") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_libri_fatales") or context:character():faction():has_technology("inv_veneti_civil_productivity_libri_fatales") or context:character():faction():has_technology("rom_greek_engineering_construction_monumental_architecture") or context:character():faction():has_technology("rom_pontus_civil_construction_monumental_architecture") or context:character():faction():has_technology("rom_roman_engineering_construction_moulded_architecture")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_build_architect_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_build_architect", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_build_mason ]]--

function r2_sp_anc_civilised_govt_build_mason_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_carthage_engineering_construction_advanced_construction_techniques") or context:character():faction():has_technology("rom_eastern_engineering_construction_quarrying") or context:character():faction():has_technology("rom_pontus_engineering_construction_quarrying") or context:character():faction():has_technology("rom_egypt_engineering_construction_advanced_construction_techniques") or context:character():faction():has_technology("inv_tarchuna_civil_piety_the_miracle_of_the_crane") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_the_miracle_of_the_crane") or context:character():faction():has_technology("inv_veneti_civil_productivity_the_miracle_of_the_crane") or context:character():faction():has_technology("rom_pontus_civil_construction_advanced_construction_techniques") or context:character():faction():has_technology("rom_roman_engineering_construction_advanced_construction_techniques") or context:character():faction():has_technology("rom_greek_engineering_construction_advanced_construction_techniques")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_build_mason_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_build_mason", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_build_surveyor ]]--

function r2_sp_anc_civilised_govt_build_surveyor_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_egypt_engineering_construction_dioptra") or context:character():faction():has_technology("rom_greek_engineering_construction_dioptra") or context:character():faction():has_technology("rom_pontus_civil_construction_dioptra") or context:character():faction():has_technology("rom_roman_engineering_construction_dioptra") or context:character():faction():has_technology("rom_eastern_engineering_construction_measuring_instruments") or context:character():faction():has_technology("inv_tarchuna_civil_piety_urban_development") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_libri_fatales") or context:character():faction():has_technology("inv_veneti_civil_productivity_libri_fatales") or context:character():faction():has_technology("rom_carthage_engineering_construction_measuring_instruments")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_build_surveyor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_build_surveyor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_coin_expert ]]--

function r2_sp_anc_civilised_govt_coin_expert_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_carthage_civil_economy_military_mint") or context:character():faction():has_technology("rom_eastern_civil_economy_mint") or context:character():faction():has_technology("pun_roman_civil_improvements_common_currency") or context:character():faction():has_technology("rom_pontus_civil_philosophy_state_banking") or context:character():faction():has_technology("rom_greek_civil_economy_state_banking") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_dominating_trade") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_items_of_trade") or context:character():faction():has_technology("inv_veneti_civil_piety_items_of_trade") or context:character():faction():has_technology("rom_roman_civil_economy_common_currency")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_coin_expert_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_coin_expert", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_engineer_mining ]]--

function r2_sp_anc_civilised_govt_engineer_mining_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():has_region() and (context:character():region():building_exists("rom_ALL_industry_minor_mine_4") or context:character():region():building_exists("all_mine_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_govt_engineer_mining_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_engineer_mining", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_engineer_water ]]--

function r2_sp_anc_civilised_govt_engineer_water_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_water_1") or context:character():region():building_exists("rom_HELLENIC_water_1") or context:character():region():building_exists("rome_water_1") or context:character():region():building_exists("greek_water_1")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_govt_engineer_water_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_engineer_water", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_farmer ]]--

function r2_sp_anc_civilised_govt_farmer_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_greek_civil_agriculture_perennial_irrigation") or context:character():faction():has_technology("rom_roman_civil_agriculture_perennial_irrigation") or context:character():faction():has_technology("rom_seleucid_civil_agriculture_perennial_irrigation") or context:character():faction():has_technology("rom_baktria_civil_agriculture_perennial_irrigation") or context:character():faction():has_technology("rom_egypt_civil_agriculture_intensified_agriculture") or context:character():faction():has_technology("rom_eastern_civil_agriculture_intensified_agriculture") or context:character():faction():has_technology("inv_tarchuna_civil_productivity_improved_land_cultivation") or context:character():faction():has_technology("inv_samnites_civil_via_labos_crop_rotation") or context:character():faction():has_technology("inv_veneti_civil_prosperity_crop_rotation") or context:character():faction():has_technology("rom_carthage_civil_economy_intensified_agriculture")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_farmer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_farmer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_foreigner ]]--

function r2_sp_anc_civilised_govt_foreigner_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_carthage_civil_laws_foreign_customs") or context:character():faction():has_technology("rom_carthage_civil_philosophy_foreign_customs") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_the_simpletons_from_rome") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_influenced_by_the_greeks") or context:character():faction():has_technology("inv_veneti_civil_productivity_influenced_by_the_greeks") or context:character():faction():has_technology("rom_eastern_civil_philosophy_foreign_customs")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_foreigner_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_foreigner", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_inventor ]]--

function r2_sp_anc_civilised_govt_inventor_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_carthage_civil_improvements_crane") or context:character():faction():has_technology("rom_carthage_engineering_construction_crane") or context:character():faction():has_technology("rom_eastern_engineering_construction_crane") or context:character():faction():has_technology("rom_egypt_engineering_construction_crane") or context:character():faction():has_technology("rom_greek_engineering_construction_crane") or context:character():faction():has_technology("rom_pontus_civil_construction_crane") or context:character():faction():has_technology("inv_tarchuna_civil_productivity_etruscan_quality_pottery") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_wise_leaders") or context:character():faction():has_technology("inv_veneti_civil_piety_wise_leaders") or context:character():faction():has_technology("rom_roman_engineering_construction_crane")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_inventor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_inventor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_judge_bent ]]--

function r2_sp_anc_civilised_govt_judge_bent_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_civil_law_legal_institutions") or context:character():faction():has_technology("rom_carthage_civil_philosophy_legal_institutions") or context:character():faction():has_technology("rom_eastern_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_egypt_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_greek_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_pontus_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_pontus_civil_philosophy_legal_institutions") or context:character():faction():has_technology("inv_tarchuna_civil_piety_libri_fulgurales") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_wise_leaders") or context:character():faction():has_technology("inv_veneti_civil_piety_wise_leaders") or context:character():faction():has_technology("rom_roman_civil_economy_legal_institutions")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_judge_bent_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_judge_bent", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_judge_bent_2 ]]--

function r2_sp_anc_civilised_govt_judge_bent_2_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_civil_law_legal_institutions") or context:character():faction():has_technology("rom_carthage_civil_philosophy_legal_institutions") or context:character():faction():has_technology("rom_eastern_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_egypt_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_greek_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_pontus_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_pontus_civil_philosophy_legal_institutions") or context:character():faction():has_technology("inv_tarchuna_civil_piety_libri_acherontici") or context:character():faction():has_technology("inv_samnites_civil_via_labos_the_positive_side_of_slavery") or context:character():faction():has_technology("inv_veneti_civil_piety_the_positive_side_of_slavery") or context:character():faction():has_technology("rom_roman_civil_economy_legal_institutions")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_judge_bent_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_judge_bent_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_judge_honest ]]--

function r2_sp_anc_civilised_govt_judge_honest_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_civil_law_legal_institutions") or context:character():faction():has_technology("rom_carthage_civil_philosophy_legal_institutions") or context:character():faction():has_technology("rom_eastern_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_egypt_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_greek_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_pontus_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_pontus_civil_philosophy_legal_institutions") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_the_bread_and_the_knife") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_jupiter_optimus_maximus") or context:character():faction():has_technology("inv_veneti_civil_prosperity_theory_about_economics") or context:character():faction():has_technology("rom_roman_civil_economy_legal_institutions")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_judge_honest_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_judge_honest", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_judge_magistrate ]]--

function r2_sp_anc_civilised_govt_judge_magistrate_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_civil_laws_legal_documentation") or context:character():faction():has_technology("rom_greek_civil_economy_legal_documentation") or context:character():faction():has_technology("rom_pontus_civil_economy_legal_documentation") or context:character():faction():has_technology("inv_tarchuna_civil_productivity_libri_rituales") or context:character():faction():has_technology("inv_samnites_military_via_dominatae_the_second_legion") or context:character():faction():has_technology("inv_veneti_military_strategy_the_cult_of_hercules") or context:character():faction():has_technology("rom_roman_civil_economy_legal_documentation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_judge_magistrate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_judge_magistrate", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_judge_magistrate_evil ]]--

function r2_sp_anc_civilised_govt_judge_magistrate_evil_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and not context:character():model():campaign_name("prologue_01") 
end 

events.FactionBecomesLiberationVassal[#events.FactionBecomesLiberationVassal+1] =
function (context)
	if r2_sp_anc_civilised_govt_judge_magistrate_evil_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_judge_magistrate_evil", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_mapmaker ]]--

function r2_sp_anc_civilised_govt_mapmaker_impl (context)
		return char_is_general_with_army(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_egypt_engineering_construction_dioptra") or context:character():faction():has_technology("rom_greek_engineering_construction_dioptra") or context:character():faction():has_technology("rom_pontus_civil_construction_dioptra") or context:character():faction():has_technology("rom_roman_engineering_construction_dioptra") or context:character():faction():has_technology("rom_eastern_engineering_construction_measuring_instruments") or context:character():faction():has_technology("inv_tarchuna_military_dominance_supply_lines") or context:character():faction():has_technology("inv_samnites_military_via_strategematum_supply_lines") or context:character():faction():has_technology("inv_veneti_military_dominance_supply_lines") or context:character():faction():has_technology("rom_carthage_engineering_construction_measuring_instruments")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_mapmaker_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_mapmaker", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_mine_overseer ]]--

function r2_sp_anc_civilised_govt_mine_overseer_impl (context)
		return char_is_general_with_army(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_carthage_engineering_construction_tax_labour") or context:character():faction():has_technology("rom_eastern_engineering_construction_tax_labour") or context:character():faction():has_technology("rom_egypt_engineering_construction_tax_labour") or context:character():faction():has_technology("rom_pontus_civil_construction_tax_labour") or context:character():faction():has_technology("rom_greek_engineering_construction_tax_labour") or context:character():faction():has_technology("inv_tarchuna_civil_productivity_its_all_mines") or context:character():faction():has_technology("inv_samnites_civil_via_labos_mining_expertise") or context:character():faction():has_technology("inv_veneti_civil_prosperity_mining_expertise") or context:character():faction():has_technology("rom_roman_engineering_construction_tax_labour")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_mine_overseer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_mine_overseer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_money_idiot ]]--

function r2_sp_anc_civilised_govt_money_idiot_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_civil_laws_scholarship") or context:character():faction():has_technology("rom_greek_civil_philosophy_scholarship") or context:character():faction():has_technology("rom_pontus_civil_philosophy_scholarship") or context:character():faction():has_technology("rom_roman_civil_philosophy_scholarship") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_sources_of_revenue") or context:character():faction():has_technology("inv_samnites_civil_via_labos_theory_about_economics") or context:character():faction():has_technology("inv_veneti_civil_prosperity_theory_about_economics") or context:character():faction():has_technology("rom_egypt_civil_philosophy_intellectual_headhunting")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_money_idiot_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_money_idiot", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_money_mathematician ]]--

function r2_sp_anc_civilised_govt_money_mathematician_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_pontus_civil_philosophy_state_banking") or context:character():faction():has_technology("rom_greek_civil_economy_state_banking") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_dominating_trade") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_sources_of_revenue") or context:character():faction():has_technology("inv_veneti_civil_piety_sources_of_revenue") or context:character():faction():has_technology("rom_egypt_civil_economy_archive")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_money_mathematician_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_money_mathematician", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_money_tax_farmer ]]--

function r2_sp_anc_civilised_govt_money_tax_farmer_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_civil_laws_consensual_contracts") or context:character():faction():has_technology("rom_egypt_civil_economy_consensual_contracts") or context:character():faction():has_technology("rom_greek_civil_economy_consensual_contracts") or context:character():faction():has_technology("inv_tarchuna_civil_productivity_livestock_and_pastures") or context:character():faction():has_technology("inv_samnites_civil_via_labos_livestock_and_pastures") or context:character():faction():has_technology("inv_veneti_civil_prosperity_livestock_and_pastures") or context:character():faction():has_technology("rom_pontus_civil_philosophy_consensual_contracts") or context:character():faction():has_technology("rom_roman_civil_economy_consensual_contracts")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_money_tax_farmer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_money_tax_farmer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_orator ]]--

function r2_sp_anc_civilised_govt_orator_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_roman_civil_laws_scholarship") or context:character():faction():has_technology("rom_greek_civil_philosophy_scholarship") or context:character():faction():has_technology("rom_pontus_civil_philosophy_scholarship") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_gaul_whisperers") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_influenced_by_etruscans") or context:character():faction():has_technology("inv_veneti_civil_productivity_influenced_by_etruscans") or context:character():faction():has_technology("rom_roman_civil_philosophy_scholarship")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_orator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_orator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_scribe_east ]]--

function r2_sp_anc_civilised_govt_scribe_east_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_economy_preferred_markets") and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_scribe_east_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_scribe_east", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_scribe_egypt ]]--

function r2_sp_anc_civilised_govt_scribe_egypt_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():faction():has_technology("rom_egypt_civil_economy_administration_reforms") and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_scribe_egypt_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_scribe_egypt", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_scribe_greek ]]--

function r2_sp_anc_civilised_govt_scribe_greek_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_pontus" and context:character():faction():has_technology("rom_pontus_civil_economy_preferred_markets") and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_scribe_greek_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_scribe_greek", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_scribe_roman ]]--

function r2_sp_anc_civilised_govt_scribe_roman_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_civil_economy_legal_documentation") and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_scribe_roman_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_scribe_roman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_shipping_magnate ]]--

function r2_sp_anc_civilised_govt_shipping_magnate_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_carthage_civil_improvements_preferred_markets") or context:character():faction():has_technology("rom_carthage_civil_economy_preferred_markets") or context:character():faction():has_technology("rom_eastern_civil_economy_preferred_markets") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_dominating_trade") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_items_of_trade") or context:character():faction():has_technology("inv_veneti_civil_piety_items_of_trade") or context:character():faction():has_technology("rom_pontus_civil_economy_preferred_markets")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_shipping_magnate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_shipping_magnate", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_spymaster ]]--

function r2_sp_anc_civilised_govt_spymaster_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_water_1") or context:character():region():building_exists("rom_HELLENIC_water_1") or context:character():region():building_exists("rome_water_1") or context:character():region():building_exists("greek_water_1")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_govt_spymaster_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_spymaster", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_surveyor_land ]]--

function r2_sp_anc_civilised_govt_surveyor_land_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_egypt_engineering_construction_dioptra") or context:character():faction():has_technology("rom_greek_engineering_construction_dioptra") or context:character():faction():has_technology("rom_pontus_civil_construction_dioptra") or context:character():faction():has_technology("rom_roman_engineering_construction_dioptra") or context:character():faction():has_technology("inv_tarchuna_civil_piety_urban_development") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_jupiter_optimus_maximus") or context:character():faction():has_technology("inv_veneti_military_dominance_ambush") or context:character():faction():has_technology("rom_eastern_engineering_construction_measuring_instruments") or context:character():faction():has_technology("rom_carthage_engineering_construction_measuring_instruments")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_surveyor_land_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_surveyor_land", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_trader_grain ]]--

function r2_sp_anc_civilised_govt_trader_grain_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("pun_carthage_civil_laws_fixed_tariffs") or context:character():faction():has_technology("rom_carthage_civil_economy_fixed_tarrifs") or context:character():faction():has_technology("rom_eastern_civil_economy_fixed_tarrifs") or context:character():faction():has_technology("rom_pontus_civil_economy_fixed_tariffs") or context:character():faction():has_technology("rom_roman_civil_economy_set_grain_prices") or context:character():faction():has_technology("inv_tarchuna_civil_productivity_fertile_lands") or context:character():faction():has_technology("inv_samnites_civil_via_labos_crop_rotation") or context:character():faction():has_technology("inv_veneti_civil_prosperity_crop_rotation") or context:character():faction():has_technology("rom_greek_civil_economy_set_grain_prices")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_trader_grain_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_trader_grain", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_trader_greek ]]--

function r2_sp_anc_civilised_govt_trader_greek_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("pun_carthage_civil_laws_fixed_tariffs") or context:character():faction():has_technology("rom_carthage_civil_economy_fixed_tarrifs") or context:character():faction():has_technology("rom_eastern_civil_economy_fixed_tarrifs") or context:character():faction():has_technology("rom_pontus_civil_economy_fixed_tariffs") or context:character():faction():has_technology("rom_roman_civil_economy_set_grain_prices") or context:character():faction():has_technology("rom_greek_civil_economy_set_grain_prices")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_govt_trader_greek_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_trader_greek", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_govt_translator ]]--

function r2_sp_anc_civilised_govt_translator_impl (context)
		return context:character():character_type("dignitary") and not context:character():faction():culture() == "rom_Barbarian" and context:is_trade_agreement() and not context:character():model():campaign_name("prologue_01")
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if r2_sp_anc_civilised_govt_translator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_govt_translator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_house_athlete ]]--

function r2_sp_anc_civilised_house_athlete_impl (context)
		return char_is_general(context:character()) and (context:character():faction():culture() == "rom_Hellenistic") and (context:character():faction():has_technology("rom_greek_military_tactics_physical_conditioning") or context:character():faction():has_technology("rom_baktria_military_tactics_physical_conditioning") or context:character():faction():has_technology("rom_pontus_military_tactics_physical_conditioning") or context:character():faction():has_technology("rom_seleucid_military_tactics_physical_conditioning")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_house_athlete_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_house_athlete", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_house_clerk_freeman ]]--

function r2_sp_anc_civilised_house_clerk_freeman_impl (context)
		return char_is_general(context:character()) and (context:character():faction():culture() == "rom_Hellenistic") and (context:character():faction():has_technology("rom_egypt_civil_economy_public_auction") or context:character():faction():has_technology("rom_greek_civil_economy_public_auction") or context:character():faction():has_technology("rom_pontus_civil_economy_public_auction")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_house_clerk_freeman_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_house_clerk_freeman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_house_foodtaster ]]--

function r2_sp_anc_civilised_house_foodtaster_impl (context)
		return context:character():character_type("general") and not context:character():faction():culture() == "rom_Barbarian" and context:character():model():turn_number() > 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_civilised_house_foodtaster_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_house_foodtaster", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_house_giant_german ]]--

function r2_sp_anc_civilised_house_giant_german_impl (context)
		return context:character():character_type("general") and not context:character():faction():culture() == "rom_Barbarian" and context:character():model():turn_number() > 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_civilised_house_giant_german_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_house_giant_german", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_house_guard_wrestler ]]--

function r2_sp_anc_civilised_house_guard_wrestler_impl (context)
		return context:character():character_type("general") and not context:character():faction():culture() == "rom_Barbarian" and context:character():model():turn_number() > 150 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_civilised_house_guard_wrestler_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_house_guard_wrestler", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_house_mentor_greek ]]--

function r2_sp_anc_civilised_house_mentor_greek_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("pun_roman_civil_laws_scholarship") or context:character():faction():has_technology("rom_greek_civil_philosophy_scholarship") or context:character():faction():has_technology("rom_pontus_civil_philosophy_scholarship") or context:character():faction():has_technology("rom_roman_civil_philosophy_scholarship")) and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_house_mentor_greek_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_house_mentor_greek", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_house_musician ]]--

function r2_sp_anc_civilised_house_musician_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_ptolemaics") and context:character():faction():has_technology("rom_egypt_engineering_siege_emergency_siege_measures") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_house_musician_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_house_musician", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_house_wine_steward ]]--

function r2_sp_anc_civilised_house_wine_steward_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():has_region() and (context:character():region():building_exists("rom_EASTERN_city_minor_wine_4") or context:character():region():building_exists("east_wine_4") or context:character():region():building_exists("rom_HELLENIC_city_minor_wine_4") or context:character():region():building_exists("greek_wine_4") or context:character():region():building_exists("rom_ROMAN_city_minor_wine_4") or context:character():region():building_exists("rome_wine_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_house_wine_steward_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_house_wine_steward", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_infamous_atheist ]]--

function r2_sp_anc_civilised_infamous_atheist_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_carthage_civil_philosophy_religious_conformity") or context:character():faction():has_technology("rom_eastern_civil_philosophy_religious_ethos") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_the_elegant_slave") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_feasts") or context:character():faction():has_technology("inv_veneti_civil_piety_feasts") or context:character():faction():has_technology("rom_greek_civil_philosophy_philosophers") or context:character():faction():has_technology("rom_pontus_civil_philosophy_philosophers") or context:character():faction():has_technology("rom_roman_civil_philosophy_philosophers")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_infamous_atheist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_infamous_atheist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_item_fossil_dinosaur ]]--

function r2_sp_anc_civilised_item_fossil_dinosaur_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_egypt_civil_philosophy_natural_philosophy") or context:character():faction():has_technology("rom_greek_civil_philosophy_natural_philosophy") or context:character():faction():has_technology("rom_pontus_civil_philosophy_natural_philosophy") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_dominating_trade") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_items_of_trade") or context:character():faction():has_technology("inv_veneti_civil_piety_items_of_trade") or context:character():faction():has_technology("rom_roman_civil_philosophy_natural_philosophy")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_item_fossil_dinosaur_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_item_fossil_dinosaur", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_item_fossil_mammoth ]]--

function r2_sp_anc_civilised_item_fossil_mammoth_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_egypt_civil_philosophy_natural_philosophy") or context:character():faction():has_technology("rom_greek_civil_philosophy_natural_philosophy") or context:character():faction():has_technology("rom_pontus_civil_philosophy_natural_philosophy") or context:character():faction():has_technology("rom_roman_civil_philosophy_natural_philosophy")) and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_item_fossil_mammoth_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_item_fossil_mammoth", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_item_lens ]]--

function r2_sp_anc_civilised_item_lens_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_egypt_civil_philosophy_astronomy") or context:character():faction():has_technology("rom_greek_civil_philosophy_astronomy") or context:character():faction():has_technology("inv_tarchuna_civil_piety_amulets_for_good_and_evil") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_influenced_by_etruscans") or context:character():faction():has_technology("inv_veneti_civil_productivity_influenced_by_etruscans") or context:character():faction():has_technology("rom_pontus_civil_philosophy_astronomy") or context:character():faction():has_technology("rom_roman_civil_philosophy_astronomy")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_item_lens_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_item_lens", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_item_lens_medical ]]--

function r2_sp_anc_civilised_item_lens_medical_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_egypt_civil_philosophy_astronomy") or context:character():faction():has_technology("rom_greek_civil_philosophy_astronomy") or context:character():faction():has_technology("rom_pontus_civil_philosophy_astronomy") or context:character():faction():has_technology("rom_roman_civil_philosophy_astronomy")) and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_item_lens_medical_impl(context) then
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_item_notepad ]]--

function r2_sp_anc_civilised_item_notepad_impl (context)
		return (char_is_general_with_army(context:character()) or context:character():is_faction_leader()) and not context:character():faction():culture() == "rom_Barbarian" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if r2_sp_anc_civilised_item_notepad_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_item_notepad", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_item_poison_hemlock_2 ]]--

function r2_sp_anc_civilised_item_poison_hemlock_2_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_civilised_item_poison_hemlock_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_item_poison_hemlock_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_loyal_camel ]]--

function r2_sp_anc_civilised_loyal_camel_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and context:character():model():campaign_name("main_3c") and not context:character():faction():culture() == "rom_Barbarian" and string.find(context:character():region():name(), "emp_aegyptos_") and context:character():model():turn_number() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_loyal_camel_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_loyal_camel", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_magic_astrologer_2 ]]--

function r2_sp_anc_civilised_magic_astrologer_2_impl (context)
		return char_is_general_with_army(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_egypt_civil_philosophy_astrology") or context:character():faction():has_technology("rom_greek_civil_philosophy_astrology") or context:character():faction():has_technology("rom_pontus_civil_philosophy_astrology") or context:character():faction():has_technology("inv_tarchuna_civil_productivity_libri_haruspicini") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_blessed_by_mercury") or context:character():faction():has_technology("inv_veneti_civil_piety_blessed_by_hermes") or context:character():faction():has_technology("rom_roman_civil_philosophy_astrology")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_magic_astrologer_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_magic_astrologer_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_magic_astrologer_3 ]]--

function r2_sp_anc_civilised_magic_astrologer_3_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_briton_civil_druidism_stargazing") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_3_stargazing") or context:character():faction():has_technology("rom_gaul_civil_druidism_stargazing") or context:character():faction():has_technology("rom_german_civil_druidism_stargazing") or context:character():faction():has_technology("rom_iberian_civil_druidism_stargazing") or context:character():faction():has_technology("rom_nomad_civil_tribal_council_stargazing")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_magic_astrologer_3_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_magic_astrologer_3", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_master_calligrapher ]]--

function r2_sp_anc_civilised_master_calligrapher_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and not context:character():faction():culture() == "rom_Barbarian" and context:character():turns_in_enemy_regions() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_master_calligrapher_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_master_calligrapher", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_medic_surgeon ]]--

function r2_sp_anc_civilised_medic_surgeon_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_dlc_gaul_development_culture_1_field_surgery") or context:character():faction():has_technology("rom_egypt_civil_philosophy_field_surgery") or context:character():faction():has_technology("rom_greek_civil_philosophy_field_surgery") or context:character():faction():has_technology("rom_pontus_civil_philosophy_field_surgery") or context:character():faction():has_technology("rom_roman_civil_philosophy_field_surgery")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_medic_surgeon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_medic_surgeon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_mistress_courtesan ]]--

function r2_sp_anc_civilised_mistress_courtesan_impl (context)
		return context:character():character_type("spy") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_civilised_mistress_courtesan_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_mistress_courtesan", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_mistress_courtesan_top ]]--

function r2_sp_anc_civilised_mistress_courtesan_top_impl (context)
		return context:character():character_type("spy") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_civilised_mistress_courtesan_top_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_mistress_courtesan_top", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_navy_pirate_cilician ]]--

function r2_sp_anc_civilised_navy_pirate_cilician_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and not context:character():has_region() and not context:character():region():name() == "rom_cilicia_cilicia" and not context:character():has_ancillary("r2_sp_anc_civilised_navy_pirate_cilician_reformed") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterEmbarksNavy[#events.CharacterEmbarksNavy+1] =
function (context)
	if r2_sp_anc_civilised_navy_pirate_cilician_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_navy_pirate_cilician", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_navy_pirate_cilician_reformed ]]--

function r2_sp_anc_civilised_navy_pirate_cilician_reformed_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and context:character():has_region() and context:character():region():name() == "rom_cilicia_cilicia" and not context:character():has_ancillary("r2_sp_anc_civilised_navy_pirate_cilician") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterEmbarksNavy[#events.CharacterEmbarksNavy+1] =
function (context)
	if r2_sp_anc_civilised_navy_pirate_cilician_reformed_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_navy_pirate_cilician_reformed", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_navy_sponge_diver ]]--

function r2_sp_anc_civilised_navy_sponge_diver_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_briton_military_navy_shallow_keel") or context:character():faction():has_technology("rom_gaul_military_navy_shallow_keel") or context:character():faction():has_technology("inv_tarchuna_military_dominance_marine_training") or context:character():faction():has_technology("inv_samnites_military_via_dominatae_marine_training") or context:character():faction():has_technology("inv_veneti_military_strategy_marine_training") or context:character():faction():has_technology("rom_iberian_military_navy_shallow_keel")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_navy_sponge_diver_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_navy_sponge_diver", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_navy_surgeon ]]--

function r2_sp_anc_civilised_navy_surgeon_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_dlc_gaul_development_culture_1_field_surgery") or context:character():faction():has_technology("rom_egypt_civil_philosophy_field_surgery") or context:character():faction():has_technology("rom_greek_civil_philosophy_field_surgery") or context:character():faction():has_technology("rom_pontus_civil_philosophy_field_surgery") or context:character():faction():has_technology("inv_tarchuna_military_dominance_they_call_us_pirates") or context:character():faction():has_technology("inv_samnites_military_via_dominatae_marines_on_land") or context:character():faction():has_technology("inv_veneti_military_strategy_marines_on_land") or context:character():faction():has_technology("rom_roman_civil_philosophy_field_surgery")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_navy_surgeon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_navy_surgeon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_pet_hostage ]]--

function r2_sp_anc_civilised_pet_hostage_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():model():pending_battle():has_attacker() and (char_is_defender(context:character()) and context:character():model():pending_battle():attacker():faction():culture() == "rom_Barbarian") or (char_is_defender(context:character()) and context:character():model():pending_battle():defender():faction():culture() == "rom_Barbarian") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_civilised_pet_hostage_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_pet_hostage", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_pet_idiot ]]--

function r2_sp_anc_civilised_pet_idiot_impl (context)
		return char_is_general_with_army(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and context:character():model():pending_battle():has_attacker() and (char_is_defender(context:character()) and context:character():model():pending_battle():attacker():faction():name() == "rom_ptolemaics") or (char_is_defender(context:character()) and context:character():model():pending_battle():defender():faction():name() == "rom_ptolemaics") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_civilised_pet_idiot_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_pet_idiot", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_philosopher_rhetoric ]]--

function r2_sp_anc_civilised_philosopher_rhetoric_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_carthage_civil_philosophy_religious_conformity") or context:character():faction():has_technology("rom_eastern_civil_philosophy_religious_ethos") or context:character():faction():has_technology("rom_greek_civil_philosophy_philosophers") or context:character():faction():has_technology("rom_pontus_civil_philosophy_philosophers") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_the_bread_and_the_knife") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_changing_loyalties") or context:character():faction():has_technology("inv_veneti_civil_piety_changing_loyalties") or context:character():faction():has_technology("rom_roman_civil_philosophy_philosophers")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_philosopher_rhetoric_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_philosopher_rhetoric", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_slave_body_1 ]]--

function r2_sp_anc_civilised_slave_body_1_impl (context)
		return (context:character():region():building_exists("rom_EASTERN_city_slot_slave_4") or context:character():region():building_exists("east_city_centre_slave_3") or context:character():region():building_exists("rom_HELLENIC_agora_slave_3") or context:character():region():building_exists("greek_city_centre_slave_3") or context:character():region():building_exists("rom_ROMAN_forum_slave_3") or context:character():region():building_exists("rome_city_centre_slave_2"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_slave_body_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_slave_body_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_slave_body_2 ]]--

function r2_sp_anc_civilised_slave_body_2_impl (context)
		return (context:character():region():building_exists("rom_EASTERN_city_slot_slave_4") or context:character():region():building_exists("east_city_centre_slave_3") or context:character():region():building_exists("rom_HELLENIC_agora_slave_3") or context:character():region():building_exists("greek_city_centre_slave_3") or context:character():region():building_exists("rom_ROMAN_forum_slave_3") or context:character():region():building_exists("rome_city_centre_slave_2"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_civilised_slave_body_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_slave_body_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_slave_bodyguard ]]--

function r2_sp_anc_civilised_slave_bodyguard_impl (context)
		return (context:character():region():building_exists("rom_EASTERN_city_slot_slave_4") or context:character():region():building_exists("east_city_centre_slave_3") or context:character():region():building_exists("rom_HELLENIC_agora_slave_3") or context:character():region():building_exists("greek_city_centre_slave_3") or context:character():region():building_exists("rom_ROMAN_forum_slave_3") or context:character():region():building_exists("rome_city_centre_slave_2"))
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_civilised_slave_bodyguard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_slave_bodyguard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_spy_lady_killer ]]--

function r2_sp_anc_civilised_spy_lady_killer_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and not context:character():faction():culture() == "rom_Barbarian" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_civilised_spy_lady_killer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_spy_lady_killer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_stingy_accountant ]]--

function r2_sp_anc_civilised_stingy_accountant_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and not context:character():faction():culture() == "rom_Barbarian" and context:character():faction():tax_level() <= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_stingy_accountant_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_stingy_accountant", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_thinker_cynic ]]--

function r2_sp_anc_civilised_thinker_cynic_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_greek_civil_philosophy_philosophers") or context:character():faction():has_technology("rom_pontus_civil_philosophy_philosophers") or context:character():faction():has_technology("inv_tarchuna_civil_prosperity_the_simpletons_from_rome") or context:character():faction():has_technology("inv_samnites_civil_via_vitae_influenced_by_the_greeks") or context:character():faction():has_technology("inv_veneti_civil_productivity_influenced_by_the_greeks") or context:character():faction():has_technology("rom_roman_civil_philosophy_philosophers")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_thinker_cynic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_thinker_cynic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_thinker_natural_philosopher ]]--

function r2_sp_anc_civilised_thinker_natural_philosopher_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_egypt_civil_philosophy_natural_philosophy") or context:character():faction():has_technology("rom_greek_civil_philosophy_natural_philosophy") or context:character():faction():has_technology("rom_pontus_civil_philosophy_natural_philosophy") or context:character():faction():has_technology("inv_tarchuna_civil_top_disciplina_etrusca") or context:character():faction():has_technology("inv_samnites_civil_via_labos_animal_husbandry") or context:character():faction():has_technology("inv_veneti_civil_prosperity_animal_husbandry") or context:character():faction():has_technology("rom_roman_civil_philosophy_natural_philosophy")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_thinker_natural_philosopher_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_thinker_natural_philosopher", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_thinker_platonic ]]--

function r2_sp_anc_civilised_thinker_platonic_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and (context:character():faction():has_technology("rom_greek_civil_philosophy_philosophers") or context:character():faction():has_technology("rom_pontus_civil_philosophy_philosophers") or context:character():faction():has_technology("inv_tarchuna_civil_piety_libri_ostentaria") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_wine_and_divinity") or context:character():faction():has_technology("inv_veneti_civil_piety_wine_and_divinity") or context:character():faction():has_technology("rom_roman_civil_philosophy_philosophers")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_thinker_platonic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_thinker_platonic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_thinker_rubbish ]]--

function r2_sp_anc_civilised_thinker_rubbish_impl (context)
		return char_is_general(context:character()) and not (context:character():faction():culture() == "rom_Barbarian") and not context:character():faction():has_technology("rom_roman_civil_philosophy_philosophers") or (context:character():faction():has_technology("inv_tarchuna_civil_piety_wall_painting") or context:character():faction():has_technology("inv_samnites_civil_via_magisterium_feasts") or context:character():faction():has_technology("inv_veneti_civil_piety_feasts")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_thinker_rubbish_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_thinker_rubbish", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_thinker_socratic ]]--

function r2_sp_anc_civilised_thinker_socratic_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_greek_civil_philosophy_philosophers") or context:character():faction():has_technology("rom_pontus_civil_philosophy_philosophers") or context:character():faction():has_technology("rom_roman_civil_philosophy_philosophers")) and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_thinker_socratic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_thinker_socratic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_thinker_stoic ]]--

function r2_sp_anc_civilised_thinker_stoic_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_greek_civil_philosophy_philosophers") or context:character():faction():has_technology("rom_pontus_civil_philosophy_philosophers") or context:character():faction():has_technology("rom_roman_civil_philosophy_philosophers")) and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_civilised_thinker_stoic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_thinker_stoic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_traitor_barbarian_generic ]]--

function r2_sp_anc_civilised_traitor_barbarian_generic_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Barbarian" and context:character():won_battle() and context:character():model():pending_battle():has_attacker() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), barbarian_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), barbarian_states_factions) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_civilised_traitor_barbarian_generic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_traitor_barbarian_generic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_civilised_trojan_horse_model ]]--

function r2_sp_anc_civilised_trojan_horse_model_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and not context:character():faction():culture() == "rom_Barbarian" and context:character():region():name() == "emp_asia_pergamum"
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_civilised_trojan_horse_model_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_civilised_trojan_horse_model", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_dacian_army_standard ]]--

function r2_sp_anc_dacian_army_standard_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_getae" or context:character():faction():name() == "emp_dacia") and context:character():faction():has_technology("rom_dacian_military_war_exercises_dacian_courage") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_dacian_army_standard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_dacian_army_standard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_dacian_religion_zalmoxis ]]--

function r2_sp_anc_dacian_religion_zalmoxis_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_getae" or context:character():faction():name() == "emp_dacia") and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_religious_dacian_zalmoxis_4") or context:character():region():building_exists("barb_religious_dacian_zalmoxis_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_dacian_religion_zalmoxis_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_dacian_religion_zalmoxis", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_east_lizard_god_cultist ]]--

function r2_sp_anc_east_lizard_god_cultist_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_philosophy_religious_tolerance") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_east_lizard_god_cultist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_east_lizard_god_cultist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_east_medicineman_civilresearch ]]--

function r2_sp_anc_east_medicineman_civilresearch_impl (context)
		return context:character():faction():has_technology("3c_armenia_civil_culture_hire_royal_medicinemen")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_east_medicineman_civilresearch_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_east_medicineman_civilresearch", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_east_medicineman_replenishmentrate ]]--

function r2_sp_anc_east_medicineman_replenishmentrate_impl (context)
		return context:character():faction():has_technology("3c_armenia_civil_culture_hire_royal_medicinemen")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_east_medicineman_replenishmentrate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_east_medicineman_replenishmentrate", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_east_medicineman_sanitation ]]--

function r2_sp_anc_east_medicineman_sanitation_impl (context)
		return context:character():faction():has_technology("3c_armenia_civil_culture_hire_royal_medicinemen")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_east_medicineman_sanitation_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_east_medicineman_sanitation", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_armour_arm_bands ]]--

function r2_sp_anc_eastern_army_armour_arm_bands_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_military_management_training_reforms") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_army_armour_arm_bands_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_armour_arm_bands", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_cataphract ]]--

function r2_sp_anc_eastern_army_cataphract_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_military_tactics_kataphractoi") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_army_cataphract_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_cataphract", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_dahae_tribesman ]]--

function r2_sp_anc_eastern_army_dahae_tribesman_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():has_region() and (context:character():region():name() == "rom_scythia_scythia" or context:character():region():name() == "rom_scythia_turan" or context:character():region():name() == "rom_scythia_usturt" or context:character():region():name() == "rom_chorasmia_korasmia" or context:character():region():name() == "rom_chorasmia_transcaspia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_eastern_army_dahae_tribesman_impl(context) then
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_dahae_tribesman_bsc ]]--

function r2_sp_anc_eastern_army_dahae_tribesman_bsc_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():has_region() and (context:character():region():name() == "rom_scythia_scythia" or context:character():region():name() == "rom_scythia_turan" or context:character():region():name() == "rom_scythia_usturt" or context:character():region():name() == "rom_chorasmia_korasmia" or context:character():region():name() == "rom_chorasmia_transcaspia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_army_dahae_tribesman_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_dahae_tribesman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_elamite_archer ]]--

function r2_sp_anc_eastern_army_elamite_archer_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():region():name() == "rom_persis_elam" and context:character():model():turn_number() > 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_eastern_army_elamite_archer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_elamite_archer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_massagetae_tribesman ]]--

function r2_sp_anc_eastern_army_massagetae_tribesman_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():has_region() and (context:character():region():name() == "rom_chorasmia_korasmia" or context:character():region():name() == "rom_transoxania_kangju" or context:character():region():name() == "rom_transoxania_sodgiana") and context:character():faction():has_technology("rom_nomad_military_war_exercises_massed_charge") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_eastern_army_massagetae_tribesman_impl(context) then
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_massagetae_tribesman_bsc ]]--

function r2_sp_anc_eastern_army_massagetae_tribesman_bsc_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():has_region() and (context:character():region():name() == "rom_chorasmia_korasmia" or context:character():region():name() == "rom_transoxania_kangju" or context:character():region():name() == "rom_transoxania_sodgiana") and context:character():faction():has_technology("rom_greek_military_management_mercenaries") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_army_massagetae_tribesman_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_massagetae_tribesman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_master_archer ]]--

function r2_sp_anc_eastern_army_master_archer_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian" or context:character():faction():subculture() == "sc_rom_pontic") and (context:character():faction():has_technology("rom_eastern_military_tactics_weapon_proficiency") or context:character():faction():has_technology("rom_pontus_military_tactics_weapon_proficiency")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_army_master_archer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_master_archer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_master_horse ]]--

function r2_sp_anc_eastern_army_master_horse_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian" or context:character():faction():subculture() == "sc_rom_pontic") and (context:character():faction():has_technology("rom_baktria_military_tactics_advanced_cavalry_tactics") or context:character():faction():has_technology("rom_eastern_military_tactics_advanced_cavalry_tactics") or context:character():faction():has_technology("rom_pontus_military_tactics_advanced_cavalry_tactics") or context:character():faction():has_technology("rom_seleucid_military_tactics_advanced_cavalry_tactics")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_army_master_horse_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_master_horse", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_saka_tribesman ]]--

function r2_sp_anc_eastern_army_saka_tribesman_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_military_warrior_code_composite_bow_training") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_eastern_army_saka_tribesman_impl(context) then
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_saka_tribesman_bsc ]]--

function r2_sp_anc_eastern_army_saka_tribesman_bsc_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():faction():has_technology("rom_greek_military_management_mercenaries") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_army_saka_tribesman_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_saka_tribesman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_sword_1 ]]--

function r2_sp_anc_eastern_army_sword_1_impl (context)
		return context:character():character_type("champion") and context:character():faction():culture() == "rom_Eastern" and not context:character():has_ancillary("r2_sp_anc_eastern_army_sword_2") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_eastern_army_sword_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_sword_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_sword_2 ]]--

function r2_sp_anc_eastern_army_sword_2_impl (context)
		return context:character():character_type("champion") and context:character():faction():culture() == "rom_Eastern" and not context:character():has_ancillary("r2_sp_anc_eastern_army_sword_1") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_eastern_army_sword_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_sword_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_army_temple_guard ]]--

function r2_sp_anc_eastern_army_temple_guard_impl (context)
		return context:character():character_type("general") and context:character():faction():culture() == "rom_Eastern" and context:character():has_region() and (context:character():region():building_exists("rom_EASTERN_city_major_4") or context:character():region():building_exists("east_city_royal_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_eastern_army_temple_guard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_army_temple_guard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_chinese_delegate ]]--

function r2_sp_anc_eastern_chinese_delegate_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian") and context:character():faction():has_technology("rom_eastern_civil_economy_preferred_markets") and context:character():faction():has_technology("rom_eastern_civil_economy_armed_escorts") and context:character():faction():has_technology("rom_eastern_civil_economy_trade_language") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_chinese_delegate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_chinese_delegate", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_dignitary_pet ]]--

function r2_sp_anc_eastern_dignitary_pet_impl (context)
		return context:character():character_type("dignitary") and context:character():has_region() and (context:character():region():name() == "rom_arachosia_arachosia" or context:character():region():name() == "rom_arachosia_paropamisadae" or context:character():region():name() == "rom_gedrosia_rhambacia") and context:character():model():turn_number() > 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_eastern_dignitary_pet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_dignitary_pet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_eastern_stunner_2 ]]--

function r2_sp_anc_eastern_eastern_stunner_2_impl (context)
		return context:character():character_type("dignitary") and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian") and context:character():has_region() and (context:character():region():name() == "rom_arachosia_arachosia" or context:character():region():name() == "rom_arachosia_paropamisadae" or context:character():region():name() == "rom_gedrosia_rhambacia") and context:character():model():turn_number() > 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_eastern_eastern_stunner_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_eastern_stunner_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_govt_dealer_camel ]]--

function r2_sp_anc_eastern_govt_dealer_camel_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian") and context:character():faction():has_technology("rom_eastern_civil_economy_fixed_tarrifs") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_govt_dealer_camel_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_govt_dealer_camel", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_govt_dealer_horse ]]--

function r2_sp_anc_eastern_govt_dealer_horse_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_military_management_chariotry") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_govt_dealer_horse_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_all_govt_dealer_horse", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_govt_herald ]]--

function r2_sp_anc_eastern_govt_herald_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian") and context:character():faction():has_technology("rom_eastern_civil_economy_formal_government") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_govt_herald_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_govt_herald", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_govt_office_bodyguard ]]--

function r2_sp_anc_eastern_govt_office_bodyguard_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian") and context:character():faction():has_technology("rom_eastern_civil_economy_formal_government") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_govt_office_bodyguard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_govt_office_bodyguard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_govt_office_friend ]]--

function r2_sp_anc_eastern_govt_office_friend_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian") and context:character():faction():has_technology("rom_eastern_civil_economy_formal_government") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_govt_office_friend_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_govt_office_friend", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_govt_office_treasurer ]]--

function r2_sp_anc_eastern_govt_office_treasurer_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian") and context:character():faction():has_technology("rom_eastern_civil_economy_formal_government") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_govt_office_treasurer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_govt_office_treasurer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_govt_royal_bum ]]--

function r2_sp_anc_eastern_govt_royal_bum_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian") and context:character():faction():has_technology("rom_eastern_civil_economy_formal_government") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_govt_royal_bum_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_govt_royal_bum", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_house_guard_eunuch ]]--

function r2_sp_anc_eastern_house_guard_eunuch_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_eastern_house_guard_eunuch_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_house_guard_eunuch", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_dead_guy ]]--

function r2_sp_anc_eastern_item_dead_guy_impl (context)
		return context:character():is_faction_leader() and context:character():faction():culture() == "rom_Eastern" and context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_eastern_item_dead_guy_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_dead_guy", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_dead_guy_2 ]]--

function r2_sp_anc_eastern_item_dead_guy_2_impl (context)
		return context:character():is_faction_leader() and context:character():faction():culture() == "rom_Eastern" and context:character():won_battle() and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_eastern_item_dead_guy_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_dead_guy_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_headband ]]--

function r2_sp_anc_eastern_item_headband_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_philosophy_ritual_sacrifice") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_item_headband_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_headband", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_magic_carpet ]]--

function r2_sp_anc_eastern_item_magic_carpet_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("spy")) and context:character():faction():culture() == "rom_Eastern" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_eastern_item_magic_carpet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_magic_carpet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_magic_carpet_2 ]]--

function r2_sp_anc_eastern_item_magic_carpet_2_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("spy")) and context:character():faction():culture() == "rom_Eastern" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_eastern_item_magic_carpet_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_magic_carpet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_royal_cap ]]--

function r2_sp_anc_eastern_item_royal_cap_impl (context)
		return context:character():is_faction_leader() and context:character():faction():culture() == "rom_Eastern" and context:character():has_region() and (context:character():region():building_exists("rom_EASTERN_city_major_3") or context:character():region():building_exists("east_city_royal_3")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_eastern_item_royal_cap_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_royal_cap", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_royal_tiara ]]--

function r2_sp_anc_eastern_item_royal_tiara_impl (context)
		return context:character():is_faction_leader() and context:character():faction():culture() == "rom_Eastern" and context:character():has_region() and (context:character():region():building_exists("rom_EASTERN_city_major_4") or context:character():region():building_exists("east_city_royal_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_eastern_item_royal_tiara_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_royal_tiara", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_stool_prisoner ]]--

function r2_sp_anc_eastern_item_stool_prisoner_impl (context)
		return context:character():is_faction_leader() and context:character():faction():culture() == "rom_Eastern" and context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_eastern_item_stool_prisoner_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_stool_prisoner", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_zoroastrian_bundle ]]--

function r2_sp_anc_eastern_item_zoroastrian_bundle_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_philosophy_ceremonial_rites") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_item_zoroastrian_bundle_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_zoroastrian_bundle", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_item_zoroastrian_mace ]]--

function r2_sp_anc_eastern_item_zoroastrian_mace_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_philosophy_ceremonial_rites") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_item_zoroastrian_mace_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_item_zoroastrian_mace", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_leather_scribe ]]--

function r2_sp_anc_eastern_leather_scribe_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_economy_formal_government") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_leather_scribe_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_leather_scribe", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_magic_geomancer ]]--

function r2_sp_anc_eastern_magic_geomancer_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_eastern" or context:character():faction():subculture() == "sc_rom_parthian" or context:character():faction():subculture() == "sc_rom_pontic") and (context:character():faction():has_technology("rom_eastern_engineering_construction_quarrying") or context:character():faction():has_technology("rom_pontus_engineering_construction_quarrying")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_magic_geomancer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_magic_geomancer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_minstrel ]]--

function r2_sp_anc_eastern_minstrel_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():has_region() and (context:character():region():name() == "rom_parthia_traxiane" or context:character():region():name() == "rom_parthia_parthia" or context:character():region():name() == "rom_parthia_astauene" or context:character():region():name() == "rom_parthia_hyrcania") and context:character():model():turn_number() >= 25 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_eastern_minstrel_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_minstrel", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_pet_cat ]]--

function r2_sp_anc_eastern_pet_cat_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():has_trait("r2_sp_trait_all_harsh") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterPostBattleEnslave[#events.CharacterPostBattleEnslave+1] =
function (context)
	if r2_sp_anc_eastern_pet_cat_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_pet_cat", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_philosopher_mystic ]]--

function r2_sp_anc_eastern_philosopher_mystic_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_philosophy_religious_ethos") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_philosopher_mystic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_philosopher_mystic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_religion_anahit ]]--

function r2_sp_anc_eastern_religion_anahit_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_philosophy_ceremonial_rites") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_religion_anahit_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_religion_anahit", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_religion_armazd ]]--

function r2_sp_anc_eastern_religion_armazd_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_philosophy_ritual_incantations") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_religion_armazd_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_religion_armazd", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_religion_bel ]]--

function r2_sp_anc_eastern_religion_bel_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_philosophy_religious_tolerance") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_religion_bel_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_religion_bel", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_religion_zoroastra ]]--

function r2_sp_anc_eastern_religion_zoroastra_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():faction():has_technology("rom_eastern_civil_philosophy_religious_tolerance") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_eastern_religion_zoroastra_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_religion_zoroastra", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_slave_eunuch ]]--

function r2_sp_anc_eastern_slave_eunuch_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Eastern" and context:character():has_region() and (context:character():region():building_exists("rom_EASTERN_city_slot_slave_3") or context:character():region():building_exists("east_city_centre_slave_3")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_eastern_slave_eunuch_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_slave_eunuch", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_torturer_1 ]]--

function r2_sp_anc_eastern_torturer_1_impl (context)
		return context:liberating_character():is_faction_leader() and context:character():faction():culture() == "rom_Eastern" and not context:character():has_ancillary("r2_sp_anc_roman_govt_executioner_2") and not context:character():has_ancillary("r2_sp_anc_roman_govt_executioner_1") and not context:character():has_ancillary("r2_sp_anc_eastern_torturer_2") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.FactionBecomesLiberationVassal[#events.FactionBecomesLiberationVassal+1] =
function (context)
	if r2_sp_anc_eastern_torturer_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_torturer_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_eastern_torturer_2 ]]--

function r2_sp_anc_eastern_torturer_2_impl (context)
		return context:liberating_character():is_faction_leader() and context:character():faction():culture() == "rom_Eastern" and not context:character():has_ancillary("r2_sp_anc_eastern_torturer_1") and not context:character():model():campaign_name("prologue_01")
end 

events.FactionBecomesLiberationVassal[#events.FactionBecomesLiberationVassal+1] =
function (context)
	if r2_sp_anc_eastern_torturer_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_eastern_torturer_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_army_sword ]]--

function r2_sp_anc_egyptian_army_sword_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_egyptian" and context:character():has_region() and context:character():region():name() == "rom_aegyptos_ta_mehu" and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_egyptian_army_sword_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_army_sword", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_arts_poet_egypt ]]--

function r2_sp_anc_egyptian_arts_poet_egypt_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_agora_entertainment_2") or context:character():region():building_exists("greek_city_centre_theatre_2")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_arts_poet_egypt_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_arts_poet_egypt", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_barbarian_bodyguard ]]--

function r2_sp_anc_egyptian_barbarian_bodyguard_impl (context)
		return context:character():is_faction_leader() and context:character():faction():name() == "rom_ptolemaics" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_egyptian_barbarian_bodyguard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_barbarian_bodyguard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_chantress ]]--

function r2_sp_anc_egyptian_chantress_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_1") or context:character():region():building_exists("greek_religious_egypt_1")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_chantress_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_chantress", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_customs_agent ]]--

function r2_sp_anc_egyptian_customs_agent_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():faction():has_technology("rom_egypt_engineering_construction_border_forts") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_egyptian_customs_agent_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_customs_agent", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_dancing_girl ]]--

function r2_sp_anc_egyptian_dancing_girl_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_agora_public_3") or context:character():region():building_exists("greek_city_centre_inn_3")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_dancing_girl_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_dancing_girl", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_doctor ]]--

function r2_sp_anc_egyptian_doctor_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion") or context:character():character_type("general")) and context:character():faction():subculture() == "sc_rom_egyptian" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_egyptian_doctor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_doctor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_eastern_butler ]]--

function r2_sp_anc_egyptian_eastern_butler_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():faction():has_technology("rom_egypt_civil_economy_labour_organisation") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterPostBattleEnslave[#events.CharacterPostBattleEnslave+1] =
function (context)
	if r2_sp_anc_egyptian_eastern_butler_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_eastern_butler", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_eastern_slave ]]--

function r2_sp_anc_egyptian_eastern_slave_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and not context:character():faction():culture() == "rom_Eastern" and context:character():model():pending_battle():has_attacker() and context:character():model():pending_battle():has_defender() and char_is_defender(context:character()) and is_in_state_list(context:character():model():pending_battle():attacker(), eastern_states_factions) or char_is_attacker(context:character()) and is_in_state_list(context:character():model():pending_battle():defender(), eastern_states_factions) and context:character():has_region() and (context:character():region():name() == "rom_parthia_astauene" or context:character():region():name() == "rom_parthia_hyrcania" or context:character():region():name() == "rom_parthia_parthia" or context:character():region():name() == "rom_parthia_traxiane") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterPostBattleEnslave[#events.CharacterPostBattleEnslave+1] =
function (context)
	if r2_sp_anc_egyptian_eastern_slave_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_eastern_slave", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_goldsmith ]]--

function r2_sp_anc_egyptian_goldsmith_impl (context)
		return char_is_general(context:character()) and char_in_owned_region(context:character()) and (context:character():region():building_exists("rom_HELLENIC_city_minor_gold_2") or context:character():region():building_exists("greek_gold_2")) and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_egyptian_goldsmith_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_goldsmith", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_greek_veteran ]]--

function r2_sp_anc_egyptian_greek_veteran_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_egyptian" and context:character():won_battle() and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_egyptian_greek_veteran_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_greek_veteran", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_harpist ]]--

function r2_sp_anc_egyptian_harpist_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():name() == "rom_ptolemaics" and not context:character():won_battle() and context:character():model():turn_number() >= 75 and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_egyptian_harpist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_harpist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_amulet_ankh ]]--

function r2_sp_anc_egyptian_item_amulet_ankh_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_Horus_3") or context:character():region():building_exists("greek_religious_egypt_horus_3")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_item_amulet_ankh_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_amulet_ankh", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_amulet_phallic ]]--

function r2_sp_anc_egyptian_item_amulet_phallic_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_Isis_3") or context:character():region():building_exists("greek_religious_egypt_isis_3")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_item_amulet_phallic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_amulet_phallic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_amulet_scarab ]]--

function r2_sp_anc_egyptian_item_amulet_scarab_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_1") or context:character():region():building_exists("greek_religious_egypt_1")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_item_amulet_scarab_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_amulet_scarab", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_amulet_serket ]]--

function r2_sp_anc_egyptian_item_amulet_serket_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion") or context:character():character_type("general")) and context:character():faction():name() == "rom_ptolemaics" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_egyptian_item_amulet_serket_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_amulet_serket", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_amulet_udjat ]]--

function r2_sp_anc_egyptian_item_amulet_udjat_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_Horus_2") or context:character():region():building_exists("greek_religious_egypt_horus_2")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_item_amulet_udjat_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_amulet_udjat", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_god_isis ]]--

function r2_sp_anc_egyptian_item_god_isis_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion") or context:character():character_type("general")) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_Isis_4") or context:character():region():building_exists("greek_religious_egypt_isis_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_item_god_isis_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_god_isis", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_grave_servant ]]--

function r2_sp_anc_egyptian_item_grave_servant_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion") or context:character():character_type("general")) and context:character():faction():name() == "rom_ptolemaics" and context:character():faction():has_technology("rom_egypt_military_management_ways_of_horus") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_egyptian_item_grave_servant_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_grave_servant", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_pharaoh_blue_crown ]]--

function r2_sp_anc_egyptian_item_pharaoh_blue_crown_impl (context)
		return context:character():is_faction_leader() and context:character():faction():name() == "rom_ptolemaics" and context:character():model():turn_number() >= 25 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if r2_sp_anc_egyptian_item_pharaoh_blue_crown_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_pharaoh_blue_crown", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_pharaoh_double_crown ]]--

function r2_sp_anc_egyptian_item_pharaoh_double_crown_impl (context)
		return context:character():is_faction_leader() and context:character():faction():name() == "rom_ptolemaics" and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if r2_sp_anc_egyptian_item_pharaoh_double_crown_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_pharaoh_double_crown", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_pharaoh_false_beard ]]--

function r2_sp_anc_egyptian_item_pharaoh_false_beard_impl (context)
		return context:character():is_faction_leader() and context:character():faction():name() == "rom_ptolemaics" and context:character():model():turn_number() >= 75 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if r2_sp_anc_egyptian_item_pharaoh_false_beard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_pharaoh_false_beard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_pharaoh_nemes ]]--

function r2_sp_anc_egyptian_item_pharaoh_nemes_impl (context)
		return context:character():is_faction_leader() and context:character():faction():name() == "rom_ptolemaics" and context:character():model():turn_number() >= 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if r2_sp_anc_egyptian_item_pharaoh_nemes_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_pharaoh_nemes", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_pharaoh_staff ]]--

function r2_sp_anc_egyptian_item_pharaoh_staff_impl (context)
		return context:character():is_faction_leader() and context:character():faction():name() == "rom_ptolemaics" and context:character():model():turn_number() >= 150 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if r2_sp_anc_egyptian_item_pharaoh_staff_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_pharaoh_staff", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_pharaoh_white ]]--

function r2_sp_anc_egyptian_item_pharaoh_white_impl (context)
		return context:character():is_faction_leader() and context:character():faction():name() == "rom_ptolemaics" and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if r2_sp_anc_egyptian_item_pharaoh_white_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_pharaoh_white", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_item_pharaoh_wig ]]--

function r2_sp_anc_egyptian_item_pharaoh_wig_impl (context)
		return context:character():is_faction_leader() and context:character():faction():name() == "rom_ptolemaics" and context:character():model():turn_number() >= 250 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if r2_sp_anc_egyptian_item_pharaoh_wig_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_item_pharaoh_wig", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_jeweller ]]--

function r2_sp_anc_egyptian_jeweller_impl (context)
		return context:character():character_type("general") and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_city_minor_gold_4") or context:character():region():building_exists("greek_gold_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_jeweller_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_jeweller", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_magic_embalmer ]]--

function r2_sp_anc_egyptian_magic_embalmer_impl (context)
		return context:character():character_type("general") and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_temple_complex_5") or context:character():region():building_exists("greek_religious_egypt_ammon_5")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_magic_embalmer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_magic_embalmer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_religion_bastet ]]--

function r2_sp_anc_egyptian_religion_bastet_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion") or context:character():character_type("general")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_egyptian_religion_bastet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_religion_bastet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_religion_horus ]]--

function r2_sp_anc_egyptian_religion_horus_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_Horus_4") or context:character():region():building_exists("greek_religious_egypt_horus_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_religion_horus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_religion_horus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_religion_horus_2 ]]--

function r2_sp_anc_egyptian_religion_horus_2_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_temple_complex_5") or context:character():region():building_exists("greek_religious_egypt_ammon_5")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_religion_horus_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_religion_horus_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_religion_imhotep ]]--

function r2_sp_anc_egyptian_religion_imhotep_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_Imhotep_4") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_religion_imhotep_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_religion_imhotep", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_religion_isis ]]--

function r2_sp_anc_egyptian_religion_isis_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_Isis_4") or context:character():region():building_exists("greek_religious_egypt_isis_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_religion_isis_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_religion_isis", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_religion_osiris ]]--

function r2_sp_anc_egyptian_religion_osiris_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():name() == "rom_ptolemaics" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_ptolemaic_Horus_4") or context:character():region():building_exists("greek_religious_egypt_horus_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_egyptian_religion_osiris_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_religion_osiris", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_religion_set ]]--

function r2_sp_anc_egyptian_religion_set_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():won_battle() and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_egyptian_religion_set_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_religion_set", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_scrollmaker ]]--

function r2_sp_anc_egyptian_scrollmaker_impl (context)
		return context:character():is_faction_leader() and context:character():faction():name() == "rom_ptolemaics" and context:character():faction():has_technology("rom_egypt_civil_economy_annual_survey") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_egyptian_scrollmaker_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_scrollmaker", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_egyptian_wrestler ]]--

function r2_sp_anc_egyptian_wrestler_impl (context)
		return context:character():character_type("champion") and context:character():faction():name() == "rom_ptolemaics" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_egyptian_wrestler_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_egyptian_wrestler", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_garamantian_bodyguard ]]--

function r2_sp_anc_garamantian_bodyguard_impl (context)
		return context:character():character_type("dignitary") and context:character():has_region() and (context:character():region():name() == "pun_tripolitana_turris_tamalleni" or context:character():region():name() == "pun_tripolitana_thenteos" or context:character():region():name() == "rom_phazania_tidamensi" or context:character():region():name() == "rom_phazania_zinchecra") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_garamantian_bodyguard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_garamantian_bodyguard", 5,  context)
		end
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_garamantian_bodyguard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_gaul_briton_religion_teutatis ]]--

function r2_sp_anc_gaul_briton_religion_teutatis_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_religious_celtic_Tuotatis_4") or context:character():region():building_exists("barb_religious_briton_toutatis_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_gaul_briton_religion_teutatis_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_gaul_briton_religion_teutatis", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_gaul_religion_abnoba ]]--

function r2_sp_anc_gaul_religion_abnoba_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_gaul" and context:character():has_region() and (context:character():region():name() == "rom_suebia_lusatia" or context:character():region():name() == "gaul_silva_nigra_uburzis") and context:character():faction():has_technology("rom_gaul_military_navy_improved_ship_building") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_gaul_religion_abnoba_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_gaul_religion_abnoba", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_gaul_religion_brigantia ]]--

function r2_sp_anc_gaul_religion_brigantia_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_british" and context:character():has_region() and context:character():region():name() == "rom_britannia_brigantia" and context:character():model():turn_number() > 10 and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_gaul_religion_brigantia_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_gaul_religion_brigantia", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_gaul_religion_druid ]]--

function r2_sp_anc_gaul_religion_druid_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british" or context:character():faction():subculture() == "sc_rom_celtic") and (context:character():faction():has_technology("rom_briton_civil_druidism_knowledge_of_the_oak") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_1_knowldege_of_the_oak") or context:character():faction():has_technology("rom_gaul_civil_druidism_knowledge_of_the_oak")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_gaul_religion_druid_impl(context) then
		return true
	end
	return false
end

--[[ r2_sp_anc_gaul_religion_epona ]]--

function r2_sp_anc_gaul_religion_epona_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_celtic") and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_religious_celtic_Epona_4") or context:character():region():building_exists("barb_religious_briton_epona_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_gaul_religion_epona_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_gaul_religion_epona", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_gaul_religion_esus ]]--

function r2_sp_anc_gaul_religion_esus_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and (context:character():faction():has_technology("rom_briton_civil_druidism_knowledge_of_the_oak") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_1_knowldege_of_the_oak") or context:character():faction():has_technology("rom_gaul_civil_druidism_knowledge_of_the_oak")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_gaul_religion_esus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_gaul_religion_esus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_gaul_religion_moulinex ]]--

function r2_sp_anc_gaul_religion_moulinex_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_british") and context:character():has_trait("r2_sp_trait_all_mad") and (context:character():faction():has_technology("rom_briton_civil_druidism_temple_of_the_oak") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_2_temple_of_the_oak") or context:character():faction():has_technology("rom_gaul_civil_druidism_temple_of_the_oak")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_gaul_religion_moulinex_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_gaul_religion_moulinex", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_gaul_religion_rosmerta ]]--

function r2_sp_anc_gaul_religion_rosmerta_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_gaul" or context:character():faction():subculture() == "sc_rom_celtic") and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_religious_celtic_Rosmerta_4") or context:character():region():building_exists("barb_religious_briton_rosmerta_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_gaul_religion_rosmerta_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_gaul_religion_rosmerta", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_german_army_hero ]]--

function r2_sp_anc_german_army_hero_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_germanic" and context:character():fought_in_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_german_army_hero_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_german_army_hero", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_german_army_master_axe ]]--

function r2_sp_anc_german_army_master_axe_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_germanic" and context:character():fought_in_battle() and context:character():won_battle() and context:character():faction():has_technology("rom_german_military_war_exercises_servants_of_the_elite") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_german_army_master_axe_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_german_army_master_axe", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_german_item_god_donar ]]--

function r2_sp_anc_german_item_god_donar_impl (context)
		return context:character():character_type("champion") and context:character():faction():subculture() == "sc_rom_germanic" and context:character():faction():has_technology("rom_german_military_war_exercises_battle_fury") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_german_item_god_donar_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_german_item_god_donar", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_german_item_god_woden ]]--

function r2_sp_anc_german_item_god_woden_impl (context)
		return context:character():character_type("champion") and context:character():faction():subculture() == "sc_rom_germanic" and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_religious_germanic_Wodanaz_2") or context:character():region():building_exists("barb_religious_german_wodanaz_2")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_german_item_god_woden_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_german_item_god_woden", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_german_lake_benacus_survivor ]]--

function r2_sp_anc_german_lake_benacus_survivor_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():faction():subculture() == "sc_rom_germanic" and context:character():won_battle() and string.find(context:character():region():name(), "emp_cisalpina_")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_german_lake_benacus_survivor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_german_lake_benacus_survivor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_german_religion_donar ]]--

function r2_sp_anc_german_religion_donar_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_germanic" and context:character():fought_in_battle() and context:character():faction():has_technology("rom_german_military_war_exercises_battle_fury") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_german_religion_donar_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_german_religion_donar", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_german_religion_woden ]]--

function r2_sp_anc_german_religion_woden_impl (context)
		return context:character():character_type("general") and context:character():faction():subculture() == "sc_rom_germanic" and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_religious_germanic_Wodanaz_4") or context:character():region():building_exists("barb_religious_german_wodanaz_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_german_religion_woden_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_german_religion_woden", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_goth_naissus_survivor ]]--

function r2_sp_anc_goth_naissus_survivor_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():faction():name() == "3c_gothi" and context:character():won_battle() and context:character():region():name() == "emp_thracia_naissos"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_goth_naissus_survivor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_goth_naissus_survivor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_armour_helmet_1 ]]--

function r2_sp_anc_greek_army_armour_helmet_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():won_battle() and context:character():fought_in_battle() and context:character():has_region() and context:character():region():name() == "rom_hellas_peloponnesos" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_army_armour_helmet_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_armour_helmet_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_armour_helmet_2 ]]--

function r2_sp_anc_greek_army_armour_helmet_2_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and not context:character():faction():name() == "rom_sparta" and context:character():won_battle() and context:character():fought_in_battle() and context:character():has_region() and context:character():region():name() == "rom_hellas_peloponnesos" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_army_armour_helmet_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_armour_helmet_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_armour_helmet_3 ]]--

function r2_sp_anc_greek_army_armour_helmet_3_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():has_technology("rom_greek_military_management_organised_supply") or context:character():faction():has_technology("rom_pontus_military_management_organised_supply") or context:character():faction():has_technology("rom_seleucid_military_management_organised_supply") or context:character():faction():has_technology("rom_carthage_military_management_organised_supply") or context:character():faction():has_technology("rom_baktria_military_management_organised_supply")) and context:character():has_region() and context:character():faction():at_war() and (context:character():region():name() == "rom_thracia_thracia" or context:character():region():name() == "rom_thracia_moesia" or context:character():region():name() == "rom_thracia_dardania" or context:character():region():name() == "rom_thracia_byzantion") and not context:character():has_ancillary("r2_sp_anc_greek_army_armour_helmet_4") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_army_armour_helmet_3_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_armour_helmet_3", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_armour_helmet_4 ]]--

function r2_sp_anc_greek_army_armour_helmet_4_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():has_technology("rom_greek_military_management_organised_supply") or context:character():faction():has_technology("rom_pontus_military_management_organised_supply") or context:character():faction():has_technology("rom_seleucid_military_management_organised_supply") or context:character():faction():has_technology("rom_carthage_military_management_organised_supply") or context:character():faction():has_technology("rom_baktria_military_management_organised_supply")) and context:character():has_region() and context:character():faction():at_war() and context:character():region():name() == "rom_asia_phrygia" and not context:character():has_ancillary("r2_sp_anc_greek_army_armour_helmet_3") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_army_armour_helmet_4_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_armour_helmet_4", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_baggage_slave ]]--

function r2_sp_anc_greek_army_baggage_slave_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_greek_army_baggage_slave_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_baggage_slave", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_bodyguard ]]--

function r2_sp_anc_greek_army_bodyguard_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_greek_army_bodyguard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_bodyguard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_hero_companion ]]--

function r2_sp_anc_greek_army_hero_companion_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_greek_army_hero_companion_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_hero_companion", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_hero_hoplite ]]--

function r2_sp_anc_greek_army_hero_hoplite_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_army_hero_hoplite_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_hero_hoplite", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_master_hoplite ]]--

function r2_sp_anc_greek_army_master_hoplite_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():won_battle() and context:character():battles_fought() >= 10 and context:character():battles_won() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_army_master_hoplite_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_master_hoplite", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_master_slinger_rhodes ]]--

function r2_sp_anc_greek_army_master_slinger_rhodes_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic"and context:character():won_battle() and context:character():battles_fought() >= 10 and context:character():battles_won() >= 10 and context:character():has_region() and context:character():region():name() == "rom_asia_rhodes" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_army_master_slinger_rhodes_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_master_slinger_rhodes", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_shield_1 ]]--

function r2_sp_anc_greek_army_shield_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():faction():at_war() and (context:character():faction():has_technology("rom_greek_military_tactics_tactical_drills") or context:character():faction():has_technology("rom_gaul_military_war_exercises_infantry_drills")) and not context:character():has_ancillary("r2_sp_anc_greek_army_shield_2") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_army_shield_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_shield_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_shield_2 ]]--

function r2_sp_anc_greek_army_shield_2_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():faction():at_war() and (context:character():faction():has_technology("rom_greek_military_tactics_tactical_flexibility") or context:character():faction():has_technology("rom_gaul_military_war_exercises_infantry_drills")) and not context:character():has_ancillary("r2_sp_anc_greek_army_shield_1") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_army_shield_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_shield_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_shield_thrower ]]--

function r2_sp_anc_greek_army_shield_thrower_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and not context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_army_shield_thrower_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_shield_thrower", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_spear_1 ]]--

function r2_sp_anc_greek_army_spear_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():faction():at_war() and (context:character():faction():has_technology("rom_greek_military_management_training_reforms") or context:character():faction():has_technology("rom_gaul_military_war_exercises_infantry_drills")) and not context:character():has_ancillary("r2_sp_anc_greek_army_spear_2") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_army_spear_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_spear_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_spear_2 ]]--

function r2_sp_anc_greek_army_spear_2_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():faction():at_war() and (context:character():faction():has_technology("rom_greek_military_management_training_reforms") or context:character():faction():has_technology("rom_gaul_military_war_exercises_infantry_drills")) and not context:character():has_ancillary("r2_sp_anc_greek_army_spear_1") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_army_spear_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_spear_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_sword_1 ]]--

function r2_sp_anc_greek_army_sword_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():faction():at_war() and (context:character():faction():has_technology("rom_greek_military_management_professional_soldiery") or context:character():faction():has_technology("rom_gaul_military_war_exercises_warrior_aristocracy")) and not context:character():has_ancillary("r2_sp_anc_greek_army_sword_2") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_army_sword_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_sword_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_sword_2 ]]--

function r2_sp_anc_greek_army_sword_2_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():faction():at_war() and (context:character():faction():has_technology("rom_greek_military_management_professional_soldiery") or context:character():faction():has_technology("rom_gaul_military_war_exercises_warrior_aristocracy")) and not context:character():has_ancillary("r2_sp_anc_greek_army_sword_1") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_army_sword_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_sword_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_trumpet ]]--

function r2_sp_anc_greek_army_trumpet_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():faction():at_war() and (context:character():faction():has_technology("rom_greek_military_tactics_advanced_cavalry_tactics") or context:character():faction():has_technology("rom_gaul_military_war_exercises_cavalry_tactics")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_army_trumpet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_trumpet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_army_young_hoplite ]]--

function r2_sp_anc_greek_army_young_hoplite_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_greek_army_young_hoplite_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_army_young_hoplite", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_arts_actor ]]--

function r2_sp_anc_greek_arts_actor_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_syracuse" or context:character():faction():name() == "pun_syracuse") and (context:character():region():building_exists("rom_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("pun_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("greek_religious_zeus_5_syracuse") or context:character():region():building_exists("greek_religious_zeus_5_syracuse_pun")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_arts_actor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_arts_actor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_arts_actor_chorus ]]--

function r2_sp_anc_greek_arts_actor_chorus_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_syracuse" or context:character():faction():name() == "pun_syracuse") and (context:character():region():building_exists("rom_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("pun_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("greek_religious_zeus_5_syracuse") or context:character():region():building_exists("greek_religious_zeus_5_syracuse_pun")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_arts_actor_chorus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_arts_actor_chorus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_arts_poet_epic ]]--

function r2_sp_anc_greek_arts_poet_epic_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():won_battle() and context:character():battles_fought() >= 10 and context:character():battles_won() >= 10 and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_arts_poet_epic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_arts_poet_epic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_boxer_bodyguard ]]--

function r2_sp_anc_greek_boxer_bodyguard_impl (context)
		return context:character():character_type("dignitary") and context:character():faction():culture() == "rom_Hellenistic" and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_greek_boxer_bodyguard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_boxer_bodyguard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_corrupt_coin_forger ]]--

function r2_sp_anc_greek_corrupt_coin_forger_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():faction():has_technology("rom_greek_civil_economy_state_banking") and context:character():has_trait("r2_sp_trait_all_agent_deployed_foreign_corrupt") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_corrupt_coin_forger_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_corrupt_coin_forger", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_corrupt_election_rigger ]]--

function r2_sp_anc_greek_corrupt_election_rigger_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():faction():has_technology("rom_greek_civil_economy_legal_documentation") and context:character():has_trait("r2_sp_trait_all_agent_deployed_foreign_corrupt") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_corrupt_election_rigger_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_corrupt_election_rigger", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_delphic_interpreter ]]--

function r2_sp_anc_greek_delphic_interpreter_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():faction():name() == "rom_athens" and context:character():has_region() and context:character():region():name() == "rom_hellas_attiki" and context:character():region():building_exists("rom_HELLENIC_temple_Oracle_of_Dodona_5") and context:character():model():turn_number() >= 25 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_delphic_interpreter_impl(context) then
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_eastern_army_fugitive_general ]]--

function r2_sp_anc_greek_eastern_army_fugitive_general_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and not context:character():faction():name() == "rom_carthage" and not context:character():forename("names_name_names_punicHannibal") and context:character():forename("names_name_names_punicBarca") and context:character():model():turn_number() >= 80 and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_greek_eastern_army_fugitive_general_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_eastern_army_fugitive_general", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_eastern_drug_book ]]--

function r2_sp_anc_greek_eastern_drug_book_impl (context)
		return (char_is_general_with_army(context:character()) or context:character():is_faction_leader()) and context:character():faction():culture() == "rom_Hellenistic" and not context:character():faction():subculture() == "sc_rom_pontic" and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_greek_eastern_drug_book_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_eastern_drug_book", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_eastern_religion_cybele ]]--

function r2_sp_anc_greek_eastern_religion_cybele_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():has_region() and context:character():region():name() == "rom_asia_phrygia" and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_greek_eastern_religion_cybele_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_eastern_religion_cybele", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_eastern_religion_moon_god ]]--

function r2_sp_anc_greek_eastern_religion_moon_god_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_pontic" and context:character():faction():has_technology("rom_pontus_civil_construction_temple_design") and context:character():has_region() and (context:character():region():name() == "rom_bithynia_et_pontus_paphlagonia" or context:character():region():name() == "rom_bithynia_et_pontus_pontos" or context:character():region():name() == "rom_bithynia_et_pontus_riza") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_eastern_religion_moon_god_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_eastern_religion_moon_god", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_eastern_religion_sun_god ]]--

function r2_sp_anc_greek_eastern_religion_sun_god_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_pontic" and context:character():faction():has_technology("rom_pontus_civil_construction_temple_design") and context:character():has_region() and (context:character():region():name() == "rom_bithynia_et_pontus_paphlagonia" or context:character():region():name() == "rom_bithynia_et_pontus_pontos" or context:character():region():name() == "rom_bithynia_et_pontus_riza") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_eastern_religion_sun_god_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_eastern_religion_sun_god", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_fish_loony ]]--

function r2_sp_anc_greek_fish_loony_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_athens" and context:character():has_region() and context:character():region():name() == "rom_hellas_attiki" and (context:character():region():building_exists("rom_HELLENIC_port_trade_4") or context:character():region():building_exists("greek_port_trade_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_fish_loony_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_fish_loony", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_games_boxer ]]--

function r2_sp_anc_greek_games_boxer_impl (context)
		return context:character():character_type("dignitary") and context:character():faction():name() == "rom_athens" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_agora_entertainment_4") or context:character():region():building_exists("greek_city_centre_theatre_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_games_boxer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_games_boxer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_gym_instructor ]]--

function r2_sp_anc_greek_gym_instructor_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_baktria_military_tactics_gymnasia") or context:character():faction():has_technology("rom_egypt_military_tactics_gymnasia") or context:character():faction():has_technology("rom_pontus_military_tactics_gymnasia") or context:character():faction():has_technology("rom_seleucid_military_tactics_gymnasia")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_gym_instructor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_gym_instructor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_harpist ]]--

function r2_sp_anc_greek_harpist_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():model():turn_number() >= 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_harpist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_harpist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_herm_carver ]]--

function r2_sp_anc_greek_herm_carver_impl (context)
		return context:character():character_type("general") and context:character():faction():culture() == "rom_Hellenistic" and context:character():faction():has_technology("rom_greek_engineering_construction_advanced_construction_techniques") and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_herm_carver_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_herm_carver", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_honest_clerk ]]--

function r2_sp_anc_greek_honest_clerk_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():faction():has_technology("rom_greek_civil_economy_legal_documentation") and not context:character():has_trait("r2_sp_trait_all_agent_deployed_foreign_corrupt") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_honest_clerk_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_honest_clerk", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_honest_coin_tester ]]--

function r2_sp_anc_greek_honest_coin_tester_impl (context)
		return context:character():character_type("general") and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_greek_civil_economy_state_banking") or context:character():faction():has_technology("rom_pontus_civil_economy_state_banking") or context:character():faction():has_technology("rom_pontus_civil_philosophy_state_banking")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_honest_coin_tester_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_honest_coin_tester", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_honest_legislator ]]--

function r2_sp_anc_greek_honest_legislator_impl (context)
		return context:character():character_type("general") and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_greek_civil_economy_consensual_contracts") or context:character():faction():has_technology("rom_egypt_civil_economy_consensual_contracts") or context:character():faction():has_technology("rom_pontus_civil_economy_consensual_contracts") or context:character():faction():has_technology("rom_pontus_civil_philosophy_consensual_contracts")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_honest_legislator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_honest_legislator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_boots ]]--

function r2_sp_anc_greek_item_boots_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():faction():at_war() and (context:character():faction():has_technology("rom_greek_military_management_professional_soldiery") or context:character():faction():has_technology("rom_gaul_military_war_exercises_warrior_aristocracy")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_item_boots_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_boots", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_boxing_glove ]]--

function r2_sp_anc_greek_item_boxing_glove_impl (context)
		return context:character():character_type("champion") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_greek_item_boxing_glove_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_boxing_glove", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_curse_tablet ]]--

function r2_sp_anc_greek_item_curse_tablet_impl (context)
		return context:character():character_type("spy") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_greek_item_curse_tablet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_curse_tablet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_drinking_horn_sparta ]]--

function r2_sp_anc_greek_item_drinking_horn_sparta_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("spy")) and context:character():faction():name() == "rom_sparta" and context:character():has_region() and context:character():region():name() == "rom_hellas_peloponnesos" and context:character():model():turn_number() >= 75 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_item_drinking_horn_sparta_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_drinking_horn_sparta", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_drinking_horn_thrace ]]--

function r2_sp_anc_greek_item_drinking_horn_thrace_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():won_battle() and context:character():has_region() and (context:character():region():name() == "rom_thracia_thracia" or context:character():region():name() == "rom_thracia_moesia" or context:character():region():name() == "rom_thracia_dardania" or context:character():region():name() == "rom_thracia_byzantion") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_item_drinking_horn_thrace_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_drinking_horn_thrace", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_god_ares ]]--

function r2_sp_anc_greek_item_god_ares_impl (context)
		return context:character():character_type("champion") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:attribute() == "zeal" and context:ability() == "hinder_agent" and context:mission_result_critial_success() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_greek_item_god_ares_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_god_ares", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_god_ares_2 ]]--

function r2_sp_anc_greek_item_god_ares_2_impl (context)
		return context:character():character_type("champion") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_greek_item_god_ares_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_god_ares", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_god_dionysus ]]--

function r2_sp_anc_greek_item_god_dionysus_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():has_trait("r2_sp_trait_civilized_drink") and (context:character():faction():has_technology("rom_greek_engineering_construction_temple_design") or context:character():faction():has_technology("rom_thracian_civil_tribal_council_hellenisation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_item_god_dionysus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_god_dionysus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_god_hephaestus ]]--

function r2_sp_anc_greek_item_god_hephaestus_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():won_battle() and context:character():battles_fought() >= 10 and context:character():battles_won() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_item_god_hephaestus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_god_hephaestus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_graven_image ]]--

function r2_sp_anc_greek_item_graven_image_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and (context:character():faction():has_technology("rom_greek_engineering_construction_advanced_construction_techniques") or context:character():faction():has_technology("rom_gaul_civil_tribal_council_craft_specialisation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_item_graven_image_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_graven_image", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_parasol ]]--

function r2_sp_anc_greek_item_parasol_impl (context)
		return context:character():character_type("general") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():model():turn_number() >= 75 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_item_parasol_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_parasol", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_poison_hemlock_1 ]]--

function r2_sp_anc_greek_item_poison_hemlock_1_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:character():faction():name() == "rom_seleucid" or context:character():faction():name() == "rom_ptolemaics" or context:character():faction():name() == "rom_macedon" or context:character():faction():name() == "rom_pontus") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_greek_item_poison_hemlock_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_poison_hemlock_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_sandals ]]--

function r2_sp_anc_greek_item_sandals_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("spy")) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_item_sandals_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_sandals", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_sunhat_1 ]]--

function r2_sp_anc_greek_item_sunhat_1_impl (context)
		return context:character():character_type("general") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_item_sunhat_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_sunhat_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_sunhat_2 ]]--

function r2_sp_anc_greek_item_sunhat_2_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("spy")) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():model():turn_number() >= 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_item_sunhat_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_sunhat_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_sword_alexander ]]--

function r2_sp_anc_greek_item_sword_alexander_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_baktria_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_egypt_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_pontus_civil_philosophy_cult_of_alexander") or context:character():faction():has_technology("rom_seleucid_civil_philosophy_cult_of_alexander")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_item_sword_alexander_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_sword_alexander", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_wine_cup ]]--

function r2_sp_anc_greek_item_wine_cup_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():has_trait("r2_sp_trait_civilized_drink") and context:character():model():turn_number() >= 150 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_item_wine_cup_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_wine_cup", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_item_wine_jar ]]--

function r2_sp_anc_greek_item_wine_jar_impl (context)
		return char_is_general(context:character())and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():has_trait("r2_sp_trait_civilized_drink") and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_item_wine_jar_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_item_wine_jar", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_magic_oracle ]]--

function r2_sp_anc_greek_magic_oracle_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():faction():name() == "rom_epirus" and context:character():has_region() and context:character():region():name() == "rom_hellas_attiki" and context:character():region():building_exists("rom_HELLENIC_temple_Oracle_of_Dodona_5") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_magic_oracle_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_magic_oracle", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_money_changer ]]--

function r2_sp_anc_greek_money_changer_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_egypt_civil_economy_public_auction") or context:character():faction():has_technology("rom_greek_civil_economy_public_auction") or context:character():faction():has_technology("rom_pontus_civil_economy_public_auction")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_money_changer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_money_changer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_mysteries_adept ]]--

function r2_sp_anc_greek_mysteries_adept_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_athens" and context:character():has_region() and context:character():region():name() == "rom_hellas_attiki" and (context:character():region():building_exists("rom_HELLENIC_temple_Athene_4") or context:character():region():building_exists("greek_religious_athena_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_mysteries_adept_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_mysteries_adept", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_mysteries_initiate_1 ]]--

function r2_sp_anc_greek_mysteries_initiate_1_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_athens" and context:character():has_region() and context:character():region():name() == "rom_hellas_attiki" and (context:character():region():building_exists("rom_HELLENIC_temple_Athene_2") or context:character():region():building_exists("greek_religious_athena_2")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_mysteries_initiate_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_mysteries_initiate_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_mysteries_initiate_2 ]]--

function r2_sp_anc_greek_mysteries_initiate_2_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_athens" and context:character():has_region() and context:character():region():name() == "rom_hellas_attiki" and (context:character():region():building_exists("rom_HELLENIC_temple_Athene_3") or context:character():region():building_exists("greek_religious_athena_3")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_mysteries_initiate_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_mysteries_initiate_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_mysteries_temple_leader ]]--

function r2_sp_anc_greek_mysteries_temple_leader_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_athens" and context:character():has_region() and context:character():region():name() == "rom_hellas_attiki" and (context:character():region():building_exists("rom_HELLENIC_temple_Acropolis_5") or context:character():region():building_exists("greek_religious_athena_5")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_mysteries_temple_leader_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_mysteries_temple_leader", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_mysteries_virgin_athena ]]--

function r2_sp_anc_greek_mysteries_virgin_athena_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_athens" and context:character():has_region() and context:character():region():name() == "rom_hellas_attiki" and (context:character():region():building_exists("rom_HELLENIC_temple_Athene_4") or context:character():region():building_exists("greek_religious_athena_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_mysteries_virgin_athena_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_mysteries_virgin_athena", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_philosopher_teacher ]]--

function r2_sp_anc_greek_philosopher_teacher_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():faction():has_technology("rom_greek_civil_philosophy_philosophers") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_philosopher_teacher_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_philosopher_teacher", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_producer_1 ]]--

function r2_sp_anc_greek_producer_1_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_syracuse" or context:character():faction():name() == "pun_syracuse") and (context:character():region():building_exists("rom_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("pun_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("greek_religious_zeus_5_syracuse") or context:character():region():building_exists("greek_religious_zeus_5_syracuse_pun")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_producer_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_producer_1", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_producer_2 ]]--

function r2_sp_anc_greek_producer_2_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_syracuse" or context:character():faction():name() == "pun_syracuse") and (context:character():region():building_exists("rom_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("pun_HELLENIC_agora_Syracuse_5") or context:character():region():building_exists("greek_religious_zeus_5_syracuse") or context:character():region():building_exists("greek_religious_zeus_5_syracuse_pun")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_producer_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_producer_2", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_racist_advisor ]]--

function r2_sp_anc_greek_racist_advisor_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_athens" and context:character():faction():has_technology("rom_greek_civil_economy_set_grain_prices") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_racist_advisor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_racist_advisor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_aphrodite ]]--

function r2_sp_anc_greek_religion_aphrodite_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_greek" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_1") or context:character():region():building_exists("greek_religious_1")) and context:character():model():turn_number() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_religion_aphrodite_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_aphrodite", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_ares ]]--

function r2_sp_anc_greek_religion_ares_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and (context:character():faction():has_technology("rom_pontus_military_management_advanced_chariot_training") or context:character():faction():has_technology("rom_seleucid_military_management_advanced_chariot_training") or context:character():faction():has_technology("rom_baktria_military_management_advanced_chariot_training") or context:character():faction():has_technology("rom_gaul_military_war_exercises_cavalry_tactics")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_religion_ares_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_ares", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_artemis ]]--

function r2_sp_anc_greek_religion_artemis_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_greek_civil_economy_007_perennial_irrigation") or context:character():faction():has_technology("rom_seleucid_civil_economy_004_perennial_irrigation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_religion_artemis_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_artemis", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_asklepios ]]--

function r2_sp_anc_greek_religion_asklepios_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:character():faction():name() == "rom_seleucid" or context:character():faction():name() == "rom_ptolemaics" or context:character():faction():name() == "rom_macedon" or context:character():faction():name() == "rom_pontus") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_greek_religion_asklepios_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_asklepios", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_athena ]]--

function r2_sp_anc_greek_religion_athena_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_athens" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_Athene_3") or context:character():region():building_exists("greek_religious_athena_3")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_religion_athena_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_athena", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_demeter ]]--

function r2_sp_anc_greek_religion_demeter_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_greek_civil_economy_007_perennial_irrigation") or context:character():faction():has_technology("rom_seleucid_civil_economy_004_perennial_irrigation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_greek_religion_demeter_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_demeter", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_dionysus ]]--

function r2_sp_anc_greek_religion_dionysus_impl (context)
		return char_is_general(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():has_trait("r2_sp_trait_civilized_drink") and context:character():model():turn_number() >= 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_religion_dionysus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_dionysus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_hephaestus ]]--

function r2_sp_anc_greek_religion_hephaestus_impl (context)
		return context:character():character_type("champion") and context:character():faction():culture() == "rom_Hellenistic" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_greek_religion_hephaestus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_hephaestus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_hephaestus_2 ]]--

function r2_sp_anc_greek_religion_hephaestus_2_impl (context)
		return context:character():character_type("champion") and context:character():faction():culture() == "rom_Hellenistic" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_greek_religion_hephaestus_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_hephaestus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_hercules ]]--

function r2_sp_anc_greek_religion_hercules_impl (context)
		return context:character():character_type("champion") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_greek_religion_hercules_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_hercules", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_hercules_2 ]]--

function r2_sp_anc_greek_religion_hercules_2_impl (context)
		return context:character():character_type("champion") and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_greek_religion_hercules_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_hercules", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_hermes_1 ]]--

function r2_sp_anc_greek_religion_hermes_1_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():has_region() and context:character():region():building_exists("rom_HELLENIC_temple_Hermes_3") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_religion_hermes_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_hermes_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_hermes_2 ]]--

function r2_sp_anc_greek_religion_hermes_2_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():has_region() and context:character():region():building_exists("rom_HELLENIC_temple_Hermes_4") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_religion_hermes_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_hermes_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_nike ]]--

function r2_sp_anc_greek_religion_nike_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic"  and context:character():won_battle() and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_religion_nike_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_nike", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_poseidon ]]--

function r2_sp_anc_greek_religion_poseidon_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and context:character():turns_at_sea() >= 10 and context:character():faction():culture() == "rom_Hellenistic" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_greek_religion_poseidon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_poseidon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_religion_zeus ]]--

function r2_sp_anc_greek_religion_zeus_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_temple_Zeus_4") or context:character():region():building_exists("greek_religious_zeus_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_greek_religion_zeus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_religion_zeus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_shieldmaker ]]--

function r2_sp_anc_greek_shieldmaker_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "sc_rom_illyrian" or context:character():faction():subculture() == "sc_rom_greek" or context:character():faction():subculture() == "sc_rom_daco_thracian") and context:character():has_region() and context:character():region():name() == "rom_hellas_attiki" and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_shieldmaker_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_shieldmaker", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_greek_sycophant ]]--

function r2_sp_anc_greek_sycophant_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and context:character():has_region() and (context:character():region():building_exists("rom_HELLENIC_port_trade_4") or context:character():region():building_exists("rom_HELLENIC_agora_trade_4") or context:character():region():building_exists("greek_port_trade_4") or context:character():region():building_exists("greek_town_trade_4")) and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_greek_sycophant_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_greek_sycophant", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_iberian_army_sword ]]--

function r2_sp_anc_iberian_army_sword_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("general")) and context:character():has_region() and (context:character():region():name() == "rom_cartaginensis_celtiberia" or context:character():region():name() == "rom_cartaginensis_edetania" or context:character():region():name() == "rom_cartaginensis_bastetania" or context:character():region():name() == "rom_cartaginensis_baleareis" or context:character():region():name() == "pun_hispania_citerior_cissis" or context:character():region():name() == "pun_hispania_citerior_emporiae" or context:character():region():name() == "pun_hispania_citerior_ilerda" or context:character():region():name() == "pun_hispania_citerior_salduba" or context:character():region():name() == "pun_hispania_ulterior_carthago_nova" or context:character():region():name() == "pun_hispania_ulterior_ibossim" or context:character():region():name() == "pun_hispania_ulterior_ilici" or context:character():region():name() == "pun_hispania_ulterior_saguntum" or context:character():region():name() == "pun_turdetania_gades" or context:character():region():name() == "pun_turdetania_kartuba" or context:character():region():name() == "pun_lusitania_ebora" or context:character():region():name() == "pun_lusitania_helmantica" or context:character():region():name() == "pun_lusitania_olisipo" or context:character():region():name() == "pun_celtiberia_libisosa" or context:character():region():name() == "pun_celtiberia_numantia" or context:character():region():name() == "pun_celtiberia_toletum"  or context:character():region():name() == "pun_gallaecia_asturica" or context:character():region():name() == "pun_gallaecia_lugos" or context:character():region():name() == "pun_gallaecia_pallantia" or context:character():region():name() == "pun_gallaecia_portus_amanum") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_iberian_army_sword_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_iberian_army_sword", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_non_greek_slave_greek ]]--

function r2_sp_anc_non_greek_slave_greek_impl (context)
		return char_is_general(context:character()) and not context:character():faction():culture() == "rom_Hellenistic" and context:character():has_region() and (context:character():region():building_exists("rom_EASTERN_city_slot_slave_3") or context:character():region():building_exists("rom_BARBARIAN_commons_slave_3") or context:character():region():building_exists("rom_ROMAN_forum_slave_3") or context:character():region():building_exists("east_city_centre_slave_3") or context:character():region():building_exists("barb_commons_slave_3") or context:character():region():building_exists("rome_city_centre_slave_3") or context:character():region():building_exists("barb_commons_nomad_slave_3")) and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_non_greek_slave_greek_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_non_greek_slave_greek", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_non_roman_judean_rebel ]]--

function r2_sp_anc_non_roman_judean_rebel_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and not (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and string.find(context:character():region():name(), "emp_judea_") and context:character():model():turn_number() >= 10
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_non_roman_judean_rebel_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_non_roman_judean_rebel", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_pontic_antidotes ]]--

function r2_sp_anc_pontic_antidotes_impl (context)
		return (char_is_general_with_army(context:character()) or context:character():is_faction_leader()) and context:character():faction():subculture() == "sc_rom_pontic" and context:character():has_region() and (context:character():region():name() == "rom_bithynia_et_pontus_paphlagonia" or context:character():region():name() == "rom_bithynia_et_pontus_pontos" or context:character():region():name() == "rom_bithynia_et_pontus_riza") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_pontic_antidotes_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_pontic_antidotes", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_african_slave ]]--

function r2_sp_anc_punic_african_slave_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():won_battle() and (context:pending_battle():attacker():faction():subculture() == "sc_rom_carthaginian" or context:pending_battle():defender():faction():subculture() == "sc_rom_carthaginian") and context:character():has_region() and (context:character():region():name() == "rom_mauretania_atlas" or context:character():region():name() == "rom_mauretania_gaetulia" or context:character():region():name() == "rom_mauretania_numidia" or context:character():region():name() == "rom_mauretania_tingitana") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_punic_african_slave_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_african_slave", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_african_spy ]]--

function r2_sp_anc_punic_african_spy_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():name() == "rom_carthage" and context:character():has_region() and context:character():region():name() == "rom_libue_cyrenaica" and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_african_spy_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_african_spy", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_architect ]]--

function r2_sp_anc_punic_architect_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:character():faction():has_technology("pun_carthage_civil_improvements_monumental_architecture") or context:character():faction():has_technology("rom_carthage_engineering_construction_monumental_architecture")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_architect_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_architect", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_army_barbarian_guide ]]--

function r2_sp_anc_punic_army_barbarian_guide_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():at_war() and context:character():has_region() and (context:character():region():name() == "rom_provincia_narbonensis" or context:character():region():name() == "rom_provincia_transalpina" or context:character():region():name() == "rom_aquitania_aquitania" or context:character():region():name() == "rom_aquitania_gergovia" or context:character():region():name() == "rom_aquitania_pictavis" or context:character():region():name() == "rom_sea_sinus_aquitanus" or context:character():region():name() == "rom_tarraconensis_tarraconensis" or context:character():region():name() == "rom_cartaginensis_baleareis" or context:character():region():name() == "rom_cartaginensis_bastetania" or context:character():region():name() == "rom_cartaginensis_celtiberia" or context:character():region():name() == "rom_cartaginensis_edetania" or context:character():region():name() == "rom_belgica_arduenna_silva" or context:character():region():name() == "rom_belgica_silva_carbonaria" or context:character():region():name() == "rom_britannia_brigantia" or context:character():region():name() == "rom_britannia_britannia" or context:character():region():name() == "rom_britannia_demetia" or context:character():region():name() == "rom_britannia_dumnonia" or context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_army_barbarian_guide_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_army_barbarian_guide", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_army_barbarian_guide_2 ]]--

function r2_sp_anc_punic_army_barbarian_guide_2_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():at_war() and context:character():faction():has_technology("pun_carthage_civil_diplomacy_local_knowledge") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_army_barbarian_guide_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_army_barbarian_guide", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_army_defeatist ]]--

function r2_sp_anc_punic_army_defeatist_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and not context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_punic_army_defeatist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_army_defeatist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_army_libyan_groom ]]--

function r2_sp_anc_punic_army_libyan_groom_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:skill_point_spent_on() == "army_3_cavalry_masters" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if r2_sp_anc_punic_army_libyan_groom_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_army_libyan_groom", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_coinmaker ]]--

function r2_sp_anc_punic_coinmaker_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:skill_point_spent_on() == "general_strategist_3_mercenary" and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if r2_sp_anc_punic_coinmaker_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_coinmaker", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_coinmaker_2 ]]--

function r2_sp_anc_punic_coinmaker_2_impl (context)
		return (char_is_general(context:character()) or context:character():character_type("dignitary")) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():has_technology("rom_carthage_civil_philosophy_military_mint") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_coinmaker_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_coinmaker", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_elder_council_member_martin ]]--

function r2_sp_anc_punic_elder_council_member_martin_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():at_war() and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_punic_elder_council_member_martin_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_elder_council_member_martin", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_emissary ]]--

function r2_sp_anc_punic_emissary_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:character():faction():has_technology("pun_carthage_civil_diplomacy_promise_of_freedom") or context:character():faction():has_technology("pun_carthage_civil_diplomacy_contact_network") or context:character():faction():has_technology("rom_carthage_civil_philosophy_foreign_policy") or context:character():faction():has_technology("rom_carthage_civil_philosophy_cultural_assimilation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_emissary_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_emissary", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_emissary_2 ]]--

function r2_sp_anc_punic_emissary_2_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():at_war() and context:character():has_region() and (context:character():region():name() == "rom_provincia_narbonensis" or context:character():region():name() == "rom_provincia_transalpina" or context:character():region():name() == "rom_aquitania_aquitania" or context:character():region():name() == "rom_aquitania_gergovia" or context:character():region():name() == "rom_aquitania_pictavis" or context:character():region():name() == "rom_sea_sinus_aquitanus" or context:character():region():name() == "rom_tarraconensis_tarraconensis" or context:character():region():name() == "rom_cartaginensis_baleareis" or context:character():region():name() == "rom_cartaginensis_bastetania" or context:character():region():name() == "rom_cartaginensis_celtiberia" or context:character():region():name() == "rom_cartaginensis_edetania" or context:character():region():name() == "rom_belgica_arduenna_silva" or context:character():region():name() == "rom_belgica_silva_carbonaria" or context:character():region():name() == "rom_britannia_brigantia" or context:character():region():name() == "rom_britannia_britannia" or context:character():region():name() == "rom_britannia_demetia" or context:character():region():name() == "rom_britannia_dumnonia" or context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_emissary_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_emissary", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_executioner ]]--

function r2_sp_anc_punic_executioner_impl (context)
		return context:liberating_character():is_faction_leader() and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and not context:character():model():campaign_name("prologue_01")
end 

events.FactionBecomesLiberationVassal[#events.FactionBecomesLiberationVassal+1] =
function (context)
	if r2_sp_anc_punic_executioner_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_executioner", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_greek_army_elephant_rider ]]--

function r2_sp_anc_punic_greek_army_elephant_rider_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_seleucid_military_management_008_elephant_trading") or context:character():faction():has_technology("rom_baktria_military_management_008_elephant_trading") or context:character():faction():has_technology("rom_carthage_military_tactics_advanced_elephant_handling")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_greek_army_elephant_rider_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_greek_army_elephant_rider", 5,  context)
		end
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_greek_army_elephant_rider", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_greek_army_elephant_spike ]]--

function r2_sp_anc_punic_greek_army_elephant_spike_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_seleucid_military_management_008_elephant_trading") or context:character():faction():has_technology("rom_baktria_military_management_008_elephant_trading") or context:character():faction():has_technology("rom_carthage_military_tactics_advanced_elephant_handling")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_greek_army_elephant_spike_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_greek_army_elephant_spike", 5,  context)
		end
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_greek_army_elephant_spike", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_greek_eastern_army_elephant_comman ]]--

function r2_sp_anc_punic_greek_eastern_army_elephant_comman_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():culture() == "rom_Hellenistic" and (context:character():faction():has_technology("rom_seleucid_military_management_008_elephant_trading") or context:character():faction():has_technology("rom_baktria_military_management_008_elephant_trading")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_greek_eastern_army_elephant_comman_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_greek_eastern_army_elephant_comman", 5,  context)
		end
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_greek_eastern_army_elephant_comman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_hannibal_companions_surus ]]--

function r2_sp_anc_punic_hannibal_companions_surus_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():forename("names_name_names_punicHannibal") and context:character():forename("names_name_names_punicBarca") and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_punic_hannibal_companions_surus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_hannibal_companions_surus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_animal_skin ]]--

function r2_sp_anc_punic_item_animal_skin_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():forename("names_name_names_punicHannibal") and context:character():forename("names_name_names_punicBarca") and context:character():faction():has_technology("rom_carthage_military_management_propaganda") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_item_animal_skin_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_animal_skin", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_fancy_mask ]]--

function r2_sp_anc_punic_item_fancy_mask_impl (context)
		return context:character():character_type("spy") and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_punic_item_fancy_mask_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_fancy_mask", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_fancy_mask_2 ]]--

function r2_sp_anc_punic_item_fancy_mask_2_impl (context)
		return context:character():character_type("spy") and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_punic_item_fancy_mask_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_fancy_mask", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_god_baal ]]--

function r2_sp_anc_punic_item_god_baal_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_item_god_baal_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_god_baal", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_god_tanit ]]--

function r2_sp_anc_punic_item_god_tanit_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_item_god_tanit_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_god_tanit", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_ivory_bowl ]]--

function r2_sp_anc_punic_item_ivory_bowl_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():faction():culture() == "rom_Hellenistic" and (character_has_unit_in_list_by_class(context:character(), elephants_class_list) or character_has_unit_in_list_by_name(context:character(), dogs_and_pigs_class_list)) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_punic_item_ivory_bowl_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_ivory_bowl", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_lovely_carpet ]]--

function r2_sp_anc_punic_item_lovely_carpet_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_punic_item_lovely_carpet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_lovely_carpet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_lovely_carpet_2 ]]--

function r2_sp_anc_punic_item_lovely_carpet_2_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_punic_item_lovely_carpet_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_lovely_carpet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_perfume_burner ]]--

function r2_sp_anc_punic_item_perfume_burner_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():has_technology("rom_carthage_civil_philosophy_tophet") and not context:character():has_ancillary("r2_sp_anc_punic_item_sacred_stone") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_item_perfume_burner_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_perfume_burner", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_sacred_stone ]]--

function r2_sp_anc_punic_item_sacred_stone_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():has_technology("rom_carthage_civil_philosophy_tophet") and not context:character():has_ancillary("r2_sp_anc_punic_item_sacred_stone") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_item_sacred_stone_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_sacred_stone", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_sardinian_lamp ]]--

function r2_sp_anc_punic_item_sardinian_lamp_impl (context)
		return context:character():character_type("dignitary") and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():has_region() and (context:character():region():name() == "pun_corsica_et_sardinia_alalia" or context:character():region():name() == "rom_corsica_et_sardinia_sardinia") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_item_sardinian_lamp_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_sardinian_lamp", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_wig ]]--

function r2_sp_anc_punic_item_wig_impl (context)
		return context:character():character_type("spy") and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_punic_item_wig_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_wig", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_item_wig_2 ]]--

function r2_sp_anc_punic_item_wig_2_impl (context)
		return context:character():character_type("spy") and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_punic_item_wig_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_item_wig", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_judge ]]--

function r2_sp_anc_punic_judge_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():has_technology("rom_carthage_military_management_sidonian_rights") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_judge_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_judge", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_masked_mincer ]]--

function r2_sp_anc_punic_masked_mincer_impl (context)
		return context:character():character_type("spy") and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_punic_masked_mincer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_masked_mincer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_masked_mincer_2 ]]--

function r2_sp_anc_punic_masked_mincer_2_impl (context)
		return context:character():character_type("spy") and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_punic_masked_mincer_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_masked_mincer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_mercenary_gallic ]]--

function r2_sp_anc_punic_mercenary_gallic_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():at_war() and context:character():faction():has_technology("rom_carthage_military_management_mercenaries") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_mercenary_gallic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_mercenary_gallic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_mercenary_greek ]]--

function r2_sp_anc_punic_mercenary_greek_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():at_war() and context:character():faction():has_technology("rom_carthage_military_management_mercenaries") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_mercenary_greek_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_mercenary_greek", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_mercenary_iberian ]]--

function r2_sp_anc_punic_mercenary_iberian_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():at_war() and context:character():faction():has_technology("rom_carthage_military_management_mercenaries") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_mercenary_iberian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_mercenary_iberian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_mercenary_italian ]]--

function r2_sp_anc_punic_mercenary_italian_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():at_war() and context:character():faction():has_technology("rom_carthage_military_management_mercenaries") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_mercenary_italian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_mercenary_italian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_merchant_italian ]]--

function r2_sp_anc_punic_merchant_italian_impl (context)
		return (char_is_general(context:character()) or context:character():character_type("dignitary")) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():has_region() and (context:character():region():name() == "rom_italia_samnium" or context:character():region():name() == "rom_italia_etruria" or context:character():region():name() == "rom_italia_picenum" or context:character():region():name() == "pun_etruria_arretium" or context:character():region():name() == "pun_etruria_pisae" or context:character():region():name() == "pun_etruria_tarquinii" or context:character():region():name() == "pun_umbria_et_picenum_ancona" or context:character():region():name() == "pun_umbria_et_picenum_corfinium" or context:character():region():name() == "pun_umbria_et_picenum_pisaurum" or context:character():region():name() == "pun_umbria_et_picenum_spoletium" or context:character():region():name() == "pun_latium_et_campania_capua" or context:character():region():name() == "pun_latium_et_campania_roma" or context:character():region():name() == "pun_latium_et_campania_tarracina" or context:character():region():name() == "pun_samnium_barium" or context:character():region():name() == "pun_samnium_beneventum" or context:character():region():name() == "pun_samnium_sipontum" or context:character():region():name() == "pun_magna_graecia_buxentum" or context:character():region():name() == "pun_magna_graecia_croton" or context:character():region():name() == "pun_magna_graecia_tarentum" or context:character():region():name() == "pun_magna_graecia_thurii") and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_merchant_italian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_merchant_italian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_merchant_libyan_garlic ]]--

function r2_sp_anc_punic_merchant_libyan_garlic_impl (context)
		return (char_is_general(context:character()) or context:character():character_type("dignitary")) and context:character():faction():name() == "rom_carthage" and context:character():has_region() and (context:character():region():name() == "rom_libue_cyrenaica" or context:character():region():name() == "rom_libue_marmarica" or context:character():region():name() == "rom_libue_oases" or context:character():region():name() == "rom_libue_siwa" or context:character():region():name() == "pun_tripolitana_leptis_magna" or context:character():region():name() == "pun_tripolitana_tacapae" or context:character():region():name() == "pun_tripolitana_thenteos" or context:character():region():name() == "pun_tripolitana_turris_tamalleni") and not context:character():has_ancillary("r2_sp_anc_punic_merchant_libyan_garlic") and context:character():model():turn_number() >= 25 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_merchant_libyan_garlic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_merchant_libyan_garlic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_merchant_libyan_glass ]]--

function r2_sp_anc_punic_merchant_libyan_glass_impl (context)
		return (char_is_general(context:character()) or context:character():character_type("dignitary")) and context:character():faction():name() == "rom_carthage" and context:character():has_region() and (context:character():region():name() == "rom_libue_cyrenaica" or context:character():region():name() == "rom_libue_marmarica" or context:character():region():name() == "rom_libue_oases" or context:character():region():name() == "rom_libue_siwa" or context:character():region():name() == "pun_tripolitana_leptis_magna" or context:character():region():name() == "pun_tripolitana_tacapae" or context:character():region():name() == "pun_tripolitana_thenteos" or context:character():region():name() == "pun_tripolitana_turris_tamalleni") and not context:character():has_ancillary("r2_sp_anc_punic_merchant_libyan_glass") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_merchant_libyan_glass_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_merchant_libyan_glass", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_merchant_sardinian ]]--

function r2_sp_anc_punic_merchant_sardinian_impl (context)
		return (char_is_general(context:character()) or context:character():character_type("dignitary")) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():has_region() and (context:character():region():name() == "rom_corsica_et_sardinia_corsica" or context:character():region():name() == "rom_corsica_et_sardinia_sardinia" or context:character():region():name() == "pun_corsica_et_sardinia_alalia" or context:character():region():name() == "pun_corsica_et_sardinia_karalis" or context:character():region():name() == "pun_corsica_et_sardinia_olbia") and context:character():model():turn_number() >= 35 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_merchant_sardinian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_merchant_sardinian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_merchant_sicilian ]]--

function r2_sp_anc_punic_merchant_sicilian_impl (context)
		return (char_is_general(context:character()) or context:character():character_type("dignitary")) and context:character():faction():name() == "rom_carthage" and context:character():has_region() and (context:character():region():name() == "rom_magna_graecia_sirako" or context:character():region():name() == "pun_sicilia_lilybaeum" or context:character():region():name() == "pun_sicilia_messana" or context:character():region():name() == "pun_sicilia_syracuse") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_merchant_sicilian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_merchant_sicilian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_metallurgist ]]--

function r2_sp_anc_punic_metallurgist_impl (context)
		return char_is_general(context:character()) and context:character():faction():name() == "rom_carthage" and context:character():has_region() and context:character():faction():has_technology("rom_carthage_civil_philosophy_military_mint") and (context:character():region():name() == "rom_baetica_baeturia" or context:character():region():name() == "rom_baetica_turdetania") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_metallurgist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_metallurgist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_numidian_chef ]]--

function r2_sp_anc_punic_numidian_chef_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():name() == "rom_carthage" and context:character():faction():has_technology("rom_carthage_military_management_sidonian_rights") and context:character():has_region() and (context:character():region():name() == "rom_mauretania_numidia" or context:character():region():name() == "rom_mauretania_tingitana") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_punic_numidian_chef_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_numidian_chef", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_propagandist ]]--

function r2_sp_anc_punic_propagandist_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():has_technology("rom_carthage_military_management_propaganda") and context:character():faction():has_technology("rom_carthage_military_tactics_rites_of_melqart") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_propagandist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_propagandist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_religion_acolyte ]]--

function r2_sp_anc_punic_religion_acolyte_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:character():faction():has_technology("rom_carthage_civil_philosophy_tophet") or context:character():faction():has_technology("pun_carthage_civil_laws_ceremonial_rites")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_religion_acolyte_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_religion_acolyte", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_religion_astarte ]]--

function r2_sp_anc_punic_religion_astarte_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and (context:character():faction():has_technology("rom_carthage_civil_philosophy_tophet") or context:character():faction():has_technology("pun_carthage_civil_laws_ceremonial_rites")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_religion_astarte_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_religion_astarte", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_religion_baal_hammon ]]--

function r2_sp_anc_punic_religion_baal_hammon_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():has_technology("pun_carthage_civil_laws_ceremonial_rites") and not context:character():has_ancillary("r2_sp_anc_punic_religion_baal_lucan") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_religion_baal_hammon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_religion_baal_hammon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_religion_baal_lucan ]]--

function r2_sp_anc_punic_religion_baal_lucan_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():has_technology("pun_carthage_civil_laws_ceremonial_rites") and not context:character():has_ancillary("r2_sp_anc_punic_religion_baal_hammon") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_religion_baal_lucan_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_religion_baal_lucan", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_religion_eshmoun ]]--

function r2_sp_anc_punic_religion_eshmoun_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():has_technology("pun_carthage_civil_laws_ceremonial_rites") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_punic_religion_eshmoun_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_religion_eshmoun", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_religion_milqart ]]--

function r2_sp_anc_punic_religion_milqart_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and (context:character():faction():name() == "rom_carthage" or context:character():faction():name() == "pun_carthage") and context:character():faction():has_technology("rom_carthage_military_tactics_rites_of_melqart") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_punic_religion_milqart_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_religion_milqart", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_punic_religion_tanit ]]--

function r2_sp_anc_punic_religion_tanit_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():name() == "rom_carthage" and context:character():model():turn_number() > 1 and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_punic_religion_tanit_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_punic_religion_tanit", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_armour_1 ]]--

function r2_sp_anc_roman_army_armour_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_armour_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_armour_1", 5,  context)
		end
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_armour_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_artilleryman ]]--

function r2_sp_anc_roman_army_artilleryman_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and (context:character():faction():has_technology("pun_roman_military_navy_deck_artillary") or context:character():faction():has_technology("rom_roman_military_navy_deck_artillary")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_artilleryman_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_artilleryman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_barley_ration ]]--

function r2_sp_anc_roman_army_barley_ration_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():faction():has_technology("rom_roman_military_management_professional_soldiery") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_barley_ration_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_barley_ration", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_cadet ]]--

function r2_sp_anc_roman_army_cadet_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and (context:character():faction():has_technology("pun_roman_military_management_training_reforms") or context:character():faction():has_technology("rom_roman_military_management_training_reforms")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_cadet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_cadet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_camp_prefect ]]--

function r2_sp_anc_roman_army_camp_prefect_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():faction():has_technology("rom_roman_military_management_professional_soldiery") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_camp_prefect_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_camp_prefect", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_cape ]]--

function r2_sp_anc_roman_army_cape_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():model():turn_number() > 1 and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_roman_army_cape_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_cape", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_carrier_pigeon ]]--

function r2_sp_anc_roman_army_carrier_pigeon_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony"or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():faction():at_war() and context:character():is_deployed() and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_army_carrier_pigeon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_carrier_pigeon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_centurion_primus ]]--

function r2_sp_anc_roman_army_centurion_primus_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():faction():has_technology("rom_roman_military_management_professional_soldiery") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_centurion_primus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_centurion_primus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_common_prozzy ]]--

function r2_sp_anc_roman_army_common_prozzy_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():faction():at_war() and context:character():model():turn_number() >= 150 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_army_common_prozzy_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_common_prozzy", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_dagger ]]--

function r2_sp_anc_roman_army_dagger_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_roman_army_dagger_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_dagger", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_hero_auxiliary ]]--

function r2_sp_anc_roman_army_hero_auxiliary_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():won_battle() and (context:character():faction():has_technology("rom_roman_military_management_mercenary_assets") or context:character():faction():has_technology("pun_roman_military_management_mercenary_assets") or context:character():faction():has_technology("rom_dlc_gaul_development_military_1_mercenary_auxiliaries")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_army_hero_auxiliary_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_hero_auxiliary", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_hero_hastatus ]]--

function r2_sp_anc_roman_army_hero_hastatus_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():won_battle() and context:character():faction():has_technology("rom_roman_military_management_manipular_organisation") and not context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_principes") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_triarius") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_velite") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_army_hero_hastatus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_hero_hastatus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_hero_principes ]]--

function r2_sp_anc_roman_army_hero_principes_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():won_battle() and context:character():faction():has_technology("rom_roman_military_management_manipular_organisation") and not context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_hastatus") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_triarius") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_velite") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_army_hero_principes_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_hero_principes", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_hero_triarius ]]--

function r2_sp_anc_roman_army_hero_triarius_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():won_battle() and context:character():faction():has_technology("rom_roman_military_management_manipular_organisation") and not context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_hastatus") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_principes") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_velite") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_army_hero_triarius_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_hero_triarius", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_hero_velite ]]--

function r2_sp_anc_roman_army_hero_velite_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():won_battle() and context:character():faction():has_technology("rom_roman_military_management_manipular_organisation") and not context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_hastatus") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_principes") and not context:character():has_ancillary("r2_sp_anc_roman_army_hero_triarius") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_army_hero_velite_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_hero_velite", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_javelin_legionary_early ]]--

function r2_sp_anc_roman_army_javelin_legionary_early_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():faction():has_technology("rom_roman_military_management_professional_soldiery") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_javelin_legionary_early_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_javelin_legionary_early", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_javelin_velite ]]--

function r2_sp_anc_roman_army_javelin_velite_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_manipular_organisation") and not context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_javelin_velite_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_javelin_velite", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_legionary_guard_captain ]]--

function r2_sp_anc_roman_army_legionary_guard_captain_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():has_ancillary("r2_sp_anc_roman_army_legionary_senior") and not context:character():has_ancillary("r2_sp_anc_roman_army_legionary_skilled") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_legionary_guard_captain_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_legionary_guard_captain", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_legionary_senior ]]--

function r2_sp_anc_roman_army_legionary_senior_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():has_ancillary("r2_sp_anc_roman_army_legionary_guard_captain") and not context:character():has_ancillary("r2_sp_anc_roman_army_legionary_skilled") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_legionary_senior_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_legionary_senior", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_legionary_skilled ]]--

function r2_sp_anc_roman_army_legionary_skilled_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():has_ancillary("r2_sp_anc_roman_army_legionary_guard_captain") and not context:character():has_ancillary("r2_sp_anc_roman_army_legionary_senior") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_legionary_skilled_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_legionary_skilled", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_lucius_vorinus ]]--

function r2_sp_anc_roman_army_lucius_vorinus_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_army_lucius_vorinus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_lucius_vorinus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_optio ]]--

function r2_sp_anc_roman_army_optio_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and (context:character():faction():has_technology("pun_roman_military_management_training_reforms") or context:character():faction():has_technology("rom_roman_military_management_training_reforms")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_optio_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_optio", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_praetorian ]]--

function r2_sp_anc_roman_army_praetorian_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():has_military_force() and context:character():model():turn_number() > 1 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_army_praetorian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_praetorian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_scout ]]--

function r2_sp_anc_roman_army_scout_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():defensive_ambush_battles_fought() >= 3 and context:character():defensive_ambush_battles_won() >= 3 and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_army_scout_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_scout", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_shield_1 ]]--

function r2_sp_anc_roman_army_shield_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_shield_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_shield_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_shield_2 ]]--

function r2_sp_anc_roman_army_shield_2_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_shield_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_shield_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_sling_and_shot ]]--

function r2_sp_anc_roman_army_sling_and_shot_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_mercenary_assets") and not context:character():has_ancillary("r2_sp_anc_roman_army_slinger") and context:character():model():turn_number() > 1 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_sling_and_shot_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_sling_and_shot", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_slinger ]]--

function r2_sp_anc_roman_army_slinger_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_mercenary_assets") and not context:character():has_ancillary("r2_sp_anc_roman_army_sling_and_shot") and context:character():model():turn_number() > 1 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_army_slinger_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_slinger", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_spear_1 ]]--

function r2_sp_anc_roman_army_spear_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():won_battle() and context:character():model():turn_number() > 1 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_army_spear_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_spear_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_standard_bearer ]]--

function r2_sp_anc_roman_army_standard_bearer_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and context:character():battles_fought() >= 2 and context:character():model():turn_number() > 1 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_army_standard_bearer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_standard_bearer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_standard_eagle ]]--

function r2_sp_anc_roman_army_standard_eagle_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_army_standard_eagle_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_standard_eagle", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_sword_1 ]]--

function r2_sp_anc_roman_army_sword_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():battles_fought() >= 1 and context:character():model():turn_number() > 1 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_army_sword_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_sword_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_titus_pullo ]]--

function r2_sp_anc_roman_army_titus_pullo_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():faction():has_technology("rom_roman_military_management_cohort_organisation") and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_army_titus_pullo_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_titus_pullo", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_tribune ]]--

function r2_sp_anc_roman_army_tribune_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():won_battle() and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_army_tribune_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_tribune", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_trumpeter_veteran ]]--

function r2_sp_anc_roman_army_trumpeter_veteran_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_army_trumpeter_veteran_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_trumpeter_veteran", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_veteran_centurion ]]--

function r2_sp_anc_roman_army_veteran_centurion_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():won_battle() and context:character():fought_in_battle() and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_army_veteran_centurion_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_veteran_centurion", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_army_watch_goose ]]--

function r2_sp_anc_roman_army_watch_goose_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterEntersGarrison[#events.CharacterEntersGarrison+1] =
function (context)
	if r2_sp_anc_roman_army_watch_goose_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_army_watch_goose", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_arts_actor ]]--

function r2_sp_anc_roman_arts_actor_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and not context:character():has_ancillary("r2_sp_anc_roman_arts_comedian") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_2") or context:character():region():building_exists("rome_city_centre_gladiator_2")) and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_arts_actor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_arts_actor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_arts_comedian ]]--

function r2_sp_anc_roman_arts_comedian_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and not context:character():has_ancillary("r2_sp_anc_roman_arts_comedian") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_2") or context:character():region():building_exists("rome_city_centre_gladiator_2")) and context:character():model():turn_number() >= 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_arts_comedian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_arts_comedian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_arts_poet_ode ]]--

function r2_sp_anc_roman_arts_poet_ode_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and not context:character():has_ancillary("r2_sp_anc_roman_arts_comedian") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_2") or context:character():region():building_exists("rome_city_centre_gladiator_2")) and context:character():model():turn_number() >= 150 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_arts_poet_ode_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_arts_poet_ode", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_civil_publican ]]--

function r2_sp_anc_roman_civil_publican_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rome_city_1") or context:character():region():building_exists("rom_ROMAN_city_major_1")) and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_civil_publican_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_civil_publican", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_client_equestrian_1 ]]--

function r2_sp_anc_roman_client_equestrian_1_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rome_city_1") or context:character():region():building_exists("rom_ROMAN_city_major_1")) and not context:character():has_ancillary("r2_sp_anc_roman_client_equestrian_2") and not context:character():has_ancillary("r2_sp_anc_roman_client_freeman") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_client_equestrian_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_client_equestrian_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_client_equestrian_2 ]]--

function r2_sp_anc_roman_client_equestrian_2_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rome_city_1") or context:character():region():building_exists("rom_ROMAN_city_major_1")) and not context:character():has_ancillary("r2_sp_anc_roman_client_equestrian_1") and not context:character():has_ancillary("r2_sp_anc_roman_client_freeman") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_client_equestrian_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_client_equestrian_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_client_freeman ]]--

function r2_sp_anc_roman_client_freeman_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony")  and context:character():has_region() and (context:character():region():building_exists("rome_city_1") or context:character():region():building_exists("rom_ROMAN_city_major_1")) and not context:character():has_ancillary("r2_sp_anc_roman_client_equestrian_1") and not context:character():has_ancillary("r2_sp_anc_roman_client_equestrian_2") and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_client_freeman_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_client_freeman", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_client_lanista ]]--

function r2_sp_anc_roman_client_lanista_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_3") or context:character():region():building_exists("rome_city_centre_gladiator_3")) and context:character():model():turn_number() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_client_lanista_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_client_lanista", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_client_magistrate ]]--

function r2_sp_anc_roman_client_magistrate_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_city_major_2") or context:character():region():building_exists("rome_city_civil_2")) and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_client_magistrate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_client_magistrate", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_client_mobster ]]--

function r2_sp_anc_roman_client_mobster_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_city_major_2") or context:character():region():building_exists("rome_city_civil_2")) and context:character():model():turn_number() >= 60 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_client_mobster_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_client_mobster", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_client_plebian_1 ]]--

function r2_sp_anc_roman_client_plebian_1_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_city_major_3") or context:character():region():building_exists("rome_city_civil_3")) and context:character():model():turn_number() >= 80 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_client_plebian_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_client_plebian_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_client_plebian_2 ]]--

function r2_sp_anc_roman_client_plebian_2_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_city_major_3") or context:character():region():building_exists("rome_city_civil_3")) and context:character():model():turn_number() >= 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_client_plebian_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_client_plebian_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_client_senator ]]--

function r2_sp_anc_roman_client_senator_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_city_major_4") or context:character():region():building_exists("rome_city_civil_4")) and context:character():model():turn_number() >= 120 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_client_senator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_client_senator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_commentarii_de_bello_gallico ]]--

function r2_sp_anc_roman_commentarii_de_bello_gallico_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and (context:character():get_forename() == "Lucius" or context:character():get_forename() == "Titus") and context:character():model():turn_number() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_commentarii_de_bello_gallico_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_commentarii_de_bello_gallico", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_corona_graminea ]]--

function r2_sp_anc_roman_corona_graminea_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and ((context:character() == context:pending_battle():attacker() and context:pending_battle():attacker_battle_result() == "heroic_victory") or (context:character() == context:pending_battle():defender() and context:pending_battle():defender_battle_result() == "heroic_victory"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_corona_graminea_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_corona_graminea", 40,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_crocodile_wrestler ]]--

function r2_sp_anc_roman_crocodile_wrestler_impl (context)
		return (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and context:character():faction():name() == "rom_rome" and context:character():has_region() and (context:character():region():name() == "rom_aegyptos_ta_abt" or context:character():region():name() == "rom_aegyptos_ta_ament" or context:character():region():name() == "rom_aegyptos_ta_mehu" or context:character():region():name() == "rom_aegyptos_ta_shemau") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_crocodile_wrestler_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_crocodile_wrestler", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_diligent_centurion ]]--

function r2_sp_anc_roman_diligent_centurion_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():military_force():upkeep() >= 500
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_diligent_centurion_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_diligent_centurion", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_disc_of_sol_invictus ]]--

function r2_sp_anc_roman_disc_of_sol_invictus_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():region():name() == "emp_asia_pessinus"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_disc_of_sol_invictus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_disc_of_sol_invictus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_edessa_survivor ]]--

function r2_sp_anc_roman_edessa_survivor_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():region():name() == "emp_mesopotamia_edessa"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_edessa_survivor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_edessa_survivor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_eyeliner ]]--

function r2_sp_anc_roman_eyeliner_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():name() == "rom_aegyptos_ta_abt" or context:character():region():name() == "rom_aegyptos_ta_ament" or context:character():region():name() == "rom_aegyptos_ta_mehu" or context:character():region():name() == "rom_aegyptos_ta_shemau") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_eyeliner_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_eyeliner", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_animal ]]--

function r2_sp_anc_roman_games_animal_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_4") or context:character():region():building_exists("rome_city_centre_gladiator_4")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_animal_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_animal", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_boxer ]]--

function r2_sp_anc_roman_games_boxer_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_2") or context:character():region():building_exists("rome_city_centre_gladiator_2")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_boxer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_boxer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_charioteer_blue ]]--

function r2_sp_anc_roman_games_charioteer_blue_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_circus_5") or context:character():region():building_exists("rom_ROMAN_forum_entertainment_colosseum_5") or context:character():region():building_exists("rome_city_centre_gladiator_4") or context:character():region():building_exists("rome_city_centre_gladiator_5")) and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_red") and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_white") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_charioteer_blue_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_charioteer_blue", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_charioteer_green ]]--

function r2_sp_anc_roman_games_charioteer_green_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_circus_5") or context:character():region():building_exists("rom_ROMAN_forum_entertainment_colosseum_5") or context:character():region():building_exists("rome_city_centre_gladiator_4") or context:character():region():building_exists("rome_city_centre_gladiator_5")) and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_red") and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_white") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_charioteer_green_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_charioteer_green", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_charioteer_red ]]--

function r2_sp_anc_roman_games_charioteer_red_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_circus_5") or context:character():region():building_exists("rom_ROMAN_forum_entertainment_colosseum_5") or context:character():region():building_exists("rome_city_centre_gladiator_4") or context:character():region():building_exists("rome_city_centre_gladiator_5")) and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_blue") and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_green") and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_white") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_charioteer_red_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_charioteer_red", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_charioteer_white ]]--

function r2_sp_anc_roman_games_charioteer_white_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_circus_5") or context:character():region():building_exists("rom_ROMAN_forum_entertainment_colosseum_5") or context:character():region():building_exists("rome_city_centre_gladiator_4") or context:character():region():building_exists("rome_city_centre_gladiator_5")) and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_blue") and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_green") and not context:character():has_ancillary("r2_sp_anc_roman_games_charioteer_red") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_charioteer_white_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_charioteer_white", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_doctore ]]--

function r2_sp_anc_roman_games_doctore_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_2") or context:character():region():building_exists("rome_city_centre_gladiator_2")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_doctore_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_doctore", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_editor ]]--

function r2_sp_anc_roman_games_editor_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_4") or context:character():region():building_exists("rome_city_centre_gladiator_4")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_editor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_editor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_lanista ]]--

function r2_sp_anc_roman_games_lanista_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_circus_5") or context:character():region():building_exists("rom_ROMAN_forum_entertainment_colosseum_5") or context:character():region():building_exists("rome_city_centre_gladiator_4") or context:character():region():building_exists("rome_city_centre_gladiator_5")) and not context:character():has_ancillary("r2_sp_anc_roman_client_lanista") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_lanista_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_lanista", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_murmillo ]]--

function r2_sp_anc_roman_games_murmillo_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_3") or context:character():region():building_exists("rome_city_centre_gladiator_3")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_murmillo_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_murmillo", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_primus_palus ]]--

function r2_sp_anc_roman_games_primus_palus_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_4") or context:character():region():building_exists("rome_city_centre_gladiator_4")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_primus_palus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_primus_palus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_provocator ]]--

function r2_sp_anc_roman_games_provocator_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_1") or context:character():region():building_exists("rome_city_centre_1")) and context:character():model():turn_number() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_provocator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_provocator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_rudiarius ]]--

function r2_sp_anc_roman_games_rudiarius_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_circus_5") or context:character():region():building_exists("rom_ROMAN_forum_entertainment_colosseum_5") or context:character():region():building_exists("rome_city_centre_gladiator_4") or context:character():region():building_exists("rome_city_centre_gladiator_5")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_rudiarius_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_rudiarius", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_sagittarius ]]--

function r2_sp_anc_roman_games_sagittarius_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_3") or context:character():region():building_exists("rome_city_centre_gladiator_3")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_sagittarius_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_sagittarius", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_secutor ]]--

function r2_sp_anc_roman_games_secutor_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_4") or context:character():region():building_exists("rome_city_centre_gladiator_4")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_secutor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_secutor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_games_thracian ]]--

function r2_sp_anc_roman_games_thracian_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_4") or context:character():region():building_exists("rome_city_centre_gladiator_4")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_games_thracian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_games_thracian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_dealer_animal ]]--

function r2_sp_anc_roman_govt_dealer_animal_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_4") or context:character():region():building_exists("rome_city_centre_gladiator_4")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_govt_dealer_animal_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_dealer_animal", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_executioner_1 ]]--

function r2_sp_anc_roman_govt_executioner_1_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():has_ancillary("r2_sp_anc_roman_govt_executioner_2") and not context:character():has_ancillary("r2_sp_anc_roman_govt_executioner_3") and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_govt_executioner_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_executioner_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_executioner_2 ]]--

function r2_sp_anc_roman_govt_executioner_2_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():has_ancillary("r2_sp_anc_roman_govt_executioner_1") and not context:character():has_ancillary("r2_sp_anc_roman_govt_executioner_3") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_govt_executioner_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_executioner_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_executioner_3 ]]--

function r2_sp_anc_roman_govt_executioner_3_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():has_ancillary("r2_sp_anc_roman_govt_executioner_2") and not context:character():has_ancillary("r2_sp_anc_roman_govt_executioner_1") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_govt_executioner_3_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_executioner_3", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_heckler ]]--

function r2_sp_anc_roman_govt_heckler_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_1") or context:character():region():building_exists("rome_city_centre_1")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_govt_heckler_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_heckler", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_judge_carnifex ]]--

function r2_sp_anc_roman_govt_judge_carnifex_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_trait("r2_sp_trait_civilised_leader_harsh") and (context:character():faction():has_technology("rom_roman_civil_economy_legal_institutions") or context:character():faction():has_technology("pun_roman_civil_law_legal_institutions")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_govt_judge_carnifex_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_judge_carnifex", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_judge_lictor ]]--

function r2_sp_anc_roman_govt_judge_lictor_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and (context:character():faction():has_technology("rom_roman_civil_economy_legal_institutions") or context:character():faction():has_technology("pun_roman_civil_law_legal_institutions")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_govt_judge_lictor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_judge_lictor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_lawyer ]]--

function r2_sp_anc_roman_govt_lawyer_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():has_trait("r2_sp_trait_civilised_leader_harsh") and (context:character():faction():has_technology("rom_roman_civil_economy_legal_institutions") or context:character():faction():has_technology("pun_roman_civil_law_legal_institutions")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_govt_lawyer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_lawyer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_orator ]]--

function r2_sp_anc_roman_govt_orator_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_trait("r2_sp_trait_civilised_leader_harsh") and (context:character():faction():has_technology("rom_roman_civil_economy_legal_documentation") or context:character():faction():has_technology("pun_roman_civil_law_legal_documentation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_govt_orator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_orator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_senator ]]--

function r2_sp_anc_roman_govt_senator_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_trait("r2_sp_trait_civilised_leader_harsh") and (context:character():faction():has_technology("rom_roman_civil_economy_legal_documentation") or context:character():faction():has_technology("pun_roman_civil_law_legal_documentation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_govt_senator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_senator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_senator_old ]]--

function r2_sp_anc_roman_govt_senator_old_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_1") or context:character():region():building_exists("rome_city_centre_1")) and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_govt_senator_old_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_senator_old", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_tribune_pleb ]]--

function r2_sp_anc_roman_govt_tribune_pleb_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_1") or context:character():region():building_exists("rome_city_centre_1")) and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_govt_tribune_pleb_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_tribune_pleb", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_govt_vestal ]]--

function r2_sp_anc_roman_govt_vestal_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_1") or context:character():region():building_exists("rome_city_centre_1")) and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_govt_vestal_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_govt_vestal", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_grizzled_centurion ]]--

function r2_sp_anc_roman_grizzled_centurion_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():military_force():upkeep() >= 1000
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_grizzled_centurion_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_grizzled_centurion", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_hedonistic_patrician ]]--

function r2_sp_anc_roman_hedonistic_patrician_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():region():num_buildings() >= 5
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_hedonistic_patrician_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_hedonistic_patrician", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_heroic_aquilifer ]]--

function r2_sp_anc_roman_heroic_aquilifer_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():battles_fought() >= 15
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_heroic_aquilifer_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_heroic_aquilifer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_house_briton ]]--

function r2_sp_anc_roman_house_briton_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():won_battle() and (context:pending_battle():attacker():faction():subculture() == "sc_rom_british" or context:pending_battle():defender():faction():subculture() == "sc_rom_british") and context:character():model():turn_number() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_house_briton_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_house_briton", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_house_dog_guard ]]--

function r2_sp_anc_roman_house_dog_guard_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion") or context:character():character_type("general")) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_roman_house_dog_guard_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_house_dog_guard", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_house_dog_harsh ]]--

function r2_sp_anc_roman_house_dog_harsh_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():has_ancillary("r2_sp_anc_roman_house_dog_guard") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if r2_sp_anc_roman_house_dog_harsh_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_house_dog_harsh", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_house_glutton ]]--

function r2_sp_anc_roman_house_glutton_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_food_4") or context:character():region():building_exists("rome_city_centre_food_4")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_house_glutton_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_house_glutton", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_imprisoned_usurper ]]--

function r2_sp_anc_roman_imprisoned_usurper_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():won_battle() and context:character():region():name() == "emp_latium_roma"
end 

events.CharacterPostBattleEnslave[#events.CharacterPostBattleEnslave+1] =
function (context)
	if r2_sp_anc_roman_imprisoned_usurper_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_imprisoned_usurper", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_insane_cultist ]]--

function r2_sp_anc_roman_insane_cultist_impl (context)
		return (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():character_type("general") and context:character():turns_at_sea() >= 5 and context:character():faction():has_technology("rom_greek_civil_philosophy_cultism") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_insane_cultist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_insane_cultist", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_insult_monger ]]--

function r2_sp_anc_roman_insult_monger_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_1") or context:character():region():building_exists("rome_city_centre_1")) and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_insult_monger_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_insult_monger", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_aphrodisiac_sweat ]]--

function r2_sp_anc_roman_item_aphrodisiac_sweat_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_entertainment_3") or context:character():region():building_exists("rome_city_centre_gladiator_3")) and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_item_aphrodisiac_sweat_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_aphrodisiac_sweat", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_barbarian_breeches ]]--

function r2_sp_anc_roman_item_barbarian_breeches_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():won_battle() and (context:pending_battle():attacker():faction():subculture() == "sc_rom_celtic" or context:pending_battle():defender():faction():subculture() == "sc_rom_celtic") and context:character():has_region() and (context:character():region():name() == "rom_provincia_narbonensis" or context:character():region():name() == "rom_provincia_transalpina" or context:character():region():name() == "rom_aquitania_aquitania" or context:character():region():name() == "rom_aquitania_gergovia" or context:character():region():name() == "rom_aquitania_pictavis" or context:character():region():name() == "rom_sea_sinus_aquitanus" or context:character():region():name() == "rom_tarraconensis_tarraconensis" or context:character():region():name() == "rom_cartaginensis_baleareis" or context:character():region():name() == "rom_cartaginensis_bastetania" or context:character():region():name() == "rom_cartaginensis_celtiberia" or context:character():region():name() == "rom_cartaginensis_edetania" or context:character():region():name() == "rom_belgica_arduenna_silva" or context:character():region():name() == "rom_belgica_silva_carbonaria" or context:character():region():name() == "rom_britannia_brigantia" or context:character():region():name() == "rom_britannia_britannia" or context:character():region():name() == "rom_britannia_demetia" or context:character():region():name() == "rom_britannia_dumnonia" or context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_item_barbarian_breeches_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_barbarian_breeches", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_barbarian_cloak ]]--

function r2_sp_anc_roman_item_barbarian_cloak_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():won_battle() and (context:pending_battle():attacker():faction():subculture() == "sc_rom_celtic" or context:pending_battle():defender():faction():subculture() == "sc_rom_celtic") and context:character():has_region() and (context:character():region():name() == "rom_provincia_narbonensis" or context:character():region():name() == "rom_provincia_transalpina" or context:character():region():name() == "rom_aquitania_aquitania" or context:character():region():name() == "rom_aquitania_gergovia" or context:character():region():name() == "rom_aquitania_pictavis" or context:character():region():name() == "rom_sea_sinus_aquitanus" or context:character():region():name() == "rom_tarraconensis_tarraconensis" or context:character():region():name() == "rom_cartaginensis_baleareis" or context:character():region():name() == "rom_cartaginensis_bastetania" or context:character():region():name() == "rom_cartaginensis_celtiberia" or context:character():region():name() == "rom_cartaginensis_edetania" or context:character():region():name() == "rom_belgica_arduenna_silva" or context:character():region():name() == "rom_belgica_silva_carbonaria" or context:character():region():name() == "rom_britannia_brigantia" or context:character():region():name() == "rom_britannia_britannia" or context:character():region():name() == "rom_britannia_demetia" or context:character():region():name() == "rom_britannia_dumnonia" or context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_item_barbarian_cloak_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_barbarian_cloak", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_barbarian_cloak_hooded ]]--

function r2_sp_anc_roman_item_barbarian_cloak_hooded_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():has_region() and (context:character():region():name() == "rom_provincia_narbonensis" or context:character():region():name() == "rom_provincia_transalpina" or context:character():region():name() == "rom_aquitania_aquitania" or context:character():region():name() == "rom_aquitania_gergovia" or context:character():region():name() == "rom_aquitania_pictavis" or context:character():region():name() == "rom_sea_sinus_aquitanus" or context:character():region():name() == "rom_tarraconensis_tarraconensis" or context:character():region():name() == "rom_cartaginensis_baleareis" or context:character():region():name() == "rom_cartaginensis_bastetania" or context:character():region():name() == "rom_cartaginensis_celtiberia" or context:character():region():name() == "rom_cartaginensis_edetania" or context:character():region():name() == "rom_belgica_arduenna_silva" or context:character():region():name() == "rom_belgica_silva_carbonaria" or context:character():region():name() == "rom_britannia_brigantia" or context:character():region():name() == "rom_britannia_britannia" or context:character():region():name() == "rom_britannia_demetia" or context:character():region():name() == "rom_britannia_dumnonia" or context:character():region():name() == "rom_caledonia_et_hibernia_caledonia" or context:character():region():name() == "rom_caledonia_et_hibernia_hibernia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_item_barbarian_cloak_hooded_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_barbarian_cloak_hooded", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_centurion_rod ]]--

function r2_sp_anc_roman_item_centurion_rod_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_training_reforms") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_item_centurion_rod_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_centurion_rod", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_dice ]]--

function r2_sp_anc_roman_item_dice_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_item_dice_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_dice", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_family_shrine ]]--

function r2_sp_anc_roman_item_family_shrine_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and not context:character():has_trait("r2_sp_trait_civilized_atheist") and context:character():model():turn_number() > 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_item_family_shrine_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_family_shrine", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_god_bacchus ]]--

function r2_sp_anc_roman_item_god_bacchus_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():has_trait("r2_sp_trait_civilized_drink") and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_item_god_bacchus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_god_bacchus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_god_bellona ]]--

function r2_sp_anc_roman_item_god_bellona_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_roman_item_god_bellona_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_god_bellona", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_god_ceres ]]--

function r2_sp_anc_roman_item_god_ceres_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and (context:character():faction():has_technology("rom_roman_military_management_training_reforms") or context:character():faction():has_technology("rom_roman_civil_agriculture_double_cropping") or context:character():faction():has_technology("rom_roman_civil_agriculture_improved_irrigation") or context:character():faction():has_technology("rom_roman_civil_agriculture_manuring") or context:character():faction():has_technology("rom_roman_civil_agriculture_perennial_irrigation") or context:character():faction():has_technology("rom_roman_civil_agriculture_seed_selection")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_item_god_ceres_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_god_ceres", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_god_jupiter ]]--

function r2_sp_anc_roman_item_god_jupiter_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_Jupiter_2") or context:character():region():building_exists("rom_ROMAN_temple_minor_Jupiter_2") or context:character():region():building_exists("rome_religious_jupiter_2")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_item_god_jupiter_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_god_jupiter", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_god_mars ]]--

function r2_sp_anc_roman_item_god_mars_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():at_war() and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_Mars_2") or context:character():region():building_exists("rom_ROMAN_temple_minor_Mars_2") or context:character():region():building_exists("rome_religious_mars_2")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_item_god_mars_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_god_mars", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_god_neptune ]]--

function r2_sp_anc_roman_item_god_neptune_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_Neptune_2") or context:character():region():building_exists("rom_ROMAN_temple_minor_Neptune_2") or context:character():region():building_exists("rome_religious_neptune_2")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_item_god_neptune_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_god_neptune", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_god_vulcan ]]--

function r2_sp_anc_roman_item_god_vulcan_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_Vulcan_2") or context:character():region():building_exists("rom_ROMAN_temple_minor_Vulcan_2") or context:character():region():building_exists("rome_religious_vulcan_2")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_item_god_vulcan_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_god_vulcan", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_judge_fasces ]]--

function r2_sp_anc_roman_item_judge_fasces_impl (context)
		return context:character():is_faction_leader() and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and (context:character():faction():has_technology("rom_roman_civil_economy_legal_institutions") or context:character():faction():has_technology("pun_roman_civil_law_legal_institutions")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_item_judge_fasces_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_judge_fasces", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_lead_curse ]]--

function r2_sp_anc_roman_item_lead_curse_impl (context)
		return context:character():character_type("spy") and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_roman_item_lead_curse_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_lead_curse", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_magic_nail ]]--

function r2_sp_anc_roman_item_magic_nail_impl (context)
		return context:character():character_type("champion") and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_roman_item_magic_nail_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_magic_nail", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_magic_nail_2 ]]--

function r2_sp_anc_roman_item_magic_nail_2_impl (context)
		return context:character():character_type("champion") and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_roman_item_magic_nail_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_magic_nail", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_medical_kit ]]--

function r2_sp_anc_roman_item_medical_kit_impl (context)
		return (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and char_is_general_with_army(context:character()) and context:character():faction():has_technology("rom_roman_civil_philosophy_field_surgery") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_item_medical_kit_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_medical_kit", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_mess_tin ]]--

function r2_sp_anc_roman_item_mess_tin_impl (context)
		return (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and char_is_general_with_army(context:character()) and context:character():fought_in_battle() and context:character():won_battle() and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_item_mess_tin_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_mess_tin", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_pelt_wolf ]]--

function r2_sp_anc_roman_item_pelt_wolf_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():won_battle() and (context:pending_battle():attacker():faction():subculture() == "sc_rom_british" or context:pending_battle():defender():faction():subculture() == "sc_rom_british") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_item_pelt_wolf_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_pelt_wolf", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_scourge ]]--

function r2_sp_anc_roman_item_scourge_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():faction():has_technology("rom_roman_military_management_training_reforms") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_item_scourge_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_scourge", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_spade ]]--

function r2_sp_anc_roman_item_spade_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_professional_soldiery") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_item_spade_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_spade", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_sword_mars ]]--

function r2_sp_anc_roman_item_sword_mars_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():at_war() and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_Mars_2") or context:character():region():building_exists("rom_ROMAN_temple_minor_Mars_2") or context:character():region():building_exists("rome_religious_mars_2")) and context:character():model():turn_number() >= 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_item_sword_mars_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_sword_mars", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_item_sword_practice ]]--

function r2_sp_anc_roman_item_sword_practice_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_military_management_professional_soldiery") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_item_sword_practice_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_item_sword_practice", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_justice_procurator ]]--

function r2_sp_anc_roman_justice_procurator_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and (context:character():faction():has_technology("rom_roman_civil_economy_legal_institutions") or context:character():faction():has_technology("rom_roman_civil_economy_legal_institutions")) and context:character():model():turn_number() > 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_justice_procurator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_justice_procurator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_lake_benacus_veteran ]]--

function r2_sp_anc_roman_lake_benacus_veteran_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():won_battle() and string.find(context:character():region():name(), "emp_cisalpina_")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_lake_benacus_veteran_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_lake_benacus_veteran", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_latin_panegyrist ]]--

function r2_sp_anc_roman_latin_panegyrist_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and string.find(context:character():region():name(), "emp_latium_")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_latin_panegyrist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_latin_panegyrist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_leontocephalus ]]--

function r2_sp_anc_roman_leontocephalus_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():military_force():contains_mercenaries() and context:character():model():turn_number() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_leontocephalus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_leontocephalus", 2,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_lizard_cultist ]]--

function r2_sp_anc_roman_lizard_cultist_impl (context)
		return char_is_general(context:character()) and context:character():faction():has_technology("rom_greek_civil_philosophy_cultism") and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_lizard_cultist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_lizard_cultist", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_lucius_the_ass ]]--

function r2_sp_anc_roman_lucius_the_ass_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():military_force():contains_mercenaries() and context:character():model():turn_number() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_lucius_the_ass_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_lucius_the_ass", 2,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_magic_ghost_bad ]]--

function r2_sp_anc_roman_magic_ghost_bad_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_1") or context:character():region():building_exists("rom_ROMAN_temple_minor_1") or context:character():region():building_exists("rome_religious_1")) and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_magic_ghost_bad_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_magic_ghost_bad", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_magic_ghost_good ]]--

function r2_sp_anc_roman_magic_ghost_good_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_1") or context:character():region():building_exists("rom_ROMAN_temple_minor_1") or context:character():region():building_exists("rome_religious_1")) and context:character():model():turn_number() >= 150 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_magic_ghost_good_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_magic_ghost_good", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_magic_ghost_neutral ]]--

function r2_sp_anc_roman_magic_ghost_neutral_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_1") or context:character():region():building_exists("rom_ROMAN_temple_minor_1") or context:character():region():building_exists("rome_religious_1")) and context:character():model():turn_number() >= 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_magic_ghost_neutral_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_magic_ghost_neutral", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_magic_haruspex ]]--

function r2_sp_anc_roman_magic_haruspex_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():model():turn_number() > 5 and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_roman_magic_haruspex_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_magic_haruspex", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_medic_medicus_1 ]]--

function r2_sp_anc_roman_medic_medicus_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_civil_philosophy_field_surgery") and context:character():model():turn_number() > 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_medic_medicus_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_medic_medicus_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_medic_medicus_2 ]]--

function r2_sp_anc_roman_medic_medicus_2_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():has_technology("rom_roman_civil_philosophy_field_surgery") and context:character():model():turn_number() > 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_medic_medicus_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_medic_medicus_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_military_diploma ]]--

function r2_sp_anc_roman_military_diploma_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():battles_fought() >= 25 and (context:character():faction():has_technology("rom_roman_military_management_professional_soldiery") or context:character():faction():has_technology("rom_roman_military_management_professional_soldiery")) and context:character():model():turn_number() > 100 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_military_diploma_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_military_diploma", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_mithraic_initiate ]]--

function r2_sp_anc_roman_mithraic_initiate_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():military_force():contains_mercenaries() and context:character():model():turn_number() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_mithraic_initiate_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_mithraic_initiate", 2,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_naissus_veteran ]]--

function r2_sp_anc_roman_naissus_veteran_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():won_battle() and context:character():region():name() == "emp_thracia_naissos"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_naissus_veteran_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_naissus_veteran", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_navy_marine ]]--

function r2_sp_anc_roman_navy_marine_impl (context)
		return char_is_general(context:character()) and char_has_navy(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and (context:character():faction():has_technology("pun_roman_military_navy_deck_artillary") or context:character():faction():has_technology("rom_roman_military_navy_deck_artillary")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_navy_marine_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_navy_marine", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_nero_redivivus ]]--

function r2_sp_anc_roman_nero_redivivus_impl (context)
		return (context:character():character_type("spy") or context:character():character_type("dignitary") or context:character():character_type("champion")) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():region():name() == "emp_latium_roma" and context:character():model():turn_number() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_nero_redivivus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_nero_redivivus", 3,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_philosopher_teacher ]]--

function r2_sp_anc_roman_philosopher_teacher_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():battles_won() >= 20 and context:character():faction():has_technology("rom_roman_civil_philosophy_philosophers") and context:character():model():turn_number() > 50 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_philosopher_teacher_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_philosopher_teacher", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_priest_of_sol_invictus ]]--

function r2_sp_anc_roman_priest_of_sol_invictus_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and context:character():battles_fought() >= 10
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_priest_of_sol_invictus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_priest_of_sol_invictus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_bacchus ]]--

function r2_sp_anc_roman_religion_bacchus_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():has_trait("r2_sp_trait_civilized_drink") and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_roman_religion_bacchus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_bacchus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_bellona ]]--

function r2_sp_anc_roman_religion_bellona_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_roman_religion_bellona_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_bellona", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_ceres_rome ]]--

function r2_sp_anc_roman_religion_ceres_rome_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and (context:character():faction():has_technology("rom_roman_military_management_training_reforms") or context:character():faction():has_technology("rom_roman_civil_agriculture_double_cropping") or context:character():faction():has_technology("rom_roman_civil_agriculture_improved_irrigation") or context:character():faction():has_technology("rom_roman_civil_agriculture_manuring") or context:character():faction():has_technology("rom_roman_civil_agriculture_perennial_irrigation") or context:character():faction():has_technology("rom_roman_civil_agriculture_seed_selection")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_religion_ceres_rome_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_ceres_rome", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_cybele ]]--

function r2_sp_anc_roman_religion_cybele_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and context:character():region():name() == "rom_asia_phrygia" and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_roman_religion_cybele_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_cybele", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_hercules ]]--

function r2_sp_anc_roman_religion_hercules_impl (context)
		return context:character():character_type("champion") and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_roman_religion_hercules_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_hercules", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_hercules_2 ]]--

function r2_sp_anc_roman_religion_hercules_2_impl (context)
		return context:character():character_type("champion") and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_roman_religion_hercules_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_hercules", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_juno ]]--

function r2_sp_anc_roman_religion_juno_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and context:character():region():name() == "rom_italia_latium" and not context:character():model():campaign_name("prologue_01")
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if r2_sp_anc_roman_religion_juno_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_juno", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_jupiter_1 ]]--

function r2_sp_anc_roman_religion_jupiter_1_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():battles_fought() >= 10 and context:character():battles_won() >= 10 and context:character():won_battle() and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_religion_jupiter_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_jupiter_1", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_jupiter_2 ]]--

function r2_sp_anc_roman_religion_jupiter_2_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_Jupiter_4") or context:character():region():building_exists("rome_religious_jupiter_4")) and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_religion_jupiter_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_jupiter_2", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_mars ]]--

function r2_sp_anc_roman_religion_mars_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():faction():at_war() and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_Mars_3") or context:character():region():building_exists("rome_religious_mars_3")) and context:character():model():turn_number() >= 25 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_religion_mars_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_mars", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_mercury ]]--

function r2_sp_anc_roman_religion_mercury_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and context:character():region():building_exists("rom_ROMAN_temple_Mercury_3") and context:character():model():turn_number() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_religion_mercury_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_mercury", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_neptune ]]--

function r2_sp_anc_roman_religion_neptune_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_Neptune_3") or context:character():region():building_exists("rome_religious_neptune_3")) and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_religion_neptune_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_neptune", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_pontifex ]]--

function r2_sp_anc_roman_religion_pontifex_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_Pantheon_5") or context:character():region():building_exists("rome_religious_jupiter_5")) and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_religion_pontifex_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_pontifex", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_saturn ]]--

function r2_sp_anc_roman_religion_saturn_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_outskirts_minor_grain_4") or context:character():region():building_exists("rome_grain_4")) and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_religion_saturn_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_saturn", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_victoria ]]--

function r2_sp_anc_roman_religion_victoria_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and context:character():battles_fought() >= 5 and context:character():battles_won() >= 5 and context:character():won_battle() and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_religion_victoria_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_victoria", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_religion_vulcan ]]--

function r2_sp_anc_roman_religion_vulcan_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_temple_minor_Vulcan_3") or context:character():region():building_exists("rom_ROMAN_temple_Vulcan_3") or context:character():region():building_exists("rome_religious_vulcan_3")) and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_religion_vulcan_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_religion_vulcan", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_slave_debtor ]]--

function r2_sp_anc_roman_slave_debtor_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_slave_3") or context:character():region():building_exists("rome_city_centre_slave_3")) and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_slave_debtor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_slave_debtor", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_snitch ]]--

function r2_sp_anc_roman_snitch_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_1") or context:character():region():building_exists("rome_city_centre_1")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_snitch_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_snitch", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_trade_plebian ]]--

function r2_sp_anc_roman_trade_plebian_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_trade_4") or context:character():region():building_exists("rome_town_centre_trade_4")) and context:character():has_ancillary("r2_sp_anc_roman_trade_posh") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_trade_plebian_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_trade_plebian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_trade_posh ]]--

function r2_sp_anc_roman_trade_posh_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony") and context:character():has_region() and (context:character():region():building_exists("rom_ROMAN_forum_trade_4") or context:character():region():building_exists("rome_town_centre_trade_4")) and context:character():has_ancillary("r2_sp_anc_roman_trade_plebian") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_roman_trade_posh_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_trade_posh", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_venator ]]--

function r2_sp_anc_roman_venator_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and ((context:character() == context:pending_battle():attacker() and character_has_unit_in_list_by_name(context:pending_battle():defender(), dogs_and_pigs_class_list)) or (context:character() == context:pending_battle():defender() and character_has_unit_in_list_by_name(context:pending_battle():attacker(), dogs_and_pigs_class_list)))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_venator_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_venator", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_veteran_legionnaire ]]--

function r2_sp_anc_roman_veteran_legionnaire_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and (context:character():faction():name() == "3c_gallicemp" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_rome") and ((context:character() == context:pending_battle():attacker() and context:pending_battle():attacker_battle_result() == "pyrrhic_victory") or (context:character() == context:pending_battle():defender() and context:pending_battle():defender_battle_result() == "pyrrhic_victory"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_roman_veteran_legionnaire_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_veteran_legionnaire", 25,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_winemaker_culturespread_gdpentertainment ]]--

function r2_sp_anc_roman_winemaker_culturespread_gdpentertainment_impl (context)
		return context:character():faction():has_technology("3c_gallicemp_civil_culture_hire_winemakers")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_winemaker_culturespread_gdpentertainment_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_winemaker_culturespread_gdpentertainment", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_winemaker_growth_gdpentertainment ]]--

function r2_sp_anc_roman_winemaker_growth_gdpentertainment_impl (context)
		return context:character():faction():has_technology("3c_gallicemp_civil_culture_hire_winemakers")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_winemaker_growth_gdpentertainment_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_winemaker_growth_gdpentertainment", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_winemaker_slaveunrest_culturespread ]]--

function r2_sp_anc_roman_winemaker_slaveunrest_culturespread_impl (context)
		return context:character():faction():has_technology("3c_gallicemp_civil_culture_hire_winemakers")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_winemaker_slaveunrest_culturespread_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_winemaker_slaveunrest_culturespread", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_roman_winemaker_slaveunrest_growth ]]--

function r2_sp_anc_roman_winemaker_slaveunrest_growth_impl (context)
		return context:character():faction():has_technology("3c_gallicemp_civil_culture_hire_winemakers")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_roman_winemaker_slaveunrest_growth_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_roman_winemaker_slaveunrest_growth", 100,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_sassanid_edessa_veteran ]]--

function r2_sp_anc_sassanid_edessa_veteran_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():faction():name() == "3c_sassanid" and context:character():region():name() == "emp_mesopotamia_edessa"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_sassanid_edessa_veteran_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_sassanid_edessa_veteran", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_sassanid_stuffed_roman_emperor ]]--

function r2_sp_anc_sassanid_stuffed_roman_emperor_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and context:character():model():campaign_name("main_3c") and context:character():faction():name() == "3c_sassanid" and ((context:character() == context:pending_battle():attacker() and context:pending_battle():defender():is_faction_leader()) or (context:character() == context:pending_battle():defender() and context:pending_battle():attacker():is_faction_leader())) and context:character():won_battle()
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_sassanid_stuffed_roman_emperor_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_sassanid_stuffed_roman_emperor", 50,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_army_dagger_1 ]]--

function r2_sp_anc_scythian_army_dagger_1_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_scythian_army_dagger_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_army_dagger", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_army_dagger_2 ]]--

function r2_sp_anc_scythian_army_dagger_2_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_scythian_army_dagger_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_army_dagger", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_army_dagger_3 ]]--

function r2_sp_anc_scythian_army_dagger_3_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and (context:character():region():name() == "rom_scythia_scythia" or context:character():region():name() == "rom_scythia_turan" or context:character():region():name() == "rom_scythia_usturt") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_scythian_army_dagger_3_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_army_dagger", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_army_lance ]]--

function r2_sp_anc_scythian_army_lance_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_military_warrior_code_plains_horsemanship") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_army_lance_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_army_lance", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_army_lance_bsc ]]--

function r2_sp_anc_scythian_army_lance_bsc_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and (context:character():faction():has_technology("rom_greek_military_tactics_advanced_cavalry_tactics") or context:character():faction():has_technology("rom_greek_military_tactics_pike_phalanx") or context:character():faction():has_technology("rom_greek_military_tactics_weapon_proficiency")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_army_lance_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_army_lance", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_blacksmith ]]--

function r2_sp_anc_scythian_blacksmith_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_tribal_economy_iron_tools") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_blacksmith_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_blacksmith", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_blacksmith_bsc ]]--

function r2_sp_anc_scythian_blacksmith_bsc_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():faction():has_technology("rom_greek_civil_agriculture_iron_tools") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_blacksmith_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_blacksmith", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_coin_mint ]]--

function r2_sp_anc_scythian_coin_mint_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_tribal_council_mint") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_coin_mint_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_coin_mint", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_coin_mint_bsc ]]--

function r2_sp_anc_scythian_coin_mint_bsc_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and (context:character():faction():has_technology("rom_greek_civil_economy_public_auction") or context:character():faction():has_technology("rom_greek_civil_economy_state_banking")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_coin_mint_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_coin_mint", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_eunuch ]]--

function r2_sp_anc_scythian_eunuch_impl (context)
		return char_is_general(context:character()) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():has_region() and (context:character():region():name() == "rom_scythia_scythia" or context:character():region():name() == "rom_scythia_turan" or context:character():region():name() == "rom_scythia_usturt") and (context:character():region():building_exists("rom_BARBARIAN_religious_nomad_1") or context:character():region():building_exists("barb_religious_nomad_1")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_scythian_eunuch_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_eunuch", 5,  context)
		end
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_eunuch", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_eunuch_bsc ]]--

function r2_sp_anc_scythian_eunuch_bsc_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():has_region() and (context:character():region():name() == "rom_scythia_scythia" or context:character():region():name() == "rom_scythia_turan" or context:character():region():name() == "rom_scythia_usturt") and context:character():region():building_exists("rom_HELLENIC_temple_1") and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_scythian_eunuch_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_eunuch", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_item_drinking_horn ]]--

function r2_sp_anc_scythian_item_drinking_horn_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and (context:character():region():name() == "rom_scythia_scythia" or context:character():region():name() == "rom_scythia_turan" or context:character():region():name() == "rom_scythia_usturt" or context:character():region():name() == "rom_ponto_caspia_cimmeria" or context:character():region():name() == "rom_ponto_caspia_didoya" or context:character():region():name() == "rom_ponto_caspia_oium" or context:character():region():name() == "rom_ponto_caspia_zyx" or context:character():region():name() == "rom_bosporus_maeotia" or context:character():region():name() == "rom_bosporus_sindica" or context:character():region():name() == "rom_bosporus_taurica" or context:character():region():name() == "rom_chorasmia_korasmia" or context:character():region():name() == "rom_transoxania_kangju" or context:character():region():name() == "rom_transoxania_sodgiana") and context:character():model():turn_number() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_scythian_item_drinking_horn_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_item_drinking_horn", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_item_gold_amulet ]]--

function r2_sp_anc_scythian_item_gold_amulet_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("general")) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_tribal_council_royal_smiths") and context:character():model():turn_number() >= 20 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_item_gold_amulet_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_item_gold_amulet", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_item_gold_brooch ]]--

function r2_sp_anc_scythian_item_gold_brooch_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("general")) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_tribal_council_royal_smiths") and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_item_gold_brooch_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_item_gold_brooch", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_item_gold_buckle ]]--

function r2_sp_anc_scythian_item_gold_buckle_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("general")) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_tribal_council_royal_smiths") and context:character():model():turn_number() >= 40 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_item_gold_buckle_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_item_gold_buckle", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_item_severed_head ]]--

function r2_sp_anc_scythian_item_severed_head_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():fought_in_battle() and context:character():won_battle() and (char_is_defender(context:character()) or char_is_attacker(context:character())) and (defender_victory(context:character():model():pending_battle()) or attacker_victory(context:character():model():pending_battle())) and (context:character():model():pending_battle():percentage_of_defender_killed() >= 0.75 or context:character():model():pending_battle():percentage_of_attacker_killed() >= 0.75) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_scythian_item_severed_head_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_item_severed_head", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_item_severed_head_bsc ]]--

function r2_sp_anc_scythian_item_severed_head_bsc_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():fought_in_battle() and context:character():won_battle() and (char_is_defender(context:character()) or char_is_attacker(context:character())) and (defender_victory(context:character():model():pending_battle()) or attacker_victory(context:character():model():pending_battle())) and (context:character():model():pending_battle():percentage_of_defender_killed() >= 0.75 or context:character():model():pending_battle():percentage_of_attacker_killed() >= 0.75) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_scythian_item_severed_head_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_item_severed_head", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_metallurgist ]]--

function r2_sp_anc_scythian_metallurgist_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_tribal_council_cupellation_furnace") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_metallurgist_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_metallurgist", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_mystic ]]--

function r2_sp_anc_scythian_mystic_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_tribal_council_linden_grove") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_mystic_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_mystic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_mystic_bsc ]]--

function r2_sp_anc_scythian_mystic_bsc_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():faction():has_technology("rom_HELLENIC_temple_1") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_mystic_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_mystic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_old_man ]]--

function r2_sp_anc_scythian_old_man_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():has_trait("r2_sp_trait_all_ambusher_bad") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_scythian_old_man_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_old_man", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_old_man_bsc ]]--

function r2_sp_anc_scythian_old_man_bsc_impl (context)
		return char_is_general_with_army(context:character()) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():has_trait("r2_sp_trait_all_ambusher_bad") and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_scythian_old_man_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_old_man", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_trader_cattle ]]--

function r2_sp_anc_scythian_trader_cattle_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_top_sheep_husbandry") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_trader_cattle_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_trader_cattle", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_trader_cattle_bsc ]]--

function r2_sp_anc_scythian_trader_cattle_bsc_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():faction():has_technology("rom_greek_civil_economy_livestock_tax") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_trader_cattle_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_trader_cattle", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_trader_grain ]]--

function r2_sp_anc_scythian_trader_grain_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and context:character():faction():subculture() == "sc_rom_barb_east" and (context:character():faction():has_technology("rom_nomad_civil_tribal_economy_fertilisation") or context:character():faction():has_technology("rom_nomad_civil_tribal_economy_crop_rotation")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_trader_grain_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_trader_grain", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_trader_grain_bsc ]]--

function r2_sp_anc_scythian_trader_grain_bsc_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():faction():has_technology("rom_greek_civil_economy_set_grain_prices") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_trader_grain_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_trader_grain", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_trader_skins ]]--

function r2_sp_anc_scythian_trader_skins_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_tribal_economy_animal_husbandry") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_trader_skins_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_trader_skins", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_trader_skins_bsc ]]--

function r2_sp_anc_scythian_trader_skins_bsc_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():faction():has_technology("rom_greek_civil_agriculture_animal_husbandry") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_trader_skins_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_trader_skins", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_trader_slaves ]]--

function r2_sp_anc_scythian_trader_slaves_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and context:character():faction():subculture() == "sc_rom_barb_east" and context:character():faction():has_technology("rom_nomad_civil_tribal_economy_intensified_production") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_trader_slaves_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_trader_slaves", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_scythian_trader_slaves_bsc ]]--

function r2_sp_anc_scythian_trader_slaves_bsc_impl (context)
		return (context:character():character_type("general") or context:character():character_type("dignitary")) and (context:character():faction():name() == "rom_cimmeria" or context:character():faction():name() == "rom_colchis") and context:character():faction():has_technology("rom_greek_civil_economy_public_auction") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_scythian_trader_slaves_bsc_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_scythian_trader_slaves", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_seleucid_eastern_army_elephant_expert ]]--

function r2_sp_anc_seleucid_eastern_army_elephant_expert_impl (context)
		return char_is_general_with_army(context:character()) and context:character():faction():name() == "rom_seleucid" and context:character():faction():has_technology("rom_seleucid_military_management_elephant_trading") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_seleucid_eastern_army_elephant_expert_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_seleucid_eastern_army_elephant_expert", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banacaces ]]--

function r2_sp_anc_silly_banacaces_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and context:character():faction():name() == "rom_parthia" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banacaces_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banacaces", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banacaces_2 ]]--

function r2_sp_anc_silly_banacaces_2_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and context:character():faction():name() == "rom_parthia" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banacaces_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banacaces", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banacix ]]--

function r2_sp_anc_silly_banacix_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and context:character():faction():name() == "rom_arverni" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banacix_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banacix", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banacix_2 ]]--

function r2_sp_anc_silly_banacix_2_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and context:character():faction():name() == "rom_arverni" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banacix_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banacix", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banacus ]]--

function r2_sp_anc_silly_banacus_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banacus_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banacus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banacus_2 ]]--

function r2_sp_anc_silly_banacus_2_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and (context:character():faction():name() == "rom_rome" or context:character():faction():name() == "pun_rome" or context:character():faction():name() == "gaul_rome" or context:character():faction():name() == "emp_octavian" or context:character():faction():name() == "emp_lepidus" or context:character():faction():name() == "emp_pompey" or context:character():faction():name() == "emp_antony" or context:character():faction():name() == "3c_rome" or context:character():faction():name() == "3c_palmyra" or context:character():faction():name() == "3c_gallicemp") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banacus_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banacus", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banakon ]]--

function r2_sp_anc_silly_banakon_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and (context:character():faction():name() == "rom_seleucid" or context:character():faction():name() == "rom_ptolemaics" or context:character():faction():name() == "rom_macedon" or context:character():faction():name() == "rom_pontus") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banakon_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banakon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banakon_2 ]]--

function r2_sp_anc_silly_banakon_2_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and (context:character():faction():name() == "rom_seleucid" or context:character():faction():name() == "rom_ptolemaics" or context:character():faction():name() == "rom_macedon" or context:character():faction():name() == "rom_pontus") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banakon_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banakon", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banaqart ]]--

function r2_sp_anc_silly_banaqart_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and context:character():faction():name() == "rom_carthage" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banaqart_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banaqart", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_banaqart_2 ]]--

function r2_sp_anc_silly_banaqart_2_impl (context)
		return (context:character():character_type("champion") or context:character():character_type("dignitary") or context:character():character_type("spy")) and context:character():faction():name() == "rom_carthage" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_silly_banaqart_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_banaqart", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_time_tunnel_1 ]]--

function r2_sp_anc_silly_time_tunnel_1_impl (context)
		return char_is_general(context:character()) and context:character():has_ancillary("r2_sp_anc_silly_time_tunnel_2") and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_silly_time_tunnel_1_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_time_tunnel_1", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_silly_time_tunnel_2 ]]--

function r2_sp_anc_silly_time_tunnel_2_impl (context)
		return char_is_general(context:character()) and context:character():has_ancillary("r2_sp_anc_silly_time_tunnel_1") and context:character():model():turn_number() >= 200 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if r2_sp_anc_silly_time_tunnel_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_silly_time_tunnel_2", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_army_club ]]--

function r2_sp_anc_thracian_army_club_impl (context)
		return context:character():character_type("champion") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and context:character():has_region() and (context:character():region():name() == "rom_thracia_thracia" or context:character():region():name() == "rom_thracia_moesia" or context:character():region():name() == "rom_thracia_dardania" or context:character():region():name() == "rom_thracia_byzantion") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if r2_sp_anc_thracian_army_club_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_army_club", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_army_club_2 ]]--

function r2_sp_anc_thracian_army_club_2_impl (context)
		return context:character():character_type("champion") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_settlement" or context:ability() == "hinder_province" or context:ability() == "passive_ability" or context:ability() == "assist_province") and (context:mission_result_success() or context:mission_result_critial_success()) and context:character():has_region() and (context:character():region():name() == "rom_thracia_thracia" or context:character():region():name() == "rom_thracia_moesia" or context:character():region():name() == "rom_thracia_dardania" or context:character():region():name() == "rom_thracia_byzantion") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if r2_sp_anc_thracian_army_club_2_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_army_club", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_army_shield ]]--

function r2_sp_anc_thracian_army_shield_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():has_region() and (context:character():region():name() == "rom_thracia_thracia" or context:character():region():name() == "rom_thracia_moesia" or context:character():region():name() == "rom_thracia_dardania" or context:character():region():name() == "rom_thracia_byzantion") and not context:character():has_ancillary("r2_sp_anc_thracian_army_spear") and not context:character():has_ancillary("r2_sp_anc_thracian_army_sword") and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_thracian_army_shield_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_army_shield", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_army_spear ]]--

function r2_sp_anc_thracian_army_spear_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():has_region() and (context:character():region():name() == "rom_thracia_thracia" or context:character():region():name() == "rom_thracia_moesia" or context:character():region():name() == "rom_thracia_dardania" or context:character():region():name() == "rom_thracia_byzantion") and not context:character():has_ancillary("r2_sp_anc_thracian_army_shield") and not context:character():has_ancillary("r2_sp_anc_thracian_army_sword") and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_thracian_army_spear_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_army_spear", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_army_sword ]]--

function r2_sp_anc_thracian_army_sword_impl (context)
		return char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():has_region() and (context:character():region():name() == "rom_thracia_thracia" or context:character():region():name() == "rom_thracia_moesia" or context:character():region():name() == "rom_thracia_dardania" or context:character():region():name() == "rom_thracia_byzantion") and not context:character():has_ancillary("r2_sp_anc_thracian_army_shield") and not context:character():has_ancillary("r2_sp_anc_thracian_army_spear") and not context:character():model():campaign_name("prologue_01") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_thracian_army_sword_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_army_sword", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_item_cap ]]--

function r2_sp_anc_thracian_item_cap_impl (context)
		return context:character():character_type("champion") and context:character():has_region() and (context:character():region():name() == "rom_scythia_scythia" or context:character():region():name() == "rom_scythia_turan" or context:character():region():name() == "rom_scythia_usturt") and context:character():model():turn_number() >= 25 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_thracian_item_cap_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_item_cap", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_item_cloak ]]--

function r2_sp_anc_thracian_item_cloak_impl (context)
		return char_is_general_with_army(context:character()) and context:character():has_region() and (context:character():region():name() == "rom_thracia_byzantion" or context:character():region():name() == "rom_thracia_dardania" or context:character():region():name() == "rom_thracia_moesia" or context:character():region():name() == "rom_thracia_thracia") and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_thracian_item_cloak_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_item_cloak", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_religion_bendis ]]--

function r2_sp_anc_thracian_religion_bendis_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_odryssia" or context:character():faction():name() == "rom_getae" or context:character():faction():name() == "emp_dacia") and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_religious_dacian_bendis_4") or context:character():region():building_exists("rom_BARBARIAN_religious_thracian_bendis_4") or context:character():region():building_exists("barb_religious_thrace_bendis_4")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_thracian_religion_bendis_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_religion_bendis", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_religion_darzalas ]]--

function r2_sp_anc_thracian_religion_darzalas_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_getae" or context:character():faction():name() == "emp_dacia") and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_religious_dacian_derzelas_4") or context:character():region():building_exists("barb_religious_dacian_derzerlas_4")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_thracian_religion_darzalas_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_religion_darzalas", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_thracian_religion_hebeleysis ]]--

function r2_sp_anc_thracian_religion_hebeleysis_impl (context)
		return char_is_general(context:character()) and (context:character():faction():name() == "rom_getae" or context:character():faction():name() == "emp_dacia") and context:character():has_region() and (context:character():region():building_exists("rom_BARBARIAN_religious_dacian_derzelas_4") or context:character():region():building_exists("barb_religious_dacian_derzerlas_4")) and context:character():model():turn_number() >= 5 and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if r2_sp_anc_thracian_religion_hebeleysis_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("r2_sp_anc_thracian_religion_hebeleysis", 5,  context)
		end
		return true
	end
	return false
end

--[[ rr2_sp_anc_barbarian_priest ]]--

function rr2_sp_anc_barbarian_priest_impl (context)
		return char_is_general(context:character()) and context:character():faction():culture() == "rom_Barbarian" and (context:character():faction():has_technology("rom_briton_civil_druidism_sacred_grove") or context:character():faction():has_technology("rom_dlc_gaul_celtic_politics_druids_1_sacred_grove") or context:character():faction():has_technology("rom_german_civil_druidism_sacred_grove") or context:character():faction():has_technology("rom_gaul_civil_druidism_knowledge_of_the_oak") or context:character():faction():has_technology("rom_iberian_civil_druidism_sacred_grove")) and not context:character():model():campaign_name("prologue_01")
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if rr2_sp_anc_barbarian_priest_impl(context) then
		if conditions.DateInRange(-10000, 10000, context) then 
			effect.ancillary("rr2_sp_anc_barbarian_priest", 5,  context)
		end
		return true
	end
	return false
end

