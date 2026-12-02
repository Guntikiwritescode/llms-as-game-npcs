

-------------------------------------------------------
-------------------------------------------------------
--	TURN TWO START
-------------------------------------------------------
-------------------------------------------------------

function T2_Setup_Start()
	Current_Turn = 2;
		
	set_section_for_output("T2")
	output("T2_Setup_Start() called");
	inc_tab();
	
	Common_Turn_Start_Setup();
	
	Allow_Silanus_Selection();
		
	Reset_Samnite_AP();
	
	-- remove highlight on end-turn button (just a precaution)
	scripting.HighlightComponent("button_end_turn", false);
	
	-- remove old objective
	remove_objective("Rom.Pro.Camp1.Objective_06");
	
	-- prevent player from moving Silanus
	scripting.game_interface:disable_movement_for_character(Rom_Army_01);
			
	CampaignUI.SetCameraZoom(0.72);
	CampaignUI.SetCameraTargetInstant(103.5, 144.0);
	CampaignUI.SetCameraHeading(0);
	
	dec_tab();

	if BOOL_Turn_Started_From_Save_Game then
		BOOL_Turn_Started_From_Save_Game = false;
		progress_on_loading_screen_dismissed(scripting.m_root, eh, function() T2_Deliver_Tech_Research_Objective() end);
	else
		-- save
		scripting.game_interface:disable_saving_game(false);
		scripting.game_interface:autosave_at_next_opportunity();
	
		T2_Attempt_To_Deliver_Tech_Research_Objective();
	end;
end;



-------------------------------------------------------
-------------------------------------------------------
--	TURN TWO TECHNOLOGY RESEARCH OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------


T2_Count_Tech_Research_Objective = 0;

function T2_Attempt_To_Deliver_Tech_Research_Objective()
	T2_Count_Tech_Research_Objective = T2_Count_Tech_Research_Objective + 1;
	
	if T2_Count_Tech_Research_Objective == 2 then
		dismiss_advice();
		add_callback(function() T2_Deliver_Tech_Research_Objective() end, 1.5);	
	end;
end;


function T2_Deliver_Tech_Research_Objective()
	output("T2_Deliver_Tech_Research_Objective() called");
	
	-- advice
	-- The new recruits have joined our army and are ready to be tested in battle. It will be a while before the Samnites arrive. We should take advantage of the delay and seek to further their training.
	show_advice("Rom.Pro.Camp1.AD.100");
	add_infotext(2, "Rom.Pro.Camp1.Info.104", "Rom.Pro.Camp1.Info.105", "Rom.Pro.Camp1.Info.106", "Rom.Pro.Camp1.Info.107");
	
	-- objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_08") end, 2);
	
	-- activate // highlight research tech button
	add_callback(
		function()
			-- allow tech button from here on
			ui_state.technology:set_allowed(true);
			
			-- scripting.game_interface:override_ui("disable_tech_button", false);
			-- UIComponent(scripting.m_root:Find("button_technology")):SetState("active");
	
			-- highlight research tech button
			T2_Technology_Button_Listen();
		end,
		2
	);
end;


function T2_Technology_Button_Listen()
	-- add listener for technology button
	eh:add_listener(
		"T2_Technology_Button",
		"PanelOpenedCampaign", 
		function(context) return context.string == "technology_panel" end,
		function(context) T2_Player_Has_Clicked_Technology_Button() end, 
		false
	);
	
	eh:remove_listener("T2_Research_Started");
		
	-- highlight technology button
	scripting.HighlightComponent("button_technology", true, false);
end;


function T2_Player_Has_Clicked_Technology_Button()
	output("T2_Player_Has_Clicked_Technology_Button() called");
	
	-- add listener for technology button
	eh:add_listener(
		"T2_Technology_Button",
		"PanelClosedCampaign", 
		function(context) return context.string == "technology_panel" end,
		function(context) T2_Technology_Button_Listen() end, 
		false
	);
	
	-- remove highlight on tech button
	scripting.HighlightComponent("button_technology", false, false);
	
	if not UIComponent(scripting.m_root:Find("rom_prologue_roman_military_management_supply_reforms")):Visible() then
		T2_Listen_For_Military_Button_Clicked();
	else
		T2_Listen_For_Supply_Reforms_Button_Clicked();
	end;

end;



function T2_Listen_For_Military_Button_Clicked()

	-- highlight military button
	scripting.HighlightComponent("military_button", true, true)
	
	-- add listener for Supply Reforms tech being visible
	eh:add_listener(
		"T2_Listen_For_Military_Button",
		"ComponentLClickUp", 
		function(context) return context.string == "military_button" end,
		function(context) 
			scripting.HighlightComponent("military_button", false, true);
			T2_Listen_For_Supply_Reforms_Button_Clicked();
		end, 
		false
	);
