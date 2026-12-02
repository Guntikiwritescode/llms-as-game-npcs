


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	DECLARATIONS SCRIPT
--
--	Declare alliances, armies, convex areas and anything else of note in here
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

cam = bm:camera();
draw = bm:debug_drawing();
red = battle_colour(255, 0, 0);

--
-- Army Declarations
--

Alliances = bm:alliances();

Alliance_Rom = Alliances:item(1);
Army_Rom = Alliance_Rom:armies():item(1);
Units_Rom = Army_Rom:units();
Army_Rom_Hidden = Alliance_Rom:armies():item(2);

Alliance_Ger = Alliances:item(2); 
Army_Ger_01 = Alliance_Ger:armies():item(1);
Army_Ger_02 = Alliance_Ger:armies():item(2);
Army_Ger_03 = Alliance_Ger:armies():item(3);



--
-- Roman army
--

SUnit_Rom_01 = script_unit:new(Army_Rom, "Rom_01");
SUnit_Rom_02 = script_unit:new(Army_Rom, "Rom_02");
SUnit_Rom_03 = script_unit:new(Army_Rom, "Rom_03");
SUnit_Rom_04 = script_unit:new(Army_Rom, "Rom_04");
SUnit_Rom_05 = script_unit:new(Army_Rom, "Rom_05");
SUnit_Rom_06 = script_unit:new(Army_Rom, "Rom_06");
SUnit_Rom_07 = script_unit:new(Army_Rom, "Rom_07");
SUnit_Rom_08 = script_unit:new(Army_Rom, "Rom_08");
SUnit_Rom_09 = script_unit:new(Army_Rom, "Rom_09");
SUnit_Rom_10 = script_unit:new(Army_Rom, "Rom_10");
SUnit_Rom_11 = script_unit:new(Army_Rom, "Rom_11");
SUnit_Rom_AR = script_unit:new(Army_Rom, "Rom_AR");

SUnit_Rom_Var = script_unit:new(Army_Rom_Hidden, "Rom_Var");
Hide_Units(SUnit_Rom_Var.uc);
SUnit_Rom_Var.uc:take_control();


Rom_Sunits = {
	SUnit_Rom_01,
	SUnit_Rom_02,
	SUnit_Rom_03,
	SUnit_Rom_04,
	SUnit_Rom_05,
	SUnit_Rom_06,
	SUnit_Rom_07,
	SUnit_Rom_08,
	SUnit_Rom_09,
	SUnit_Rom_10,
	SUnit_Rom_11
};

Rom_Eagle_Sunits = {
	SUnit_Rom_03,
	SUnit_Rom_06,
	SUnit_Rom_09
};

UC_Rom_All = unitcontroller_from_army(Army_Rom);


--
-- First Germanic army
--

SUnit_Ger_AR_01 = script_unit:new(Army_Ger_01, "Ger_AR_01");
SUnit_Ger_AR_02 = script_unit:new(Army_Ger_01, "Ger_AR_02");
SUnit_Ger_AR_03 = script_unit:new(Army_Ger_01, "Ger_AR_03");
SUnit_Ger_AR_04 = script_unit:new(Army_Ger_01, "Ger_AR_04");
SUnit_Ger_AR_05 = script_unit:new(Army_Ger_01, "Ger_AR_05");

SUnit_Ger_M1_01 = script_unit:new(Army_Ger_01, "Ger_M1_01");
SUnit_Ger_M1_02 = script_unit:new(Army_Ger_01, "Ger_M1_02");
--SUnit_Ger_M1_03 = script_unit:new(Army_Ger_01, "Ger_M1_03");
SUnit_Ger_M1_04 = script_unit:new(Army_Ger_01, "Ger_M1_04");
SUnit_Ger_M1_05 = script_unit:new(Army_Ger_01, "Ger_M1_05");
SUnit_Ger_M1_06 = script_unit:new(Army_Ger_01, "Ger_M1_06");
SUnit_Ger_M1_07 = script_unit:new(Army_Ger_01, "Ger_M1_07");
SUnit_Ger_M1_08 = script_unit:new(Army_Ger_01, "Ger_M1_08");

SUnit_Ger_M2_01 = script_unit:new(Army_Ger_01, "Ger_M2_01");
SUnit_Ger_M2_02 = script_unit:new(Army_Ger_01, "Ger_M2_02");
SUnit_Ger_M2_03 = script_unit:new(Army_Ger_01, "Ger_M2_03");
SUnit_Ger_M2_04 = script_unit:new(Army_Ger_01, "Ger_M2_04");
SUnit_Ger_M2_05 = script_unit:new(Army_Ger_01, "Ger_M2_05");
SUnit_Ger_M2_06 = script_unit:new(Army_Ger_01, "Ger_M2_06");

SUnit_Ger_M3_01 = script_unit:new(Army_Ger_01, "Ger_M3_01");
SUnit_Ger_M3_02 = script_unit:new(Army_Ger_01, "Ger_M3_02");
SUnit_Ger_M3_03 = script_unit:new(Army_Ger_01, "Ger_M3_03");
SUnit_Ger_M3_04 = script_unit:new(Army_Ger_01, "Ger_M3_04");

UC_Ger_01_All = unitcontroller_from_army(Army_Ger_01);
UC_Ger_01_All:take_control();

--
-- Second Germanic army
--

SUnit_Ger_F1_01 = script_unit:new(Army_Ger_02, "Ger_F1_01");
SUnit_Ger_F1_02 = script_unit:new(Army_Ger_02, "Ger_F1_02");
SUnit_Ger_F1_03 = script_unit:new(Army_Ger_02, "Ger_F1_03");
SUnit_Ger_F1_04 = script_unit:new(Army_Ger_02, "Ger_F1_04");
SUnit_Ger_F1_05 = script_unit:new(Army_Ger_02, "Ger_F1_05");

SUnit_Ger_F2_01 = script_unit:new(Army_Ger_02, "Ger_F2_01");
SUnit_Ger_F2_02 = script_unit:new(Army_Ger_02, "Ger_F2_02");
SUnit_Ger_F2_03 = script_unit:new(Army_Ger_02, "Ger_F2_03");
SUnit_Ger_F2_04 = script_unit:new(Army_Ger_02, "Ger_F2_04");
SUnit_Ger_F2_05 = script_unit:new(Army_Ger_02, "Ger_F2_05");
SUnit_Ger_F2_06 = script_unit:new(Army_Ger_02, "Ger_F2_06");
SUnit_Ger_F2_07 = script_unit:new(Army_Ger_02, "Ger_F2_07");
SUnit_Ger_F2_08 = script_unit:new(Army_Ger_02, "Ger_F2_08");
SUnit_Ger_F2_09 = script_unit:new(Army_Ger_02, "Ger_F2_09");
SUnit_Ger_F2_10 = script_unit:new(Army_Ger_02, "Ger_F2_10");
SUnit_Ger_F2_11 = script_unit:new(Army_Ger_02, "Ger_F2_11");
SUnit_Ger_F2_12 = script_unit:new(Army_Ger_02, "Ger_F2_12");

SUnit_Ger_F3_01 = script_unit:new(Army_Ger_02, "Ger_F3_01");
SUnit_Ger_F3_02 = script_unit:new(Army_Ger_02, "Ger_F3_02");
SUnit_Ger_F3_03 = script_unit:new(Army_Ger_02, "Ger_F3_03");
SUnit_Ger_F3_04 = script_unit:new(Army_Ger_02, "Ger_F3_04");
SUnit_Ger_F3_05 = script_unit:new(Army_Ger_02, "Ger_F3_05");
SUnit_Ger_F3_06 = script_unit:new(Army_Ger_02, "Ger_F3_06");
SUnit_Ger_F3_07 = script_unit:new(Army_Ger_02, "Ger_F3_07");
SUnit_Ger_F3_08 = script_unit:new(Army_Ger_02, "Ger_F3_08");

SUnit_Ger_F4_01 = script_unit:new(Army_Ger_02, "Ger_F4_01");
SUnit_Ger_F4_02 = script_unit:new(Army_Ger_02, "Ger_F4_02");
SUnit_Ger_F4_03 = script_unit:new(Army_Ger_02, "Ger_F4_03");
SUnit_Ger_F4_04 = script_unit:new(Army_Ger_02, "Ger_F4_04");

UC_Ger_02_All = unitcontroller_from_army(Army_Ger_02);
UC_Ger_02_All:take_control();

Berserker_Units = {
	SUnit_Ger_F2_01.unit,
	SUnit_Ger_F2_02.unit,
	SUnit_Ger_F2_03.unit,
	SUnit_Ger_F2_04.unit,
	SUnit_Ger_F2_05.unit,
	SUnit_Ger_F2_06.unit
};

--
-- Second Germanic army
--

SUnit_Ger_S1_01 = script_unit:new(Army_Ger_03, "Ger_S1_01");
SUnit_Ger_S1_02 = script_unit:new(Army_Ger_03, "Ger_S1_02");
SUnit_Ger_S1_03 = script_unit:new(Army_Ger_03, "Ger_S1_03");
SUnit_Ger_S1_04 = script_unit:new(Army_Ger_03, "Ger_S1_04");
SUnit_Ger_S1_05 = script_unit:new(Army_Ger_03, "Ger_S1_05");
SUnit_Ger_S1_06 = script_unit:new(Army_Ger_03, "Ger_S1_06");
SUnit_Ger_S1_07 = script_unit:new(Army_Ger_03, "Ger_S1_07");
SUnit_Ger_S1_08 = script_unit:new(Army_Ger_03, "Ger_S1_08");
SUnit_Ger_S1_09 = script_unit:new(Army_Ger_03, "Ger_S1_09");
SUnit_Ger_S1_10 = script_unit:new(Army_Ger_03, "Ger_S1_10");
SUnit_Ger_S1_11 = script_unit:new(Army_Ger_03, "Ger_S1_11");

SUnit_Ger_S2_01 = script_unit:new(Army_Ger_03, "Ger_S2_01");
SUnit_Ger_S2_02 = script_unit:new(Army_Ger_03, "Ger_S2_02");
SUnit_Ger_S2_03 = script_unit:new(Army_Ger_03, "Ger_S2_03");
SUnit_Ger_S2_04 = script_unit:new(Army_Ger_03, "Ger_S2_04");
SUnit_Ger_S2_05 = script_unit:new(Army_Ger_03, "Ger_S2_05");
SUnit_Ger_S2_06 = script_unit:new(Army_Ger_03, "Ger_S2_06");

SUnit_Ger_S3_01 = script_unit:new(Army_Ger_03, "Ger_S3_01");
SUnit_Ger_S3_02 = script_unit:new(Army_Ger_03, "Ger_S3_02");
SUnit_Ger_S3_03 = script_unit:new(Army_Ger_03, "Ger_S3_03");
SUnit_Ger_S3_04 = script_unit:new(Army_Ger_03, "Ger_S3_04");
SUnit_Ger_S3_05 = script_unit:new(Army_Ger_03, "Ger_S3_05");
SUnit_Ger_S3_16 = script_unit:new(Army_Ger_03, "Ger_S3_16");
SUnit_Ger_S3_17 = script_unit:new(Army_Ger_03, "Ger_S3_17");
SUnit_Ger_S3_18 = script_unit:new(Army_Ger_03, "Ger_S3_18");
SUnit_Ger_S3_19 = script_unit:new(Army_Ger_03, "Ger_S3_19");
SUnit_Ger_S3_07 = script_unit:new(Army_Ger_03, "Ger_S3_07");
SUnit_Ger_S3_08 = script_unit:new(Army_Ger_03, "Ger_S3_08");
SUnit_Ger_S3_25 = script_unit:new(Army_Ger_03, "Ger_S3_25");
SUnit_Ger_S3_26 = script_unit:new(Army_Ger_03, "Ger_S3_26");
SUnit_Ger_S3_27 = script_unit:new(Army_Ger_03, "Ger_S3_27");
SUnit_Ger_S3_28 = script_unit:new(Army_Ger_03, "Ger_S3_28");
SUnit_Ger_S3_11 = script_unit:new(Army_Ger_03, "Ger_S3_11");
SUnit_Ger_S3_12 = script_unit:new(Army_Ger_03, "Ger_S3_12");
SUnit_Ger_S3_13 = script_unit:new(Army_Ger_03, "Ger_S3_13");
SUnit_Ger_S3_14 = script_unit:new(Army_Ger_03, "Ger_S3_14");

UC_Ger_03_All = unitcontroller_from_army(Army_Ger_03);
UC_Ger_03_All:take_control();

