






-------------------------------------------------------
-------------------------------------------------------
--	TURN ONE START
-------------------------------------------------------
-------------------------------------------------------

POS_T1_Intro_01 = {	x = 55.42,		y = 162.82,	 	z = 0.78};
POS_T1_Intro_02 = {	x = 108.28,	 	y = 140.09,		z = 0.87};

BOOL_Skip_First_Sections = false;

function T1_Setup_Start()
	output("T1_Setup_Start() called");

	-- starting state of ui
	ui_state.incentives:set_allowed(false);
	ui_state.stances:set_allowed(false);
	ui_state.province_details:set_allowed(false);
	ui_state.raise_army:set_allowed(false);
	ui_state.enlist_agent:set_allowed(false);
	ui_state.recruit_mercenaries:set_allowed(false);
	ui_state.faction_button:set_allowed(false);
	ui_state.finance:set_allowed(false);
	ui_state.diplomacy:set_allowed(false);
	ui_state.enlist_navy:set_allowed(false);
	ui_state.tax_exemption:set_allowed(false);
	ui_state.windowed_movies:set_allowed(false);
	ui_state.disable_side_panels:set_allowed(false);
	ui_state.retreat:set_allowed(false);
	ui_state.upgrade_unit:set_allowed(false);
	ui_state.sally_forth_button:set_allowed(false);
	ui_state.subjugation_button:set_allowed(false);

		
	if BOOL_Skip_First_Sections then
		-- go no further
		Lock_UI();
		
		BOOL_Rebellion_Defeated_Advice_Issued = true;
		BOOL_Autoresolve_Advice_Delivered = true;
		
		set_gameplay_zoom_extents(scripting);
		
		-- allow raising general
		--[[
		BOOL_Allow_Raise_Forces_Button = true;
		scripting.game_interface:override_ui("disable_enlist_general", false);
		UIComponent(UIComponent(scripting.m_root:Find("button_group_settlement")):Find("button_create_army")):SetState("active");
		]]
		ui_state.raise_army:set_allowed(true);
		
		-- allow stances
		ui_state.stances:set_allowed(true);
		
		add_callback(function()  end, 2);
		
		progress_on_loading_screen_dismissed(
			scripting.m_root, 
			eh, 
			function()
				Unlock_UI()
				scripting.game_interface:trigger_custom_mission("pro_rome", "pro_destroy_samnites");
				scripting.game_interface:trigger_custom_mission("pro_rome", "pro_capture_buxentum");
				BOOL_Buxentum_Mission_Issued = true;
			end
		);
		
		return;
	end;
		
	CampaignUI.SetCameraZoom(POS_T1_Intro_01.z);
	CampaignUI.SetCameraTargetInstant(POS_T1_Intro_01.x, POS_T1_Intro_01.y);
	
	add_modal_section(function() T1_Intro_Cutscene_Start() end);
	add_modal_section(function() Prepare_To_Rank_Up_Silanus() end);
end;


function T1_Intro_Cutscene_Start()
	output("Starting intro cutscene");
	inc_tab();
			
	scripting.game_interface:steal_user_input(true);
	CampaignUI.ToggleCinematicBorders(true);
	set_cinematic_zoom_extents(scripting);
	
	-- wait for loading screen to be dismissed before starting
	progress_on_loading_screen_dismissed(scripting.m_root, eh, function() Play_T1_Intro_Cutscene() end);
end;


function Play_T1_Intro_Cutscene()
	-- first camera movement
	scroll_camera(22, {POS_T1_Intro_01.x, POS_T1_Intro_01.y, POS_T1_Intro_01.z}, {POS_T1_Intro_02.x, POS_T1_Intro_02.y, POS_T1_Intro_02.z});

	-- advice
	-- Proconsul Gaius Fulvius Silanus! Your campaign against the Samnites has been so impressive it's little surprise that the Senate have chosen to place full civil and military power in your hands. 
	-- No doubt you've heard of the staggering ransom the Samnites are demanding for the return of Consul Rutilus? We cannot consider payment: he must be regained by force.
	add_callback(
		function()
			show_advice("Rom.Pro.Camp2.AD.101", false, false, 22, function() T1_Intro_Cutscene_End() end, 0);
		end,
		0.5
	);
end;


function T1_Intro_Cutscene_End()
	scripting.game_interface:steal_user_input(false);
	CampaignUI.ToggleCinematicBorders(false);
	set_gameplay_zoom_extents(scripting);
	
	dec_tab();
	
	output("Intro cutscene finished");
		
	-- prevent player from moving Silanus
	scripting.game_interface:disable_movement_for_character(Rom_Army_01);
	
	-- show advice progression button
	modify_advice(true, true);
	
	-- finish modal section
	progress_on_advice_dismissed(function() next_modal_section() end);
end;













-------------------------------------------------------
-------------------------------------------------------
--	CHARACTER SKILL-UP
-------------------------------------------------------
-------------------------------------------------------


function Prepare_To_Rank_Up_Silanus()
	add_callback(function() Rank_Up_Silanus() end, 1);
end;


function Rank_Up_Silanus()	
	-- selection whitelists
	add_character_selection_whitelist(names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS, "pro_rome");
	
	-- listen for character ranking up
	eh:add_listener(
		"silanus_rank_up_start",
		"CharacterRankUp",
		true,
		function(context) Silanus_Has_Ranked_Up() end,
		false
	);
	
	-- allow event to appear
	ui_state.events_panel:unlock();
	
	-- force character to rank up
	scripting.game_interface:add_agent_experience(Rom_Army_01, 20);
end;




