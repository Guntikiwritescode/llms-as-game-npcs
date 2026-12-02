
-------------------------------------------------------
-------------------------------------------------------
--	TURN THREE START
-------------------------------------------------------
-------------------------------------------------------


function T3_Setup_Start()
	Current_Turn = 3;
	
	set_section_for_output("T3");
	output("T3_Setup_Start() called");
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
		progress_on_loading_screen_dismissed(scripting.m_root, eh, function() T3_Deliver_Repair_Buildings_Preamble() end);
	else
		-- save
		scripting.game_interface:disable_saving_game(false);
		scripting.game_interface:autosave_at_next_opportunity();
	
		T3_Attempt_To_Deliver_Repair_Buildings_Preamble();
	end;
end;


T3_Count_Repair_Buildings_Preamble = 0;

function T3_Attempt_To_Deliver_Repair_Buildings_Preamble()
	T3_Count_Repair_Buildings_Preamble = T3_Count_Repair_Buildings_Preamble + 1;
	
	if T3_Count_Repair_Buildings_Preamble == 2 then
		dismiss_advice();
		add_callback(function() T3_Deliver_Repair_Buildings_Preamble() end, 1.5);
	end;
end;


-------------------------------------------------------
-------------------------------------------------------
--	TURN THREE REPAIR BUILDING OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------



function T3_Deliver_Repair_Buildings_Preamble()
	-- Our allies report that the Samnites march with many skirmishers within their ranks.
	show_advice("Rom.Pro.Camp1.AD.201", false, false, 5, function() T3_Repair_Buildings_Preamble_Delivered() end, 0);
end;


function T3_Repair_Buildings_Preamble_Delivered()
	-- close advisor
	add_callback(function() dismiss_advice() end, 0.5);
	
	add_callback(function() T3_Deliver_Repair_Buildings_Objective() end, 1.5);
end;




function T3_Deliver_Repair_Buildings_Objective()
	output("T3_Deliver_Repair_Buildings_Objective() called");

	-- Their light troops will not outrun a horse, no matter how little armour they bear!
	show_advice("Rom.Pro.Camp1.SI.201");
	add_infotext(2, "Rom.Pro.Camp1.Info.200", "Rom.Pro.Camp1.Info.201", "Rom.Pro.Camp1.Info.202", "Rom.Pro.Camp1.Info.203", "Rom.Pro.Camp1.Info.204");
	
	-- allow player to select Capua
	Allow_Capua_Selection();
	
	-- highlight Capua
	highlight_settlement(scripting, "pro_campania_campania");
	
	-- enable building repair
	-- scripting.game_interface:override_ui("disable_repair_building", false);
	ui_state.repair_building:unlock(true);
	
	-- objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_10") end, 2);
		
	-- monitor player selecting Capua
	eh:add_listener(
		"T3_Repair_Buildings_Select_Capua",
		"SettlementSelected",
		function(context) return context:garrison_residence():region():name() == "pro_campania_campania" end,
		function(context) T3_Repair_Buildings_Highlight_Repair_Button() end,
		false
	);
end;


function T3_Repair_Buildings_Highlight_Repair_Button()
	T3_Repair_Buildings_Additional_Info();
	
	-- remove highlight on Capua
	unhighlight_settlement(scripting, "pro_campania_campania");
	
	-- highlight building and repair button
	T3_Highlight_Building_Button()
	scripting.HighlightComponent("button_repair", true, true);
	
	-- listen for mouse over the building button
	eh:add_listener(
		"T3_Mouseon_Repair_Listener",
		"ComponentMouseOn",
		function(context) return context.string == "rom_ROMAN_military_main_heavy_2rom_Roman" end,
		function(context)
			T3_Unhighlight_Building_Button();
			--output("Repair button visible - removing highlight on the building button");
		end,
		true
	);
	
	-- listen for mouse off
	eh:add_listener(
		"T3_Mouseoff_Repair_Listener",
		"ComponentMouseOn",
		function(context)
			return context.string ~= "rom_ROMAN_military_main_heavy_2rom_Roman" and
					context.string ~= "popup_upgrades" and
					context.string ~= "button_repair" and
					context.string ~= "button_convert" and
					context.string ~= "popup_convert_options" and
					context.string ~= "rom_ROMAN_military_main_aux_2rom_Roman" and
					context.string ~= "fill"
		end,
		function(context)
			T3_Highlight_Building_Button();
			--output("Repair button not visible - highlighting the building button");
		end,
		true
	);
	
	-- listen for clicking the repair button
	eh:add_listener(
		"T3_Repair_Buildings_Select_Capua",
		"ComponentLClickUp",
		function(context) return context.string == "button_repair" end,
		function(context) T3_Building_Repair_Started() end,
		false
	);
