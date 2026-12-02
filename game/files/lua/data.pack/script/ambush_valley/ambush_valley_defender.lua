-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-- Battle of Ambush_Valley -- Elliott Lock
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

battle_name = "Ambush_Valley"
battle = empire_battle:new();

system.ClearRequiredFiles();

package.path = package.path .. ";data/Script/" .. battle_name .. "/?.lua"

require "Scripting_Library_Header";

bm = battle_manager:new(battle, true); --set to true to enable debug output

subtitles = battle:subtitles();
subtitles:set_alignment("mid_centre");
subtitles:begin("bottom_centre");
subtitles:clear();

bm:out("==============");
bm:out("==============");
bm:out("==============");
bm:out("Script started: Battle of " .. battle_name);
bm:out("==============");


-----------------------------------------------------------
-- Army Declarations
-----------------------------------------------------------
Alliances = battle:alliances();

Alliance_Chosokabe = Alliances:item(1);
Armies_Chosokabe = Alliance_Chosokabe:armies();
Army_Chosokabe = Armies_Chosokabe:item(1);
Units_Chosokabe = Army_Chosokabe:units();

Alliance_Hojo = Alliances:item(2);
Armies_Hojo = Alliance_Hojo:armies();
Army_Hojo = Armies_Hojo:item(1);
Units_Hojo = Army_Hojo:units();

-----------------------------------------------------------
-- Declare units and individual unitcontrollers
-----------------------------------------------------------

Attacker_01 = Units_Hojo:item(01);
Unitcontroller_Hojo_Inf_01 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_01:add_units(Attacker_01);

Attacker_02 = Units_Hojo:item(02);
Unitcontroller_Hojo_Inf_02 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_02:add_units(Attacker_02);

Attacker_03 = Units_Hojo:item(03);
Unitcontroller_Hojo_Inf_03 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_03:add_units(Attacker_03);

Attacker_04 = Units_Hojo:item(04);
Unitcontroller_Hojo_Inf_04 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_04:add_units(Attacker_04);

Attacker_05 = Units_Hojo:item(05);
Unitcontroller_Hojo_Inf_05 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_05:add_units(Attacker_05);

Attacker_06 = Units_Hojo:item(06);
Unitcontroller_Hojo_Inf_06 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_06:add_units(Attacker_06);

Attacker_07 = Units_Hojo:item(07);
Unitcontroller_Hojo_Inf_07 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_07:add_units(Attacker_07);

Attacker_08 = Units_Hojo:item(08);
Unitcontroller_Hojo_Inf_08 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_08:add_units(Attacker_08);

Attacker_09 = Units_Hojo:item(09);
Unitcontroller_Hojo_Inf_09 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_09:add_units(Attacker_09);

Attacker_10 = Units_Hojo:item(10);
Unitcontroller_Hojo_Inf_10 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_10:add_units(Attacker_10);

Attacker_11 = Units_Hojo:item(11);
Unitcontroller_Hojo_Inf_11 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_11:add_units(Attacker_11);

Attacker_12 = Units_Hojo:item(12);
Unitcontroller_Hojo_Inf_12 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_12:add_units(Attacker_12);

Attacker_13 = Units_Hojo:item(13);
Unitcontroller_Hojo_Inf_13 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_13:add_units(Attacker_13);

Attacker_14 = Units_Hojo:item(14);
Unitcontroller_Hojo_Inf_14 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_14:add_units(Attacker_14);

Attacker_15 = Units_Hojo:item(15);
Unitcontroller_Hojo_Inf_15 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_15:add_units(Attacker_15);

Attacker_16 = Units_Hojo:item(16);
Unitcontroller_Hojo_Inf_16 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_16:add_units(Attacker_16);

Attacker_17 = Units_Hojo:item(17);
Unitcontroller_Hojo_Inf_17 = Army_Hojo:create_unit_controller();
Unitcontroller_Hojo_Inf_17:add_units(Attacker_17);

Defender_01 = Units_Chosokabe:item(01);
Unitcontroller_Chosokabe_Inf_01 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_01:add_units(Defender_01);

Defender_02 = Units_Chosokabe:item(02);
Unitcontroller_Chosokabe_Inf_02 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_02:add_units(Defender_02);

Defender_03 = Units_Chosokabe:item(03);
Unitcontroller_Chosokabe_Inf_03 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_03:add_units(Defender_03);

Defender_04 = Units_Chosokabe:item(04);
Unitcontroller_Chosokabe_Inf_04 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_04:add_units(Defender_04);

Defender_05 = Units_Chosokabe:item(05);
Unitcontroller_Chosokabe_Inf_05 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_05:add_units(Defender_05);

