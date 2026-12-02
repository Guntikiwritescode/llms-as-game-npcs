
-------------------------------------------------------
-------------------------------------------------------
--	TURN FOUR START
-------------------------------------------------------
-------------------------------------------------------

function T4_Setup_Start()
	Current_Turn = 4;
	
	set_section_for_output("T4");
	output("T4_Setup_Start() called");
	inc_tab();
	
	Common_Turn_Start_Setup();
	
	Allow_Silanus_Selection();
	Allow_Capua_Selection();
	
	-- remove old objective
	remove_objective("Rom.Pro.Camp1.Objective_06");
	
	-- remove highlight on end-turn button (just a precaution)
	scripting.HighlightComponent("button_end_turn", false);
	
	Reset_Samnite_AP();
		
	CampaignUI.SetCameraZoom(0.72);
	CampaignUI.SetCameraTargetInstant(103.5, 144.0);
	CampaignUI.SetCameraHeading(0);
	
	dec_tab();
	
	if BOOL_Turn_Started_From_Save_Game then
		BOOL_Turn_Started_From_Save_Game = false;
		progress_on_loading_screen_dismissed(scripting.m_root, eh, function() T4_Issue_Silanus_Defence_Advice() end);
	else
		-- save
		scripting.game_interface:disable_saving_game(false);
		scripting.game_interface:autosave_at_next_opportunity();
	
		T4_Attempt_To_Issue_Silanus_Defence_Advice();
	end;
end;


T4_Count_Silanus_Defence_Advice = 0;

function T4_Attempt_To_Issue_Silanus_Defence_Advice()
	T4_Count_Silanus_Defence_Advice = T4_Count_Silanus_Defence_Advice + 1;
	
	if T4_Count_Silanus_Defence_Advice == 2 then
		dismiss_advice();
		add_callback(function() T4_Issue_Silanus_Defence_Advice() end, 1.5);
	end;
end;




-------------------------------------------------------
-------------------------------------------------------
--	TURN FOUR RECRUIT CAVALRY OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------

function T4_Issue_Silanus_Defence_Advice()
	output("T4_Issue_Silanus_Defence_Advice() called");
	
	-- allow Equites to be recruited
	scripting.game_interface:remove_event_restricted_unit_record_for_faction("Rom_Equites", "pro_rome");
	
	--advice
	-- Our primary goal is the defence of Rome.
	show_advice("Rom.Pro.Camp1.SI.301");
	
	add_callback(function() T4_Deliver_Unit_Recruitment_Objective() end, 1.5);
end;

function T4_Deliver_Unit_Recruitment_Objective()
	output("T4_Deliver_Unit_Recruitment_Objective() called");
	
	-- objective to train cavalry
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_12") end, 2);
		
	-- activate recruitment button
	ui_state.recruit_units:unlock(true);
	
	-- after x seconds, highlight Silanus
	if not is_char_selected(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS) then
		add_callback(
			Highlight_Silanus_For_Selection(scripting, eh, function() T4_Player_Has_Selected_Silanus() end),
			6,
			"T4_Silanus_Highlight"
		)
	else
		T4_Player_Has_Selected_Silanus();
	end;
end;

function T4_Player_Has_Selected_Silanus()
	output("T4_Player_Has_Selected_Silanus called");
	
	-- prevent highlighting Silanus in the future
	remove_callback("T4_Silanus_Highlight");
	
	-- unhighlight character
	unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);
	
	-- add a listener for the character being deselected
	eh:add_listener(
		"T4_Silanus_Selected",
		"CharacterDeselected", 
		true,
		function(context)
			eh:remove_listener("T4_Recruit_Unit");
			eh:remove_listener("T4_Recruit_Units_Button");
			remove_callback("T4_Recruitment_Button_Highlight");
		
			Highlight_Silanus_For_Selection(scripting, eh, function() T4_Player_Has_Selected_Silanus() end);
		end,
		false
	);
	
	-- highlight recruitment button after x seconds
	add_callback(function() scripting.HighlightComponent("button_recruitment", true, false, "button_group_army") end, 5, "T4_Recruitment_Button_Highlight");
	
	-- listen for recruit units button being clicked
	eh:add_listener(
		"T4_Recruit_Units_Button",
		"ComponentLClickUp", 
		function(context) return context.string == "button_recruitment" end,
		function(context) T4_Player_Has_Clicked_Recruit_Units_Button() end, 
		false
	);