-- pre-Arminius army
Ger_Starting_Army = {
	SUnit_Ger_S1_01,
	SUnit_Ger_S1_02,
	SUnit_Ger_S1_03,
	SUnit_Ger_S1_04,
	SUnit_Ger_S1_05,
	SUnit_Ger_S1_06,
	SUnit_Ger_S1_07,
	SUnit_Ger_S1_08,
	SUnit_Ger_S1_09,
	SUnit_Ger_S1_10,
	SUnit_Ger_S1_11,
	SUnit_Ger_S2_01,
	SUnit_Ger_S2_02,
	SUnit_Ger_S2_03,
	SUnit_Ger_S2_04,
	SUnit_Ger_S2_05,
	SUnit_Ger_S2_06,
	SUnit_Ger_S3_01,
	SUnit_Ger_S3_02,
	SUnit_Ger_S3_03,
	SUnit_Ger_S3_04,
	SUnit_Ger_S3_05,
	SUnit_Ger_S3_16,
	SUnit_Ger_S3_17,
	SUnit_Ger_S3_18,
	SUnit_Ger_S3_19,
	SUnit_Ger_S3_07,
	SUnit_Ger_S3_08,
	SUnit_Ger_S3_25,
	SUnit_Ger_S3_26,
	SUnit_Ger_S3_27,
	SUnit_Ger_S3_28,
	SUnit_Ger_S3_11,
	SUnit_Ger_S3_12,
	SUnit_Ger_S3_13,
	SUnit_Ger_S3_14,
	SUnit_Ger_M1_01,
	SUnit_Ger_M1_02,
	--SUnit_Ger_M1_03,
	SUnit_Ger_M1_04,
	SUnit_Ger_M1_05,
	SUnit_Ger_M1_06,
	SUnit_Ger_M1_07,
	SUnit_Ger_M1_08,
	SUnit_Ger_M2_01,
	SUnit_Ger_M2_02,
	SUnit_Ger_M2_03,
	SUnit_Ger_M2_04,
	SUnit_Ger_M2_05,
	SUnit_Ger_M2_06,
	SUnit_Ger_M3_01,
	SUnit_Ger_M3_02,
	SUnit_Ger_M3_03,
	SUnit_Ger_M3_04
};


-- units that will teleport into place and kill the player general if the player misbehaves
Ger_Teleport_Assassins = {
	SUnit_Ger_F1_01,
	SUnit_Ger_F1_05,
	SUnit_Ger_F2_08,
	SUnit_Ger_F2_09,
	SUnit_Ger_F3_04
};


S1_Assassin_Positions = {
	{
		pos = v(464.4, -410.4),
		bearing = r_to_d(0.4),
		width = 39.8
	},
	{
		pos = v(564.9, -432.8),
		bearing = r_to_d(0.03),
		width = 48.8
	},
	{
		pos = v(726.4, -404.8),
		bearing = r_to_d(-0.69),
		width = 42
	},
	{
		pos = v(785.4, -215.3),
		bearing = r_to_d(-2.35),
		width = 42.2
	},
	{
		pos = v(626.8, -175.1),
		bearing = r_to_d(-2.93),
		width = 44.3
	}
};


S2_Assassin_Positions = {
	{
		pos = v(617.4, -210.6),
		bearing = r_to_d(-0.93),
		width = 32.2
	},
	{
		pos = v(682.1, -88.2),
		bearing = r_to_d(-1.5),
		width = 40.3
	},
	{
		pos = v(600.3, 1.6),
		bearing = r_to_d(-2.96),
		width = 41.9
	},
	{
		pos = v(483.5, 24.3),
		bearing = r_to_d(-3.0),
		width = 33.8
	},
	{
		pos = v(366.4, -19.8),
		bearing = r_to_d(2.36),
		width = 30.6
	}
};


S3_Assassin_Positions = {
	{
		pos = v(143.1, -242.9),
		bearing = r_to_d(0.46),
		width = 44.5
	},
	{
		pos = v(214.3, -297.7),
		bearing = r_to_d(0.36),
		width = 42.2
	},
	{
		pos = v(306.3, -314.1),
		bearing = r_to_d(-0.04),
		width = 44.1
	},
	{
		pos = v(411.8, 30.8),
		bearing = r_to_d(-2.52),
		width = 37.1
	},
	{
		pos = v(302.5, 101.7),
		bearing = r_to_d(-2.66),
		width = 40.5
	}
};


M_Assassin_Positions = {
	{
		pos = v(-13.5, -241.1),
		bearing = r_to_d(-0.05),
		width = 29.0
	},
	{
		pos = v(40.2, -243.5),
		bearing = r_to_d(-0.05),
		width = 28.6
	},
	{
		pos = v(278.5, 139.6),
		bearing = r_to_d(-0.85),
		width = 25.5
	},
	{
		pos = v(220.1, 250.7),
		bearing = r_to_d(-2.46),
		width = 24.0
	},
	{
		pos = v(194.8, 267.6),
		bearing = r_to_d(-2.68),
		width = 25.9
	}
};












POS_Ger_AR_01_Emerge_From_Forest = v(-276, 177);
POS_Ger_AR_02_Emerge_From_Forest = v(-281, 197);
POS_Ger_AR_03_Emerge_From_Forest = v(-290, 216);
POS_Ger_AR_04_Emerge_From_Forest = v(-298, 235);
POS_Ger_AR_05_Emerge_From_Forest = v(-302, 257);







--
-- Convex Areas
--

Area_S1 = convex_area:new(
	{
		v(500, -268),
		v(570, -230),
		v(770, -180),
		v(720, -450),
		v(375, -420)
	}
);

Area_S2 = convex_area:new(
	{
		v(500, -268),
		v(355, -334),
		v(440, 50),
		v(710, -50),
		v(570, -230)
	}
);

Area_S3 = convex_area:new(
	{
		v(355, -334),
		v(70, -230),
		v(250, 215),
		v(440, 50)
	}
);


Area_S3_East = convex_area:new(
	{
		v(370, 60),
		v(210, -250),
		v(-360, -100),
		v(-250, 430)
	}
);

Area_M = convex_area:new(
	{
		v(70, -230),
		v(-100, -205),
		v(-220, 300),
		v(50, 340),
		v(250, 215)
	}
);

Area_Blockade_Boundary_01 = convex_area:new(
	{
		v(-90, 250),
		v(-125, 340),
		v(150, 275)
	}
);

Area_Blockade_Boundary_02 = convex_area:new(
	{
		v(-125, 340),
		v(-260, 400),
		v(-260, 700),
		v(150, 275)
	}
);

Area_Blockade_Boundary_03 = convex_area:new(
	{
		v(-260, 400),
		v(-340, 190),
		v(-670, 350),
		v(-260, 700)
	}
);

Area_Blockade_Boundary_04 = convex_area:new(
	{
		v(-50, 95),
		v(30, 125),
		v(50, -26)
	}
);

Blockade_Boundary_Areas = {
	Area_Blockade_Boundary_01,
	Area_Blockade_Boundary_02,
	Area_Blockade_Boundary_03,
	Area_Blockade_Boundary_04
};


--
-- Battle sounds
--

SFX_HB_TF_Intro_01 = new_sfx("Play_Rom_HB_TF_Intro_01_1");
SFX_HB_TF_Intro_02 = new_sfx("Play_Rom_HB_TF_Intro_02_1");
SFX_HB_TF_Intro_03 = new_sfx("Play_Rom_HB_TF_Intro_03_1");
SFX_HB_TF_Intro_04 = new_sfx("Play_Rom_HB_TF_Intro_04_1");
SFX_HB_TF_Intro_05 = new_sfx("Play_Rom_HB_TF_Intro_05_1");
SFX_HB_TF_Intro_06 = new_sfx("Play_Rom_HB_TF_Intro_06_1");

SFX_HB_TF_Intro_SFX_01 = new_sfx("scripted_HB_TF_Intro_SFX");
SFX_HB_TF_Intro_SFX_02 = new_sfx("scripted_HB_TF_Intro_Barbarian_Taunts_01");

SFX_HB_TF_Gameplay_03 = new_sfx("Play_Rom_HB_TF_Gameplay_03_1");
SFX_HB_TF_Gameplay_07 = new_sfx("Play_Rom_HB_TF_Gameplay_07_1");


SFX_HB_TF_Outro_SFX_01 = new_sfx("scripted_HB_TF_Outro_Sfx_01");
SFX_HB_TF_Outro_SFX_02 = new_sfx("scripted_HB_TF_Outro_Sfx_02");

SFX_HB_TF_Outro_01 = new_sfx("Play_Rom_HB_TF_Outro_01_1");
SFX_HB_TF_Outro_02 = new_sfx("Play_Rom_HB_TF_Outro_02_1");
SFX_HB_TF_Outro_03 = new_sfx("Play_Rom_HB_TF_Outro_03_1");
SFX_HB_TF_Outro_04 = new_sfx("Play_Rom_HB_TF_Outro_04_1");
SFX_HB_TF_Outro_Logo = new_sfx("scripted_HB_TF_Outro_Logo");

SFX_TF_Group_Taunt_Near = new_sfx("scripted_barbarian_male_group_taunts_near");
SFX_TF_Group_Taunt_Mid = new_sfx("scripted_barbarian_male_group_taunts_medium");
SFX_TF_Group_Taunt_Far = new_sfx("scripted_barbarian_male_group_taunts_far");

SFX_TF_Dog_Taunt = new_sfx("scripted_dogs_group");

SFX_TF_Group_Response_L = new_sfx("scripted_barbarian_male_group_response_large");
SFX_TF_Group_Response_M = new_sfx("scripted_barbarian_male_group_response_medium");
SFX_TF_Group_Response_S = new_sfx("scripted_barbarian_male_group_response_small");



POS_Play_Sound = v(0,0);






--
-- Patrol_Managers
--

--PM_Ger_01 = patrol_manager:new("Ger_01", SUnit_Ger_01, Alliance_Rom:armies(), 100);
--PM_Ger_01:add_waypoint(v(120, 70), false, 5000);

PM_Ger_S1_01_Exit = patrol_manager:new("Ger_S1_01_Exit", SUnit_Ger_S1_01, Alliance_Rom:armies(), 40);
PM_Ger_S1_01_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_01) end);
PM_Ger_S1_01_Exit:add_waypoint(v(420, -80));

PM_Ger_S1_02_Exit = patrol_manager:new("Ger_S1_02_Exit", SUnit_Ger_S1_02, Alliance_Rom:armies(), 40);
PM_Ger_S1_02_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_02) end);
PM_Ger_S1_02_Exit:add_waypoint(v(415, -15));

PM_Ger_S1_03_Exit = patrol_manager:new("Ger_S1_03_Exit", SUnit_Ger_S1_03, Alliance_Rom:armies(), 40);
PM_Ger_S1_03_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_03) end);
PM_Ger_S1_03_Exit:add_waypoint(v(375, -20));

PM_Ger_S1_04_Exit = patrol_manager:new("Ger_S1_04_Exit", SUnit_Ger_S1_04, Alliance_Rom:armies(), 40);
PM_Ger_S1_04_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_04) end);
PM_Ger_S1_04_Exit:add_waypoint(v(275, -200));

PM_Ger_S1_05_Exit = patrol_manager:new("Ger_S1_05_Exit", SUnit_Ger_S1_05, Alliance_Rom:armies(), 40);
PM_Ger_S1_05_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_05) end);
PM_Ger_S1_05_Exit:add_waypoint(v(386, -230));

PM_Ger_S1_06_Exit = patrol_manager:new("Ger_S1_06_Exit", SUnit_Ger_S1_06, Alliance_Rom:armies(), 40);
PM_Ger_S1_06_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_06) end);
PM_Ger_S1_06_Exit:add_waypoint(v(515, -50));

PM_Ger_S1_07_Exit = patrol_manager:new("Ger_S1_07_Exit", SUnit_Ger_S1_07, Alliance_Rom:armies(), 40);
PM_Ger_S1_07_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_07) end);
PM_Ger_S1_07_Exit:add_waypoint(v(510, -10));

PM_Ger_S1_08_Exit = patrol_manager:new("Ger_S1_08_Exit", SUnit_Ger_S1_08, Alliance_Rom:armies(), 40);
PM_Ger_S1_08_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_08) end);
PM_Ger_S1_08_Exit:add_waypoint(v(475, -100));

PM_Ger_S1_09_Exit = patrol_manager:new("Ger_S1_09_Exit", SUnit_Ger_S1_09, Alliance_Rom:armies(), 40);
PM_Ger_S1_09_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_09) end);
PM_Ger_S1_09_Exit:add_waypoint(v(280, -200));

PM_Ger_S1_10_Exit = patrol_manager:new("Ger_S1_10_Exit", SUnit_Ger_S1_10, Alliance_Rom:armies(), 40);
PM_Ger_S1_10_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_10) end);
PM_Ger_S1_10_Exit:add_waypoint(v(340, 30));

PM_Ger_S1_11_Exit = patrol_manager:new("Ger_S1_11_Exit", SUnit_Ger_S1_11, Alliance_Rom:armies(), 40);
PM_Ger_S1_11_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S1_11) end);
PM_Ger_S1_11_Exit:add_waypoint(v(230, -100));






PM_Ger_S2_03_Start = patrol_manager:new("PM_Ger_S2_03_Start", SUnit_Ger_S2_03, Alliance_Rom:armies(), 50);
PM_Ger_S2_03_Start:add_waypoint(SUnit_Ger_S2_03.start_position, true, -1);

PM_Ger_S2_03 = patrol_manager:new("Ger_S2_03", SUnit_Ger_S2_03, Alliance_Rom:armies(), 30);
PM_Ger_S2_03:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S2_03, Units_Rom, false, 250, 60000) end);
PM_Ger_S2_03:add_waypoint(v(568, -143));

PM_Ger_S2_04_Start = patrol_manager:new("Ger_S2_04_Start", SUnit_Ger_S2_04, Alliance_Rom:armies(), 50);
PM_Ger_S2_04_Start:add_waypoint(SUnit_Ger_S2_04.start_position, true, -1);

PM_Ger_S2_04 = patrol_manager:new("Ger_S2_04", SUnit_Ger_S2_04, Alliance_Rom:armies(), 30);
PM_Ger_S2_04:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S2_04, Units_Rom, false, 250, 60000) end);
PM_Ger_S2_04:add_waypoint(v(535, -126));

PM_Ger_S2_05_Start = patrol_manager:new("Ger_S2_05_Start", SUnit_Ger_S2_05, Alliance_Rom:armies(), 50);
PM_Ger_S2_05_Start:add_waypoint(SUnit_Ger_S2_05.start_position, true, -1);