end;


function T2_Listen_For_Supply_Reforms_Button_Clicked()
	-- add highlight on Supply Reforms button
	scripting.HighlightComponent("rom_prologue_roman_military_management_supply_reforms", true, true);
	
	
	-- add listener for research button deselected
	eh:add_listener(
		"T2_Research_Deselect",
		"ComponentLClickUp", 
		function(context) return context.string == "infantry_button_locked" or
					context.string == "cavalry_button_locked" or
					context.string == "siege_button_locked" or
					context.string == "civil_button" or
					context.string == "economy_button_locked" or
					context.string == "philosophy_button_locked" or
					context.string == "construction_button_locked"
		end,		
		function(context) 
			eh:remove_listener("T2_Research_Started");
			scripting.HighlightComponent("rom_prologue_roman_military_management_supply_reforms", false, true);
			T2_Listen_For_Military_Button_Clicked();
		end, 
		false
	);
		
	
	-- add listener for technology button
	eh:add_listener(
		"T2_Research_Started",
		"ComponentLClickUp", 
		function(context) return context.string == "rom_prologue_roman_military_management_supply_reforms" end,
		function(context) 
			eh:remove_listener("T2_Research_Deselect");
			scripting.HighlightComponent("rom_prologue_roman_military_management_supply_reforms", false, true);
			T2_Player_Has_Started_Tech_Research();
		end, 
		false
	);
end;




function T2_Player_Has_Started_Tech_Research()
	output("T2_Player_Has_Started_Tech_Research() called");
	
	-- complete objective
	complete_objective("Rom.Pro.Camp1.Objective_08");
	
	-- remove Supply Reforms button highlight
	scripting.HighlightComponent("rom_prologue_roman_military_management_supply_reforms", false, true);
	
	-- remove listener for technology button highlight
	eh:remove_listener("T2_Technology_Button");
	
	-- More avenues of research and training will become available as our expertise improves. Continued development and learning is vital in the race to keep in step with our enemies.
	show_advice("Rom.Pro.Camp1.AD.101", true, true);
	
	-- additional infotext
	add_infotext("Rom.Pro.Camp1.Info.108");
			
	progress_on_advice_dismissed(function() T2_Player_Has_Dismissed_Tech_Research_Advice() end);
end;


function T2_Player_Has_Dismissed_Tech_Research_Advice()
	add_callback(function() T2_Begin_To_Deliver_Unit_Recruitment_Objective() end, 1.5);
end;


-------------------------------------------------------
-------------------------------------------------------
--	TURN TWO UNIT RECRUITMENT OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------


function T2_Begin_To_Deliver_Unit_Recruitment_Objective()
	-- Let us also recruit more troops while we wait out the Samnite advance.
	show_advice("Rom.Pro.Camp1.AD.102");
			
	-- remove old objective
	remove_objective("Rom.Pro.Camp1.Objective_08");
	
	add_callback(function() T2_Deliver_Unit_Recruitment_Objective() end, 1.5);
end;


function T2_Deliver_Unit_Recruitment_Objective()
	-- add new objective
	set_objective("Rom.Pro.Camp1.Objective_09");
	
	-- allow Hastati to be recruited
	scripting.game_interface:remove_event_restricted_unit_record_for_faction("Rom_Hastati", "pro_rome");
	
	-- activate recruitment button
	ui_state.recruit_units:unlock(true);
	-- scripting.game_interface:override_ui("disable_recruit_units", false);
	-- UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_recruitment")):SetState("active");
	
	-- after x seconds, highlight Silanus
	if not is_char_selected(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS) then
		add_callback(
			Highlight_Silanus_For_Selection(scripting, eh, function() T2_Player_Has_Selected_Silanus() end),
			6,
			"T2_Silanus_Highlight"
		)
	else
		T2_Player_Has_Selected_Silanus();
	end;
end;