function Silanus_Has_Ranked_Up()
	output("Silanus_Has_Ranked_Up() called");
		
	-- advice
	-- You gain experience from your victories, Silanus! Be sure to make use of your newfound wisdom!
	show_advice("Rom.Pro.Camp2.AD.102");
	
	add_infotext(2, "Rom.Pro.Camp2.Info.200", "Rom.Pro.Camp2.Info.201", "Rom.Pro.Camp2.Info.202", "Rom.Pro.Camp2.Info.203");
	
	-- infotext
	add_callback(
		function()
			-- objective
			set_objective("Rom.Pro.Camp2.Objective_01");
		end,
		2
	);
	
	-- highlight rank-up dialogue dismiss button
	scripting.HighlightComponent("button_accept", true, false, "events");
	
	eh:add_listener(
		"silanus_rank_up_dialogue_dismiss",
		"PanelClosedCampaign",
		true,
		function(context) Player_Has_Dismissed_Silanus_Rank_Up_Dialogue() end, 
		false
	);
	
	eh:add_listener(
		"silanus_rank_up_dialogue_dismiss",
		"ComponentLClickUp", 
		function(context) return context.string == "button_zoom" end,
		function(context) Player_Has_Dismissed_Silanus_Rank_Up_Dialogue() end,
		false
	);

	eh:add_listener(
		"silanus_skill_added",
		"CharacterSkillPointAllocated", 
		true,
		function(context) Player_Has_Upgraded_Silanus() end,
		false
	);
end;


BOOL_Player_Has_Dismissed_Silanus_Rank_Up_Dialogue = false;

function Player_Has_Dismissed_Silanus_Rank_Up_Dialogue()
	if BOOL_Player_Has_Dismissed_Silanus_Rank_Up_Dialogue then
		return;
	end;
	
	BOOL_Player_Has_Dismissed_Silanus_Rank_Up_Dialogue = true;

	output("Player_Has_Dismissed_Silanus_Rank_Up_Dialogue() called");
	
	-- remove previous event listeners
	eh:remove_listener("silanus_rank_up_dialogue_dismiss");
		
	-- unhighlight rank-up dialogue dismiss button
	scripting.HighlightComponent("button_accept", false, false, "events");
	
	-- stop events from appearing again
	ui_state.events_panel:lock();
	
	-- enable details button
	ui_state.character_details:set_allowed(true);
	
	if not is_char_selected(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_GAIUS) then
		Highlight_Silanus_For_Selection(scripting, eh, function() Listen_For_Character_Details_Button() end);
	else
		Listen_For_Character_Details_Button();
	end;
end;


function Listen_For_Character_Details_Button()
	-- listen for player deselecting Silanus
	eh:add_listener(
		"silanus_rank_up_player_deselects",
		"CharacterDeselected",
		true,
		function(context) 
			-- gets run if the player deselects Silanus
		
			-- stops details button listener
			eh:remove_listener("silanus_rank_up_details_panel_opened");
			
			--unhighlight details button
			scripting.HighlightComponent("button_character_details", false, false, "button_group_army");
					
			Highlight_Silanus_For_Selection(scripting, eh, function() Listen_For_Character_Details_Button() end);
		end, 
		false
	);
			
	-- highlight details button
	scripting.HighlightComponent("button_character_details", true, false, "button_group_army");
	
	-- listen for panel being opened
	eh:add_listener(
		"silanus_rank_up_details_panel_opened",
		"PanelOpenedCampaign",
		function(context) return context.string == "army_details_panel" end,
		function(context) Player_Has_Opened_Army_Details_Panel() end,
		false
	);
end;


function Player_Has_Opened_Army_Details_Panel()
	output("Player_Has_Opened_Army_Details_Panel() called");
	
	-- listen for player deselecting Silanus
	eh:remove_listener("silanus_rank_up_player_deselects");
	eh:add_listener(
		"silanus_rank_up_player_deselects",
		"CharacterDeselected",
		true,
		function(context) 
			-- gets run if the player deselects Silanus
		
			-- stops details button listener
			eh:remove_listener("silanus_rank_up_general_details_button");
			
			-- stops other deselect listeners
			eh:remove_listener("silanus_rank_up_player_deselects");
			
			-- unhighlight general details button
			scripting.HighlightComponent("button_general", true, false, "army_details_panel");
					
			Highlight_Silanus_For_Selection(scripting, eh, function() Listen_For_Character_Details_Button() end);
		end, 
		false
	);
	
	-- listen for player selecting a different panel
	eh:add_listener(
		"silanus_rank_up_player_deselects",
		"PanelClosedCampaign",
		true,
		function(context) 		
			-- stops details button listener
			eh:remove_listener("silanus_rank_up_general_details_button");
			
			-- stops other deselect listeners
			eh:remove_listener("silanus_rank_up_player_deselects");
			
			-- unhighlight general details button
			scripting.HighlightComponent("button_general", true, false, "army_details_panel");

			Listen_For_Character_Details_Button();
		end, 
		false
	);
		
	-- unhighlight details button
	scripting.HighlightComponent("button_character_details", false, false, "button_group_army");
	
	-- highlight general details button
	scripting.HighlightComponent("button_general", true, true, "army_details_panel");
	
	-- disable general replace button
	-- does this work?
	UIComponent(UIComponent(scripting.m_root:Find("army_details_panel")):Find("button_replace_general")):SetState("inactive");

	-- listen for general details button being clicked
	eh:add_listener(
		"silanus_rank_up_general_details_button",
		"ComponentLClickUp", 
		function(context) return context.string == "button_general" end,
		function(context) Player_Has_Clicked_General_Details_Button() end, 
		false
	);
end;

