
-------------------------------------------------------
-------------------------------------------------------
--	TURN FIVE START
-------------------------------------------------------
-------------------------------------------------------

function T5_Setup_Start()
	Current_Turn = 5;
	
	set_section_for_output("T5");
	output("T5_Setup_Start() called");
	inc_tab();
	
	Common_Turn_Start_Setup();
	
	Allow_Silanus_Selection();
	Allow_Capua_Selection();
	
	-- remove highlight on end-turn button (just a precaution)
	scripting.HighlightComponent("button_end_turn", false);
	
	-- remove old objective
	remove_objective("Rom.Pro.Camp1.Objective_06");
	
	Reset_Samnite_AP();
		
	CampaignUI.SetCameraZoom(0.72);
	CampaignUI.SetCameraTargetInstant(103.5, 144.0);
	CampaignUI.SetCameraHeading(0);
	
	dec_tab();
	
	if BOOL_Turn_Started_From_Save_Game then
		BOOL_Turn_Started_From_Save_Game = false;
		progress_on_loading_screen_dismissed(scripting.m_root, eh, function() T5_Enable_Fortify_Stance(); T5_Issue_Army_Stances_Advice() end);
	else
		-- save
		scripting.game_interface:disable_saving_game(false);
		scripting.game_interface:autosave_at_next_opportunity();
		
		T5_Attempt_To_Issue_Army_Stances_Advice();
	end;
end;



-------------------------------------------------------
-------------------------------------------------------
--	TURN FIVE STANCES OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------

T5_Count_Army_Stances_Advice = 0;

function T5_Attempt_To_Issue_Army_Stances_Advice()
	T5_Count_Army_Stances_Advice = T5_Count_Army_Stances_Advice + 1;
	
	if T5_Count_Army_Stances_Advice == 2 then
		dismiss_advice();
		
		T5_Enable_Fortify_Stance();
				
		add_callback(function() T5_Issue_Army_Stances_Advice() end, 1.5);
	end;
end;


function T5_Enable_Fortify_Stance()
	-- enable fortify stance
	ui_state.stances:unlock(true);
	scripting.game_interface:override_ui("disable_stances_except_fortify", true);
end;


function T5_Issue_Army_Stances_Advice()
	output("T5_Issue_Army_Stances_Advice() called");

	-- We have one season to prepare for the Samnite attack. Let us recruit more mounted troops. Once we gut their army I don't want any of them escaping the field alive.
	show_advice("Rom.Pro.Camp1.AD.401");
		
	-- infotext
	add_infotext(2, "Rom.Pro.Camp1.Info.100", "Rom.Pro.Camp1.Info.101", "Rom.Pro.Camp1.Info.102");
	
	--objective
	set_objective("Rom.Pro.Camp1.Objective_07");
	
	-- after x seconds, highlight Silanus
	--if not is_char_selected(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS) then
	--	add_callback(
	--		function() Highlight_Silanus_For_Selection(scripting, eh, function() T5_Player_Has_Selected_Silanus() end) end,
	--		6,
	--		"T5_Silanus_Highlight"
	--	)
	--else
	--	T5_Player_Has_Selected_Silanus();
	--end;
	
	-- if the character is not selected, highlight it
	if not is_char_selected(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS) then
		Highlight_Silanus_For_Selection(scripting, eh, function() T5_Player_Has_Selected_Silanus() end);
	else
		T5_Player_Has_Selected_Silanus();
	end;
end;

BOOL_Fortify_Stance_Infotext_Delivered = false;

