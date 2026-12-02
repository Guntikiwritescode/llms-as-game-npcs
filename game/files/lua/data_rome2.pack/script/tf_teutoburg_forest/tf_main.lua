


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	MAIN BATTLE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

-- called at start of deployment phase
function Deployment_Phase()
	bm:out("Battle is in deployment phase");
	
	-- prevent Roman units from rallying deep in the forest, as that screws everything up
	Prevent_Rallying(Rom_Sunits, true);

	UC_Rom_All:change_behaviour_active("defend", true);
	UC_Rom_All:change_behaviour_active("fire_at_will", false);
		
	Hide_Units(UC_Ger_01_All);
	Hide_Units(UC_Ger_02_All);
	Hide_Units(UC_Ger_03_All);
end;


-- end of deployment phase i.e. battle start
function End_Deployment_Phase()
		
	-- launch cutscene, or straight into battle without it
	Play_Cutscene_Intro();
	--Start_Battle_No_Cutscene();
end;


function Start_Battle_No_Cutscene()
	cam:fade(false, 0.5);
	
	bm:enable_cinematic_ui(false, true, false);
	
	Start_Battle();
end;


BOOL_Battle_Started = false;
BOOL_Dont_Play_Early_Advice = false;

-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");

	if bm:is_benchmarking_mode() then
		bm:out("Ending benchmark mode");
		bm:end_benchmark();
	end;

	BOOL_Battle_Started = true;
	
	bm:set_volume(VOLUME_TYPE_SFX, 100);
	
	-- rehide some Germans that were revealed in the cutscene
	SUnit_Ger_M3_01.uc:set_always_visible_to_all(false);
	SUnit_Ger_M3_02.uc:set_always_visible_to_all(false);
	SUnit_Ger_M3_03.uc:set_always_visible_to_all(false);
	SUnit_Ger_M3_04.uc:set_always_visible_to_all(false);
			
	--start rout manager
	bm:start_rout_manager(1);
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
					
	-- as there are additional Roman units for cinematics, we need to "destroy" these if the main Roman army routs
	bm:repeat_callback(function() Roman_Routing_Check() end, 3000, "Roman_Routing_Check");
	
	-- must be time offset
	bm:callback(function() Start_Initial_Attack() end, 1000);
	
	-- fireballs at start
	Launch_Initial_Fireballs();
	
	-- secondary fireballs
	bm:callback(function() Launch_Secondary_Fireballs() end, 2000);
	
	-- mid-cutscene position-marker
	bm:add_ping_icon(-60, 30, 175, 2, false);
	
	-- halt Roman army
	-- bm:callback(function() UC_Rom_All:halt(); UC_Rom_All:release_control() end, 1000);
	
	-- trigger advisor
	bm:callback(
		function() 
			if not BOOL_Dont_Play_Early_Advice then
				bm:queue_advisor("Rom.HB.TF_Gameplay_01", 10000);
				bm:callback(function() bm:stop_advisor_queue() end, 12000);
			end;
		end, 
		5000
	);
	
	-- trigger ambush sounds
	SUnit_Rom_07.uc:trigger_sound_vo("battle_vo_teutoburg_ambushed");
	bm:callback(function() SUnit_Rom_06.uc:trigger_sound_vo("battle_vo_teutoburg_under_attack_fireballs") end, 2000);
	bm:callback(function() SUnit_Rom_07.uc:trigger_sound_vo("battle_vo_teutoburg_under_attack_fireballs") end, 3000);
	
	-- Varus should not rout
	SUnit_Rom_01.uc:morale_behavior_fearless();
	SUnit_Rom_01.uc:release_control();
	
	stop_sound(SFX_TF_Group_Taunt_Mid);
	
	-- ambient barbarian taunts
	bm:out("SFX_TF_Group_Taunt_Mid is " .. tostring(SFX_TF_Group_Taunt_Mid));
	Start_Ambient_Taunts(Taunts_S_Mid, SFX_TF_Group_Taunt_Mid);
	bm:out("SFX_TF_Group_Taunt_Far is " .. tostring(SFX_TF_Group_Taunt_Far));
	Start_Ambient_Taunts(Taunts_S_Far, SFX_TF_Group_Taunt_Far);
	bm:out("SFX_TF_Dog_Taunt is " .. tostring(SFX_TF_Dog_Taunt));
	Start_Ambient_Taunts(Dogs_S_Far, SFX_TF_Dog_Taunt);
		
	bm:callback(function() Start_Objectives() end, 15000);
	
	-- watch for Varus dying
	bm:watch(function() return not Army_Rom:is_commander_alive() end, 0, function() Battle_Is_Ending() end, "Varus_Death_Watch");	
	
	-- bm:callback(function() Prepare_To_Start_Arm_Appearance() end, 8000);
	-- bm:callback(function() Forest_Escaped() end, 8000);
end;

BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
		
		bm:remove_process("Forest_Escaped_Monitor");
		
		if Count_Eagle_Units_Standing == 0 or BOOL_All_Romans_Routing or is_routing_or_dead(Alliance_Rom) then
			-- all Eagles lost // army destroyed
			
			fail_objective("Rom.HB.TF.Objective_01");
			
			if BOOL_Blockade_Started then
				bm:queue_advisor("Rom.HB.TF_Battle_Lost_02", 10000);
			else
				bm:queue_advisor("Rom.HB.TF_Battle_Lost_01", 10000);
			end;
			
			bm:callback(function() Lose_Battle() end, 11000);
		
		elseif not Army_Rom:is_commander_alive() and not BOOL_Arminius_Appearance_Started then
			-- varus is dead when it matters
			bm:out("Varus is dead");
			
			fail_objective("Rom.HB.TF.Objective_03");
			
			-- Varus has fallen! Every man for himself! Run for your lives!
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.TF_Battle_Lost_03", 12000);
			
			bm:callback(function() Lose_Battle() end, 12000);
		
		else
			bm:out("Player has won !");
			bm:end_battle();
		end;
	end;
end;



function Lose_Battle()
	bm:advice_cease();
	UC_Rom_All:morale_behavior_rout();
	SUnit_Rom_Var.uc:change_enabled(true);
	SUnit_Rom_Var.uc:set_invisible_to_all(false);
	SUnit_Rom_Var.uc:kill();
	SUnit_Rom_Var.uc:set_invisible_to_all(true);
	bm:end_battle();
end;








Count_Eagle_Units = 3;
Count_Eagle_Units_Standing = 3;