BOOL_General_Details_Button_Infotext_Added = false;

function Add_General_Details_Button_Infotext()
	if BOOL_General_Details_Button_Infotext_Added then
		return;
	end;
	
	BOOL_General_Details_Button_Infotext_Added = true;
	
	-- infotext
	add_infotext("Rom.Pro.Camp2.Info.204");
end;


function Player_Has_Clicked_General_Details_Button()
	output("Player_Has_Clicked_General_Details_Button() called");
	
	-- listen for player deselecting Silanus
	eh:remove_listener("silanus_rank_up_player_deselects");
	eh:add_listener(
		"silanus_rank_up_player_deselects",
		"CharacterDeselected",
		true,
		function(context) 
			-- gets run if the player deselects Silanus
		
			-- stops new skills button listener
			--eh:remove_listener("silanus_rank_up_new_skills_button");
			
			-- stops other deselect listeners
			eh:remove_listener("silanus_rank_up_player_deselects");
			
			-- unhighlight general details button
			scripting.HighlightComponent("skill_add_new_0", false, true, "skills_subpanel");
					
			Highlight_Silanus_For_Selection(scripting, eh, function() Listen_For_Character_Details_Button() end);
		end, 
		false
	);
	
	-- listen for player selecting a different panel
	eh:add_listener(
		"silanus_rank_up_player_deselects",
		"PanelClosedCampaign",
		true,
		function(context) 		
			-- stops details button listener
			--eh:remove_listener("silanus_rank_up_new_skills_button");
			
			-- stops other deselect listeners
			eh:remove_listener("silanus_rank_up_player_deselects");
			
			-- unhighlight new skills button
			scripting.HighlightComponent("skill_add_new_0", false, true, "skills_subpanel");

			Listen_For_Character_Details_Button();
		end, 
		false
	);
	
	-- listen for player selecting army details button again
	eh:add_listener(
		"silanus_rank_up_player_deselects",
		"ComponentLClickUp",
		function(context) return context.string == "button_army" end,
		function(context) 		
			-- stops details button listener
			--eh:remove_listener("silanus_rank_up_new_skills_button");
			
			-- stops other deselect listeners
			eh:remove_listener("silanus_rank_up_player_deselects");
			
			-- unhighlight new skills button
			scripting.HighlightComponent("skill_add_new_0", false, true, "skills_subpanel");

			Player_Has_Opened_Army_Details_Panel();
		end, 
		false
	);
	
	-- unhighlight general details button
	scripting.HighlightComponent("button_general", false, false, "army_details_panel");
	
	-- highlight new skills button
	scripting.HighlightComponent("skill_add_new_0", true, true, "skills_subpanel");
	
	-- listen for new skills button being mouseovered
	eh:add_listener(
		"silanus_rank_up_new_skills_button",
		"ComponentMouseOn", 
		function(context) return context.string == "skill_add_new_0" end,
		function(context) Player_Has_Mouseovered_New_Skills_Button() end, 
		false
	);
end;


function Player_Has_Mouseovered_New_Skills_Button()
	output("Player_Has_Mouseovered_New_Skills_Button() called");
	
	-- listen for new skills button being mouseovered
	eh:add_listener(
		"silanus_rank_up_new_skills_button",
		"ComponentMouseOn", 
		function(context) return context.string == "skill_add_new_0" end,
		function(context) Player_Has_Mouseovered_New_Skills_Button() end, 
		false
	);

	-- -- listen for player moving mouse off of the panel
	eh:remove_listener("silanus_rank_up_player_deselects");
	eh:add_listener(
		"silanus_rank_up_player_deselects",
		"ComponentMouseOn",
		function(context) output("mouse_on: "..context.string) return string.sub(context.string, 1, 12) ~= "skill_child_" and context.string ~= "skill_add_new_0" and context.string ~= "card_selection_popup_copy" and context.string ~= "rank" and string.sub(context.string, 1, 6) ~= "level_"end,
		function(context) 
		
			-- stops new skills button listener
			eh:remove_listener("silanus_rank_up_upgrade_buttons");
			
			-- unhighlight skill upgrades
			scripting.HighlightComponent("skill_child_0", false, true, "card_selection_popup_copy");
			scripting.HighlightComponent("skill_child_9", false, true, "card_selection_popup_copy");
			scripting.HighlightComponent("skill_child_19", false, true, "card_selection_popup_copy");
					
			scripting.HighlightComponent("skill_add_new_0", true, true, "skills_subpanel");
			-- Player_Has_Clicked_General_Details_Button();
		end, 
		false
	);
	
	-- unhighlight new skills button
	scripting.HighlightComponent("skill_add_new_0", false, true, "skills_subpanel");
	
	-- highlight skill upgrades
	scripting.HighlightComponent("skill_child_0", true, true, "card_selection_popup_copy");
	scripting.HighlightComponent("skill_child_9", true, true, "card_selection_popup_copy");
	scripting.HighlightComponent("skill_child_19", true, true, "card_selection_popup_copy");

	-- eh:add_listener(
	-- 	"silanus_rank_up_upgrade_buttons",
	-- 	"ComponentLClickUp", 
	-- 	function(context) return context.string == "skill_child_0" or context.string == "skill_child_1" or context.string == "skill_child_2" end,
	-- 	function(context) Player_Has_Upgraded_Silanus() end, 
	-- 	false
	-- );
end;


