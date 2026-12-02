


-------------------------------------------------------
-------------------------------------------------------
--	ROMAN TURN START
-------------------------------------------------------
-------------------------------------------------------


function Roman_Turn_Start()
	output("Roman_Turn_Start() called");

	if not scripting.game_interface:model():is_player_turn() then
		-- we must have come here from a battle fought during the end turn
		output("\t...it's not the player's turn, exiting");
		return;
	end;

	BOOL_Is_Players_Turn = true;
		
	if Has_Player_Lost() then
		return;
	end;
	
	if Has_Player_Won() then
		return;
	end;
		
	if BOOL_Turn_Started_From_Save_Game then
		-- don't save
		BOOL_Turn_Started_From_Save_Game = false;
		Continue_Roman_Turn_Start_After_Saving();
	else	
		BOOL_Saving_On_Turn_Start = true;
		scripting.game_interface:disable_saving_game(false);
		scripting.game_interface:autosave_at_next_opportunity();
	end;
end;



function Continue_Roman_Turn_Start_After_Saving()
	BOOL_Saving_On_Turn_Start = false;
	
	-- Current_Turn = Current_Turn + 1;
	Current_Turn = scripting.game_interface:model():turn_number();

	set_section_for_output("T" .. tostring(Current_Turn));
	
	output("Romans starting new turn");
						
	if Current_Turn == 1 and not BOOL_First_Turn_Completed then
		T1_Setup_Start();
		return;
	end;
	
	-- check that we're in a state where we can show an event
	if UIComponent(scripting.m_root:Find("popup_pre_battle")):Visible() then
		return;
	end;
	
	if BOOL_Should_Attack_Bovianum and scripting.game_interface:model():turn_number() == Bovianum_Attack_Turn + 3 then
		Prepare_To_Start_Attack_On_Bovianum();
	--elseif Current_Turn >= Final_Turn then
	--	Prepare_To_End_Campaign_On_Timeout();	
	elseif BOOL_Rebellion_Defeated and not BOOL_Rebellion_Defeated_Advice_Issued then
		Prepare_For_Rebellion_Defeated();	
	elseif Should_Spawn_Buxentum_Attack_Fleet() then
		-- do nothing, the above function does it all
	elseif BOOL_First_Settlement_Captured and not BOOL_First_Settlement_Captured_Advice_Given then
		Player_Captures_First_Settlement();
	elseif BOOL_Gauls_Have_Declared_War_During_End_Turn then
		Issue_Gauls_Declare_War_Advice();
	elseif Issue_Raid_Stance_Advice_If_Appropriate() then
		-- do nothing, the above function does it all
	elseif BOOL_Faction_Fame_Level_Up_Occurred and not BOOL_Faction_Fame_Level_Up_Advice_Given then
		Prepare_To_Deliver_Fame_Up_Advice();	
	elseif Issue_Unit_Strength_Advice_If_Appropriate() then
		-- do nothing, the above function does it all
	elseif Has_Region_Gained_Development_Point() then
		-- do nothing, the above function does it all
	elseif Should_Issue_Greeks_Revealed_Advice() then
		Prepare_To_Issue_Greeks_Revealed_Advice();
	elseif BOOL_Should_Issue_Culture_Advice and not BOOL_Culture_Advice_Issued then
		Issue_Culture_Advice();
	else	
		-- add_callback(function() Check_Campaign_End_Advice() end, 2, "Campaign_End_Advice");
	end;
	
	-- OTHER THINGS TO TEST FOR
			
	-- One turn after agents advice
		-- Gauls declare war
			-- TODO :: suppression of diplomacy needs to work
			-- TODO :: faction leader declares war needs to supply target faction?
	
	-- After capture of second territory
		-- Construct champion
			
	-- Some suitable turn after capture of second territory
		-- Talk about loyalty ?
				
	-- On capture of Gallic settlement
		-- After siege talk, talk about culture
		-- Talk about action to convert culture
		
			-- TODO :: find out about culture conversion
			
	-- Ambush
		-- Silanus response
		
	-- War with the Greeks
		-- Silanus response
	
	-- Capturing Settlements
		
	-- Losing Settlements
	
	-- Coming under siege
	
	-- About to lose siege
	
	-- Traits
		
	-- Bankrupcy
		-- armies stop replenishing, lose morale, and units may desert

	Turn_Start_Unlock_UI_If_Appropriate();
end;


function Turn_Start_Unlock_UI_If_Appropriate()
	if not BOOL_UI_Locked then
		ui_state.saving:unlock();
		ui_state.events_panel:unlock();
		ui_state.events_rollout:unlock();
	end;
end;












-------------------------------------------------------
-------------------------------------------------------
--	REBELLION DEFEATED
-------------------------------------------------------
-------------------------------------------------------


function Prepare_For_Rebellion_Defeated()
	add_modal_section(function() Rebellion_Defeated() end, nil, true);
end;


function Rebellion_Defeated()
	output("Rebellion_Defeated() called");
	
	CampaignUI.ClearSelection();
	
	-- character/settlement whitelists
	clear_settlement_selection_whitelist();	
	clear_character_selection_whitelist();
	
	BOOL_Rebellion_Defeated_Advice_Issued = true;
	
	-- re-enable launching to battlefield	
	ui_state.prebattle_attack:set_allowed(true);
	ui_state.retreat:set_allowed(true);
	
	-- re-enable sally forth button
	ui_state.sally_forth_button:set_allowed(true);

	--advice
	add_callback(
		function()
			-- With the rebels crushed, the rule of law in Rome now goes unquestioned. Silanus: despite your military background, it is time for you to take a full interest in civic affairs.
			show_advice("Rom.Pro.Camp2.AD.106", true, true);
			progress_on_advice_dismissed(function() Player_Has_Dismissed_Advice_Rebellion_Defeated() end);
		end, 
		1
	);	
end;


function Player_Has_Dismissed_Advice_Rebellion_Defeated()
	output("Player_Has_Dismissed_Advice_Rebellion_Defeated() called");
	
	add_callback(function() Start_Balance_Taxes_Intro() end, 1);
end;





-------------------------------------------------------
-------------------------------------------------------
--	BALANCE TAXES
-------------------------------------------------------
-------------------------------------------------------

function Start_Balance_Taxes_Intro()
	output("Start_Balance_Taxes_Intro() called");
		
	-- steal control
	scripting.game_interface:steal_user_input(false);
	CampaignUI.ToggleCinematicBorders(true);
	
	-- move camera
	local x, y, z, h = CampaignUI.GetCameraPosition();
	scroll_camera_with_direction(6, {x, y, z, h}, {44.3, 182.7, 0.88, 0});
	
	-- advice
	add_callback(
		function() 
			-- We have concealed matters of state from you until now, but you will appreciate that military successes can only be built on civil foundations.
			-- The wheels of war are turned by money. A sound economy and thriving populace will fuel our ambitions of conquest.
			show_advice("Rom.Pro.Camp2.AD.105") 
			add_infotext(2, "Rom.Pro.Camp2.Info.230", "Rom.Pro.Camp2.Info.231", "Rom.Pro.Camp2.Info.232", "Rom.Pro.Camp2.Info.233");
		end, 
		1
	);	
	
	add_callback(function() Start_Balance_Taxes_End_Cutscene() end, 5);