Defender_06 = Units_Chosokabe:item(06);
Unitcontroller_Chosokabe_Inf_06 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_06:add_units(Defender_06);

Defender_07 = Units_Chosokabe:item(07);
Unitcontroller_Chosokabe_Inf_07 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_07:add_units(Defender_07);

Defender_08 = Units_Chosokabe:item(08);
Unitcontroller_Chosokabe_Inf_08 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_08:add_units(Defender_08);

Defender_09 = Units_Chosokabe:item(09);
Unitcontroller_Chosokabe_Inf_09 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_09:add_units(Defender_09);

Defender_10 = Units_Chosokabe:item(10);
Unitcontroller_Chosokabe_Inf_10 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_10:add_units(Defender_10);

Defender_11 = Units_Chosokabe:item(11);
Unitcontroller_Chosokabe_Inf_11 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_11:add_units(Defender_11);

Defender_12 = Units_Chosokabe:item(12);
Unitcontroller_Chosokabe_Inf_12 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_12:add_units(Defender_12);

Defender_13 = Units_Chosokabe:item(13);
Unitcontroller_Chosokabe_Inf_13 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_13:add_units(Defender_13);

Defender_14 = Units_Chosokabe:item(14);
Unitcontroller_Chosokabe_Inf_14 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_14:add_units(Defender_14);

Defender_15 = Units_Chosokabe:item(15);
Unitcontroller_Chosokabe_Inf_15 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_15:add_units(Defender_15);

Defender_16 = Units_Chosokabe:item(16);
Unitcontroller_Chosokabe_Inf_16 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_16:add_units(Defender_16);

Defender_17 = Units_Chosokabe:item(17);
Unitcontroller_Chosokabe_Inf_17 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_17:add_units(Defender_17);

Defender_18 = Units_Chosokabe:item(18);
Unitcontroller_Chosokabe_Inf_18 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_18:add_units(Defender_18);

Defender_19 = Units_Chosokabe:item(19);
Unitcontroller_Chosokabe_Inf_19 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_19:add_units(Defender_19);

Defender_20 = Units_Chosokabe:item(20);
Unitcontroller_Chosokabe_Inf_20 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_20:add_units(Defender_20);

Defender_21 = Units_Chosokabe:item(21);
Unitcontroller_Chosokabe_Inf_21 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_21:add_units(Defender_21);

Defender_22 = Units_Chosokabe:item(22);
Unitcontroller_Chosokabe_Inf_22 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_22:add_units(Defender_22);

Defender_23 = Units_Chosokabe:item(23);
Unitcontroller_Chosokabe_Inf_23 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_23:add_units(Defender_23);

Defender_24 = Units_Chosokabe:item(24);
Unitcontroller_Chosokabe_Inf_24 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_24:add_units(Defender_24);

Defender_25 = Units_Chosokabe:item(25);
Unitcontroller_Chosokabe_Inf_25 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_25:add_units(Defender_25);

Defender_26 = Units_Chosokabe:item(26);
Unitcontroller_Chosokabe_Inf_26 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_26:add_units(Defender_26);

Defender_27 = Units_Chosokabe:item(27);
Unitcontroller_Chosokabe_Inf_27 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_27:add_units(Defender_27);

Defender_28 = Units_Chosokabe:item(28);
Unitcontroller_Chosokabe_Inf_28 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_28:add_units(Defender_28);

Defender_29 = Units_Chosokabe:item(29);
Unitcontroller_Chosokabe_Inf_29 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_29:add_units(Defender_29);

Defender_30 = Units_Chosokabe:item(30);
Unitcontroller_Chosokabe_Inf_30 = Army_Chosokabe:create_unit_controller();
Unitcontroller_Chosokabe_Inf_30:add_units(Defender_30);

-----------------------------------------------------------
-- Create an army-wide unitcontroller for each of the 
-- AI armies, and use them to mind-control them 
-- before they get a chance to deploy
-----------------------------------------------------------

Unitcontroller_Chosokabe_All = Army_Chosokabe:create_unit_controller();

for i = 1, Units_Chosokabe:count() do
	Unitcontroller_Chosokabe_All:add_units(Units_Chosokabe:item(i));
end;

Unitcontroller_Chosokabe_All:take_control();

Unitcontroller_Hojo_All = Army_Hojo:create_unit_controller();

for i = 1, Units_Hojo:count() do
	Unitcontroller_Hojo_All:add_units(Units_Hojo:item(i));
end;

Unitcontroller_Hojo_All:take_control();

-----------------------------------------------------------
-- Declare Sound Effects
-----------------------------------------------------------