function Start_Objectives()
	-- show initial objectives
	set_objective("Rom.HB.TF.Objective_03");
	set_objective("Rom.HB.TF.Objective_01");
	
	Update_Eagle_Objective();
	
	-- watch for Eagle units routing
	for i = 1, #Rom_Eagle_Sunits do
		local curr_sunit = Rom_Eagle_Sunits[i];
		bm:watch(function() return is_routing_or_dead(curr_sunit.unit) end, 0, function() Count_Eagle_Units_Standing = Count_Eagle_Units_Standing - 1; Update_Eagle_Objective() end, "Eagle_Rout_Watch");
	end;
end;


function Update_Eagle_Objective()
	objectives:InterfaceFunction("set_info_objective", "Rom.HB.TF.Objective_02", Count_Eagle_Units_Standing, Count_Eagle_Units);
	
	if Count_Eagle_Units_Standing == 0 then
		Battle_Is_Ending()
	end;
end;





BOOL_All_Romans_Routing = false;

function Roman_Routing_Check()
	for i = 1, #Rom_Sunits do
		if not is_routing_or_dead(Rom_Sunits[i].unit) then
			return;
		end;
	end;
	
	-- all current Roman units are routing!
	bm:out("All Roman units are routing!");
	
	bm:remove_process("Roman_Routing_Check");
		
	BOOL_All_Romans_Routing = true;
	
	Battle_Is_Ending();
end;












BOOL_Initial_Fireballs_Launched = false;

function Launch_Initial_Fireballs()
	if BOOL_Initial_Fireballs_Launched then
		return;
	end;

	BOOL_Initial_Fireballs_Launched = true;
	
	bm:trigger_projectile_launch("fireball_teutoburg", v(451.1, 46.5, -80.7), v(450.4, 41.7, -87.4));
	bm:trigger_projectile_launch("fireball_teutoburg", v(462.8, 45.0, -82.2), v(460.0, 42.5, -89.6));
	bm:trigger_projectile_launch("fireball_teutoburg", v(482.1, 46.6, -81.1), v(480.7, 44.4, -88.4));
	bm:trigger_projectile_launch("fireball_teutoburg", v(500.0, 47.8, -84.3), v(496.8, 45.0, -92.7));
	bm:trigger_projectile_launch("fireball_teutoburg", v(521.1, 47.6, -94.4), v(515.6, 44.0, -104.3));
	
	--[[
	bm:trigger_projectile_launch("fireball_teutoburg", v(489.5, 47, -83.3), v(488, 44, -93));
	bm:callback(function() bm:trigger_projectile_launch("fireball_teutoburg", v(504.5, 47, -86.5), v(500, 44, -98)) end, 200);
	-- bm:callback(function() bm:trigger_projectile_launch("fireball_teutoburg", v(520, 48, -93), v(517, 45.5, -100)) end, 500);
	bm:callback(function() bm:trigger_projectile_launch("fireball_teutoburg", v(535, 47, -102.5), v(531, 44, -111)) end, 300);
	-- bm:callback(function() bm:trigger_projectile_launch("fireball_teutoburg", v(558, 46, -117), v(552.5, 44, -122)) end, 400);
	]]
end;

BOOL_Secondary_Fireballs_Launched = false;

function Launch_Secondary_Fireballs()
	if BOOL_Secondary_Fireballs_Launched then
		return;
	end;

	BOOL_Secondary_Fireballs_Launched = true;
	
	bm:trigger_projectile_launch("fireball_teutoburg", v(482.5, 47, -83.3), v(480, 44, -93));
	-- bm:callback(function() bm:trigger_projectile_launch("fireball_teutoburg", v(497.5, 47, -86.5), v(492, 44, -98)) end, 200);
	bm:callback(function() bm:trigger_projectile_launch("fireball_teutoburg", v(513, 48, -93), v(509, 45.5, -100)) end, 500);
	-- bm:callback(function() bm:trigger_projectile_launch("fireball_teutoburg", v(528, 47, -102.5), v(523, 44, -111)) end, 300);
	bm:callback(function() bm:trigger_projectile_launch("fireball_teutoburg", v(551, 46, -117), v(544.5, 44, -122)) end, 400);
end;



num_player_units = 0;
num_standing_player_units = 0;
num_player_units_S1 = 0;
num_player_units_S2 = 0;
num_player_units_S3 = 0;
num_player_units_M = 0;
monitor_output_string = "";
varus_zone = nil;
roman_breakout_threshold = 2;		-- number of Roman units (excl. Varus) that are allowed outside the designated playable area before the midpoint before a breakout triggers

function Monitor_Player_Positions()
		
	local varus_pos = SUnit_Rom_01.unit:position();
	
	local breakout = false;
	
	if not (Area_S1:is_in_area(varus_pos) or Area_S2:is_in_area(varus_pos) or Area_S3:is_in_area(varus_pos) or Area_M:is_in_area(varus_pos)) then
		bm:out("Varus is at " .. v_to_s(varus_pos) .. " and is outside the designated playable areas!");
		breakout = true;
	else
		num_player_units_S1 = Area_S1:standing_number_in_area(Units_Rom);
		num_player_units_S2 = Area_S2:standing_number_in_area(Units_Rom);
		num_player_units_S3 = Area_S3:standing_number_in_area(Units_Rom);
		num_player_units_M = Area_M:standing_number_in_area(Units_Rom);
		
		num_player_units = Units_Rom:count();
		num_standing_player_units = num_player_units - num_units_routing(Units_Rom);
		
		local new_output = "S1: " .. tostring(num_player_units_S1) .. " units | S2: " .. tostring(num_player_units_S2) .. " units | S3: " .. tostring(num_player_units_S3) .. " units | M: " .. tostring(num_player_units_M) .. " units | standing: " .. tostring(num_standing_player_units) .. " units";
		
		if new_output ~= monitor_output then
			monitor_output = new_output;
			bm:out("Position Update... " .. monitor_output); 
		end;
		
		if num_standing_player_units - roman_breakout_threshold > num_player_units_S1 + num_player_units_S2 + num_player_units_S3 + num_player_units_M then
			breakout = true;
		end;
	end;
	
	if breakout then
		-- we have a breakout!
		bm:out("We have a breakout! Checking this:-");
	
		for i = 1, Units_Rom:count() do			
			local unitname = "Units_Rom:item(" .. i .. ")";
			
			bm:out(unitname .. ":is_routing() is " .. tostring(Units_Rom:item(i):is_routing()) .. ", " .. unitname .. ":number_of_men_alive() is " .. tostring(Units_Rom:item(i):number_of_men_alive()) .. " and position is " .. v_to_s(Units_Rom:item(i):position()));
		end;
		
		Prepare_To_Assassinate_Varus();
		return;
	else
		-- cache where Varus is so we can work out later what zone he's just left
		if Area_S1:is_in_area(varus_pos) then
			varus_zone = Area_S1;
		elseif Area_S2:is_in_area(varus_pos) then
			varus_zone = Area_S2;
		elseif Area_S3:is_in_area(varus_pos) then
			varus_zone = Area_S3;
		elseif Area_M:is_in_area(varus_pos) then
			varus_zone = Area_M;
		end;
	end;
		
	bm:callback(function() Monitor_Player_Positions(true) end, 3300, "Player_Position_Monitor");