end;


function Start_Balance_Taxes_End_Cutscene()
	output("Start_Balance_Taxes_End_Cutscene() called");
	
	-- allow selection of Rome
	add_settlement_selection_whitelist("pro_latium_latium");
	
	-- objective
	set_objective("Rom.Pro.Camp2.Objective_04");

	-- release control
	scripting.game_interface:steal_user_input(false);
	CampaignUI.ToggleCinematicBorders(false);
	
	-- activate finance button
	ui_state.finance:set_allowed(true);
	
	-- allow tax exemption from here
	ui_state.tax_exemption:set_allowed(true);
		
	Listen_For_Finance_Panel_Balance_Taxes()
end;




function Listen_For_Finance_Panel_Balance_Taxes()
	output("Rome_Selected_Balance_Taxes() called");
	
	-- highlight finance button
	scripting.HighlightComponent("button_finance", true, false);

	-- watch for finance panel
	eh:add_listener(
		"balance_taxes_finance_screen_opened",
		"PanelOpenedCampaign",
		function(context) return context.string == "finance_screen" end,
		function(context) Player_Has_Opened_Finance_Screen_Balance_Taxes() end,
		false
	);
end;


function Player_Has_Opened_Finance_Screen_Balance_Taxes()
	output("Player_Has_Opened_Finance_Screen_Balance_Taxes() called");
		
	-- listen for panel closed
	eh:remove_listener("balance_taxes_deselect");
	eh:add_listener(
		"balance_taxes_deselect",
		"PanelClosedCampaign",
		true,
		function() 		
			-- stop tax rate listener
			eh:remove_listener("tax_rate_changing_balance_taxes");
		
			Listen_For_Finance_Panel_Balance_Taxes();
		end,
		false
	);
	
	-- unhighlight finance button
	scripting.HighlightComponent("button_finance", false, false);
	
	-- add infotext
	Add_Finance_Screen_Infotext_Balance_Taxes();
	
	-- listen for tax level being changed to correct value
	eh:add_listener(
		"tax_rate_changing_balance_taxes",
		"GovernorshipTaxRateChanged",
		function(context) 
			output("context:faction():tax_level() = " .. tostring(context:faction():tax_level()));
			return context:faction():tax_level() <= 130
		end,
		function(context) Player_Has_Balanced_Taxes() end,
		false
	);
end;

BOOL_Finance_Screen_Infotext_Added = false;

function Add_Finance_Screen_Infotext_Balance_Taxes()
	if BOOL_Finance_Screen_Infotext_Added then
		return;
	end;
	
	BOOL_Finance_Screen_Infotext_Added = true;
	add_infotext(0, "Rom.Pro.Camp2.Info.234", "Rom.Pro.Camp2.Info.235");
end;


function Player_Has_Balanced_Taxes()
	output("Player_Has_Balanced_Taxes() called");
	
	-- stop listener for settlement deselected
	eh:remove_listener("balance_taxes_deselect");
	
	-- objective
	complete_objective("Rom.Pro.Camp2.Objective_04");
	add_callback(function() remove_objective("Rom.Pro.Camp2.Objective_04") end, 4);
	
	-- advice
	add_callback(
		function()
			-- While overtaxation brings its own problems, it is equally important to keep a positive balance sheet. This war cannot be won without money coming in.
			show_advice("Rom.Pro.Camp2.AD.122", true, true);
			progress_on_advice_dismissed(function() Issue_Bovianum_Mission() end);
		end, 
		1
	);
	
	-- infotext
	add_infotext(0, "-Rom.Pro.Camp2.Info.235", "Rom.Pro.Camp2.Info.236");
end;
	
	
	
function Issue_Bovianum_Mission()
	output("Issue_Bovianum_Mission() called");

	clear_infotext();
	
	-- advice
	-- Excellent! With matters settled at home, attention can turn to the Samnites once again. The Senate have decreed that they must not be allowed to threaten Rome again. 
	-- Consul Rutilus must be recovered! Bovianum must fall!
	add_callback(function() show_advice("Rom.Pro.Camp2.AD.107") end, 1);
	
	-- allow mission to appear
	ui_state.events_panel:unlock();
	
	-- mission to take down Bovianum
	add_callback(
		function() 
			scripting.game_interface:trigger_custom_mission("pro_rome", "pro_destroy_samnites")
	
			-- highlight accept button
			scripting.HighlightComponent("button_accept", true, false, "events");
			
			progress_on_mission_accepted(
				function()
					-- prevent events panel from opening
					ui_state.events_panel:lock();
			
					scripting.HighlightComponent("button_accept", false, false, "events");
					Player_Has_Accepted_Bovianum_Mission()
				end
			);
		end,
		3
	);
end;


function Player_Has_Accepted_Bovianum_Mission()
	output("Player_Has_Accepted_Bovianum_Mission() called");

	clear_settlement_selection_whitelist();	
	clear_character_selection_whitelist();
	
	-- issue naval invasion mission now
	add_callback(
		function()
			add_modal_section(function() Issue_Naval_Invasion_Mission() end, nil, true);
			next_modal_section();
		end, 
		1
	);
end;







-------------------------------------------------------
-------------------------------------------------------
--	BUXENTUM SEA INVASION MISSION
-------------------------------------------------------
-------------------------------------------------------

function Issue_Naval_Invasion_Mission()
	output("Issue_Naval_Invasion_Mission() called");
	
	-- advice 
	add_callback(
		function()
			-- The Samnites will be fortifying the mountain passes inland from Salernum, but Buxentum to the south is relatively undefended. 
			-- Some Lucanian exiles are offering a substantial reward if we retake the city for Rome. To achieve surprise, however, we should invade by sea.
			show_advice("Rom.Pro.Camp2.AD.110", true);
			add_infotext(2, "Rom.Pro.Camp2.Info.240", "Rom.Pro.Camp2.Info.241", "Rom.Pro.Camp2.Info.242", "Rom.Pro.Camp2.Info.243");
			
			camera_pan_to_location(scripting, 132.6, 116.1, 4, false);
		end, 
		1
	);
				
	-- mission
	add_callback(
		function()
			-- allow events panel to open
			ui_state.events_panel:unlock();
		
			scripting.game_interface:trigger_custom_mission("pro_rome", "pro_capture_buxentum");
			BOOL_Buxentum_Mission_Issued = true;
			
			-- highlight accept button
			scripting.HighlightComponent("button_accept", true, false, "events");
			
			progress_on_mission_accepted(
				function()
					-- prevent events panel from opening
					ui_state.events_panel:lock();
					
					-- unhighlight accept button
					scripting.HighlightComponent("button_accept", false, false, "events");
					next_modal_section() 
				end
			);			
		end, 
		5
	);
	
	
end;









-------------------------------------------------------
-------------------------------------------------------
--	MOVEMENT POINTS EXHAUSTED
-------------------------------------------------------
-------------------------------------------------------

