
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

out.ting("P2_start.lua loaded");
out.ting("\t_G is " .. tostring(_G) .. "\t(" .. tablesize(_G) .. " objects)");
out.ting("\tgetfenv(1) is " .. tostring(getfenv(1)) .. "\t(" .. tablesize(getfenv(1)) .. " objects)");

local campaign_name = "prologue_02";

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

scripting.AddEventCallBack("UICreated", OnUICreated)

-- suppress unscripted advice
suspend_contextual_advice_for_campaign();

eh = event_handler:new(scripting.AddEventCallBack);
initialise_timers(eh);
initialise_advice(scripting, eh);
start_campaign_selection_listener(eh);
start_advice_navigation_listener(eh);
init_campaign_ui_state(eh);
suppress_events_on_startup(eh);

force_require("P2_gameplay");



-------------------------------------------------------
-------------------------------------------------------
--	SAVEGAME
-------------------------------------------------------
-------------------------------------------------------

function Save_Values(context)
	output("Saving game");
		
	T1_Game_Has_Saved();
end;

function Load_Values(context)
	output("Loading game");
end;

add_loadgame_callback(eh, function(context) Load_Values(context) end);
add_savegame_callback(eh, function(context) Save_Values(context) end);


-------------------------------------------------------
-------------------------------------------------------
--	VALUES
-------------------------------------------------------
-------------------------------------------------------

Current_Turn = 0;
names_prepend_str = "names_name_";
BOOL_T1_Skip_Cutscenes = false;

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

-------------------------------------------------------
-------------------------------------------------------
--	FACTION TURN START
-------------------------------------------------------
-------------------------------------------------------	
	
	
-- game load
eh:add_listener(
	"rome_loading_game",
	"FirstTickAfterWorldCreated",
	true,
	function(context) 
		output("FirstTickAfterWorldCreated event has occurred");
		One_Time_Setup();
		Roman_Turn_Start();
	end,
	false
);


eh:add_listener(
	"rome_start_turn",
	"FactionBeginTurnPhaseNormal",
	function(context) return context:faction():name() == "pro_rome" end,
	function(context)
		local current_faction = context:faction():name();
		output(current_faction .. " is starting turn " .. Current_Turn);
		
		if current_faction == "pro_rome" then
			Roman_Turn_Start();
		elseif current_faction ~= "pro_rome" and current_faction ~= "rebels" then
			output("Disabling movement and end turn !!");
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
	
	-- set tax level to low
	scripting.game_interface:set_tax_rate("pro_rome", 0);
		
	ui_state.saving:set_allowed(false);
	ui_state.missions:set_allowed(false);
	ui_state.incentives:set_allowed(false);
	ui_state.stances:set_allowed(false);
	ui_state.province_details:set_allowed(false);
	ui_state.character_details:set_allowed(false);
	ui_state.raise_army:set_allowed(false);
	ui_state.recruit_units:set_allowed(false);
	ui_state.enlist_agent:set_allowed(false);
	ui_state.recruit_mercenaries:set_allowed(false);
	ui_state.faction_button:set_allowed(false);
	ui_state.finance:set_allowed(false);
	ui_state.technology:set_allowed(false);
	ui_state.diplomacy:set_allowed(false);
	ui_state.enlist_navy:set_allowed(false);
	ui_state.end_turn:set_allowed(false);
	ui_state.tax_exemption:set_allowed(false);
	ui_state.autoresolve:set_allowed(false);
	ui_state.maintain_siege:set_allowed(false);
	ui_state.cancel_siege_weapons:set_allowed(false);
	ui_state.retreat:set_allowed(false);
	ui_state.dismantle_building:set_allowed(false);
	ui_state.disband_unit:set_allowed(false);
	ui_state.repair_building:set_allowed(false);
	ui_state.cancel_construction:set_allowed(false);
	ui_state.cancel_recruitment:set_allowed(false);
	ui_state.construction_site:set_allowed(false);
	ui_state.disable_end_of_turn_warnings:set_allowed(false);
	ui_state.upgrade_unit:set_allowed(false);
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

	Setup_Diplomacy();
	
	-- setup link to Salernum battle
	scripting.game_interface:add_custom_battlefield(
		"salernum",											-- string identifier
		108.6, 												-- x co-ord
		140.6, 												-- y co-ord
		5,													-- radius around position
		true,												-- will campaign be dumped
		"prologue_25",										-- loading override
		"campaigns/prologue_02/P2_salernum.lua",			-- script override
		"",													-- entire battle override
		0													-- human alliance when battle override
	);
end;



-------------------------------------------------------
-------------------------------------------------------
--	COMMON TURN START
-------------------------------------------------------
-------------------------------------------------------

function Common_Turn_Start_Setup()
	Force_Shroud();
end;




-------------------------------------------------------
-------------------------------------------------------
--	DIPLOMACY
-------------------------------------------------------
-------------------------------------------------------



function Setup_Diplomacy()
	local factions = {
		"pro_rome",
		"pro_samnites",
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




-------------------------------------------------------
-------------------------------------------------------
--	FORCING THE SHROUD
-------------------------------------------------------
-------------------------------------------------------	


function Force_Shroud()

	scripting.game_interface:make_region_visible_in_shroud("pro_rome", "pro_campania_cilento");	
	scripting.game_interface:make_neighbouring_regions_visible_in_shroud();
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