end;

function T4_Player_Has_Clicked_Recruit_Units_Button()
	output("T4_Player_Has_Clicked_Recruit_Units_Button() called");
	
	-- unhighlight recruitment button and highlight Equites button (after x seconds)
	scripting.HighlightComponent("button_recruitment", false, false, "button_group_army");
	add_callback(function() scripting.HighlightComponent("Rom_Equites_recruitable", true, true) end, 5, "T4_Equites_Highlight");
	
	-- stop recruitment button from highlighting in the future
	remove_callback("T4_Recruitment_Button_Highlight");
	
	-- listen for recruitment
	eh:add_listener(
		"T4_Recruit_Unit",
		"RecruitmentItemIssuedByPlayer", 
		true,
		function(context) T4_Player_Has_Recruited_Unit() end, 
		false
	);
end;

function T4_Player_Has_Recruited_Unit()
	output("T4_Player_Has_Recruited_Unit() called");
	
	-- remove watch for highlighting Silanus
	eh:remove_listener("T4_Silanus_Selected");
	
	-- remove watch for clicking recruit button
	eh:remove_listener("T4_Recruit_Unit");
	
	-- stop Equites being highlighted in the future
	remove_callback("T4_Equites_Highlight");
	
	-- unhighlight character
	unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);
	
	-- remove highlight on Equites
	scripting.HighlightComponent("Rom_Equites_recruitable", false);
	
	-- prevent Equites from being recruited
	scripting.game_interface:add_event_restricted_unit_record_for_faction("Rom_Equites", "pro_rome");
	
	-- complete objective
	complete_objective("Rom.Pro.Camp1.Objective_12");
	
	-- close advisor
	dismiss_advice();
	
	add_callback(function() T4_Player_Should_End_Turn() end, 2);
	
	-- highlight the end turn button after x seconds
	add_callback(function() scripting.HighlightComponent("button_end_turn", true, true) end, 5, "callback_highlight_end_turn");
end;



-------------------------------------------------------
-------------------------------------------------------
--	TURN FOUR END TURN OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------


function T4_Player_Should_End_Turn()
	output("T4_Player_Should_End_Turn() called");

	-- allow player to end turn
	ui_state.end_turn:unlock(true);
	-- scripting.game_interface:override_ui("disable_end_turn", false);
	-- UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("button_end_turn")):SetState("active");
	
	-- highlight end turn button
	-- scripting.HighlightComponent("button_end_turn", true, true);
	
	-- remove previous objective
	remove_objective("Rom.Pro.Camp1.Objective_12");
	
	-- add end-turn objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_06") end, 1);

	T4_Set_Up_End_Turn_Listeners();
end;



function T4_Set_Up_End_Turn_Listeners()
	-- player ends turn
	eh:add_listener(
		"rome_turn_four_end",
		"FactionTurnEnd",
		function(context) return context:faction():name() == "pro_rome" and Current_Turn == 4 end,
		function(context) T4_Player_Has_Ended_Turn() end,
		false
	);
	
	-- Samnite turn
	eh:add_listener(
		"samnite_turn_four_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_samnites" and Current_Turn == 4 end,
		function(context) T4_Samnite_Turn_Start() end,
		false
	);
		
	-- next turn
	eh:add_listener(
		"rome_turn_five_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_rome" and Current_Turn == 4 end,
		function(context) T5_Setup_Start() end,
		false
	);
end;


-------------------------------------------------------
-------------------------------------------------------
--	TURN FOUR END TURN SEQUENCE
-------------------------------------------------------
-------------------------------------------------------