end;


function Prepare_To_Assassinate_Varus()
	bm:out("Prepare_To_Assassinate_Varus() called");
	
	-- work out where Varus was
	if varus_zone == Area_S1 then
		bm:out("\tVarus was in Area_S1");
		Teleport_Varus_Assassins_Into_Place(Ger_Teleport_Assassins, S1_Assassin_Positions);
	elseif varus_zone == Area_S2 then
		bm:out("\tVarus was in Area_S2");
		Teleport_Varus_Assassins_Into_Place(Ger_Teleport_Assassins, S2_Assassin_Positions);
	elseif varus_zone == Area_S3 then
		bm:out("\tVarus was in Area_S3");
		Teleport_Varus_Assassins_Into_Place(Ger_Teleport_Assassins, S3_Assassin_Positions);
	elseif varus_zone == Area_M then
		bm:out("\tVarus was in Area_M");
		Teleport_Varus_Assassins_Into_Place(Ger_Teleport_Assassins, M_Assassin_Positions);
	else
		bm:out("\tCan't work out where Varus was :? Killing him immediately");
		Units_Rom:kill_commander();
		return;
	end;
		
	-- watch for varus' unit taking casualties, and kill him when they do
	cache_health(SUnit_Rom_01);
	
	bm:watch(function() return has_taken_casualties(SUnit_Rom_01) end, 0, function() Units_Rom:kill_commander() end, "Assassinate_Varus");
	
	-- failsafe
	bm:callback(
		function()
			bm:out("Killing Varus outright as he doesn't seem to have died to missile fire");
			bm:remove_process("Assassinate_Varus");
			Units_Rom:kill_commander() 
		end, 
		20000, 
		"Assassinate_Varus"
	);
end;


function Teleport_Varus_Assassins_Into_Place(assassins, positions)
	for i = 1, #assassins do
		local curr_assassin = assassins[i];
		local curr_position = positions[i];
		
		bm:out("\t\tTeleporting Varus assassin " .. curr_assassin.name .. " to " .. v_to_s(curr_position.pos) .. ", bearing " .. tostring(curr_position.bearing) .. ", width " .. tostring(curr_position.width));
		curr_assassin.uc:change_enabled(true);
		curr_assassin.uc:set_invisible_to_all(false);
		curr_assassin.uc:teleport_to_location(curr_position.pos, curr_position.bearing, curr_position.width);
		curr_assassin.uc:attack_unit(SUnit_Rom_01.unit, true, true);
	end;
end;











function Start_Initial_Attack()
	bm:callback(function() Start_S1_Attack() end, 25000, "Initial_Attack");
	
	bm:callback(function() Start_S2_Attack() end, 5000, "Initial_Attack");
	
	bm:callback(function() Start_S3_Attack("standard timeout") end, 5000, "Initial_Attack");
	
	Monitor_Player_Positions();
	
	bm:watch(function() return num_player_units_M > 0 end, 0, function() Start_Mid_Attack() end);
end;


POS_Ger_S1_03 = v(675.68, -271.97);
POS_Ger_S1_04 = v(681.18, -318.85);


function Start_S1_Attack()
	--[[
	unit_rout_on_casualties(SUnit_Ger_S1_01, 0.4);
	unit_rout_on_casualties(SUnit_Ger_S1_02, 0.4);
	unit_rout_on_casualties(SUnit_Ger_S1_03, 0.4);
	unit_rout_on_casualties(SUnit_Ger_S1_04, 0.4);
	unit_rout_on_casualties(SUnit_Ger_S1_05, 0.4);
	unit_rout_on_casualties(SUnit_Ger_S1_06, 0.4);
	unit_rout_on_casualties(SUnit_Ger_S1_07, 0.4);
	unit_rout_on_casualties(SUnit_Ger_S1_08, 0.4);
	]]

	Show_Units(SUnit_Ger_S1_01.uc);
	Show_Units(SUnit_Ger_S1_02.uc);
	Show_Units(SUnit_Ger_S1_03.uc);
	
	Train_On_Closest_Enemy(SUnit_Ger_S1_01, Units_Rom, Units_Rom, false, 150, 60000);
	Train_On_Closest_Enemy(SUnit_Ger_S1_02, Units_Rom, Units_Rom, false, 150, 60000);
	Train_On_Closest_Enemy(SUnit_Ger_S1_03, Units_Rom, Units_Rom, false, 150, 60000);
	
	play_sound(SUnit_Ger_S1_02.unit:position(), SFX_TF_Group_Response_L);
	
	bm:callback(
		function()
			Show_Units(SUnit_Ger_S1_04.uc);
			
			SUnit_Ger_S1_04.uc:goto_location_angle_width(POS_Ger_S1_03, r_to_d(-1.95), 42.8, true);
			play_sound(SUnit_Ger_S1_04.unit:position(), SFX_TF_Group_Response_S);
			
			bm:watch(
				function() return SUnit_Ger_S1_04.unit:position():distance_xz(POS_Ger_S1_03) < 10 end,
				0,
				function() Train_On_Closest_Enemy(SUnit_Ger_S1_04, Units_Rom, false, 150, 60000) end
			)
		end,
		5000
	);
				
	bm:callback(
		function()
			Show_Units(SUnit_Ger_S1_05.uc);
	
			SUnit_Ger_S1_05.uc:goto_location_angle_width(POS_Ger_S1_04, r_to_d(-1.45), 46.2, true);
			play_sound(SUnit_Ger_S1_05.unit:position(), SFX_TF_Group_Response_S);
			
			bm:watch(
				function() return SUnit_Ger_S1_05.unit:position():distance_xz(POS_Ger_S1_04) < 10 end,
				0,
				function() Train_On_Closest_Enemy(SUnit_Ger_S1_05, Units_Rom, false, 250, 60000) end
			)
		end,
		10000
	);
	
	-- Roman response sound
	-- bm:callback(function() SUnit_Rom_10.uc:trigger_sound_vo("ambushed") end, 2000);
	
	bm:callback(function() Show_Units(SUnit_Ger_S1_06.uc); play_sound(SUnit_Ger_S1_06.unit:position(), SFX_TF_Group_Response_S); Train_On_Closest_Enemy(SUnit_Ger_S1_06, Units_Rom, true) end, 3000);
	bm:callback(function() Show_Units(SUnit_Ger_S1_07.uc); play_sound(SUnit_Ger_S1_07.unit:position(), SFX_TF_Group_Response_M); Train_On_Closest_Enemy(SUnit_Ger_S1_07, Units_Rom, false, 200, 60000) end, 7000);
	bm:callback(function() Show_Units(SUnit_Ger_S1_08.uc); play_sound(SUnit_Ger_S1_08.unit:position(), SFX_TF_Group_Response_S); Train_On_Closest_Enemy(SUnit_Ger_S1_08, Units_Rom, false, 200, 60000) end, 9000);
	bm:callback(function() Show_Units(SUnit_Ger_S1_09.uc); play_sound(SUnit_Ger_S1_06.unit:position(), SFX_TF_Group_Response_M); Train_On_Closest_Enemy(SUnit_Ger_S1_09, Units_Rom, true) end, 8000);
	bm:callback(function() Show_Units(SUnit_Ger_S1_10.uc); play_sound(SUnit_Ger_S1_10.unit:position(), SFX_TF_Group_Response_M); Train_On_Closest_Enemy(SUnit_Ger_S1_10, Units_Rom, false, 200, 60000) end, 12000);
	bm:callback(function() Show_Units(SUnit_Ger_S1_11.uc); Train_On_Closest_Enemy(SUnit_Ger_S1_11, Units_Rom, false, 200, 60000) end, 13000);
