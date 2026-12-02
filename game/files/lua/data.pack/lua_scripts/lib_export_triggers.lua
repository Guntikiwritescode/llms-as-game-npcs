
-------------------------------------------------------
-------------------------------------------------------
--	LIBRARY SUPPORT FOR EXPORT_TRIGGERS.LUA
-------------------------------------------------------
-------------------------------------------------------

--local scripting = require "lua_scripts.EpisodicScripting"

out.ting("lib_export_triggers.lua loaded");



scripting = nil;




function char_in_owned_region(char)
	return char:has_region():owning_faction():name() == char:faction():name();
end;


function char_is_general(char)
	return char:character_type("general");
end;


function char_is_general_with_army(char)
	return char_is_general(char) and char_has_army(char);
end;


function char_is_general_with_navy(char)
	return char_is_general(char) and char_has_navy(char);
end;


function char_has_army(char)
	return char:has_military_force() and char:military_force():is_army();
end;


function char_has_navy(char)
	return char:has_military_force() and char:military_force():is_navy();
end;


function attacker_culture(pb)
	if pb:has_attacker() then
		return pb:attacker():culture();
	end;
	
	return "";
end;


function defender_culture(pb)
	if pb:has_defender() then
		return pb:defender():culture();
	end;
	
	return "";
end;


function attacker_faction(pb)
	if pb:has_attacker() then
		return pb:attacker():faction():name();
	end;
	
	return "";
end;


function defender_faction(pb)
	if pb:has_defender() then
		return pb:defender():faction():name();
	end;
	
	return "";
end;


function attacker_subculture(pb)
	if pb:has_attacker() then
		return pb:attacker():subculture();
	end;
	
	return "";
end;


function defender_subculture(pb)
	if pb:has_defender() then
		return pb:defender():subculture();
	end;
	
	return "";
end;


function char_is_attacker(char)
	return char:model():pending_battle():has_attacker() and char:model():pending_battle():attacker():cqi() == char:cqi();
end;


function char_is_defender(char)
	return char:model():pending_battle():has_defender() and char:model():pending_battle():defender():cqi() == char:cqi()
end;


function attacker_victory(pb)
	local result = pb:attacker_battle_result();
	return result == "close_victory" or result == "decisive_victory" or result == "heroic_victory" or result == "pyrrhic_victory";
end;


function defender_victory(pb)
	local result = pb:defender_battle_result();
	return result == "close_victory" or result == "decisive_victory" or result == "heroic_victory" or result == "pyrrhic_victory";
end;


function faction_contains_building(faction, key)
	local region_list = faction:region_list();
	
	for i = 0, region_list:num_items() - 1 do
		local region = region_list:item_at(i);
		
		if region:building_exists(key) then
			return true;
		end;
	end;
	
	return false;
end;


function faction_allied_with_state_list(faction, state_list)
	local faction_list = faction:model():world():faction_list();
	
	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		
		if faction:name() ~= current_faction:name() and faction_name_in_state_list(current_faction:name(), state_list) and faction:allied_with(current_faction) then
			return true;
		end;		
	end;
	
	return false;
end;

function faction_allied_with_state(faction, state)

	if faction:model():world():faction_exists(state) then

		local query_faction = faction:model():world():faction_by_key(state);
	
		return faction:allied_with(query_faction);
	end;

	return false;

end;

function garrison_has_building(garrison, building_key)

	for i = 0, garrison:region():slot_list():num_items() - 1 do

		local slot = garrison:region():slot_list():item_at(i);

		if slot:has_building() and slot:building():name() == building_key then
			return true;
		end;

	end;

	return false;

end;


function garrison_has_building_superchain(garrison, superchain_key)

	for i = 0, garrison:region():slot_list():num_items() - 1 do

		local slot = garrison:region():slot_list():item_at(i);
	
		if slot:has_building() and slot:building():superchain() == superchain_key then
			return true;
		end;
			
	end;
	
	return false;
	
end;








-------------------------------------------------------
-------------------------------------------------------
--	LISTS OF STATES
-------------------------------------------------------
-------------------------------------------------------


greek_states_factions = {
	"pro_greek_cities",
	"rom_athens",
	"rom_cimmeria",
	"rom_cyprus",
	"rom_epirus",
	"rom_knossos",
	"rom_massilia",
	"rom_pergamon",
	"rom_rebel_hellenic",
	"rom_sparta",
	"rom_syracuse",
	"rom_trapezos",
	"rom_rebel_spartan",
	"rom_rhodos",
	"rom_sardes",
	"rom_ardiaei",
	"rom_daorsi"
};

successor_states_factions = {
	"rom_baktria",
	"rom_cyrenaica",
	"rom_macedon",
	"rom_seleucid",
	"rom_ptolemaics",
	"rom_rebel_egyptian"
};