function T2_Player_Has_Selected_Silanus()
	output("T2_Player_Has_Selected_Silanus called");
	
	-- prevent highlighting Silanus in the future
	remove_callback("T2_Silanus_Highlight");
	
	-- unhighlight character
	unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);
	
	-- add a listener for the character being deselected
	eh:add_listener(
		"T2_Silanus_Selected",
		"CharacterDeselected", 
		true,
		function(context)
			eh:remove_listener("T2_Recruit_Unit");
			eh:remove_listener("T2_Recruit_Units_Button");
			remove_callback("T2_Recruitment_Button_Highlight");
		
			Highlight_Silanus_For_Selection(scripting, eh, function() T2_Player_Has_Selected_Silanus() end);
		end,
		false
	);
	
	-- highlight recruitment button after x seconds
	add_callback(function() scripting.HighlightComponent("button_recruitment", true, false, "button_group_army") end, 5, "T2_Recruitment_Button_Highlight");
	
	-- listen for recruit units button being clicked
	eh:add_listener(
		"T2_Recruit_Units_Button",
		"ComponentLClickUp", 
		function(context) return context.string == "button_recruitment" end,
		function(context) T2_Player_Has_Clicked_Recruit_Units_Button() end, 
		false
	);
end;

function T2_Player_Has_Clicked_Recruit_Units_Button()
	output("T2_Player_Has_Clicked_Recruit_Units_Button() called");
	
	-- unhighlight recruitment button and highlight Hastati button (after x seconds)
	scripting.HighlightComponent("button_recruitment", false, false, "button_group_army");
	add_callback(function() scripting.HighlightComponent("Rom_Hastati_recruitable", true, true) end, 5, "T2_Hastati_Highlight");
	
	-- stop recruitment button from highlighting in the future
	remove_callback("T2_Recruitment_Button_Highlight");
	
	-- listen for recruitment
	eh:add_listener(
		"T2_Recruit_Unit",
		"RecruitmentItemIssuedByPlayer", 
		true,
		function(context) T2_Player_Has_Recruited_Unit() end, 
		false
	);
end;


function T2_Player_Has_Recruited_Unit()
	output("T2_Player_Has_Recruited_Unit() called");
	
	-- remove watch for highlighting Silanus
	eh:remove_listener("T2_Silanus_Selected");
	
	-- remove watch for clicking recruit button
	eh:remove_listener("T2_Recruit_Unit");
	
	-- stop hastati being highlighted in the future
	remove_callback("T2_Hastati_Highlight");
	
	-- unhighlight character
	unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);
	
	-- remove highlight on Hastati
	scripting.HighlightComponent("Rom_Hastati_recruitable", false);
	
	-- prevent Hastati from being recruited
	scripting.game_interface:add_event_restricted_unit_record_for_faction("Rom_Hastati", "pro_rome");
	
	-- complete objective
	complete_objective("Rom.Pro.Camp1.Objective_09");
	
	-- close advisor
	dismiss_advice();
	
	add_callback(function() T2_Player_Should_End_Turn() end, 1.5);
	
	-- highlight the end turn button after x seconds
	add_callback(function() scripting.HighlightComponent("button_end_turn", true, true) end, 5, "callback_highlight_end_turn");
end;


-------------------------------------------------------
-------------------------------------------------------
--	TURN TWO END TURN OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------


function T2_Player_Should_End_Turn()
	output("T2_Player_Should_End_Turn() called");

	-- allow player to end turn
	ui_state.end_turn:unlock(true);
	-- scripting.game_interface:override_ui("disable_end_turn", false);
	-- UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("button_end_turn")):SetState("active");
	
	-- remove previous objective
	remove_objective("Rom.Pro.Camp1.Objective_09");
	
	-- add end-turn objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_06") end, 1);
	
	T2_Set_Up_End_Turn_Listeners();
end;


function T2_Set_Up_End_Turn_Listeners()
	-- player ends turn
	eh:add_listener(
		"rome_turn_two_end",
		"FactionTurnEnd",
		function(context) return context:faction():name() == "pro_rome" and Current_Turn == 2 end,
		function(context) T2_Player_Has_Ended_Turn() end,
		false
	);
	
	-- Samnite turn
	eh:add_listener(
		"samnite_turn_two_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_samnites" and Current_Turn == 2 end,
		function(context) T2_Samnite_Turn_Start() end,
		false
	);
	
	-- Lucanian
	eh:add_listener(
		"lucanian_turn_two_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_lucanian" and Current_Turn == 2 end,
		function(context) T2_Lucanian_Turn_Start() end,
		false
	);
		
	-- next turn
	eh:add_listener(
		"rome_turn_three_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_rome" and Current_Turn == 2 end,
		function(context) T3_Setup_Start() end,
		false
	);
end;






-------------------------------------------------------
-------------------------------------------------------
--	TURN TWO END TURN SEQUENCE
-------------------------------------------------------
-------------------------------------------------------