function Watch_For_Movement_Points_Exhausted()
	if BOOL_Movement_Points_Advice_Delivered then
		return;
	end;
	
	eh:add_listener(
		"movement_point_exhausted_watch",
		"MovementPointsExhausted",
		function(context) 
			output("?????????????? MovementPointsExhausted event has happened, faction is " .. tostring(context:character():faction():name()) .. " and BOOL_Is_Players_Turn is " .. tostring(BOOL_Is_Players_Turn));
			return context:character():faction():name() == "pro_rome" and BOOL_Is_Players_Turn
		end,
		function(context)
			local params = {
				x = context:character():display_position_x(),
				y = context:character():display_position_y()
			};
			
			output("?????????????? adding MovementPointsExhausted modal section");
			add_modal_section(function(params) Deliver_Movement_Points_Advice(params) end, params, false);
		end,
		false
	);
end;



function Deliver_Movement_Points_Advice(params)
	output("Delivering movement points advice");
	
	camera_pan_to_location(scripting, params.x, params.y, 2, false);
	
	BOOL_Movement_Points_Advice_Delivered = true;
	
	-- This army has moved all it can this season. The men must rest.
	show_advice("Rom.Pro.Camp2.AD.128");
	add_infotext(2, "Rom.Pro.Camp2.Info.250", "Rom.Pro.Camp2.Info.251", "Rom.Pro.Camp2.Info.252", "Rom.Pro.Camp2.Info.253", "Rom.Pro.Camp2.Info.254");
	
	add_callback(function() modify_advice(true, true) end, 3);

	progress_on_advice_dismissed(function() next_modal_section() end);
end;












-------------------------------------------------------
-------------------------------------------------------
--	RAID STANCE ADVICE
-------------------------------------------------------
-------------------------------------------------------


function Get_Roman_General_In_Samnite_Territory()

	-- get a handle to the roman faction
	local faction = get_faction(scripting, "pro_rome");
	
	if not faction then
		script_error("Get_Roman_General_In_Samnite_Territory() called but Roman faction not found, how can this be?");
		return;
	end;
	
	for i = 0, faction:character_list():num_items() - 1 do
		local current_char = faction:character_list():item_at(i);
			
		if current_char:character_type("general") and current_char:has_region() and current_char:region():owning_faction():name() == "pro_samnites" then
			-- we have a Roman general in Samnite territory
			return current_char;
		end;
	end;
	
	return false;
end;



function Issue_Raid_Stance_Advice_If_Appropriate()
	if BOOL_Raid_Stance_Advice_Delivered then
		return false;
	end;
	
	local char = Get_Roman_General_In_Samnite_Territory();
	
	if not char then
		return false;	
	end;
	
	-- we have a Roman general in enemy territory
	-- stash (probably) enough info that we can re-find him later
	
	local params = {
		forename = char:get_forename(),
		surname = char:get_surname(),
		faction = char:faction():name()
	}
		
	output("Issue_Raid_Stance_Advice_If_Appropriate() has a Roman character in enemy territory, character string is " .. char_to_str(char));
	
	add_modal_section(function(params) Prepare_To_Issue_Raid_Stance_Advice(params) end, params);
	
	return true;
end;





function Prepare_To_Issue_Raid_Stance_Advice(params)
	BOOL_Raid_Stance_Advice_Delivered = true;
	
	-- retrieve the character
	local faction = get_faction(scripting, params.faction);
	
	if not faction then
		script_error("Prepare_To_Issue_Raid_Stance_Advice() called but couldn't find cached faction [" .. tostring(params.faction) "], how is this?");
		next_modal_section();
		return;
	end;
	
	local char = get_character_from_faction(faction, params.forename, params.surname);
	
	if not char then
		output("Prepare_To_Issue_Raid_Stance_Advice() called but couldn't find character [forename: " .. tostring(params.forename) .. ", surname: " .. tostring(params.surname) .. ", faction: " .. tostring(params.faction:name()) .. "], have they died or summat?");
		next_modal_section();
		return;
	end;
	
	CampaignUI.ClearSelection();
	
	camera_pan_to_location(scripting, char:display_position_x(), char:display_position_y(), 2, false);
	
	add_callback(function() Issue_Raid_Stance_Advice(faction:name(), params.forename, params.surname) end, 1);
end;






BOOL_Raid_Stance_Character_Highlighted = false;
BOOL_Raid_Stance_Rollout_Highlighted = false;

function Issue_Raid_Stance_Advice(faction_name, forename, surname)
	local char = get_character_from_faction_name(scripting, faction_name, forename, surname);
	local char_str = char_to_str(char);

	output("Issue_Raid_Stance_Advice() called, char is " .. char_str);

	add_callback(
		function()
			-- Be sure to live off the land when campaigning far from home, Pronconsul. Maintaining an army in enemy territory is expensive.
			show_advice("Rom.Pro.Camp2.AD.124", true);
			add_infotext(2, "Rom.Pro.Camp2.Info.320", "Rom.Pro.Camp2.Info.321", "Rom.Pro.Camp2.Info.322", "Rom.Pro.Camp2.Info.323", "Rom.Pro.Camp2.Info.324");
			
			set_objective("Rom.Pro.Camp2.Objective_07");
		end,
		0.5
	);
	
	-- allow character to be selected
	add_character_selection_whitelist(forename, surname, faction_name);
	
	-- allow stances
	ui_state.stances:set_allowed(true);
	
	-- finish this whole section if the advisor is dismissed
	progress_on_advice_dismissed(function() Raid_Stance_Advice_Complete(faction_name, forename, surname) end);
	
	Raid_Stance_Listen_For_Character_Selected(faction_name, forename, surname);
end;


function Raid_Stance_Listen_For_Character_Selected(faction_name, forename, surname)
	-- highlight subject character 
	highlight_character(scripting, faction_name, forename, surname);
	BOOL_Raid_Stance_Character_Highlighted = true;
		
	-- listen for character being selected
	eh:add_listener(
		"raid_stance_select",
		"CharacterSelected", 
		function(context) return is_same_char(get_character_from_faction_name(scripting, faction_name, forename, surname), context:character()) end,
		function() Raid_Stance_Advice_Character_Selected(faction_name, forename, surname) end, 
		false
	);
end;



function Raid_Stance_Advice_Character_Selected(faction_name, forename, surname)
	local char = get_character_from_faction_name(scripting, faction_name, forename, surname);
	local char_str = char_to_str(char);
	
	output("Raid_Stance_Advice_Character_Selected() called, char is " .. char_str);
	
	-- deselect listener
	eh:add_listener(
		"raid_stance_deselect",
		"CharacterSelected", 
		function(context) return is_same_char(get_character_from_faction_name(scripting, faction_name, forename, surname), context:character()) end,
		function()
			Raid_Stance_Listen_For_Character_Selected(faction_name, forename, surname) 
		end, 
		false
	);
		
	-- unhighlight subject character 
	unhighlight_character(scripting, faction_name, forename, surname);
	BOOL_Raid_Stance_Character_Highlighted = false;
		
	-- highlight stances rollout itself
	scripting.HighlightComponent("button_default", true, false, "land_stance_button_stack");
	BOOL_Raid_Stance_Rollout_Highlighted = true;
	
	eh:add_listener(
		"raid_stance_mouse_on_stances",
		"ComponentMouseOn",
		function(context) return context.string == "button_default" end,
		function(context)
			-- unhighlight stances rollout
			scripting.HighlightComponent("button_default", false, false, "land_stance_button_stack");
			BOOL_Raid_Stance_Rollout_Highlighted = false;
			
			-- proceed after the player has seen the raid stance button as if they'd clicked on it
			add_callback(function() Raid_Stance_Advice_Stance_Changed(faction_name, forename, surname) end, 1);
		end,
		true	
	);
	
	-- listen for stance being selected
	-- should really have a "stancechanged" event	
	eh:add_listener(
		"raid_stance_select",
		"ComponentLClickUp", 
		function(context) 
			-- return true if any stance change happens
			return context.string == "button_raid" or 
				context.string == "button_fortify" or 
				context.string == "button_ambush" or
				context.string == "button_forced_march"
		end,
		function(context) Raid_Stance_Advice_Stance_Changed(faction_name, forename, surname) end, 
		false
	);