function Player_Has_Upgraded_Silanus()
	output("Player_Has_Upgraded_Silanus() called");

	--
	eh:remove_listener("silanus_rank_up_new_skills_button");

	-- 
	eh:remove_listener("silanus_skill_added");
	
	-- cancel previous deselection listeners
	eh:remove_listener("silanus_rank_up_player_deselects");
	
	-- unhighlight skill upgrades
	scripting.HighlightComponent("skill_child_0", false, true, "card_selection_popup_copy");
	scripting.HighlightComponent("skill_child_9", false, true, "card_selection_popup_copy");
	scripting.HighlightComponent("skill_child_19", false, true, "card_selection_popup_copy");
	
	-- objective
	complete_objective("Rom.Pro.Camp2.Objective_01");
	
	--new advice
	-- Take the time to manage your person, Silanus, and those who serve under you. The plebs will rally behind leaders of high standing. 
	-- Such a figure would be useful now: I'm afraid I bring news that a crisis has arisen in Rome.
	show_advice("Rom.Pro.Camp2.AD.119", true, true);
	
	-- infotext
	add_infotext(0, "-Rom.Pro.Camp2.Info.203", "Rom.Pro.Camp2.Info.205");
	
	-- unhighlight confirm button
	scripting.HighlightComponent("button_confirm", false, true, "card_selection_docker");
		
	-- close advisor on advisor progress button pressed
	progress_on_advice_dismissed(function() Player_Dismisses_Advice_After_Silanus_Upgrade() end);
end;


function Player_Dismisses_Advice_After_Silanus_Upgrade()
	output("Player_Dismisses_Advice_After_Silanus_Upgrade() called");
	
	-- clear infotext
	clear_infotext();
	
	add_callback(function() Prepare_To_Spawn_Revolt() end, 1.5);
end;



-------------------------------------------------------
-------------------------------------------------------
--	REVOLT SPAWNED
-------------------------------------------------------
-------------------------------------------------------


function Prepare_To_Spawn_Revolt()
	output("Spawn_Revolt() called");
	
	CampaignUI.ClearSelection();
	
	add_settlement_selection_whitelist("pro_latium_latium");
	clear_character_selection_whitelist();
	
	ui_state.upgrade_unit:set_allowed(true);
	
	-- prevent the player from constructing any buildings (and hence zeroing their treasury)
	Restrict_Building_Records(true);
	
	-- set public order in Latium to be low
	scripting.game_interface:set_public_order_of_province_for_region("pro_latium_latium", -54);
	
	-- remove previous objective
	remove_objective("Rom.Pro.Camp2.Objective_01");
		
	-- lock UI
	scripting.game_interface:steal_user_input(true);
	CampaignUI.ToggleCinematicBorders(true);
	set_cinematic_zoom_extents(scripting);
	
	Camera_Pan_To_Revolt();
end;


function Camera_Pan_To_Revolt()

	-- move camera to revolt
	local x, y, z, h = CampaignUI.GetCameraPosition();
	
	scroll_camera_with_direction(
		5, 
		{x, y, z, h}, 
		{74.78, 165.57, 1.15, 0}
	);
	
	add_callback(
		function()
			-- Rome's treasury has been drained dry by this war. Taxes have been raised and the people neglected. There has been unrest, and matters have come to a head. A revolt is underway, it must be quelled by a show of force!
			show_advice("Rom.Pro.Camp2.AD.103");
			add_infotext(2, "Rom.Pro.Camp2.Info.210", "Rom.Pro.Camp2.Info.211", "Rom.Pro.Camp2.Info.212", "Rom.Pro.Camp2.Info.213");
		end, 
		1
	);
	
	add_callback(function() Spawn_Revolt_In_Velitrae() end, 5);
end;


function Spawn_Revolt_In_Velitrae()
	-- spawn revolt itself
	scripting.game_interface:force_rebellion_in_region("pro_latium_volsci", 8, "", 111, 215, false);
	
	-- finish camera movement
	add_callback(
		function()
			scroll_camera_with_direction(
				4, 
				{74.78, 165.57, 1.15, 0},
				{74.78, 165.57, 0.79, 0}
			);
		end,
		1
	);
	
	add_callback(function() Finish_Camera_Pan_To_Revolt() end, 5);
end;


function Finish_Camera_Pan_To_Revolt()
	-- unlock UI
	scripting.game_interface:steal_user_input(false);
	CampaignUI.ToggleCinematicBorders(false);
	set_gameplay_zoom_extents(scripting);
	
	-- set tax level to high in Latium
	scripting.game_interface:set_tax_rate("pro_rome", 120);
	
	-- objective and extra infotext
	add_callback(
		function() 
			set_objective("Rom.Pro.Camp2.Objective_02");
			add_infotext("Rom.Pro.Camp2.Info.214");
		end, 
		1
	);
		
	-- enable province details button
	ui_state.province_details:set_allowed(true);
	
	if not is_settlement_selected("pro_latium_latium") then
		Province_Details_Listen_For_Rome_Selected();
	else
		Rome_Selected_For_Province_Details();
	end;
end;


function Province_Details_Listen_For_Rome_Selected()
	-- highlight settlement
	highlight_settlement(scripting, "pro_latium_latium");

	-- listen for settlement being selected
	eh:add_listener(
		"rome_selected_for_province_details",
		"SettlementSelected",
		function(context) return context:garrison_residence():region():name() == "pro_latium_latium" end,
		function() Rome_Selected_For_Province_Details() end,
		false
	);
end;