end;

function T3_Unhighlight_Building_Button()
	-- remove the highlight from the building button
	scripting.HighlightComponent("rom_ROMAN_military_main_heavy_2rom_Roman", false);
end;

function T3_Highlight_Building_Button()
	-- highlight the building button
	scripting.HighlightComponent("rom_ROMAN_military_main_heavy_2rom_Roman", true, true);
end;

BOOL_T3_Repair_Buildings_Additional_Info_Given = false;

function T3_Repair_Buildings_Additional_Info()
	if not BOOL_T3_Repair_Buildings_Additional_Info_Given then
		BOOL_T3_Repair_Buildings_Additional_Info_Given = true;
		
		add_infotext("-Rom.Pro.Camp1.Info.204", "Rom.Pro.Camp1.Info.205");
	end;
end;


function T3_Building_Repair_Started()
	output("T3_Building_Repair_Started() called");
	
	-- remove previous listeners
	eh:remove_listener("T3_Mouseoff_Repair_Listener");
	eh:remove_listener("T3_Mouseon_Repair_Listener");
	
	-- unhighlight
	scripting.HighlightComponent("rom_ROMAN_military_main_heavy_2rom_Roman", false, false);
	
	-- complete objective
	complete_objective("Rom.Pro.Camp1.Objective_10");
	
	-- dismiss advice
	dismiss_advice();
	
	add_callback(function() T3_Deliver_Building_Construction_Objective() end, 1.5);
end;






-------------------------------------------------------
-------------------------------------------------------
--	TURN THREE CONSTRUCT BUILDING OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------

function T3_Deliver_Building_Construction_Objective()
	output("T3_Deliver_Building_Construction_Objective() called");

	-- Repairs on the barracks are underway.
	show_advice("Rom.Pro.Camp1.AD.204");
	add_infotext(2, "Rom.Pro.Camp1.Info.206", "Rom.Pro.Camp1.Info.207", "Rom.Pro.Camp1.Info.208");
	
	-- objective
	remove_objective("Rom.Pro.Camp1.Objective_10");
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_11"); end, 2);
	
	-- allow workshop to be built
	scripting.game_interface:remove_event_restricted_building_record("pro_ROMAN_military_equipment_1");
	
	-- highlight construction site and expand city button
	T3_Highlight_Construction_Site_Button()
	scripting.HighlightComponent("button_activate_slot", true, true);
	
	-- listen for mouse over the construction site button
	eh:add_listener(
		"T3_Mouseon_Construction_Site_Listener",
		"ComponentMouseOn",
		function(context) return context.string == "Slot2_Construction_Site" end,
		function(context)
			T3_Unhighlight_Construction_Site_Button();
		end,
		true
	);
	
	-- listen for mouse off
	eh:add_listener(
		"T3_Mouseoff_Construction_Site_Listener",
		"ComponentMouseOn",
		function(context)
			return context.string ~= "button_activate_slot" and
					context.string ~= "popup_upgrades" and
					context.string ~= "Slot2_Construction_Site" and
					context.string ~= "dev_points"
		end,
		function(context)
			T3_Highlight_Construction_Site_Button();
			--output("Repair button not visible - highlighting the building button");
		end,
		true
	);
	
	-- allow the player to initialise construction site
	ui_state.construction_site:unlock(true);
	-- scripting.game_interface:override_ui("disable_construction_site", false);
	
	-- listen for clicking the expand button
	eh:add_listener(
		"T3_Expand_Capua",
		"ComponentLClickUp",
		function(context) return context.string == "button_activate_slot" end,
		function(context) T3_Player_Has_Activated_Slot() end,
		false
	);
end;

function T3_Unhighlight_Construction_Site_Button()
	-- remove the highlight from the construction site button
	scripting.HighlightComponent("Slot2_Construction_Site", false);