function T4_Player_Has_Ended_Turn()
	-- complete objective
	output("Player has finished turn");
	
	-- allow Equites to be recruited during end turn
	scripting.game_interface:remove_event_restricted_unit_record_for_faction("Rom_Equites", "pro_rome");
	
	-- prevent end turn being highlighted in future
	remove_callback("callback_highlight_end_turn");
	
	-- remove highlight on end-turn button
	scripting.HighlightComponent("button_end_turn", false);
	
	complete_objective("Rom.Pro.Camp1.Objective_06");
end;


function T4_Samnite_Turn_Start()
	output("T4_Samnite_Turn_Start() called");
	
	scripting.game_interface:disable_end_turn(true);
	
	scripting.game_interface:zero_action_points(Sam_Army_04);
	scripting.game_interface:zero_action_points(Sam_Army_05);
	
	-- advice
	T4_Lucanians_Defeated_Advice();
		
	T4_Samnite_Army_01_Attack();
end;


function T4_Samnite_Army_01_Attack()
	output("T4_Samnite_Army_01_Attack() called");
		
	inc_tab();
	output("enabling movement for character");
	-- Samnite army attacks the Lucanian capital
	scripting.game_interface:enable_movement_for_character(Sam_Army_01);
	output("enabled movement for character");
	scripting.game_interface:attack(Sam_Army_01, Luc_Army_02, true);
	output("attack ordered");
	
	
	eh:add_listener(
		"samnite_turn_four_attack_pending_battle",
		"PendingBattle",
		true,
		function(context) 
			scripting.game_interface:win_next_autoresolve_battle("pro_samnites");
			scripting.game_interface:modify_next_autoresolve_battle(1, 0, 0.2, 10, true);
		end,
		false
	);
	
	-- Wait for Lucanian army being defeated
	eh:add_listener(
		"samnite_turn_three_attack",
		"BattleCompleted",
		true,
		function(context) T4_Samnites_Defeat_Lucanians() end,
		false
	);
end;


function T4_Samnites_Defeat_Lucanians()
	scripting.game_interface:disable_movement_for_character(Sam_Army_01);
			
	T4_Advance_Samnite_Army_02();
end;


function T4_Advance_Samnite_Army_02()
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_02,
		SN_Sam_Army_02,
		{115.2, 139.0},
		{172, 180},
		function()
			T4_Advance_Samnite_Army_03();
		end
	)
end;


function T4_Advance_Samnite_Army_03()	
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_03,
		SN_Sam_Army_03,
		{131.5, 149.3},
		{197, 193},
		function()
			T4_Attempt_To_End_Samnite_Turn();
		end
	)
end;



function T4_Lucanians_Defeated_Advice()
	-- The Lucanians are defeated! Our allies have fallen, and their people enslaved!
	show_advice(
		"Rom.Pro.Camp1.AD.301",
		false,
		false,
		3,
		function()
			T4_Lucanians_Defeated_Silanus_Retort_Advice();
		end,
		0
	);
end;


function T4_Lucanians_Defeated_Silanus_Retort_Advice()
	dismiss_advice();
	
	add_callback(
		function()
			-- This cruel fate shall not befall Rome! Samnium shall be ground to dust, I swear this to Jupiter!
			show_advice("Rom.Pro.Camp1.SI.302", false, false, 8, function() T4_Attempt_To_End_Samnite_Turn() end, 0, true);
		end, 
		1
	);
end;



T4_Count_Attempt_To_End_Samnite_Turn = 0

function T4_Attempt_To_End_Samnite_Turn()
	T4_Count_Attempt_To_End_Samnite_Turn = T4_Count_Attempt_To_End_Samnite_Turn + 1
	
	if T4_Count_Attempt_To_End_Samnite_Turn < 2 then
		return;
	end;
	
	output("T4_Attempt_To_End_Samnite_Turn() called");
	
	scripting.game_interface:disable_end_turn(false);
	scripting.game_interface:end_turn(true);
	
	T5_Attempt_To_Issue_Army_Stances_Advice();
end;

