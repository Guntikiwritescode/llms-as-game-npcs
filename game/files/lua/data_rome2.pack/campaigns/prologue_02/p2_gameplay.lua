out.ting("P2_gameplay.lua loaded");





function Roman_Turn_Start()
	Current_Turn = Current_Turn + 1;

	set_section_for_output("T" .. tostring(Current_Turn));
	
	Common_Turn_Start_Setup();
		
	if Current_Turn == 1 then
		T1_Setup_Start();
	elseif Current_Turn == 2 then
		Unhighlight_Missions_Button();
		T2_Setup_Start();	
	elseif Current_Turn == 4 then
		T4_Setup_Start();
	end;
end;



-------------------------------------------------------
-------------------------------------------------------
--	TURN ONE START
-------------------------------------------------------
-------------------------------------------------------

POS_T1_Intro_01 = {	x = 46.0,	 	y = 178.0,	 	z = 1.01, 		h = 0.15};
POS_T1_Intro_02 = {	x = 52.6,	 	y = 174.8,	 	z = 0.97, 		h = 0.15};
POS_T1_Intro_03 = {	x = 83.3,	 	y = 172.2,	 	z = 0.93, 		h = 0.26};
POS_T1_Intro_04 = {	x = 99.3,	 	y = 164.3,	 	z = 0.93, 		h = -0.26};
POS_T1_Intro_05 = {	x = 102.4,	 	y = 150.0,	 	z = 0.93, 		h = -0.26};
POS_T1_Intro_06 = {	x = 102.9, 		y = 142.1, 		z = 0.84, 		h = 0};



function T1_Setup_Start()
	-- setup stuff at start of prologue
	First_Turn_Setup();
	
	CampaignUI.SetCameraZoom(POS_T1_Intro_01.z);
	CampaignUI.SetCameraTargetInstant(POS_T1_Intro_01.x, POS_T1_Intro_01.y);
	
	-- save the game
	ui_state.saving:unlock(true);
	scripting.game_interface:autosave_at_next_opportunity();	
end;
	

function T1_Game_Has_Saved()
	ui_state.saving:lock(true);
	
	progress_on_loading_screen_dismissed(
		scripting.m_root,
		eh, 
		function() 
			if BOOL_T1_Skip_Cutscenes then
				T1_Post_Intro_Advice();
			else
				T1_Intro_Cutscene_Start();
			end;
		end
	);
end;


function T1_Intro_Cutscene_Start()
	output("Starting intro cutscene");
	inc_tab();
	
	scripting.game_interface:steal_user_input(true);
	CampaignUI.ToggleCinematicBorders(true);
	set_cinematic_zoom_extents(scripting);
		
	Play_T1_Intro_Cutscene();
end;