end;

function T3_Highlight_Construction_Site_Button()
	-- highlight the construction site button
	scripting.HighlightComponent("Slot2_Construction_Site", true, true);
end;


function T3_Player_Has_Activated_Slot()
	output("T3_Player_Has_Activated_Slot() called");
	
	-- remove previous listeners
	eh:remove_listener("T3_Mouseoff_Construction_Site_Listener");
	eh:remove_listener("T3_Mouseon_Construction_Site_Listener");
	
	-- unhighlight
	scripting.HighlightComponent("Slot2_Construction_Site", false);
		
	-- highlight construction site and expand city button
	T3_Highlight_Construction_Site_Button()
	scripting.HighlightComponent("pro_ROMAN_military_equipment_1rom_Roman", true, true);
	
	-- listen for mouse over the construction site button
	eh:add_listener(
		"T3_Mouseon_Construction_Slot_Listener",
		"ComponentMouseOn",
		function(context) return context.string == "Slot2_Construction_Site" end,
		function(context)
			T3_Unhighlight_Construction_Site_Button();
		end,
		true
	);
	
	-- listen for mouse off
	eh:add_listener(
		"T3_Mouseoff_Construction_Slot_Listener",
		"ComponentMouseOn",
		function(context)
			return context.string ~= "rom_ROMAN_water_1rom_Roman" and
					context.string ~= "popup_upgrades" and
					context.string ~= "rom_ROMAN_temple_1rom_Roman" and
					context.string ~= "rom_ROMAN_outskirts_1rom_Roman" and
					context.string ~= "rom_ROMAN_forum_1rom_Roman" and
					context.string ~= "tech" and
					context.string ~= "rom_ROMAN_military_main_1rom_Roman" and
					context.string ~= "rom_ROMAN_military_buff_1rom_Roman" and
					context.string ~= "Slot2_Construction_Site" and
					context.string ~= "pro_ROMAN_military_equipment_1rom_Roman"
		end,
		function(context)
			T3_Highlight_Construction_Site_Button();
		end,
		true
	);
	
	-- You can see that Capua's city limits grow to accomodate the new construction site. Now instruct the labourers to begin the workshop itself.
	show_advice("Rom.Pro.Camp1.AD.205");	
	
	-- infotext
	add_infotext("-Rom.Pro.Camp1.Info.208", "Rom.Pro.Camp1.Info.209");	
	
	-- listen for building workshop
	eh:add_listener(
		"T3_Construct_Workshop",
		"BuildingConstructionIssuedByPlayer",
		true,
		function(context) T3_Building_Construction_Started() end,
		false
	);
end;


function T3_Building_Construction_Started()
	output("T3_Building_Construction_Started() called");
	
	-- remove previous listeners
	eh:remove_listener("T3_Mouseoff_Construction_Slot_Listener");
	eh:remove_listener("T3_Mouseon_Construction_Slot_Listener");
	
	-- unhighlight
	scripting.HighlightComponent("pro_ROMAN_military_equipment_1rom_Roman", false);
	
	-- complete objective
	complete_objective("Rom.Pro.Camp1.Objective_11");
		
	-- Excellent! In times of war, weapons and armour are always good investments.
	show_advice("Rom.Pro.Camp1.AD.206", true, true);
	
	-- add additional infotext
	add_infotext("-Rom.Pro.Camp1.Info.209", "Rom.Pro.Camp1.Info.210");

	progress_on_advice_dismissed(function() T3_Player_Dismisses_Advice_Building_Construction() end);
end;



function T3_Player_Dismisses_Advice_Building_Construction()
	remove_objective("Rom.Pro.Camp1.Objective_11");
		
	add_callback(function() T3_Begin_To_Deliver_Unit_Recruitment_Objective() end, 1.5);
end;


-------------------------------------------------------
-------------------------------------------------------
--	TURN THREE RECRUIT UNITS OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------


function T3_Begin_To_Deliver_Unit_Recruitment_Objective()
	output("T3_Begin_To_Deliver_Unit_Recruitment_Objective() called");
	
	-- allow Hastati to be recruited
	scripting.game_interface:remove_event_restricted_unit_record_for_faction("Rom_Hastati", "pro_rome");
	
	-- We must continue to train men. The enemy are closing in.
	show_advice("Rom.Pro.Camp1.AD.202");
	add_infotext(2, "Rom.Pro.Camp1.Info.211", "Rom.Pro.Camp1.Info.212", "Rom.Pro.Camp1.Info.213", "Rom.Pro.Camp1.Info.214");
		
	add_callback(function() T3_Deliver_Unit_Recruitment_Objective() end, 1.5);