function Rome_Selected_For_Province_Details()
	output("Rome_Selected_For_Province_Details() called");
	
	-- listen for settlement being deselected
	eh:add_listener(
		"province_details_deselect",
		"SettlementDeselected",
		true,
		function() 
			-- unhighlight province details button
			scripting.HighlightComponent("button_province_details", false, false, "button_group_settlement");
			
			-- stop listening for province details panel
			eh:remove_listener("rome_selected_for_province_details");
		
			Province_Details_Listen_For_Rome_Selected()
		end,
		false
	);
	
	-- unhighlight settlement
	unhighlight_settlement(scripting, "pro_latium_latium");
	
	-- highlight province details button
	scripting.HighlightComponent("button_province_details", true, false, "button_group_settlement");
		
	-- listen for province details panel
	eh:add_listener(
		"rome_selected_for_province_details",
		"PanelOpenedCampaign",
		function(context) return context.string == "province_details_panel" end,
		function(context) Player_Has_Opened_Province_Details_Panel() end, 
		false
	);
end;


function Player_Has_Opened_Province_Details_Panel()
	output("Player_Has_Opened_Province_Details_Panel() called");
		
	-- stop deselect listener
	eh:remove_listener("province_details_deselect");
	
	-- unhighlight province details button
	scripting.HighlightComponent("button_province_details", false, false, "button_group_settlement");
	
	-- hide tax exempt tickbox
	Set_Component_Active(false, scripting.m_root, "checkbox_tax_exempt", "province_details_panel");
	
	-- complete objective
	complete_objective("Rom.Pro.Camp2.Objective_02");
	
	-- advice
	add_callback(
		function()
			-- It is clear that public order is low: the plebs will need to be appeased. Before they can be offered the carrot, however, they must be shown the stick. Destroy the rebel army!
			show_advice("Rom.Pro.Camp2.AD.120", true, true);
			progress_on_advice_dismissed(function() Player_Has_Dismissed_Advice_Province_Details() end);
			add_infotext(2, "Rom.Pro.Camp2.Info.225", "Rom.Pro.Camp2.Info.226", "Rom.Pro.Camp2.Info.227")
		end, 
		0.5
	);
end;


function Player_Has_Dismissed_Advice_Province_Details()	
	-- complete objective
	remove_objective("Rom.Pro.Camp2.Objective_02");
	
	-- allow mission to appear
	ui_state.events_panel:unlock();
	
	-- Rebel mission
	add_callback(function() Issue_Defeat_Rebel_Mission() end, 1);
end;


function Issue_Defeat_Rebel_Mission()
	-- issue mission
	scripting.game_interface:trigger_custom_mission("pro_rome", "pro_destroy_rebels")

	-- highlight accept button
	scripting.HighlightComponent("button_accept", true, false, "events");
	
	progress_on_mission_accepted(
		function()
			-- stop events from appearing again
			ui_state.events_panel:lock();
		
			-- unhighlight button
			scripting.HighlightComponent("button_accept", false, false, "events");
			
			add_callback(function() Start_Raise_Army_Objective() end, 1);
		end
	);
	
	BOOL_Rebels_Should_Attack_Velitrae = true;
end;





















-------------------------------------------------------
-------------------------------------------------------
--	RAISE NEW ARMY
-------------------------------------------------------
-------------------------------------------------------



function Start_Raise_Army_Objective()
	output("Start_Raise_Army_Objective() called");
	
	-- allow raise army
	ui_state.raise_army:set_allowed(true);
	
	
	-- advice
	add_callback(
		function() 
			-- Moving troops away from the frontline is problematic: it will leave Salernum wide open to attack. Another army must be raised. A new commander must be appointed.
			show_advice("Rom.Pro.Camp2.AD.121");
			add_infotext(2, "Rom.Pro.Camp2.Info.260", "Rom.Pro.Camp2.Info.261", "Rom.Pro.Camp2.Info.262", "Rom.Pro.Camp2.Info.263", "Rom.Pro.Camp2.Info.264");
		end, 
		1
	);
	
	-- objective
	add_callback(function() set_objective("Rom.Pro.Camp2.Objective_03"); end, 3);
	
	if is_settlement_selected("pro_latium_latium") then
		Raise_Army_Player_Has_Selected_Rome()
	else
		Raise_Army_Listen_For_Player_Selecting_Rome();
	end;
end;


function Raise_Army_Listen_For_Player_Selecting_Rome()
	-- highlight Rome
	highlight_settlement(scripting, "pro_latium_latium");

	-- monitor player selecting Rome
	eh:add_listener(
		"raise_new_army_player_selects_rome",
		"SettlementSelected",
		function(context) return context:garrison_residence():region():name() == "pro_latium_latium" end,
		function(context) Raise_Army_Player_Has_Selected_Rome() end,
		false
	);
end;




function Raise_Army_Player_Has_Selected_Rome()
	output("Raise_Army_Player_Has_Selected_Rome() called");
	
	-- settlement deselect listener
	eh:add_listener(
		"raise_army_deselect",
		"SettlementDeselected",
		true,
		function(context)
			-- unhighlight raise army button
			scripting.HighlightComponent("button_create_army", false, false, "button_group_settlement");
			
			-- stop raise forces button listener
			eh:remove_listener("raise_new_army_player_clicks_raise_forces_button");
			
			Raise_Army_Listen_For_Player_Selecting_Rome()
		end,
		false
	);
	
	-- unhighlight Rome
	unhighlight_settlement(scripting, "pro_latium_latium");
	
	-- highlight raise army button
	scripting.HighlightComponent("button_create_army", true, false, "button_group_settlement");
	
	-- monitor player selecting Raise Forces button
	eh:add_listener(
		"raise_new_army_player_clicks_raise_forces_button",
		"PanelOpenedCampaign", 
		function(context) return context.string == "character_panel" end,
		function(context) Raise_Army_Player_Clicks_Raise_Forces_Button() end, 
		false		
	);
end;


