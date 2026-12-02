

-------------------------------------------------------
-------------------------------------------------------
--	TURN ONE START
-------------------------------------------------------
-------------------------------------------------------

--[[
eh:add_listener(
	"rome_turn_one",
	"FactionTurnStart",
	function(context) return context:faction():name() == "pro_rome" and Current_Turn == 1 and not BOOL_Turn_Started_From_Save_Game end,
	function(context) T1_Setup_Start() end,
	false
);
]]

POS_T1_Intro_01 = {	x = 47.3,		y = 184.4, 		z = 0.83};
POS_T1_Intro_02 = {	x = 47.3,	 	y = 184.4,	 	z = 0.7};
POS_T1_Intro_03 = {	x = 96.3, 		y = 150.1, 		z = 0.7};




function T1_Setup_Start()
	set_section_for_output("T1");
	
	First_Turn_Setup();
	Common_Turn_Start_Setup();
	
	BOOL_Turn_Started_From_Save_Game = false;
	
	CampaignUI.SetCameraZoom(POS_T1_Intro_01.z);
	CampaignUI.SetCameraTargetInstant(POS_T1_Intro_01.x, POS_T1_Intro_01.y);
	
	-- prevent player from moving Silanus
	scripting.game_interface:disable_movement_for_character(Rom_Army_01);
		
	-- save game
	scripting.game_interface:disable_saving_game(false);
	scripting.game_interface:autosave_at_next_opportunity();
	
	-- wait for loading screen to be dismissed before starting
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
	scroll_camera(3, {POS_T1_Intro_01.x, POS_T1_Intro_01.y, POS_T1_Intro_01.z}, {POS_T1_Intro_02.x, POS_T1_Intro_02.y, POS_T1_Intro_02.z});

	-- Tribune Silanus, news from Rome! Following the capture of Consul Rutilus and the passing of Consul Laenas at Capua, the Senate have moved to grant you emergency powers to command the defence of Campania. Your intervention at Capua saved the settlement and has earned you the highest praise on the Senate floor.
	add_callback(
		function()
			show_advice("Rom.Pro.Camp1.AD.001", false, false, 18, function() T1_Intro_Cutscene_End() end, 0);
			add_infotext(2, "Rom.Pro.Camp1.Info.001", "Rom.Pro.Camp1.Info.002", "Rom.Pro.Camp1.Info.003")
		end, 
		1
	);
		
	-- second camera movement
	add_callback(function() scroll_camera(16, {POS_T1_Intro_02.x, POS_T1_Intro_02.y, POS_T1_Intro_02.z}, {POS_T1_Intro_03.x, POS_T1_Intro_03.y, POS_T1_Intro_03.z}) end, 3, "T1_Intro_Cutscene");
end;


function T1_Intro_Cutscene_End()
	scripting.game_interface:steal_user_input(false);
	CampaignUI.ToggleCinematicBorders(false);
	
	dec_tab();
	
	output("Intro cutscene finished");
	
	set_gameplay_zoom_extents(scripting);
	
	-- show advice progression button
	modify_advice(true, true);
	
	progress_on_advice_dismissed(function() T1_Post_Intro_Advice() end, 1.5);
end;


function T1_Post_Intro_Advice()
	-- This is no time for celebration, however. The situation remains grim. Survey the map for yourself.
	show_advice("Rom.Pro.Camp1.AD.002");
	add_infotext(2, "Rom.Pro.Camp1.Info.004", "Rom.Pro.Camp1.Info.005", "Rom.Pro.Camp1.Info.006");
		
	add_callback(
		function()						
			set_objective("Rom.Pro.Camp1.Objective_01");
			set_objective("Rom.Pro.Camp1.Objective_02");
			set_objective("Rom.Pro.Camp1.Objective_03");
		end,
		2,
		"T1_Post_Intro_Advice_Advice"
	);
	
	-- highlight settlements
	highlight_settlement(scripting, "pro_latium_latium");
	highlight_settlement(scripting, "pro_campania_campania");
	highlight_settlement(scripting, "pro_samnium_pentria");
	
	-- Start scanning for player moving camera near objectives
	add_callback(function() Should_We_Start_T1_Camera_Check() end, 6, "Should_We_Start_T1_Camera_Check");
