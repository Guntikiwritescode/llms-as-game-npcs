
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	VILLAGE BATTLE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------


function Init_Battle()
	-- Hide additional player units
	Hide_Units(SUnit_Rom_05.uc);
	Hide_Units(SUnit_Rom_06.uc);
	Hide_Units(SUnit_Rom_07.uc);
	
	-- Start the Samnites jeering
	UC_Sam_M_All:start_taunting();
	
	-- Samnite artillery
	Start_Samnite_Artillery_Firing();
	
	-- Samnite and Roman armies invincible
	Set_Max_Casualties(Samnite_City_Sunits, 0.9);
	Set_Max_Casualties(Roman_City_Sunits, 0.9);
	
	-- limit casualties Roman town defenders can take
	for i = 1, #Roman_City_Sunits do
		local current_sunit = Roman_City_Sunits[i];
		
		unit_max_casualties(current_sunit, 0.9, true);
		current_sunit.uc:morale_behavior_fearless();
	end;
	
	-- prevent pausing
	bm:disable_shortcut("toggle_pause", true);
	
	
	-- bm:enable_cinematic_camera(false);

	Play_Cutscene_Intro();
	-- Start_Battle_No_Cutscene();
end;


function Start_Battle_No_Cutscene()
	cam:fade(false, 0.5);
	
	Start_Battle();
end;