end;


function Raid_Stance_Advice_Stance_Changed(faction_name, forename, surname)
	output("Raid_Stance_Advice_Stance_Changed() called");
	
	complete_objective("Rom.Pro.Camp2.Objective_07");
		
	-- unhighlight all active highlights
	Raid_Stance_Stop_All(faction_name, forename, surname);	

	-- highlight advisor close button
	modify_advice(true, true);
end;


function Raid_Stance_Stop_All(faction_name, forename, surname)
	-- unhighlight subject character if highlighted
	if BOOL_Raid_Stance_Character_Highlighted then
		unhighlight_character(scripting, faction_name, forename, surname);
		BOOL_Raid_Stance_Character_Highlighted = false;
	end;
		
	-- unhighlight stances rollout highlight if active
	if BOOL_Raid_Stance_Rollout_Highlighted then
		scripting.HighlightComponent("button_default", false, false, "land_stance_button_stack");
		BOOL_Raid_Stance_Rollout_Highlighted = false;
	end;
	
	-- stop listeners
	eh:remove_listener("raid_stance_mouse_on_stances");
	eh:remove_listener("raid_stance_select");
	eh:remove_listener("raid_stance_deselect");
end;


function Raid_Stance_Advice_Complete(faction_name, forename, surname)
	output("Raid_Stance_Advice_Dismissed() called");
	
	-- unhighlight all active highlights
	Raid_Stance_Stop_All(faction_name, forename, surname);
		
	add_callback(
		function()
			insert_modal_section(function() Issue_Mercenaries_Advice(faction_name, forename, surname) end);
			next_modal_section();
		end, 
		1.5
	);
end;








-------------------------------------------------------
-------------------------------------------------------
--	MERCENARIES ADVICE
-------------------------------------------------------
-------------------------------------------------------

BOOL_Mercenaries_Button_Highlighted = false;
BOOL_Mercenaries_Advice_Character_Highlighted = false;

function Issue_Mercenaries_Advice(faction_name, forename, surname)
	output("Issue_Mercenaries_Advice() called");
	
	-- temporarily dis-allow stances
	ui_state.stances:lock(true);
	
	-- remove raid-stance objective and add mercenaries objective
	remove_objective("Rom.Pro.Camp2.Objective_07");
	add_callback(function() set_objective("Rom.Pro.Camp2.Objective_08") end, 1);
	
	-- Fresh units may only be recruit into an army stationed in controlled territory. Mercenaries, however, may be enlisted in any location. We should consider hiring additional strength as our campaign progresses.
	show_advice("Rom.Pro.Camp2.AD.125", true);
	
	progress_on_advice_dismissed(function() Mercenaries_Advice_Dismissed(faction_name, forename, surname) end);
	
	-- infotext
	clear_and_add_infotext(2, "Rom.Pro.Camp2.Info.330", "Rom.Pro.Camp2.Info.331", "Rom.Pro.Camp2.Info.332", "Rom.Pro.Camp2.Info.333", "Rom.Pro.Camp2.Info.334");
	
	-- enable mercenaries button
	BOOL_Allow_Hire_Mercenaries = true;
	scripting.game_interface:override_ui("disable_recruit_mercenaries", false);
	UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_mercenaries")):SetState("active");	
		
	-- need to listen for character being selected
	if not is_char_selected(scripting, faction_name, forename, surname) then
		Mercenaries_Advice_Listen_For_Character_Selected(faction_name, forename, surname);
	else
		Mercenaries_Advice_Character_Selected(faction_name, forename, surname);
	end;
end;


function Mercenaries_Advice_Listen_For_Character_Selected(faction_name, forename, surname)
	
	-- highlight subject character 
	highlight_character(scripting, faction_name, forename, surname);
	BOOL_Mercenaries_Advice_Character_Highlighted = true;
		
	-- listen for character being selected
	eh:add_listener(
		"mercenaries_advice_select",
		"CharacterSelected", 
		function(context) return is_same_char(get_character_from_faction_name(scripting, faction_name, forename, surname), context:character()) end,
		function() Mercenaries_Advice_Character_Selected(faction_name, forename, surname) end, 
		false
	);
end;


function Mercenaries_Advice_Character_Selected(faction_name, forename, surname)

	-- listen for deselect
	eh:add_listener(
		"mercenaries_advice_deselect",
		"CharacterDeselected", 
		true,
		function()
			-- unhighlight mercenaries button
			scripting.HighlightComponent("button_mercenaries", false, false);
			BOOL_Mercenaries_Button_Highlighted = false;
			
			eh:remove_listener("mercenaries_advice_mercenaries_button_clicked");
			
			Mercenaries_Advice_Listen_For_Character_Selected(faction_name, forename, surname) 
		end, 
		false
	);

	-- unhighlight character
	unhighlight_character(scripting, faction_name, forename, surname);
	BOOL_Mercenaries_Advice_Character_Highlighted = false;
	
	-- highlight mercenaries button
	scripting.HighlightComponent("button_mercenaries", true, false);
	BOOL_Mercenaries_Button_Highlighted = true;

	-- listen for mercenaries button clicked
	eh:add_listener(
		"mercenaries_advice_mercenaries_button_clicked",
		"ComponentLClickUp", 
		function(context) return context.string == "button_mercenaries" end,
		function(context) 
			Mercenaries_Advice_Mercenaries_Button_Clicked(faction_name, forename, surname)
		end, 
		false
	);
end;







function Mercenaries_Advice_Mercenaries_Button_Clicked(faction_name, forename, surname)
	output("Mercenaries_Advice_Mercenaries_Button_Clicked() called");
	
	eh:remove_listener("mercenaries_advice_deselect");
	
	-- complete objective
	complete_objective("Rom.Pro.Camp2.Objective_08");
	
	-- remove mercenaries button highlight
	scripting.HighlightComponent("button_mercenaries", false, false);
	BOOL_Mercenaries_Button_Highlighted = false;
	
	modify_advice(true, true);
end;


