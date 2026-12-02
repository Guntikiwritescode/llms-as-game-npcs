--[[
Automatically generated via export from C:/Users/chris_g\DaVE_local\rome2/raw_data/db
Edit manually at your own risk
--]]

module(..., package.seeall)

events = require "data.lua_scripts.events"
-- Ancillary Declarations

--[[ r2_sp_anc_all_army_hero_berber_trigger ]]--

function r2_sp_anc_all_army_hero_berber_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and (conditions.CharacterInRegion("rom_mauretania_tingitana", context) or conditions.CharacterInRegion("rom_mauretania_numidia", context) or conditions.CharacterInRegion("rom_mauretania_atlas", context) or conditions.CharacterInRegion("rom_mauretania_gaetulia", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_hero_berber_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_army_hero_berber", 20,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_hero_saviour_trigger ]]--

function r2_sp_anc_all_army_hero_saviour_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CommanderFoughtInBattle(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_hero_saviour_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_army_hero_saviour", 10,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_horse_numidian_trigger ]]--

function r2_sp_anc_all_army_master_horse_numidian_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and (conditions.CharacterInRegion("rom_mauretania_tingitana", context) or conditions.CharacterInRegion("rom_mauretania_numidia", context) or conditions.CharacterInRegion("rom_mauretania_atlas", context) or conditions.CharacterInRegion("rom_mauretania_gaetulia", context) or conditions.CharacterInRegion("rom_africa_byzacium", context) or conditions.CharacterInRegion("rom_africa_syrtis", context) or conditions.CharacterInRegion("rom_africa_tripolis", context) or conditions.CharacterInRegion("rom_africa_zeugitana", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_master_horse_numidian_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_horse_numidian", 20,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_hunter_trigger ]]--

function r2_sp_anc_all_army_master_hunter_trigger_impl (context)
		return conditions.CharacterType("general", context) and not conditions.InSettlement(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_army_master_hunter_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_hunter", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_hunter_trouble_trigger ]]--

function r2_sp_anc_all_army_master_hunter_trouble_trigger_impl (context)
		return conditions.CharacterType("general", context) and not conditions.InSettlement(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_army_master_hunter_trouble_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_hunter_trouble", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_master_siege_engineer_trigger ]]--

function r2_sp_anc_all_army_master_siege_engineer_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.OffensiveSiegesWon(10, context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_army_master_siege_engineer_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_army_master_siege_engineer", 20,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_army_scout_desert_arabian_trigger ]]--

function r2_sp_anc_all_army_scout_desert_arabian_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Eastern", context) and (conditions.CharacterInRegion("rom_arabia_felix_himyar", context) or conditions.CharacterInRegion("rom_arabia_felix_maka", context) or conditions.CharacterInRegion("rom_arabia_felix_saba", context) or conditions.CharacterInRegion("rom_arabia_magna_dilmun", context) or conditions.CharacterInRegion("rom_arabia_magna_kedar", context) or conditions.CharacterInRegion("rom_arabia_magna_lathrippa", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_army_scout_desert_arabian_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_army_scout_desert_arabian", 10,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_family_aunt_bully_trigger ]]--

function r2_sp_anc_all_family_aunt_bully_trigger_impl (context)
		return  true
end 

events.CharacterCandidateBecomesMinister[#events.CharacterCandidateBecomesMinister+1] =
function (context)
	if r2_sp_anc_all_family_aunt_bully_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_family_aunt_bully", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_family_mum_in_law_evil_trigger ]]--

function r2_sp_anc_all_family_mum_in_law_evil_trigger_impl (context)
		return  true
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if r2_sp_anc_all_family_mum_in_law_evil_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_family_mum_in_law_evil", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_family_mum_mental_trigger ]]--

function r2_sp_anc_all_family_mum_mental_trigger_impl (context)
		return  true
end 

events.CharacterComesOfAge[#events.CharacterComesOfAge+1] =
function (context)
	if r2_sp_anc_all_family_mum_mental_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_family_mum_mental", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_govt_merchant_adventurer_trigger ]]--

function r2_sp_anc_all_govt_merchant_adventurer_trigger_impl (context)
		return conditions.CharacterType("champion", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_govt_merchant_adventurer_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_govt_merchant_adventurer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_govt_money_treasurer_trigger ]]--

function r2_sp_anc_all_govt_money_treasurer_trigger_impl (context)
		return conditions.CharacterType("minister", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_govt_money_treasurer_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_govt_money_treasurer", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_healer_quack_trigger ]]--

function r2_sp_anc_all_house_healer_quack_trigger_impl (context)
		return conditions.CharacterType("minister", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_healer_quack_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_house_healer_quack", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_honest_man_trigger ]]--

function r2_sp_anc_all_house_honest_man_trigger_impl (context)
		return conditions.CharacterType("minister", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_honest_man_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_house_honest_man", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_old_man_1_trigger ]]--

function r2_sp_anc_all_house_old_man_1_trigger_impl (context)
		return conditions.CharacterType("minister", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_old_man_1_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_house_old_man_1", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_old_man_2_trigger ]]--

function r2_sp_anc_all_house_old_man_2_trigger_impl (context)
		return conditions.CharacterType("minister", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_old_man_2_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_house_old_man_2", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_house_wise_man_trigger ]]--

function r2_sp_anc_all_house_wise_man_trigger_impl (context)
		return conditions.CharacterType("minister", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_house_wise_man_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_house_wise_man", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_army_bow_parthian_trigger ]]--

function r2_sp_anc_all_item_army_bow_parthian_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Eastern", context) and (conditions.CharacterInRegion("rom_parthia_astauene", context) or conditions.CharacterInRegion("rom_parthia_hyrcania", context) or conditions.CharacterInRegion("rom_parthia_parthia", context) or conditions.CharacterInRegion("rom_parthia_traxiane", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_item_army_bow_parthian_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_item_army_bow_parthian", 10,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_disguise_leper_trigger ]]--

function r2_sp_anc_all_item_disguise_leper_trigger_impl (context)
		return conditions.CharacterType("spy", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_item_disguise_leper_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_item_disguise_leper", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_disguise_vestal_trigger ]]--

function r2_sp_anc_all_item_disguise_vestal_trigger_impl (context)
		return conditions.CharacterType("spy", context) and not conditions.CharacterFactionName("rom_rome", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_item_disguise_vestal_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_item_disguise_vestal", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_falx_trigger ]]--

function r2_sp_anc_all_item_falx_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and (conditions.CharacterInRegion("rom_dacia_bastarnia", context) or conditions.CharacterInRegion("rom_dacia_dacia_inferior", context) or conditions.CharacterInRegion("rom_dacia_dacia_superior", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_item_falx_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_item_falx", 10,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_glasses_trigger ]]--

function r2_sp_anc_all_item_glasses_trigger_impl (context)
		return conditions.CharacterType("dignitary", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_item_glasses_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_item_glasses", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_item_shield_practice_trigger ]]--

function r2_sp_anc_all_item_shield_practice_trigger_impl (context)
		return conditions.CharacterType("champion", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_item_shield_practice_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_item_shield_practice", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_magician_trigger ]]--

function r2_sp_anc_all_magic_magician_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_magician_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_magician", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_magus_east_trigger ]]--

function r2_sp_anc_all_magic_magus_east_trigger_impl (context)
		return conditions.CharacterType("dignitary", context) and (conditions.CharacterInRegion("rom_parthia_astauene", context) or conditions.CharacterInRegion("rom_parthia_hyrcania", context) or conditions.CharacterInRegion("rom_parthia_parthia", context) or conditions.CharacterInRegion("rom_parthia_traxiane", context) or conditions.CharacterInRegion("rom_bactria_baktria", context) or conditions.CharacterInRegion("rom_bactria_tocharia", context) or conditions.CharacterInRegion("rom_gedrosia_rhambacia", context) or conditions.CharacterInRegion("rom_mesopotamia_athura", context) or conditions.CharacterInRegion("rom_mesopotamia_babylonia", context) or conditions.CharacterInRegion("rom_mesopotamia_mesene", context) or conditions.CharacterInRegion("rom_mesopotamia_osroene", context) or conditions.CharacterInRegion("rom_syria_aram", context) or conditions.CharacterInRegion("rom_syria_eremos_syria", context) or conditions.CharacterInRegion("rom_syria_phonecia", context) or conditions.CharacterInRegion("rom_syria_syria", context) or conditions.CharacterInRegion("rom_nabataea_havilah", context) or conditions.CharacterInRegion("rom_nabataea_iudaea", context) or conditions.CharacterInRegion("rom_nabataea_jordan", context) or conditions.CharacterInRegion("rom_nabataea_lihyan", context) or conditions.CharacterInRegion("rom_arabia_felix_himyar", context) or conditions.CharacterInRegion("rom_arabia_felix_maka", context) or conditions.CharacterInRegion("rom_arabia_felix_saba", context) or conditions.CharacterInRegion("rom_arabia_magna_dilmun", context) or conditions.CharacterInRegion("rom_arabia_magna_kedar", context) or conditions.CharacterInRegion("rom_arabia_magna_lathrippa", context) or conditions.CharacterInRegion("rom_carmania_eremos_karmania", context) or conditions.CharacterInRegion("rom_carmania_karmania", context) or conditions.CharacterInRegion("rom_gedrosia_gedrosia", context) or conditions.CharacterInRegion("rom_gedrosia_rhambacia", context) or conditions.CharacterInRegion("rom_aria_aria", context) or conditions.CharacterInRegion("rom_aria_drangiana", context) or conditions.CharacterInRegion("rom_aria_margiana", context) or conditions.CharacterInRegion("rom_bactria_tocharia", context) or conditions.CharacterInRegion("rom_arachosia_arachosia", context) or conditions.CharacterInRegion("rom_arachosia_paropamisadae", context) or conditions.CharacterInRegion("rom_media_magna_atropatene", context) or conditions.CharacterInRegion("rom_media_magna_media", context) or conditions.CharacterInRegion("rom_media_magna_rhagau", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_magus_east_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_magus_east", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_soothsayer_1_trigger ]]--

function r2_sp_anc_all_magic_soothsayer_1_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_soothsayer_1_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_soothsayer_1", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_soothsayer_2_trigger ]]--

function r2_sp_anc_all_magic_soothsayer_2_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_soothsayer_2_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_soothsayer_2", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_1_medical_trigger ]]--

function r2_sp_anc_all_magic_witch_1_medical_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_witch_1_medical_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_1_medical", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_2_fertility_trigger ]]--

function r2_sp_anc_all_magic_witch_2_fertility_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_witch_2_fertility_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_2_fertility", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_3_advisor_trigger ]]--

function r2_sp_anc_all_magic_witch_3_advisor_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_witch_3_advisor_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_3_advisor", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_4_celt_trigger ]]--

function r2_sp_anc_all_magic_witch_4_celt_trigger_impl (context)
		return conditions.CharacterType("general", context) and (conditions.CharacterInRegion("rom_aquitania_aquitania", context) or conditions.CharacterInRegion("rom_aquitania_gergovia", context) or conditions.CharacterInRegion("rom_aquitania_pictavis", context) or conditions.CharacterInRegion("rom_celtica_aremorica", context) or conditions.CharacterInRegion("rom_celtica_lugdunensis", context) or conditions.CharacterInRegion("rom_celtica_lutetia", context) or conditions.CharacterInRegion("rom_belgica_arduenna_silva", context) or conditions.CharacterInRegion("rom_belgica_silva_carbonaria", context) or conditions.CharacterInRegion("rom_caledonia_et_hibernia_caledonia", context) or conditions.CharacterInRegion("rom_caledonia_et_hibernia_hibernia", context) or conditions.CharacterInRegion("rom_britannia_dumnonia", context) or conditions.CharacterInRegion("rom_britannia_brigantia", context) or conditions.CharacterInRegion("rom_britannia_britannia", context) or conditions.CharacterInRegion("rom_britannia_demetia", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_witch_4_celt_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_4_celt", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_5_killer_trigger ]]--

function r2_sp_anc_all_magic_witch_5_killer_trigger_impl (context)
		return conditions.CharacterType("spy", context) 
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_witch_5_killer_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_5_killer", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_magic_witch_6_fake_trigger ]]--

function r2_sp_anc_all_magic_witch_6_fake_trigger_impl (context)
		return conditions.CharacterType("spy", context) and (conditions.CharacterFactionName("rom_brigantes", context) or conditions.CharacterFactionName("rom_caledones", context) or conditions.CharacterFactionName("rom_demetae", context) or conditions.CharacterFactionName("rom_dumnonii", context) or conditions.CharacterFactionName("rom_ebdani", context) or conditions.CharacterFactionName("rom_iceni", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_magic_witch_6_fake_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_magic_witch_6_fake", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_medic_heal_all_trigger ]]--

function r2_sp_anc_all_medic_heal_all_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CommanderFoughtInBattle(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_medic_heal_all_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_medic_heal_all", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_medic_herbalist_trigger ]]--

function r2_sp_anc_all_medic_herbalist_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_medic_herbalist_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_medic_herbalist", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_misc_who_trigger ]]--

function r2_sp_anc_all_misc_who_trigger_impl (context)
		return conditions.CharacterType("dignitary", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_misc_who_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_misc_who", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_barbarian_trigger ]]--

function r2_sp_anc_all_mistress_barbarian_trigger_impl (context)
		return conditions.CharacterType("general", context) and (conditions.CharacterInRegion("rom_germania_minor_germania_inferior", context) or conditions.CharacterInRegion("rom_germania_minor_germania_superior", context) or conditions.CharacterInRegion("rom_magna_germania_frisia", context) or conditions.CharacterInRegion("rom_magna_germania_silva_bacenis", context) or conditions.CharacterInRegion("rom_magna_germania_silva_nigra", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_mistress_barbarian_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_barbarian", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_berber_trigger ]]--

function r2_sp_anc_all_mistress_berber_trigger_impl (context)
		return conditions.CharacterType("general", context) and (conditions.CharacterInRegion("rom_mauretania_tingitana", context) or conditions.CharacterInRegion("rom_mauretania_numidia", context) or conditions.CharacterInRegion("rom_mauretania_atlas", context) or conditions.CharacterInRegion("rom_mauretania_gaetulia", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_mistress_berber_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_berber", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_civilized_trigger ]]--

function r2_sp_anc_all_mistress_civilized_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and (conditions.CharacterFoughtCulture("rom_Roman", context) or conditions.CharacterFoughtCulture("rom_Hellenistic", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_mistress_civilized_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_civilized", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_dancer_trigger ]]--

function r2_sp_anc_all_mistress_dancer_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Eastern", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_mistress_dancer_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_dancer", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_floozy_trigger ]]--

function r2_sp_anc_all_mistress_floozy_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_mistress_floozy_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_floozy", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_mistress_skilled_trigger ]]--

function r2_sp_anc_all_mistress_skilled_trigger_impl (context)
		return (conditions.CharacterType("general", context) or conditions.CharacterType("dignitary", context)) and (conditions.CharacterCultureType("rom_Roman", context) or conditions.CharacterCultureType("rom_Hellenistic", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_mistress_skilled_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_mistress_skilled", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_fisherman_wise_trigger ]]--

function r2_sp_anc_all_navy_fisherman_wise_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.IsAdmiral(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_navy_fisherman_wise_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_navy_fisherman_wise", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_master_pilot_1_trigger ]]--

function r2_sp_anc_all_navy_master_pilot_1_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.IsAdmiral(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_navy_master_pilot_1_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_navy_master_pilot_1", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_master_pilot_trigger ]]--

function r2_sp_anc_all_navy_master_pilot_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.IsAdmiral(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_navy_master_pilot_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_navy_master_pilot", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_master_seaman_trigger ]]--

function r2_sp_anc_all_navy_master_seaman_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.IsAdmiral(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_navy_master_seaman_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_navy_master_seaman", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_pirate_reformed_trigger ]]--

function r2_sp_anc_all_navy_pirate_reformed_trigger_impl (context)
		return conditions.CharacterType("general", context) and (conditions.CharacterInRegion("rom_galatia_et_cappadocia_cappadocia", context) or conditions.CharacterInRegion("rom_asia_rhodes", context) or conditions.CharacterInRegion("rom_cilicia_cilicia", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_navy_pirate_reformed_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_navy_pirate_reformed", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_navy_pirate_trigger ]]--

function r2_sp_anc_all_navy_pirate_trigger_impl (context)
		return conditions.CharacterType("general", context) and (conditions.CharacterInRegion("rom_galatia_et_cappadocia_cappadocia", context) or conditions.CharacterInRegion("rom_asia_rhodes", context) or conditions.CharacterInRegion("rom_cilicia_cilicia", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_navy_pirate_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_navy_pirate", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_one_eyed_veteran_trigger ]]--

function r2_sp_anc_all_one_eyed_veteran_trigger_impl (context)
		return conditions.CharacterType("general", context) and false
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_one_eyed_veteran_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_one_eyed_veteran", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_bear_trigger ]]--

function r2_sp_anc_all_pet_bear_trigger_impl (context)
		return conditions.CharacterType("champion", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_pet_bear_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_pet_bear", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_dog_hunting_trigger ]]--

function r2_sp_anc_all_pet_dog_hunting_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_pet_dog_hunting_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_pet_dog_hunting", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_jackdaw_trigger ]]--

function r2_sp_anc_all_pet_jackdaw_trigger_impl (context)
		return conditions.CharacterType("general", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_pet_jackdaw_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_pet_jackdaw", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_monkey_escape_trigger ]]--

function r2_sp_anc_all_pet_monkey_escape_trigger_impl (context)
		return conditions.CharacterType("spy", context) and not conditions.CharacterCultureType("rom_Barbarian", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_pet_monkey_escape_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_pet_monkey_escape", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_monkey_thief_trigger ]]--

function r2_sp_anc_all_pet_monkey_thief_trigger_impl (context)
		return conditions.CharacterType("spy", context) and not conditions.CharacterCultureType("rom_Barbarian", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_pet_monkey_thief_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_pet_monkey_thief", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_sheep_trigger ]]--

function r2_sp_anc_all_pet_sheep_trigger_impl (context)
		return conditions.CharacterType("general", context) and (conditions.CharacterInRegion("rom_britannia_demetia", context) or conditions.CharacterInRegion("rom_britannia_brigantia", context)) and not conditions.CharacterCultureType("rom_Barbarian", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_pet_sheep_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_pet_sheep", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_pet_snake_trigger ]]--

function r2_sp_anc_all_pet_snake_trigger_impl (context)
		return conditions.CharacterType("general", context) and (conditions.CharacterInRegion("rom_aegyptos_ta_abt", context) or conditions.CharacterInRegion("rom_aegyptos_ta_ament", context) or conditions.CharacterInRegion("rom_aegyptos_ta_mehu", context) or conditions.CharacterInRegion("rom_aegyptos_ta_shemau", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_pet_snake_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_pet_snake", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_religion_cultist_secret_trigger ]]--

function r2_sp_anc_all_religion_cultist_secret_trigger_impl (context)
		return conditions.CharacterType("minister", context) and not conditions.CharacterCultureType("rom_Barbarian", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_religion_cultist_secret_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_religion_cultist_secret", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_religion_prophet_desert_1_trigger ]]--

function r2_sp_anc_all_religion_prophet_desert_1_trigger_impl (context)
		return conditions.CharacterType("minister", context) and (conditions.CharacterInRegion("rom_arabia_felix_himyar", context) or conditions.CharacterInRegion("rom_arabia_felix_maka", context) or conditions.CharacterInRegion("rom_arabia_felix_saba", context) or conditions.CharacterInRegion("rom_arabia_magna_dilmun", context) or conditions.CharacterInRegion("rom_arabia_magna_kedar", context) or conditions.CharacterInRegion("rom_arabia_magna_lathrippa", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_religion_prophet_desert_1_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_religion_prophet_desert_1", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_religion_prophet_desert_2_trigger ]]--

function r2_sp_anc_all_religion_prophet_desert_2_trigger_impl (context)
		return conditions.CharacterType("minister", context) and (conditions.CharacterInRegion("rom_arabia_felix_himyar", context) or conditions.CharacterInRegion("rom_arabia_felix_maka", context) or conditions.CharacterInRegion("rom_arabia_felix_saba", context) or conditions.CharacterInRegion("rom_arabia_magna_dilmun", context) or conditions.CharacterInRegion("rom_arabia_magna_kedar", context) or conditions.CharacterInRegion("rom_arabia_magna_lathrippa", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_religion_prophet_desert_2_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_religion_prophet_desert_2", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_religion_prophet_mad_trigger ]]--

function r2_sp_anc_all_religion_prophet_mad_trigger_impl (context)
		return conditions.CharacterType("minister", context) and (conditions.CharacterInRegion("rom_parthia_astauene", context) or conditions.CharacterInRegion("rom_parthia_hyrcania", context) or conditions.CharacterInRegion("rom_parthia_parthia", context) or conditions.CharacterInRegion("rom_parthia_traxiane", context) or conditions.CharacterInRegion("rom_bactria_baktria", context) or conditions.CharacterInRegion("rom_bactria_tocharia", context) or conditions.CharacterInRegion("rom_gedrosia_rhambacia", context) or conditions.CharacterInRegion("rom_mesopotamia_athura", context) or conditions.CharacterInRegion("rom_mesopotamia_babylonia", context) or conditions.CharacterInRegion("rom_mesopotamia_mesene", context) or conditions.CharacterInRegion("rom_mesopotamia_osroene", context) or conditions.CharacterInRegion("rom_syria_aram", context) or conditions.CharacterInRegion("rom_syria_eremos_syria", context) or conditions.CharacterInRegion("rom_syria_phonecia", context) or conditions.CharacterInRegion("rom_syria_syria", context) or conditions.CharacterInRegion("rom_nabataea_havilah", context) or conditions.CharacterInRegion("rom_nabataea_iudaea", context) or conditions.CharacterInRegion("rom_nabataea_jordan", context) or conditions.CharacterInRegion("rom_nabataea_lihyan", context) or conditions.CharacterInRegion("rom_arabia_felix_himyar", context) or conditions.CharacterInRegion("rom_arabia_felix_maka", context) or conditions.CharacterInRegion("rom_arabia_felix_saba", context) or conditions.CharacterInRegion("rom_arabia_magna_dilmun", context) or conditions.CharacterInRegion("rom_arabia_magna_kedar", context) or conditions.CharacterInRegion("rom_arabia_magna_lathrippa", context) or conditions.CharacterInRegion("rom_carmania_eremos_karmania", context) or conditions.CharacterInRegion("rom_carmania_karmania", context) or conditions.CharacterInRegion("rom_gedrosia_gedrosia", context) or conditions.CharacterInRegion("rom_gedrosia_rhambacia", context) or conditions.CharacterInRegion("rom_aria_aria", context) or conditions.CharacterInRegion("rom_aria_drangiana", context) or conditions.CharacterInRegion("rom_aria_margiana", context) or conditions.CharacterInRegion("rom_bactria_tocharia", context) or conditions.CharacterInRegion("rom_arachosia_arachosia", context) or conditions.CharacterInRegion("rom_arachosia_paropamisadae", context) or conditions.CharacterInRegion("rom_media_magna_atropatene", context) or conditions.CharacterInRegion("rom_media_magna_media", context) or conditions.CharacterInRegion("rom_media_magna_rhagau", context))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_religion_prophet_mad_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_religion_prophet_mad", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_religion_secret_dreadful_trigger ]]--

function r2_sp_anc_all_religion_secret_dreadful_trigger_impl (context)
		return conditions.CharacterType("minister", context) and conditions.CharacterInRegion("rom_scythia_turan", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_religion_secret_dreadful_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_religion_secret_dreadful", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_slave_exotic_trigger ]]--

function r2_sp_anc_all_slave_exotic_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterFoughtCulture("rom_Eastern", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_slave_exotic_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_slave_exotic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_slave_girl_barbarian_trigger ]]--

function r2_sp_anc_all_slave_girl_barbarian_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterFoughtCulture("rom_Barbarian", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_slave_girl_barbarian_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_slave_girl_barbarian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_spy_mentat_1_trigger ]]--

function r2_sp_anc_all_spy_mentat_1_trigger_impl (context)
		return conditions.CharacterType("spy", context) and conditions.CharacterInRegion("rom_arabia_felix_maka", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_spy_mentat_1_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_spy_mentat_1", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_spy_mentat_2_trigger ]]--

function r2_sp_anc_all_spy_mentat_2_trigger_impl (context)
		return conditions.CharacterType("spy", context) and conditions.CharacterInRegion("rom_arabia_felix_maka", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_spy_mentat_2_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_spy_mentat_2", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_spy_poisoner_trigger ]]--

function r2_sp_anc_all_spy_poisoner_trigger_impl (context)
		return conditions.CharacterType("spy", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_all_spy_poisoner_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_spy_poisoner", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_barbarian_barb_iberian_trigger ]]--

function r2_sp_anc_all_traitor_barbarian_barb_iberian_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Barbarian", context) and (conditions.CharacterInRegion("rom_cartaginensis_baleareis", context) or conditions.CharacterInRegion("rom_cartaginensis_bastetania", context) or conditions.CharacterInRegion("rom_cartaginensis_celtiberia", context) or conditions.CharacterInRegion("rom_cartaginensis_edetania", context) or conditions.CharacterInRegion("rom_lusitania_celtica", context) or conditions.CharacterInRegion("rom_lusitania_lusitania", context) or conditions.CharacterInRegion("rom_tarraconensis_callaecia", context) or conditions.CharacterInRegion("rom_tarraconensis_cantabria", context) or conditions.CharacterInRegion("rom_tarraconensis_tarraconensis", context) or conditions.CharacterInRegion("rom_baetica_baeturia", context) or conditions.CharacterInRegion("rom_baetica_turdetania", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_barbarian_barb_iberian_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_barbarian_barb_iberian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_barbarian_celt_trigger ]]--

function r2_sp_anc_all_traitor_barbarian_celt_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and  conditions.CharacterFoughtCulture("rom_Barbarian", context) and (conditions.CharacterInRegion("rom_aquitania_aquitania", context) or conditions.CharacterInRegion("rom_aquitania_gergovia", context) or conditions.CharacterInRegion("rom_aquitania_pictavis", context) or conditions.CharacterInRegion("rom_celtica_aremorica", context) or conditions.CharacterInRegion("rom_celtica_lugdunensis", context) or conditions.CharacterInRegion("rom_celtica_lutetia", context) or conditions.CharacterInRegion("rom_belgica_arduenna_silva", context) or conditions.CharacterInRegion("rom_belgica_silva_carbonaria", context) and conditions.CharacterInRegion("rom_cartaginensis_baleareis", context) or conditions.CharacterInRegion("rom_cartaginensis_bastetania", context) or conditions.CharacterInRegion("rom_cartaginensis_celtiberia", context) or conditions.CharacterInRegion("rom_cartaginensis_edetania", context) or conditions.CharacterInRegion("rom_lusitania_celtica", context) or conditions.CharacterInRegion("rom_lusitania_lusitania", context) or conditions.CharacterInRegion("rom_tarraconensis_callaecia", context) or conditions.CharacterInRegion("rom_tarraconensis_cantabria", context) or conditions.CharacterInRegion("rom_tarraconensis_tarraconensis", context) or conditions.CharacterInRegion("rom_baetica_baeturia", context) or conditions.CharacterInRegion("rom_baetica_turdetania", context) and conditions.CharacterInRegion("rom_britannia_dumnonia", context) or conditions.CharacterInRegion("rom_britannia_brigantia", context) or conditions.CharacterInRegion("rom_britannia_britannia", context) or conditions.CharacterInRegion("rom_britannia_demetia", context) or conditions.CharacterInRegion("rom_caledonia_et_hibernia_caledonia", context) or conditions.CharacterInRegion("rom_caledonia_et_hibernia_hibernia", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_barbarian_celt_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_barbarian_celt", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_barbarian_gaul_trigger ]]--

function r2_sp_anc_all_traitor_barbarian_gaul_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Barbarian", context) and (conditions.CharacterInRegion("rom_aquitania_aquitania", context) or conditions.CharacterInRegion("rom_aquitania_gergovia", context) or conditions.CharacterInRegion("rom_aquitania_pictavis", context) or conditions.CharacterInRegion("rom_celtica_aremorica", context) or conditions.CharacterInRegion("rom_celtica_lugdunensis", context) or conditions.CharacterInRegion("rom_celtica_lutetia", context) or conditions.CharacterInRegion("rom_belgica_arduenna_silva", context) or conditions.CharacterInRegion("rom_belgica_silva_carbonaria", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_barbarian_gaul_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_barbarian_gaul", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_barbarian_german_trigger ]]--

function r2_sp_anc_all_traitor_barbarian_german_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and  conditions.CharacterFoughtCulture("rom_Barbarian", context) and (conditions.CharacterInRegion("rom_germania_minor_germania_inferior", context) or conditions.CharacterInRegion("rom_germania_minor_germania_superior", context) or conditions.CharacterInRegion("rom_magna_germania_frisia", context) or conditions.CharacterInRegion("rom_magna_germania_silva_bacenis", context) or conditions.CharacterInRegion("rom_magna_germania_silva_nigra", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_barbarian_german_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_barbarian_german", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_briton_trigger ]]--

function r2_sp_anc_all_traitor_briton_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Barbarian", context) and (conditions.CharacterInRegion("rom_britannia_dumnonia", context) or conditions.CharacterInRegion("rom_britannia_brigantia", context) or conditions.CharacterInRegion("rom_britannia_britannia", context) or conditions.CharacterInRegion("rom_britannia_demetia", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_briton_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_briton", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_eastern_generic_trigger ]]--

function r2_sp_anc_all_traitor_eastern_generic_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Eastern", context) and (conditions.CharacterInRegion("rom_parthia_astauene", context) or conditions.CharacterInRegion("rom_parthia_hyrcania", context) or conditions.CharacterInRegion("rom_parthia_parthia", context) or conditions.CharacterInRegion("rom_parthia_traxiane", context) or conditions.CharacterInRegion("rom_bactria_baktria", context) or conditions.CharacterInRegion("rom_bactria_tocharia", context) or conditions.CharacterInRegion("rom_gedrosia_rhambacia", context) or conditions.CharacterInRegion("rom_mesopotamia_athura", context) or conditions.CharacterInRegion("rom_mesopotamia_babylonia", context) or conditions.CharacterInRegion("rom_mesopotamia_mesene", context) or conditions.CharacterInRegion("rom_mesopotamia_osroene", context) or conditions.CharacterInRegion("rom_syria_aram", context) or conditions.CharacterInRegion("rom_syria_eremos_syria", context) or conditions.CharacterInRegion("rom_syria_phonecia", context) or conditions.CharacterInRegion("rom_syria_syria", context) or conditions.CharacterInRegion("rom_nabataea_havilah", context) or conditions.CharacterInRegion("rom_nabataea_iudaea", context) or conditions.CharacterInRegion("rom_nabataea_jordan", context) or conditions.CharacterInRegion("rom_nabataea_lihyan", context) or conditions.CharacterInRegion("rom_arabia_felix_himyar", context) or conditions.CharacterInRegion("rom_arabia_felix_maka", context) or conditions.CharacterInRegion("rom_arabia_felix_saba", context) or conditions.CharacterInRegion("rom_arabia_magna_dilmun", context) or conditions.CharacterInRegion("rom_arabia_magna_kedar", context) or conditions.CharacterInRegion("rom_arabia_magna_lathrippa", context) or conditions.CharacterInRegion("rom_carmania_eremos_karmania", context) or conditions.CharacterInRegion("rom_carmania_karmania", context) or conditions.CharacterInRegion("rom_gedrosia_gedrosia", context) or conditions.CharacterInRegion("rom_gedrosia_rhambacia", context) or conditions.CharacterInRegion("rom_aria_aria", context) or conditions.CharacterInRegion("rom_aria_drangiana", context) or conditions.CharacterInRegion("rom_aria_margiana", context) or conditions.CharacterInRegion("rom_bactria_tocharia", context) or conditions.CharacterInRegion("rom_arachosia_arachosia", context) or conditions.CharacterInRegion("rom_arachosia_paropamisadae", context) or conditions.CharacterInRegion("rom_media_magna_atropatene", context) or conditions.CharacterInRegion("rom_media_magna_media", context) or conditions.CharacterInRegion("rom_media_magna_rhagau", context))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_eastern_generic_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_eastern_generic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_eastern_parthia_trigger ]]--

function r2_sp_anc_all_traitor_eastern_parthia_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Eastern", context) and (conditions.CharacterInRegion("rom_parthia_astauene", context) or conditions.CharacterInRegion("rom_parthia_hyrcania", context) or conditions.CharacterInRegion("rom_parthia_parthia", context) or conditions.CharacterInRegion("rom_parthia_traxiane", context)) and not conditions.CharacterFactionName("rom_parthia", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_eastern_parthia_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_eastern_parthia", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_egypt_trigger ]]--

function r2_sp_anc_all_traitor_egypt_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and (conditions.CharacterInRegion("rom_aegyptos_ta_abt", context) or conditions.CharacterInRegion("rom_aegyptos_ta_ament", context) or conditions.CharacterInRegion("rom_aegyptos_ta_mehu", context) or conditions.CharacterInRegion("rom_aegyptos_ta_shemau", context)) and not conditions.CharacterFactionName("rom_ptolemaics", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_egypt_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_egypt", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_greek_macedonia_trigger ]]--

function r2_sp_anc_all_traitor_greek_macedonia_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Hellenistic", context) and not conditions.CharacterFactionName("rom_macedon", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_greek_macedonia_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_greek_macedonia", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_greek_trigger ]]--

function r2_sp_anc_all_traitor_greek_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Hellenistic", context) and not conditions.CharacterFactionName("rom_ptolemaics", context) and not conditions.CharacterFactionName("rom_macedon", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_greek_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_greek", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_punic_trigger ]]--

function r2_sp_anc_all_traitor_punic_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Hellenistic", context) and (conditions.CharacterInRegion("rom_africa_byzacium", context) or conditions.CharacterInRegion("rom_africa_syrtis", context) or conditions.CharacterInRegion("rom_africa_tripolis", context) or conditions.CharacterInRegion("rom_africa_zeugitana", context)) and not conditions.CharacterFactionName("rom_carthage", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_punic_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_punic", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_roman_equestrian_trigger ]]--

function r2_sp_anc_all_traitor_roman_equestrian_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Roman", context) and not conditions.CharacterFactionName("rom_rome", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_roman_equestrian_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_roman_equestrian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_roman_exile_trigger ]]--

function r2_sp_anc_all_traitor_roman_exile_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Roman", context) and not conditions.CharacterFactionName("rom_rome", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_roman_exile_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_roman_exile", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_roman_patrician_trigger ]]--

function r2_sp_anc_all_traitor_roman_patrician_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Roman", context) and not conditions.CharacterFactionName("rom_rome", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_roman_patrician_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_roman_patrician", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_all_traitor_roman_plebian_trigger ]]--

function r2_sp_anc_all_traitor_roman_plebian_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFoughtCulture("rom_Roman", context) and not conditions.CharacterFactionName("rom_rome", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_all_traitor_roman_plebian_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_all_traitor_roman_plebian", 5,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_ambassador_trigger ]]--

function r2_sp_anc_barbarian_ambassador_trigger_impl (context)
		return conditions.CharacterType("minister", context) and not conditions.CharacterCultureType("rom_Barbarian", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_barbarian_ambassador_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_barbarian_ambassador", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_guard_trigger ]]--

function r2_sp_anc_barbarian_army_guard_trigger_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterFactionSubcultureType("sc_rom_celtic", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if r2_sp_anc_barbarian_army_guard_trigger_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_guard", 1,  context)
		end
		return true
	end
	return false
end

--[[ r2_sp_anc_barbarian_army_hero_celt ]]--

function r2_sp_anc_barbarian_army_hero_celt_impl (context)
		return conditions.CharacterType("general", context) and conditions.CharacterWonBattle(context) and conditions.CharacterFactionSubcultureType("sc_rom_celtic", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if r2_sp_anc_barbarian_army_hero_celt_impl(context) then
		if conditions.DateInRange(-270, 700, context) then 
			effect.ancillary("r2_sp_anc_barbarian_army_hero_celt", 5,  context)
		end
		return true
	end
	return false
end