PM_Ger_S2_05 = patrol_manager:new("Ger_S2_05", SUnit_Ger_S2_05, Alliance_Rom:armies(), 30);
PM_Ger_S2_05:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S2_05, Units_Rom, false, 250, 60000) end);
PM_Ger_S2_05:add_waypoint(v(488, -115));

PM_Ger_S2_06_Start = patrol_manager:new("Ger_S2_06_Start", SUnit_Ger_S2_06, Alliance_Rom:armies(), 50);
PM_Ger_S2_06_Start:add_waypoint(SUnit_Ger_S2_06.start_position, true, -1);

PM_Ger_S2_06 = patrol_manager:new("Ger_S2_06", SUnit_Ger_S2_06, Alliance_Rom:armies(), 30);
PM_Ger_S2_06:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S2_06, Units_Rom, false, 250, 60000) end);
PM_Ger_S2_06:add_waypoint(v(463, -106));

PM_Ger_S2_01_Exit = patrol_manager:new("Ger_S2_01_Exit", SUnit_Ger_S2_01, Alliance_Rom:armies(), 40);
PM_Ger_S2_01_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S2_01) end);
PM_Ger_S2_01_Exit:add_waypoint(v(420, -80));

PM_Ger_S2_02_Exit = patrol_manager:new("Ger_S2_02_Exit", SUnit_Ger_S2_02, Alliance_Rom:armies(), 40);
PM_Ger_S2_02_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S2_02) end);
PM_Ger_S2_02_Exit:add_waypoint(v(415, -15));

PM_Ger_S2_03_Exit = patrol_manager:new("Ger_S2_03_Exit", SUnit_Ger_S2_03, Alliance_Rom:armies(), 40);
PM_Ger_S2_03_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S2_03) end);
PM_Ger_S2_03_Exit:add_waypoint(v(375, -20));

PM_Ger_S2_04_Exit = patrol_manager:new("Ger_S2_04_Exit", SUnit_Ger_S2_04, Alliance_Rom:armies(), 40);
PM_Ger_S2_04_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S2_04) end);
PM_Ger_S2_04_Exit:add_waypoint(v(275, -200));

PM_Ger_S2_05_Exit = patrol_manager:new("Ger_S2_05_Exit", SUnit_Ger_S2_05, Alliance_Rom:armies(), 40);
PM_Ger_S2_05_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S2_05) end);
PM_Ger_S2_05_Exit:add_waypoint(v(386, -230));

PM_Ger_S2_06_Exit = patrol_manager:new("Ger_S2_06_Exit", SUnit_Ger_S2_06, Alliance_Rom:armies(), 40);
PM_Ger_S2_06_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S2_06) end);
PM_Ger_S2_06_Exit:add_waypoint(v(515, -50));



PM_Ger_S3_05 = patrol_manager:new("Ger_S3_05", SUnit_Ger_S3_05, Alliance_Rom:armies(), 40);
PM_Ger_S3_05:set_stop_on_intercept();
PM_Ger_S3_05:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S3_05, Units_Rom, true) end);
PM_Ger_S3_05:add_waypoint(v(390, -155), true, -1);

PM_Ger_S3_16 = patrol_manager:new("Ger_S3_16", SUnit_Ger_S3_16, Alliance_Rom:armies(), 50);
PM_Ger_S3_16:set_intercept_callback(function() Reveal_S3_To_Mid_Ambush() end);
PM_Ger_S3_16:add_waypoint(v(228.89, 2.64), true, -1, r_to_d(1.95), 14.2);

PM_Ger_S3_17 = patrol_manager:new("Ger_S3_17", SUnit_Ger_S3_17, Alliance_Rom:armies(), 50);
PM_Ger_S3_17:set_intercept_callback(function() Reveal_S3_To_Mid_Ambush() end);
PM_Ger_S3_17:add_waypoint(v(222.54, -13.3), true, -1, r_to_d(1.95), 14.2);

PM_Ger_S3_18 = patrol_manager:new("Ger_S3_18", SUnit_Ger_S3_18, Alliance_Rom:armies(), 40);
PM_Ger_S3_18:set_stop_on_intercept();
PM_Ger_S3_18:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S3_18, Units_Rom, true) end);
PM_Ger_S3_18:add_waypoint(v(256, 26), true, -1);

PM_Ger_S3_18_Exit = patrol_manager:new("Ger_S3_18_Exit", SUnit_Ger_S3_18, Alliance_Rom:armies(), 0);
PM_Ger_S3_18_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S3_18) end);
PM_Ger_S3_18_Exit:add_waypoint(SUnit_Ger_S3_18.start_position, false, 0, SUnit_Ger_S3_18.start_bearing, SUnit_Ger_S3_18.start_width);

PM_Ger_S3_19 = patrol_manager:new("Ger_S3_19", SUnit_Ger_S3_19, Alliance_Rom:armies(), 50);
PM_Ger_S3_19:add_waypoint(v(284.85, -0.62), true, -1, r_to_d(-2.33), 23.78);

PM_Ger_S3_19_To_Cliff = patrol_manager:new("Ger_S3_19_To_Cliff", SUnit_Ger_S3_19, Alliance_Rom:armies(), 30);
PM_Ger_S3_19_To_Cliff:add_waypoint(v(193.4, 45.6), true, -1, r_to_d(-1.31), 28.93);

PM_Ger_S3_25 = patrol_manager:new("Ger_Ger_S3_25", SUnit_Ger_S3_25, Alliance_Rom:armies(), 50);
PM_Ger_S3_25:set_stop_on_intercept();
PM_Ger_S3_25:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S3_25, Units_Rom, true)  end);
PM_Ger_S3_25:add_waypoint(v(360, -170), false, 0, r_to_d(0.23), 28);

PM_Ger_S3_25_Exit = patrol_manager:new("Ger_Ger_S3_25_Exit", SUnit_Ger_S3_25, Alliance_Rom:armies(), 0);
PM_Ger_S3_25_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S3_25) end);
PM_Ger_S3_25_Exit:add_waypoint(SUnit_Ger_S3_25.start_position, false, 0, SUnit_Ger_S3_25.start_bearing, SUnit_Ger_S3_25.start_width);

PM_Ger_S3_26 = patrol_manager:new("Ger_Ger_S3_26", SUnit_Ger_S3_26, Alliance_Rom:armies(), 50);
PM_Ger_S3_26:set_stop_on_intercept();
PM_Ger_S3_26:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S3_26, Units_Rom, true)  end);
PM_Ger_S3_26:add_waypoint(v(308, -140), false, 0, r_to_d(0.32), 28);

PM_Ger_S3_26_To_Cliff = patrol_manager:new("Ger_Ger_S3_26_Exit", SUnit_Ger_S3_26, Alliance_Rom:armies(), 30);
PM_Ger_S3_26_To_Cliff:add_waypoint(v(207, -0.39), true, -1, r_to_d(-1.36), 28.32);

PM_Ger_S3_27 = patrol_manager:new("Ger_Ger_S3_27", SUnit_Ger_S3_27, Alliance_Rom:armies(), 50);
PM_Ger_S3_27:set_stop_on_intercept();
PM_Ger_S3_27:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S3_27, Units_Rom, true)  end);
PM_Ger_S3_27:add_waypoint(v(285, -95), false);

PM_Ger_S3_27_Exit = patrol_manager:new("Ger_Ger_S3_27_Exit", SUnit_Ger_S3_27, Alliance_Rom:armies(), 0);
PM_Ger_S3_27_Exit:set_completion_callback(function() Disappear_Units(SUnit_Ger_S3_27) end);
PM_Ger_S3_27_Exit:add_waypoint(SUnit_Ger_S3_27.start_position, false, 0, SUnit_Ger_S3_27.start_bearing, SUnit_Ger_S3_27.start_width);

PM_Ger_S3_28 = patrol_manager:new("Ger_Ger_S3_28", SUnit_Ger_S3_28, Alliance_Rom:armies(), 70);
PM_Ger_S3_28:set_stop_on_intercept();
PM_Ger_S3_28:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_S3_28, Units_Rom, true)  end);
PM_Ger_S3_28:add_waypoint(v(285, -95), false);

PM_Ger_S3_28_To_Cliff = patrol_manager:new("Ger_Ger_S3_28_To_Cliff", SUnit_Ger_S3_28, Alliance_Rom:armies(), 30);
PM_Ger_S3_28_To_Cliff:add_waypoint(v(154.98, -62.73), true, -1, r_to_d(-0.71), 29.2);

PM_Ger_S3_11 = patrol_manager:new("Ger_Ger_S3_11", SUnit_Ger_S3_11, Alliance_Rom:armies(), 80);
PM_Ger_S3_11:add_waypoint(v(106.50, -5.04), false, -1, r_to_d(5.26), 24.31);

PM_Ger_S3_12 = patrol_manager:new("Ger_Ger_S3_12", SUnit_Ger_S3_12, Alliance_Rom:armies(), 80);
PM_Ger_S3_12:add_waypoint(v(84.74, -32.04), false, -1, r_to_d(5.40), 21.80);

PM_Ger_S3_13 = patrol_manager:new("Ger_Ger_S3_13", SUnit_Ger_S3_13, Alliance_Rom:armies(), 80);
PM_Ger_S3_13:add_waypoint(v(123.69, -9.21), false, -1, r_to_d(5.19), 25.69);

PM_Ger_S3_14 = patrol_manager:new("Ger_Ger_S3_14", SUnit_Ger_S3_14, Alliance_Rom:armies(), 80);
PM_Ger_S3_14:add_waypoint(v(149.75, 6.47), false, -1, r_to_d(5.21), 27.19);		
			





			
			
PM_Ger_M1_04 = patrol_manager:new("Ger_M1_04", SUnit_Ger_M1_04, Alliance_Rom:armies(), 70);
PM_Ger_M1_04:set_intercept_time(20000);
PM_Ger_M1_04:set_intercept_callback(function() Start_M1_Second_Attack() end);
PM_Ger_M1_04:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_M1_04, Units_Rom, true) end);
PM_Ger_M1_04:add_waypoint(v(63, -41));
			
PM_Ger_M1_05 = patrol_manager:new("Ger_M1_05", SUnit_Ger_M1_05, Alliance_Rom:armies(), 70);
PM_Ger_M1_05:set_intercept_time(20000);
PM_Ger_M1_05:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_M1_05, Units_Rom, true) end);
PM_Ger_M1_05:add_waypoint(v(108, -45));

PM_Ger_M1_06 = patrol_manager:new("Ger_M1_06", SUnit_Ger_M1_06, Alliance_Rom:armies(), 70);
PM_Ger_M1_06:set_intercept_time(20000);
PM_Ger_M1_06:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_M1_06, Units_Rom, true) end);
PM_Ger_M1_06:add_waypoint(v(63, -41), true);
			
PM_Ger_M1_07 = patrol_manager:new("Ger_M1_07", SUnit_Ger_M1_07, Alliance_Rom:armies(), 70);
PM_Ger_M1_07:set_intercept_time(20000);
PM_Ger_M1_07:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_M1_07, Units_Rom, true) end);
PM_Ger_M1_07:add_waypoint(v(108, -45), true);




BOOL_M2_Dogs_Are_Attacking = false;

PM_Ger_M2_01 = patrol_manager:new("Ger_M2_01", SUnit_Ger_M2_01, Alliance_Rom:armies(), 60);
PM_Ger_M2_01:set_stop_on_intercept();
PM_Ger_M2_01:set_completion_callback(function() BOOL_M2_Dogs_Are_Attacking = true; Train_On_Closest_Enemy(SUnit_Ger_M2_01, Units_Rom, true) end);
PM_Ger_M2_01:add_waypoint(v(125, 100), true);
PM_Ger_M2_01:add_waypoint(v(120, 0), true);

PM_Ger_M2_02 = patrol_manager:new("Ger_M2_02", SUnit_Ger_M2_02, Alliance_Rom:armies(), 60);
PM_Ger_M2_02:set_stop_on_intercept();
PM_Ger_M2_02:set_completion_callback(function() BOOL_M2_Dogs_Are_Attacking = true; Train_On_Closest_Enemy(SUnit_Ger_M2_02, Units_Rom, true) end);
PM_Ger_M2_02:add_waypoint(v(75, 80), true);
PM_Ger_M2_02:add_waypoint(v(75, 0), true);

PM_Ger_M2_03 = patrol_manager:new("Ger_M2_03", SUnit_Ger_M2_03, Alliance_Rom:armies(), 60);
PM_Ger_M2_03:set_stop_on_intercept();
PM_Ger_M2_03:set_completion_callback(function() Start_M2_Third_Attack(); BOOL_M2_Dogs_Are_Attacking = true; Train_On_Closest_Enemy(SUnit_Ger_M2_03, Units_Rom, true) end);
PM_Ger_M2_03:add_waypoint(v(125, 100), true);
PM_Ger_M2_03:add_waypoint(v(120, 0), true);

PM_Ger_M2_04 = patrol_manager:new("Ger_M2_04", SUnit_Ger_M2_04, Alliance_Rom:armies(), 60);
PM_Ger_M2_04:set_stop_on_intercept();
PM_Ger_M2_04:set_completion_callback(function() BOOL_M2_Dogs_Are_Attacking = true; Train_On_Closest_Enemy(SUnit_Ger_M2_04, Units_Rom, true) end);
PM_Ger_M2_04:add_waypoint(v(75, 80), true);
PM_Ger_M2_04:add_waypoint(v(75, 0), true);