-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");
	
	-- hide ui
	-- make info_panel_holder invisible, otherwise it still partially stays in after tut_hide (when ui scale > 100%)
	UIComponent(bm:ui_component("info_panel_holder")):SetVisible(false);  
	UIComponent(bm:ui_component("info_panel_holder")):TriggerAnimation("tut_hide");
	UIComponent(bm:ui_component("battle_orders")):TriggerAnimation("tut_hide");
	UIComponent(bm:ui_component("capture_point_panel")):TriggerAnimation("hide");
	UIComponent(bm:ui_component("capture_point_3d_parent")):SetVisible(false);
	UIComponent(bm:ui_component("radar_holder")):TriggerAnimation("tut_hide");
	
	-- hide control tabs (prevent player from accessing siege equipment)
	UIComponent(UIComponent(bm:ui_component("battle_orders")):Find("cf_land")):SetVisible(false);
	UIComponent(UIComponent(bm:ui_component("battle_orders")):Find("cf_buildings")):SetVisible(false);
	
	-- disable pausing
	bm:disable_shortcut("toggle_pause", true);
	
	-- disable tactical map
	bm:disable_shortcut("show_tactical_map", true);
	
	--camera in start position
	cam:move_to(POS_Cam_Intro_Start, POS_Targ_Intro_Start, 0, false, 0);
	
	-- fade the camera in (leave small delay for teleporting units
	bm:callback(function() cam:fade(false, 0.5) end, 500);
		
	--start rout manager
	bm:start_rout_manager(1);
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	Hide_Village_Combatants();
	--Hide_UI_Start();
	
	-- prevent players units from dying
	for i = 1, #Player_Sunits do
		unit_max_casualties(Player_Sunits[i], 0.85, true);
		Player_Sunits[i].uc:morale_behavior_fearless();
	end;
	
	-- prevent allied units from dying prematurely
	for i = 1, #Allied_Village_Sunits do
		unit_max_casualties(Allied_Village_Sunits[i], 0.9);
		Allied_Village_Sunits[i].uc:morale_behavior_fearless();
	end;
	
	-- prevent enemy units from dying prematurely
	for i = 1, #Samnite_Village_Sunits do
		unit_max_casualties(Samnite_Village_Sunits[i], 0.75);
		Samnite_Village_Sunits[i].uc:morale_behavior_fearless();
	end;
		
	Start_Camera_Objective();
end;


BOOL_Village_Combatants_Hidden = false;

function Hide_Village_Combatants()
	if not BOOL_Village_Combatants_Hidden then
		Hide_Units(UC_Sam_V_All);
		Hide_Units(UC_Rom_02_All);
		BOOL_Village_Combatants_Hidden = true;
	end;
end;


function Show_Village_Combatants()
	if BOOL_Village_Combatants_Hidden then
		Show_Units(UC_Sam_V_All);
		Show_Units(UC_Rom_02_All);
		BOOL_Village_Combatants_Hidden = false;
	end;
end;


--
--	Camera Objective
--

function Start_Camera_Objective()
	-- take control of player's army
	UC_Rom_01_All:take_control();
	
	-- Capua is in sight! Report!
	bm:queue_advisor("Rom.Pro.Capua.SI.008");
	add_infotext(1, "Rom.Pro.Capua.Info.050", "Rom.Pro.Capua.Info.051", "Rom.Pro.Capua.Info.052");
	
	-- highlight advice dismiss button
	bm:highlight_component("root", "button_newest", true, false);
	
	-- listen for advice being dismissed
	eh:add_listener(
		"startup_advice_dismissed",
		"AdviceDismissed",
		true,
		function() Prepare_To_Issue_Camera_Objective_Advice() end,
		false
	);
end;


function Prepare_To_Issue_Camera_Objective_Advice()
	-- unhighlight advice dismiss button
	bm:highlight_component("root", "button_newest", false, false);

	clear_infotext();
	bm:callback(function() Issue_Camera_Objective_Advice() end, 1.5);
end;



function Issue_Camera_Objective_Advice()

	-- Tribune Silanus! The Samnite army are massed on the hills around Capua. They are preparing an attack - see for yourself!
	bm:stop_advisor_queue();
	bm:queue_advisor(
		"Rom.Pro.Capua.AD.001", 
		10000, 
		false, 
		function() 
			add_infotext(2, "Rom.Pro.Capua.Info.001", "Rom.Pro.Capua.Info.002", "Rom.Pro.Capua.Info.003", "Rom.Pro.Capua.Info.004", "Rom.Pro.Capua.Info.000")
		end
	);
	
	if BOOL_Skip_Camera_Objective then
		bm:callback(function() Skip_Camera_Objective_Monitors() end, 10000);
	else
		bm:callback(function() Start_Camera_Objective_Monitors() end, 10000, "Camera_Objective_Monitors_Start");
	end;
	
	eh:add_listener(
		"Camera_Objective_Monitors_Start",
		"AdviceDismissed",
		true,
		function() Start_Camera_Objective_Monitors() end,
		false
	);
end;

BOOL_Bridge_Intel_Delivered = false;
BOOL_Capua_Intel_Delivered = false;
BOOL_Army_Intel_Delivered = false;
BOOL_Siege_Intel_Delivered = false;

POS_Marker_Bridge = v(-361, 216, -135);
POS_Marker_Capua = v(-83, 216, -435);
POS_Marker_Army = v(320, 234, -135);
POS_Marker_Siege = v(50, 229, 20);


function Skip_Camera_Objective_Monitors()
	if BOOL_Skip_Village_Gameplay then
		Village_Is_Won();
	else
		All_Intel_Delivered();
	end;
end;


Num_Camera_Objectives_Completed = 0;
Num_Camera_Objectives = 4;


function Start_Camera_Objective_Monitors()
	eh:remove_listener("Camera_Objective_Monitors_Start");
	bm:remove_process("Camera_Objective_Monitors_Start");

	-- show markers
	bm:add_ping_icon(POS_Marker_Bridge:get_x(), POS_Marker_Bridge:get_y(), POS_Marker_Bridge:get_z(), 3, false);
	bm:add_ping_icon(POS_Marker_Capua:get_x(), POS_Marker_Capua:get_y(), POS_Marker_Capua:get_z(), 3, false);
	bm:add_ping_icon(POS_Marker_Army:get_x(), POS_Marker_Army:get_y(), POS_Marker_Army:get_z(), 3, false);
	bm:add_ping_icon(POS_Marker_Siege:get_x(), POS_Marker_Siege:get_y(), POS_Marker_Siege:get_z(), 3, false);

	-- start watching camera position
	bm:watch(function() return Should_Trigger_Intel(cam, POS_Marker_Bridge) end, 0, function() Play_Cutscene_Bridge_Intel() end, "Camera_Objective");
	bm:watch(function() return Should_Trigger_Intel(cam, POS_Marker_Capua) end, 0, function() Play_Cutscene_Capua_Intel() end, "Camera_Objective");
	bm:watch(function() return Should_Trigger_Intel(cam, POS_Marker_Army) end, 0, function() Play_Cutscene_Army_Intel() end, "Camera_Objective");
	bm:watch(function() return Should_Trigger_Intel(cam, POS_Marker_Siege) end, 0, function() Play_Cutscene_Siege_Intel() end, "Camera_Objective");
	
	-- set objective
	objectives:InterfaceFunction("set_objective", "Rom.Pro.Capua.Objective_01", Num_Camera_Objectives_Completed, Num_Camera_Objectives);
end;

-- should we trigger a given intel cutscene
function Should_Trigger_Intel(cam, pos)
	local cam_distance = cam:position():distance(pos);

	--if cam_distance < 180 and cam:target():distance(pos) < cam_distance then
	if cam_distance < 180 then
		local cam_pos = cam:position();
		local cam_target = cam:target();
		local v_cam_to_targ	= v_subtract(cam_target, cam_pos);
		local v_cam_to_intel_pos = v_subtract(pos, cam_pos);
			
		if dot3d(v_cam_to_targ, v_cam_to_intel_pos) > 0 then
			return true;
		end;
	end;
	
	return false;
end;


BOOL_Shift_Camera_Movement_Infotext_Added = false;

function Add_Shift_Camera_Movement_Infotext()
	if BOOL_Shift_Camera_Movement_Infotext_Added then
		return;
	end;
	
	BOOL_Shift_Camera_Movement_Infotext_Added = true;
	add_infotext(2, "-Rom.Pro.Capua.Info.000", "Rom.Pro.Capua.Info.030");
end;


function Camera_Objective_Completed()
	-- increment the camera objective count
	Num_Camera_Objectives_Completed = Num_Camera_Objectives_Completed + 1;
		
	-- update objective on UI
	objectives:InterfaceFunction("set_objective", "Rom.Pro.Capua.Objective_01", Num_Camera_Objectives_Completed, Num_Camera_Objectives);
	
	if Num_Camera_Objectives_Completed >= Num_Camera_Objectives then
		objectives:InterfaceFunction("complete_objective", "Rom.Pro.Capua.Objective_01");
	end;
end;


function Bridge_Intel_Delivered()
	BOOL_Bridge_Intel_Delivered = true;
	
	-- disable pausing (seems to be re-enabled in cutscene)
	bm:modify_battle_speed(1);
	bm:disable_shortcut("toggle_pause", true);
	
	Show_Advisor_Dismiss_Button(true);
	
	Check_All_Intel_Delivered();
end;


function Capua_Intel_Delivered()
	BOOL_Capua_Intel_Delivered = true;
	
	-- disable pausing (seems to be re-enabled in cutscene)
	bm:modify_battle_speed(1);
	bm:disable_shortcut("toggle_pause", true);
	
	BOOL_Allow_Firing_Near_Town_Defenders = true;
	
	Show_Advisor_Dismiss_Button(true);
	
	Check_All_Intel_Delivered();
end;


function Army_Intel_Delivered()
	BOOL_Army_Intel_Delivered = true;
	
	-- disable pausing (seems to be re-enabled in cutscene)
	bm:modify_battle_speed(1);
	bm:disable_shortcut("toggle_pause", true);
	
	Show_Advisor_Dismiss_Button(true);
	
	Check_All_Intel_Delivered();
end;


function Siege_Intel_Delivered()
	BOOL_Siege_Intel_Delivered = true;
	
	-- disable pausing (seems to be re-enabled in cutscene)
	bm:modify_battle_speed(1);
	bm:disable_shortcut("toggle_pause", true);
	
	Show_Advisor_Dismiss_Button(true);
	
	Check_All_Intel_Delivered();
end;


function Check_All_Intel_Delivered()
	-- watch for all cutscenes delivered
	if BOOL_Bridge_Intel_Delivered and BOOL_Capua_Intel_Delivered and BOOL_Army_Intel_Delivered and BOOL_Siege_Intel_Delivered then
		All_Intel_Delivered();
	end;
end;





-- all intel has been delivered, proceed
function All_Intel_Delivered()
	bm:out("All Intel Delivered");
	
	-- make sure
	bm:remove_process("Camera_Objective");
			
	bm:callback(function() Play_Cutscene_Village_Attack() end, 1000);
end;



function Start_Village_Attack()
	bm:out("Start_Village_Attack() called");
	
	Show_Advisor_Dismiss_Button(true);
	
	-- release control of player's army
	UC_Rom_01_All:release_control();
	
	-- allow pausing
	bm:disable_shortcut("toggle_pause", false);
	
	-- enable tactical map
	bm:disable_shortcut("show_tactical_map", false);
		
	-- show infotext/objective
	add_infotext("Rom.Pro.Capua.Info.008", "Rom.Pro.Capua.Info.009", "Rom.Pro.Capua.Info.010", "Rom.Pro.Capua.Info.011");
	
	set_objective("Rom.Pro.Capua.Objective_02");
	remove_objective("Rom.Pro.Capua.Objective_01");
	
	-- show ping marker
	bm:add_ping_icon(-355, 230, 195, 3, false);
	
	-- start the Samnite attack
	SUnit_Sam_V_03.PM_Advance:stop();
	SUnit_Sam_V_03.PM_Attack:start();
	SUnit_Sam_V_04.PM_Advance:stop();
	SUnit_Sam_V_04.PM_Attack:start();
	bm:callback(function() SUnit_Sam_V_02.PM_Advance:stop(); SUnit_Sam_V_02.PM_Attack:start() end, 5000);
	
	-- allow the Romans in the village to start taking casualties
	bm:callback(function() Allow_Village_Allies_To_Take_Casualties() end, 90000);
	
	-- prevent the Roman defenders from routing until they have taken a fair few casualties
	for i = 1, #Allied_Village_Sunits do
		local curr_sunit = Allied_Village_Sunits[i];
		curr_sunit.uc:morale_behavior_fearless();
		bm:watch(function() return unit_proportion_alive(curr_sunit.unit) < 0.3 end, 0, function() curr_sunit.uc:morale_behavior_default() end, "allied_defenders_hp_watch");
	end;
			
	-- watch and warn for player inaction
	bm:callback(function() Issue_Village_Advisor_Warning("too long to get moving") end, 60000, "Player_Inaction_Watch_Village_Attack_Start");
	bm:callback(function() Allow_Village_Combatants_To_Die("timeout from start") end, 120000, "Player_Inaction_Watch_Village_Attack_Start");
		
	-- watch for all village defenders dying (section defeat)
	bm:watch(function() return is_routing_or_dead(Allied_Village_Sunits) end, 0, function() Village_Is_Lost() end, "Village_Routing_Watch");
	
	-- watch for all village attackers dying (section victory)
	bm:watch(function() return is_routing_or_dead(Samnite_Village_Sunits) end, 0, function() Village_Is_Won() end, "Village_Routing_Watch");
		
	bm:repeat_callback(function() Has_Player_Moved_Off_Start() end, 500, "Player_Movement_Watch_Start");
end;


BOOL_Move_Off_Start_Advice_Primed = false;

-- determine if the player has moved off. Player is deemed to have moved either when all units are mobile
-- or five seconds after first unit is moving
function Has_Player_Moved_Off_Start()
	local BOOL_All_Units_Moving = true;
	
	for i = 1, #Player_Sunits do
		local current_sunit = Player_Sunits[i];
		
		-- if the current unit has moved more than 2m then consider it "moving"
		if current_sunit.unit:ordered_position():distance_xz(current_sunit.start_position) > 2 then		
			if not BOOL_Move_Off_Start_Advice_Primed then
				BOOL_Move_Off_Start_Advice_Primed = true;
				
				bm:callback(function() Player_Is_Moving_Start("Five seconds since first movement") end, 5000, "Player_Movement_Watch_Start");
			end;
		else
			BOOL_All_Units_Moving = false;
		end;
	end;
	
	if BOOL_All_Units_Moving then
		Player_Is_Moving_Start("All units moving");
	end;
end;


function Allow_Village_Allies_To_Take_Casualties()
	-- allow allied units to take casualties
	for i = 1, #Allied_Village_Sunits do
		local curr_sunit = Allied_Village_Sunits[i];
		unit_max_casualties(curr_sunit, 0);
		curr_sunit.uc:morale_behavior_default();
		curr_sunit.uc:change_behaviour_active("skirmish", false);
	end;
end;


function Player_Is_Moving_Start(reason)
	bm:out("Player is moving :: " .. tostring(reason));
	
	bm:remove_process("Player_Movement_Watch_Start");
	
	bm:callback(
		function()
			--infotext
			add_infotext("Rom.Pro.Capua.Info.012");
	
			--unhide ui
			UIComponent(bm:ui_component("info_panel_holder")):SetVisible(true);
			UIComponent(bm:ui_component("battle_orders")):TriggerAnimation("tut_show");
			UIComponent(bm:ui_component("info_panel_holder")):TriggerAnimation("tut_show");			
			UIComponent(bm:ui_component("capture_point_panel")):TriggerAnimation("show");
			UIComponent(bm:ui_component("capture_point_3d_parent")):SetVisible(true);
			UIComponent(bm:ui_component("radar_holder")):TriggerAnimation("tut_show");
		end,
		2000
	);
	
	-- watch to see if the player leaves the combat area
	bm:watch(function() return Active_Units_Outside_Areas(Player_Sunits, Area_Village_Attack) end, 0, function() Player_Has_Abandoned_Village_Attack() end, "Player_Village_Attack_Movement_Watch");
		
	-- start the Samnites on the hill
	SUnit_Sam_V_01.uc:fire_at_will(true);
	SUnit_Sam_V_05.uc:fire_at_will(true);
	SUnit_Sam_V_01.PM_Advance:start();
	SUnit_Sam_V_05.PM_Advance:start();
	
	-- watch and warn for player inaction
	bm:remove_process("Player_Inaction_Watch_Village_Attack_Start");
	bm:callback(function() Issue_Village_Advisor_Warning("too long to approach village from moving") end, 120000, "Player_Inaction_Watch_Village_Attack_Approach")
	bm:callback(function() Allow_Village_Combatants_To_Die("timeout from village approach") end, 150000, "Player_Inaction_Watch_Village_Attack_Approach");
		
	-- advise about banners
	bm:callback(function() Issue_Banner_Advice() end, 5000);
end;

POS_Village_Approach_Slinger_Killzone_A = v(-600, 138);
POS_Village_Approach_Slinger_Killzone_B = v(-610, 255);


function Issue_Banner_Advice()
	-- advise about banners
	bm:queue_advisor("Rom.Pro.Capua.AD.003", 8000);
	
	-- watch for the player's units coming under missile fire
	bm:callback(
		function()
			bm:watch(function() return Any_Units_Under_Missile_Attack(Player_Sunits) end, 0, function() Player_Has_Taken_Casualties_Village_Approach(false) end, "Village_Approach_Player_Taking_Casualties")
			
			-- watch for player's army crossing through killzone without being shot at (because slingers don't work) - this should be removed when they do!
			bm:watch(
				function() return has_crossed_line(SUnit_Rom_01.unit:position(), POS_Village_Approach_Slinger_Killzone_A, POS_Village_Approach_Slinger_Killzone_B) end,
				0,
				function() Player_Has_Taken_Casualties_Village_Approach(true) end,
				"Village_Approach_Player_Taking_Casualties"
			);	
		end,
		25000	
	);