end;

function T3_Deliver_Unit_Recruitment_Objective()
	output("T3_Deliver_Unit_Recruitment_Objective() called");
	
	-- add new objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_09") end, 2);
		
	-- activate recruitment button
	ui_state.recruit_units:unlock(true);
	-- scripting.game_interface:override_ui("disable_recruit_units", false);
	-- UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_recruitment")):SetState("active");
	
	-- after x seconds, highlight Silanus
	if not is_char_selected(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS) then
		add_callback(
			Highlight_Silanus_For_Selection(scripting, eh, function() T3_Player_Has_Selected_Silanus() end),
			6,
			"T3_Silanus_Highlight"
		)
	else
		T3_Player_Has_Selected_Silanus();
	end;
end;

function T3_Player_Has_Selected_Silanus()
	output("T3_Player_Has_Selected_Silanus called");
	
	-- prevent highlighting Silanus in the future
	remove_callback("T3_Silanus_Highlight");
	
	-- unhighlight character
	unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);
	
	-- add a listener for the character being deselected
	eh:add_listener(
		"T3_Silanus_Selected",
		"CharacterDeselected", 
		true,
		function(context)
			eh:remove_listener("T3_Recruit_Unit");
			eh:remove_listener("T3_Recruit_Units_Button");
			remove_callback("T3_Recruitment_Button_Highlight");
		
			Highlight_Silanus_For_Selection(scripting, eh, function() T3_Player_Has_Selected_Silanus() end);
		end,
		false
	);
	
	-- highlight recruitment button after x seconds
	add_callback(function() scripting.HighlightComponent("button_recruitment", true, false, "button_group_army") end, 5, "T3_Recruitment_Button_Highlight");
	
	-- listen for recruit units button being clicked
	eh:add_listener(
		"T3_Recruit_Units_Button",
		"ComponentLClickUp", 
		function(context) return context.string == "button_recruitment" end,
		function(context) T3_Player_Has_Clicked_Recruit_Units_Button() end, 
		false
	);
end;

function T3_Player_Has_Clicked_Recruit_Units_Button()
	output("T3_Player_Has_Clicked_Recruit_Units_Button() called");
	
	-- unhighlight recruitment button and highlight Hastati button (after x seconds)
	scripting.HighlightComponent("button_recruitment", false, false, "button_group_army");
	add_callback(function() scripting.HighlightComponent("Rom_Hastati_recruitable", true, true) end, 5, "T3_Hastati_Highlight");
	
	-- stop recruitment button from highlighting in the future
	remove_callback("T3_Recruitment_Button_Highlight");
	
	-- listen for recruitment
	eh:add_listener(
		"T3_Recruit_Unit",
		"RecruitmentItemIssuedByPlayer", 
		true,
		function(context) T3_Player_Has_Recruited_Unit() end, 
		false
	);
end;

function T3_Player_Has_Recruited_Unit()
	output("T3_Player_Has_Recruited_Unit() called");
	
	-- remove watch for highlighting Silanus
	eh:remove_listener("T3_Silanus_Selected");
	
	-- remove watch for clicking recruit button
	eh:remove_listener("T3_Recruit_Unit");
	
	-- stop hastati being highlighted in the future
	remove_callback("T3_Hastati_Highlight");
	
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
	
	add_callback(function() T3_Player_Should_End_Turn() end, 1.5);
	
	-- highlight the end turn button after x seconds
	add_callback(function() scripting.HighlightComponent("button_end_turn", true, true) end, 5, "callback_highlight_end_turn");
end;



-------------------------------------------------------
-------------------------------------------------------
--	TURN THREE END TURN OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------


