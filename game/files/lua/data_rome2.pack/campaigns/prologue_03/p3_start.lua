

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

out.ting("P3_start.lua loaded");
out.ting("\t_G is " .. tostring(_G) .. "\t(" .. tablesize(_G) .. " objects)");
out.ting("\tgetfenv(1) is " .. tostring(getfenv(1)) .. "\t(" .. tablesize(getfenv(1)) .. " objects)");

local campaign_name = "prologue_03";

-- force reloading of the lua script library
package.loaded["lua_scripts.Campaign_Script_Header"] = nil;
require "lua_scripts.Campaign_Script_Header";

-- load in other scripts
package.path = package.path .. ";data/campaigns/" .. campaign_name .. "/?.lua";

scripting = Setup_Campaign(campaign_name);
EpisodicScripting = scripting;		-- hack to force cleanup

local function OnUICreated(context)
	CampaignUI.SetCameraMaxTiltAngle(1.15)
	CampaignUI.SetCameraMinDistance(8)
end

scripting.AddEventCallBack("UICreated", OnUICreated)

-- suppress unscripted advice
suspend_contextual_advice_for_campaign();

eh = event_handler:new(scripting.AddEventCallBack);
initialise_timers(eh);
initialise_advice(scripting, eh);
start_campaign_selection_listener(eh);
init_campaign_ui_state(eh);
suppress_events_on_startup(eh);
start_advice_navigation_listener(eh);


force_require("p3_turn_start");
force_require("p3_roman_turn_start");
force_require("p3_roman_turn_one");
force_require("p3_roman_pre_battle");
force_require("p3_roman_post_battle");
force_require("p3_settlement_capture");
force_require("p3_misc_events");
force_require("p3_common");


-------------------------------------------------------
-------------------------------------------------------
--	ONE TIME STARTUP
-------------------------------------------------------
-------------------------------------------------------


-- Post-load (including fresh game)
eh:add_listener(
	"rome_loading_game",
	"FirstTickAfterWorldCreated",
	true,
	function(context) 
		output("FirstTickAfterWorldCreated event has occurred");
		One_Time_Startup();
		
		-- if we've just come out of a battle, then defer the call to Roman_Turn_Start() to give the post-battle panel a chance to appear
		local pb = scripting.game_interface:model():pending_battle();
			
		if pb:is_active() and (pb:has_attacker() and pb:attacker():faction():name() == "pro_rome") or (pb:has_defender() and pb:defender():faction():name() == "pro_rome") then
			add_callback(function() Roman_Turn_Start() end, 2);
		else
			Roman_Turn_Start();
		end;
	end,
	false
);


function One_Time_Startup()
	Setup_Diplomacy();
	Watch_For_Movement_Points_Exhausted();
	Listen_For_Player_Recruitment();
	Watch_For_Pre_Battle_Panel();
	Listen_For_Development_Points();
	Listen_For_Greek_Discovery();
	
	Listen_For_Faction_Fame_Level_Up();
		
	scripting.game_interface:override_ui("disable_replace_general", true);
end;


-------------------------------------------------------
-------------------------------------------------------
--	SAVEGAME
-------------------------------------------------------
-------------------------------------------------------