end;





POS_Village_Approach_Killzone_A = v(-540, 235);
POS_Village_Approach_Killzone_B = v(-515, 445);

function Player_Has_Taken_Casualties_Village_Approach(failsafe_triggered)
	bm:out("Player_Has_Taken_Casualties_Village_Approach() called");
	
	bm:remove_process("Village_Approach_Player_Taking_Casualties");
	
	if failsafe_triggered then
		script_error("WARNING: Player's army should have taken casualties at this point of the approach but hasn't (presumably the slingers are broken). Forcing advice as if they had, continuing.");
	end;
	
	-- We're under missile fire! Double-time!
	bm:queue_advisor(
		"Rom.Pro.Capua.SI.006", 
		6000, 
		false,
		function() 
			clear_infotext();
			
			add_infotext(2, "Rom.Pro.Capua.Info.013", "Rom.Pro.Capua.Info.014", "Rom.Pro.Capua.Info.015");
			
			-- watch for the player's units running (or timeout) and deliver SPACEBAR advice
			bm:callback(
				function()
					bm:watch(function() return Any_Units_Moving_Fast(Player_Sunits) end, 0, function() Player_Is_Running_Village_Attack() end, "Player_Moving_Fast_Village_Watch");
				end,
				5000,
				"Player_Moving_Fast_Village_Watch"
			);
			bm:callback(function() Player_Is_Running_Village_Attack() end, 20000, "Player_Moving_Fast_Village_Watch");
		end
	);
	
	-- watch for the player passing out of the killzone of the Samnite ranged, and move them into the town
	bm:watch(
		function() return has_crossed_line(Player_Sunits, POS_Village_Approach_Killzone_A, POS_Village_Approach_Killzone_B) end, 
		0, 
		function() Player_Has_Passed_Through_Village_Approach_Killzone() end
	);
