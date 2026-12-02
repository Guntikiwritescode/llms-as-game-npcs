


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
	bm:callback(function() Launch_Secondary_Fireballs() end, 1500);
	
	-- mid-cutscene position-marker
	bm:add_ping_icon(-24, 42, 151, 3, false);
	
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
	SUnit_Rom_07.uc:trigger_sound_vo("ambushed");
	bm:callback(function() SUnit_Rom_06.uc:trigger_sound_vo("under_attack_fireball") end, 2000);
	bm:callback(function() SUnit_Rom_07.uc:trigger_sound_vo("under_attack_fireball") end, 3000);
	
	stop_sound(SFX_TF_Group_Taunt_Mid);
	
	-- ambient barbarian taunts
	bm:out("SFX_TF_Group_Taunt_Mid is " .. tostring(SFX_TF_Group_Taunt_Mid));
	Start_Ambient_Taunts(Taunts_S_Mid, SFX_TF_Group_Taunt_Mid);
	bm:out("SFX_TF_Group_Taunt_Far is " .. tostring(SFX_TF_Group_Taunt_Far));
	Start_Ambient_Taunts(Taunts_S_Far, SFX_TF_Group_Taunt_Far);
	bm:out("SFX_TF_Dog_Taunt is " .. tostring(SFX_TF_Dog_Taunt));
	Start_Ambient_Taunts(Dogs_S_Far, SFX_TF_Dog_Taunt);
	
	-- ESC key listener
	bm:register_esc_key_callback("Fade_To_End", function() Fade_To_End() end)
		
	--bm:callback(function() Prepare_To_Start_Arm_Appearance() end, 8000);
	--bm:callback(function() Forest_Escaped() end, 8000);
end;

BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
					
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
							
			bm:end_battle();
		else
			bm:out("Player has won !");
			bm:end_battle();
		end;
	end;
end;


function Roman_Routing_Check()
	for i = 1, #Rom_Sunits do
		if not is_routing_or_dead(Rom_Sunits[i].unit) then
			return;
		end;
	end;
	
	-- all current Roman units are routing!
	bm:out("All Roman units are routing!");
	
	bm:remove_process("Roman_Routing_Check");
	
	bm:stop_advisor_queue();
	
	bm:callback(
		function()
			if BOOL_Blockade_Started then
				bm:queue_advisor("Rom.HB.TF_Battle_Lost_02", 8000);
			else
				bm:queue_advisor("Rom.HB.TF_Battle_Lost_01", 8000);
			end;
			bm:callback(function() bm:stop_advisor_queue() end, 8000);
		end,
		1000
	);
	
	bm:callback(
		function()
			bm:enable_cinematic_ui(true, true, false);
			bm:fade_volume(VOLUME_TYPE_MUSIC, 0, 3);
			bm:fade_volume(VOLUME_TYPE_SFX, 0, 3);
			bm:fade_volume(VOLUME_TYPE_ADVISOR, 0, 3);
			cam:fade(true, 3);
		end,
		8000
	);
	
	bm:callback(
		function()
			if BOOL_Blockade_Started then
				Play_Cutscene_Outro_No_Centurions();
			else
				Show_Outro_Logo();
			end;
		end,
		11000
	);
end;


function Kill_All_Romans()
	bm:out("Killing all Romans");
	Show_Units(UC_Rom_All);
	UC_Rom_All:kill();
	Hide_Units(UC_Rom_All);
end;

BOOL_Initial_Fireballs_Launched = false;

function Launch_Initial_Fireballs()
	BOOL_Initial_Fireballs_Launched = true;
	
	bm:trigger_projectile_launch("fireball", v(489.5, 47, -83.3), v(488, 44, -93));
	bm:callback(function() bm:trigger_projectile_launch("fireball", v(504.5, 47, -86.5), v(500, 44, -98)) end, 200);
	bm:callback(function() bm:trigger_projectile_launch("fireball", v(520, 48, -93), v(517, 45.5, -100)) end, 500);
	bm:callback(function() bm:trigger_projectile_launch("fireball", v(535, 47, -102.5), v(531, 44, -111)) end, 300);
	bm:callback(function() bm:trigger_projectile_launch("fireball", v(558, 46, -117), v(552.5, 44, -122)) end, 400);
end;

BOOL_Secondary_Fireballs_Launched = false;