function Mercenaries_Advice_Dismissed(faction_name, forename, surname)
	output("Mercenaries_Advice_Dismissed() called");
	
	-- unregister event listeners
	eh:remove_listener("mercenaries_advice_select");
	eh:remove_listener("mercenaries_advice_deselect");
	eh:remove_listener("mercenaries_advice_mercenaries_button_clicked");
	
	-- remove mercenaries button highlight if highlighted
	if BOOL_Mercenaries_Button_Highlighted then
		scripting.HighlightComponent("button_mercenaries", false, false);
		BOOL_Mercenaries_Button_Highlighted = false;
	end;
	
	-- remove army highlight if active
	if BOOL_Mercenaries_Advice_Character_Highlighted then
		unhighlight_character(scripting, faction_name, forename, surname);
		BOOL_Mercenaries_Advice_Character_Highlighted = false;
	end;
	
	add_callback(
		function() 
			remove_objective("Rom.Pro.Camp2.Objective_08");
			next_modal_section()
		end, 
		1.5
	);
end;













-------------------------------------------------------
-------------------------------------------------------
--	ISSUE UNIT STRENGTH ADVICE
-------------------------------------------------------
-------------------------------------------------------


function Issue_Unit_Strength_Advice_If_Appropriate()
	output("Issue_Unit_Strength_Advice_If_Appropriate() called");
	
	if BOOL_Unit_Strength_Advice_Delivered then
		return false;
	end;
	
	-- work out if any of the player's armies are under a certain strength
	local threshold_strength = 60;
	
	local rome = get_faction(scripting, "pro_rome");
	
	for i = 0, rome:military_force_list():num_items() - 1 do
		inc_tab();
	
		local current_military_force = rome:military_force_list():item_at(i);
		local current_unit_list = current_military_force:unit_list();
		
		local current_unit_list_tally = 0;
		
		-- tally up the total score for this army
		for j = 0, current_unit_list:num_items() - 1 do
			current_unit_list_tally = current_unit_list_tally + current_unit_list:item_at(j):percentage_proportion_of_full_strength();
		end;
		
		output("Querying military force " .. i .. ", current_unit_list_tally = " .. tostring(current_unit_list_tally) .. ", num_items is " .. tostring(current_unit_list:num_items()));
		
		if current_unit_list:num_items() > 0 and current_unit_list_tally / current_unit_list:num_items() < threshold_strength then
			Prepare_To_Issue_Unit_Strength_Advice(current_military_force);
			dec_tab();
			return;
		end;
		
		dec_tab();
	end;
	
	return false;
end;


function Prepare_To_Issue_Unit_Strength_Advice(military_force)
	local char_cqi = nil;
	
	if not military_force:has_general() then
		script_error("Prepare_To_Issue_Unit_Strength_Advice() has a military force with no general?");
	else
		char_cqi = military_force:general_character():cqi();
	end;
	
	params = {
		["char_cqi"] = char_cqi
	};
	
	add_modal_section(function(params) Issue_Unit_Strength_Advice(params) end, params, true);
end;



function Issue_Unit_Strength_Advice(params)
	output("Issue_Unit_Strength_Advice() called");
			
	if params.char_cqi then
		local char = get_char_by_cqi(scripting, params.char_cqi)
		camera_pan_to_location(scripting, char:display_position_x(), char:display_position_y(), 2, false);
	end;
		
	BOOL_Unit_Strength_Advice_Delivered = true;
	
	-- Units will gain experience as they fight, commander, but will also take casualties. Be sure to monitor the health of your army and deploy or rest the men as necessary.
	show_advice("Rom.Pro.Camp2.AD.129", true, true);
	add_infotext(2, "Rom.Pro.Camp2.Info.360", "Rom.Pro.Camp2.Info.361", "Rom.Pro.Camp2.Info.362", "Rom.Pro.Camp2.Info.363");
	
	progress_on_advice_dismissed(function() next_modal_section() end);
end;













-------------------------------------------------------
-------------------------------------------------------
--	ISSUE GREEKS-REVEALED ADVICE
-------------------------------------------------------
-------------------------------------------------------

function Listen_For_Greek_Discovery()
	if not BOOL_Greeks_Revealed then
		eh:add_listener(
			"romans_discover_greeks",
			"FactionEncountersOtherFaction",
			function(context) 
				output("FactionEncountersOtherFaction event has happened, faction name is " .. tostring(context:faction():name()) .. " and other_faction name is " .. tostring(context:other_faction():name()));
				return context:faction():name() == "pro_rome" and context:other_faction():name() == "pro_greek_cities" end,
			function() BOOL_Greeks_Revealed = true end,
			false
		);
	end;
end;


-- list of port settlements for the trade-route check
port_settlements = {
	"pro_campania_cilento",
	"pro_magna_grecia_calabria",
	"pro_magna_grecia_italia",
	"pro_magna_grecia_lucania",
	"pro_samnium_umbria"
};

salernum_port = {
	"pro_campania_cilento"
};



function Should_Issue_Greeks_Revealed_Advice()
	-- return whether the Greeks have been revealed, we haven't advised the player of this, and if the player owns a port and the greeks own a port
	return BOOL_Greeks_Revealed and not 
		BOOL_Greeks_Revealed_Advice_Given and 
		faction_owns_region_list(get_faction(scripting, "pro_rome"), salernum_port) and 
		faction_owns_region_list(get_faction(scripting, "pro_greek_cities"), port_settlements);
end;


function Prepare_To_Issue_Greeks_Revealed_Advice()
	add_modal_section(function() Issue_Greeks_Revealed_Advice() end);
end;


function Issue_Greeks_Revealed_Advice()
	output("Issue_Greeks_Revealed_Advice() called");

	BOOL_Greeks_Revealed_Advice_Given = true;
	
	-- Silanus, formal contact has been established with Greeks on our Southern shores. If treated with care, they may become useful allies in our struggle against the Samnites.
	add_callback(
		function() 
			show_advice("Rom.Pro.Camp2.AD.130", true, true);
			add_infotext(2, "Rom.Pro.Camp2.Info.370", "Rom.Pro.Camp2.Info.371", "Rom.Pro.Camp2.Info.372");
		end, 
		1
	);
	
	-- allow trade between rome and magna grecia
	scripting.game_interface:force_diplomacy("pro_rome", "pro_greek_cities", "trade agreement", true, true);
	
	progress_on_advice_dismissed(function() Issue_Trade_Objective() end, 1.5);
end;



function Issue_Trade_Objective()
	output("Issue_Trade_Objective()");
	
	-- The Senate requests that you negotiate a trade agreement with our new Greek friends.
	show_advice("Rom.Pro.Camp2.AD.131");
	
	-- infotext
	clear_and_add_infotext(2, "Rom.Pro.Camp2.Info.380", "Rom.Pro.Camp2.Info.381", "Rom.Pro.Camp2.Info.381b");
	
	-- objective
	add_callback(function() set_objective("Rom.Pro.Camp2.Objective_13") end, 2);
	
	-- allow diplomacy
	ui_state.diplomacy:set_allowed(true);
	
	Listen_For_Player_Opening_Diplomacy_Panel();
end;


function Listen_For_Player_Opening_Diplomacy_Panel()
	output("Listen_For_Player_Opening_Diplomacy_Panel() called");
	
	-- highlight diplomacy button
	scripting.HighlightComponent("button_diplomacy", true, false);
	
	eh:add_listener(
		"diplomacy_panel_open",
		"ComponentLClickUp",
		function(context) return context.string == "button_diplomacy" end,
		function() Player_Opens_Diplomacy_Panel() end,
		false
	);
end;