function Save_Values(context)
	output("Saving game");
	
	scripting.game_interface:save_named_value("Current_Turn", Current_Turn, context);
	scripting.game_interface:save_named_value("BOOL_First_Turn_Completed", BOOL_First_Turn_Completed, context);
	scripting.game_interface:save_named_value("Bovianum_Attack_Turn", Bovianum_Attack_Turn, context);
	scripting.game_interface:save_named_value("BOOL_Should_Zero_Buxentum_Defenders_AP", BOOL_Should_Zero_Buxentum_Defenders_AP, context);
	scripting.game_interface:save_named_value("BOOL_Should_Zero_Malventum_Defenders_AP", BOOL_Should_Zero_Malventum_Defenders_AP, context);
	scripting.game_interface:save_named_value("BOOL_Autoresolve_Advice_Delivered", BOOL_Autoresolve_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Surround_And_Starve_Out_Advice_Delivered", BOOL_Surround_And_Starve_Out_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Raid_Stance_Advice_Delivered", BOOL_Raid_Stance_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Field_Battle_Victory_Advice_Delivered", BOOL_Field_Battle_Victory_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Settlement_Battle_Victory_Advice_Delivered", BOOL_Settlement_Battle_Victory_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Rebellion_Defeated", BOOL_Rebellion_Defeated, context);
	scripting.game_interface:save_named_value("BOOL_Rebellion_Defeated_Advice_Issued", BOOL_Rebellion_Defeated_Advice_Issued, context);
	scripting.game_interface:save_named_value("BOOL_First_Settlement_Captured", BOOL_First_Settlement_Captured, context);
	scripting.game_interface:save_named_value("BOOL_First_Settlement_Captured_Advice_Given", BOOL_First_Settlement_Captured_Advice_Given, context);
	scripting.game_interface:save_named_value("BOOL_Second_Settlement_Captured_Advice_Given", BOOL_Second_Settlement_Captured_Advice_Given, context);
	scripting.game_interface:save_named_value("BOOL_Gauls_Should_Declare_War", BOOL_Gauls_Should_Declare_War, context);
	scripting.game_interface:save_named_value("BOOL_Gauls_Have_Declared_War_During_End_Turn", BOOL_Gauls_Have_Declared_War_During_End_Turn, context);
	scripting.game_interface:save_named_value("BOOL_Gauls_Have_Declared_War", BOOL_Gauls_Have_Declared_War, context);
	scripting.game_interface:save_named_value("BOOL_Movement_Points_Advice_Delivered", BOOL_Movement_Points_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Unit_Strength_Advice_Should_Be_Delivered", BOOL_Unit_Strength_Advice_Should_Be_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Unit_Strength_Advice_Delivered", BOOL_Unit_Strength_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Greeks_Revealed", BOOL_Greeks_Revealed, context);
	scripting.game_interface:save_named_value("BOOL_Greeks_Revealed_Advice_Given", BOOL_Greeks_Revealed_Advice_Given, context);
	scripting.game_interface:save_named_value("BOOL_Recruitment_Advice_Delivered", BOOL_Recruitment_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Faction_Fame_Level_Up_Occurred", BOOL_Faction_Fame_Level_Up_Occurred, context);
	scripting.game_interface:save_named_value("BOOL_Faction_Fame_Level_Up_Advice_Given", BOOL_Faction_Fame_Level_Up_Advice_Given, context);
	scripting.game_interface:save_named_value("BOOL_Should_Attack_Bovianum", BOOL_Should_Attack_Bovianum, context);
	scripting.game_interface:save_named_value("BOOL_Development_Point_Advice_Delivered", BOOL_Development_Point_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Faction_Discovery_Advice_Delivered", BOOL_Faction_Discovery_Advice_Delivered, context);
	scripting.game_interface:save_named_value("BOOL_Buxentum_Mission_Issued", BOOL_Buxentum_Mission_Issued, context);
	scripting.game_interface:save_named_value("BOOL_Buxentum_Captured", BOOL_Buxentum_Captured, context);
	scripting.game_interface:save_named_value("BOOL_Buxentum_Attack_Fleet_Spawned", BOOL_Buxentum_Attack_Fleet_Spawned, context);
	scripting.game_interface:save_named_value("BOOL_Allow_Diplomacy_With_Greeks", BOOL_Allow_Diplomacy_With_Greeks, context);
	scripting.game_interface:save_named_value("BOOL_Should_Issue_Culture_Advice", BOOL_Should_Issue_Culture_Advice, context);
	scripting.game_interface:save_named_value("BOOL_Culture_Advice_Issued", BOOL_Culture_Advice_Issued, context);
	scripting.game_interface:save_named_value("BOOL_Rebels_Should_Attack_Velitrae", BOOL_Rebels_Should_Attack_Velitrae, context);
	
	scripting.game_interface:save_named_value("BOOL_Malventum_Visited", BOOL_Malventum_Visited, context);
	scripting.game_interface:save_named_value("BOOL_Buxentum_Visited", BOOL_Buxentum_Visited, context);
	scripting.game_interface:save_named_value("BOOL_Lucera_Visited", BOOL_Lucera_Visited, context);
	scripting.game_interface:save_named_value("BOOL_Aternum_Visited", BOOL_Aternum_Visited, context);
	
	if BOOL_Saving_On_Turn_Start then
		scripting.game_interface:disable_saving_game(true);
		Continue_Roman_Turn_Start_After_Saving();
	end;	
end;


function Load_Values(context)
	output("Loading game");
	
	BOOL_Turn_Started_From_Save_Game = true;
	
	output("Current_Turn is " .. tostring(Current_Turn) .. ", Bovianum_Attack_Turn is " .. tostring(Bovianum_Attack_Turn));
	Current_Turn = scripting.game_interface:load_named_value("Current_Turn", 0, context);
	BOOL_First_Turn_Completed = scripting.game_interface:load_named_value("BOOL_First_Turn_Completed", false, context);
	Bovianum_Attack_Turn = scripting.game_interface:load_named_value("Bovianum_Attack_Turn", 0, context);
	output("Post load:: Current_Turn is " .. tostring(Current_Turn) .. ", Bovianum_Attack_Turn is " .. tostring(Bovianum_Attack_Turn));
	BOOL_Should_Zero_Buxentum_Defenders_AP = scripting.game_interface:load_named_value("BOOL_Should_Zero_Buxentum_Defenders_AP", false, context);
	BOOL_Should_Zero_Malventum_Defenders_AP = scripting.game_interface:load_named_value("BOOL_Should_Zero_Malventum_Defenders_AP", false, context);
	BOOL_Autoresolve_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Autoresolve_Advice_Delivered", false, context);
	BOOL_Surround_And_Starve_Out_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Surround_And_Starve_Out_Advice_Delivered", false, context);
	BOOL_Raid_Stance_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Raid_Stance_Advice_Delivered", false, context);
	BOOL_Field_Battle_Victory_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Field_Battle_Victory_Advice_Delivered", false, context);
	BOOL_Settlement_Battle_Victory_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Settlement_Battle_Victory_Advice_Delivered", false, context);
	BOOL_Rebellion_Defeated = scripting.game_interface:load_named_value("BOOL_Rebellion_Defeated", false, context);
	BOOL_Rebellion_Defeated_Advice_Issued = scripting.game_interface:load_named_value("BOOL_Rebellion_Defeated_Advice_Issued", false, context);
	BOOL_First_Settlement_Captured = scripting.game_interface:load_named_value("BOOL_First_Settlement_Captured", false, context);
	BOOL_First_Settlement_Captured_Advice_Given = scripting.game_interface:load_named_value("BOOL_First_Settlement_Captured_Advice_Given", false, context);
	BOOL_Second_Settlement_Captured_Advice_Given = scripting.game_interface:load_named_value("BOOL_Second_Settlement_Captured_Advice_Given", false, context);
	BOOL_Gauls_Should_Declare_War = scripting.game_interface:load_named_value("BOOL_Gauls_Should_Declare_War", false, context);
	BOOL_Gauls_Have_Declared_War_During_End_Turn = scripting.game_interface:load_named_value("BOOL_Gauls_Have_Declared_War_During_End_Turn", false, context);
	BOOL_Gauls_Have_Declared_War = scripting.game_interface:load_named_value("BOOL_Gauls_Have_Declared_War", false, context);
	BOOL_Movement_Points_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Movement_Points_Advice_Delivered", false, context);
	BOOL_Unit_Strength_Advice_Should_Be_Delivered = scripting.game_interface:load_named_value("BOOL_Unit_Strength_Advice_Should_Be_Delivered", false, context);
	BOOL_Unit_Strength_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Unit_Strength_Advice_Delivered", false, context);
	BOOL_Greeks_Revealed = scripting.game_interface:load_named_value("BOOL_Greeks_Revealed", false, context);
	BOOL_Greeks_Revealed_Advice_Given = scripting.game_interface:load_named_value("BOOL_Greeks_Revealed_Advice_Given", false, context);
	BOOL_Recruitment_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Recruitment_Advice_Delivered", false, context);
	BOOL_Faction_Fame_Level_Up_Occurred = scripting.game_interface:load_named_value("BOOL_Faction_Fame_Level_Up_Occurred", false, context);
	BOOL_Faction_Fame_Level_Up_Advice_Given = scripting.game_interface:load_named_value("BOOL_Faction_Fame_Level_Up_Advice_Given", false, context);
	BOOL_Should_Attack_Bovianum = scripting.game_interface:load_named_value("BOOL_Should_Attack_Bovianum", false, context);
	BOOL_Development_Point_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Development_Point_Advice_Delivered", false, context);
	BOOL_Faction_Discovery_Advice_Delivered = scripting.game_interface:load_named_value("BOOL_Faction_Discovery_Advice_Delivered", false, context);
	BOOL_Buxentum_Mission_Issued = scripting.game_interface:load_named_value("BOOL_Buxentum_Mission_Issued", false, context);
	BOOL_Buxentum_Captured = scripting.game_interface:load_named_value("BOOL_Buxentum_Captured", false, context);
	BOOL_Buxentum_Attack_Fleet_Spawned = scripting.game_interface:load_named_value("BOOL_Buxentum_Attack_Fleet_Spawned", false, context);
	BOOL_Allow_Diplomacy_With_Greeks = scripting.game_interface:load_named_value("BOOL_Allow_Diplomacy_With_Greeks", false, context);
	BOOL_Should_Issue_Culture_Advice = scripting.game_interface:load_named_value("BOOL_Should_Issue_Culture_Advice", false, context);
	BOOL_Culture_Advice_Issued = scripting.game_interface:load_named_value("BOOL_Culture_Advice_Issued", false, context);
	BOOL_Rebels_Should_Attack_Velitrae = scripting.game_interface:load_named_value("BOOL_Rebels_Should_Attack_Velitrae", false, context);
	
	BOOL_Malventum_Visited = scripting.game_interface:load_named_value("BOOL_Malventum_Visited", false, context);
	BOOL_Buxentum_Visited = scripting.game_interface:load_named_value("BOOL_Buxentum_Visited", false, context);
	BOOL_Lucera_Visited = scripting.game_interface:load_named_value("BOOL_Lucera_Visited", false, context);
	BOOL_Aternum_Visited = scripting.game_interface:load_named_value("BOOL_Aternum_Visited", false, context);
end;


add_loadgame_callback(eh, function(context) Load_Values(context) end)
add_savegame_callback(eh, function(context) Save_Values(context) end)

-------------------------------------------------------
-------------------------------------------------------
--	VALUES
-------------------------------------------------------
-------------------------------------------------------

Current_Turn = 0;
BOOL_First_Turn_Completed = false;
Bovianum_Attack_Turn = 0;
BOOL_Should_Zero_Buxentum_Defenders_AP = false;
BOOL_Should_Zero_Malventum_Defenders_AP = false;
BOOL_Autoresolve_Advice_Delivered = false;
BOOL_Surround_And_Starve_Out_Advice_Delivered = false;
BOOL_Raid_Stance_Advice_Delivered = false;
BOOL_Field_Battle_Victory_Advice_Delivered = false;
BOOL_Settlement_Battle_Victory_Advice_Delivered = false;
BOOL_Rebellion_Defeated = false;
BOOL_Rebellion_Defeated_Advice_Issued = false;
BOOL_First_Settlement_Captured = false;
BOOL_First_Settlement_Captured_Advice_Given = false;
BOOL_Second_Settlement_Captured_Advice_Given = false;
BOOL_Gauls_Should_Declare_War = false;
BOOL_Gauls_Have_Declared_War_During_End_Turn = false;
BOOL_Gauls_Have_Declared_War = false;
BOOL_Movement_Points_Advice_Delivered = false;
BOOL_Unit_Strength_Advice_Should_Be_Delivered = false;
BOOL_Unit_Strength_Advice_Delivered = false;
BOOL_Greeks_Revealed = false;
BOOL_Greeks_Revealed_Advice_Given = false;
BOOL_Recruitment_Advice_Delivered = false;
BOOL_Faction_Fame_Level_Up_Occurred = false;
BOOL_Faction_Fame_Level_Up_Advice_Given = false;
BOOL_Should_Attack_Bovianum = false;
BOOL_Development_Point_Advice_Delivered = false;
BOOL_Faction_Discovery_Advice_Delivered = false;
BOOL_Buxentum_Mission_Issued = false;
BOOL_Buxentum_Captured = false;
BOOL_Buxentum_Attack_Fleet_Spawned = false;
BOOL_Allow_Diplomacy_With_Greeks = false;
BOOL_Should_Issue_Culture_Advice = false;
BOOL_Culture_Advice_Issued = false;
BOOL_Rebels_Should_Attack_Velitrae = false;

BOOL_Malventum_Visited = false;
BOOL_Buxentum_Visited = false;
BOOL_Lucera_Visited = false;
BOOL_Aternum_Visited = false;

names_prepend_str = "names_name_";

KEY_GAIUS = "2147319519";
KEY_SILANUS = "2147319628";

KEY_SPURIUS = "2147337767";
KEY_PLAUTUS = "2147329276";

KEY_SEXTUS = "2147319537";
KEY_TRANQUILLUS = "2147328390";

KEY_APPIUS = "2147319536";
KEY_SCAPULA = "2147329412";

KEY_SEPTIMUS = "2147319544";
KEY_CALVUS = "2147328659";

Rom_Army_01 = "faction:pro_rome,forename:" .. KEY_GAIUS .. ",surname:" .. KEY_SILANUS;

Sam_Army_01 = "faction:pro_samnites,forename:" .. KEY_SPURIUS .. ",surname:" .. KEY_PLAUTUS; 		-- previously attacked Lucanians, starts in Buxentum
--Sam_Army_02 = "faction:pro_samnites,forename:" .. KEY_LUCIUS .. ",surname:" .. KEY_MACER;			-- dead
Sam_Army_03 = "faction:pro_samnites,forename:" .. KEY_SEXTUS .. ",surname:" .. KEY_TRANQUILLUS;		-- starts in Malventum
Sam_Army_04 = "faction:pro_samnites,forename:" .. KEY_APPIUS .. ",surname:" .. KEY_SCAPULA;			-- starts in Bovianum
Sam_Army_05 = "faction:pro_samnites,forename:" .. KEY_SEPTIMUS .. ",surname:" .. KEY_CALVUS;		-- starts in Salernum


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


All_Samnite_Armies = {
	Sam_Army_01,
	Sam_Army_03,
	Sam_Army_04,
	Sam_Army_05
};

Roman_Starting_Regions = {
	"pro_campania_cilento",
	"pro_latium_latium",
	"pro_campania_campania",
	"pro_latium_volsci"
};

Samnite_Starting_Regions = {
	"pro_campania_cilento",
	"pro_latium_latium",
	"pro_campania_campania",
	"pro_latium_volsci"
};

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


-------------------------------------------------------
-------------------------------------------------------
--	FACTION TURN OUTPUT
-------------------------------------------------------
-------------------------------------------------------	
	
eh:add_listener(
	"faction_turn_output",
	"FactionTurnStart",
	true, 
	function(context) 
		local current_faction = context:faction():name();
		output(current_faction .. " is starting turn " .. Current_Turn);
		--scripting.game_interface:show_shroud(false);
	end,
	true
);


-------------------------------------------------------
-------------------------------------------------------
--	UI LOCKING/UNLOCKING
-------------------------------------------------------
-------------------------------------------------------	

function Lock_UI()

	output("Lock_UI() called, BOOL_UI_Locked is " .. tostring(BOOL_UI_Locked));
	
	if BOOL_UI_Locked then
		return;
	end;
	
	BOOL_UI_Locked = true;

	output("::LOCKING UI::");
	
	---------------------------------------
	-- Lock all ui
	---------------------------------------
	
	lock_campaign_ui();

	---------------------------------------
	-- Army/settlement selection
	---------------------------------------
		
	enable_character_selection_whitelist(eh);
	enable_settlement_selection_whitelist(eh);
	
	---------------------------------------
	-- Hide radar/info panel
	---------------------------------------
	
	--scripting.game_interface:override_ui("disable_side_panels", true);
	ui_state.disable_side_panels:lock(true);
	UIComponent(scripting.m_root:Find("button_toggle_radar")):InterfaceFunction("Show", false);
	UIComponent(scripting.m_root:Find("button_toggle_full_info_panel")):InterfaceFunction("Show", false);
end;





















function Unlock_UI()
	output("Unlock_UI() called, BOOL_UI_Locked is " .. tostring(BOOL_UI_Locked));
	
	if not BOOL_UI_Locked then
		return;
	end;
	
	BOOL_UI_Locked = false;

	output("::UNLOCKING UI::");
	
	---------------------------------------
	-- Unlock all ui
	---------------------------------------
	
	unlock_campaign_ui();
	
	---------------------------------------
	-- Army/settlement selection
	---------------------------------------
		
	disable_character_selection_whitelist(eh);
	disable_settlement_selection_whitelist(eh);
	
	---------------------------------------
	-- Hide radar/info panel
	---------------------------------------

	add_callback(
		function() 
			if not BOOL_UI_Locked then
				-- scripting.game_interface:override_ui("disable_side_panels", false);
				ui_state.disable_side_panels:unlock(true);
				UIComponent(scripting.m_root:Find("button_toggle_radar")):InterfaceFunction("Show", true);
				UIComponent(scripting.m_root:Find("button_toggle_full_info_panel")):InterfaceFunction("Show", true);
			end;
		end,
		1.5
	);
end;


-------------------------------------------------------
-------------------------------------------------------
--	SETUP DIPLOMACY
-------------------------------------------------------
-------------------------------------------------------	

diplomacy_types = {
	"trade agreement",
	"hard military access",
	"cancel hard military access",
	"military alliance", 
	"regions",
	"technology",
	"state gift",
	"payments",
	"vassal",
	"peace",
	"war",
	"join war",
	"break trade",
	"break alliance",
	"hostages",
	"marriage",
	"non aggression pact",
	"soft military access",
	"cancel soft military access",
	"defensive alliance",
	"client state",
	"form confederation",
	"break non aggression pact",
	"break soft military access",
	"break defensive alliance",
	"break vassal",
	"break client state",
	"state gift unilateral"
};

function Setup_Diplomacy()
	local factions = {
		"pro_rome",
		"pro_samnites",
		"pro_gaul",
		"pro_greek_cities"
	};
	
	inc_tab();
	
	-- go through each faction and disable all diplomacy types between that faction and each other faction
	for i = 1, #factions do
		local cur_first_f = factions[i];
		
		for j = 1, #factions do
			local cur_second_f = factions[j];
			
			if cur_first_f ~= cur_second_f then
				for k = 1, #diplomacy_types do
					-- output("Disabling diplomacy option " .. diplomacy_types[k] .. " between " .. cur_first_f .. " and " .. cur_second_f);
					scripting.game_interface:force_diplomacy(cur_first_f, cur_second_f, diplomacy_types[k], false, false);
				end;
			end;
		end;
	end;
	
	dec_tab();
	
	scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction("pro_greek_cities", "pro_rome", "CAI_STRATEGIC_STANCE_BEST_FRIENDS");
	scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction("pro_gaul", "pro_rome", "CAI_STRATEGIC_STANCE_VERY_UNFRIENDLY");
	scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction("pro_gaul", "pro_samnites", "CAI_STRATEGIC_STANCE_VERY_FRIENDLY");
	scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction("pro_samnites", "pro_gaul", "CAI_STRATEGIC_STANCE_VERY_FRIENDLY");
	scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction("pro_samnites", "pro_greek_cities", "CAI_STRATEGIC_STANCE_NEUTRAL");
	scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction("pro_gaul", "pro_greek_cities", "CAI_STRATEGIC_STANCE_NEUTRAL");
	scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction("pro_greek_cities", "pro_samnites", "CAI_STRATEGIC_STANCE_NEUTRAL");
	scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction("pro_greek_cities", "pro_gaul", "CAI_STRATEGIC_STANCE_NEUTRAL");
	
	if BOOL_Allow_Diplomacy_With_Greeks then
		Allow_All_Diplomacy_With_Greeks();
	end;
	
	Allow_Gauls_To_Declare_War_If_Appropriate();
end;


function Allow_All_Diplomacy_With_Greeks()
	for i = 1, #diplomacy_types do
		scripting.game_interface:force_diplomacy("pro_rome", "pro_greek_cities", diplomacy_types[i], true, true);
	end;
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
		function() 
			unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);
			callback();
		end, 
		false
	);
end;









-------------------------------------------------------
-------------------------------------------------------
--	RESTRICTING BUILDINGS
-------------------------------------------------------
-------------------------------------------------------



restricted_building_records = {
	"pro_ROMAN_city_major_1",
	"pro_ROMAN_city_major_2",
	"pro_ROMAN_city_major_3",
	"pro_ROMAN_city_major_4",
	"pro_ROMAN_military_equipment_1",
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

function Restrict_Building_Records(value)
	local func = function(rec) scripting.game_interface:remove_event_restricted_building_record(rec) end;
	
	if value then
		func = function(rec) scripting.game_interface:add_event_restricted_building_record(rec) end;
	end;
	
	for i = 1, #restricted_building_records do
		local current_rec = restricted_building_records[i];
	
		func(current_rec);
	end;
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