end;


function Player_Is_Running_Village_Attack()
	-- spacebar infotext
	bm:callback(function() add_infotext("Rom.Pro.Capua.Info.016"); end, 2000);
	bm:remove_process("Player_Moving_Fast_Village_Watch");
end;




POS_Village_Approach_Entering_Battle_A = v(-510, 200);
POS_Village_Approach_Entering_Battle_B = v(-480, 310);

function Player_Has_Passed_Through_Village_Approach_Killzone()
	bm:out("Player_Has_Passed_Through_Village_Approach_Killzone() called");

	-- move Samnite ranged down off near hill
	SUnit_Sam_V_01.PM_Advance:stop();
	SUnit_Sam_V_05.PM_Advance:stop();
	SUnit_Sam_V_01.PM_Attack:start();
	SUnit_Sam_V_05.PM_Attack:start();
	
	-- watch and warn for player inaction
	bm:remove_process("Player_Inaction_Watch_Village_Attack_Approach");
	bm:callback(function() Issue_Village_Advisor_Warning("too long to approach village from killzone") end, 60000, "Player_Inaction_Watch_Village_Attack_Approach_Killzone")
	bm:callback(function() Allow_Village_Combatants_To_Die("timeout from village approach") end, 90000, "Player_Inaction_Watch_Village_Attack_Approach_Killzone");
	
	-- watch for the player getting into village centre
	bm:watch(
		function() return has_crossed_line(Player_Sunits, POS_Village_Approach_Entering_Battle_A, POS_Village_Approach_Entering_Battle_B) end, 
		0, 
		function() Player_Has_Approached_Village() end
	);