function T3_Player_Should_End_Turn()
	output("T3_Player_Should_End_Turn() called");

	-- allow player to end turn 
	ui_state.end_turn:unlock(true);
	-- scripting.game_interface:override_ui("disable_end_turn", false);
	-- UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("button_end_turn")):SetState("active");
	
	-- highlight end turn button
	-- scripting.HighlightComponent("button_end_turn", true, true);
	
	-- remove previous objective
	remove_objective("Rom.Pro.Camp1.Objective_09");
	
	-- add end-turn objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_06") end, 1);

	T3_Set_Up_End_Turn_Listeners();
end;


function T3_Set_Up_End_Turn_Listeners()
	-- player ends turn
	eh:add_listener(
		"rome_turn_three_end",
		"FactionTurnEnd",
		function(context) return context:faction():name() == "pro_rome" and Current_Turn == 3 end,
		function(context) T3_Player_Has_Ended_Turn() end,
		false
	);
	
	-- Samnite turn
	eh:add_listener(
		"samnite_turn_three_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_samnites" and Current_Turn == 3 end,
		function(context) T3_Samnite_Turn_Start() end,
		false
	);
		
	-- next turn
	eh:add_listener(
		"rome_turn_four_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_rome" and Current_Turn == 3 end,
		function(context) T4_Setup_Start() end,
		false
	);
end;


-------------------------------------------------------
-------------------------------------------------------
--	TURN THREE END TURN SEQUENCE
-------------------------------------------------------
-------------------------------------------------------




function T3_Player_Has_Ended_Turn()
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



function T3_Samnite_Turn_Start()
	output("T3_Samnite_Turn_Start() called");
	
	scripting.game_interface:disable_end_turn(true);
	
	scripting.game_interface:zero_action_points(Sam_Army_04);
	scripting.game_interface:zero_action_points(Sam_Army_05);
	
	T3_Samnite_Army_01_Move_01();
end;


function T3_Samnite_Army_01_Move_01()
	output("T3_Samnite_Army_01_Move_01() called");

	-- move the Samnite invasion force into Lucania
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_01,
		SN_Sam_Army_01,
		{137.11, 131.44},
		{205, 170},
		function()
			T3_Samnite_Army_01_Attack_01()
		end
	);
end;


function T3_Samnite_Army_01_Attack_01()
	output("T3_Samnite_Army_01_Attack_01() called");
	
	-- force the Lucanians to be visible
	scripting.game_interface:replenish_action_points(Luc_Army_01);
	scripting.game_interface:force_character_force_into_stance(Luc_Army_01, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_DEFAULT");
		
	-- Samnite army attacks the Lucanians
	scripting.game_interface:enable_movement_for_character(Sam_Army_01);
	scripting.game_interface:attack(Sam_Army_01, Luc_Army_01, true);
	
	-- Set the samnites to win on pending battle
	eh:add_listener(
		"samnite_turn_three_attack_pending_battle",
		"PendingBattle",
		true,
		function(context)
			scripting.game_interface:win_next_autoresolve_battle("pro_samnites");
			scripting.game_interface:modify_next_autoresolve_battle(1, 0, 1, 20, true);
		end,
		false
	);
	
	-- Wait for Lucanian army being defeated
	eh:add_listener(
		"samnite_turn_three_attack",
		"BattleCompleted",
		true,
		function(context) T3_Samnite_Army_01_Move_02() end,
		false
	);
end;


function T3_Samnite_Army_01_Move_02()
	output("T3_Samnite_Army_01_Move_02() called");
	
	-- The Lucanian defence has fallen, their capital is under threat! 
	show_advice("Rom.Pro.Camp1.AD.203", false, false, 7.5, function() T4_Attempt_To_Issue_Silanus_Defence_Advice() end, 0, true);
		
	scripting.game_interface:replenish_action_points(Sam_Army_01);

	-- move the Samnite invasion force into Lucania
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_01,
		SN_Sam_Army_01,
		{136.2, 124.6},
		{204, 161},
		function()
			T3_Advance_Samnite_Army_02()
		end
	);
end;


function T3_Advance_Samnite_Army_02()
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_02,
		SN_Sam_Army_02,
		{123.0, 146.9},
		{184, 190},
		function()
			T3_Advance_Samnite_Army_03();
		end
	)
end;


function T3_Advance_Samnite_Army_03()
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_03,
		SN_Sam_Army_03,
		{143.8, 154.5},
		{215, 200},
		function()
			scripting.game_interface:disable_end_turn(false);
			scripting.game_interface:end_turn(true);
		end
	)
end;