PM_Ger_M2_05 = patrol_manager:new("Ger_M2_05", SUnit_Ger_M2_05, Alliance_Rom:armies(), 70);
PM_Ger_M2_05:set_stop_on_intercept();
PM_Ger_M2_05:set_completion_callback(function() Train_On_Closest_Enemy(SUnit_Ger_M2_05, Units_Rom, true) end);
PM_Ger_M2_05:add_waypoint(v(110, 85));

PM_Ger_M2_06 = patrol_manager:new("Ger_M2_06", SUnit_Ger_M2_06, Alliance_Rom:armies(), 40);
PM_Ger_M2_06:add_waypoint(v(125.4, 122.7), true, -1, r_to_d(-2.04), 26.48);





PM_Ger_M3_01 = patrol_manager:new("Ger_M3_01", SUnit_Ger_M3_01, Alliance_Rom:armies(), 50);
PM_Ger_M3_01:set_intercept_callback(function() bm:callback(function() Start_M3_Second_Attack() end, 5000) end);
PM_Ger_M3_01:add_waypoint(v(-8.87, 120.4), true, -1, r_to_d(2.62), 28.7);

PM_Ger_M3_02 = patrol_manager:new("Ger_M3_02", SUnit_Ger_M3_02, Alliance_Rom:armies(), 70);
PM_Ger_M3_02:add_waypoint(v(-13.69, 133.7), true, -1, r_to_d(2.67), 34.2);







--
-- Mid cutscene
--

function teleport_if_active(sunit, pos, orient, width)
	if not is_routing_or_dead(sunit.unit) then
		sunit.uc:teleport_to_location(pos, orient, width);
	end;
end;


Loc_Rom_Blockade_Cutscene_01 = {
	pre = {
		pos = v(-54.4, 174.6),
		orient = r_to_d(-1.24),
		width = 21.3
	},
	post = {
		pos = v(-99.1, 182.5),
		orient = r_to_d(-1.44),
		width = 21.6
	}
}

Loc_Rom_Blockade_Cutscene_02 = {
	pre = {
		pos = v(-32.5, 212.7),
		orient = r_to_d(-1.29),
		width = 18.6
	},
	post = {
		pos = v(-65.1, 232.2),
		orient = r_to_d(-1.33),
		width = 20.9
	}
}

Loc_Rom_Blockade_Cutscene_03 = {
	pre = {
		pos = v(-47.4, 150.7),
		orient = r_to_d(-1.29),
		width = 17.4
	},
	post = {
		pos = v(-75.7, 154.6),
		orient = r_to_d(-1.58),
		width = 16
	}
}

Loc_Rom_Blockade_Cutscene_04 = {
	pre = {
		pos = v(-37.6, 169.1),
		orient = r_to_d(-1.24),
		width = 22.2
	},
	post = {
		pos = v(-75.9, 172.6),
		orient = r_to_d(-1.58),
		width = 16
	}
}

Loc_Rom_Blockade_Cutscene_05 = {
	pre = {
		pos = v(-32.6, 191.3),
		orient = r_to_d(-1.34),
		width = 16
	},
	post = {
		pos = v(-76.5, 190.5),
		orient = r_to_d(-1.58),
		width = 15.7
	}
}

Loc_Rom_Blockade_Cutscene_06 = {
	pre = {
		pos = v(-33.8, 141.2),
		orient = r_to_d(-1.02),
		width = 13.2
	},
	post = {
		pos = v(-63.7, 154.9),
		orient = r_to_d(-1.47),
		width = 16
	}
}

Loc_Rom_Blockade_Cutscene_07 = {
	pre = {
		pos = v(-28.4, 154.3),
		orient = r_to_d(-0.86),
		width = 9.4
	},
	post = {
		pos = v(-61.8, 172.4),
		orient = r_to_d(-1.47),
		width = 15.1
	}
}

Loc_Rom_Blockade_Cutscene_08 = {
	pre = {
		pos = v(-21.9, 168.8),
		orient = r_to_d(-0.92),
		width = 17.8
	},
	post = {
		pos = v(-60.1, 189.2),
		orient = r_to_d(-1.47),
		width = 14.7
	}
}

Loc_Rom_Blockade_Cutscene_09 = {
	pre = {
		pos = v(-16.4, 127),
		orient = r_to_d(-0.71),
		width = 13.4
	},
	post = {
		pos = v(-51.8, 153.1),
		orient = r_to_d(-1.32),
		width = 15.1
	}
}

Loc_Rom_Blockade_Cutscene_10 = {
	pre = {
		pos = v(-7.04, 143.6),
		orient = r_to_d(-0.78),
		width = 18.3
	},
	post = {
		pos = v(-47.6, 169.7),
		orient = r_to_d(-1.32),
		width = 15.1
	}
	
}

Loc_Rom_Blockade_Cutscene_11 = {
	pre = {
		pos = v(-1.9, 115),
		orient = r_to_d(-0.68),
		width = 18.9
	},
	post = {
		pos = v(-43.4, 186),
		orient = r_to_d(-1.32),
		width = 14.7
	}
}


Rom_Blockade_Locations = {
	Loc_Rom_Blockade_Cutscene_01,
	Loc_Rom_Blockade_Cutscene_02,
	Loc_Rom_Blockade_Cutscene_03,
	Loc_Rom_Blockade_Cutscene_04,
	Loc_Rom_Blockade_Cutscene_05,
	Loc_Rom_Blockade_Cutscene_06,
	Loc_Rom_Blockade_Cutscene_07,
	Loc_Rom_Blockade_Cutscene_08,
	Loc_Rom_Blockade_Cutscene_09,
	Loc_Rom_Blockade_Cutscene_10,
	Loc_Rom_Blockade_Cutscene_11
};

IT_Rom_Blockade_Locations = iterator:new(Rom_Blockade_Locations);

BOOL_Rom_Army_Blockade_Cutscene_Assigned = false;

function Assign_Rom_Blockade_Cutscene()
	if BOOL_Rom_Army_Blockade_Cutscene_Assigned then
		return false;
	end;
	
	BOOL_Rom_Army_Blockade_Cutscene_Assigned = true;
	
	-- 1st sunit (general)
	SUnit_Rom_Var.tf_blockade_loc = IT_Rom_Blockade_Locations:get_next();
	
	-- 2nd sunit (cav)
	local loc = IT_Rom_Blockade_Locations:get_next();
	if not is_routing_or_dead(SUnit_Rom_02.unit) then
		SUnit_Rom_02.tf_blockade_loc = loc;
	end;
	
	-- assign rest of sunits
	for i = 3, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		
		if not is_routing_or_dead(current_sunit.unit) then
			local loc = IT_Rom_Blockade_Locations:get_next()
		
			current_sunit.tf_blockade_loc = loc;
		end; 
	end;
end;


function TF_Blockade_Teleport(sunit, loc)
	sunit.uc:teleport_to_location(loc.pos, loc.orient, loc.width);
end;


function TF_Blockade_Move(sunit, loc, move_fast)
	local move_fast = move_fast or false;
	sunit.uc:goto_location_angle_width(loc.pos, loc.orient, loc.width, move_fast);
end;



BOOL_Rom_Army_Teleported_Blockade_Cutscene_Start = false;

function Teleport_Rom_Army_Blockade_Cutscene_Start()
	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		
		if current_sunit.tf_blockade_loc then
			TF_Blockade_Teleport(current_sunit, current_sunit.tf_blockade_loc.pre);
		end;
	end;
end;


function Move_Rom_Army_Blockade_Cutscene()
	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		
		if current_sunit.tf_blockade_loc then
			TF_Blockade_Move(current_sunit, current_sunit.tf_blockade_loc.post);
		end;
	end;
end;


function Teleport_Rom_Army_Blockade_Start()
	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		
		if current_sunit.tf_blockade_loc then
			TF_Blockade_Teleport(current_sunit, current_sunit.tf_blockade_loc.post);
		end;
	end;
end;





       







--
-- Escape
--


PM_Rom_Var_Escape = patrol_manager:new("Rom_01_Escape", SUnit_Rom_Var, Alliance_Ger:armies(), 0);
PM_Rom_Var_Escape:set_completion_callback(function() Withdraw_Roman_General() end);
PM_Rom_Var_Escape:add_waypoint(v(-103, 248), true);
PM_Rom_Var_Escape:add_waypoint(v(-147, 350), true);
PM_Rom_Var_Escape:add_waypoint(v(-290, 436), true);
PM_Rom_Var_Escape:add_waypoint(v(-390, 570), true);
PM_Rom_Var_Escape:add_waypoint(v(-433, 671), true);
PM_Rom_Var_Escape:add_waypoint(v(-420, 750), true);
PM_Rom_Var_Escape:add_waypoint(v(-377, 811), true);
PM_Rom_Var_Escape:add_waypoint(v(-395, 967), true);

PM_Ger_AR_01_Escape = patrol_manager:new("Ger_AR_01_Escape", SUnit_Ger_AR_01, Alliance_Rom:armies(), 0);
PM_Ger_AR_01_Escape:add_waypoint(SUnit_Rom_Var.unit, true);

PM_Ger_AR_02_Escape = patrol_manager:new("Ger_AR_02_Escape", SUnit_Ger_AR_02, Alliance_Rom:armies(), 0);
PM_Ger_AR_02_Escape:add_waypoint(SUnit_Rom_Var.unit, true);

PM_Ger_AR_03_Escape = patrol_manager:new("Ger_AR_03_Escape", SUnit_Ger_AR_03, Alliance_Rom:armies(), 0);
PM_Ger_AR_03_Escape:add_waypoint(SUnit_Rom_Var.unit, true);

PM_Ger_AR_04_Escape = patrol_manager:new("Ger_AR_04_Escape", SUnit_Ger_AR_04, Alliance_Rom:armies(), 0);
PM_Ger_AR_04_Escape:add_waypoint(SUnit_Rom_Var.unit, true);

PM_Ger_AR_05_Escape = patrol_manager:new("Ger_AR_05_Escape", SUnit_Ger_AR_05, Alliance_Rom:armies(), 0);
PM_Ger_AR_05_Escape:add_waypoint(SUnit_Rom_Var.unit, true);

function Withdraw_Roman_General()
	bm:out("Withdrawing Roman General");

	SUnit_Rom_Var.uc:withdraw(true);

	bm:callback(
		function()
			PM_Ger_AR_01_Escape:stop();
			PM_Ger_AR_02_Escape:stop();
			PM_Ger_AR_03_Escape:stop();
			PM_Ger_AR_04_Escape:stop();
			PM_Ger_AR_05_Escape:stop();
			
			SUnit_Ger_AR_01.uc:withdraw(true);
			SUnit_Ger_AR_02.uc:withdraw(true);
			SUnit_Ger_AR_03.uc:withdraw(true);
			SUnit_Ger_AR_04.uc:withdraw(true);
			SUnit_Ger_AR_05.uc:withdraw(true);
		end,
		2000
	);
end;







POS_Ger_F1_01_Blockade = v(-301.5, 49.79);
Orient_Ger_F1_01_Blockade = r_to_d(0.83);
Width_Ger_F1_01_Blockade = 36.7;

POS_Ger_F1_02_Blockade = v(-315.5, 123.7);
Orient_Ger_F1_02_Blockade = r_to_d(1.49);
Width_Ger_F1_02_Blockade = 16.9;

POS_Ger_F1_03_Blockade = v(-313.8, 103.9);
Orient_Ger_F1_03_Blockade = r_to_d(1.49);
Width_Ger_F1_03_Blockade = 16.9;

POS_Ger_F1_04_Blockade = v(-230.9, 9.8);
Orient_Ger_F1_04_Blockade = r_to_d(0.04);
Width_Ger_F1_04_Blockade = 17.06;

POS_Ger_F1_05_Blockade = v(-274.65, 20.56);
Orient_Ger_F1_05_Blockade = r_to_d(0.83);
Width_Ger_F1_05_Blockade = 36.7;

PM_Ger_F1_01_Blockade = patrol_manager:new("Ger_F1_01_Blockade", SUnit_Ger_F1_01, Alliance_Rom:armies(), 50);
PM_Ger_F1_01_Blockade:set_intercept_callback(function() Start_Berserker_March_Delayed(SUnit_Ger_F1_01.name .. " approached") end);
PM_Ger_F1_01_Blockade:add_waypoint(POS_Ger_F1_01_Blockade, true, -1, Orient_Ger_F1_01_Blockade, Width_Ger_F1_01_Blockade);

PM_Ger_F1_02_Blockade = patrol_manager:new("Ger_F1_02_Blockade", SUnit_Ger_F1_02, Alliance_Rom:armies(), 65);
PM_Ger_F1_02_Blockade:set_intercept_callback(function() Start_Berserker_March_Delayed(SUnit_Ger_F1_02.name .. " approached") end);
PM_Ger_F1_02_Blockade:add_waypoint(POS_Ger_F1_02_Blockade, true, -1, Orient_Ger_F1_02_Blockade, Width_Ger_F1_02_Blockade);

PM_Ger_F1_03_Blockade = patrol_manager:new("Ger_F1_03_Blockade", SUnit_Ger_F1_03, Alliance_Rom:armies(), 65);
PM_Ger_F1_03_Blockade:set_intercept_callback(function() Start_Berserker_March_Delayed(SUnit_Ger_F1_03.name .. " approached") end);
PM_Ger_F1_03_Blockade:add_waypoint(POS_Ger_F1_03_Blockade, true, -1, Orient_Ger_F1_03_Blockade, Width_Ger_F1_03_Blockade);