function T5_Player_Has_Selected_Silanus()
	output("T5_Player_Has_Selected_Silanus() called");
	
	-- prevent highlighting Silanus in the future
	remove_callback("T5_Silanus_Highlight");
	
	-- unhighlight character
	unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);
	
	-- add a listener for the character being deselected
	eh:add_listener(
		"T5_Silanus_Selected",
		"CharacterDeselected", 
		true,
		function(context)
			remove_callback("T5_Army_Stances_Objective");
			eh:remove_listener("T5_Fortify_Army_Button");
			Highlight_Silanus_For_Selection(scripting, eh, function() T5_Player_Has_Selected_Silanus() end);
		end,
		false
	);
	
	-- infotext
	if not BOOL_Fortify_Stance_Infotext_Delivered then
		add_infotext("Rom.Pro.Camp1.Info.103");
		BOOL_Fortify_Stance_Infotext_Delivered = true;
	end;
	
	-- highlight stances button
	add_callback(function() T5_Highlight_Army_Stances_Button() end, 0.2, "T5_Army_Stances_Objective");

	-- add listener for fortify button
	eh:add_listener(
		"T5_Fortify_Army_Button",
		"ComponentLClickUp", 
		function(context) return context.string == "button_fortify" end,
		function(context) T5_Player_Selected_Fortify_Stance() end, 
		false
	);
end;


function T5_Highlight_Army_Stances_Button()
	remove_callback("T5_Army_Stances_Objective");

	T5_Highlight_Stances_Button();
	scripting.HighlightComponent("button_fortify", true, false, "land_stance_button_stack");
	
	eh:remove_listener("T5_Mouseon_Stances_Listener");
	eh:remove_listener("T5_Mouseoff_Stances_Listener");
	
	-- listen for mouse over the stances button
	eh:add_listener(
		"T5_Mouseon_Stances_Listener",
		"ComponentMouseOn",
		function(context) return context.string == "button_default" end,
		function(context)
			T5_Unhighlight_Stances_Button();
		end,
		true
	);
	
	-- listen for mouse off
	eh:add_listener(
		"T5_Mouseoff_Stances_Listener",
		"ComponentMouseOn",
		function(context)
			return context.string ~= "button_default" and
					context.string ~= "button_fortify" and
					context.string ~= "button_ambush" and
					context.string ~= "button_raid" and
					context.string ~= "button_forced_march" and
					context.string ~= "stack_background"					
		end,
		function(context)
			T5_Highlight_Stances_Button();
		end,
		true
	);
	
end;

function T5_Highlight_Stances_Button()
	scripting.HighlightComponent("button_default", true, false, "land_stance_button_stack");
end;

function T5_Unhighlight_Stances_Button()
	scripting.HighlightComponent("button_default", false, "land_stance_button_stack");
end;


function T5_Player_Selected_Fortify_Stance()
	output("T5_Player_Selected_Fortify_Stance() called");
	
	-- deactivate stances button
	ui_state.stances:lock(true);
	
	-- prevent highlighting Silanus in the future
	remove_callback("T5_Silanus_Highlight");
	
	-- unhighlight character
	unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);

	-- complete objective
	complete_objective("Rom.Pro.Camp1.Objective_07");
	
	-- remove previous listeners
	eh:remove_listener("T5_Mouseoff_Stances_Listener");
	eh:remove_listener("T5_Mouseon_Stances_Listener");
	eh:remove_listener("T5_Fortify_Army_Button");
	eh:remove_listener("T5_Silanus_Selected");
	
	-- unhighlight stances button
	scripting.HighlightComponent("button_default", false, false, "land_stance_button_stack");
	scripting.HighlightComponent("button_fortify", false, false, "land_stance_button_stack");
	
	-- dismiss advice
	dismiss_advice();

	add_callback(function() T5_Player_Should_End_Turn() end, 1.5);
	
	-- highlight the end turn button after x seconds
	add_callback(function() scripting.HighlightComponent("button_end_turn", true, true) end, 5, "callback_highlight_end_turn");
end;



-------------------------------------------------------
-------------------------------------------------------
--	TURN FIVE END TURN OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------