POS_Play_Sound = v(0,0);
cam = bm:camera();

-----------------------------------------------------------
-- Intro Cutscene
-----------------------------------------------------------

Cutscene_Intro = cutscene:new(
								bm, 
								Unitcontroller_Hojo_All, 
								function() Start_Battle() end, 
								8000, 
								"Cutscene_Intro", 
								true, 
								true,
								nil,
								nil,
								true,
								function() Cutscene_Intro_Skipped() end
							);
							
Cutscene_Intro:set_music("music_now_and_zen_alt", 0, 2);
Cutscene_Intro:register_subtitles(subtitles);
Cutscene_Intro:set_cinematic_bars(true);
Cutscene_Intro:suppress_unit_voices(true);
							
--Cutscene_Intro:set_debug(true);
--Cutscene_Intro:set_hide_debug_ui(true);

function Play_Cutscene_Intro()
	-- Cutscene_Intro:action(function() cam:change_height_range(0, 100) end, 0);
	Cutscene_Intro:action(function() subtitles:begin("bottom_centre") end, 0);
	Cutscene_Intro:action(function() subtitles:set_alignment("bottom_centre") end, 0);
	--Cutscene_Intro:action(function() subtitles:push_back_subtitle_entry(00000,8000,"The Ambush is set sir. Timing will decide the battle. We're ready to strike on your command.")  end, 0);
	Cutscene_Intro:action(function() cam:move_to(v(-54.2, -18.0, 224.5), v(16.4, 14.5, 113.2), 0, true, 70) end, 0);
	Cutscene_Intro:action(function() cam:move_to(v(-13.8, -20.5, 135.4), v(69.4, 39.7, 46.6), 8, true, 70) end, 0);

	--Take control of units
	Unitcontroller_Hojo_All:take_control();
	Unitcontroller_Chosokabe_All:take_control();

	-- Hojo unit orders
	Unitcontroller_Hojo_All:fire_at_will(false)

	-- Chosokabe unit orders
	Unitcontroller_Chosokabe_Inf_01:goto_location_angle_width(v(-31.07, -404.01), r_to_d(3.22), 10.98);
	Unitcontroller_Chosokabe_Inf_02:goto_location_angle_width(v(-28.55, -379.09), r_to_d(3.32), 15.10);
	Unitcontroller_Chosokabe_Inf_03:goto_location_angle_width(v(-45.38, -376.10), r_to_d(3.32), 15.10);
	Unitcontroller_Chosokabe_Inf_04:goto_location_angle_width(v(-11.71, -382.09), r_to_d(3.32), 15.10);
	Unitcontroller_Chosokabe_Inf_05:goto_location_angle_width(v(-8.86, -344.13), r_to_d(3.27), 13.90);
	Unitcontroller_Chosokabe_Inf_06:goto_location_angle_width(v(-40.61, -340.14), r_to_d(3.27), 12.70);
	Unitcontroller_Chosokabe_Inf_07:goto_location_angle_width(v(-25.03, -342.10), r_to_d(3.27), 12.70);
	Unitcontroller_Chosokabe_Inf_08:goto_location_angle_width(v(-30.74, -303.92), r_to_d(3.28), 19.90);
	Unitcontroller_Chosokabe_Inf_09:goto_location_angle_width(v(-9.04, -306.85), r_to_d(3.28), 19.90);
	Unitcontroller_Chosokabe_Inf_10:goto_location_angle_width(v(-10.79, -368.73), r_to_d(3.30), 13.90);
	Unitcontroller_Chosokabe_Inf_11:goto_location_angle_width(v(-26.49, -366.19), r_to_d(3.30), 13.90);
	Unitcontroller_Chosokabe_Inf_12:goto_location_angle_width(v(-42.18, -363.65), r_to_d(3.30), 13.90);
	Unitcontroller_Chosokabe_Inf_13:goto_location_angle_width(v(-23.06, -329.48), r_to_d(3.28), 12.70);
	Unitcontroller_Chosokabe_Inf_14:goto_location_angle_width(v(-38.62, -327.38), r_to_d(3.28), 12.70);
	Unitcontroller_Chosokabe_Inf_15:goto_location_angle_width(v(-7.50, -331.59), r_to_d(3.28), 12.70);
	Unitcontroller_Chosokabe_Inf_16:goto_location_angle_width(v(-7.87, -297.88), r_to_d(3.27), 18.70);
	Unitcontroller_Chosokabe_Inf_17:goto_location_angle_width(v(-29.39, -295.02), r_to_d(3.27), 18.70);
	Unitcontroller_Chosokabe_Inf_18:goto_location_angle_width(v(-40.78, -352.36), r_to_d(3.28), 12.70);
	Unitcontroller_Chosokabe_Inf_19:goto_location_angle_width(v(-25.23, -354.53), r_to_d(3.28), 12.70);
	Unitcontroller_Chosokabe_Inf_20:goto_location_angle_width(v(-9.68, -356.70), r_to_d(3.28), 12.70);
	Unitcontroller_Chosokabe_Inf_21:goto_location_angle_width(v(-5.83, -319.32), r_to_d(3.26), 12.70);
	Unitcontroller_Chosokabe_Inf_22:goto_location_angle_width(v(-36.99, -315.50), r_to_d(3.26), 12.70);
	Unitcontroller_Chosokabe_Inf_23:goto_location_angle_width(v(-21.41, -317.41), r_to_d(3.26), 12.70);
	Unitcontroller_Chosokabe_Inf_24:goto_location_angle_width(v(-7.55, -288.46), r_to_d(3.28), 18.70);
	Unitcontroller_Chosokabe_Inf_25:goto_location_angle_width(v(-28.46, -285.58), r_to_d(3.28), 17.50);
	Unitcontroller_Chosokabe_Inf_26:goto_location_angle_width(v(1.11, -277.43), r_to_d(3.29), 15.00);
	Unitcontroller_Chosokabe_Inf_27:goto_location_angle_width(v(-16.71, -274.85), r_to_d(3.29), 15.00);
	Unitcontroller_Chosokabe_Inf_28:goto_location_angle_width(v(-34.52, -272.27), r_to_d(3.29), 15.00);
	Unitcontroller_Chosokabe_Inf_29:goto_location_angle_width(v(-38.20, -389.85), r_to_d(3.29), 15.00);
	Unitcontroller_Chosokabe_Inf_30:goto_location_angle_width(v(-21.38, -392.30), r_to_d(3.29), 15.00);

	Cutscene_Intro:start();