function Launch_Secondary_Fireballs()
	BOOL_Secondary_Fireballs_Launched = true;
	
	bm:trigger_projectile_launch("fireball", v(482.5, 47, -83.3), v(480, 44, -93));
	bm:callback(function() bm:trigger_projectile_launch("fireball", v(497.5, 47, -86.5), v(492, 44, -98)) end, 200);
	bm:callback(function() bm:trigger_projectile_launch("fireball", v(513, 48, -93), v(509, 45.5, -100)) end, 500);
	bm:callback(function() bm:trigger_projectile_launch("fireball", v(528, 47, -102.5), v(523, 44, -111)) end, 300);
	bm:callback(function() bm:trigger_projectile_launch("fireball", v(551, 46, -117), v(544.5, 44, -122)) end, 400);
end;



num_player_units = 0;
num_standing_player_units = 0;
num_player_units_S1 = 0;
num_player_units_S2 = 0;
num_player_units_S3 = 0;
num_player_units_M = 0;
monitor_output_string = ""

function Monitor_Player_Positions()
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
	
	if num_standing_player_units > num_player_units_S1 + num_player_units_S2 + num_player_units_S3 + num_player_units_M then
		-- we have a breakout!
		bm:out("We have a breakout! Checking this:-");
	
		for i = 1, Units_Rom:count() do			
			local unitname = "Units_Rom:item(" .. i .. ")";
			
			bm:out(unitname .. ":is_routing() is " .. tostring(Units_Rom:item(i):is_routing()) .. ", " .. unitname .. ":number_of_men_alive() is " .. tostring(Units_Rom:item(i):number_of_men_alive()) .. " and position is " .. v_to_s(Units_Rom:item(i):position()));
		end;
	end;
	
	bm:callback(function() Monitor_Player_Positions(true) end, 3300, "Player_Position_Monitor");
end;


BOOL_Battle_Stopping = false;

-- ESC key pressed during combat, so fade to black!
function Fade_To_End()
	if BOOL_Battle_Stopping or Cutscene_Intro:is_any_cutscene_running() then
		return false;
	end;

	BOOL_Battle_Stopping = true;
	
	bm:unregister_esc_key_callback("Fade_To_End");
	bm:clear_watches_and_callbacks();	

	bm:out("ESC key has been pressed - stopping battle!");
	
	cam:fade(true, 2);
	UC_Rom_All:take_control();
	bm:fade_volume(VOLUME_TYPE_MUSIC, 0, 2);
	bm:fade_volume(VOLUME_TYPE_SFX, 0, 2);
	bm:fade_volume(VOLUME_TYPE_ADVISOR, 0, 2);
	
	bm:callback(
		function()
			--stop the German army
			UC_Rom_All:take_control();
			UC_Ger_01_All:take_control();
			UC_Ger_02_All:take_control();
			UC_Ger_03_All:take_control();
			
			bm:enable_cinematic_ui(true, true, false);
		end,
		2000
	);
	
	bm:callback(function() Show_Outro_Logo() end, 4000);
end;












function Start_Initial_Attack()
	bm:callback(function() Start_S1_Attack() end, 20000, "Initial_Attack");
	
	bm:callback(function() Start_S2_Attack() end, 5000, "Initial_Attack");
	
	bm:callback(function() Start_S3_Attack("standard timeout") end, 50000, "Initial_Attack");
	
	Monitor_Player_Positions();
	
	bm:watch(function() return num_player_units_M > 0 end, 0, function() Start_Mid_Attack() end);
end;


POS_Ger_S1_03 = v(675.68, -271.97);
POS_Ger_S1_04 = v(681.18, -318.85);