function T5_Player_Should_End_Turn()
	output("T5_Player_Should_End_Turn() called");
	
	-- The men have started work on a fortified encampment. We have prepared all that we can. There is little left to do but await the enemy arrival.
	show_advice("Rom.Pro.Camp1.AD.402");
	
	-- allow player to end turn
	ui_state.end_turn:unlock(true);
	-- scripting.game_interface:override_ui("disable_end_turn", false);
	-- UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("button_end_turn")):SetState("active");
		
	-- remove previous objective
	remove_objective("Rom.Pro.Camp1.Objective_07");
	
	-- custom battlefield
	scripting.game_interface:add_custom_battlefield(
		"vesuvius", 											-- string identifier
		POS_Silanus_Dest_X_Display, 							-- x co-ord
		POS_Silanus_Dest_Y_Display, 							-- y co-ord
		5, 														-- radius around position
		true, 													-- will campaign be dumped
		"", 													-- loading override
		"", 													-- script override
		"Script/PB_Prologue_Vesuvius/PB_Battle.xml",			-- entire battle override
		0														-- human alliance when battle override
	);
	
	-- add end-turn objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_06") end, 1);
	
	T5_Set_Up_End_Turn_Listeners();
end;


function T5_Set_Up_End_Turn_Listeners()
	-- player ends turn
	eh:add_listener(
		"rome_turn_four_end",
		"FactionTurnEnd",
		function(context) return context:faction():name() == "pro_rome" and Current_Turn == 5 end,
		function(context) T5_Player_Has_Ended_Turn() end,
		false
	);
	
	-- Samnite turn
	eh:add_listener(
		"samnite_turn_four_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_samnites" and Current_Turn == 5 end,
		function(context) T5_Samnite_Turn_Start() end,
		false
	);
end;


-------------------------------------------------------
-------------------------------------------------------
--	TURN FIVE END TURN SEQUENCE
-------------------------------------------------------
-------------------------------------------------------


function T5_Player_Has_Ended_Turn()
	-- complete objective
	output("Player has finished turn");
	
	complete_objective("Rom.Pro.Camp1.Objective_06");
	
	-- prevent end turn being highlighted in future
	remove_callback("callback_highlight_end_turn");
end;


function T5_Samnite_Turn_Start()
	output("T5_Samnite_Turn_Start() called");
	
	scripting.game_interface:disable_end_turn(true);
	
	scripting.game_interface:zero_action_points(Sam_Army_01);
	scripting.game_interface:zero_action_points(Sam_Army_03);
	scripting.game_interface:zero_action_points(Sam_Army_04);
	scripting.game_interface:zero_action_points(Sam_Army_05);
	
	T5_Advance_Samnite_Army_02();
end;


function T5_Advance_Samnite_Army_02()
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_02,
		SN_Sam_Army_02,
		{106.9, 145.0},
		{160, 188},
		function()
			T5_Samnite_Army_02_Attack();
		end,
		true
	)
end;




function T5_Samnite_Army_02_Attack()
	-- Samnite army attacks the player
	scripting.game_interface:replenish_action_points(Sam_Army_02);		-- why do we need to do this :?
	scripting.game_interface:enable_movement_for_character(Sam_Army_02);
	scripting.game_interface:attack(Sam_Army_02, Rom_Army_01, true);
	
	-- Pick up your weapons, men, the enemy are upon us! A hundred denarii to the man who brings me the enemy general's sash! To battle!
	show_advice("Rom.Pro.Camp1.SI.402");
	
	eh:add_listener(
		"highlight_attack_button_prebattle_popup",
		"PanelOpenedCampaign",
		function(context) return context.string == "popup_pre_battle" end,
		function() T5_Highlight_Attack_Button() end,
		false
	);
end;


function T5_Highlight_Attack_Button()
	output("T5_Highlight_Attack_Button() called");
		
	scripting.HighlightComponent("button_attack", true, false, "button_set_attack");
	
	eh:add_listener(
		"attack_button_listener",
		"ComponentLClickUp",
		function(context) return context.string == "button_attack" end,
		function() scripting.HighlightComponent("button_attack", false, false, "button_set_attack") end,
		false
	);
end;