eastern_states_factions = {
	"rom_arachosia",
	"rom_ardhan",
	"rom_aria",
	"rom_armenia",
	"rom_bithynia",
	"rom_cappadocia",
	"rom_colchis",
	"rom_drangiana",
	"rom_kartli",
	"rom_media",
	"rom_media_atropatene",
	"rom_parthava",
	"rom_persia",
	"rom_rebel_eastern",
	"rom_sagartia"
};

roman_states_factions = {
	"pro_lucanian",
	"pro_rebels",
	"pro_rome",
	"pro_samnites",
	"rom_etruscan",
	"rom_rebel_latin",
	"rom_rome",
	"rom_rome_civil_war",
	"rom_slave"
};

barbarian_states_factions = {
	"rom_aorsoi",
	"rom_budini",
	"rom_catiaroi",
	"rom_dahae",
	"rom_khorasmii",
	"rom_massagetae",
	"rom_rebel_nomadic",
	"rom_roxolani",
	"rom_scythia",
	"rom_siraces",
	"rom_thyssagetae",
	"rom_brigantes",
	"rom_caledones",
	"rom_demetae",
	"rom_dumnonii",
	"rom_ebdani",
	"rom_iceni",
	"rom_rebel_briton",
	"rom_arevaci",
	"rom_cantabri",
	"rom_celtici",
	"rom_cessetani",
	"rom_edetani",
	"rom_galleaci",
	"rom_lusitani",
	"rom_rebel_iberian",
	"rom_turdetani",
	"pro_gaul",
	"rom_anartes",
	"rom_bastarnae",
	"rom_biephi",
	"rom_boii",
	"rom_breuci",
	"rom_delmatae",
	"rom_eravisci",
	"rom_galatia",
	"rom_getae",
	"rom_helvetii",
	"rom_insubres",
	"rom_liguria",
	"rom_nori",
	"rom_odryssia",
	"rom_raeti",
	"rom_rebel_celt",
	"rom_rebel_dacian",
	"rom_rebel_illyrian",
	"rom_rebel_thracian",
	"rom_scordisci",
	"rom_triballi",
	"rom_tylis",
	"rom_veneti",
	"rom_aedui",
	"rom_artebartes",
	"rom_arverni",
	"rom_carnutes",
	"rom_namnetes",
	"rom_nervii",
	"rom_pictones",
	"rom_sequani",
	"rom_treverii",
	"rom_vivisci",
	"rom_volcae",
	"rom_aestii",
	"rom_cherusci",
	"rom_cimbri",
	"rom_frisii",
	"rom_gutones",
	"rom_lugii",
	"rom_marcomanni",
	"rom_rebel_german",
	"rom_rugii",
	"rom_suebi"
};

greco_roman_states_factions = {
	"pro_greek_cities",
	"rom_ardiaei",
	"rom_athens",
	"rom_cyprus",
	"rom_cyrenaica",
	"rom_daorsi",
	"rom_epirus",
	"rom_knossos",
	"rom_macedon",
	"rom_massilia",
	"rom_pergamon",
	"rom_rebel_hellenic",
	"rom_rebel_spartan",
	"rom_rhodos",
	"rom_sardes",
	"rom_seleucid",
	"rom_sparta",
	"rom_syracuse",
	"rom_trapezos",
	"pro_lucanian",
	"pro_rebels",
	"pro_rome",
	"pro_samnites",
	"rom_etruscan",
	"rom_rebel_latin",
	"rom_rome",
	"rom_rome_civil_war"
};

