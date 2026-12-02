
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CAMPAIGN SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

function tablesize(t)
	local count = 0;
	for k in pairs(t) do
		count = count + 1;
	end;
	return count;
end;

out.ting("P1_start.lua loaded");
out.ting("\t_G is " .. tostring(_G) .. "\t(" .. tablesize(_G) .. " objects)");
out.ting("\tgetfenv(1) is " .. tostring(getfenv(1)) .. "\t(" .. tablesize(getfenv(1)) .. " objects)");

local campaign_name = "prologue_01";

-- force reloading of the lua script library
package.loaded["lua_scripts.Campaign_Script_Header"] = nil;
require "lua_scripts.Campaign_Script_Header";

-- load in other script
package.path = package.path .. ";data/campaigns/" .. campaign_name .. "/?.lua";

scripting = Setup_Campaign(campaign_name);
EpisodicScripting = scripting;		-- hack to force cleanup

local function OnUICreated(context)
	CampaignUI.SetCameraMaxTiltAngle(1.15)
	CampaignUI.SetCameraMinDistance(8)
end

-- suppress unscripted advice
suspend_contextual_advice_for_campaign();

eh = event_handler:new(scripting.AddEventCallBack);
initialise_timers(eh);
initialise_advice(scripting, eh);
start_campaign_selection_listener(eh);
start_advice_navigation_listener(eh);
init_campaign_ui_state(eh);
suppress_events_on_startup(eh);

force_require("T1");
force_require("T2");
force_require("T3");
force_require("T4");
force_require("T5");


scripting.AddEventCallBack("UICreated", OnUICreated)

-------------------------------------------------------
-------------------------------------------------------
--	SAVING GAME
-------------------------------------------------------
-------------------------------------------------------

function Save_Values(context)
	output("Saving game");
	
	scripting.game_interface:save_named_value("Current_Turn", Current_Turn, context);
	scripting.game_interface:save_named_value("BOOL_Show_Technology_Button", BOOL_Show_Technology_Button, context);
	
	ui_state.saving:lock(true);
end;


function Load_Values(context)
	output("Loading game");
	
	BOOL_Turn_Started_From_Save_Game = true;
	
	Current_Turn = scripting.game_interface:load_named_value("Current_Turn", 1, context);
	BOOL_Show_Technology_Button = scripting.game_interface:load_named_value("BOOL_Show_Technology_Button", false, context);
end;

add_loadgame_callback(eh, function(context) Load_Values(context) end);
add_savegame_callback(eh, function(context) Save_Values(context) end);


eh:add_listener(
	"rome_loading_game",
	"FirstTickAfterWorldCreated",
	function(context)
		output("FirstTickAfterWorldCreated event has occurred, BOOL_Turn_Started_From_Save_Game is " .. tostring(BOOL_Turn_Started_From_Save_Game));
		return BOOL_Turn_Started_From_Save_Game;
	end,
	function(context) Restore_Game(context) end,
	false
);


function Restore_Game(context)
	output("Restore_Game called, Current_Turn is " .. Current_Turn);
	
	One_Time_Setup();
	
	if Current_Turn == 1 then
		T1_Setup_Start();
	elseif Current_Turn == 2 then
		T2_Setup_Start();
	elseif Current_Turn == 3 then
		T3_Setup_Start();
	elseif Current_Turn == 4 then
		T4_Setup_Start();
	elseif Current_Turn == 5 then
		T5_Setup_Start();
	else
		output("Couldn't find section to load!");
	end;
end;


-------------------------------------------------------
-------------------------------------------------------
--	VALUES
-------------------------------------------------------
-------------------------------------------------------

BOOL_Turn_Started_From_Save_Game = false;


Current_Turn = 1;
names_prepend_str = "names_name_";
BOOL_T1_Skip_Cutscenes = false;
BOOL_T1_Skip_Camera_Objective = false;

KEY_GAIUS = "2147319519";
KEY_SILANUS = "2147319628";

KEY_SPURIUS = "2147337767";
KEY_PLAUTUS = "2147329276";

KEY_LUCIUS = "2147319505";
KEY_MACER = "2147329073";

KEY_SEXTUS = "2147319537";
KEY_TRANQUILLUS = "2147328390";

KEY_APPIUS = "2147319536";
KEY_SCAPULA = "2147329412";

KEY_QUINTUS = "2147319538";
KEY_HABITUS = "2147328963";

KEY_PUBLIUS = "2147319515";
KEY_LURCO = "2147329067";