end;


function Player_Has_Approached_Village()
	bm:out("Player_Has_Approached_Village() called");

	-- This is it, draw swords men! Charge!
	bm:queue_advisor("Rom.Pro.Capua.SI.007", 30000);
	
	-- remove ping marker
	bm:remove_ping_icon(v(-355, 230, 195));
		
	-- infotext
	clear_infotext();
	
	bm:callback(
		function()
			add_infotext("Rom.Pro.Capua.Info.017", "Rom.Pro.Capua.Info.018", "Rom.Pro.Capua.Info.019");
		end,
		2000
	);
	
	-- complete "move to village" objective
	remove_objective("Rom.Pro.Capua.Objective_02");
	
	-- set "clear Samnite attackers" and "keep villagers alive" objectives
	set_objective("Rom.Pro.Capua.Objective_05");
	
	-- keep the village objective numbers updated
	Update_Village_Attack_Info(true);
	bm:repeat_callback(function() Update_Village_Attack_Info() end, 500, "Village_Objective_Update");

	-- stop village approach countdown
	bm:remove_process("Player_Inaction_Watch_Village_Attack_Approach_Killzone");
	
	-- allow enemy/allies to begin to die
	Allow_Village_Combatants_To_Die("player is approaching");
	
	-- when the player approaches the enemy infantry, have the advisor talk about it
	bm:watch(function() return Is_Player_Close_To_Village_Attackers() end, 0, function() Issue_Routing_Advice() end);