function Raise_Army_Player_Clicks_Raise_Forces_Button()
	output("Raise_Army_Player_Clicks_Raise_Forces_Button() called");
	
	-- settlement deselect listener
	eh:remove_listener("raise_army_deselect");
	eh:add_listener(
		"raise_army_deselect",
		"SettlementDeselected",
		true,
		function(context)
			-- unhighlight candidates
			
			--scripting.HighlightComponent("list_box", false, true, "general_selection_panel");
			--[[
			scripting.HighlightComponent("candidate_0", false, true, "character_panel");
			scripting.HighlightComponent("candidate_1", false, true, "character_panel");
			scripting.HighlightComponent("candidate_2", false, true, "character_panel");
			]]
			scripting.HighlightComponent("frame", false, true, "candidate_0");
			scripting.HighlightComponent("frame", false, true, "candidate_1");
			scripting.HighlightComponent("frame", false, true, "candidate_2");
			
			eh:remove_listener("raise_new_army_player_selects_candidate");
			eh:remove_listener("raise_army_deselect");
			
			Raise_Army_Listen_For_Player_Selecting_Rome()
		end,
		false
	);
	
	-- panel switch listener
	eh:add_listener(
		"raise_army_deselect",
		"PanelClosedCampaign",
		true,
		function(context)
			-- unhighlight candidates
			-- scripting.HighlightComponent("list_box", false, true, "general_selection_panel");
			--[[
			scripting.HighlightComponent("candidate_0", false, true, "character_panel");
			scripting.HighlightComponent("candidate_1", false, true, "character_panel");
			scripting.HighlightComponent("candidate_2", false, true, "character_panel");
			]]
			scripting.HighlightComponent("frame", false, true, "candidate_0");
			scripting.HighlightComponent("frame", false, true, "candidate_1");
			scripting.HighlightComponent("frame", false, true, "candidate_2");
			
			eh:remove_listener("raise_new_army_player_selects_candidate");
			eh:remove_listener("raise_army_deselect");
			
			Raise_Army_Player_Has_Selected_Rome()
		end,
		false
	);

	-- unhighlight raise army button
	scripting.HighlightComponent("button_create_army", false, false, "button_group_settlement");
		
	-- highlight candidates
	-- scripting.HighlightComponent("list_box", true, true, "general_selection_panel");
	--[[
	scripting.HighlightComponent("candidate_0", true, true, "character_panel");
	scripting.HighlightComponent("candidate_1", true, true, "character_panel");
	scripting.HighlightComponent("candidate_2", true, true, "character_panel");
	]]
	scripting.HighlightComponent("frame", true, true, "candidate_0");
	scripting.HighlightComponent("frame", true, true, "candidate_1");
	scripting.HighlightComponent("frame", true, true, "candidate_2");
	
	-- listen for player selecting candidate
	eh:add_listener(
		"raise_new_army_player_selects_candidate",
		"ComponentLClickUp",
		function(context) return string.sub(context.string, 1, 10) == "candidate_" end,
		function(context) Raise_Army_Player_Has_Selected_Candidate() end,
		false
	);
	
	-- it's possible to progress by clicking the Raise Army button too, listen for this
	eh:add_listener(
		"raise_new_army_player_clicks_raise_army",
		"ComponentLClickUp",
		function(context) return context.string == "button_raise_army" end,
		function(context) Raise_Army_Player_Clicks_Raise_Army_Button() end,
		false
	);
end;


function Raise_Army_Player_Has_Selected_Candidate()
	output("Raise_Army_Player_Has_Selected_Candidate() called");
	
	-- settlement deselect listener
	eh:remove_listener("raise_army_deselect");
	eh:add_listener(
		"raise_army_deselect",
		"SettlementDeselected",
		true,
		function(context)
			-- unhighlight raise army button
			scripting.HighlightComponent("button_raise_army", false, true, "character_panel");
			
			eh:remove_listener("raise_army_deselect");
			eh:remove_listener("raise_new_army_player_clicks_raise_army");
			
			Raise_Army_Listen_For_Player_Selecting_Rome()
		end,
		false
	);
	
	-- panel switch listener
	eh:add_listener(
		"raise_army_deselect",
		"PanelClosedCampaign",
		true,
		function(context)
			-- unhighlight raise army button
			scripting.HighlightComponent("button_raise_army", false, true, "character_panel");
			
			eh:remove_listener("raise_army_deselect");
			eh:remove_listener("raise_new_army_player_clicks_raise_army");
			
			Raise_Army_Player_Has_Selected_Rome()
		end,
		false
	);
	
	eh:remove_listener("raise_new_army_player_selects_candidate");
	eh:remove_listener("raise_new_army_player_clicks_raise_army");
	
	-- unhighlight candidates
	-- scripting.HighlightComponent("list_box", false, true, "general_selection_panel");
	--[[
	scripting.HighlightComponent("candidate_0", false, true, "character_panel");
	scripting.HighlightComponent("candidate_1", false, true, "character_panel");
	scripting.HighlightComponent("candidate_2", false, true, "character_panel");
	-- try find for "frame" in the above
	]]
	scripting.HighlightComponent("frame", false, true, "candidate_0");
	scripting.HighlightComponent("frame", false, true, "candidate_1");
	scripting.HighlightComponent("frame", false, true, "candidate_2");
	
	-- highlight raise army button
	scripting.HighlightComponent("button_raise_army", true, true, "character_panel");
	
	-- listen for player selecting
	eh:add_listener(
		"raise_new_army_player_clicks_raise_army",
		"ComponentLClickUp",
		function(context) return context.string == "button_raise_army" end,
		function(context) Raise_Army_Player_Clicks_Raise_Army_Button() end,
		false
	);