KEY_SEPTIMUS = "2147319544";
KEY_CALVUS = "2147328659";

Rom_Army_01 = "faction:pro_rome,forename:" .. KEY_GAIUS .. ",surname:" .. KEY_SILANUS;

Sam_Army_01 = "faction:pro_samnites,forename:" .. KEY_SPURIUS .. ",surname:" .. KEY_PLAUTUS; 		-- attacks Lucanians
Sam_Army_02 = "faction:pro_samnites,forename:" .. KEY_LUCIUS .. ",surname:" .. KEY_MACER;			-- attacks player in pass
Sam_Army_03 = "faction:pro_samnites,forename:" .. KEY_SEXTUS .. ",surname:" .. KEY_TRANQUILLUS;		-- parks in Malventum
Sam_Army_04 = "faction:pro_samnites,forename:" .. KEY_APPIUS .. ",surname:" .. KEY_SCAPULA;			-- stays in Bovianum
Sam_Army_05 = "faction:pro_samnites,forename:" .. KEY_SEPTIMUS .. ",surname:" .. KEY_CALVUS;		-- stays in Salernum

Luc_Army_01 = "faction:pro_lucanian,forename:" .. KEY_QUINTUS .. ",surname:" .. KEY_HABITUS;		-- Lucanian first-line
Luc_Army_02 = "faction:pro_lucanian,forename:" .. KEY_PUBLIUS .. ",surname:" .. KEY_LURCO;			-- in Buxentum


FN_Rom_Army_01 = KEY_GAIUS;
SN_Rom_Army_01 = KEY_SILANUS;

FN_Sam_Army_01 = KEY_SPURIUS;
SN_Sam_Army_01 = KEY_PLAUTUS;

FN_Sam_Army_02 = KEY_LUCIUS;
SN_Sam_Army_02 = KEY_MACER;

FN_Sam_Army_03 = KEY_SEXTUS;
SN_Sam_Army_03 = KEY_TRANQUILLUS;

FN_Sam_Army_04 = KEY_APPIUS;
SN_Sam_Army_04 = KEY_SCAPULA;

FN_Sam_Army_05 = KEY_SEPTIMUS;
SN_Sam_Army_05 = KEY_CALVUS;

FN_Luc_Army_01 = KEY_QUINTUS;
SN_Luc_Army_01 = KEY_HABITUS;

FN_Luc_Army_02 = KEY_PUBLIUS;
SN_Luc_Army_02 = KEY_LURCO;

All_Samnite_Armies = {
	Sam_Army_01,
	Sam_Army_02,
	Sam_Army_03,
	Sam_Army_04,
	Sam_Army_05
};

BOOL_Allow_Silanus_Selection = false;
BOOL_Allow_Capua_Selection = false;

function Allow_Silanus_Selection()
	if not BOOL_Allow_Silanus_Selection then
		BOOL_Allow_Silanus_Selection = true;
		add_character_selection_whitelist(names_prepend_str .. FN_Rom_Army_01, names_prepend_str .. SN_Rom_Army_01, "pro_rome");
	end;
end;

function Allow_Capua_Selection()
	if not BOOL_Allow_Capua_Selection then
		BOOL_Allow_Capua_Selection = true;
		add_settlement_selection_whitelist("pro_campania_campania");
	end;
end;


-------------------------------------------------------
-------------------------------------------------------
--	UI NOTIFICATION EVENTS
-------------------------------------------------------
-------------------------------------------------------

eh:add_listener(
	"component_clicked_output",
	"ComponentLClickUp", 
	true,
	function(context) output("Component clicked " .. context.string) end, 
	true
);


eh:add_listener(
	"settlement_selected_output",
	"SettlementSelected",
	true,
	function(context) output("Settlement selected " .. tostring(context:garrison_residence():region():name())) end,
	true
);


-------------------------------------------------------
-------------------------------------------------------
--	FORCING THE SHROUD
-------------------------------------------------------
-------------------------------------------------------	


function Force_Shroud()
	output("Force_Shroud() called");
	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_latium_latium");
	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_latium_volsci");
	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_campania_campania");
	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_campania_cilento");
	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_campania_cilento");
	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_samnium_irpinia");
	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_samnium_pentria");
	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_samnium_apulia");
	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_magna_grecia_lucania");
	
	scripting.game_interface:make_neighbouring_regions_visible_in_shroud();
end;