end;

Last_Village_Attackers_Defeated = 0;
Num_Village_Attackers = #Samnite_Village_Sunits;


function Update_Village_Attack_Info(force_update)
	local should_update = false;
	
	local current_village_attackers_defeated = num_units_routing(Samnite_Village_Sunits);
	
	if force_update or current_village_attackers_defeated > Last_Village_Attackers_Defeated then
		Last_Village_Attackers_Defeated = current_village_attackers_defeated;
		objectives:InterfaceFunction("set_objective", "Rom.Pro.Capua.Objective_04", current_village_attackers_defeated, Num_Village_Attackers);
		
		if current_village_attackers_defeated == Num_Village_Attackers then
			objectives:InterfaceFunction("complete_objective", "Rom.Pro.Capua.Objective_04");
			objectives:InterfaceFunction("complete_objective", "Rom.Pro.Capua.Objective_05");
			bm:remove_process("Village_Objective_Update");
		end;
	end;
end;


function Is_Player_Close_To_Village_Attackers()
	for i = 1, #Player_Sunits do
		if is_close_to_position(Samnite_Village_Sunits, Player_Sunits[i].unit:position(), 30) then
			return true;
		end;
	end;
	
	return false;
end;



BOOL_Village_Combatants_Can_Die = false;

function Allow_Village_Combatants_To_Die(reason)
	if BOOL_Village_Combatants_Can_Die then
		return;
	end;
	
	BOOL_Village_Combatants_Can_Die = true;
	
	bm:out("Allowing village combatants to die, reason = " .. tostring(reason));
	
	-- enemy units
	for i = 1, #Samnite_Village_Sunits do
		unit_max_casualties(Samnite_Village_Sunits[i], 0);
		bm:callback(function() Samnite_Village_Sunits[i].uc:morale_behavior_default() end, 30000);
	end;
	
	-- watch for first village defender routing and then warn player
	bm:watch(function() return num_units_routing(Allied_Village_Sunits) > 0 end, 0, function() Issue_Village_Routing_Advisor_Warning() end, "Village_Defender_Rout_Watch");
	
	-- watch for the first attacker routing and issue advice
	bm:watch(function() return num_units_routing(Samnite_Village_Sunits) > 1 end, 0, function() Enemy_Begin_To_Rout_Village_Attack() end);
end;


function Issue_Routing_Advice()
	bm:out("Issue_Routing_Advice() called");

	-- The enemy must be routed! Target their flanks or attack them from behind!
	bm:queue_advisor(
		"Rom.Pro.Capua.AD.004", 
		30000, 
		false, 
		function() 
			clear_infotext();
		
			add_infotext(2, "Rom.Pro.Capua.Info.020", "Rom.Pro.Capua.Info.021", "Rom.Pro.Capua.Info.022", "Rom.Pro.Capua.Info.024", "Rom.Pro.Capua.Info.024b");
		end
	);