end;






-------------------------------------------------------
-------------------------------------------------------
--	TURN ONE CAMERA OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------

Count_T1_Regions_Infotext = 0;

function T1_Add_Regions_Infotext()
	Count_T1_Regions_Infotext = Count_T1_Regions_Infotext + 1;
	
	if Count_T1_Regions_Infotext == 1 then
		add_infotext("Rom.Pro.Camp1.Info.007", "Rom.Pro.Camp1.Info.008");
	elseif Count_T1_Regions_Infotext == 2 then
		add_infotext("Rom.Pro.Camp1.Info.009");
	elseif Count_T1_Regions_Infotext == 3 then
		add_infotext("Rom.Pro.Camp1.Info.010");
	end;
end;


POS_Temp = {};

POS_Rome = {		x = 47.2, 	y = 181.8,	name = "Rome",	 	set_name = "pro_latium_latium",	visited = false,	advice = "Rom.Pro.Camp1.AD.003",	cutscene_length = 5,	objective = "Rom.Pro.Camp1.Objective_01"};
POS_Capua = {		x = 90.2, 	y = 154.6,	name = "Capua", 	set_name = "pro_campania_campania",	visited = false,	advice = "Rom.Pro.Camp1.AD.004",	cutscene_length = 5,	objective = "Rom.Pro.Camp1.Objective_02"};
POS_Bovianum = {	x = 100.1, 	y = 169.8,	name = "Bovianum", 	set_name = "pro_samnium_pentria", visited = false,	advice = "Rom.Pro.Camp1.AD.005",	cutscene_length = 5,	objective = "Rom.Pro.Camp1.Objective_03"};

T1_Camera_Destinations = {POS_Capua, POS_Rome, POS_Bovianum};

-- if there are things on the campaign map left to look at then continue checking the camera position, otherwise go on
function Should_We_Start_T1_Camera_Check()
	if not BOOL_T1_Skip_Camera_Objective then
		for i = 1, #T1_Camera_Destinations do
			local current_dest = T1_Camera_Destinations[i];
		
			if not current_dest.visited then
				T1_Camera_Check();	
				return;
			end;
		end;
	end;
		
	T1_All_Destinations_Checked();
end;



function T1_Camera_Check()
	local cam_x, cam_y, cam_z, cam_h = CampaignUI.GetCameraPosition();
		
	for i = 1, #T1_Camera_Destinations do
		local current_dest = T1_Camera_Destinations[i];
		
		if not current_dest.visited then
			if math.abs(current_dest.x - cam_x) < 5 and math.abs(current_dest.y - cam_y) < 5 then
				unhighlight_settlement(scripting, current_dest.set_name);
				T1_Lookat_Cutscene_Start(current_dest);
				return;
			end;
		end;
	end;
	
	add_callback(function() T1_Camera_Check() end, 1, "T1_Camera_Check");
end;

-------------------------------------
--	TURN ONE LOOKAT CUTSCENE(S)
-------------------------------------

function T1_Lookat_Cutscene_Start(pos)
	output("Starting " .. pos.name .. " cutscene");
	inc_tab();
	
	scripting.game_interface:steal_user_input(true);
	CampaignUI.ToggleCinematicBorders(true);
	set_cinematic_zoom_extents(scripting);
	
	Advance_T1_Lookat_Cutscene(pos);
end;