PM_Ger_F1_04_Blockade = patrol_manager:new("Ger_F1_04_Blockade", SUnit_Ger_F1_04, Alliance_Rom:armies(), 65);
PM_Ger_F1_04_Blockade:set_intercept_callback(function() Start_Berserker_March_Delayed(SUnit_Ger_F1_04.name .. " approached") end);
PM_Ger_F1_04_Blockade:add_waypoint(POS_Ger_F1_04_Blockade, true, -1, Orient_Ger_F1_04_Blockade, Width_Ger_F1_04_Blockade);

PM_Ger_F1_05_Blockade = patrol_manager:new("Ger_F1_05_Blockade", SUnit_Ger_F1_05, Alliance_Rom:armies(), 50);
PM_Ger_F1_05_Blockade:set_intercept_callback(function() Start_Berserker_March_Delayed(SUnit_Ger_F1_05.name .. " approached") end);
PM_Ger_F1_05_Blockade:add_waypoint(POS_Ger_F1_05_Blockade, true, -1, Orient_Ger_F1_05_Blockade, Width_Ger_F1_05_Blockade);

function Advance_Blockade()
	-- move final blockade forward
	Show_Units(SUnit_Ger_F1_01.uc);
	Show_Units(SUnit_Ger_F1_02.uc);
	Show_Units(SUnit_Ger_F1_03.uc);
	Show_Units(SUnit_Ger_F1_04.uc);
	Show_Units(SUnit_Ger_F1_05.uc);

	PM_Ger_F1_01_Blockade:start();
	PM_Ger_F1_02_Blockade:start();
	PM_Ger_F1_03_Blockade:start();
	PM_Ger_F1_04_Blockade:start();
	PM_Ger_F1_05_Blockade:start();
end;

function Teleport_Blockade()
	SUnit_Ger_F1_01.uc:goto_location_angle_width(POS_Ger_F1_01_Blockade, Orient_Ger_F1_01_Blockade, Width_Ger_F1_01_Blockade);
	SUnit_Ger_F1_02.uc:goto_location_angle_width(POS_Ger_F1_02_Blockade, Orient_Ger_F1_02_Blockade, Width_Ger_F1_02_Blockade);
	SUnit_Ger_F1_03.uc:goto_location_angle_width(POS_Ger_F1_03_Blockade, Orient_Ger_F1_03_Blockade, Width_Ger_F1_03_Blockade);
	SUnit_Ger_F1_04.uc:goto_location_angle_width(POS_Ger_F1_04_Blockade, Orient_Ger_F1_04_Blockade, Width_Ger_F1_04_Blockade);
end;



--
-- Berserker attack
--

Pos_Ger_F2_01_Berserker_Attack_Start = v(-100.019,275.624)
Orient_Ger_F2_01_Berserker_Attack_Start = r_to_d(-1.9192)
Width_Ger_F2_01_Berserker_Attack_Start = 9.71396

Pos_Ger_F2_02_Berserker_Attack_Start = v(-104.338,286.765)
Orient_Ger_F2_02_Berserker_Attack_Start = r_to_d(-1.97548)
Width_Ger_F2_02_Berserker_Attack_Start = 9.66917

Pos_Ger_F2_03_Berserker_Attack_Start = v(-109.005,298.023)
Orient_Ger_F2_03_Berserker_Attack_Start = r_to_d(-1.95621)
Width_Ger_F2_03_Berserker_Attack_Start = 9.81078

Pos_Ger_F2_04_Berserker_Attack_Start = v(-151.339,366.294)
Orient_Ger_F2_04_Berserker_Attack_Start = r_to_d(-2.38496)
Width_Ger_F2_04_Berserker_Attack_Start = 13.2684

Pos_Ger_F2_05_Berserker_Attack_Start = v(-161.532,375.805)
Orient_Ger_F2_05_Berserker_Attack_Start = r_to_d(-2.3909)
Width_Ger_F2_05_Berserker_Attack_Start = 12.1527

Pos_Ger_F2_06_Berserker_Attack_Start = v(-171.357,385.112)
Orient_Ger_F2_06_Berserker_Attack_Start = r_to_d(-2.33836)
Width_Ger_F2_06_Berserker_Attack_Start = 12.1291

Pos_Ger_F2_07_Berserker_Attack_Start = v(-92.333,262.071)
Orient_Ger_F2_07_Berserker_Attack_Start = r_to_d(-1.99264)
Width_Ger_F2_07_Berserker_Attack_Start = 18.7701

Pos_Ger_F2_08_Berserker_Attack_Start = v(-87.6749,299.504)
Orient_Ger_F2_08_Berserker_Attack_Start = r_to_d(-1.9633)
Width_Ger_F2_08_Berserker_Attack_Start = 55.8995

Pos_Ger_F2_09_Berserker_Attack_Start = v(-150.788,387.654)
Orient_Ger_F2_09_Berserker_Attack_Start = r_to_d(-2.40432)
Width_Ger_F2_09_Berserker_Attack_Start = 51.44

Pos_Ger_F2_10_Berserker_Attack_Start = v(-115.141,317.392)
Orient_Ger_F2_10_Berserker_Attack_Start = r_to_d(-1.9355)
Width_Ger_F2_10_Berserker_Attack_Start = 29.1247

Pos_Ger_F2_11_Berserker_Attack_Start = v(-134.74,348.524)
Orient_Ger_F2_11_Berserker_Attack_Start = r_to_d(-2.20951)
Width_Ger_F2_11_Berserker_Attack_Start = 30.387

Pos_Ger_F2_12_Berserker_Attack_Start = v(-192.452,399.971)
Orient_Ger_F2_12_Berserker_Attack_Start = r_to_d(-2.59923)
Width_Ger_F2_12_Berserker_Attack_Start = 32.4043

PM_Ger_F2_01_Berserker_Attack_Start = patrol_manager:new("Ger_F2_01_Berserker_Attack_Start", SUnit_Ger_F2_01, Alliance_Rom:armies(), 0);
PM_Ger_F2_01_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_01_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_01_Berserker_Attack_Start:set_completion_callback(
	function() 
		bm:watch(function() return not SUnit_Ger_F2_01.unit:is_moving() end, 0, function() SUnit_Ger_F2_01.uc:start_taunting() end);
		Berserkers_In_Position() 
	end
);
PM_Ger_F2_01_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_01_Berserker_Attack_Start, false, 1000, Orient_Ger_F2_01_Berserker_Attack_Start, Width_Ger_F2_01_Berserker_Attack_Start);

PM_Ger_F2_02_Berserker_Attack_Start = patrol_manager:new("Ger_F2_02_Berserker_Attack_Start", SUnit_Ger_F2_02, Alliance_Rom:armies(), 20);
PM_Ger_F2_02_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_02_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_02.unit:is_moving() end, 0, function() SUnit_Ger_F2_02.uc:start_taunting() end) end);
PM_Ger_F2_02_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_02_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_02_Berserker_Attack_Start, false, 0, Orient_Ger_F2_02_Berserker_Attack_Start, Width_Ger_F2_02_Berserker_Attack_Start);

PM_Ger_F2_03_Berserker_Attack_Start = patrol_manager:new("Ger_F2_03_Berserker_Attack_Start", SUnit_Ger_F2_03, Alliance_Rom:armies(), 20);
PM_Ger_F2_03_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_03_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_03.unit:is_moving() end, 0, function() SUnit_Ger_F2_03.uc:start_taunting() end) end);
PM_Ger_F2_03_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_03_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_03_Berserker_Attack_Start, false, 0, Orient_Ger_F2_03_Berserker_Attack_Start, Width_Ger_F2_03_Berserker_Attack_Start);

PM_Ger_F2_04_Berserker_Attack_Start = patrol_manager:new("Ger_F2_04_Berserker_Attack_Start", SUnit_Ger_F2_04, Alliance_Rom:armies(), 20);
PM_Ger_F2_04_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_04_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_04.unit:is_moving() end, 0, function() SUnit_Ger_F2_04.uc:start_taunting() end) end);
PM_Ger_F2_04_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_04_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_04_Berserker_Attack_Start, false, 0, Orient_Ger_F2_04_Berserker_Attack_Start, Width_Ger_F2_04_Berserker_Attack_Start);

PM_Ger_F2_05_Berserker_Attack_Start = patrol_manager:new("Ger_F2_05_Berserker_Attack_Start", SUnit_Ger_F2_05, Alliance_Rom:armies(), 20);
PM_Ger_F2_05_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_05_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_05.unit:is_moving() end, 0, function() SUnit_Ger_F2_02.uc:start_taunting() end) end);
PM_Ger_F2_05_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_05_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_05_Berserker_Attack_Start, false, 0, Orient_Ger_F2_05_Berserker_Attack_Start, Width_Ger_F2_05_Berserker_Attack_Start);

PM_Ger_F2_06_Berserker_Attack_Start = patrol_manager:new("Ger_F2_06_Berserker_Attack_Start", SUnit_Ger_F2_06, Alliance_Rom:armies(), 20);
PM_Ger_F2_06_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_06_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_06.unit:is_moving() end, 0, function() SUnit_Ger_F2_06.uc:start_taunting() end) end);
PM_Ger_F2_06_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_06_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_06_Berserker_Attack_Start, false, 0, Orient_Ger_F2_06_Berserker_Attack_Start, Width_Ger_F2_06_Berserker_Attack_Start);

PM_Ger_F2_07_Berserker_Attack_Start = patrol_manager:new("Ger_F2_07_Berserker_Attack_Start", SUnit_Ger_F2_07, Alliance_Rom:armies(), 20);
PM_Ger_F2_07_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_07_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_07.unit:is_moving() end, 0, function() SUnit_Ger_F2_07.uc:start_taunting() end) end);
PM_Ger_F2_07_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_07_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_07_Berserker_Attack_Start, false, 0, Orient_Ger_F2_07_Berserker_Attack_Start, Width_Ger_F2_07_Berserker_Attack_Start);

PM_Ger_F2_08_Berserker_Attack_Start = patrol_manager:new("Ger_F2_08_Berserker_Attack_Start", SUnit_Ger_F2_08, Alliance_Rom:armies(), 20);
PM_Ger_F2_08_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_08_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_08.unit:is_moving() end, 0, function() SUnit_Ger_F2_08.uc:start_taunting() end) end);
PM_Ger_F2_08_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_08_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_08_Berserker_Attack_Start, false, 0, Orient_Ger_F2_08_Berserker_Attack_Start, Width_Ger_F2_08_Berserker_Attack_Start);

PM_Ger_F2_09_Berserker_Attack_Start = patrol_manager:new("Ger_F2_09_Berserker_Attack_Start", SUnit_Ger_F2_09, Alliance_Rom:armies(), 20);
PM_Ger_F2_09_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_09_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_09.unit:is_moving() end, 0, function() SUnit_Ger_F2_09.uc:start_taunting() end) end);
PM_Ger_F2_09_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_09_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_09_Berserker_Attack_Start, false, 0, Orient_Ger_F2_09_Berserker_Attack_Start, Width_Ger_F2_09_Berserker_Attack_Start);

PM_Ger_F2_10_Berserker_Attack_Start = patrol_manager:new("Ger_F2_10_Berserker_Attack_Start", SUnit_Ger_F2_10, Alliance_Rom:armies(), 20);
PM_Ger_F2_10_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_10_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_10.unit:is_moving() end, 0, function() SUnit_Ger_F2_10.uc:start_taunting() end) end);
PM_Ger_F2_10_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_10_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_10_Berserker_Attack_Start, false, 0, Orient_Ger_F2_10_Berserker_Attack_Start, Width_Ger_F2_10_Berserker_Attack_Start);

PM_Ger_F2_11_Berserker_Attack_Start = patrol_manager:new("Ger_F2_11_Berserker_Attack_Start", SUnit_Ger_F2_11, Alliance_Rom:armies(), 20);
PM_Ger_F2_11_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_11_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_11.unit:is_moving() end, 0, function() SUnit_Ger_F2_11.uc:start_taunting() end) end);
PM_Ger_F2_11_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_11_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_11_Berserker_Attack_Start, false, 0, Orient_Ger_F2_11_Berserker_Attack_Start, Width_Ger_F2_11_Berserker_Attack_Start);

PM_Ger_F2_12_Berserker_Attack_Start = patrol_manager:new("Ger_F2_12_Berserker_Attack_Start", SUnit_Ger_F2_12, Alliance_Rom:armies(), 20);
PM_Ger_F2_12_Berserker_Attack_Start:set_intercept_callback(function() Berserkers_In_Position(true) end);
PM_Ger_F2_12_Berserker_Attack_Start:set_completion_callback(function() bm:watch(function() return not SUnit_Ger_F2_12.unit:is_moving() end, 0, function() SUnit_Ger_F2_12.uc:start_taunting() end) end);
PM_Ger_F2_12_Berserker_Attack_Start:set_waypoint_threshold(10);
PM_Ger_F2_12_Berserker_Attack_Start:add_waypoint(Pos_Ger_F2_12_Berserker_Attack_Start, false, 0, Orient_Ger_F2_12_Berserker_Attack_Start, Width_Ger_F2_12_Berserker_Attack_Start);

--
-- Exiting Battlefield
--


-- final guard
PM_Ger_F3_01 = patrol_manager:new("Ger_F3_01", SUnit_Ger_F3_01, Alliance_Rom:armies(), 140);
PM_Ger_F3_01:set_completion_callback(function() bm:callback(function() PM_Ger_F3_01_Guard:start(); SUnit_Ger_F3_01.uc:start_taunting() end, 10000) end);
PM_Ger_F3_01:set_waypoint_threshold(10);
PM_Ger_F3_01:add_waypoint(v(-522.5, -78.9), true, 0, r_to_d(0.84), 20);