-------------------------------------------------------
-------------------------------------------------------
--	FACTION TURN OUTPUT
-------------------------------------------------------
-------------------------------------------------------	
	
eh:add_listener(
	"faction_turn_output",
	"FactionBeginTurnPhaseNormal",
	true, 
	function(context) 
		local current_faction = context:faction():name();
		output(current_faction .. " is starting turn " .. Current_Turn);
		
		Force_Shroud();
				
		if current_faction ~= "pro_rome" and current_faction ~= "rebels" then
			output("Disabling movement !!");
			scripting.game_interface:disable_movement_for_faction(current_faction);
		end;
	end,
	true
);


-------------------------------------------------------
-------------------------------------------------------
--	FIRST TURN SETUP
--	Done at start of first turn
-------------------------------------------------------
-------------------------------------------------------	

function First_Turn_Setup()
	output("First_Turn_Setup() called");
	
	-- set building in Capua to be damaged
	scripting.game_interface:instant_set_building_health_percent("pro_campania_campania", "rom_ROMAN_military_main_heavy_2", 50);
	
	-- set Samnite armies into ambush stance
	scripting.game_interface:force_character_force_into_stance(Sam_Army_01, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_AMBUSH");
	scripting.game_interface:force_character_force_into_stance(Sam_Army_02, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_AMBUSH");
	scripting.game_interface:force_character_force_into_stance(Sam_Army_03, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_AMBUSH");

	ui_state.retreat:set_allowed(false);
	ui_state.raise_army:set_allowed(false);
	ui_state.enlist_agent:set_allowed(false);
	ui_state.incentives:set_allowed(false);
	ui_state.stances:set_allowed(false);
	ui_state.dismantle_building:set_allowed(false);
	ui_state.disband_unit:set_allowed(false);
	ui_state.diplomacy:set_allowed(false);
	ui_state.repair_building:set_allowed(false);
	ui_state.cancel_construction:set_allowed(false);
	ui_state.cancel_recruitment:set_allowed(false);
	ui_state.autoresolve:set_allowed(false);
	ui_state.recruit_mercenaries:set_allowed(false);
	ui_state.construction_site:set_allowed(false);
	ui_state.faction_button:set_allowed(false);
	ui_state.saving:set_allowed(false);
	ui_state.end_turn:set_allowed(false);
	ui_state.events_rollout:set_allowed(false);
	ui_state.events_panel:set_allowed(false);
	ui_state.recruit_units:set_allowed(false);
	ui_state.character_details:set_allowed(false);
	ui_state.province_details:set_allowed(false);
	ui_state.radar_rollout_buttons:set_allowed(false);
	ui_state.missions:set_allowed(false);
	ui_state.finance:set_allowed(false);
	ui_state.technology:set_allowed(false);
	ui_state.campaign_values:set_allowed(false);
	ui_state.tactical_map:set_allowed(false);
	ui_state.toggle_move_speed:set_allowed(false);
	ui_state.disable_end_of_turn_warnings:set_allowed(false);
	
	-- give player's faction some money
	scripting.game_interface:treasury_mod("pro_rome", 10000);
	-- disable the infinity icon on unit recruitment queue
	scripting.game_interface:override_ui("disable_recruitment_infinity_icon",true);
end;


-------------------------------------------------------
-------------------------------------------------------
--	ONE TIME SETUP
--	Done each time the game loads
-------------------------------------------------------
-------------------------------------------------------	

BOOL_One_Time_Setup_Called = false;

function One_Time_Setup()
	if BOOL_One_Time_Setup_Called then
		return;
	end;
	
	BOOL_One_Time_Setup_Called = true;
	
	output("One_Time_Setup() called");
	
	scripting.game_interface:make_sea_region_visible_in_shroud("pro_sea_mare_tyrrhenum");
	scripting.game_interface:set_ai_uses_human_display_speed(true);
	
	Force_Shroud();
	
	--effect.suspend_contextual_advice();
	
	-- prevent the player clicking on bad stuff
	enable_settlement_selection_whitelist(eh, scripting);
	enable_character_selection_whitelist(eh);

	-- prevent player from constructing buildings
	Restrict_Building_Records();
	
	-- prevent player from researching technologies
	Restrict_Tech_Records("pro_rome");
	
	-- force diplomatic setup
	Setup_Diplomacy();
	
	-- prevent player from recruiting certain unit types
	Restrict_Unit_Records()
end;



-------------------------------------------------------
-------------------------------------------------------
--	COMMON TURN START
-------------------------------------------------------
-------------------------------------------------------

function Common_Turn_Start_Setup()
	CampaignUI.ClearSelection();
	
	ui_state.recruit_units:lock();
	ui_state.end_turn:lock();
	
	scripting.game_interface:add_event_restricted_unit_record_for_faction("Rom_Hastati", "pro_rome");
	scripting.game_interface:add_event_restricted_unit_record_for_faction("Rom_Equites", "pro_rome");

	--scripting.game_interface:show_shroud(false);
	scripting.game_interface:set_event_generation_enabled(false);
	scripting.game_interface:set_general_offered_dilemma_permitted(false);
	scripting.game_interface:disable_saving_game(true);
	scripting.game_interface:set_character_experience_disabled(true);
	scripting.game_interface:make_neighbouring_regions_visible_in_shroud();
end;




function Setup_Diplomacy()
	local factions = {
		"pro_rome",
		"pro_samnites",
		"pro_lucanian",
		"pro_gaul",
		"pro_greek_cities"
	};
	
	local diplomacy_types = {
		"trade agreement",
		"military access",
		"cancel military access",
		"alliance",
		"regions",
		"technology",
		"state_gift",
		"payments",
		"vassal",
		"peace",
		"war",
		"join_war",
		"break_trade",
		"break_alliance",
		"hostages",
		"marriage"
	};
	
	inc_tab();
	
	-- go through each faction and disable all diplomacy types between that faction and each other faction
	for i = 1, #factions do
		local cur_first_f = factions[i];
		
		for j = 1, #factions do
			local cur_second_f = factions[j];
			
			if cur_first_f ~= cur_second_f then
				for k = 1, #diplomacy_types do
					--output("Disabling diplomacy option " .. diplomacy_types[k] .. " between " .. cur_first_f .. " and " .. cur_second_f);
					scripting.game_interface:force_diplomacy(cur_first_f, cur_second_f, diplomacy_types[k], false, false)
				end;
			end;
		end;		
	end;
	
	dec_tab();
end;


function Reset_Samnite_AP()
	for i = 1, #All_Samnite_Armies do
		scripting.game_interface:replenish_action_points(All_Samnite_Armies[i]);
	end;
end;



-------------------------------------------------------
-------------------------------------------------------
--	RESTRICTING UNIT TRAINING
-------------------------------------------------------
-------------------------------------------------------

restricted_unit_records = {
	"Rom_Leves",
	"Rom_War_Pigs",
	"Rom_War_Dogs",
	"Rom_Velites",
	"Ita_Sword",
	"Ita_Cav",
	"Ita_Levy_Skirm",
	"Ita_Levy_Slingers",
	"Ita_Levy",
	"Rom_Hastati",
	"Rom_Equites",
	"Rom_Principes",
	"Rom_Triarii",
	"Ita_Noble_Infantry",
	"Ita_Noble_Infantry",
	"Ita_Noble_Cav",
	"Rom_Cheiroballistra",
	"Rom_Ballista"
};

function Restrict_Unit_Records()
	output("Restricting Unit Records:-");
	inc_tab();
	for i = 1, #restricted_unit_records do
		local current_rec = restricted_unit_records[i];
	
		--output("Restricting Unit Records:\t " .. current_rec);
		scripting.game_interface:add_event_restricted_unit_record_for_faction(current_rec, "pro_rome");
	end;
	output("restricted " .. #restricted_unit_records .. " units");
	dec_tab();
end;



-------------------------------------------------------
-------------------------------------------------------
--	RESTRICTING BUILDING CONSTRUCTION
-------------------------------------------------------
-------------------------------------------------------

restricted_building_records = {
	"pro_ROMAN_city_major_1",
	"pro_ROMAN_city_major_2",
	"pro_ROMAN_city_major_3",
	"pro_ROMAN_city_major_4",
	--"pro_ROMAN_military_equipment_1",
	"pro_ROMAN_military_equipment_armour_2",
	"pro_ROMAN_military_equipment_armour_3",
	"pro_ROMAN_military_equipment_siege_2",
	"pro_ROMAN_military_equipment_siege_3",
	"pro_ROMAN_military_equipment_weapon_2",
	"pro_ROMAN_military_equipment_weapon_3",
	"rom_ROMAN_city_major_1",
	"rom_ROMAN_city_major_2",
	"rom_ROMAN_city_major_3",
	"rom_ROMAN_city_major_4",
	"rom_ROMAN_city_minor_fish_1",
	"rom_ROMAN_city_minor_fish_2",
	"rom_ROMAN_city_minor_fish_3",
	"rom_ROMAN_city_minor_fish_4",
	"rom_ROMAN_city_minor_glass_1",
	"rom_ROMAN_city_minor_glass_2",
	"rom_ROMAN_city_minor_glass_3",
	"rom_ROMAN_city_minor_glass_4",
	"rom_ROMAN_city_minor_gold_1",
	"rom_ROMAN_city_minor_gold_2",
	"rom_ROMAN_city_minor_gold_3",
	"rom_ROMAN_city_minor_gold_4",
	"rom_ROMAN_city_minor_grain_1",
	"rom_ROMAN_city_minor_grain_2",
	"rom_ROMAN_city_minor_grain_3",
	"rom_ROMAN_city_minor_grain_4",
	"rom_ROMAN_city_minor_hides_1",
	"rom_ROMAN_city_minor_hides_2",
	"rom_ROMAN_city_minor_hides_3",
	"rom_ROMAN_city_minor_hides_4",
	"rom_ROMAN_city_minor_holy_site_1",
	"rom_ROMAN_city_minor_iron_1",
	"rom_ROMAN_city_minor_iron_2",
	"rom_ROMAN_city_minor_iron_3",
	"rom_ROMAN_city_minor_iron_4",
	"rom_ROMAN_city_minor_limestone_1",
	"rom_ROMAN_city_minor_limestone_2",
	"rom_ROMAN_city_minor_limestone_3",
	"rom_ROMAN_city_minor_limestone_4",
	"rom_ROMAN_city_minor_marble_1",
	"rom_ROMAN_city_minor_marble_2",
	"rom_ROMAN_city_minor_marble_3",
	"rom_ROMAN_city_minor_marble_4",
	"rom_ROMAN_city_minor_olives_1",
	"rom_ROMAN_city_minor_olives_2",
	"rom_ROMAN_city_minor_olives_3",
	"rom_ROMAN_city_minor_olives_4",
	"rom_ROMAN_city_minor_purple_dye_1",
	"rom_ROMAN_city_minor_purple_dye_2",
	"rom_ROMAN_city_minor_purple_dye_3",
	"rom_ROMAN_city_minor_purple_dye_4",
	"rom_ROMAN_city_minor_silk_1",
	"rom_ROMAN_city_minor_silk_2",
	"rom_ROMAN_city_minor_silk_3",
	"rom_ROMAN_city_minor_silk_4",
	"rom_ROMAN_city_minor_silver_1",
	"rom_ROMAN_city_minor_silver_2",
	"rom_ROMAN_city_minor_silver_3",
	"rom_ROMAN_city_minor_silver_4",
	"rom_ROMAN_city_minor_timber_1",
	"rom_ROMAN_city_minor_timber_2",
	"rom_ROMAN_city_minor_timber_3",
	"rom_ROMAN_city_minor_timber_4",
	"rom_ROMAN_city_minor_township_1",
	"rom_ROMAN_city_minor_township_2",
	"rom_ROMAN_city_minor_township_3",
	"rom_ROMAN_city_minor_township_4",
	"rom_ROMAN_city_minor_wine_1",
	"rom_ROMAN_city_minor_wine_2",
	"rom_ROMAN_city_minor_wine_3",
	"rom_ROMAN_city_minor_wine_4",
	"rom_ROMAN_forum_1",
	"rom_ROMAN_forum_entertainment_2",
	"rom_ROMAN_forum_entertainment_3",
	"rom_ROMAN_forum_entertainment_4",
	"rom_ROMAN_forum_entertainment_5_A",
	"rom_ROMAN_forum_entertainment_5_B",
	"rom_ROMAN_forum_entertainment_5_C",
	"rom_ROMAN_forum_entertainment_5_D",
	"rom_ROMAN_forum_food_2",
	"rom_ROMAN_forum_food_3",
	"rom_ROMAN_forum_food_4",
	"rom_ROMAN_forum_public_2",
	"rom_ROMAN_forum_public_3",
	"rom_ROMAN_forum_public_4",
	"rom_ROMAN_forum_research_2",
	"rom_ROMAN_forum_research_3",
	"rom_ROMAN_forum_research_4",
	"rom_ROMAN_forum_slave_2",
	"rom_ROMAN_forum_slave_3",
	"rom_ROMAN_forum_trade_2",
	"rom_ROMAN_forum_trade_3",
	"rom_ROMAN_forum_trade_4",
	"rom_ROMAN_military_buff_1",
	"rom_ROMAN_military_buff_aux_2",
	"rom_ROMAN_military_buff_aux_3",
	"rom_ROMAN_military_buff_aux_4",
	"rom_ROMAN_military_buff_cav_2",
	"rom_ROMAN_military_buff_cav_3",
	"rom_ROMAN_military_buff_cav_4",
	"rom_ROMAN_military_buff_inf_attack_2",
	"rom_ROMAN_military_buff_inf_attack_3",
	"rom_ROMAN_military_buff_inf_attack_4",
	"rom_ROMAN_military_buff_inf_defence_2",
	"rom_ROMAN_military_buff_inf_defence_3",
	"rom_ROMAN_military_buff_inf_defence_4",
	"rom_ROMAN_military_equipment_1",
	"rom_ROMAN_military_equipment_armour_2",
	"rom_ROMAN_military_equipment_armour_3",
	"rom_ROMAN_military_equipment_siege_2",
	"rom_ROMAN_military_equipment_siege_3",
	"rom_ROMAN_military_equipment_weapon_2",
	"rom_ROMAN_military_equipment_weapon_3",
	"rom_ROMAN_military_main_1",
	"rom_ROMAN_military_main_aux_2",
	"rom_ROMAN_military_main_aux_3",
	"rom_ROMAN_military_main_aux_4",
	"rom_ROMAN_military_main_heavy_2",
	"rom_ROMAN_military_main_heavy_3",
	"rom_ROMAN_military_main_heavy_4",
	"rom_ROMAN_military_small_1",
	"rom_ROMAN_military_small_aux_2",
	"rom_ROMAN_military_small_aux_3",
	"rom_ROMAN_military_small_aux_4",
	"rom_ROMAN_outskirts_1",
	"rom_ROMAN_outskirts_industry_2",
	"rom_ROMAN_outskirts_industry_3",
	"rom_ROMAN_outskirts_industry_4",
	"rom_ROMAN_outskirts_minor_1",
	"rom_ROMAN_outskirts_minor_cattle_2",
	"rom_ROMAN_outskirts_minor_cattle_3",
	"rom_ROMAN_outskirts_minor_cattle_4",
	"rom_ROMAN_outskirts_minor_grain_2",
	"rom_ROMAN_outskirts_minor_grain_3",
	"rom_ROMAN_outskirts_minor_grain_4",
	"rom_ROMAN_outskirts_pottery_2",
	"rom_ROMAN_outskirts_pottery_3",
	"rom_ROMAN_outskirts_pottery_4",
	"rom_ROMAN_port_1",
	"rom_ROMAN_port_food_2",
	"rom_ROMAN_port_food_3",
	"rom_ROMAN_port_food_4",
	"rom_ROMAN_port_large_military_2",
	"rom_ROMAN_port_large_military_3",
	"rom_ROMAN_port_large_military_4",
	"rom_ROMAN_port_minor_1",
	"rom_ROMAN_port_minor_food_2",
	"rom_ROMAN_port_minor_food_3",
	"rom_ROMAN_port_minor_small_military_2",
	"rom_ROMAN_port_minor_small_military_3",
	"rom_ROMAN_port_minor_trade_2",
	"rom_ROMAN_port_minor_trade_3",
	"rom_ROMAN_port_small_military_2",
	"rom_ROMAN_port_small_military_3",
	"rom_ROMAN_port_small_military_4",
	"rom_ROMAN_port_trade_2",
	"rom_ROMAN_port_trade_3",
	"rom_ROMAN_port_trade_4",
	"rom_ROMAN_temple_1",
	"rom_ROMAN_temple_5_Pantheon",
	"rom_ROMAN_temple_Jupiter_2",
	"rom_ROMAN_temple_Jupiter_3",
	"rom_ROMAN_temple_Jupiter_4",
	"rom_ROMAN_temple_Mars_2",
	"rom_ROMAN_temple_Mars_3",
	"rom_ROMAN_temple_Mars_4",
	"rom_ROMAN_temple_Mercury_2",
	"rom_ROMAN_temple_Mercury_3",
	"rom_ROMAN_temple_Mercury_4",
	"rom_ROMAN_temple_Minerva_2",
	"rom_ROMAN_temple_Minerva_3",
	"rom_ROMAN_temple_Minerva_4",
	"rom_ROMAN_temple_minor_1",
	"rom_ROMAN_temple_minor_Jupiter_2",
	"rom_ROMAN_temple_minor_Jupiter_3",
	"rom_ROMAN_temple_minor_Mars_2",
	"rom_ROMAN_temple_minor_Mars_3",
	"rom_ROMAN_temple_minor_Mercury_2",
	"rom_ROMAN_temple_minor_Mercury_3",
	"rom_ROMAN_temple_minor_Minerva_2",
	"rom_ROMAN_temple_minor_Minerva_3",
	"rom_ROMAN_temple_minor_Neptune_2",
	"rom_ROMAN_temple_minor_Neptune_3",
	"rom_ROMAN_temple_minor_Nymphs_2",
	"rom_ROMAN_temple_minor_Nymphs_3",
	"rom_ROMAN_temple_minor_Vulcan_2",
	"rom_ROMAN_temple_minor_Vulcan_3",
	"rom_ROMAN_temple_Neptune_2",
	"rom_ROMAN_temple_Neptune_3",
	"rom_ROMAN_temple_Neptune_4",
	"rom_ROMAN_temple_Nymphs_2",
	"rom_ROMAN_temple_Nymphs_3",
	"rom_ROMAN_temple_Nymphs_4",
	"rom_ROMAN_temple_Vulcan_2",
	"rom_ROMAN_temple_Vulcan_3",
	"rom_ROMAN_temple_Vulcan_4",
	"rom_ROMAN_water_1",
	"rom_ROMAN_water_bath_2",
	"rom_ROMAN_water_bath_3",
	"rom_ROMAN_water_bath_4",
	"rom_ROMAN_water_firefighter_2",
	"rom_ROMAN_water_firefighter_3",
	"rom_ROMAN_water_firefighter_4",
	"rom_ROMAN_water_sanitation_2",
	"rom_ROMAN_water_sanitation_3",
	"rom_ROMAN_water_sanitation_4",
	"rom_ROMAN_water_sanitation_5"
};

function Restrict_Building_Records()
	if Current_Turn <= 3 then
		table.insert(restricted_building_records, "pro_ROMAN_military_equipment_1");
	end;

	output("Restricting Building Records:-");
	inc_tab();
	for i = 1, #restricted_building_records do
		local current_rec = restricted_building_records[i];
	
		--output("Restricting Building Records:\t " .. current_rec);
		scripting.game_interface:add_event_restricted_building_record(current_rec);
	end;
	output("restricted " .. #restricted_building_records .. " buildings");
	dec_tab();
end;





-------------------------------------------------------
-------------------------------------------------------
--	RESTRICTING TECH RESEARCH
-------------------------------------------------------
-------------------------------------------------------

restricted_tech_records = {
	"rom_roman_civil_agriculture_animal_husbandry",
	"rom_roman_civil_agriculture_double_cropping",
	"rom_roman_civil_agriculture_improved_irrigation",
	"rom_roman_civil_agriculture_iron_tools",
	"rom_roman_civil_agriculture_land_drainage",
	"rom_roman_civil_agriculture_land_reclamation",
	"rom_roman_civil_agriculture_manuring",
	"rom_roman_civil_agriculture_perennial_irrigation",
	"rom_roman_civil_agriculture_seed_selection",
	"rom_roman_civil_economy_common_currency",
	"rom_roman_civil_economy_common_weights_and_measures",
	"rom_roman_civil_economy_consensual_contracts",
	"rom_roman_civil_economy_denominational_system",
	"rom_roman_civil_economy_labour_organisation",
	"rom_roman_civil_economy_legal_documentation",
	"rom_roman_civil_economy_legal_institutions",
	"rom_roman_civil_economy_production_lines",
	"rom_roman_civil_economy_set_grain_prices",
	"rom_roman_civil_philosophy_astrolabe",
	"rom_roman_civil_philosophy_astrology",
	"rom_roman_civil_philosophy_astronomy",
	"rom_roman_civil_philosophy_field_surgery",
	"rom_roman_civil_philosophy_mysticism",
	"rom_roman_civil_philosophy_natural_philosophy",
	"rom_roman_civil_philosophy_philosophers",
	"rom_roman_civil_philosophy_physicians",
	"rom_roman_civil_philosophy_scholarship",
	"rom_roman_civil_top_land_management",
	"rom_roman_engineering_construction_advanced_construction_techniques",
	"rom_roman_engineering_construction_concrete",
	"rom_roman_engineering_construction_crane",
	"rom_roman_engineering_construction_dioptra",
	"rom_roman_engineering_construction_fired_brick",
	"rom_roman_engineering_construction_improved_sewer",
	"rom_roman_engineering_construction_moulded_architecture",
	"rom_roman_engineering_construction_tax_labour",
	"rom_roman_engineering_construction_water_sluicing",
	"rom_roman_engineering_siege_ammunition_stores",
	"rom_roman_engineering_siege_armoured_siege_engines",
	"rom_roman_engineering_siege_battering_ram",
	"rom_roman_engineering_siege_boiling_oil",
	"rom_roman_engineering_siege_central_grain_warehouse",
	"rom_roman_engineering_siege_chariot_dart_throwers",
	"rom_roman_engineering_siege_improved_defensive_artillery",
	"rom_roman_engineering_siege_onager",
	"rom_roman_engineering_siege_siege_tower",
	"rom_roman_engineering_top_engineering",
	"rom_roman_military_management_cohort_organisation",
	"rom_roman_military_management_foraging_protection",
	"rom_roman_military_management_land_laws",
	"rom_roman_military_management_manipular_organisation",
	"rom_roman_military_management_mercenary_assets",
	"rom_roman_military_management_professional_soldiery",
	"rom_roman_military_management_remuneration_reforms",
	--"rom_roman_military_management_supply_reforms",
	"rom_roman_military_management_training_reforms",
	"rom_roman_military_navy_corvus",
	"rom_roman_military_navy_deck_artillary",
	"rom_roman_military_navy_double_plank_construction",
	"rom_roman_military_navy_fore_and_aft_rigging",
	"rom_roman_military_navy_greek_fire",
	"rom_roman_military_navy_harpax",
	"rom_roman_military_navy_improved_ramming",
	"rom_roman_military_navy_naval_manoeuvres",
	"rom_roman_military_navy_ram",
	"rom_roman_military_navy_ramming_speed",
	"rom_roman_military_navy_ship_pumps",
	"rom_roman_military_tactics_advanced_cavalry_tactics",
	"rom_roman_military_tactics_flaming_arrows",
	"rom_roman_military_tactics_physical_conditioning",
	"rom_roman_military_tactics_rapid_advance",
	"rom_roman_military_tactics_spearwall",
	"rom_roman_military_tactics_stategic_manoeuvres",
	"rom_roman_military_tactics_tactical_drills",
	"rom_roman_military_tactics_testudo_formation",
	"rom_roman_military_tactics_weapon_proficiency",
	"rom_roman_military_top_logistics"
};


function Restrict_Tech_Records(faction)
	output("Restricting Unit Records");
	inc_tab();
	
	local count = 0;
	
	for i = 1, #restricted_tech_records do
		local current_rec = restricted_tech_records[i];
		
		--output("Restricting Tech Record:\t " .. current_rec);
		scripting.game_interface:lock_technology(faction, current_rec);
	end;
	output("restricted " .. #restricted_tech_records .. " technologies for faction " .. tostring(faction));
	dec_tab();
end;













-------------------------------------------------------
-------------------------------------------------------
--	SILANUS HIGHLIGHTING
-------------------------------------------------------
-------------------------------------------------------


function Highlight_Silanus_For_Selection(scripting, eh, callback)
	output("Highlight_Silanus_For_Selection() called");

	-- highlight Silanus
	highlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);

	-- add a listener for the character being selected
	eh:add_listener(
		"Highlight_Silanus_For_Selection",
		"CharacterSelected", 
		function(context) return context:character():forename(names_prepend_str .. KEY_GAIUS) and context:character():surname(names_prepend_str .. KEY_SILANUS) end,
		function() callback() end, 
		false
	);
end;







-------------------------------------------------------
-------------------------------------------------------
--	ONKEYPRESSED FUNCTION
-------------------------------------------------------
-------------------------------------------------------


function OnKeyPressed(key, is_key_up)
--[[
	if is_key_up == true then
		out.ting("Key pressed up")
		if key == "ESCAPE" or key == "SPACE" then
			out.ting("Escape or space pressed")
			if camera_pan ~= 0 and is_exiting_intro == false then		
				is_exiting_intro = true
				out.ting("Escape or space pressed, Cancelling the advice")
				scripting.game_interface:stop_camera()
				scripting.game_interface:dismiss_advice()				
		--		OnCameraMoverFinished(context)	
			end
		end
	end
]]
end