end;


function Retreat_S1_Attack()
	bm:out("Retreat_S1_Attack() called");
	
	Stop_Train(SUnit_Ger_S1_01);
	Stop_Train(SUnit_Ger_S1_02);
	Stop_Train(SUnit_Ger_S1_03);
	Stop_Train(SUnit_Ger_S1_04);
	Stop_Train(SUnit_Ger_S1_05);
	Stop_Train(SUnit_Ger_S1_06);
	Stop_Train(SUnit_Ger_S1_07);
	Stop_Train(SUnit_Ger_S1_08);
	Stop_Train(SUnit_Ger_S1_09);
	Stop_Train(SUnit_Ger_S1_10);
	
	PM_Ger_S1_01_Exit:start();
	PM_Ger_S1_02_Exit:start();
	PM_Ger_S1_03_Exit:start();
	PM_Ger_S1_04_Exit:start();
	PM_Ger_S1_05_Exit:start();
	PM_Ger_S1_06_Exit:start();
	PM_Ger_S1_07_Exit:start();
	PM_Ger_S1_08_Exit:start();
	PM_Ger_S1_09_Exit:start();
	PM_Ger_S1_10_Exit:start();
	PM_Ger_S1_11_Exit:start();
end;


BOOL_S2_Attack_Started = false;

POS_Ger_S2_01 = v(556, -181);
POS_Ger_S2_02 = v(512, -157);

function Start_S2_Attack()
	bm:out("Starting S2 boulders");
	
	if BOOL_S2_Attack_Started then
		return false;
	end;
	
	BOOL_S2_Attack_Started = true;

	unit_rout_on_casualties(SUnit_Ger_S2_01, 0.5);
	unit_rout_on_casualties(SUnit_Ger_S2_02, 0.5);
	unit_rout_on_casualties(SUnit_Ger_S2_03, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S2_04, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S2_05, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S2_06, 0.75);
	
	-- trigger push-forward advisor
	bm:watch(
		function() return is_routing_or_dead(SUnit_Ger_S2_01.unit) or 
			is_routing_or_dead(SUnit_Ger_S2_02.unit) or 
			is_routing_or_dead(SUnit_Ger_S3_01.unit) or 
			is_routing_or_dead(SUnit_Ger_S3_02.unit) or
			is_routing_or_dead(SUnit_Ger_S3_03.unit) or
			is_routing_or_dead(SUnit_Ger_S3_04.unit) or
			is_routing_or_dead(SUnit_Ger_S3_05.unit)
		end,
		0,
		function()
			bm:callback(
				function() 
					if not BOOL_Dont_Play_Early_Advice and not BOOL_Battle_Is_Ending then
						bm:queue_advisor("Rom.HB.TF_Gameplay_02", 10000);
						bm:callback(function() bm:stop_advisor_queue() end, 12000);
					end;
				end,
				10000
			);
		end
	);
	
	-- units on brow of hill respond to attacks
	PM_Ger_S2_03_Start:start();
	PM_Ger_S2_04_Start:start();
	PM_Ger_S2_05_Start:start();
	PM_Ger_S2_06_Start:start();
	
	-- send initial units in to attack
	Show_Units(SUnit_Ger_S2_01.uc);
	play_sound(SUnit_Ger_S2_01.unit:position(), SFX_TF_Group_Response_M);
	SUnit_Ger_S2_01.uc:goto_location_angle_width(POS_Ger_S2_01, r_to_d(-2.21), 35, true);
	bm:watch(
		function() return SUnit_Ger_S2_01.unit:position():distance_xz(POS_Ger_S2_01) < 10 end,
		0,
		function() Train_On_Closest_Enemy(SUnit_Ger_S2_01, Units_Rom, false, 150, 60000) end
	);

	Show_Units(SUnit_Ger_S2_02.uc);
	bm:callback(function() SUnit_Ger_S2_02.uc:goto_location_angle_width(POS_Ger_S2_02, r_to_d(-2.6), 35, true) end, 5000);
	bm:watch(
		function() return SUnit_Ger_S2_02.unit:position():distance_xz(POS_Ger_S2_02) < 10 end,
		0,
		function() Train_On_Closest_Enemy(SUnit_Ger_S2_02, Units_Rom, true) end
	);
	
	-- when less than six standing units are in S1 and S2, start S2 second attack
	bm:watch(function() return num_player_units_S1 + num_player_units_S2 < 6 end, 15000, function() Start_S2_Second_Attack() end);
end;



BOOL_S2_Second_Attack_Started = false;