PM_Ger_F3_01_Guard = patrol_manager:new("Ger_F3_01_Guard", SUnit_Ger_F3_01, Alliance_Rom:armies(), 140);
PM_Ger_F3_01_Guard:add_waypoint(v(-522.5, -78.9), true, -1, r_to_d(0.84), 20);

PM_Ger_F3_08 = patrol_manager:new("Ger_F3_08", SUnit_Ger_F3_08, Alliance_Rom:armies(), 140);
PM_Ger_F3_08:set_completion_callback(function() bm:callback(function() PM_Ger_F3_08_Guard:start(); SUnit_Ger_F3_08.uc:start_taunting() end, 10000) end);
PM_Ger_F3_08:set_waypoint_threshold(10);
PM_Ger_F3_08:add_waypoint(v(-533.23, -67.06), true, 0, r_to_d(0.85), 8.7);

PM_Ger_F3_08_Guard = patrol_manager:new("Ger_F3_08_Guard", SUnit_Ger_F3_08, Alliance_Rom:armies(), 140);
PM_Ger_F3_08_Guard:add_waypoint(v(-533.23, -67.06), true, -1, r_to_d(0.85), 8.7);

-- other attacks
PM_Ger_F3_03 = patrol_manager:new("Ger_F3_03", SUnit_Ger_F3_03, Alliance_Rom:armies(), 50);
PM_Ger_F3_03:add_waypoint(v(-400, 120), false, -1);

PM_Ger_F3_04 = patrol_manager:new("Ger_F3_04", SUnit_Ger_F3_04, Alliance_Rom:armies(), 50);
PM_Ger_F3_04:add_waypoint(v(-430, 70), true, -1);

PM_Ger_F3_05 = patrol_manager:new("Ger_F3_05", SUnit_Ger_F3_05, Alliance_Rom:armies(), 60);
PM_Ger_F3_05:add_waypoint(v(-520, 6), true, -1);

PM_Ger_F4_01 = patrol_manager:new("Ger_F4_01", SUnit_Ger_F4_01, Alliance_Rom:armies(), 75);
PM_Ger_F4_01:add_waypoint(v(-405, -60), true, -1);

PM_Ger_F4_02 = patrol_manager:new("Ger_F4_02", SUnit_Ger_F4_02, Alliance_Rom:armies(), 50);
PM_Ger_F4_02:add_waypoint(v(-421, -110), true, -1, r_to_d(-0.77), 34.6);


Area_Finish = convex_area:new(
	{
		v(-570, -50),
		v(-500, -125),
		v(-1100, -900),
		v(-1100, -120)
	}
);



--
-- Intro Battle
--

Intro_Path_01 = v(900, -582);
Intro_Path_02 = v(876, -570);
Intro_Path_03 = v(856, -545);
Intro_Path_04 = v(835, -513);
Intro_Path_05 = v(797, -444);
Intro_Path_06 = v(772, -387);
Intro_Path_07 = v(753, -356);
Intro_Path_08 = v(736, -338);
Intro_Path_09 = v(708, -313);
Intro_Path_10 = v(677, -293);
Intro_Path_11 = v(652, -286);
Intro_Path_12 = v(612, -283);
Intro_Path_13 = v(575, -280);
Intro_Path_14 = v(546, -264);
Intro_Path_15 = v(530, -246);
Intro_Path_16 = v(520, -230);
Intro_Path_17 = v(515, -205);
Intro_Path_18 = v(503, -189);
Intro_Path_19 = v(486, -178);
Intro_Path_20 = v(451, -172);
Intro_Path_21 = v(411, -156);
Intro_Path_22 = v(384, -129);
Intro_Path_23 = v(332, -80);
Intro_Path_24 = v(286, -48);

Intro_Path = {
	Intro_Path_01,
	Intro_Path_02,
	Intro_Path_03,
	Intro_Path_04,
	Intro_Path_05,
	Intro_Path_06,
	Intro_Path_07,
	Intro_Path_08,
	Intro_Path_09,
	Intro_Path_10,
	Intro_Path_11,
	Intro_Path_12,
	Intro_Path_13,
	Intro_Path_14,
	Intro_Path_15,
	Intro_Path_16,
	Intro_Path_17,
	Intro_Path_18,
	Intro_Path_19,
	Intro_Path_20,
	Intro_Path_21,
	Intro_Path_22,
	Intro_Path_23,
	Intro_Path_24
};

function Stop_Intro_Patrols()
	if BOOL_Rom_Intro_Patrol_01_Active then
		Stop_Rom_Intro_Patrol_01();
	end;
	
	if BOOL_Rom_Intro_Patrol_02_Active then
		Stop_Rom_Intro_Patrol_02();
	end;
end;

PM_Rom_01_Intro_01 = patrol_manager:new("Rom_01_Intro_01", SUnit_Rom_01, Alliance_Ger:armies(), 0);

for i = 6, #Intro_Path do
	PM_Rom_01_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_02_Intro_01 = patrol_manager:new("Rom_02_Intro_01", SUnit_Rom_02, Alliance_Ger:armies(), 0);

for i = 5, #Intro_Path do
	PM_Rom_02_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_03_Intro_01 = patrol_manager:new("Rom_03_Intro_01", SUnit_Rom_03, Alliance_Ger:armies(), 0);

for i = 8, #Intro_Path do
	PM_Rom_03_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_04_Intro_01 = patrol_manager:new("Rom_04_Intro_01", SUnit_Rom_04, Alliance_Ger:armies(), 0);

for i = 7, #Intro_Path do
	PM_Rom_04_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_05_Intro_01 = patrol_manager:new("Rom_05_Intro_01", SUnit_Rom_05, Alliance_Ger:armies(), 0);

for i = 7, #Intro_Path do
	PM_Rom_05_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_06_Intro_01 = patrol_manager:new("Rom_06_Intro_01", SUnit_Rom_06, Alliance_Ger:armies(), 0);

for i = 5, #Intro_Path do
	PM_Rom_06_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_07_Intro_01 = patrol_manager:new("Rom_07_Intro_01", SUnit_Rom_07, Alliance_Ger:armies(), 0);

for i = 5, #Intro_Path do
	PM_Rom_07_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_08_Intro_01 = patrol_manager:new("Rom_08_Intro_01", SUnit_Rom_08, Alliance_Ger:armies(), 0);

for i = 4, #Intro_Path do
	PM_Rom_08_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_09_Intro_01 = patrol_manager:new("Rom_09_Intro_01", SUnit_Rom_09, Alliance_Ger:armies(), 0);

for i = 3, #Intro_Path do
	PM_Rom_09_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_10_Intro_01 = patrol_manager:new("Rom_10_Intro_01", SUnit_Rom_10, Alliance_Ger:armies(), 0);

for i = 2, #Intro_Path do
	PM_Rom_10_Intro_01:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_11_Intro_01 = patrol_manager:new("Rom_11_Intro_01", SUnit_Rom_11, Alliance_Ger:armies(), 0);

for i = 1, #Intro_Path do
	PM_Rom_11_Intro_01:add_waypoint(Intro_Path[i], false);
end;

PM_Rom_AR_Intro_01 = patrol_manager:new("Rom_AR_Intro_01", SUnit_Rom_AR, Alliance_Ger:armies(), 0);

for i = 9, #Intro_Path do
	PM_Rom_AR_Intro_01:add_waypoint(Intro_Path[i], false);
end;


Pos_Rom_01_Intro_Patrol_01 = v(798.387,-445.932)
Orient_Rom_01_Intro_Patrol_01 = r_to_d(-0.462112)
Width_Rom_01_Intro_Patrol_01 = 12.8423

Pos_Rom_02_Intro_Patrol_01 = v(810.195,-468.827)
Orient_Rom_02_Intro_Patrol_01 = r_to_d(-0.529032)
Width_Rom_02_Intro_Patrol_01 = 12.8545

Pos_Rom_03_Intro_Patrol_01 = v(753.083,-357.825)
Orient_Rom_03_Intro_Patrol_01 = r_to_d(-0.638711)
Width_Rom_03_Intro_Patrol_01 = 8.58092

Pos_Rom_04_Intro_Patrol_01 = v(765.899,-376.935)
Orient_Rom_04_Intro_Patrol_01 = r_to_d(-0.545426)
Width_Rom_04_Intro_Patrol_01 = 7.66181

Pos_Rom_05_Intro_Patrol_01 = v(777.42,-400.64)
Orient_Rom_05_Intro_Patrol_01 = r_to_d(-0.382345)
Width_Rom_05_Intro_Patrol_01 = 7.70005

Pos_Rom_06_Intro_Patrol_01 = v(825.872,-494.967)
Orient_Rom_06_Intro_Patrol_01 = r_to_d(-0.477547)
Width_Rom_06_Intro_Patrol_01 = 8.56557

Pos_Rom_07_Intro_Patrol_01 = v(837.652,-514.861)
Orient_Rom_07_Intro_Patrol_01 = r_to_d(-0.55904)
Width_Rom_07_Intro_Patrol_01 = 8.5601

Pos_Rom_08_Intro_Patrol_01 = v(850.31,-536.099)
Orient_Rom_08_Intro_Patrol_01 = r_to_d(-0.525676)
Width_Rom_08_Intro_Patrol_01 = 7.69994

Pos_Rom_09_Intro_Patrol_01 = v(880.552,-570.52)
Orient_Rom_09_Intro_Patrol_01 = r_to_d(-0.859892)
Width_Rom_09_Intro_Patrol_01 = 8.62049

Pos_Rom_10_Intro_Patrol_01 = v(902.787,-581.163)
Orient_Rom_10_Intro_Patrol_01 = r_to_d(-1.35633)
Width_Rom_10_Intro_Patrol_01 = 8.48883

Pos_Rom_11_Intro_Patrol_01 = v(929.238,-582.199)
Orient_Rom_11_Intro_Patrol_01 = r_to_d(-1.63733)
Width_Rom_11_Intro_Patrol_01 = 8.70012

Pos_Rom_AR_Intro_Patrol_01 = v(738.1, -340.36)
Orient_Rom_AR_Intro_Patrol_01 = r_to_d(-0.75)
Width_Rom_AR_Intro_Patrol_01 = 12


Roman_Intro_Walk_Speed_Modifier = 1.5;

BOOL_Rom_Intro_Patrol_01_Active = false;

function Rom_Teleport_To_Intro_Patrol_01()
	Stop_Intro_Patrols();

	BOOL_Rom_Intro_Patrol_01_Active = true;
	
	SUnit_Rom_01.uc:teleport_to_location(Pos_Rom_01_Intro_Patrol_01, Orient_Rom_01_Intro_Patrol_01, Width_Rom_01_Intro_Patrol_01);
	SUnit_Rom_02.uc:teleport_to_location(Pos_Rom_02_Intro_Patrol_01, Orient_Rom_02_Intro_Patrol_01, Width_Rom_02_Intro_Patrol_01);
	SUnit_Rom_03.uc:teleport_to_location(Pos_Rom_03_Intro_Patrol_01, Orient_Rom_03_Intro_Patrol_01, Width_Rom_03_Intro_Patrol_01);
	SUnit_Rom_04.uc:teleport_to_location(Pos_Rom_04_Intro_Patrol_01, Orient_Rom_04_Intro_Patrol_01, Width_Rom_04_Intro_Patrol_01);
	SUnit_Rom_05.uc:teleport_to_location(Pos_Rom_05_Intro_Patrol_01, Orient_Rom_05_Intro_Patrol_01, Width_Rom_05_Intro_Patrol_01);
	SUnit_Rom_06.uc:teleport_to_location(Pos_Rom_06_Intro_Patrol_01, Orient_Rom_06_Intro_Patrol_01, Width_Rom_06_Intro_Patrol_01);
	SUnit_Rom_07.uc:teleport_to_location(Pos_Rom_07_Intro_Patrol_01, Orient_Rom_07_Intro_Patrol_01, Width_Rom_07_Intro_Patrol_01);
	SUnit_Rom_08.uc:teleport_to_location(Pos_Rom_08_Intro_Patrol_01, Orient_Rom_08_Intro_Patrol_01, Width_Rom_08_Intro_Patrol_01);
	SUnit_Rom_09.uc:teleport_to_location(Pos_Rom_09_Intro_Patrol_01, Orient_Rom_09_Intro_Patrol_01, Width_Rom_09_Intro_Patrol_01);
	SUnit_Rom_10.uc:teleport_to_location(Pos_Rom_10_Intro_Patrol_01, Orient_Rom_10_Intro_Patrol_01, Width_Rom_10_Intro_Patrol_01);
	SUnit_Rom_11.uc:teleport_to_location(Pos_Rom_11_Intro_Patrol_01, Orient_Rom_11_Intro_Patrol_01, Width_Rom_11_Intro_Patrol_01);
	SUnit_Rom_AR.uc:teleport_to_location(Pos_Rom_AR_Intro_Patrol_01, Orient_Rom_AR_Intro_Patrol_01, Width_Rom_AR_Intro_Patrol_01);
	
	bm:callback(
		function()
			PM_Rom_01_Intro_01:set_debug_all();
			
			PM_Rom_01_Intro_01:set_walk_speed(Roman_Intro_Walk_Speed_Modifier);
			PM_Rom_02_Intro_01:set_walk_speed(Roman_Intro_Walk_Speed_Modifier);
			PM_Rom_03_Intro_01:set_walk_speed(1);
			PM_Rom_04_Intro_01:set_walk_speed(1);
			PM_Rom_05_Intro_01:set_walk_speed(1);
			PM_Rom_06_Intro_01:set_walk_speed(Roman_Intro_Walk_Speed_Modifier);
			PM_Rom_07_Intro_01:set_walk_speed(Roman_Intro_Walk_Speed_Modifier);
			PM_Rom_08_Intro_01:set_walk_speed(Roman_Intro_Walk_Speed_Modifier);
			PM_Rom_09_Intro_01:set_walk_speed(Roman_Intro_Walk_Speed_Modifier);
			PM_Rom_10_Intro_01:set_walk_speed(Roman_Intro_Walk_Speed_Modifier);
			PM_Rom_11_Intro_01:set_walk_speed(Roman_Intro_Walk_Speed_Modifier);
			PM_Rom_AR_Intro_01:set_walk_speed(1.9);
		
			PM_Rom_01_Intro_01:start();
			PM_Rom_02_Intro_01:start();
			PM_Rom_03_Intro_01:start();
			PM_Rom_04_Intro_01:start();
			PM_Rom_05_Intro_01:start();
			PM_Rom_06_Intro_01:start();
			PM_Rom_07_Intro_01:start();
			PM_Rom_08_Intro_01:start();
			PM_Rom_09_Intro_01:start();
			PM_Rom_10_Intro_01:start();
			PM_Rom_11_Intro_01:start();
			PM_Rom_AR_Intro_01:start();
		end,
		1000,
		"Roman_Intro_Teleport"
	);