BOOL_Infotext_Player_Opens_Diplomacy_Panel = false;

function Player_Opens_Diplomacy_Panel()
	output("Player_Opens_Diplomacy_Panel() called");
	
	-- unhighlight diplomacy button
	scripting.HighlightComponent("button_diplomacy", false, false);
	
	if not BOOL_Infotext_Player_Opens_Diplomacy_Panel then
		BOOL_Infotext_Player_Opens_Diplomacy_Panel = true;
		add_infotext("-Rom.Pro.Camp2.Info.381b", "Rom.Pro.Camp2.Info.382", "Rom.Pro.Camp2.Info.384");
	end;
	
	Listen_For_Player_Selecting_Greek_Faction_Diplomacy_Panel();
end;


function Listen_For_Player_Selecting_Greek_Faction_Diplomacy_Panel()
	-- listen for player closing the diplomacy panel
	eh:add_listener(
		"player_quits_diplomacy_screen",
		"PanelClosedCampaign",
		function(context) return context.string == "diplomacy_dropdown" end,
		function()
			eh:remove_listener("player_selects_greeks_diplomacy_panel");
			Listen_For_Player_Opening_Diplomacy_Panel();
		end,
		false
	);

	-- listen for player selecting greek faction
	eh:add_listener(
		"player_selects_greeks_diplomacy_panel",
		"ComponentLClickUp",
		function(context) return context.string == "faction_row_entry_pro_greek_cities" end,
		function()
			eh:remove_listener("player_quits_diplomacy_screen");
			Player_Has_Selected_Greek_Faction_Diplomacy_Panel();
		end,
		false
	);
end;



function Player_Has_Selected_Greek_Faction_Diplomacy_Panel()
	-- listen for player deselecting greek faction
	eh:add_listener(
		"player_deselects_diplomacy_panel",
		"ComponentLClickUp",
		function(context) return context.string == "map" or context.string == "faction_row_entry_pro_samnites" or context.string == "faction_row_entry_pro_gaul" end,
		function()
			scripting.HighlightComponent("button_ok", false, false);
			eh:remove_listener("player_deselects_diplomacy_panel");
			remove_callback("offers_panel_poll");
			Listen_For_Player_Selecting_Greek_Faction_Diplomacy_Panel();
		end,
		false
	);

	-- listen for player closing panel
	eh:add_listener(
		"player_deselects_diplomacy_panel",
		"PanelClosedCampaign",
		function(context) return context.string == "diplomacy_dropdown" end,
		function()
			scripting.HighlightComponent("button_ok", false, false);
			eh:remove_listener("player_deselects_diplomacy_panel");
			remove_callback("offers_panel_poll");
			Listen_For_Player_Opening_Diplomacy_Panel();
		end,
		false
	);
	
	-- highlight initiate diplomacy button
	scripting.HighlightComponent("button_ok", true, false);
	
	add_repeat_callback(
		function()
			local component = scripting.m_root:Find("offers_panel")
			
			if component and UIComponent(component):Visible() then
				scripting.HighlightComponent("button_ok", false, false);
				eh:remove_listener("player_deselects_diplomacy_panel");
				remove_callback("offers_panel_poll");								
				Player_Is_Offering_Greek_Faction_Diplomacy_Panel();
			end;			
		end, 
		0.2, 
		"offers_panel_poll"
	);
end;


BOOL_Infotext_Player_Is_Offering_Greek_Faction_Diplomacy_Panel = false;


function Player_Is_Offering_Greek_Faction_Diplomacy_Panel()
	output("Player_Is_Offering_Greek_Faction_Diplomacy_Panel() called");
	
	-- infotext
	if not BOOL_Infotext_Player_Is_Offering_Greek_Faction_Diplomacy_Panel then
		BOOL_Infotext_Player_Is_Offering_Greek_Faction_Diplomacy_Panel = true;
		add_infotext("-Rom.Pro.Camp2.Info.384", "Rom.Pro.Camp2.Info.385", "Rom.Pro.Camp2.Info.386");
	end;
	
	Listen_For_Player_Proposing_Agreement_Diplomacy_Panel();
end;



function Listen_For_Player_Proposing_Agreement_Diplomacy_Panel()
	output("Listen_For_Player_Proposing_Agreement_Diplomacy_Panel() called");

	-- listen for player cancelling out of offer screen
	eh:add_listener(
		"player_cancels_offer_diplomacy_panel",
		"ComponentLClickUp",
		function(context) return context.string == "button_cancel" end,
		function()
			eh:remove_listener("player_proposes_agreement_diplomacy_panel")
			Listen_For_Player_Selecting_Greek_Faction_Diplomacy_Panel() 
		end,
		false
	);

	-- listen for player proposing agreement
	eh:add_listener(
		"player_proposes_agreement_diplomacy_panel",
		"ComponentLClickUp",
		function(context) return context.string == "diplomac_action_possible_0" end,
		function() 
			eh:remove_listener("player_cancels_offer_diplomacy_panel");
			Player_Proposes_Agreement_Diplomacy_Panel() 
		end,
		false
	);
end;


BOOL_Infotext_Player_Proposes_Agreement_Diplomacy_Panel_Shown = false;

function Player_Proposes_Agreement_Diplomacy_Panel()
	output("Player_Proposes_Agreement_Diplomacy_Panel() called");
	
	-- listen for player cancelling agreement
	eh:add_listener(
		"player_cancels_offer_diplomacy_panel",
		"ComponentLClickUp",
		function(context) return context.string == "button_cancel" or context.string == "delete_button" end,
		function()
			eh:remove_listener("player_sends_offer_diplomacy_panel");
			scripting.HighlightComponent("button_send", false, false);
			Listen_For_Player_Proposing_Agreement_Diplomacy_Panel();			
		end,
		false
	);
	
	-- infotext
	if not BOOL_Infotext_Player_Proposes_Agreement_Diplomacy_Panel then
		BOOL_Infotext_Player_Proposes_Agreement_Diplomacy_Panel = true;
		add_infotext("-Rom.Pro.Camp2.Info.386", "Rom.Pro.Camp2.Info.387");
	end;
	
	-- highlight accept button
	scripting.HighlightComponent("button_send", true, false);
	
	-- listen for player sending agreement
	eh:add_listener(
		"player_sends_offer_diplomacy_panel",
		"ComponentLClickUp",
		function(context) return context.string == "button_send" end,
		function() 
			eh:remove_listener("player_cancels_offer_diplomacy_panel");
			Player_Sends_Trade_Agreement_Diplomacy_Panel() 
		end,
		false
	);
end;


function Player_Sends_Trade_Agreement_Diplomacy_Panel()
	output("Player_Sends_Trade_Agreement_Diplomacy_Panel() called");
	
	-- unhighlight send button
	scripting.HighlightComponent("button_send", false, false);
	
	-- objective
	complete_objective("Rom.Pro.Camp2.Objective_13");
	
	-- listen for diplomacy screen being exited
	eh:add_listener(
		"diplomacy_exit",
		"PanelClosedCampaign",
		function(context) return context.string == "diplomacy_dropdown" end,
		function() 
			Player_Has_Closed_Diplomacy_Panel()
		end,
		false
	);
end;