end;







function Enemy_Begin_To_Rout_Village_Attack()
	bm:out("Enemy_Begin_To_Rout_Village_Attack() called");
	
	-- The Samnite infantry is strong, but their men are no match for Roman soldiers!
	bm:queue_advisor(
		"Rom.Pro.Capua.AD.005", 
		30000, 
		false, 
		function() 
			add_infotext(2, "Rom.Pro.Capua.Info.025", "Rom.Pro.Capua.Info.026", "Rom.Pro.Capua.Info.027", "Rom.Pro.Capua.Info.028", "Rom.Pro.Capua.Info.029");
		end
	);
	
	-- put the allies onto wide intercepts
	SUnit_Allied_01.PM_Advance:stop();
	SUnit_Allied_02.PM_Advance:stop();
	SUnit_Allied_03.PM_Advance:stop();
	
	SUnit_Allied_01.PM_Attack:start();
	SUnit_Allied_02.PM_Attack:start();
	SUnit_Allied_03.PM_Attack:start();
end;



function Issue_Village_Routing_Advisor_Warning()
	-- allies are fleeing advice
	bm:queue_advisor("Rom.Pro.Capua.AD.011", 6000);
end;


Num_Village_Advisor_Warnings_Issued = 0;

function Issue_Village_Advisor_Warning(reason)
	bm:out("Issuing Village advisor warning, reason = " .. tostring(reason));
	
	Allow_Village_Allies_To_Take_Casualties();

	if Num_Village_Advisor_Warnings_Issued == 0 then
		bm:queue_advisor("Rom.Pro.Capua.AD.009", 6000);
		Num_Village_Advisor_Warnings_Issued = 1;
	elseif Num_Village_Advisor_Warnings_Issued == 1 then
		bm:queue_advisor("Rom.Pro.Capua.AD.010", 10000);
		Num_Village_Advisor_Warnings_Issued = 2;

	end;
end;



function Player_Has_Abandoned_Village_Attack()
	Issue_Village_Advisor_Warning("Village attack abandoned");
	
	rout_on_next_casualty(SUnit_Allied_01);
	rout_on_next_casualty(SUnit_Allied_02);
	rout_on_next_casualty(SUnit_Allied_03);
	
	bm:callback(function() SUnit_Allied_01.unit:kill_number_of_men(2) end, 5000);
	bm:callback(function() SUnit_Allied_02.unit:kill_number_of_men(2) end, 10000);
	bm:callback(function() SUnit_Allied_03.unit:kill_number_of_men(2) end, 15000);
end;


function Village_Is_Lost()
	bm:out("Village is lost!");
	
	bm:stop_advisor_queue();
	Clear_Subtitles();
	
	Stop_Village_Watches();
	
	-- fail objectives
	objectives:InterfaceFunction("fail_objective", "Rom.Pro.Capua.Objective_04");
	objectives:InterfaceFunction("fail_objective", "Rom.Pro.Capua.Objective_05");
	bm:remove_process("Village_Objective_Update");
	
	--bm:enable_cinematic_ui(true, true, false);
	
	-- village is lost advice
	bm:queue_advisor("Rom.Pro.Capua.AD.012", 6000);

	bm:callback(
		function()
			Show_Units(UC_Rom_01_All);
			Disappear_Units(SUnit_Rom_05);
			Disappear_Units(SUnit_Rom_06);
			Disappear_Units(SUnit_Rom_07);
			
			Lose_Battle();
		end,
		8000
	);
end;


function Village_Is_Won()
	bm:out("Village is won!");
		
	-- in case they aren't shown i.e. we skipped here
	Show_Village_Combatants();
		
	bm:stop_advisor_queue();
	Clear_Subtitles();
	
	Stop_Village_Watches();
	
	cam:fade(true, 1);
	
	bm:callback(function() Setup_Cutscene_Village_Victory() end, 1000);
	
	bm:callback(function() Play_Cutscene_Village_Victory() end, 3000);
end;


function Stop_Village_Watches()
	bm:remove_process("allied_defenders_hp_watch");
	bm:remove_process("Village_Routing_Watch");
	bm:remove_process("Player_Village_Attack_Movement_Watch");
	bm:remove_process("Village_Defender_Rout_Watch");
end;



function Add_Village_Units_To_Players_Army()
	-- show hidden units
	Swap_In_Roman_Unit_End_Village_Section(SUnit_Rom_05, SUnit_Allied_01);
	Swap_In_Roman_Unit_End_Village_Section(SUnit_Rom_06, SUnit_Allied_02);
	Swap_In_Roman_Unit_End_Village_Section(SUnit_Rom_07, SUnit_Allied_03);

	-- add new units to player's list
	table.insert(Player_Sunits, SUnit_Rom_05);
	table.insert(Player_Sunits, SUnit_Rom_06);
	table.insert(Player_Sunits, SUnit_Rom_07);