end;


function Stop_Rom_Intro_Patrol_01()
	BOOL_Rom_Intro_Patrol_01_Active = false;
	
	PM_Rom_01_Intro_01:stop();
	PM_Rom_02_Intro_01:stop();
	PM_Rom_03_Intro_01:stop();
	PM_Rom_04_Intro_01:stop();
	PM_Rom_05_Intro_01:stop();
	PM_Rom_06_Intro_01:stop();
	PM_Rom_07_Intro_01:stop();
	PM_Rom_08_Intro_01:stop();
	PM_Rom_09_Intro_01:stop();
	PM_Rom_10_Intro_01:stop();
	PM_Rom_11_Intro_01:stop();
	PM_Rom_AR_Intro_01:stop();
end;


BOOL_Roman_Arminius_Hidden = false;

function Hide_Roman_Arminius()
	if not BOOL_Roman_Arminius_Hidden then
		BOOL_Roman_Arminius_Hidden = true;
		
		SUnit_Rom_AR.uc:teleport_to_location(v(-800, 900), 0, 15);
		PM_Rom_AR_Intro_01:stop();
		
		SUnit_Rom_AR.uc:kill();
		SUnit_Rom_AR.uc:change_enabled(false);
		SUnit_Rom_AR.uc:set_invisible_to_all(true);
	end;
end;











PM_Rom_01_Intro_02 = patrol_manager:new("Rom_01_Intro_02", SUnit_Rom_01, Alliance_Ger:armies(), 0);

for i = 13, #Intro_Path do
	PM_Rom_01_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_02_Intro_02 = patrol_manager:new("Rom_02_Intro_02", SUnit_Rom_02, Alliance_Ger:armies(), 0);

for i = 13, #Intro_Path do
	PM_Rom_02_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_03_Intro_02 = patrol_manager:new("Rom_03_Intro_02", SUnit_Rom_03, Alliance_Ger:armies(), 0);

for i = 17, #Intro_Path do
	PM_Rom_03_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_04_Intro_02 = patrol_manager:new("Rom_04_Intro_02", SUnit_Rom_04, Alliance_Ger:armies(), 0);

for i = 15, #Intro_Path do
	PM_Rom_04_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_05_Intro_02 = patrol_manager:new("Rom_05_Intro_02", SUnit_Rom_05, Alliance_Ger:armies(), 0);

for i = 14, #Intro_Path do
	PM_Rom_05_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_06_Intro_02 = patrol_manager:new("Rom_06_Intro_02", SUnit_Rom_06, Alliance_Ger:armies(), 0);

for i = 11, #Intro_Path do
	PM_Rom_06_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_07_Intro_02 = patrol_manager:new("Rom_07_Intro_02", SUnit_Rom_07, Alliance_Ger:armies(), 0);

for i = 11, #Intro_Path do
	PM_Rom_07_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_08_Intro_02 = patrol_manager:new("Rom_08_Intro_02", SUnit_Rom_08, Alliance_Ger:armies(), 0);

for i = 9, #Intro_Path do
	PM_Rom_08_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_09_Intro_02 = patrol_manager:new("Rom_09_Intro_02", SUnit_Rom_09, Alliance_Ger:armies(), 0);

for i = 8, #Intro_Path do
	PM_Rom_09_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_10_Intro_02 = patrol_manager:new("Rom_10_Intro_02", SUnit_Rom_10, Alliance_Ger:armies(), 0);

for i = 7, #Intro_Path do
	PM_Rom_10_Intro_02:add_waypoint(Intro_Path[i], false);
end;


PM_Rom_11_Intro_02 = patrol_manager:new("Rom_11_Intro_02", SUnit_Rom_11, Alliance_Ger:armies(), 0);

for i = 6, #Intro_Path do
	PM_Rom_11_Intro_02:add_waypoint(Intro_Path[i], false);
end;

Pos_Rom_01_Intro_Patrol_02 = v(598.47, -281.78)
Orient_Rom_01_Intro_Patrol_02 = r_to_d(-1.47)
Width_Rom_01_Intro_Patrol_02 = 14.7

Pos_Rom_02_Intro_Patrol_02 = v(622.49,-284.83)
Orient_Rom_02_Intro_Patrol_02 = r_to_d(-1.43)
Width_Rom_02_Intro_Patrol_02 = 13.1

Pos_Rom_03_Intro_Patrol_02 = v(520.84, -221.78)
Orient_Rom_03_Intro_Patrol_02 = r_to_d(-0.38)
Width_Rom_03_Intro_Patrol_02 = 7

Pos_Rom_04_Intro_Patrol_02 = v(533.85, -249.14)
Orient_Rom_04_Intro_Patrol_02 = r_to_d(-0.73)
Width_Rom_04_Intro_Patrol_02 = 7

Pos_Rom_05_Intro_Patrol_02 = v(554.83, -268.79)
Orient_Rom_05_Intro_Patrol_02 = r_to_d(-1.11)
Width_Rom_05_Intro_Patrol_02 = 7.7

Pos_Rom_06_Intro_Patrol_02 = v(676.65, -296.94)
Orient_Rom_06_Intro_Patrol_02 = r_to_d(-1.06)
Width_Rom_06_Intro_Patrol_02 = 7

Pos_Rom_07_Intro_Patrol_02 = v(700.08, -310.49)
Orient_Rom_07_Intro_Patrol_02 = r_to_d(-0.96)
Width_Rom_07_Intro_Patrol_02 = 7

Pos_Rom_08_Intro_Patrol_02 = v(719.98, -323.98)
Orient_Rom_08_Intro_Patrol_02 = r_to_d(-0.91)
Width_Rom_08_Intro_Patrol_02 = 7.7

Pos_Rom_09_Intro_Patrol_02 = v(756.11, -359.66)
Orient_Rom_09_Intro_Patrol_02 = r_to_d(-0.53)
Width_Rom_09_Intro_Patrol_02 = 7

Pos_Rom_10_Intro_Patrol_02 = v(768.7,-381.58)
Orient_Rom_10_Intro_Patrol_02 = r_to_d(-0.5)
Width_Rom_10_Intro_Patrol_02 = 7.6

Pos_Rom_11_Intro_Patrol_02 = v(781.51,-405.12)
Orient_Rom_11_Intro_Patrol_02 = r_to_d(-0.28)
Width_Rom_11_Intro_Patrol_02 = 9.23


BOOL_Rom_Intro_Patrol_02_Active = false;

function Rom_Teleport_To_Intro_Patrol_02()
	Stop_Intro_Patrols();

	BOOL_Rom_Intro_Patrol_02_Active = true;
	
	SUnit_Rom_01.uc:teleport_to_location(Pos_Rom_01_Intro_Patrol_02, Orient_Rom_01_Intro_Patrol_02, Width_Rom_01_Intro_Patrol_02);
	SUnit_Rom_02.uc:teleport_to_location(Pos_Rom_02_Intro_Patrol_02, Orient_Rom_02_Intro_Patrol_02, Width_Rom_02_Intro_Patrol_02);
	SUnit_Rom_03.uc:teleport_to_location(Pos_Rom_03_Intro_Patrol_02, Orient_Rom_03_Intro_Patrol_02, Width_Rom_03_Intro_Patrol_02);
	SUnit_Rom_04.uc:teleport_to_location(Pos_Rom_04_Intro_Patrol_02, Orient_Rom_04_Intro_Patrol_02, Width_Rom_04_Intro_Patrol_02);
	SUnit_Rom_05.uc:teleport_to_location(Pos_Rom_05_Intro_Patrol_02, Orient_Rom_05_Intro_Patrol_02, Width_Rom_05_Intro_Patrol_02);
	SUnit_Rom_06.uc:teleport_to_location(Pos_Rom_06_Intro_Patrol_02, Orient_Rom_06_Intro_Patrol_02, Width_Rom_06_Intro_Patrol_02);
	SUnit_Rom_07.uc:teleport_to_location(Pos_Rom_07_Intro_Patrol_02, Orient_Rom_07_Intro_Patrol_02, Width_Rom_07_Intro_Patrol_02);
	SUnit_Rom_08.uc:teleport_to_location(Pos_Rom_08_Intro_Patrol_02, Orient_Rom_08_Intro_Patrol_02, Width_Rom_08_Intro_Patrol_02);
	SUnit_Rom_09.uc:teleport_to_location(Pos_Rom_09_Intro_Patrol_02, Orient_Rom_09_Intro_Patrol_02, Width_Rom_09_Intro_Patrol_02);
	SUnit_Rom_10.uc:teleport_to_location(Pos_Rom_10_Intro_Patrol_02, Orient_Rom_10_Intro_Patrol_02, Width_Rom_10_Intro_Patrol_02);
	SUnit_Rom_11.uc:teleport_to_location(Pos_Rom_11_Intro_Patrol_02, Orient_Rom_11_Intro_Patrol_02, Width_Rom_11_Intro_Patrol_02);
	
	--bm:callback(
	--	function()
			PM_Rom_01_Intro_02:start();
			PM_Rom_02_Intro_02:start();
			PM_Rom_03_Intro_02:start();
			PM_Rom_04_Intro_02:start();
			PM_Rom_05_Intro_02:start();
			PM_Rom_06_Intro_02:start();
			PM_Rom_07_Intro_02:start();
			PM_Rom_08_Intro_02:start();
			PM_Rom_09_Intro_02:start();
			PM_Rom_10_Intro_02:start();
			PM_Rom_11_Intro_02:start();
	--	end,
	--	1000
	--);
end;

function Stop_Rom_Intro_Patrol_02()
	BOOL_Rom_Intro_Patrol_02_Active = false;

	PM_Rom_01_Intro_02:stop();
	PM_Rom_02_Intro_02:stop();
	PM_Rom_03_Intro_02:stop();
	PM_Rom_04_Intro_02:stop();
	PM_Rom_05_Intro_02:stop();
	PM_Rom_06_Intro_02:stop();
	PM_Rom_07_Intro_02:stop();
	PM_Rom_08_Intro_02:stop();
	PM_Rom_09_Intro_02:stop();
	PM_Rom_10_Intro_02:stop();
	PM_Rom_11_Intro_02:stop();
end;

Pos_Rom_01_Pre_Ambush = v(412.278,-142.584)
Orient_Rom_01_Pre_Ambush = r_to_d(-0.989418)
Width_Rom_01_Pre_Ambush = 15.6956

Pos_Rom_02_Pre_Ambush = v(438.525,-156.404)
Orient_Rom_02_Pre_Ambush = r_to_d(-1.08481)
Width_Rom_02_Pre_Ambush = 14.7828

Pos_Rom_03_Pre_Ambush = v(338.894,-85.1018)
Orient_Rom_03_Pre_Ambush = r_to_d(-0.913773)
Width_Rom_03_Pre_Ambush = 7.54323

Pos_Rom_04_Pre_Ambush = v(357.649,-100.191)
Orient_Rom_04_Pre_Ambush = r_to_d(-0.904857)
Width_Rom_04_Pre_Ambush = 7.41644

Pos_Rom_05_Pre_Ambush = v(375.897,-116.586)
Orient_Rom_05_Pre_Ambush = r_to_d(-0.831322)
Width_Rom_05_Pre_Ambush = 7.65085

Pos_Rom_06_Pre_Ambush = v(488.119,-174.626)
Orient_Rom_06_Pre_Ambush = r_to_d(-1.28078)
Width_Rom_06_Pre_Ambush = 7.07481

Pos_Rom_07_Pre_Ambush = v(512.111,-187.114)
Orient_Rom_07_Pre_Ambush = r_to_d(-0.522033)
Width_Rom_07_Pre_Ambush = 7.97277

Pos_Rom_08_Pre_Ambush = v(520.706,-208.287)
Orient_Rom_08_Pre_Ambush = r_to_d(-0.12617)
Width_Rom_08_Pre_Ambush = 8.00303

Pos_Rom_09_Pre_Ambush = v(549.959,-265.975)
Orient_Rom_09_Pre_Ambush = r_to_d(-0.841197)
Width_Rom_09_Pre_Ambush = 7.6409

Pos_Rom_10_Pre_Ambush = v(572.692,-281.69)
Orient_Rom_10_Pre_Ambush = r_to_d(-1.1338)
Width_Rom_10_Pre_Ambush = 7.53495