function Player_Has_Closed_Diplomacy_Panel()
	output("Player_Has_Closed_Diplomacy_Panel() called");
	
	-- remove objective
	remove_objective("Rom.Pro.Camp2.Objective_13");
		
	-- Splendid! Trade with the Greeks will bring income, new types of material resources, and will encourage them to favour our cause over that of our enemies.
	show_advice("Rom.Pro.Camp2.AD.132", true, false, 8, function() modify_advice(true, true) end);
	
	add_infotext(2, "Rom.Pro.Camp2.Info.395", "Rom.Pro.Camp2.Info.396", "Rom.Pro.Camp2.Info.397", "Rom.Pro.Camp2.Info.398", "Rom.Pro.Camp2.Info.399");
	
	-- temporarily lock diplomacy button
	ui_state.diplomacy:lock();
			
	-- allow all diplomacy with Greeks
	BOOL_Allow_Diplomacy_With_Greeks = true;
	Allow_All_Diplomacy_With_Greeks();
		
	progress_on_advice_dismissed(function() next_modal_section() end, 1);
end;























-------------------------------------------------------
-------------------------------------------------------
--	BUXENTUM ATTACK FLEET
-------------------------------------------------------
-------------------------------------------------------


function Should_Spawn_Buxentum_Attack_Fleet()
	if BOOL_Buxentum_Mission_Issued and not BOOL_Buxentum_Captured and not BOOL_Buxentum_Attack_Fleet_Spawned then
		local faction = get_faction(scripting, "pro_rome");
				
		for i = 0, faction:character_list():num_items() - 1 do
			local curr_char = faction:character_list():item_at(i);
						
			if curr_char:character_type("general") and not 
						curr_char:has_region() and 
						curr_char:logical_position_y() <= 180 and 
						curr_char:logical_position_y() >= 100 and 
						curr_char:logical_position_x() <= 220 and
						curr_char:logical_position_x() >= 135 then
						
				Prepare_To_Spawn_Buxentum_Attack_Fleet(curr_char);
				return;
			end;
		end;
	end;
	
	return false;
end;



function Prepare_To_Spawn_Buxentum_Attack_Fleet(char)
	local char_x = char:logical_position_x();
	local char_y = char:logical_position_y();
	
	local params = {
		army_x = char_x, 
		army_y = char_y, 
		army_cqi = char:cqi()
	};
	
	--Attempt_To_Spawn_Buxentum_Attack_Fleet(params);
	insert_modal_section(function(params) Attempt_To_Spawn_Buxentum_Attack_Fleet(params) end, params);
end;



function Attempt_To_Spawn_Buxentum_Attack_Fleet(params)
	local navy_x = params.army_x - 5;
	local navy_y = params.army_y - 10;
	local army_cqi = params.army_cqi;
	
	local army = get_char_by_cqi(scripting, army_cqi);
	local army_x = army:logical_position_x();
	local army_y = army:logical_position_y();
	
	-- only proceed if the embarked army is not near any enemies
	if position_near_enemy_units(army_x, army_y, 7, "pro_rome") then
		output("Not spawning Buxentum attack fleet as embarked army is too close to an enemy");
		return;
	end;
		
	-- find a position which the boats can spawn at
	local navy_x, navy_y = position_satisfies_condition(
		navy_x, 
		navy_y, 
		function(x, y) 
			return not position_near_enemy_units(x, y, 7, "pro_rome");
		end
	);
		
	Spawn_Buxentum_Attack_Fleet(navy_x, navy_y, army_cqi);
end;



function position_near_enemy_units(x, y, radius, subject_faction_name)
	local faction_list = scripting.game_interface:model():world():faction_list();
	
	for i = 0, faction_list:num_items() - 1 do
		local curr_faction = faction_list:item_at(i);
		if curr_faction:name() ~= subject_faction_name then
			local char_list = curr_faction:character_list();
			
			for j = 0, char_list:num_items() - 1 do
				local curr_char = char_list:item_at(j);
				
				if distance_2D(curr_char:logical_position_x(), curr_char:logical_position_y(), x, y) < radius then
					return true;
				end;
			end;
		end;
	end;
	
	return false;
end;


function distance_2D(ax, ay, bx, by)
	return ((bx - ax) ^ 2 + (by - ay) ^ 2) ^ 0.5;
end;









function Spawn_Buxentum_Attack_Fleet(navy_x, navy_y, army_cqi)
	output("Creating naval force at " .. tostring(navy_x) .. ", " .. tostring(navy_y));
		
	scripting.game_interface:create_force("pro_rome", "Rom_Principes_Four,Rom_Principes_Four", "pro_campania_cilento", navy_x, navy_y, "luc_navy", true);
	
	BOOL_Buxentum_Attack_Fleet_Spawned = true;
	
	-- allow player to raise more fleets
	ui_state.enlist_navy:set_allowed(true);
		
	-- find army character
	local army_char = get_char_by_cqi(scripting, army_cqi);
		
	-- move camera
	local cam_x, cam_y, cam_z = CampaignUI.GetCameraPosition();
	scroll_camera(3, {cam_x, cam_y, cam_z}, {army_char:display_position_x() - 5, army_char:display_position_y() - 2.5, cam_z});
	
	-- Silanus, some Lucanian ships have raised the banner of Rome and stand ready to assist in the assault on Buxentum. Enlist their support!
	add_callback(
		function()
			show_advice("Rom.Pro.Camp2.AD.138");
			add_infotext(2, "Rom.Pro.Camp2.Info.470", "Rom.Pro.Camp2.Info.471", "Rom.Pro.Camp2.Info.472", "Rom.Pro.Camp2.Info.473");
			
			set_objective("Rom.Pro.Camp2.Objective_14");
		end, 
		1
	);
	
	-- allow player to select army at sea
	add_character_selection_whitelist(army_char:get_forename(), army_char:get_surname(), "pro_rome");
			
	Listen_For_Player_Selecting_Army_Fleet_Merge(navy_x, navy_y, army_cqi);
end;


function Listen_For_Player_Selecting_Army_Fleet_Merge(navy_x, navy_y, army_cqi)
	output("Listen_For_Player_Selecting_Fleet_Fleet_Merge() called");
	
	-- find army character
	local army_char = get_char_by_cqi(scripting, army_cqi);
	local army_forename = army_char:get_forename();
	local army_surname = army_char:get_surname();
		
	-- highlight army at sea
	highlight_character(scripting, "pro_rome", army_forename, army_surname);
	
	output("\tarmy_forename is " .. tostring(army_forename) .. " and army_surname is " .. tostring(army_surname));
	
	-- add a listener for the character being selected
	eh:add_listener(
		"character_selected_fleet_merge",
		"CharacterSelected", 
		function(context) 
			output("CharacterSelected event has happened, context:character():forename() is " .. tostring(context:character():forename()) .. ", context:character():surname() is " .. tostring(context:character():surname()));
			return context:character():get_forename() == army_forename and context:character():get_surname() == army_surname
		end,
		function()
			unhighlight_character(scripting, "pro_rome", army_forename, army_surname);
			Player_Has_Selected_Army_Fleet_Merge(navy_x, navy_y, army_cqi);
		end, 
		false
	);
end;