function Play_T1_Intro_Cutscene()
	-- first camera movement
	scripting.game_interface:scroll_camera_with_direction(
		22, 
		{POS_T1_Intro_01.x, POS_T1_Intro_01.y, POS_T1_Intro_01.z, POS_T1_Intro_01.h},
		{POS_T1_Intro_02.x, POS_T1_Intro_02.y, POS_T1_Intro_02.z, POS_T1_Intro_02.h},
		{POS_T1_Intro_03.x, POS_T1_Intro_03.y, POS_T1_Intro_03.z, POS_T1_Intro_03.h},
		{POS_T1_Intro_04.x, POS_T1_Intro_04.y, POS_T1_Intro_04.z, POS_T1_Intro_04.h},
		{POS_T1_Intro_05.x, POS_T1_Intro_05.y, POS_T1_Intro_05.z, POS_T1_Intro_05.h},
		{POS_T1_Intro_06.x, POS_T1_Intro_06.y, POS_T1_Intro_06.z, POS_T1_Intro_06.h}
	);

	-- advice
	-- Congratulations are in order, Propraetor Silanus...
	add_callback(
		function() 
			show_advice("Rom.Pro.Camp2.AD.001");
			progress_on_advice_finished(function() T1_Intro_Cutscene_End() end, 0, 20);
			add_infotext(2, "Rom.Pro.Camp2.Info.001", "Rom.Pro.Camp2.Info.002", "Rom.Pro.Camp2.Info.003");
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
	
	-- allow mission dialog to appear
	ui_state.events_panel:set_allowed(true);
	ui_state.events_rollout:set_allowed(true);
	ui_state.end_turn:set_allowed(true);
			
	-- issue mission
	scripting.game_interface:trigger_custom_mission("pro_rome", "pro_capture_salernum");
	
	-- highlight accept button
	scripting.HighlightComponent("button_accept", true, false, "events");
	
	-- watch for mission being accepted
	progress_on_mission_accepted(function() Player_Has_Accepted_Salernum_Mission() end)
	
	-- listen for the player ordering attack on Salernum
	eh:add_listener(
		"Player_Orders_Attack",
		"GarrisonAttackedEvent", 
		true,
		function(context) Issue_Attack_Advice() end, 
		false
	);
	
	--[[
	-- scan for attack being launched
	eh:add_listener(
		"Player_Inits_Battle",
		"PanelOpenedCampaign",
		function(context) return context.string == "popup_pre_battle" end,
		function() Pre_Battle_Panel_Opened() end,
		true
	);
	]]
end;


-------------------------------------------------------
-------------------------------------------------------
--	POST-MISSION-ACCEPT ADVICE
-------------------------------------------------------
-------------------------------------------------------



function Player_Has_Accepted_Salernum_Mission()
	output("Player_Has_Accepted_Salernum_Mission() called");

	scripting.game_interface:dismiss_advice();
	
	-- Post-cutscene advice
	add_callback(function() T1_Post_Intro_Advice() end, 1.5);
end;


BOOL_Attack_Advice_Issued = false;

function Issue_Attack_Advice()
	if BOOL_Attack_Advice_Issued then
		return;
	end;

	BOOL_Attack_Advice_Issued = true;
	
	-- Very well. Send word to Rome that our attack will begin immediately!
	show_advice("Rom.Pro.Camp2.SI.001");
	add_infotext(2, "Rom.Pro.Camp2.Info.010", "Rom.Pro.Camp2.Info.011", "Rom.Pro.Camp2.Info.012", "Rom.Pro.Camp2.Info.013", "Rom.Pro.Camp2.Info.014", "Rom.Pro.Camp2.Info.015");
	
	-- activate missions button
	ui_state.missions:set_allowed(true);
	
	-- highlight missions button
	add_callback(
		function()
			BOOL_Missions_Button_Highlighted = true;
			scripting.HighlightComponent("button_missions", true, false);
		end,
		2
	);
	
	eh:add_listener(
		"missions_button_clicked",
		"ComponentLClickUp",
		function(context) return context.string == "button_missions" end,
		function(context) Unhighlight_Missions_Button() end,
		false
	);
	
	eh:add_listener(
		"popup_pre_battle",
		"PanelOpenedCampaign",
		function(context) return context.string == "popup_pre_battle" end,
		function(context) BOOL_Battle_Launched = true; Unhighlight_Missions_Button() end,
		false
	);
end;

BOOL_Battle_Launched = false;
BOOL_Missions_Button_Highlighted = false;

function Unhighlight_Missions_Button()
	if BOOL_Missions_Button_Highlighted then
		BOOL_Missions_Button_Highlighted = false;
		
		scripting.HighlightComponent("button_missions", false, false);
	end;
end;


function T1_Post_Intro_Advice()

	-- issue advice
	Issue_Attack_Advice();
	
	BOOL_Post_Intro_Advice_Playing = true;
	BOOL_Player_Has_Selected_Obj = false;
	
	add_callback(function() Post_Intro_Advice_Finished() end, 15);
	
	-- Scan for player selecting city
	eh:add_listener(
		"Player_Selects_Obj",
		"SettlementSelected", 
		true,
		function(context) Player_Has_Selected_Obj() end, 
		true
	);
	
	eh:add_listener(
		"Player_Selects_Obj",
		"CharacterSelected", 
		true,
		function(context) Player_Has_Selected_Obj() end, 
		true
	);
end;


-------------------------------------------------------
-------------------------------------------------------
--	FINANCES ADVICE
-------------------------------------------------------
-------------------------------------------------------


function Post_Intro_Advice_Finished()
	output("Post_Intro_Advice_Finished() called");
	
	BOOL_Post_Intro_Advice_Playing = false;
	
	if BOOL_Player_Has_Selected_Obj then
		Issue_Finances_Advice();
	end;
end;


function Player_Has_Selected_Obj()
	output("Player_Has_Selected_Obj() called");
	
	BOOL_Player_Has_Selected_Obj = true;
	
	if not BOOL_Post_Intro_Advice_Playing then
		Issue_Finances_Advice();
	end;
end;


BOOL_Recruitment_Advice_Issued = false;

function Issue_Finances_Advice()
	output("Issue_Finances_Advice() called");
	
	eh:remove_listener("Player_Selects_Obj");
	
	if not BOOL_Recruitment_Advice_Issued and not BOOL_Battle_Launched then
		BOOL_Recruitment_Advice_Issued = true;
		-- We cannot train further recruits, the treasury is just too stretched to support greater numbers.
		show_advice("Rom.Pro.Camp2.AD.002");
	end;
end;


-------------------------------------------------------
-------------------------------------------------------
--	BATTLE JOINED
-------------------------------------------------------
-------------------------------------------------------

function Pre_Battle_Panel_Opened()
	output("Pre_Battle_Panel_Opened() called");
	
	scripting.game_interface:dismiss_advice();
	
	-- prevent autoresolve or continue siege
	UIComponent(UIComponent(scripting.m_root:Find("button_set_siege")):Find("button_autoresolve")):SetState("inactive");
	UIComponent(UIComponent(scripting.m_root:Find("button_set_siege")):Find("button_continue_siege")):SetState("inactive");
	UIComponent(UIComponent(scripting.m_root:Find("button_set_attack")):Find("button_autoresolve")):SetState("inactive");
end;



-------------------------------------------------------
-------------------------------------------------------
--	TURN TWO START
-------------------------------------------------------
-------------------------------------------------------


function T2_Setup_Start()
	dismiss_advice();
	clear_infotext();
	
	-- don't allow recruitment advice now
	BOOL_Recruitment_Advice_Issued = true;

	-- Silanus! We are at war and you dither in your duty!
	add_callback(function() show_advice("Rom.Pro.Camp2.AD.003") end, 2);
end;





-------------------------------------------------------
-------------------------------------------------------
--	TURN FOUR START
-------------------------------------------------------
-------------------------------------------------------


function T4_Setup_Start()
	dismiss_advice();
	clear_infotext();
	
	enable_settlement_selection_whitelist(eh);
	enable_character_selection_whitelist(eh);
	
	CampaignUI.ClearSelection();
	
	scripting.game_interface:override_ui("disable_end_turn", true);
	
	-- The Senate have lost patience with your failure to follow orders, Silanus
	add_callback(
		function()
			show_advice("Rom.Pro.Camp2.AD.004", true, false, 12, function() modify_advice(true, true) end);
			
			-- player loses
			progress_on_advice_dismissed(function() scripting.m_root:InterfaceFunction("QuitForScript") end, 1);
		end, 
		1
	);
end;