function Start_S2_Second_Attack()
	if BOOL_S2_Second_Attack_Started then
		return;
	end;
	
	BOOL_S2_Second_Attack_Started = true;

	bm:out("Starting S2 second attack");
	
	PM_Ger_S2_03:start();
	PM_Ger_S2_04:start();
	play_sound(SUnit_Ger_S2_03.unit:position(), SFX_TF_Group_Response_M);
	bm:callback(function() play_sound(SUnit_Ger_S2_05.unit:position(), SFX_TF_Group_Response_S); PM_Ger_S2_05:start() end, 20000);
	bm:callback(function() play_sound(SUnit_Ger_S2_06.unit:position(), SFX_TF_Group_Response_S); PM_Ger_S2_06:start() end, 30000);
	
	-- S3 second attack probably already happened by now but if not, fire it off
	Start_S3_Second_Attack();
end;


function Retreat_S2_Attack()
	bm:out("Retreat_S2_Attack() called");

	PM_Ger_S2_03:stop();
	PM_Ger_S2_04:stop();
	PM_Ger_S2_05:stop();
	PM_Ger_S2_06:stop();
	
	Stop_Train(SUnit_Ger_S2_03);
	Stop_Train(SUnit_Ger_S2_04);
	Stop_Train(SUnit_Ger_S2_05);
	Stop_Train(SUnit_Ger_S2_06);

	PM_Ger_S2_01_Exit:start();
	PM_Ger_S2_02_Exit:start();
	PM_Ger_S2_03_Exit:start();
	PM_Ger_S2_04_Exit:start();
	PM_Ger_S2_05_Exit:start();
	PM_Ger_S2_06_Exit:start();
end;


POS_Ger_S3_01 = v(293.96, -43.93);
POS_Ger_S3_02 = v(283.38, -58.5);

BOOL_S3_Attack_Started = false;

function Start_S3_Attack(reason)
	if BOOL_S3_Attack_Started then
		return;
	end;
	
	bm:out("Starting S3 Attack, reason is " .. tostring(reason));
	
	BOOL_S3_Attack_Started = true;	

	unit_rout_on_casualties(SUnit_Ger_S3_01, 0.55);
	unit_rout_on_casualties(SUnit_Ger_S3_02, 0.55);
	unit_rout_on_casualties(SUnit_Ger_S3_03, 0.55);
	unit_rout_on_casualties(SUnit_Ger_S3_04, 0.55);
	unit_rout_on_casualties(SUnit_Ger_S3_05, 0.8);
	unit_rout_on_casualties(SUnit_Ger_S3_16, 0.85);
	unit_rout_on_casualties(SUnit_Ger_S3_17, 0.85);
	unit_rout_on_casualties(SUnit_Ger_S3_18, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_19, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_07, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_08, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_25, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_26, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_27, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_11, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_12, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_13, 0.75);
	unit_rout_on_casualties(SUnit_Ger_S3_14, 0.75);

	-- Front attack #1
	Show_Units(SUnit_Ger_S3_01.uc);	
	play_sound(SUnit_Ger_S3_01.unit:position(), SFX_TF_Group_Response_S);
	SUnit_Ger_S3_01.uc:goto_location_angle_width(POS_Ger_S3_01, r_to_d(2.2), 16, true);
	bm:watch(
		function() return SUnit_Ger_S3_01.unit:position():distance_xz(POS_Ger_S3_01) < 10 end,
		5000,
		function() Train_On_Closest_Enemy(SUnit_Ger_S3_01, Units_Rom, true) end
	);
	
	-- Front attack #2
	Show_Units(SUnit_Ger_S3_02.uc);	
	play_sound(SUnit_Ger_S3_01.unit:position(), SFX_TF_Group_Response_M);
	SUnit_Ger_S3_02.uc:goto_location_angle_width(POS_Ger_S3_02, r_to_d(2.2), 16, true);
	bm:watch(
		function() return SUnit_Ger_S3_02.unit:position():distance_xz(POS_Ger_S3_02) < 10 end,
		5000,
		function() Train_On_Closest_Enemy(SUnit_Ger_S3_02, Units_Rom, true) end
	);
	
	-- Side attack
	bm:callback(
		function() 
			Show_Units(SUnit_Ger_S3_03.uc); 
			Show_Units(SUnit_Ger_S3_04.uc); 
			Show_Units(SUnit_Ger_S3_05.uc);
		end, 
		5000
	);
	
	bm:callback(
		function()
			play_sound(SUnit_Ger_S3_03.unit:position(), SFX_TF_Group_Response_M);
			play_sound(SUnit_Ger_S3_04.unit:position(), SFX_TF_Group_Response_M);
			Train_On_Closest_Enemy(SUnit_Ger_S3_03, Units_Rom, true);
			Train_On_Closest_Enemy(SUnit_Ger_S3_04, Units_Rom, true);
			
			PM_Ger_S3_05:start();
			play_sound(SUnit_Ger_S3_05.unit:position(), SFX_TF_Group_Response_M);
		end, 
		8000
	);

	-- Blockage to Mid section
	bm:callback(
		function()
			Show_Units(SUnit_Ger_S3_16.uc);
			Show_Units(SUnit_Ger_S3_17.uc);
			play_sound(SUnit_Ger_S3_16.unit:position(), SFX_TF_Group_Response_M);
			PM_Ger_S3_16:start();
			PM_Ger_S3_17:start();
			bm:watch(function() return is_routing_or_dead(SUnit_Ger_S3_16.unit) and is_routing_or_dead(SUnit_Ger_S3_17.unit) end, 5000, function() Prep_Mid_Attack() end);
		end,
		15000
	);
	
	bm:callback(function() Show_Units(SUnit_Ger_S3_07.uc); SUnit_Ger_S3_07.uc:goto_location(v(338, -154), true) end, 10000);
	bm:callback(function() Show_Units(SUnit_Ger_S3_08.uc); SUnit_Ger_S3_08.uc:goto_location(v(285, -93), true) end, 12000);
	
	-- Roman response sounds
	-- bm:callback(function() SUnit_Rom_01.uc:trigger_sound_vo("ambushed") end, 2000);
	-- bm:callback(function() SUnit_Rom_03.uc:trigger_sound_vo("ambushed") end, 3000);
	
	-- when the initial unit the player's cavalry attacks routs, tip some more units in
	bm:watch(
		function() 
			return is_routing_or_dead(SUnit_Ger_S3_01.unit) or
				is_routing_or_dead(SUnit_Ger_S3_02.unit) or
				is_routing_or_dead(SUnit_Ger_S3_03.unit) or
				is_routing_or_dead(SUnit_Ger_S3_04.unit) or
				is_routing_or_dead(SUnit_Ger_S3_05.unit)
		end, 
		15000, 
		function() 
			Start_S3_Second_Attack() 
		end
	);