end;


function Raise_Army_Player_Clicks_Raise_Army_Button()
	output("Raise_Army_Player_Clicks_Raise_Army_Button() called");
	
	-- settlement deselect listener
	eh:remove_listener("raise_army_deselect");
	eh:add_listener(
		"raise_army_deselect",
		"SettlementDeselected",
		true,
		function(context)
			-- unhighlight recruit button
			scripting.HighlightComponent("button_confirm", false, true, "character_panel");
			
			eh:remove_listener("raise_army_deselect");
			eh:remove_listener("raise_new_army_player_confirms_hire");
			
			Raise_Army_Listen_For_Player_Selecting_Rome()
		end,
		false
	);
	
	-- panel switch listener
	eh:add_listener(
		"raise_army_deselect",
		"PanelClosedCampaign",
		true,
		function(context)
			-- unhighlight recruit button
			scripting.HighlightComponent("button_confirm", false, true, "character_panel");
			
			eh:remove_listener("raise_army_deselect");
			eh:remove_listener("raise_new_army_player_confirms_hire");
			
			Raise_Army_Player_Has_Selected_Rome()
		end,
		false
	);
	
	eh:remove_listener("raise_new_army_player_selects_candidate");
	eh:remove_listener("raise_new_army_player_clicks_raise_army");
	
	-- unhighlight raise army button
	scripting.HighlightComponent("button_raise_army", false, true, "character_panel");
	
	-- highlight recruit button
	scripting.HighlightComponent("button_confirm", true, true, "character_panel");

	-- listen for player confirming hire
	eh:add_listener(
		"raise_new_army_player_confirms_hire",
		"ComponentLClickUp",
		function(context) return context.string == "button_confirm" end,
		function(context) Raise_Army_Player_Has_Confirmed_Hire() end,
		false
	);
end;


function Raise_Army_Player_Has_Confirmed_Hire()
	output("Raise_Army_Player_Has_Confirmed_Hire() called");
	
	-- unhighlight confirm button
	scripting.HighlightComponent("button_confirm", false, true, "character_panel");
	
	-- unregister deselect listener
	eh:remove_listener("raise_army_deselect");
	
	-- advice
	add_callback(
		function() 
			-- An excellent choice. This man can guard the home front and marshal any garrisons that the rebels may attack.
			show_advice("Rom.Pro.Camp2.AD.111", true, true);
			add_infotext(2, "Rom.Pro.Camp2.Info.265", "Rom.Pro.Camp2.Info.266", "Rom.Pro.Camp2.Info.267", "Rom.Pro.Camp2.Info.268");
		end, 
		1
	);
		
	--objective
	complete_objective("Rom.Pro.Camp2.Objective_03");
	
	-- remove objective
	add_callback(function() remove_objective("Rom.Pro.Camp2.Objective_03") end, 4);
		
	clear_character_selection_whitelist();
	disable_character_selection_whitelist(eh);
	clear_settlement_selection_whitelist();
		
	-- allow player to move Silanus
	scripting.game_interface:enable_movement_for_character(Rom_Army_01);
	
	-- allow player to move new character
	-- add_callback(function() Raise_Army_Allow_Player_To_Move_New_Army_By_Rome() end, 0.3);
	
	-- allow player to build buildings
	Restrict_Building_Records(false);
	
	progress_on_advice_dismissed(
		function() 
			clear_infotext(); 
			add_callback(function() Display_Play_Game_Advice() end, 1.5);
		end
	);
end;


-- allows the player to move their new army
function Raise_Army_Allow_Player_To_Move_New_Army_By_Rome()
	local char_list = get_faction(scripting, "pro_rome"):character_list();
	
								output("Raise_Army_Allow_Player_To_Move_New_Army_By_Rome() called");
	
	local closest_char = nil;
	local closest_char_distance_squared = 100;
	
	local rome = get_region(scripting, "pro_latium_latium"):settlement();
	
	for i = 0, char_list:num_items() - 1 do
		local curr_char = char_list:item_at(i);
		
								output("\tChecking char " .. tostring(i) .. " of " .. tostring(char_list:num_items() - 1));
								output("\t\tchar:has_garrison_residence() is " .. tostring(curr_char:has_garrison_residence()) .. ", curr_char:has_military_force() is " .. tostring(curr_char:has_military_force()));
		
		if not curr_char:has_garrison_residence() and curr_char:has_military_force() then		
			local curr_distance = distance_squared(curr_char:logical_position_x(), curr_char:logical_position_y(), rome:logical_position_x(), rome:logical_position_y());
			
								output("\t\tcurr_char:logical_position_x() is " .. tostring(curr_char:logical_position_x()) .. ", curr_char:logical_position_y() is " .. tostring(curr_char:logical_position_y()));
								output("\t\tcurr_distance is " .. tostring(curr_distance) .. ", " .. tostring(closest_char_distance_squared));
			
			if curr_distance < closest_char_distance_squared then
				output("\t\t\tSetting this to be the closest char");
				
				closest_char_distance_squared = curr_distance;
				closest_char = curr_char;
			end;
		end;
	end;
	
	if not closest_char then
		script_error("Raise_Army_Allow_Player_To_Move_New_Army_By_Rome() ERROR: couldn't find a new character by Rome! Script is continuing but how could this be?");
		return;
	end;
	
	local cqi = closest_char:cqi()
	
	output("Raise_Army_Allow_Player_To_Move_New_Army_By_Rome() replenishing character with cqi " .. tostring(cqi));
	
	scripting.game_interface:replenish_action_points("cqi:" .. cqi);