function Start_S1_Attack()
	unit_rout_on_casualties(SUnit_Ger_S1_01, 0.4);
	unit_rout_on_casualties(SUnit_Ger_S1_02, 0.4);
	unit_rout_on_casualties(SUnit_Ger_S1_03, 0.6);
	unit_rout_on_casualties(SUnit_Ger_S1_04, 0.6);
	unit_rout_on_casualties(SUnit_Ger_S1_05, 0.6);
	unit_rout_on_casualties(SUnit_Ger_S1_06, 0.6);
	unit_rout_on_casualties(SUnit_Ger_S1_07, 0.6);
	unit_rout_on_casualties(SUnit_Ger_S1_08, 0.6);

	Show_Units(SUnit_Ger_S1_01.uc);
	Show_Units(SUnit_Ger_S1_02.uc);
	Show_Units(SUnit_Ger_S1_03.uc);
	
	Train_On_Closest_Enemy(SUnit_Ger_S1_01, Units_Rom, true);
	Train_On_Closest_Enemy(SUnit_Ger_S1_02, Units_Rom, true);
	Train_On_Closest_Enemy(SUnit_Ger_S1_03, Units_Rom, true);
	
	play_sound(SUnit_Ger_S1_02.unit:position(), SFX_TF_Group_Response_L);
	
	bm:callback(
		function()
			Show_Units(SUnit_Ger_S1_04.uc);
			
			SUnit_Ger_S1_04.uc:goto_location_angle_width(POS_Ger_S1_03, r_to_d(-1.95), 42.8, true);
			play_sound(SUnit_Ger_S1_04.unit:position(), SFX_TF_Group_Response_S);
			
			bm:watch(
				function() return SUnit_Ger_S1_04.unit:position():distance_xz(POS_Ger_S1_03) < 10 end,
				0,
				function() Train_On_Closest_Enemy(SUnit_Ger_S1_04, Units_Rom, true) end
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
				function() Train_On_Closest_Enemy(SUnit_Ger_S1_05, Units_Rom, true) end
			)
		end,
		10000
	);
	
	-- Roman response sound
	bm:callback(function() SUnit_Rom_10.uc:trigger_sound_vo("ambushed") end, 2000);
	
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
		function() return is_routing_or_dead(SUnit_Ger_S2_01.unit) and is_routing_or_dead(SUnit_Ger_S2_02.unit) end,
		0,
		function()
			bm:callback(
				function() 
					if not BOOL_Dont_Play_Early_Advice then
						bm:queue_advisor("Rom.HB.TF_Gameplay_02", 10000);
						bm:callback(function() bm:stop_advisor_queue() end, 12000);
					end;
				end,
				10000
			);
		end
	);
	
	-- send initial units in to attack
	Show_Units(SUnit_Ger_S2_01.uc);
	play_sound(SUnit_Ger_S2_01.unit:position(), SFX_TF_Group_Response_M);
	SUnit_Ger_S2_01.uc:goto_location_angle_width(POS_Ger_S2_01, r_to_d(-2.21), 35, true);
	bm:watch(
		function() return SUnit_Ger_S2_01.unit:position():distance_xz(POS_Ger_S2_01) < 10 end,
		0,
		function() Train_On_Closest_Enemy(SUnit_Ger_S2_01, Units_Rom, true) end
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

	unit_rout_on_casualties(SUnit_Ger_S3_01, 0.45);
	unit_rout_on_casualties(SUnit_Ger_S3_02, 0.45);
	unit_rout_on_casualties(SUnit_Ger_S3_03, 0.45);
	unit_rout_on_casualties(SUnit_Ger_S3_04, 0.45);
	unit_rout_on_casualties(SUnit_Ger_S3_05, 0.75);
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
	bm:callback(function() SUnit_Rom_01.uc:trigger_sound_vo("ambushed") end, 2000);
	bm:callback(function() SUnit_Rom_03.uc:trigger_sound_vo("ambushed") end, 3000);
	
	-- when the initial unit the player's cavalry attacks routs, tip some more units in
	bm:watch(function() return is_routing_or_dead(SUnit_Ger_S3_05.unit) end, 5000, function() Start_S3_Second_Attack() end);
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
			TF_unit_max_casualties(current_sunit, 0);			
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
	
	bm:remove_ping_icon(-24, 42, 151);
	
	cam:fade(true, 2);
	
	BOOL_Arminius_Appearance_Started = true;
	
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
	Advance_Arminius();
			
	stop_sound(SFX_TF_Group_Taunt_Mid);
	stop_sound(SFX_TF_Group_Taunt_Far);
	stop_sound(SFX_TF_Dog_Taunt);
			
	Play_Cutscene_Mid();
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
					
	SUnit_Ger_AR_01.uc:goto_location(POS_Ger_AR_01_Emerge_From_Forest);				
	bm:callback(function() SUnit_Ger_AR_02.uc:goto_location(POS_Ger_AR_02_Emerge_From_Forest) end, 400);
	bm:callback(function() SUnit_Ger_AR_03.uc:goto_location(POS_Ger_AR_03_Emerge_From_Forest) end, 1000);	
	bm:callback(function() SUnit_Ger_AR_04.uc:goto_location(POS_Ger_AR_04_Emerge_From_Forest) end, 1500);	
	bm:callback(function() SUnit_Ger_AR_05.uc:goto_location(POS_Ger_AR_05_Emerge_From_Forest) end, 1500);
end;