end;


BOOL_S3_To_Mid_Ambush_Revealed = false;

function Reveal_S3_To_Mid_Ambush()
	if BOOL_S3_To_Mid_Ambush_Revealed then
		return;
	end;

	BOOL_S3_To_Mid_Ambush_Revealed = true;

	bm:out("Reveal_S3_To_Mid_Ambush() called");

	Show_Units(SUnit_Ger_S3_18.uc);
	play_sound(SUnit_Ger_S3_18.unit:position(), SFX_TF_Group_Response_S);
	
	PM_Ger_S3_18:start();
	
	bm:callback(
		function()
			Show_Units(SUnit_Ger_S3_19.uc);
			PM_Ger_S3_19:start();
		end,
		30000
	);	
end;




POS_S3_East_A = v(300, -185);
POS_S3_East_B = v(360, -75);

BOOL_S3_Second_Attack_Started = false;

function Start_S3_Second_Attack()
	if BOOL_S3_Second_Attack_Started then
		return;
	end;
	
	BOOL_S3_Second_Attack_Started = true;
	
	bm:out("Starting S3 second attack");
	
	Show_Units(SUnit_Ger_S3_25.uc);
	play_sound(SUnit_Ger_S3_25.unit:position(), SFX_TF_Group_Response_S);
	PM_Ger_S3_25:start();
	
	bm:callback(
		function()
			Show_Units(SUnit_Ger_S3_26.uc);
			play_sound(SUnit_Ger_S3_26.unit:position(), SFX_TF_Group_Response_S);
			PM_Ger_S3_26:start();
		end,
		5000
	);
	
	bm:callback(
		function()
			Show_Units(SUnit_Ger_S3_27.uc);
			play_sound(SUnit_Ger_S3_27.unit:position(), SFX_TF_Group_Response_M);
			PM_Ger_S3_27:start();
		end,
		30000
	);
	
	bm:callback(
		function()
			Show_Units(SUnit_Ger_S3_28.uc);
			play_sound(SUnit_Ger_S3_28.unit:position(), SFX_TF_Group_Response_M);
			PM_Ger_S3_28:start();
		end,
		40000
	);
		
	bm:watch(function() return not has_crossed_line(Units_Rom, POS_S3_East_A, POS_S3_East_B, true) end, 45000, function() Start_S3_Third_Attack() end);
end;

POS_S3_Entering_Mid_Section_A = v(175, 35);
POS_S3_Entering_Mid_Section_B = v(160, -50);

BOOL_S3_Third_Attack_Started = false;

function Start_S3_Third_Attack()
	if BOOL_S3_Third_Attack_Started then
		return;
	end;
	
	BOOL_S3_Third_Attack_Started = true;
	
	bm:out("Starting S3 third attack");
		
	Train_On_Closest_Enemy(SUnit_Ger_S3_07, Units_Rom, false, 250, 90000);
	Train_On_Closest_Enemy(SUnit_Ger_S3_08, Units_Rom, false, 250, 90000);
	Train_On_Closest_Enemy(SUnit_Ger_S3_25, Units_Rom, false, 250, 90000);
	Train_On_Closest_Enemy(SUnit_Ger_S3_27, Units_Rom, false, 250, 90000);
		
	Show_Units(SUnit_Ger_S3_11.uc);
	Show_Units(SUnit_Ger_S3_12.uc);
	Show_Units(SUnit_Ger_S3_13.uc);
	Show_Units(SUnit_Ger_S3_14.uc);
	Train_On_Closest_Enemy(SUnit_Ger_S3_11, Units_Rom, false, 300, 180000, 0, function() return has_crossed_line(SUnit_Ger_S3_11.unit, POS_S3_Entering_Mid_Section_A, POS_S3_Entering_Mid_Section_B) end, function() PM_Ger_S3_11:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_S3_12, Units_Rom, false, 300, 180000, 0, function() return has_crossed_line(SUnit_Ger_S3_12.unit, POS_S3_Entering_Mid_Section_A, POS_S3_Entering_Mid_Section_B) end, function() PM_Ger_S3_12:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_S3_13, Units_Rom, false, 300, 180000, 0, function() return has_crossed_line(SUnit_Ger_S3_13.unit, POS_S3_Entering_Mid_Section_A, POS_S3_Entering_Mid_Section_B) end, function() PM_Ger_S3_13:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_S3_14, Units_Rom, false, 300, 180000, 0, function() return has_crossed_line(SUnit_Ger_S3_14.unit, POS_S3_Entering_Mid_Section_A, POS_S3_Entering_Mid_Section_B) end, function() PM_Ger_S3_14:start() end);
	
	-- sounds
	play_sound(SUnit_Ger_S3_11.unit:position(), SFX_TF_Group_Response_S);
	bm:callback(function() play_sound(SUnit_Ger_S3_12.unit:position(), SFX_TF_Group_Response_M) end, 1000);
	bm:callback(function() play_sound(SUnit_Ger_S3_13.unit:position(), SFX_TF_Group_Response_L) end, 1800);
end;


function Retreat_S3_Attack()
	bm:out("Retreat_S3_Attack() called");
	
	Stop_Train(SUnit_Ger_S3_18);
	Stop_Train(SUnit_Ger_S3_19);
	Stop_Train(SUnit_Ger_S3_25);
	Stop_Train(SUnit_Ger_S3_26);
	Stop_Train(SUnit_Ger_S3_27);
	Stop_Train(SUnit_Ger_S3_28);
		
	PM_Ger_S3_18_Exit:start();
	PM_Ger_S3_19_To_Cliff:start();
	PM_Ger_S3_25_Exit:start();
	PM_Ger_S3_26_To_Cliff:start();
	PM_Ger_S3_27_Exit:start();
	PM_Ger_S3_28_To_Cliff:start();
end;



BOOL_Mid_Attack_Prepped = false;