end;



function Display_Play_Game_Advice()
	output("Display_Play_Game_Advice() called");

	BOOL_First_Turn_Completed = true;
	
	-- The Senate now request a demonstration of the authority for which you are so acclaimed, Silanus. At times I will interject with advice but from here, you must take the lead.
	show_advice("Rom.Pro.Camp2.AD.135", true);
	add_infotext(2, "Rom.Pro.Camp2.Info.410", "Rom.Pro.Camp2.Info.411", "Rom.Pro.Camp2.Info.412", "Rom.Pro.Camp2.Info.413", "Rom.Pro.Camp2.Info.414");
	
	add_callback(function() next_modal_section() end, 2);
end;














-------------------------------------------------------
-------------------------------------------------------
--	AUTORESOLVE ADVICE
--	Now applicable at Velitrae
-------------------------------------------------------
-------------------------------------------------------


function Watch_For_Pre_Battle_Panel()	
	eh:remove_listener("watch_for_pre_battle_panel");
	eh:add_listener(
		"watch_for_pre_battle_panel",
		"PanelOpenedCampaign", 
		function(context) return context.string == "popup_pre_battle" end,
		function(context) Pre_Battle_Panel_Opened() end, 
		true
	);
end;


function Pre_Battle_Panel_Opened()
	output("Pre_Battle_Panel_Opened() called");
	
	if not BOOL_Autoresolve_Advice_Delivered then
		Deliver_Autoresolve_Advice();
	elseif UIComponent(UIComponent(scripting.m_root:Find("button_set_siege")):Find("button_surround")):Visible() and not BOOL_Surround_And_Starve_Out_Advice_Delivered then
		eh:remove_listener("watch_for_pre_battle_panel");
		Deliver_Surround_And_Starve_Out_Advice();
	end;
end;


function Deliver_Autoresolve_Advice()
	clear_infotext();
	
	BOOL_Autoresolve_Advice_Delivered = true;
	
	-- disable standard attacking
	ui_state.prebattle_attack:set_allowed(false);

	-- advice
	add_callback(
		function() 
			-- Battle is upon us, commander, but do not grow weary. You need not oversee every skirmish in person.
			show_advice("Rom.Pro.Camp2.AD.104", true);
			add_infotext(2, "Rom.Pro.Camp2.Info.220", "Rom.Pro.Camp2.Info.221", "Rom.Pro.Camp2.Info.222");
		end, 
		1
	);
	
	-- button highlight // attack disable
	-- is this a siege battle
	if UIComponent(scripting.m_root:Find("button_set_siege")):Visible() then
		scripting.HighlightComponent("button_autoresolve", true, false, "button_set_siege");
		UIComponent(UIComponent(scripting.m_root:Find("button_set_siege")):Find("button_attack")):SetState("inactive");
	else
		scripting.HighlightComponent("button_autoresolve", true, false, "button_set_attack");
		UIComponent(UIComponent(scripting.m_root:Find("button_set_attack")):Find("button_attack")):SetState("inactive");
	end;
	
	-- set autoresolver results
	scripting.game_interface:win_next_autoresolve_battle("pro_rome");
	if Force_Rome_Opponent_To_Die_In_Autoresolve_Result() then
		output("autoresolver primed correctly");
	else
		output("autoresolver NOT primed! Rome's opponents may survive!");
	end;
	
	-- prevent events from appearing after battle
	ui_state.events_panel:lock();
	
	-- lisen for any selection to autoresolve/progress from battle
	eh:add_listener(
		"watch_for_autoresolve_selection",
		"ComponentLClickUp", 
		function(context) return context.string == "button_autoresolve" or context.string == "button_attack" or context.string == "button_retreat" or context.string == "button_maintain_blockade" end,
		function(context) Remove_Autoresolve_Highlight() end, 
		false
	);
end;


function Remove_Autoresolve_Highlight()
	eh:remove_listener("watch_for_autoresolve_selection");
	
	scripting.HighlightComponent("button_autoresolve", false, false);
	
	if UIComponent(scripting.m_root:Find("button_set_siege")):Visible() then
		scripting.HighlightComponent("button_autoresolve", false, false, "button_set_siege");
	else
		scripting.HighlightComponent("button_autoresolve", false, false, "button_set_attack");
	end;
end;


function Force_Rome_Opponent_To_Die_In_Autoresolve_Result()
	local pb = scripting.game_interface:model():pending_battle();

	if pb:has_attacker() and pb:attacker():faction():name() == "pro_rome" then
		scripting.game_interface:modify_next_autoresolve_battle(
			1, 			-- attacker win chance
			0,	 		-- defender win chance
			1,	 		-- attacker losses modifier
			1,			-- defender losses modifier
			false
		);
		return true;
	elseif pb:has_defender() and pb:defender():faction():name() == "pro_rome" then
		scripting.game_interface:modify_next_autoresolve_battle(
			0, 			-- attacker win chance
			1,	 		-- defender win chance
			1,	 		-- attacker losses modifier
			1,			-- defender losses modifier
			true
		);
		return true;
	end;
	
	return false;
end;




function Deliver_Surround_And_Starve_Out_Advice()
	output("Deliver_Surround_And_Starve_Out_Advice() called");

	BOOL_Surround_And_Starve_Out_Advice_Delivered = true;
	
	-- Do not rush hastily into an attack, Commander. There exists the option to starve the enemy out.
	show_advice("Rom.Pro.Camp2.AD.139", true);
	add_infotext(2, "Rom.Pro.Camp2.Info.440", "Rom.Pro.Camp2.Info.441", "Rom.Pro.Camp2.Info.442");
end;