religious_buildings_list = {
	"rom_BARBARIAN_religious_celtic_1",
	"rom_BARBARIAN_religious_celtic_Andraste_2",
	"rom_BARBARIAN_religious_celtic_Andraste_3",
	"rom_BARBARIAN_religious_celtic_Andraste_4",
	"rom_BARBARIAN_religious_celtic_arverni_5",
	"rom_BARBARIAN_religious_celtic_Britannia_2",
	"rom_BARBARIAN_religious_celtic_Britannia_3",
	"rom_BARBARIAN_religious_celtic_Britannia_4",
	"rom_BARBARIAN_religious_celtic_Cernunnos_2",
	"rom_BARBARIAN_religious_celtic_Cernunnos_3",
	"rom_BARBARIAN_religious_celtic_Cernunnos_4",
	"rom_BARBARIAN_religious_celtic_Epona_2",
	"rom_BARBARIAN_religious_celtic_Epona_3",
	"rom_BARBARIAN_religious_celtic_Epona_4",
	"rom_BARBARIAN_religious_celtic_Gobannus_2",
	"rom_BARBARIAN_religious_celtic_Gobannus_3",
	"rom_BARBARIAN_religious_celtic_Gobannus_4",
	"rom_BARBARIAN_religious_celtic_iceni_5",
	"rom_BARBARIAN_religious_celtic_Nodens_2",
	"rom_BARBARIAN_religious_celtic_Nodens_3",
	"rom_BARBARIAN_religious_celtic_Nodens_4",
	"rom_BARBARIAN_religious_celtic_Rosmerta_2",
	"rom_BARBARIAN_religious_celtic_Rosmerta_3",
	"rom_BARBARIAN_religious_celtic_Rosmerta_4",
	"rom_BARBARIAN_religious_celtic_Tuotatis_2",
	"rom_BARBARIAN_religious_celtic_Tuotatis_3",
	"rom_BARBARIAN_religious_celtic_Tuotatis_4",
	"rom_BARBARIAN_religious_germanic_1",
	"rom_BARBARIAN_religious_germanic_5",
	"rom_BARBARIAN_religious_germanic_Austro_2",
	"rom_BARBARIAN_religious_germanic_Austro_3",
	"rom_BARBARIAN_religious_germanic_Austro_4",
	"rom_BARBARIAN_religious_germanic_Fraujaz_2",
	"rom_BARBARIAN_religious_germanic_Fraujaz_3",
	"rom_BARBARIAN_religious_germanic_Fraujaz_4",
	"rom_BARBARIAN_religious_germanic_Frijjo_2",
	"rom_BARBARIAN_religious_germanic_Frijjo_3",
	"rom_BARBARIAN_religious_germanic_Frijjo_4",
	"rom_BARBARIAN_religious_germanic_Teiwaz_2",
	"rom_BARBARIAN_religious_germanic_Teiwaz_3",
	"rom_BARBARIAN_religious_germanic_Teiwaz_4",
	"rom_BARBARIAN_religious_germanic_Thunaraz_2",
	"rom_BARBARIAN_religious_germanic_Thunaraz_3",
	"rom_BARBARIAN_religious_germanic_Thunaraz_4",
	"rom_BARBARIAN_religious_germanic_Wodanaz_2",
	"rom_BARBARIAN_religious_germanic_Wodanaz_3",
	"rom_BARBARIAN_religious_germanic_Wodanaz_4"
	};
	

function faction_name_in_state_list(factionname, state_list)
	for i = 1, #state_list do
		if state_list[i] == factionname then
			return true;
		end;
	end;
	
	return false;
end;


function is_in_state_list(char, state_list)
	local factionname = char:faction():name();

	return faction_name_in_state_list(factionname, state_list);
end;












-------------------------------------------------------
-------------------------------------------------------
--	LOGGING EVENTS
-------------------------------------------------------
-------------------------------------------------------


function OnLETFactionTurnStart(context)
	local faction = context:faction();
	
	current_turn_reloads = 0;
	
	current_faction_spies_recruited_this_turn = 0;
	current_faction_dignitaries_recruited_this_turn = 0;
	current_faction_champions_recruited_this_turn = 0;
end;


function OnLETCharacterCreated(context)
	local char = context:character();

	if char:character_type("spy") then
		current_faction_spies_recruited_this_turn = current_faction_spies_recruited_this_turn + 1;
	elseif char:character_type("dignitary") then
		current_faction_dignitaries_recruited_this_turn = current_faction_dignitaries_recruited_this_turn + 1;
	elseif char:character_type("champion") then
		current_faction_champions_recruited_this_turn = current_faction_champions_recruited_this_turn + 1;
	end;
end;





-------------------------------------------------------
-------------------------------------------------------
--	LOADING/SAVING VALUES
-------------------------------------------------------
-------------------------------------------------------

current_faction_spies_recruited_this_turn = 0;
current_faction_dignitaries_recruited_this_turn = 0;
current_faction_champions_recruited_this_turn = 0;
current_turn_reloads = 0;

function OnLETSavingGame(context)
	scripting.game_interface:save_named_value("current_faction_spies_recruited_this_turn", current_faction_spies_recruited_this_turn, context);
	scripting.game_interface:save_named_value("current_faction_dignitaries_recruited_this_turn", current_faction_dignitaries_recruited_this_turn, context);
	scripting.game_interface:save_named_value("current_faction_champions_recruited_this_turn", current_faction_champions_recruited_this_turn, context);
	scripting.game_interface:save_named_value("current_turn_reloads", current_turn_reloads, context);
end;


function OnLETLoadingGame(context)
	current_faction_spies_recruited_this_turn = scripting.game_interface:load_named_value("current_faction_spies_recruited_this_turn", 0, context);
	current_faction_dignitaries_recruited_this_turn = scripting.game_interface:load_named_value("current_faction_dignitaries_recruited_this_turn", 0, context);
	current_faction_champions_recruited_this_turn = scripting.game_interface:load_named_value("current_faction_champions_recruited_this_turn", 0, context);
	current_turn_reloads = scripting.game_interface:load_named_value("current_turn_reloads", 0, context) + 1;
end;





function initialise_let(s)
	out.ting("initialise_let() called, s is " .. tostring(s));
	scripting = s;
	
	-- LET = lib_export_triggers
	scripting.AddEventCallBack("SavingGame", OnLETSavingGame);
	scripting.AddEventCallBack("LoadingGame", OnLETLoadingGame);
	scripting.AddEventCallBack("FactionTurnStart", OnLETFactionTurnStart);
	scripting.AddEventCallBack("CharacterCreated", OnLETCharacterCreated);

end;