function Prep_Mid_Attack()
	bm:out("Prepping Mid Attack");
		
	BOOL_Mid_Attack_Prepped = true;
	
	-- ambient barbarian taunts
	Start_Ambient_Taunts(Taunts_M_Mid, SFX_TF_Group_Taunt_Mid);
	
	-- set the Germans to rout if this is not a short battle
	if not BOOL_Short_Battle then		
		unit_rout_on_casualties(SUnit_Ger_M1_04, 0.9);
		unit_rout_on_casualties(SUnit_Ger_M1_05, 0.9);
		unit_rout_on_casualties(SUnit_Ger_M1_06, 0.9);
		unit_rout_on_casualties(SUnit_Ger_M1_07, 0.9);
	
		unit_rout_on_casualties(SUnit_Ger_M2_01, 0.9);
		unit_rout_on_casualties(SUnit_Ger_M2_02, 0.9);
		unit_rout_on_casualties(SUnit_Ger_M2_03, 0.9);
		unit_rout_on_casualties(SUnit_Ger_M2_04, 0.9);
		unit_rout_on_casualties(SUnit_Ger_M2_05, 0.8);
	
		unit_rout_on_casualties(SUnit_Ger_M3_01, 0.85);
		unit_rout_on_casualties(SUnit_Ger_M3_02, 0.85);
		unit_rout_on_casualties(SUnit_Ger_M3_03, 0.85);
		unit_rout_on_casualties(SUnit_Ger_M3_04, 0.85);
	end;
	
	-- unit crossing marsh
	Show_Units(SUnit_Ger_M2_05.uc);
	PM_Ger_M2_05:start();
	
	-- garrisoned units
	Show_Units(SUnit_Ger_M3_01.uc);
	Show_Units(SUnit_Ger_M3_02.uc);	
	
	PM_Ger_M3_01:start();
	bm:callback(function() PM_Ger_M3_02:start() end, 5000);
	
	bm:watch(function() return standing_is_close_to_position(Units_Rom, SUnit_Ger_M2_05.unit:position(), 20) end, 0, function() Start_Mid_Attack() end)
end;


BOOL_Mid_Attack_Launched = false;
BOOL_M1_Ambush_Launched = false;

function Start_Mid_Attack()
	if BOOL_Mid_Attack_Launched then
		return;
	end;
	
	BOOL_Mid_Attack_Launched = true;

	bm:out("Starting Mid Attack");
	
	bm:out("For reference, SUnit_Ger_M2_05 is at " .. v_to_s(SUnit_Ger_M2_05.unit:position()) .. " and closest Rom unit is at " .. v_to_s(get_closest_standing_unit(Units_Rom, SUnit_Ger_M2_05.unit:position()):position()));
	
	-- retreating previous waves
	bm:callback(function() Retreat_S1_Attack() end, 20000);
	bm:callback(function() Retreat_S2_Attack() end, 35000);	
	
	-- unit on overhang
	bm:callback(
		function() 
			Show_Units(SUnit_Ger_M1_01.uc);
			unit_rout_on_casualties(SUnit_Ger_M1_01, 0.85);
			SUnit_Ger_M1_01.uc:goto_location(v(6, -27), true)
			bm:watch(
				function() 
					return is_close_to_position(Units_Rom, SUnit_Ger_M1_01.unit:position(), 30) 
				end, 
				2000, 
				function()
					BOOL_M1_Ambush_Launched = true;
					
					Show_Units(SUnit_Ger_M1_02.uc);
					--Show_Units(SUnit_Ger_M1_03.uc);
										
					Train_On_Closest_Enemy(SUnit_Ger_M1_02, Units_Rom, true);
					--Train_On_Closest_Enemy(SUnit_Ger_M1_03, Units_Rom, true);
					
					play_sound(SUnit_Ger_M1_02.unit:position(), SFX_TF_Group_Response_L);
				end
			);
		end, 
		100
	);
	
	-- wardogs
	SUnit_Ger_M2_01.uc:melee(true);
	SUnit_Ger_M2_02.uc:melee(true);
	SUnit_Ger_M2_03.uc:melee(true);
	SUnit_Ger_M2_04.uc:melee(true);
	
	bm:callback(
		function()
			Show_Units(SUnit_Ger_M2_01.uc);
			Show_Units(SUnit_Ger_M2_02.uc);
			PM_Ger_M2_01:start();
			PM_Ger_M2_02:start();
			
			-- sounds
			bm:callback(function() play_sound(SUnit_Ger_M1_02.unit:position(), SFX_TF_Group_Response_L) end, 1000);
		end,
		5000
	);
	
	bm:callback(function() Start_M2_Second_Attack() end, 25000);
	
	-- attack through the trees
	Show_Units(SUnit_Ger_M1_04.uc);
	Show_Units(SUnit_Ger_M1_05.uc);	
	PM_Ger_M1_04:start();
	PM_Ger_M1_05:start();
	
	-- unit on top of cliff
	Show_Units(SUnit_Ger_M1_08.uc);
	
	-- sounds
	play_sound(SUnit_Ger_M1_04.unit:position(), SFX_TF_Group_Response_L);
	
	-- watch player's unit leaving S3 (to retreat attackers there)
	bm:watch(function() return num_player_units_S1 + num_player_units_S2 + num_player_units_S3 == 0 end, 0, function() Retreat_S3_Attack() end);
end;


function Start_M1_Second_Attack()
	bm:out("Starting M1 second attack");
	
	-- additional side attack
	Show_Units(SUnit_Ger_M1_06.uc);
	Show_Units(SUnit_Ger_M1_07.uc);
	PM_Ger_M1_06:start();
	PM_Ger_M1_07:start();
	
	-- sounds
	play_sound(SUnit_Ger_M1_06.unit:position(), SFX_TF_Group_Response_L);
end;


function Start_M2_Second_Attack()
	bm:out("Starting M2 second attack");
	
	Show_Units(SUnit_Ger_M2_03.uc);
	Show_Units(SUnit_Ger_M2_04.uc);
	PM_Ger_M2_03:start();
	PM_Ger_M2_04:start();
	
	-- sounds
	bm:callback(function() play_sound(SUnit_Ger_M2_03.unit:position(), SFX_TF_Group_Response_M) end, 1000);
	bm:callback(function() play_sound(SUnit_Ger_M2_04.unit:position(), SFX_TF_Group_Response_M) end, 2000);
end;


function Start_M2_Third_Attack()
	bm:out("Starting M2 third attack");
	
	Show_Units(SUnit_Ger_M2_06.uc);
	PM_Ger_M2_06:start();
end;


BOOL_M3_Second_Attack_Started = false;

POS_Arminius_Appearance_A = v(0, 150);
POS_Arminius_Appearance_B = v(-30, 110);