Pos_Rom_11_Pre_Ambush = v(596.026,-286.675)
Orient_Rom_11_Pre_Ambush = r_to_d(-1.48892)
Width_Rom_11_Pre_Ambush = 7.93727

function Rom_Teleport_To_Pre_Ambush()
	SUnit_Rom_01.uc:teleport_to_location(Pos_Rom_01_Pre_Ambush, Orient_Rom_01_Pre_Ambush, Width_Rom_01_Pre_Ambush);
	SUnit_Rom_02.uc:teleport_to_location(Pos_Rom_02_Pre_Ambush, Orient_Rom_02_Pre_Ambush, Width_Rom_02_Pre_Ambush);
	SUnit_Rom_03.uc:teleport_to_location(Pos_Rom_03_Pre_Ambush, Orient_Rom_03_Pre_Ambush, Width_Rom_03_Pre_Ambush);
	SUnit_Rom_04.uc:teleport_to_location(Pos_Rom_04_Pre_Ambush, Orient_Rom_04_Pre_Ambush, Width_Rom_04_Pre_Ambush);
	SUnit_Rom_05.uc:teleport_to_location(Pos_Rom_05_Pre_Ambush, Orient_Rom_05_Pre_Ambush, Width_Rom_05_Pre_Ambush);
	SUnit_Rom_06.uc:teleport_to_location(Pos_Rom_06_Pre_Ambush, Orient_Rom_06_Pre_Ambush, Width_Rom_06_Pre_Ambush);
	SUnit_Rom_07.uc:teleport_to_location(Pos_Rom_07_Pre_Ambush, Orient_Rom_07_Pre_Ambush, Width_Rom_07_Pre_Ambush);
	SUnit_Rom_08.uc:teleport_to_location(Pos_Rom_08_Pre_Ambush, Orient_Rom_08_Pre_Ambush, Width_Rom_08_Pre_Ambush);
	SUnit_Rom_09.uc:teleport_to_location(Pos_Rom_09_Pre_Ambush, Orient_Rom_09_Pre_Ambush, Width_Rom_09_Pre_Ambush);
	SUnit_Rom_10.uc:teleport_to_location(Pos_Rom_10_Pre_Ambush, Orient_Rom_10_Pre_Ambush, Width_Rom_10_Pre_Ambush);
	SUnit_Rom_11.uc:teleport_to_location(Pos_Rom_11_Pre_Ambush, Orient_Rom_11_Pre_Ambush, Width_Rom_11_Pre_Ambush);
	
	bm:callback(
		function()
			SUnit_Rom_01.uc:goto_location_angle_width(SUnit_Rom_01.start_position, SUnit_Rom_01.start_bearing, SUnit_Rom_01.start_width);
			SUnit_Rom_02.uc:goto_location_angle_width(SUnit_Rom_02.start_position, SUnit_Rom_02.start_bearing, SUnit_Rom_02.start_width);
			SUnit_Rom_03.uc:goto_location_angle_width(SUnit_Rom_03.start_position, SUnit_Rom_03.start_bearing, SUnit_Rom_03.start_width);
			SUnit_Rom_04.uc:goto_location_angle_width(SUnit_Rom_04.start_position, SUnit_Rom_04.start_bearing, SUnit_Rom_04.start_width);
			SUnit_Rom_05.uc:goto_location_angle_width(SUnit_Rom_05.start_position, SUnit_Rom_05.start_bearing, SUnit_Rom_05.start_width);
		end,
		2000
	);
	
	bm:callback(
		function()
			SUnit_Rom_06.uc:goto_location_angle_width(SUnit_Rom_06.start_position, SUnit_Rom_06.start_bearing, SUnit_Rom_06.start_width);
			SUnit_Rom_07.uc:goto_location_angle_width(SUnit_Rom_07.start_position, SUnit_Rom_07.start_bearing, SUnit_Rom_07.start_width);
			SUnit_Rom_08.uc:goto_location_angle_width(SUnit_Rom_08.start_position, SUnit_Rom_08.start_bearing, SUnit_Rom_08.start_width);
			SUnit_Rom_09.uc:goto_location_angle_width(SUnit_Rom_09.start_position, SUnit_Rom_09.start_bearing, SUnit_Rom_09.start_width);
			SUnit_Rom_10.uc:goto_location_angle_width(SUnit_Rom_10.start_position, SUnit_Rom_10.start_bearing, SUnit_Rom_10.start_width);
			SUnit_Rom_11.uc:goto_location_angle_width(SUnit_Rom_11.start_position, SUnit_Rom_11.start_bearing, SUnit_Rom_11.start_width);
		end,
		3000
	);
end;


BOOL_S2_Ger_Hidden = true;

function Unhide_S2_Germans()
	if BOOL_S2_Ger_Hidden then
		BOOL_S2_Ger_Hidden = false;
		
		Show_Units(SUnit_Ger_S2_01.uc);
		Show_Units(SUnit_Ger_S2_02.uc);
		Show_Units(SUnit_Ger_S2_03.uc);
		Show_Units(SUnit_Ger_S2_04.uc);
		Show_Units(SUnit_Ger_S2_05.uc);
		Show_Units(SUnit_Ger_S2_06.uc);
		
		
		SUnit_Ger_S2_03.uc:start_taunting();
		SUnit_Ger_S2_04.uc:start_taunting();
		SUnit_Ger_S2_05.uc:start_taunting();
		SUnit_Ger_S2_06.uc:start_taunting();
	end;
end;



Pos_Ger_F2_01_Berserker_Final = v(-467.711,-53.0844)
Orient_Ger_F2_01_Berserker_Final = r_to_d(-2.1911)
Width_Ger_F2_01_Berserker_Final = 8.73378

Pos_Ger_F2_02_Berserker_Final = v(-473.514,-45.8435)
Orient_Ger_F2_02_Berserker_Final = r_to_d(-2.26281)
Width_Ger_F2_02_Berserker_Final = 7.59887

Pos_Ger_F2_03_Berserker_Final = v(-479.302,-39.0697)
Orient_Ger_F2_03_Berserker_Final = r_to_d(-2.29781)
Width_Ger_F2_03_Berserker_Final = 7.37559

Pos_Ger_F2_04_Berserker_Final = v(-496.34,-19.6702)
Orient_Ger_F2_04_Berserker_Final = r_to_d(-2.33299)
Width_Ger_F2_04_Berserker_Final = 7.46654

Pos_Ger_F2_05_Berserker_Final = v(-490.88,-26.1897)
Orient_Ger_F2_05_Berserker_Final = r_to_d(-2.26914)
Width_Ger_F2_05_Berserker_Final = 7.16421

Pos_Ger_F2_06_Berserker_Final = v(-485.129,-32.676)
Orient_Ger_F2_06_Berserker_Final = r_to_d(-2.23434)
Width_Ger_F2_06_Berserker_Final = 7.69787

Pos_Ger_F2_10_Berserker_Final = v(-455.935,-42.9083)
Orient_Ger_F2_10_Berserker_Final = r_to_d(-2.32187)
Width_Ger_F2_10_Berserker_Final = 20.9657

Pos_Ger_F2_11_Berserker_Final = v(-470.35,-27.3069)
Orient_Ger_F2_11_Berserker_Final = r_to_d(-2.31756)
Width_Ger_F2_11_Berserker_Final = 19.5786

Pos_Ger_F2_12_Berserker_Final = v(-484.224,-12.1507)
Orient_Ger_F2_12_Berserker_Final = r_to_d(-2.31574)
Width_Ger_F2_12_Berserker_Final = 19.4628


PM_Ger_F2_01_Guard = patrol_manager:new("Ger_F2_01", SUnit_Ger_F2_01, Alliance_Rom:armies(), 60);
PM_Ger_F2_01_Guard:add_waypoint(Pos_Ger_F2_01_Berserker_Final, false, -1, Orient_Ger_F2_01_Berserker_Final, Width_Ger_F2_01_Berserker_Final);

PM_Ger_F2_02_Guard = patrol_manager:new("Ger_F2_02", SUnit_Ger_F2_02, Alliance_Rom:armies(), 60);
PM_Ger_F2_02_Guard:add_waypoint(Pos_Ger_F2_02_Berserker_Final, false, -1, Orient_Ger_F2_02_Berserker_Final, Width_Ger_F2_02_Berserker_Final);

PM_Ger_F2_03_Guard = patrol_manager:new("Ger_F2_03", SUnit_Ger_F2_03, Alliance_Rom:armies(), 60);
PM_Ger_F2_03_Guard:add_waypoint(Pos_Ger_F2_03_Berserker_Final, false, -1, Orient_Ger_F2_03_Berserker_Final, Width_Ger_F2_03_Berserker_Final);

PM_Ger_F2_04_Guard = patrol_manager:new("Ger_F2_04", SUnit_Ger_F2_04, Alliance_Rom:armies(), 60);
PM_Ger_F2_04_Guard:add_waypoint(Pos_Ger_F2_04_Berserker_Final, false, -1, Orient_Ger_F2_04_Berserker_Final, Width_Ger_F2_04_Berserker_Final);

PM_Ger_F2_05_Guard = patrol_manager:new("Ger_F2_05", SUnit_Ger_F2_05, Alliance_Rom:armies(), 60);
PM_Ger_F2_05_Guard:add_waypoint(Pos_Ger_F2_05_Berserker_Final, false, -1, Orient_Ger_F2_05_Berserker_Final, Width_Ger_F2_05_Berserker_Final);

PM_Ger_F2_06_Guard = patrol_manager:new("Ger_F2_06", SUnit_Ger_F2_06, Alliance_Rom:armies(), 60);
PM_Ger_F2_06_Guard:add_waypoint(Pos_Ger_F2_06_Berserker_Final, false, -1, Orient_Ger_F2_06_Berserker_Final, Width_Ger_F2_06_Berserker_Final);

PM_Ger_F2_10_Guard = patrol_manager:new("Ger_F2_10", SUnit_Ger_F2_10, Alliance_Rom:armies(), 60);
PM_Ger_F2_10_Guard:add_waypoint(Pos_Ger_F2_10_Berserker_Final, false, -1, Orient_Ger_F2_10_Berserker_Final, Width_Ger_F2_10_Berserker_Final);

PM_Ger_F2_11_Guard = patrol_manager:new("Ger_F2_11", SUnit_Ger_F2_11, Alliance_Rom:armies(), 60);
PM_Ger_F2_11_Guard:add_waypoint(Pos_Ger_F2_11_Berserker_Final, false, -1, Orient_Ger_F2_11_Berserker_Final, Width_Ger_F2_11_Berserker_Final);

PM_Ger_F2_12_Guard = patrol_manager:new("Ger_F2_12", SUnit_Ger_F2_12, Alliance_Rom:armies(), 60);
PM_Ger_F2_12_Guard:add_waypoint(Pos_Ger_F2_12_Berserker_Final, false, -1, Orient_Ger_F2_12_Berserker_Final, Width_Ger_F2_12_Berserker_Final);





--
--	Ambient taunt sounds
--

-- S-mid range

Taunts_S_Mid = {
	v(610, 50, -220),
	v(625, 45, -170),
	v(600, 50, -130),
	v(550, 50, -100),
	v(450, 50, -70),
	v(400, 40, -40),
	v(275, 30, 70),
	v(605, 35, -345),
	v(520, 38, -345),
	v(400, 5, -275),
	v(320, 20, -210),
	v(192, 40, -148)
};


-- S-far range

Taunts_S_Far = {
	v(672, 60, -134),
	v(600, 43, -10),
	v(470, 43, 64),
	v(370, 43, 160),
	v(33, 33, 282),
	v(515, 58, -410),
	v(270, 36, -267),
	v(166, 48, -200),
	v(4, 38, -162),
	v(-116, 57, -47),
	v(376, 23, -360)
};




-- M-mid range

Taunts_M_Mid = {
	v(60, 20, -106),
	v(-30, 32, -75),
	v(-85, 55, 25),
	v(25, 30, 190)
};


-- F-mid range

Taunts_F_Mid = {
	v(-385, 25, 154),
	v(-425, 35, 125),
	v(-461, 42, 104),
	v(-475, 27, 63),
	v(-530, 30, 16),
	v(-350, 13, -125),
	v(-405, 8, -145),
	v(-470, 15, -125)
};


-- F-far range

Taunts_F_Far = {
	v(-150, 61, -76),
	v(-150, 61, -76),
	v(-280, 37, -180),
	v(-390, 28, -220),
	v(-510, 28, -290),
	v(-650, 46, -20),
	v(-590, 65, 85),
	v(-510, 56, 145),
	v(-420, 20, 271),
	v(-28, 28, 234),
	v(-28, 28, 234),
	v(-47, 26, 369)
};

-- Dog sounds

Dogs_S_Far = {
	v(350, 20, -270),
	v(180, 52, -325),
	v(20, 35, -160),
	v(23, 32, 260),
	v(180, 5, 220),
	v(290, 12, 215),
	v(400, 42, 60),
	v(570, 42, -10)
};


Dogs_F_Far = {
	v(-300, 42, -105),
	v(-376, 22, -174),
	v(-634, 37, -64),
	v(-606, 40, -16),
	v(-560, 58, 114),
	v(-460, 55, 162),
	v(-334, 5, 263),
	v(-126, 16, 376)
};



function Start_Ambient_Taunts(pos_list, soundfile)
	for i = 1, #pos_list do
		local current_pos = pos_list[i];
		play_sound(current_pos, soundfile);
		bm:out("Playing sound " .. tostring(soundfile) .. " at " .. v_to_s(current_pos))
		draw:draw_peg_on_terrain(current_pos, 5000, red);
	end;
end;