end;


function Teleport_Village_Romans_To_Siege_Position_Attack()
	SUnit_Rom_05.uc:teleport_to_location(v(-353.45, 242.75), r_to_d(-0.06), 23.2);
	SUnit_Rom_06.uc:teleport_to_location(v(-311.98, 277.12), r_to_d(-0.38), 25.5);
	SUnit_Rom_07.uc:teleport_to_location(v(-303.6, 246.01), r_to_d(-0.06), 22.3);
end;




function Setup_Cutscene_Village_Victory()
	-- teleport routing enemy units into position
	for i = 1, #Samnite_Village_Sunits do
		Samnite_Village_Sunits[i].uc:morale_behavior_fearless();
	end;
	
	SUnit_Sam_V_01.uc:teleport_to_location(v(-343.3, 340.02), r_to_d(-0.28), 35.2);
	SUnit_Sam_V_02.uc:teleport_to_location(v(-337.2, 359.59), r_to_d(-0.29), 19.6);
	SUnit_Sam_V_03.uc:teleport_to_location(v(-320.2, 350), r_to_d(-0.36), 19.1);
	SUnit_Sam_V_04.uc:teleport_to_location(v(-352.4, 393.93), r_to_d(-0.34), 6.53);
	SUnit_Sam_V_05.uc:teleport_to_location(v(-337.8, 401.7), r_to_d(-0.35), 10.9);
	--SUnit_Sam_V_06.uc:teleport_to_location(v(-350, 409.9), r_to_d(-0.3), 18.1);
	
	for i = 1, #Samnite_Village_Sunits do
		Samnite_Village_Sunits[i].uc:morale_behavior_rout();
	end;
	
	
	-- teleport victorious player units into position
	SUnit_Rom_01.uc:teleport_to_location(v(-318.5, 327.91), r_to_d(-0.26), 20);
	SUnit_Rom_02.uc:teleport_to_location(v(-338.5, 266.6), r_to_d(-0.23), 22.8);
	SUnit_Rom_03.uc:teleport_to_location(v(-313, 314), r_to_d(-0.27), 19.6);
	SUnit_Rom_04.uc:teleport_to_location(v(-311.1, 299.44), r_to_d(-0.29), 18);
	
	Add_Village_Units_To_Players_Army();	
	
	bm:callback(function() Teleport_Village_Romans_To_Siege_Position_Attack() end, 200);
	
	-- all player units celebrating
	bm:callback(
		function()	
			for i = 1, #Player_Sunits do
				local sunit = Player_Sunits[i];
				sunit.uc:fire_at_will(false);
				sunit.uc:start_celebrating();
			end;
		end,
		500
	);
end;


function Swap_In_Roman_Unit_End_Village_Section(roman_sunit, allied_sunit)
	bm:out("Swap_In_Roman_Unit_End_Village_Section() called, roman_sunit is " .. roman_sunit.name .. " and allied_sunit is " .. allied_sunit.name);

	-- show player's unit
	Show_Units(roman_sunit.uc);

	-- work out how many of the player's unit to kill
	local prop_allied_sunit_alive = 0;
	
	if is_routing_or_dead(allied_sunit.unit) then
		prop_allied_sunit_alive = 0.4;
	else
		prop_allied_sunit_alive = unit_proportion_alive(allied_sunit.unit);
		
		if prop_allied_sunit_alive < 0.2 then
			prop_allied_sunit_alive = 0.4;
		else
			prop_allied_sunit_alive = prop_allied_sunit_alive * 1.5;
			
			if prop_allied_sunit_alive > 1 then
				prop_allied_sunit_alive = 1;
			end;
		end;
	end;
	
	bm:out("\tprop_allied_sunit_alive is " .. prop_allied_sunit_alive);
	
	-- kill appropriate proportion of player's unit
	kill_unit_proportion(roman_sunit.unit, 1 - prop_allied_sunit_alive);

	-- remove allied unit
	Disappear_Units(allied_sunit);
end;


function Remove_Village_Samnites()
	for i = 1, #Samnite_Village_Sunits do
		local current_sunit = Samnite_Village_Sunits[i];
		
		current_sunit.uc:morale_behavior_fearless();
		current_sunit.uc:teleport_to_location(POS_Body_Dump, 0, 20);
		Disappear_Units(current_sunit, true);
	end;
end;