function Start_M3_Second_Attack()
	bm:out("Starting M3 second attack");
	
	BOOL_M3_Second_Attack_Started = true;
		
	Show_Units(SUnit_Ger_M3_03.uc);
	Show_Units(SUnit_Ger_M3_04.uc);
	
	Train_On_Closest_Enemy(SUnit_Ger_M3_03, Units_Rom, true);
	Train_On_Closest_Enemy(SUnit_Ger_M3_04, Units_Rom, true);
	
	-- sounds
	bm:callback(function() play_sound(SUnit_Ger_M3_03.unit:position(), SFX_TF_Group_Response_S) end, 1000);
	bm:callback(function() play_sound(SUnit_Ger_M3_04.unit:position(), SFX_TF_Group_Response_S) end, 1500);
	
	bm:watch(
		function() 
			return 
				is_routing_or_dead(SUnit_Ger_M3_01.unit) and 
				is_routing_or_dead(SUnit_Ger_M3_02.unit) and 
				is_routing_or_dead(SUnit_Ger_M3_03.unit) and 
				is_routing_or_dead(SUnit_Ger_M3_04.unit)
				--and has_crossed_line(SUnit_Rom_01.unit:position(), POS_Arminius_Appearance_A, POS_Arminius_Appearance_B)
		end, 
		0, 
		function() Prepare_To_Start_Arm_Appearance() end
	);
end;


function Prepare_To_Start_Arm_Appearance()
	bm:out("Preparing to start Arminius Appearance");
	
	BOOL_Dont_Play_Early_Advice = true;

	local delay_amount = 5000;
	
	for i = 1, #Ger_Starting_Army do
		local current_sunit = Ger_Starting_Army[i];
		
		if is_close_to_position(Units_Rom, current_sunit.unit:position(), 40, true, true) then
			bm:out("\t\t" .. current_sunit.name .. " is close to the Roman army, routing/killing it");
			
			if BOOL_Demo_Script_Loaded then
				TF_unit_max_casualties(current_sunit, 0);
			end;
				
			current_sunit.uc:morale_behavior_rout();
			bm:callback(function() kill_over_time(current_sunit, 2) end, 5000);
			
			delay_amount = 10000;
		end;
	end;
	
	bm:out("\t...waiting " .. tostring(delay_amount) .. "ms for Arminius cutscene");
		
	bm:callback(function() Fade_Into_Arm_Appearance() end, delay_amount);	
end;



BOOL_Arminius_Appearance_Started = false;

function Fade_Into_Arm_Appearance()
	bm:out("Starting Arminius Appearance!");
	
	bm:remove_process("Player_Position_Monitor");
	bm:remove_process("Initial_Attack");
	
	bm:remove_ping_icon(-60, 30, 175);
	
	cam:fade(true, 2);
	
	BOOL_Arminius_Appearance_Started = true;
	
	bm:remove_process("Varus_Death_Watch");
	
	bm:callback(function() Start_Arm_Appearance() end, 2000);
end;

function Start_Arm_Appearance()
	-- really ugly
	Rom_Sunits[1] = SUnit_Rom_Var;
			
	-- show new Varus
	Show_Units(SUnit_Rom_Var.uc);
			
	-- match new Varus unit to old
	kill_unit_proportion(SUnit_Rom_Var.unit, (1 - unit_proportion_alive(SUnit_Rom_01.unit)));
			
	-- get rid of old Varus
	SUnit_Rom_01.uc:teleport_to_location(SUnit_Rom_Var.start_position, SUnit_Rom_Var.start_bearing, SUnit_Rom_Var.start_width);
	Hide_Units(SUnit_Rom_01.uc);
		
	SUnit_Rom_Var.uc:teleport_to_location(v(-200, 200), 0, 25);			
			
	-- teleport Roman army into cutscene position
	bm:callback(
		function() 
			Assign_Rom_Blockade_Cutscene();
			Teleport_Rom_Army_Blockade_Cutscene_Start();
		end,
		200
	);
	
	-- Advance the defending Germans
	bm:callback(function() Advance_Blockade() end, 500);
			
	-- reset fatigue levels
	for i = 1, #Rom_Sunits do
		Rom_Sunits[i].uc:change_fatigue_amount(0.2);
	end;
						
	Disappear_Ger_Starting_Army();
				
	stop_sound(SFX_TF_Group_Taunt_Mid);
	stop_sound(SFX_TF_Group_Taunt_Far);
	stop_sound(SFX_TF_Dog_Taunt);
	
	remove_objective("Rom.HB.TF.Objective_03");
			
	bm:callback(function() Play_Cutscene_Mid() end, 2000);
end;




POS_Ger_Starting_Army_Disposal = v(850, -80);

function Disappear_Ger_Starting_Army()
	for i = 1, #Ger_Starting_Army do
		local current_sunit = Ger_Starting_Army[i];
	
		current_sunit.uc:morale_behavior_fearless();
		
		bm:callback(function() current_sunit.uc:teleport_to_location(POS_Ger_Starting_Army_Disposal, 0, 20) end, 100);
		bm:callback(function() current_sunit.uc:kill() end, 200);
	end;
end;


function Advance_Arminius()
	Show_Units(SUnit_Ger_AR_01.uc);
	Show_Units(SUnit_Ger_AR_02.uc);
	Show_Units(SUnit_Ger_AR_03.uc);
	Show_Units(SUnit_Ger_AR_04.uc);
	Show_Units(SUnit_Ger_AR_05.uc);
	
	SUnit_Ger_AR_01.uc:set_always_visible_to_all(true);
	SUnit_Ger_AR_02.uc:set_always_visible_to_all(true);
	SUnit_Ger_AR_03.uc:set_always_visible_to_all(true);
	SUnit_Ger_AR_04.uc:set_always_visible_to_all(true);
	SUnit_Ger_AR_05.uc:set_always_visible_to_all(true);
					
	SUnit_Ger_AR_01.uc:goto_location(POS_Ger_AR_01_Emerge_From_Forest);				
	bm:callback(function() SUnit_Ger_AR_02.uc:goto_location(POS_Ger_AR_02_Emerge_From_Forest) end, 400);
	bm:callback(function() SUnit_Ger_AR_03.uc:goto_location(POS_Ger_AR_03_Emerge_From_Forest) end, 1000);	
	bm:callback(function() SUnit_Ger_AR_04.uc:goto_location(POS_Ger_AR_04_Emerge_From_Forest) end, 1500);	
	bm:callback(function() SUnit_Ger_AR_05.uc:goto_location(POS_Ger_AR_05_Emerge_From_Forest) end, 1500);
end;