end;


function Cutscene_Intro_Skipped()
	subtitles:clear();
	cam:move_to(v(-13.8, -20.5, 135.4), v(69.4, 39.7, 46.6), 0, true, 70)
	cam:fade(false, 0.5);

	cam:change_height_range(-1, -1);
end;

-----------------------------------------------------------
-- Script Start
-----------------------------------------------------------

bm:setup_battle(function() End_Deployment_Phase() end);

function End_Deployment_Phase()
		
	-- launch cutscene, or straight into battle without it
	--cam:fade(false, 0.5);
	Play_Cutscene_Intro();
	-- Start_Battle_No_Cutscene();
end;

function Start_Battle()
	Unitcontroller_Hojo_All:release_control();
	Unitcontroller_Chosokabe_Inf_01:release_control();
	
	bm:watch(function() return Attacker_01:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_02:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_03:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_04:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_05:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_06:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_07:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_08:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_09:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_10:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_11:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_12:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_13:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_14:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_15:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_16:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Attacker_17:is_moving() end, 3000, function() Movement_Ambush_Is_Launched() end, "AmbushWatch");

	bm:watch(function() return Defender_01:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_02:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_03:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_04:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_05:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_06:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_07:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_08:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_09:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_10:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_11:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_12:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_13:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_14:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_15:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_16:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_17:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_18:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_19:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_20:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_21:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_22:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_23:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_24:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_25:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_26:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_27:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_28:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_29:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");
	bm:watch(function() return Defender_30:unary_of_men_alive() < 1 end, 0, function() Attack_Ambush_Is_Launched() end, "AmbushWatch");

end;

function Movement_Ambush_Is_Launched()
	bm:remove_process("AmbushWatch");
	Unitcontroller_Chosokabe_All:release_control();
	Unitcontroller_Hojo_All:take_control();
	Unitcontroller_Hojo_All:fire_at_will(true)
	Unitcontroller_Hojo_All:release_control();
	subtitles:end_subtitles();
	subtitles:clear();

	--subtitles:begin("mid_centre")
	--subtitles:set_alignment("mid_centre")
	--subtitles:push_back_subtitle_entry(00000,4000,"WE'VE BEEN SPOTTED GENERAL!!!")
	
	bm:show_advisor_message("", "GENERAL, WE'VE BEEN SPOTTED!!!");
end;

function Attack_Ambush_Is_Launched()
	bm:remove_process("AmbushWatch");
	Unitcontroller_Chosokabe_All:release_control();
	Unitcontroller_Hojo_All:take_control();
	Unitcontroller_Hojo_All:fire_at_will(true)
	Unitcontroller_Hojo_All:release_control();
end;