function Player_Has_Selected_Army_Fleet_Merge(navy_x, navy_y, army_cqi)
	output("Player_Has_Selected_Army_Fleet_Merge() called");

	local navy_cqi = nil;
	local navy = nil;

	-- find navy cqi, it should have been created by now
	local char_list = get_faction(scripting, "pro_rome"):character_list();
	
	for i = 0, char_list:num_items() - 1 do
		local curr_char = char_list:item_at(i);
		
		if curr_char:logical_position_x() == navy_x and curr_char:logical_position_y() == navy_y then
			navy_cqi = curr_char:cqi();
			navy = curr_char;
			break;
		end;
	end;
	
	local army = get_char_by_cqi(scripting, army_cqi);
	
	-- if the two army/navy cannot reach each other, reset the army AP (and hope for the best)
	if not scripting.game_interface:model():character_can_reach_character(army, navy) then
		local army_str = "character_cqi:" .. tostring(army_cqi);
		output("Player_Has_Selected_Army_Fleet_Merge() boosting army AP of " .. army_str);
		scripting.game_interface:replenish_action_points(army_str);
	end;
	
	Listen_For_Player_Merging_Fleets(army_cqi, navy_cqi);
end;


BOOL_Should_Rewind_From_Listen_For_Player_Merging_Fleets = false;

function Rewind_From_Listen_For_Player_Merging_Fleets(navy_forename, navy_surname, navy_x, navy_y, army_cqi)
	if not BOOL_Should_Rewind_From_Listen_For_Player_Merging_Fleets then
		return;
	end;
	
	BOOL_Should_Rewind_From_Listen_For_Player_Merging_Fleets = false;
	
	eh:remove_listener("Merge_Fleets_Moving");
	eh:remove_listener("Merge_Fleets_Deselect");
	scripting.game_interface:remove_area_trigger("Trigger_Merge_Fleets_Moving");
	unhighlight_character(scripting, "pro_rome", navy_forename, navy_surname);
	
	Listen_For_Player_Selecting_Army_Fleet_Merge(navy_x, navy_y, army_cqi);
end;


function Listen_For_Player_Merging_Fleets(army_cqi, navy_cqi)
	local army = get_char_by_cqi(scripting, army_cqi);
	local navy = get_char_by_cqi(scripting, navy_cqi);
	
	output("Listen_For_Player_Merging_Fleets() called, army_cqi is " .. tostring(army_cqi) .. " and navy_cqi is " .. tostring(navy_cqi));
	
	local navy_forename = navy:get_forename();
	local navy_surname = navy:get_surname();
	local navy_x = navy:logical_position_x();
	local navy_y = navy:logical_position_y();
	
	BOOL_Should_Rewind_From_Listen_For_Player_Merging_Fleets = true;
	
	-- listen for the player deselecting their army
	eh:add_listener(
		"Merge_Fleets_Deselect",
		"CharacterDeselected",
		true,
		function(context)
			Rewind_From_Listen_For_Player_Merging_Fleets(navy_forename, navy_surname, navy_x, navy_y, army_cqi);
		end,
		false
	);
	
	-- listen for the player selecting something else (probably the navy)
	eh:add_listener(
		"Merge_Fleets_Deselect",
		"CharacterSelected",
		true,
		function(context)
			Rewind_From_Listen_For_Player_Merging_Fleets(navy_forename, navy_surname, navy_x, navy_y, army_cqi);
		end,
		false
	);
	
	-- listen for the player selecting a settlement
	eh:add_listener(
		"Merge_Fleets_Deselect",
		"SettlementSelected",
		true,
		function(context)
			Rewind_From_Listen_For_Player_Merging_Fleets(navy_forename, navy_surname, navy_x, navy_y, army_cqi);
		end,
		false
	);
	
	
	-- highlight the target navy
	highlight_character(scripting, "pro_rome", navy_forename, navy_surname);
	
	-- set up an area around the army
	scripting.game_interface:add_circle_area_trigger(army:display_position_x(), army:display_position_y(), 1, "Trigger_Merge_Fleets_Moving", "faction:pro_rome", false, true, true);
	
	eh:add_listener(
		"Merge_Fleets_Moving",
		"AreaExited", 
		true,
		function(context) 
			eh:remove_listener("Merge_Fleets_Deselect");
			unhighlight_character(scripting, "pro_rome", navy_forename, navy_surname);
			Player_Has_Begun_Fleet_Merge(army_cqi, navy_cqi) 
		end, 
		false
	);
end;


function Player_Has_Begun_Fleet_Merge(army_cqi, navy_cqi)
	output("Player_Has_Begun_Fleet_Merge() called, army_cqi is " .. tostring(army_cqi) .. " and navy_cqi is " .. tostring(navy_cqi));
	
	local army = get_char_by_cqi(scripting, army_cqi);
	local navy = get_char_by_cqi(scripting, navy_cqi);
	
	local army_str = char_to_str(army) .. ",r:2";
	local navy_str = char_to_str(navy) .. ",r:2";
	
	output("army_str is " .. army_str .. " and navy_str is " .. navy_str);
	
	scripting.game_interface:remove_area_trigger("Trigger_Merge_Fleets_Moving");
	
	-- reorder this army
	scripting.game_interface:seek_exchange(army_str, navy_str, false, true);
	
	-- lock out ui
	scripting.game_interface:steal_user_input(true);
	
	add_callback(function() Watch_For_Fleet_Merge(army_cqi, navy_cqi) end, 0.5);
end;


function Watch_For_Fleet_Merge(army_cqi, navy_cqi)
	local army = get_char_by_cqi(scripting, army_cqi);
	local navy = get_char_by_cqi(scripting, navy_cqi);
	
	if army:logical_position_x() == navy:logical_position_x() and army:logical_position_y() == navy:logical_position_y() then
		Player_Has_Merged_Fleets(army_cqi, navy_cqi);
		return;
	end;

	add_callback(function() Watch_For_Fleet_Merge(army_cqi, navy_cqi) end, 0.5);
end;


function Player_Has_Merged_Fleets(army_cqi, navy_cqi)
	output("Player_Has_Merged_Fleets() called");
	
	-- unlock ui
	scripting.game_interface:steal_user_input(false);
	
	-- Excellent! With proper fighting ships we can launch a invasion from the sea where we please.
	show_advice("Rom.Pro.Camp2.SI.111", true, false, 5, function() modify_advice(true, true) end);
	
	add_infotext(2, "Rom.Pro.Camp2.Info.480", "Rom.Pro.Camp2.Info.481", "Rom.Pro.Camp2.Info.482", "Rom.Pro.Camp2.Info.483", "Rom.Pro.Camp2.Info.484");
	
	complete_objective("Rom.Pro.Camp2.Objective_14");
	
	-- replenish ap
	scripting.game_interface:replenish_action_points(char_to_str(get_char_by_cqi(scripting, army_cqi)) .. ",r:2");
	scripting.game_interface:replenish_action_points(char_to_str(get_char_by_cqi(scripting, navy_cqi)) .. ",r:2");
	
	progress_on_advice_dismissed(
		function() 
			remove_objective("Rom.Pro.Camp2.Objective_14");
			add_callback(function() next_modal_section() end, 1);
		end
	);
end;