function Advance_T1_Lookat_Cutscene(pos)
	-- camera movement
	POS_Temp.x, POS_Temp.y, POS_Temp.z, POS_Temp.h = CampaignUI.GetCameraPosition();
		
	scroll_camera(1.5, {POS_Temp.x, POS_Temp.y, POS_Temp.z}, {pos.x, pos.y, 0.95});

	-- advice
	add_callback(
		function() 
			show_advice(
				pos.advice,
				false,
				false, 
				5,
				function()
					-- camera scrolls back
					scroll_camera(1.5, {pos.x, pos.y, 0.95}, {POS_Temp.x, POS_Temp.y, POS_Temp.z});
			
					-- end of cutscene
					add_callback(function() T1_Lookat_Cutscene_End(pos) end, 1.5);
				end,
				0
			) 
		end, 
		0.5, 
		"T1_Lookat_Cutscene"
	);
	
	-- objective/infotext
	add_callback(
		function() 
			T1_Add_Regions_Infotext();
			complete_objective(pos.objective) 
		end, 
		2.5, 
		"T1_Lookat_Cutscene"
	);
end;


function T1_Lookat_Cutscene_End(pos)
	scripting.game_interface:steal_user_input(false);
	CampaignUI.ToggleCinematicBorders(false);
	set_gameplay_zoom_extents(scripting);
	
	dec_tab();
	
	output(pos.name .. " cutscene finished");
	
	pos.visited = true;
		
	-- Should we continue scanning
	Should_We_Start_T1_Camera_Check();
end;


function T1_All_Destinations_Checked()
	output("T1_All_Destinations_Checked() called");
	
	modify_advice(true, true);
	
	progress_on_advice_dismissed(function() T1_Player_Dismisses_Advice_Camera_Objective() end);
end;



-------------------------------------------------------
-------------------------------------------------------
--	TURN ONE SAMNITE THREAT CUTSCENE
-------------------------------------------------------
-------------------------------------------------------



POS_T1_Samnite_01 = {x = 100.9, y = 170.5, 	z = 0.83,	h = 0};
POS_T1_Samnite_02 = {x = 125.1, y = 169.2, 	z = 0.84,	h = 0};
POS_T1_Samnite_03 = {x = 143.9, y = 161.2, 	z = 0.84,	h = 0};
POS_T1_Samnite_04 = {x = 139.5, y = 150.9, 	z = 0.84,	h = 0};
POS_T1_Samnite_05 = {x = 119.8, y = 141.4, 	z = 0.84,	h = 0};
POS_T1_Samnite_06 = {x = 99.5, 	y = 147.1, 	z = 0.84,	h = 0};