function T2_Player_Has_Ended_Turn()
	-- complete objective
	output("Player has finished turn");
	
	-- prevent end turn being highlighted in future
	remove_callback("callback_highlight_end_turn");
	
	-- remove highlight on end-turn button
	scripting.HighlightComponent("button_end_turn", false);
	
	-- allow Hastati to be recruited during end-turn
	scripting.game_interface:remove_event_restricted_unit_record_for_faction("Rom_Hastati", "pro_rome");
	
	complete_objective("Rom.Pro.Camp1.Objective_06");
end;


function T2_Samnite_Turn_Start()
	output("T2_Samnite_Turn_Start() called");
	
	-- advice
	-- The Samnites invade Lucanian territory. When the time comes it will be an honour to reinforce the Lucanians in battle. We owe them a great debt for Capua.
	show_advice(
		"Rom.Pro.Camp1.SI.103",
		false,
		false,
		5,
		function()
			-- The Lucanians have set an ambush. Let us hope that it succeeds.
			show_advice("Rom.Pro.Camp1.AD.103", false, false, 6, function() T2_Attempt_To_End_Lucanian_Turn() end, 1, true);
		end,
		1,
		true
	);
	
	scripting.game_interface:disable_end_turn(true);
	
	scripting.game_interface:zero_action_points(Sam_Army_04);
	scripting.game_interface:zero_action_points(Sam_Army_05);
	
	T2_Advance_Samnite_Army_01();
end;


function T2_Advance_Samnite_Army_01()
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_01,
		SN_Sam_Army_01,
		{143.5, 144.3}, 
		{215, 187}, 
		function()
			T2_Advance_Samnite_Army_01b();
		end
	)
end;


function T2_Advance_Samnite_Army_01b()
	scripting.game_interface:replenish_action_points(Sam_Army_01);

	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_01,
		SN_Sam_Army_01,
		{142.1, 137.8}, 
		{213, 178}, 
		function()
			T2_Advance_Samnite_Army_02();
		end
	)
end;



function T2_Advance_Samnite_Army_02()
	Move_NPC_Army(
		eh,
		"pro_samnites",
		FN_Sam_Army_02,
		SN_Sam_Army_02,
		{142.7, 155.3},
		{214, 201},
		function()
			T2_Advance_Samnite_Army_02b();
		end
	)
end;


function T2_Advance_Samnite_Army_02b()
	scripting.game_interface:replenish_action_points(Sam_Army_02);

	Move_NPC_Army(
		eh,
		"pro_samnites",
		FN_Sam_Army_02,
		SN_Sam_Army_02,
		{137.0, 150.6},
		{205, 195},
		function()
			T2_Advance_Samnite_Army_03();
		end
	)
end;


function T2_Advance_Samnite_Army_03()
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_03,
		SN_Sam_Army_03,
		{137.2, 165.4}, 
		{205, 214},
		function() 
			T2_Advance_Samnite_Army_03b();
		end
	)
end;


function T2_Advance_Samnite_Army_03b()
	scripting.game_interface:replenish_action_points(Sam_Army_03);

	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_03,
		SN_Sam_Army_03,
		{142.7, 155.3},
		{214, 201},
		function() 
			scripting.game_interface:disable_end_turn(false);
			scripting.game_interface:end_turn(true);
		end
	)
end;




function T2_Lucanian_Turn_Start()
	output("T2_Lucanian_Turn_Start() called");
	
	scripting.game_interface:disable_end_turn(true);
	
	scripting.game_interface:zero_action_points(Luc_Army_02);
		
	Move_NPC_Army(
		eh,
		"pro_lucanian", 
		FN_Luc_Army_01,
		SN_Luc_Army_01,
		{134.3, 126.0},
		{201, 163},
		function()
			T2_Lucanian_Army_Enters_Ambush_Mode()
		end
	);
end;


function T2_Lucanian_Army_Enters_Ambush_Mode()
	output("T2_Lucanian_Army_Enters_Ambush_Mode() called");
	
	scripting.game_interface:replenish_action_points(Luc_Army_01);
	
	scripting.game_interface:force_character_force_into_stance(Luc_Army_01, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_AMBUSH");
	
	T2_Attempt_To_End_Lucanian_Turn();
end;


T2_Count_Attempt_To_End_Lucanian_Turn = 0;

function T2_Attempt_To_End_Lucanian_Turn()
	T2_Count_Attempt_To_End_Lucanian_Turn = T2_Count_Attempt_To_End_Lucanian_Turn + 1;
	
	if T2_Count_Attempt_To_End_Lucanian_Turn < 2 then
		return;
	end;

	output("T2_Attempt_To_End_Lucanian_Turn() called");
	
	scripting.game_interface:disable_end_turn(false);
	scripting.game_interface:end_turn(true);
	
	T3_Attempt_To_Deliver_Repair_Buildings_Preamble();
end;