function T1_Player_Dismisses_Advice_Camera_Objective()
	output("T1_Player_Dismisses_Advice_Camera_Objective() called");
		
	if BOOL_T1_Skip_Cutscenes then
		scripting.game_interface:force_character_force_into_stance(Sam_Army_01, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_DEFAULT");
		scripting.game_interface:replenish_action_points(Sam_Army_01);
		
		scripting.game_interface:force_character_force_into_stance(Sam_Army_02, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_DEFAULT");
		scripting.game_interface:replenish_action_points(Sam_Army_02);
		
		scripting.game_interface:force_character_force_into_stance(Sam_Army_03, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_DEFAULT");
		scripting.game_interface:replenish_action_points(Sam_Army_03);
		
		T1_Remove_Camera_Infotext_And_Objectives();
		
		T1_Setup_Move_Army_Objective();
		
		return;
	end;
	
	scripting.game_interface:steal_user_input(true);
	set_cinematic_zoom_extents(scripting);
	
	-- move camera to start-of-cutscene
	local x, y, z, h = CampaignUI.GetCameraPosition();
	
	scroll_camera_with_direction(2, {x, y, z, h}, {POS_T1_Samnite_01.x, POS_T1_Samnite_01.y, POS_T1_Samnite_01.z, POS_T1_Samnite_01.h});
	
	add_callback(function() T1_Samnite_Cutscene_Start() end, 3);
end;


function T1_Remove_Camera_Infotext_And_Objectives()
	-- remove objectives
	for i = 1, #T1_Camera_Destinations do
		remove_objective(T1_Camera_Destinations[i].objective);
	end;
	
	-- remove existing infotext
	clear_infotext();
end;


function T1_Samnite_Cutscene_Start()
	output("Starting Samnite threat cutscene");
	inc_tab();
	
	T1_Remove_Camera_Infotext_And_Objectives();
	
	CampaignUI.ToggleCinematicBorders(true);

	Play_T1_Samnite_Cutscene();
end;



function Play_T1_Samnite_Cutscene()
	-- first camera movement
	scripting.game_interface:scroll_camera_with_direction(
		18,
		{POS_T1_Samnite_01.x, POS_T1_Samnite_01.y, POS_T1_Samnite_01.z, POS_T1_Samnite_01.h},
		{POS_T1_Samnite_02.x, POS_T1_Samnite_02.y, POS_T1_Samnite_02.z, POS_T1_Samnite_02.h},
		{POS_T1_Samnite_03.x, POS_T1_Samnite_03.y, POS_T1_Samnite_03.z, POS_T1_Samnite_03.h},
		{POS_T1_Samnite_04.x, POS_T1_Samnite_04.y, POS_T1_Samnite_04.z, POS_T1_Samnite_04.h},
		{POS_T1_Samnite_05.x, POS_T1_Samnite_05.y, POS_T1_Samnite_05.z, POS_T1_Samnite_05.h},
		{POS_T1_Samnite_06.x, POS_T1_Samnite_06.y, POS_T1_Samnite_06.z, POS_T1_Samnite_06.h}
	);
	
	-- Be advised! The Samnites raise more armies against us!	
	add_callback(
		function()
			show_advice("Rom.Pro.Camp1.AD.006", false, false, 3, function() T1_Samnite_Cutscene_Additional_Advice() end, 1)
		end, 
		0.5
	);
	
	-- bring Samnite armies out of ambush stance
	add_callback(
		function() 
			scripting.game_interface:force_character_force_into_stance(Sam_Army_03, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_DEFAULT");
			scripting.game_interface:replenish_action_points(Sam_Army_03);
		end, 
		0.5
	);
	add_callback(
		function() 
			scripting.game_interface:force_character_force_into_stance(Sam_Army_02, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_DEFAULT");
			scripting.game_interface:replenish_action_points(Sam_Army_02);
		end, 
		2.5
	);
	add_callback(
		function() 
			scripting.game_interface:force_character_force_into_stance(Sam_Army_01, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_DEFAULT");
			scripting.game_interface:replenish_action_points(Sam_Army_01);
		end, 
		4.5
	);
end;


function T1_Samnite_Cutscene_Additional_Advice()
	-- show Silanus advice after previous advice finished
	-- Fetch your swords! The Samnites dare to challenge us again. It will be five seasons before they reach Roman territory, but we have little defence in place. We must move to protect Capua while we still have time.
	show_advice("Rom.Pro.Camp1.SI.001", false, false, 12, function() T1_Samnite_Cutscene_End() end, 2);
end;


function T1_Samnite_Cutscene_End()
	scripting.game_interface:steal_user_input(false);
	CampaignUI.ToggleCinematicBorders(false);
	set_gameplay_zoom_extents(scripting);
	
	dec_tab();
	
	output("Samnite cutscene finished");
	
	T1_Setup_Move_Army_Objective();
end;


-------------------------------------------------------
-------------------------------------------------------
--	TURN ONE MOVE ARMY OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------


function T1_Setup_Move_Army_Objective()
	-- allow player to select Silanus
	Allow_Silanus_Selection();
	
	-- Capua will surely fall under another siege. There is a pass to the south which guards the entrance to the Campanian plain. We shall march out and await the enemy.
	show_advice("Rom.Pro.Camp1.SI.002");
	add_infotext(2, "Rom.Pro.Camp1.Info.011", "Rom.Pro.Camp1.Info.012", "Rom.Pro.Camp1.Info.013", "Rom.Pro.Camp1.Info.014", "Rom.Pro.Camp1.Info.015");
	
	-- objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_04"); end, 2);

	-- if the character is not selected, highlight it
	if not is_char_selected(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS) then
		Highlight_Silanus_For_Selection(scripting, eh, function() T1_Player_Has_Selected_Silanus() end);
	else
		T1_Player_Has_Selected_Silanus();
	end;
end;



POS_Silanus_Start_X_Display = 93.5;
POS_Silanus_Start_Y_Display = 155.7;
POS_Silanus_Dest_X_Display = 102.7;
POS_Silanus_Dest_Y_Display = 149.9;
POS_Silanus_Dest_X_Log = 154;
POS_Silanus_Dest_Y_Log = 194;

function T1_Player_Has_Selected_Silanus()
	output("T1_Player_Has_Selected_Silanus() called");
		
	-- add a listener for the character being deselected
	eh:add_listener(
		"T1_Silanus_Selected",
		"CharacterDeselected", 
		true,
		function(context) 
			eh:remove_listener("Trigger_T1_Silanus_Moving");
			scripting.game_interface:remove_marker("T1_Move_Marker");
			scripting.game_interface:remove_area_trigger("Trigger_T1_Silanus_Moving");
		
			Highlight_Silanus_For_Selection(scripting, eh, function() T1_Player_Has_Selected_Silanus() end);
		end, 
		false
	);
	
	T1_Player_Has_Selected_Silanus_First_Time();
	
	-- unhighlight character
	unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);
			
	-- marker to move to
	scripting.game_interface:add_marker("T1_Move_Marker", "tutorial_marker", POS_Silanus_Dest_X_Display, POS_Silanus_Dest_Y_Display, 2);
		
	-- detect when Silanus starts moving
	scripting.game_interface:add_circle_area_trigger(POS_Silanus_Start_X_Display, POS_Silanus_Start_Y_Display, 1, "Trigger_T1_Silanus_Moving", Rom_Army_01, false, true, true);
	
	-- allow player to move Silanus
	scripting.game_interface:enable_movement_for_character(Rom_Army_01);
	
	eh:add_listener(
		"Trigger_T1_Silanus_Moving",
		"AreaExited", 
		true,
		function(context) T1_Player_Has_Moved_Silanus() end, 
		false
	);
end;


BOOL_T1_Player_Has_Selected_Silanus_First_Time = false;

function T1_Player_Has_Selected_Silanus_First_Time()
	if BOOL_T1_Player_Has_Selected_Silanus_First_Time then
		return;
	end;
	
	BOOL_T1_Player_Has_Selected_Silanus_First_Time = true;
	
	-- infotext
	add_infotext("-Rom.Pro.Camp1.Info.015", "Rom.Pro.Camp1.Info.016", "Rom.Pro.Camp1.Info.017");
end;




BOOL_Player_Has_Moved_Silanus = false;

function T1_Player_Has_Moved_Silanus()
	output("T1_Player_Has_Moved_Silanus() called");
	
	if BOOL_Player_Has_Moved_Silanus then
		return;
	end;
	
	BOOL_Player_Has_Moved_Silanus = true;
	
	-- re-order Silanus
	scripting.game_interface:move_to(Rom_Army_01, POS_Silanus_Dest_X_Log, POS_Silanus_Dest_Y_Log, true);
	
	-- lock out ui
	scripting.game_interface:steal_user_input(true);
	
	add_callback(
		function()
			output("Setting up Silanus arrival trigger");
			
			-- detection trigger for Silanus' destination
			scripting.game_interface:add_circle_area_trigger(POS_Silanus_Dest_X_Display, POS_Silanus_Dest_Y_Display, 3, "Trigger_T1_Pass", Rom_Army_01, true, false, true);
	
			eh:add_listener(
				"Trigger_T1_Pass",
				"AreaEntered", 
				true,
				function(context) T1_Player_Has_Completed_Silanus_Movement() end, 
				false
			);
		end,
		0.2
	);
end;
	
	
function T1_Player_Has_Completed_Silanus_Movement()
	output("T1_Player_Has_Completed_Silanus_Movement() called");
	
	-- remove listener for when Silanus is deselected
	eh:remove_listener("T1_Silanus_Selected");
	
	-- complete objective
	complete_objective("Rom.Pro.Camp1.Objective_04");
	
	-- unlock ui
	scripting.game_interface:steal_user_input(false);
	
	-- remove marker
	scripting.game_interface:remove_marker("T1_Move_Marker");
	
	-- prevent player from moving Silanus further
	scripting.game_interface:disable_movement_for_character(Rom_Army_01);
	
	-- Good, we have blocked the road to Rome. The Samnite attack must come through here. Our depleted army can replenish over time while we await their arrival.
	show_advice("Rom.Pro.Camp1.SI.003");
	add_infotext(2, "Rom.Pro.Camp1.Info.018", "Rom.Pro.Camp1.Info.019", "Rom.Pro.Camp1.Info.020", "Rom.Pro.Camp1.Info.021", "Rom.Pro.Camp1.Info.022");
		
	-- infotext and progression button
	add_callback(
		function() 
			modify_advice(true, true);
			progress_on_advice_dismissed(function() T1_Player_Has_Dismissed_Advice_Post_Movement() end);
		end, 
		2
	);
	
end;


function T1_Player_Has_Dismissed_Advice_Post_Movement()
	-- remove previous objective
	remove_objective("Rom.Pro.Camp1.Objective_04");
	
	add_callback(function() T1_Deliver_Recruit_Unit_Objective() end, 1.5);
end;





-------------------------------------------------------
-------------------------------------------------------
--	TURN ONE RECRUIT UNIT OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------

function T1_Deliver_Recruit_Unit_Objective()
	-- Let us also add to our strength and recruit more troops.
	show_advice("Rom.Pro.Camp1.AD.007");
	add_infotext(2, "Rom.Pro.Camp1.Info.023", "Rom.Pro.Camp1.Info.024", "Rom.Pro.Camp1.Info.025");
	
	-- allow Hastati to be recruited
	scripting.game_interface:remove_event_restricted_unit_record_for_faction("Rom_Hastati", "pro_rome");
	
	-- activate recruitment button
	ui_state.recruit_units:unlock(true);
	-- scripting.game_interface:override_ui("disable_recruit_units", false);
	-- UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_recruitment")):SetState("active");
	
	-- objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_05") end, 2);
	
	-- if Silanus is not selected, highlight him
	if not is_char_selected(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS) then
		Highlight_Silanus_For_Selection(scripting, eh, function() T1_Add_Recruit_Units_Button_Listener() end);
	else
		T1_Add_Recruit_Units_Button_Listener();
	end;
	
end;


function T1_Add_Recruit_Units_Button_Listener()
	-- add a listener for the character being deselected
	eh:add_listener(
		"T1_Silanus_Selected",
		"CharacterDeselected", 
		true,
		function(context)
			eh:remove_listener("T1_Recruit_Unit");
			eh:remove_listener("T1_Recruit_Units_Button");
			scripting.HighlightComponent("Rom_Hastati_recruitable", false, true);
		
			Highlight_Silanus_For_Selection(scripting, eh, function() T1_Add_Recruit_Units_Button_Listener() end);
		end, 
		false
	);
	
	-- unhighlight character
	unhighlight_character(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS);

	eh:add_listener(
		"T1_Recruit_Units_Button",
		"ComponentLClickUp", 
		function(context) return context.string == "button_recruitment" end,
		function(context) T1_Player_Has_Clicked_Recruit_Units_Button() end, 
		false
	);
	
	scripting.HighlightComponent("button_recruitment", true, false, "button_group_army");
end;


BOOL_T1_Recruit_Infotext_Displayed = false;
BOOL_T1_Hastati_Highlighted = false;

function T1_Player_Has_Clicked_Recruit_Units_Button()
	
	-- only display the infotext once
	if not BOOL_T1_Recruit_Infotext_Displayed then
		add_infotext("-Rom.Pro.Camp1.Info.025", "Rom.Pro.Camp1.Info.026", "Rom.Pro.Camp1.Info.027");
		BOOL_T1_Recruit_Infotext_Displayed = true;
	end
		
	-- unhighlight recruitment button and highlight Hastati button
	scripting.HighlightComponent("button_recruitment", false, false, "button_group_army")
	add_callback(
		function()
			BOOL_T1_Hastati_Highlighted = true;
			scripting.HighlightComponent("Rom_Hastati_recruitable", true, true) 
		end, 
		1, 
		"T1_Hastati_Card_Highlight"
	);

	-- listen for player recruiting a unit	
	eh:add_listener(
		"T1_Recruit_Unit",
		"RecruitmentItemIssuedByPlayer", 
		true,
		function(context)
			if BOOL_T1_Hastati_Highlighted then
				BOOL_T1_Hastati_Highlighted = false;
				scripting.HighlightComponent("Rom_Hastati_recruitable", false, true);
			end;
			
			eh:remove_listener("T1_Recruit_Unit");
			remove_callback("T1_Hastati_Card_Highlight");
			
			T1_Player_Has_Recruited_Unit() 
		end, 
		false
	);
	
	-- listen for player closing recruitment panel	
	eh:add_listener(
		"T1_Recruit_Unit",
		"ComponentLClickUp", 
		function(context) return context.string == "button_minimise" or context.string == "button_army_panel" end,
		function(context) 
			if BOOL_T1_Hastati_Highlighted then
				BOOL_T1_Hastati_Highlighted = false;
				scripting.HighlightComponent("Rom_Hastati_recruitable", false, true);
			end;
			
			eh:remove_listener("T1_Recruit_Unit");
			remove_callback("T1_Hastati_Card_Highlight");
		
			T1_Add_Recruit_Units_Button_Listener()
		end, 
		false
	);
end;


BOOL_T1_Player_Should_Dismiss_Advice_Post_Recruitment = false;

function T1_Player_Has_Recruited_Unit()
	output("T1_Player_Has_Recruited_Unit() called");
	
	-- remove previous highlight if it hasn't occurred yet
	remove_callback("T1_Hastati_Card_Highlight");
	
	-- prevent Hastati from being recruitable
	scripting.game_interface:add_event_restricted_unit_record_for_faction("Rom_Hastati", "pro_rome");
			
	-- objective
	complete_objective("Rom.Pro.Camp1.Objective_05");
	
	-- The recruits will begin their training immediately, Tribune.
	show_advice("Rom.Pro.Camp1.AD.008");
		
	-- infotext
	add_infotext("-Rom.Pro.Camp1.Info.027", "Rom.Pro.Camp1.Info.028");
		
	-- remove Hastati highlight
	scripting.HighlightComponent("Rom_Hastati_recruitable", false);
	
	-- remove watch for highlighting Silanus
	eh:remove_listener("T1_Silanus_Selected");
	
	
	add_callback(
		function()
			modify_advice(true, true);
			progress_on_advice_dismissed(function() T1_Player_Has_Dismissed_Advice_Post_Recruitment() end);
		end,
		2
	);
end;


function T1_Player_Has_Dismissed_Advice_Post_Recruitment()
	-- remove old objective
	remove_objective("Rom.Pro.Camp1.Objective_05");
	
	add_callback(function() T1_Issue_End_Turn_Objective() end, 1);
end;

-------------------------------------------------------
-------------------------------------------------------
--	TURN ONE END TURN OBJECTIVE
-------------------------------------------------------
-------------------------------------------------------

function T1_Issue_End_Turn_Objective()
	-- Excellent! In time, we will have plenty of troops to meet the Samnite advance.
	show_advice("Rom.Pro.Camp1.SI.005");
	add_infotext(2, "Rom.Pro.Camp1.Info.030", "Rom.Pro.Camp1.Info.031", "Rom.Pro.Camp1.Info.032");
	
	-- objective
	add_callback(function() set_objective("Rom.Pro.Camp1.Objective_06") end, 2);
		
	-- allow player to end turn
	add_callback(
		function()
			ui_state.end_turn:unlock(true);
			-- scripting.game_interface:override_ui("disable_end_turn", false);
			-- UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("button_end_turn")):SetState("active");
			
			-- highlight end turn button
			add_callback(function() scripting.HighlightComponent("button_end_turn", true, true) end, 0.2);
		end,
		2
	);
	
	T1_Set_Up_End_Turn_Listeners();
end;


function T1_Set_Up_End_Turn_Listeners()
	-- player ends turn
	eh:add_listener(
		"rome_turn_one_end",
		"FactionTurnEnd",
		function(context) return context:faction():name() == "pro_rome" and Current_Turn == 1 end,
		function(context) T1_Player_Has_Ended_Turn() end,
		false
	);
	
	-- Samnite turn
	eh:add_listener(
		"samnite_turn_one_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_samnites" and Current_Turn == 1 end,
		function(context) T1_Samnite_Turn_Start() end,
		false
	);
			
	-- need better mechanism here
	eh:add_listener(
		"rome_turn_two_start",
		"FactionBeginTurnPhaseNormal",
		function(context) return context:faction():name() == "pro_rome" and Current_Turn == 1 end,
		function(context) T2_Setup_Start() end,
		false
	);
end;


-------------------------------------------------------
-------------------------------------------------------
--	TURN ONE END TURN SEQUENCE
-------------------------------------------------------
-------------------------------------------------------



function T1_Player_Has_Ended_Turn()
	-- complete objective
	output("Player has finished turn");
	
	-- remove UI highlight
	scripting.HighlightComponent("button_end_turn", false);
	
	-- allow Hastati to be recruited during end-turn
	scripting.game_interface:remove_event_restricted_unit_record_for_faction("Rom_Hastati", "pro_rome");
		
	complete_objective("Rom.Pro.Camp1.Objective_06");
end;

	


function T1_Samnite_Turn_Start()
	output("T1_Samnite_Turn_Start() called");
	
	scripting.game_interface:disable_end_turn(true);
	
	--The Samnites have sent out multiple armies! May the gods have mercy if they attack all at once.
	add_callback(
		function() 
			show_advice("Rom.Pro.Camp1.SI.006", false, false, 4, function() T2_Attempt_To_Deliver_Tech_Research_Objective() end, 0);
		end, 
		0.5
	);
	
	scripting.game_interface:zero_action_points(Sam_Army_04);
	scripting.game_interface:zero_action_points(Sam_Army_05);
	
	T1_Advance_Samnite_Army_01();
end;


function T1_Advance_Samnite_Army_01()
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_01,
		SN_Sam_Army_01,
		{142.9, 156.0}, 
		{214, 202}, 
		function()
			T1_Advance_Samnite_Army_02();
		end
	)
end;



function T1_Advance_Samnite_Army_02()
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_02,
		SN_Sam_Army_02,
		{137.9, 165.0},
		{206, 214},
		function()
			T1_Advance_Samnite_Army_02b();
		end
	)
end;


function T1_Advance_Samnite_Army_02b()
	scripting.game_interface:replenish_action_points(Sam_Army_02);
	
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_02,
		SN_Sam_Army_02,
		{143.0, 163.9},
		{214, 212},
		function()
			T1_Advance_Samnite_Army_03();
		end
	)
end;



function T1_Advance_Samnite_Army_03()
	Move_NPC_Army(
		eh,
		"pro_samnites", 
		FN_Sam_Army_03,
		SN_Sam_Army_03,
		{119.2, 167.5}, 
		{178, 217},
		function() 
			scripting.game_interface:disable_end_turn(false);
			scripting.game_interface:end_turn(true);
		end
	)
end;






