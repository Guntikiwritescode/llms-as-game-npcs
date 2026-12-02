


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	DECLARATIONS SCRIPT
--
--	Declare alliances, armies, convex areas and anything else of note in here
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

--
-- Misc Declarations
--

eh = event_handler:new(AddEventCallBack);
start_advice_tickbox_listener(eh);
bm:stop_advice_on_battle_end(eh);

STARTPOS_START = 0;
STARTPOS_SIEGE_POSITION_ATTACK = 1;
STARTPOS_CITY_ATTACK = 2;

REASON_PLAYER_ABANDONED_VILLAGE_ATTACK = 1;

cam = bm:camera();
subtitles = bm:subtitles();

POS_Body_Dump = v(-366, -782);

debugdrawing = bm:debug_drawing();
objectives = UIComponent(bm:ui_component("scripted_objectives_panel"));
--infotext = UIComponent(bm:ui_component("advice_interface"));

--
-- Army Declarations
--

Alliances = bm:alliances();

Alliance_Rom = Alliances:item(1);
Army_Rom_01 = Alliance_Rom:armies():item(1);
Army_Rom_02 = Alliance_Rom:armies():item(2);
Army_Rom_03 = Alliance_Rom:armies():item(3);
Army_Rom_04 = Alliance_Rom:armies():item(4);
Army_Rom_05 = Alliance_Rom:armies():item(5);

Alliance_Sam = Alliances:item(2); 
Army_Sam_01 = Alliance_Sam:armies():item(1);
Army_Sam_02 = Alliance_Sam:armies():item(2);
Army_Sam_03 = Alliance_Sam:armies():item(3);


--
-- Script Unit Declarations
--

SUnit_Rom_01 = script_unit:new(Army_Rom_01, "Rom_01");
SUnit_Rom_02 = script_unit:new(Army_Rom_01, "Rom_02");
SUnit_Rom_03 = script_unit:new(Army_Rom_01, "Rom_03");
SUnit_Rom_04 = script_unit:new(Army_Rom_01, "Rom_04");
SUnit_Rom_05 = script_unit:new(Army_Rom_01, "Rom_05");
SUnit_Rom_06 = script_unit:new(Army_Rom_01, "Rom_06");
SUnit_Rom_07 = script_unit:new(Army_Rom_01, "Rom_07");

--SUnit_Rom_Art_01 = script_unit:new(Army_Rom_01, "Rom_Art_01");

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);

Player_Sunits = {
	SUnit_Rom_01,
	SUnit_Rom_02,
	SUnit_Rom_03,
	SUnit_Rom_04
};




SUnit_Allied_01 = script_unit:new(Army_Rom_02, "Allied_01");
SUnit_Allied_02 = script_unit:new(Army_Rom_02, "Allied_02");
SUnit_Allied_03 = script_unit:new(Army_Rom_02, "Allied_03");

UC_Rom_02_All = unitcontroller_from_army(Army_Rom_02);
UC_Rom_02_All:take_control();

Allied_Village_Sunits = {
	SUnit_Allied_01,
	SUnit_Allied_02,
	SUnit_Allied_03
};

SUnit_Rom_T_01 = script_unit:new(Army_Rom_03, "Rom_T_01");
SUnit_Rom_T_02 = script_unit:new(Army_Rom_03, "Rom_T_02");
SUnit_Rom_T_03 = script_unit:new(Army_Rom_03, "Rom_T_03");
SUnit_Rom_T_04 = script_unit:new(Army_Rom_03, "Rom_T_04");
SUnit_Rom_T_05 = script_unit:new(Army_Rom_03, "Rom_T_05");
SUnit_Rom_T_06 = script_unit:new(Army_Rom_03, "Rom_T_06");
SUnit_Rom_T_07 = script_unit:new(Army_Rom_03, "Rom_T_07");
SUnit_Rom_T_08 = script_unit:new(Army_Rom_03, "Rom_T_08");
SUnit_Rom_T_09 = script_unit:new(Army_Rom_03, "Rom_T_09");
SUnit_Rom_T_10 = script_unit:new(Army_Rom_03, "Rom_T_10");
SUnit_Rom_T_11 = script_unit:new(Army_Rom_03, "Rom_T_11");
SUnit_Rom_T_12 = script_unit:new(Army_Rom_03, "Rom_T_12");
SUnit_Rom_T_13 = script_unit:new(Army_Rom_03, "Rom_T_13");
SUnit_Rom_T_14 = script_unit:new(Army_Rom_03, "Rom_T_14");
SUnit_Rom_T_15 = script_unit:new(Army_Rom_03, "Rom_T_15");
SUnit_Rom_T_16 = script_unit:new(Army_Rom_03, "Rom_T_16");
SUnit_Rom_T_17 = script_unit:new(Army_Rom_03, "Rom_T_17");
SUnit_Rom_T_18 = script_unit:new(Army_Rom_03, "Rom_T_18");
SUnit_Rom_T_19 = script_unit:new(Army_Rom_03, "Rom_T_19");
SUnit_Rom_T_20 = script_unit:new(Army_Rom_03, "Rom_T_20");

UC_Rom_03_All = unitcontroller_from_army(Army_Rom_03);
UC_Rom_03_All:take_control();


Roman_City_Sunits = {
	SUnit_Rom_T_01,
	SUnit_Rom_T_02,
	SUnit_Rom_T_03,
	SUnit_Rom_T_04,
	SUnit_Rom_T_05,
	SUnit_Rom_T_06,
	SUnit_Rom_T_07,
	SUnit_Rom_T_08,
	SUnit_Rom_T_09,
	SUnit_Rom_T_10,
	SUnit_Rom_T_11,
	SUnit_Rom_T_12,
	SUnit_Rom_T_13,
	SUnit_Rom_T_14,
	SUnit_Rom_T_15,
	SUnit_Rom_T_16,
	SUnit_Rom_T_17,
	SUnit_Rom_T_18,
	SUnit_Rom_T_19,
	SUnit_Rom_T_20
};




SUnit_Rom_R_01 = script_unit:new(Army_Rom_04, "Rom_R_01");
SUnit_Rom_R_02 = script_unit:new(Army_Rom_04, "Rom_R_02");
SUnit_Rom_R_03 = script_unit:new(Army_Rom_04, "Rom_R_03");
SUnit_Rom_R_04 = script_unit:new(Army_Rom_04, "Rom_R_04");
SUnit_Rom_R_05 = script_unit:new(Army_Rom_04, "Rom_R_05");
SUnit_Rom_R_06 = script_unit:new(Army_Rom_04, "Rom_R_06");

UC_Rom_04_All = unitcontroller_from_army(Army_Rom_04);
UC_Rom_04_All:take_control();








SUnit_Rom_R_11 = script_unit:new(Army_Rom_05, "Rom_R_11");
SUnit_Rom_R_12 = script_unit:new(Army_Rom_05, "Rom_R_12");
SUnit_Rom_R_13 = script_unit:new(Army_Rom_05, "Rom_R_13");
SUnit_Rom_R_14 = script_unit:new(Army_Rom_05, "Rom_R_14");

UC_Rom_05_All = unitcontroller_from_army(Army_Rom_05);
UC_Rom_05_All:take_control();



Roman_Reinforcement_Sunits = {
	SUnit_Rom_R_01,
	SUnit_Rom_R_02,
	SUnit_Rom_R_03,
	SUnit_Rom_R_04,
	SUnit_Rom_R_05,
	SUnit_Rom_R_06,
	SUnit_Rom_R_11,
	SUnit_Rom_R_12,
	SUnit_Rom_R_13,
	SUnit_Rom_R_14
};




















SUnit_Sam_V_01 = script_unit:new(Army_Sam_01, "Sam_V_01");
SUnit_Sam_V_02 = script_unit:new(Army_Sam_01, "Sam_V_02");
SUnit_Sam_V_03 = script_unit:new(Army_Sam_01, "Sam_V_03");
SUnit_Sam_V_04 = script_unit:new(Army_Sam_01, "Sam_V_04");
SUnit_Sam_V_05 = script_unit:new(Army_Sam_01, "Sam_V_05");

UC_Sam_V_All = unitcontroller_from_army(Army_Sam_01);
UC_Sam_V_All:take_control();

Samnite_Village_Sunits = {
	SUnit_Sam_V_01,
	SUnit_Sam_V_02,
	SUnit_Sam_V_03,
	SUnit_Sam_V_04,
	SUnit_Sam_V_05
};




SUnit_Sam_S_01 = script_unit:new(Army_Sam_02, "Sam_S_01");
SUnit_Sam_S_02 = script_unit:new(Army_Sam_02, "Sam_S_02");
SUnit_Sam_S_03 = script_unit:new(Army_Sam_02, "Sam_S_03");
SUnit_Sam_S_04 = script_unit:new(Army_Sam_02, "Sam_S_04");
SUnit_Sam_S_05 = script_unit:new(Army_Sam_02, "Sam_S_05");
--SUnit_Sam_S_06 = script_unit:new(Army_Sam_02, "Sam_S_06");
--SUnit_Sam_S_07 = script_unit:new(Army_Sam_02, "Sam_S_07");

UC_Sam_S_All = unitcontroller_from_army(Army_Sam_02);
UC_Sam_S_All:take_control();
UC_Sam_S_All:fire_at_will(false);		-- prevent siege weapons from randomly firing

Samnite_Siege_Position_Sunits = {
	SUnit_Sam_S_01,
	SUnit_Sam_S_02,
	SUnit_Sam_S_03
}

Samnite_Siege_Position_Engines = {
	SUnit_Sam_S_04,
	SUnit_Sam_S_05
	--SUnit_Sam_S_06,
	--SUnit_Sam_S_07
};





SUnit_Sam_M_01 = script_unit:new(Army_Sam_03, "Sam_M_01");
SUnit_Sam_M_02 = script_unit:new(Army_Sam_03, "Sam_M_02");
SUnit_Sam_M_03 = script_unit:new(Army_Sam_03, "Sam_M_03");
SUnit_Sam_M_04 = script_unit:new(Army_Sam_03, "Sam_M_04");
SUnit_Sam_M_05 = script_unit:new(Army_Sam_03, "Sam_M_05");
SUnit_Sam_M_06 = script_unit:new(Army_Sam_03, "Sam_M_06");
SUnit_Sam_M_07 = script_unit:new(Army_Sam_03, "Sam_M_07");
SUnit_Sam_M_08 = script_unit:new(Army_Sam_03, "Sam_M_08");
SUnit_Sam_M_09 = script_unit:new(Army_Sam_03, "Sam_M_09");
SUnit_Sam_M_10 = script_unit:new(Army_Sam_03, "Sam_M_10");
SUnit_Sam_M_11 = script_unit:new(Army_Sam_03, "Sam_M_11");
SUnit_Sam_M_12 = script_unit:new(Army_Sam_03, "Sam_M_12");
SUnit_Sam_M_13 = script_unit:new(Army_Sam_03, "Sam_M_13");
SUnit_Sam_M_14 = script_unit:new(Army_Sam_03, "Sam_M_14");
SUnit_Sam_M_15 = script_unit:new(Army_Sam_03, "Sam_M_15");
SUnit_Sam_M_16 = script_unit:new(Army_Sam_03, "Sam_M_16");
SUnit_Sam_M_17 = script_unit:new(Army_Sam_03, "Sam_M_17");
SUnit_Sam_M_18 = script_unit:new(Army_Sam_03, "Sam_M_18");
SUnit_Sam_M_19 = script_unit:new(Army_Sam_03, "Sam_M_19");
SUnit_Sam_M_20 = script_unit:new(Army_Sam_03, "Sam_M_20");
SUnit_Sam_M_21 = script_unit:new(Army_Sam_03, "Sam_M_21");
SUnit_Sam_M_22 = script_unit:new(Army_Sam_03, "Sam_M_22");
SUnit_Sam_M_23 = script_unit:new(Army_Sam_03, "Sam_M_23");
SUnit_Sam_M_24 = script_unit:new(Army_Sam_03, "Sam_M_24");
SUnit_Sam_M_25 = script_unit:new(Army_Sam_03, "Sam_M_25");
SUnit_Sam_M_26 = script_unit:new(Army_Sam_03, "Sam_M_26");
SUnit_Sam_M_27 = script_unit:new(Army_Sam_03, "Sam_M_27");
SUnit_Sam_M_28 = script_unit:new(Army_Sam_03, "Sam_M_28");
SUnit_Sam_M_29 = script_unit:new(Army_Sam_03, "Sam_M_29");
SUnit_Sam_M_30 = script_unit:new(Army_Sam_03, "Sam_M_30");

UC_Sam_M_All = unitcontroller_from_army(Army_Sam_03);
UC_Sam_M_All:take_control();

Samnite_City_Sunits = {
	SUnit_Sam_M_01,
	SUnit_Sam_M_02,
	SUnit_Sam_M_03,
	SUnit_Sam_M_04,
	SUnit_Sam_M_05,
	SUnit_Sam_M_06,
	SUnit_Sam_M_07,
	SUnit_Sam_M_08,
	SUnit_Sam_M_09,
	SUnit_Sam_M_10,
	SUnit_Sam_M_11,
	SUnit_Sam_M_12,
	SUnit_Sam_M_13,
	SUnit_Sam_M_14,
	SUnit_Sam_M_15,
	SUnit_Sam_M_16,
	SUnit_Sam_M_17,
	SUnit_Sam_M_18,
	SUnit_Sam_M_19,
	SUnit_Sam_M_20,
	SUnit_Sam_M_21,
	SUnit_Sam_M_22,
	SUnit_Sam_M_23,
	SUnit_Sam_M_24,
	SUnit_Sam_M_25,
	SUnit_Sam_M_26,
	SUnit_Sam_M_27,
	SUnit_Sam_M_28,
	SUnit_Sam_M_29,
	SUnit_Sam_M_30
};











--
-- Buildings
--

-- Building_01 = get_building_near(bm, 0, 0);









--
-- Convex Areas
--

Area_Village_Attack = convex_area:new(
	{		
		v(-1000, 1000),
		v(-160, 1000),
		v(-160, 300),
		v(-300, -120),
		v(-1000, -240)
	}
);


Area_SP_Attack = convex_area:new(
	{
		v(-500, -150),
		v(-520, 540),
		v(0, 480),
		v(250, 70),
		v(80, -145)
	}
);


Area_Ford_Approach = convex_area:new(
	{
		v(-55, 36),
		v(130, -55),
		v(-20, -330),
		v(-265, -120)
	}
);


Area_River_Crossed = convex_area:new(
	{
		v(-245, -79),
		v(45, -397),
		v(65, -585),
		v(-280, -570)
	}
);


--
-- Intro Cutscene
--


Pos_Rom_01_Intro_Start = v(-724.14,212.78)
Orient_Rom_01_Intro_Start = r_to_d(1.736)
Width_Rom_01_Intro_Start = 13.9

Pos_Rom_02_Intro_Start = v(-726.78,196.948)
Orient_Rom_02_Intro_Start = r_to_d(1.736)
Width_Rom_02_Intro_Start = 14.2

Pos_Rom_03_Intro_Start = v(-729.37,181.42)
Orient_Rom_03_Intro_Start = r_to_d(1.736)
Width_Rom_03_Intro_Start = 13.3

Pos_Rom_04_Intro_Start = v(-731.88,166.32)
Orient_Rom_04_Intro_Start = r_to_d(1.736)
Width_Rom_04_Intro_Start = 13.3


function Teleport_Rom_Army_Intro_Start()
	SUnit_Rom_01.uc:teleport_to_location(Pos_Rom_01_Intro_Start, Orient_Rom_01_Intro_Start, Width_Rom_01_Intro_Start);
	SUnit_Rom_02.uc:teleport_to_location(Pos_Rom_02_Intro_Start, Orient_Rom_02_Intro_Start, Width_Rom_02_Intro_Start);
	SUnit_Rom_03.uc:teleport_to_location(Pos_Rom_03_Intro_Start, Orient_Rom_03_Intro_Start, Width_Rom_03_Intro_Start);
	SUnit_Rom_04.uc:teleport_to_location(Pos_Rom_04_Intro_Start, Orient_Rom_04_Intro_Start, Width_Rom_04_Intro_Start);
end;

function Move_Rom_Army_Intro_Start()
	SUnit_Rom_01.uc:goto_location_angle_width(SUnit_Rom_01.start_position, SUnit_Rom_01.start_bearing, SUnit_Rom_01.start_width);
	SUnit_Rom_02.uc:goto_location_angle_width(SUnit_Rom_02.start_position, SUnit_Rom_02.start_bearing, SUnit_Rom_02.start_width);
	SUnit_Rom_03.uc:goto_location_angle_width(SUnit_Rom_03.start_position, SUnit_Rom_03.start_bearing, SUnit_Rom_03.start_width);
	SUnit_Rom_04.uc:goto_location_angle_width(SUnit_Rom_04.start_position, SUnit_Rom_04.start_bearing, SUnit_Rom_04.start_width);
end;


function Teleport_Rom_Army_Intro_End()
	SUnit_Rom_01.uc:teleport_to_location(SUnit_Rom_01.start_position, SUnit_Rom_01.start_bearing, SUnit_Rom_01.start_width);
	SUnit_Rom_02.uc:teleport_to_location(SUnit_Rom_02.start_position, SUnit_Rom_02.start_bearing, SUnit_Rom_02.start_width);
	SUnit_Rom_03.uc:teleport_to_location(SUnit_Rom_03.start_position, SUnit_Rom_03.start_bearing, SUnit_Rom_03.start_width);
	SUnit_Rom_04.uc:teleport_to_location(SUnit_Rom_04.start_position, SUnit_Rom_04.start_bearing, SUnit_Rom_04.start_width);
end;


function Teleport_Laenas_Cutscene_Capua_Intel_Position()
	SUnit_Rom_T_01.uc:teleport_to_location(v(-49.1, -484.7), r_to_d(-0.40), 13.5);
end;

function Move_Laenas_Cutscene_Capua_Intel_Position()
	SUnit_Rom_T_01.PM_Capua_Intel = patrol_manager:new("Capua_Intel_01", SUnit_Rom_T_01, Alliance_Sam:armies(), 0);
	SUnit_Rom_T_01.PM_Capua_Intel:add_waypoint(v(-57.7, -463.3));
	SUnit_Rom_T_01.PM_Capua_Intel:add_waypoint(v(-45.1, -458.1), false, -1, r_to_d(1.13), 16.5);
	SUnit_Rom_T_01.PM_Capua_Intel:set_waypoint_threshold(10);
	SUnit_Rom_T_01.PM_Capua_Intel:start();
end;




--
-- Patrol_Managers
--

SUnit_Allied_01.PM_Advance = patrol_manager:new("Allied_01", SUnit_Allied_01, Alliance_Sam:armies(), 40);
SUnit_Allied_01.PM_Advance:set_intercept_time(60000);
SUnit_Allied_01.PM_Advance:add_waypoint(v(-415, 111.0), false, 0);
SUnit_Allied_01.PM_Advance:add_waypoint(v(-360.7, 215.3), true, -1, r_to_d(1.57), 24);

SUnit_Allied_01.PM_Attack = patrol_manager:new("Allied_01_Attack", SUnit_Allied_01, Alliance_Sam:armies(), 150);
SUnit_Allied_01.PM_Attack:set_intercept_time(60000);
SUnit_Allied_01.PM_Attack:add_waypoint(v(-360.7, 215.3), true, -1, r_to_d(1.57), 24);

SUnit_Allied_02.PM_Advance = patrol_manager:new("Allied_02", SUnit_Allied_02, Alliance_Sam:armies(), 60);
SUnit_Allied_02.PM_Advance:set_waypoint_threshold(25);
SUnit_Allied_02.PM_Advance:set_intercept_time(60000);
SUnit_Allied_02.PM_Advance:add_waypoint(v(-325.18, 73.3), false, -1, r_to_d(0.42), 35);
--SUnit_Allied_02.PM_Advance:add_waypoint(v(-325.18, 73.3), true, -1, r_to_d(0.42), 35);

SUnit_Allied_02.PM_Attack = patrol_manager:new("Allied_02_Attack", SUnit_Allied_02, Alliance_Sam:armies(), 150);
SUnit_Allied_02.PM_Attack:set_intercept_time(60000);
SUnit_Allied_02.PM_Attack:add_waypoint(v(-325.18, 73.3), true, -1, r_to_d(0.42), 35);

SUnit_Allied_03.PM_Advance = patrol_manager:new("Allied_03", SUnit_Allied_03, Alliance_Sam:armies(), 60);
SUnit_Allied_03.PM_Advance:set_intercept_time(60000);
SUnit_Allied_03.PM_Advance:add_waypoint(v(-384, 52), false, 0, r_to_d(0.88), 35.5);
SUnit_Allied_03.PM_Advance:add_waypoint(v(-420.64, 130.74), true, -1, r_to_d(1.25), 30.1);

SUnit_Allied_03.PM_Attack = patrol_manager:new("Allied_03_Attack", SUnit_Allied_03, Alliance_Sam:armies(), 150);
SUnit_Allied_03.PM_Attack:set_intercept_time(60000);
SUnit_Allied_03.PM_Attack:add_waypoint(v(-420.64, 130.74), true, -1, r_to_d(1.25), 30.1);





SUnit_Sam_V_01.PM_Advance = patrol_manager:new("Sam_V_01", SUnit_Sam_V_01, Alliance_Rom:armies(), 80);
SUnit_Sam_V_01.PM_Advance:set_intercept_time(60000);
SUnit_Sam_V_01.PM_Advance:add_waypoint(v(-564.6, 267.3), true, -1, r_to_d(-2.39), 34.21);

SUnit_Sam_V_02.PM_Advance = patrol_manager:new("Sam_V_02", SUnit_Sam_V_02, Alliance_Rom:armies(), 80);
SUnit_Sam_V_02.PM_Advance:set_intercept_time(60000);
SUnit_Sam_V_02.PM_Advance:add_waypoint(v(-236.28, 270.63), true, -1, r_to_d(-2.01), 68);

SUnit_Sam_V_03.PM_Advance = patrol_manager:new("Sam_V_03", SUnit_Sam_V_03, Alliance_Rom:armies(), 50);
SUnit_Sam_V_03.PM_Advance:set_intercept_time(60000);
SUnit_Sam_V_03.PM_Advance:add_waypoint(v(-230.35, 179.57), true, -1, r_to_d(-1.52), 17.8);

SUnit_Sam_V_04.PM_Advance = patrol_manager:new("Sam_V_04", SUnit_Sam_V_04, Alliance_Rom:armies(), 50);
SUnit_Sam_V_04.PM_Advance:set_intercept_time(60000);
SUnit_Sam_V_04.PM_Advance:add_waypoint(v(-229.34, 199.35), true, -1, r_to_d(-1.52), 17.8);
SUnit_Sam_V_04.PM_Advance:add_waypoint(v(-289.3, 214.59), false, -1, r_to_d(-1.63), 17.8);

SUnit_Sam_V_05.PM_Advance = patrol_manager:new("Sam_V_05", SUnit_Sam_V_05, Alliance_Rom:armies(), 80);
SUnit_Sam_V_05.PM_Advance:set_intercept_time(60000);
SUnit_Sam_V_05.PM_Advance:add_waypoint(v(-540.85, 412.1), true, -1, r_to_d(-0.35), 34.85);

SUnit_Sam_V_01.PM_Attack = patrol_manager:new("Sam_V_01_Attack", SUnit_Sam_V_01, Alliance_Rom:armies(), 60);
SUnit_Sam_V_01.PM_Attack:set_intercept_time(60000);
SUnit_Sam_V_01.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_01.PM_Attack:set_completion_callback(function() SUnit_Sam_V_01.PM_Attack_02:start() end);
SUnit_Sam_V_01.PM_Attack:add_waypoint(v(-489, 265), false, 0, r_to_d(2.62), 33.57);

SUnit_Sam_V_01.PM_Attack_02 = patrol_manager:new("Sam_V_01_Attack_02", SUnit_Sam_V_01, Alliance_Rom:armies(), 100);
SUnit_Sam_V_01.PM_Attack_02:set_intercept_time(60000);
SUnit_Sam_V_01.PM_Attack_02:add_waypoint(v(-370.06, 246.07), true, -1, r_to_d(2.62), 33.57);

SUnit_Sam_V_02.PM_Attack = patrol_manager:new("Sam_V_02_Attack", SUnit_Sam_V_02, Alliance_Rom:armies(), 80);
SUnit_Sam_V_02.PM_Attack:set_intercept_time(60000);
SUnit_Sam_V_02.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_02.PM_Attack:set_completion_callback(function() SUnit_Sam_V_02.PM_Attack_02:start() end);
SUnit_Sam_V_02.PM_Attack:add_waypoint(v(-276, 213), true, 0, r_to_d(-1.8), 50);

SUnit_Sam_V_02.PM_Attack_02 = patrol_manager:new("Sam_V_02_Attack_02", SUnit_Sam_V_02, Alliance_Rom:armies(), 120);
SUnit_Sam_V_02.PM_Attack_02:set_intercept_time(60000);
SUnit_Sam_V_02.PM_Attack_02:add_waypoint(v(-258.5, 210.7), true, 0, r_to_d(-1.8), 50);

SUnit_Sam_V_03.PM_Attack = patrol_manager:new("Sam_V_03_Attack", SUnit_Sam_V_03, Alliance_Rom:armies(), 50);
SUnit_Sam_V_03.PM_Attack:set_intercept_time(60000);
SUnit_Sam_V_03.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_03.PM_Attack:set_completion_callback(function() SUnit_Sam_V_03.PM_Attack_02:start() end);
SUnit_Sam_V_03.PM_Attack:add_waypoint(v(-247.9, 184), true);
SUnit_Sam_V_03.PM_Attack:add_waypoint(v(-296, 132), false);
SUnit_Sam_V_03.PM_Attack:add_waypoint(SUnit_Allied_01.unit, true);

SUnit_Sam_V_03.PM_Attack_02 = patrol_manager:new("Sam_V_03_Attack_02", SUnit_Sam_V_03, Alliance_Rom:armies(), 120);
SUnit_Sam_V_03.PM_Attack_02:set_intercept_time(60000);
SUnit_Sam_V_03.PM_Attack_02:add_waypoint(v(-297.23, 193.72), false, -1, r_to_d(-1.56), 16.9);

SUnit_Sam_V_04.PM_Attack = patrol_manager:new("Sam_V_04_Attack", SUnit_Sam_V_04, Alliance_Rom:armies(), 50);
SUnit_Sam_V_04.PM_Attack:set_intercept_time(60000);
SUnit_Sam_V_04.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_04.PM_Attack:set_completion_callback(function() SUnit_Sam_V_04.PM_Attack_02:start() end);
SUnit_Sam_V_04.PM_Attack:add_waypoint(v(-248, 200.7), true);
SUnit_Sam_V_04.PM_Attack:add_waypoint(v(-297.15, 195), false);
SUnit_Sam_V_04.PM_Attack:add_waypoint(SUnit_Allied_01.unit, true);

SUnit_Sam_V_04.PM_Attack_02 = patrol_manager:new("Sam_V_04_Attack_02", SUnit_Sam_V_04, Alliance_Rom:armies(), 120);
SUnit_Sam_V_04.PM_Attack_02:set_intercept_time(60000);
SUnit_Sam_V_04.PM_Attack_02:add_waypoint(v(-297.15, 212.62), false, -1, r_to_d(-1.57), 16.9);

SUnit_Sam_V_05.PM_Attack = patrol_manager:new("Sam_V_05_Attack", SUnit_Sam_V_05, Alliance_Rom:armies(), 60);
SUnit_Sam_V_05.PM_Attack:set_intercept_time(60000);
SUnit_Sam_V_05.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_05.PM_Attack:set_completion_callback(function() SUnit_Sam_V_05.PM_Attack_02:start() end);
SUnit_Sam_V_05.PM_Attack:add_waypoint(v(-450, 340), false, 0, r_to_d(3.01), 33);

SUnit_Sam_V_05.PM_Attack_02 = patrol_manager:new("Sam_V_05_Attack_02", SUnit_Sam_V_05, Alliance_Rom:armies(), 100);
SUnit_Sam_V_05.PM_Attack_02:set_intercept_time(60000);
SUnit_Sam_V_05.PM_Attack_02:add_waypoint(v(-312.37, 248.86), true, -1, r_to_d(3.01), 33);













--
-- Siege position attack
--

Pos_Rom_01_Siege_Attack_Start = v(-311.194,259.762)
Orient_Rom_01_Siege_Attack_Start = r_to_d(-1.30676)
Width_Rom_01_Siege_Attack_Start = 17.4106

Pos_Rom_02_Siege_Attack_Start = v(-332.565,246.248)
Orient_Rom_02_Siege_Attack_Start = r_to_d(1.81163)
Width_Rom_02_Siege_Attack_Start = 16.4177

Pos_Rom_03_Siege_Attack_Start = v(-323.888,281.628)
Orient_Rom_03_Siege_Attack_Start = r_to_d(1.81777)
Width_Rom_03_Siege_Attack_Start = 17.433

Pos_Rom_04_Siege_Attack_Start = v(-328.291,263.781)
Orient_Rom_04_Siege_Attack_Start = r_to_d(1.80454)
Width_Rom_04_Siege_Attack_Start = 16.5789

Pos_Rom_05_Siege_Attack_Start = v(-365.065,272.829)
Orient_Rom_05_Siege_Attack_Start = r_to_d(1.85909)
Width_Rom_05_Siege_Attack_Start = 22.8887

Pos_Rom_06_Siege_Attack_Start = v(-353.378,252.169)
Orient_Rom_06_Siege_Attack_Start = r_to_d(1.76695)
Width_Rom_06_Siege_Attack_Start = 31.1954

Pos_Rom_07_Siege_Attack_Start = v(-344.409,284.414)
Orient_Rom_07_Siege_Attack_Start = r_to_d(1.79869)
Width_Rom_07_Siege_Attack_Start = 33.4378

function Teleport_Rom_Siege_Attack_Start()
	SUnit_Rom_01.uc:teleport_to_location(Pos_Rom_01_Siege_Attack_Start, Orient_Rom_01_Siege_Attack_Start, Width_Rom_01_Siege_Attack_Start);
	SUnit_Rom_02.uc:teleport_to_location(Pos_Rom_02_Siege_Attack_Start, Orient_Rom_02_Siege_Attack_Start, Width_Rom_02_Siege_Attack_Start);
	SUnit_Rom_03.uc:teleport_to_location(Pos_Rom_03_Siege_Attack_Start, Orient_Rom_03_Siege_Attack_Start, Width_Rom_03_Siege_Attack_Start);
	SUnit_Rom_04.uc:teleport_to_location(Pos_Rom_04_Siege_Attack_Start, Orient_Rom_04_Siege_Attack_Start, Width_Rom_04_Siege_Attack_Start);
	SUnit_Rom_05.uc:teleport_to_location(Pos_Rom_05_Siege_Attack_Start, Orient_Rom_05_Siege_Attack_Start, Width_Rom_05_Siege_Attack_Start);
	SUnit_Rom_06.uc:teleport_to_location(Pos_Rom_06_Siege_Attack_Start, Orient_Rom_06_Siege_Attack_Start, Width_Rom_06_Siege_Attack_Start);
	SUnit_Rom_07.uc:teleport_to_location(Pos_Rom_07_Siege_Attack_Start, Orient_Rom_07_Siege_Attack_Start, Width_Rom_07_Siege_Attack_Start);
end;




--
-- Samnite Town Advance
--

SUnit_Sam_M_01.Pos_Advance_01 = v(174.6, -362.8)
SUnit_Sam_M_01.Orient_Advance_01 = r_to_d(-1.92)
SUnit_Sam_M_01.Width_Advance_01 = 16.78

SUnit_Sam_M_02.Pos_Advance_01 = v(168.2,-345.1)
SUnit_Sam_M_02.Orient_Advance_01 = r_to_d(-1.92)
SUnit_Sam_M_02.Width_Advance_01 = 16.78

SUnit_Sam_M_03.Pos_Advance_01 = v(161.7,-327.5)
SUnit_Sam_M_03.Orient_Advance_01 = r_to_d(-1.92)
SUnit_Sam_M_03.Width_Advance_01 = 16.78

SUnit_Sam_M_04.Pos_Advance_01 = v(110.3,-527.4)
SUnit_Sam_M_04.Orient_Advance_01 = r_to_d(-1.65)
SUnit_Sam_M_04.Width_Advance_01 = 8.7

SUnit_Sam_M_05.Pos_Advance_01 = v(123.7,-428.2)
SUnit_Sam_M_05.Orient_Advance_01 = r_to_d(-1.74)
SUnit_Sam_M_05.Width_Advance_01 = 14.7

SUnit_Sam_M_06.Pos_Advance_01 = v(129.4,-461.1)
SUnit_Sam_M_06.Orient_Advance_01 = r_to_d(-1.74)
SUnit_Sam_M_06.Width_Advance_01 = 14.7

SUnit_Sam_M_07.Pos_Advance_01 = v(111.3,-539)
SUnit_Sam_M_07.Orient_Advance_01 = r_to_d(-1.65)
SUnit_Sam_M_07.Width_Advance_01 = 8.7

SUnit_Sam_M_08.Pos_Advance_01 = v(108.7,-453.6)
SUnit_Sam_M_08.Orient_Advance_01 = r_to_d(-1.72)
SUnit_Sam_M_08.Width_Advance_01 = 9.7

SUnit_Sam_M_09.Pos_Advance_01 = v(106.9,-442.1)
SUnit_Sam_M_09.Orient_Advance_01 = r_to_d(-1.72)
SUnit_Sam_M_09.Width_Advance_01 = 9.7

SUnit_Sam_M_10.Pos_Advance_01 = v(64.8,-346.4)
SUnit_Sam_M_10.Orient_Advance_01 = r_to_d(-2.36)
SUnit_Sam_M_10.Width_Advance_01 = 10.7

SUnit_Sam_M_11.Pos_Advance_01 = v(162.2,-562.5)
SUnit_Sam_M_11.Orient_Advance_01 = r_to_d(-1.7)
SUnit_Sam_M_11.Width_Advance_01 = 25.9

SUnit_Sam_M_12.Pos_Advance_01 = v(155.2,-509.9)
SUnit_Sam_M_12.Orient_Advance_01 = r_to_d(-1.7)
SUnit_Sam_M_12.Width_Advance_01 = 24.1

SUnit_Sam_M_13.Pos_Advance_01 = v(157.6,-399.8)
SUnit_Sam_M_13.Orient_Advance_01 = r_to_d(-1.92)
SUnit_Sam_M_13.Width_Advance_01 = 27.7

SUnit_Sam_M_14.Pos_Advance_01 = v(97.8,-295.1)
SUnit_Sam_M_14.Orient_Advance_01 = r_to_d(-2.39)
SUnit_Sam_M_14.Width_Advance_01 = 27.7

SUnit_Sam_M_15.Pos_Advance_01 = v(75.4,-274.03)
SUnit_Sam_M_15.Orient_Advance_01 = r_to_d(-2.39)
SUnit_Sam_M_15.Width_Advance_01 = 27.7

SUnit_Sam_M_16.Pos_Advance_01 = v(108.3,-504.3)
SUnit_Sam_M_16.Orient_Advance_01 = r_to_d(-1.69)
SUnit_Sam_M_16.Width_Advance_01 = 36.2

SUnit_Sam_M_17.Pos_Advance_01 = v(141,-439.1)
SUnit_Sam_M_17.Orient_Advance_01 = r_to_d(-1.75)
SUnit_Sam_M_17.Width_Advance_01 = 57.3

SUnit_Sam_M_18.Pos_Advance_01 = v(82.9,-320.7)
SUnit_Sam_M_18.Orient_Advance_01 = r_to_d(-2.36)
SUnit_Sam_M_18.Width_Advance_01 = 48.8

SUnit_Sam_M_19.Pos_Advance_01 = v(131.8,-542.5)
SUnit_Sam_M_19.Orient_Advance_01 = r_to_d(-1.66)
SUnit_Sam_M_19.Width_Advance_01 = 15.7

SUnit_Sam_M_20.Pos_Advance_01 = v(130.2,-523.9)
SUnit_Sam_M_20.Orient_Advance_01 = r_to_d(-1.66)
SUnit_Sam_M_20.Width_Advance_01 = 15.7

SUnit_Sam_M_21.Pos_Advance_01 = v(126.5,-444.7)
SUnit_Sam_M_21.Orient_Advance_01 = r_to_d(-1.74)
SUnit_Sam_M_21.Width_Advance_01 = 14.7

SUnit_Sam_M_22.Pos_Advance_01 = v(55.8,-337.6)
SUnit_Sam_M_22.Orient_Advance_01 = r_to_d(-2.37)
SUnit_Sam_M_22.Width_Advance_01 = 10.7

SUnit_Sam_M_23.Pos_Advance_01 = v(85,-341.3)
SUnit_Sam_M_23.Orient_Advance_01 = r_to_d(-2.37)
SUnit_Sam_M_23.Width_Advance_01 = 14.7

SUnit_Sam_M_24.Pos_Advance_01 = v(73,-329.6)
SUnit_Sam_M_24.Orient_Advance_01 = r_to_d(-2.37)
SUnit_Sam_M_24.Width_Advance_01 = 14.7

SUnit_Sam_M_25.Pos_Advance_01 = v(61.1,-317.9)
SUnit_Sam_M_25.Orient_Advance_01 = r_to_d(-2.37)
SUnit_Sam_M_25.Width_Advance_01 = 14.7

SUnit_Sam_M_26.Pos_Advance_01 = v(158.6,-535.7)
SUnit_Sam_M_26.Orient_Advance_01 = r_to_d(-1.7)
SUnit_Sam_M_26.Width_Advance_01 = 24.1

SUnit_Sam_M_27.Pos_Advance_01 = v(151.7,-484)
SUnit_Sam_M_27.Orient_Advance_01 = r_to_d(-1.70)
SUnit_Sam_M_27.Width_Advance_01 = 24.1

SUnit_Sam_M_28.Pos_Advance_01 = v(147.4,-371.8)
SUnit_Sam_M_28.Orient_Advance_01 = r_to_d(-1.92)
SUnit_Sam_M_28.Width_Advance_01 = 25.9

SUnit_Sam_M_29.Pos_Advance_01 = v(137.6,-344.6)
SUnit_Sam_M_29.Orient_Advance_01 = r_to_d(-1.92)
SUnit_Sam_M_29.Width_Advance_01 = 25.9

SUnit_Sam_M_30.Pos_Advance_01 = v(120.1,-316.1)
SUnit_Sam_M_30.Orient_Advance_01 = r_to_d(-2.39)
SUnit_Sam_M_30.Width_Advance_01 = 27.7


SUnit_Sam_M_01.River_Advance_Waypoints = {
	waypoint:new(v(236.6, -261.2), false),
	waypoint:new(SUnit_Sam_M_01.Pos_Advance_01, true, 0, SUnit_Sam_M_01.Orient_Advance_01, SUnit_Sam_M_01.Width_Advance_01)
};

SUnit_Sam_M_02.River_Advance_Waypoints = {
	waypoint:new(v(226.4, -248.6), false),
	waypoint:new(SUnit_Sam_M_02.Pos_Advance_01, true, 0, SUnit_Sam_M_02.Orient_Advance_01, SUnit_Sam_M_02.Width_Advance_01)
};

SUnit_Sam_M_03.River_Advance_Waypoints = {
	waypoint:new(v(216.2, -236.1), false),
	waypoint:new(SUnit_Sam_M_03.Pos_Advance_01, true, 0, SUnit_Sam_M_03.Orient_Advance_01, SUnit_Sam_M_03.Width_Advance_01)
};

SUnit_Sam_M_04.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_04.Pos_Advance_01, true, 0, SUnit_Sam_M_04.Orient_Advance_01, SUnit_Sam_M_04.Width_Advance_01)
};

SUnit_Sam_M_05.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_05.Pos_Advance_01, true, 0, SUnit_Sam_M_05.Orient_Advance_01, SUnit_Sam_M_05.Width_Advance_01)
};

SUnit_Sam_M_06.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_06.Pos_Advance_01, true, 0, SUnit_Sam_M_06.Orient_Advance_01, SUnit_Sam_M_06.Width_Advance_01)
};

SUnit_Sam_M_07.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_07.Pos_Advance_01, true, 0, SUnit_Sam_M_07.Orient_Advance_01, SUnit_Sam_M_07.Width_Advance_01)
};

SUnit_Sam_M_08.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_08.Pos_Advance_01, true, 0, SUnit_Sam_M_08.Orient_Advance_01, SUnit_Sam_M_08.Width_Advance_01)
};

SUnit_Sam_M_09.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_09.Pos_Advance_01, true, 0, SUnit_Sam_M_09.Orient_Advance_01, SUnit_Sam_M_09.Width_Advance_01)
};

SUnit_Sam_M_10.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_10.Pos_Advance_01, true, 0, SUnit_Sam_M_10.Orient_Advance_01, SUnit_Sam_M_10.Width_Advance_01)
};

SUnit_Sam_M_11.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_11.Pos_Advance_01, true, 0, SUnit_Sam_M_11.Orient_Advance_01, SUnit_Sam_M_11.Width_Advance_01)
};

SUnit_Sam_M_12.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_12.Pos_Advance_01, true, 0, SUnit_Sam_M_12.Orient_Advance_01, SUnit_Sam_M_12.Width_Advance_01)
};

SUnit_Sam_M_13.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_13.Pos_Advance_01, true, 0, SUnit_Sam_M_13.Orient_Advance_01, SUnit_Sam_M_13.Width_Advance_01)
};

SUnit_Sam_M_14.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_14.Pos_Advance_01, true, 0, SUnit_Sam_M_14.Orient_Advance_01, SUnit_Sam_M_14.Width_Advance_01)
};

SUnit_Sam_M_15.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_15.Pos_Advance_01, true, 0, SUnit_Sam_M_15.Orient_Advance_01, SUnit_Sam_M_15.Width_Advance_01)
};

SUnit_Sam_M_16.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_16.Pos_Advance_01, true, 0, SUnit_Sam_M_16.Orient_Advance_01, SUnit_Sam_M_16.Width_Advance_01)
};

SUnit_Sam_M_17.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_17.Pos_Advance_01, true, 0, SUnit_Sam_M_17.Orient_Advance_01, SUnit_Sam_M_17.Width_Advance_01)
};

SUnit_Sam_M_18.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_18.Pos_Advance_01, true, 0, SUnit_Sam_M_18.Orient_Advance_01, SUnit_Sam_M_18.Width_Advance_01)
};

SUnit_Sam_M_19.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_19.Pos_Advance_01, true, 0, SUnit_Sam_M_19.Orient_Advance_01, SUnit_Sam_M_19.Width_Advance_01)
};

SUnit_Sam_M_20.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_20.Pos_Advance_01, true, 0, SUnit_Sam_M_20.Orient_Advance_01, SUnit_Sam_M_20.Width_Advance_01)
};

SUnit_Sam_M_21.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_21.Pos_Advance_01, true, 0, SUnit_Sam_M_21.Orient_Advance_01, SUnit_Sam_M_21.Width_Advance_01)
};

SUnit_Sam_M_22.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_22.Pos_Advance_01, true, 0, SUnit_Sam_M_22.Orient_Advance_01, SUnit_Sam_M_22.Width_Advance_01)
};

SUnit_Sam_M_23.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_23.Pos_Advance_01, true, 0, SUnit_Sam_M_23.Orient_Advance_01, SUnit_Sam_M_23.Width_Advance_01)
};

SUnit_Sam_M_24.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_24.Pos_Advance_01, true, 0, SUnit_Sam_M_24.Orient_Advance_01, SUnit_Sam_M_24.Width_Advance_01)
};

SUnit_Sam_M_25.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_25.Pos_Advance_01, true, 0, SUnit_Sam_M_25.Orient_Advance_01, SUnit_Sam_M_25.Width_Advance_01)
};

SUnit_Sam_M_26.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_26.Pos_Advance_01, true, 0, SUnit_Sam_M_26.Orient_Advance_01, SUnit_Sam_M_26.Width_Advance_01)
};

SUnit_Sam_M_27.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_27.Pos_Advance_01, true, 0, SUnit_Sam_M_27.Orient_Advance_01, SUnit_Sam_M_27.Width_Advance_01)
};

SUnit_Sam_M_28.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_28.Pos_Advance_01, true, 0, SUnit_Sam_M_28.Orient_Advance_01, SUnit_Sam_M_28.Width_Advance_01)
};

SUnit_Sam_M_29.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_29.Pos_Advance_01, true, 0, SUnit_Sam_M_29.Orient_Advance_01, SUnit_Sam_M_29.Width_Advance_01)
};

SUnit_Sam_M_30.River_Advance_Waypoints = {
	waypoint:new(SUnit_Sam_M_30.Pos_Advance_01, true, 0, SUnit_Sam_M_30.Orient_Advance_01, SUnit_Sam_M_30.Width_Advance_01)
};


-- South bridge attackers
Samnite_City_Sunits_South = {
	SUnit_Sam_M_04,
	SUnit_Sam_M_07,
	SUnit_Sam_M_11,
	SUnit_Sam_M_12,
	SUnit_Sam_M_16,
	SUnit_Sam_M_19,
	SUnit_Sam_M_20,
	SUnit_Sam_M_26,
	SUnit_Sam_M_27
};

-- North bridge attackers
Samnite_City_Sunits_North = {
	SUnit_Sam_M_01,
	SUnit_Sam_M_02,
	SUnit_Sam_M_03,
	SUnit_Sam_M_05,
	SUnit_Sam_M_06,
	SUnit_Sam_M_08,
	SUnit_Sam_M_09,
	SUnit_Sam_M_10,
	SUnit_Sam_M_13,
	SUnit_Sam_M_14,
	SUnit_Sam_M_15,
	SUnit_Sam_M_17,
	SUnit_Sam_M_18,
	SUnit_Sam_M_21,
	SUnit_Sam_M_22,
	SUnit_Sam_M_23,
	SUnit_Sam_M_24,
	SUnit_Sam_M_25,
	SUnit_Sam_M_28,
	SUnit_Sam_M_29,
	SUnit_Sam_M_30
};


function Populate_River_Advance_Callbacks(t, callback)
	for i = 1, #t do
		local current_sunit = t[i];
		current_sunit.River_Advance_Callback = callback;
	end;
end;



BOOL_River_Advance_Callbacks_Populated = false;

-- Start the Samnite advance from the hill to the river
function Start_Samnite_Advance_To_River()
	-- fill in the river advance callbacks if they're not already
	if not BOOL_River_Advance_Callbacks_Populated then
		BOOL_River_Advance_Callbacks_Populated = true;
		
		Populate_River_Advance_Callbacks(Samnite_City_Sunits_South, Samnite_Unit_At_River_South);
		Populate_River_Advance_Callbacks(Samnite_City_Sunits_North, Samnite_Unit_At_River_North);
	end;


	-- clean up any previous advances, as this function can be called multiple times
	bm:remove_process("Samnite_Advance_To_River");
	
	bm:out("Start_Samnite_Advance_To_River() called");
	
	for i = 1, #Samnite_City_Sunits do
		-- teleport all the attackers back to their start locations
		local current_sunit = Samnite_City_Sunits[i];
		current_sunit:teleport_to_start_location();
		
		current_sunit.PM_Advance_To_River = patrol_manager:new(current_sunit.name .. "_Advance_To_River", current_sunit, Alliance_Rom:armies(), 0);
		current_sunit.PM_Advance_To_River:set_completion_callback(current_sunit.River_Advance_Callback);
	
		-- build their list of waypoints
		for i = 1, #current_sunit.River_Advance_Waypoints do
			local current_wp = current_sunit.River_Advance_Waypoints[i];
			current_sunit.PM_Advance_To_River:add_waypoint(current_wp.pos, current_wp.speed, current_wp.wait_time, current_wp.orient, current_wp.width);
		end;
		
		-- wait if there's a delay programmed in, otherwise go immediately
		if current_sunit.Advance_River_Delay then
			bm:callback(function() current_sunit.PM_Advance_To_River:start() end, current_sunit.Advance_River_Delay, "Samnite_Advance_To_River");
		else
			current_sunit.PM_Advance_To_River:start();
		end;
	end;
end;






--
--	Samnite attack across bridge into town
--

Pos_Samnite_Town_Attack_North_Bridge = v(-14, -414);
Pos_Samnite_Town_Attack_Mid_Bridge = v(6, -458);
Pos_Samnite_Town_Attack_South_Bridge = v(11, -537);

SUnit_Sam_M_04.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_South_Bridge, true)};
SUnit_Sam_M_07.WP_List_Attack_Bridge_01 = {
	waypoint:new(v(111.1, -533), true, 12000, r_to_d(-1.63), 9.8),
	waypoint:new(Pos_Samnite_Town_Attack_South_Bridge, true)
};

SUnit_Sam_M_08.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_Mid_Bridge, true)};
SUnit_Sam_M_09.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_Mid_Bridge, true)};

SUnit_Sam_M_10.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_North_Bridge, true)};
SUnit_Sam_M_22.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_North_Bridge, true)};















--
-- Roman town response
--

POS_Bridge_Combat_South = v(45, -535);
POS_Bridge_Combat_Mid = v(47, -454);
POS_Bridge_Combat_North = v(12, -391.3);


-- north bridge melee
SUnit_Rom_T_02.WP_Defence_Bridge_01 = waypoint:new(POS_Bridge_Combat_North, false, -1, r_to_d(0.73), 8.2);	-- for checkpoint teleport later
SUnit_Rom_T_02.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_02_Defence_Bridge_01", SUnit_Rom_T_02, Alliance_Sam:armies(), 70);
SUnit_Rom_T_02.PM_Defence_Bridge_01:set_intercept_time(45000);
SUnit_Rom_T_02.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_02.start_position, true, -1, SUnit_Rom_T_02.start_bearing, SUnit_Rom_T_02.start_width);

-- north bridge ranged
SUnit_Rom_T_09.WP_Defence_Bridge_01 = waypoint:new(v(-14.1, -439.7), true, 0, r_to_d(1.13), 59.07);
SUnit_Rom_T_09.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_09_Defence_Bridge_01", SUnit_Rom_T_09, Alliance_Sam:armies(), 0);
SUnit_Rom_T_09.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_09.WP_Defence_Bridge_01);

-- mid bridge melee
SUnit_Rom_T_16.WP_Defence_Bridge_01 = waypoint:new(POS_Bridge_Combat_Mid, false, -1, r_to_d(1.45), 8.3);	-- for checkpoint teleport later
SUnit_Rom_T_16.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_16_Defence_Bridge_01", SUnit_Rom_T_16, Alliance_Sam:armies(), 70);
SUnit_Rom_T_16.PM_Defence_Bridge_01:set_intercept_time(45000);
SUnit_Rom_T_16.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_16.start_position, true, -1, SUnit_Rom_T_16.start_bearing, SUnit_Rom_T_16.start_width);

-- south bridge melee
SUnit_Rom_T_05.WP_Defence_Bridge_01 = waypoint:new(POS_Bridge_Combat_South, false, -1, r_to_d(1.52), 8.5);	-- for checkpoint teleport later
SUnit_Rom_T_05.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_05_Defence_Bridge_01", SUnit_Rom_T_05, Alliance_Sam:armies(), 70);
SUnit_Rom_T_05.PM_Defence_Bridge_01:set_intercept_time(45000);
SUnit_Rom_T_05.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_05.start_position, true, -1, SUnit_Rom_T_05.start_bearing, SUnit_Rom_T_05.start_width);

-- south bridge ranged
SUnit_Rom_T_10.WP_Defence_Bridge_01 = waypoint:new(v(6.84, -537.89), true, 0, r_to_d(1.56), 31.47);
SUnit_Rom_T_10.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_10_Defence_Bridge_01", SUnit_Rom_T_10, Alliance_Sam:armies(), 0);
SUnit_Rom_T_10.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_10.WP_Defence_Bridge_01);














--
-- Roman town defence 01
--

AI_Roman_Town_Defence_N_Gate_Plaza = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_S_Gate_Plaza = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_S_Bridge_Street = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_N_Bridge_Street = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_N_Gate_Ext = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_NW_Plaza = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_W_Plaza = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_SE_Plaza = Alliance_Rom:create_ai_unit_planner();

POS_N_Gate_Plaza = v(-265, -500);
POS_S_Gate_Plaza = v(-220, -610);
POS_S_Bridge_Street = v(-80, -550);
POS_N_Bridge_Street = v(-170, -480);
POS_N_Gate_Ext = v(-250, -415);
POS_NW_Plaza = v(-420, -475);
POS_W_Plaza = v(-400, -670);
POS_SE_Plaza = v(-200, -775);



-- send a unit to a position with a patrol manager, and then 
function Send_Unit_To_Defend_Position(sunit, pos, enemy_alliance, ai_planner, range)
	sunit.pm_send_unit_to_defend_position = patrol_manager:new(sunit.name .. "_send_unit_to_defend_position", sunit, enemy_alliance:armies(), 20);
	sunit.pm_send_unit_to_defend_position:set_completion_callback(
		function()
			bm:out(sunit.name .. " has moved into position, starting defence");
			ai_planner:add_units(sunit.unit);
			ai_planner:defend_position(pos, range);
		end
	);
	sunit.pm_send_unit_to_defend_position:add_waypoint(pos, true);
	sunit.pm_send_unit_to_defend_position:start();
end;



function SUnit_Rom_T_01.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_01, POS_N_Gate_Plaza, Alliance_Sam, AI_Roman_Town_Defence_N_Gate_Plaza, 50);
end;

function SUnit_Rom_T_02.Town_Defence_Action_01()
	SUnit_Rom_T_02.uc:release_control();		-- failsafe, should be routing
end;

function SUnit_Rom_T_03.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_03, POS_N_Bridge_Street, Alliance_Sam, AI_Roman_Town_Defence_N_Bridge_Street, 35);
end;

function SUnit_Rom_T_04.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_04, POS_N_Bridge_Street, Alliance_Sam, AI_Roman_Town_Defence_N_Bridge_Street, 35);
end;

function SUnit_Rom_T_05.Town_Defence_Action_01()
	SUnit_Rom_T_05.uc:release_control();		-- failsafe, should be routing
end;

function SUnit_Rom_T_06.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_06, POS_S_Bridge_Street, Alliance_Sam, AI_Roman_Town_Defence_S_Bridge_Street, 50);
	--[[
	SUnit_Rom_T_06.PM_Town_Defence_01 = patrol_manager:new("Rom_T_06_Town_Defence_01", SUnit_Rom_T_06, Alliance_Sam:armies(), 25);
	SUnit_Rom_T_06.PM_Town_Defence_01:add_waypoint(v(-74, -543.3), true, -1, r_to_d(1.29), 21.26);
	SUnit_Rom_T_06.PM_Town_Defence_01:start();
	]]
end;

function SUnit_Rom_T_07.Town_Defence_Action_01()	
	Send_Unit_To_Defend_Position(SUnit_Rom_T_07, POS_S_Bridge_Street, Alliance_Sam, AI_Roman_Town_Defence_S_Gate_Plaza, 50);
end;

function SUnit_Rom_T_08.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_08, POS_N_Gate_Ext, Alliance_Sam, AI_Roman_Town_Defence_N_Gate_Ext, 30);
end;

function SUnit_Rom_T_09.Town_Defence_Action_01()
	SUnit_Rom_T_09.PM_Defence_Bridge_01:stop();
	SUnit_Rom_T_09.uc:take_control();
	SUnit_Rom_T_09.uc:occupy_zone(v(-203, -494), true);
end;

function SUnit_Rom_T_10.Town_Defence_Action_01()
	SUnit_Rom_T_10.PM_Defence_Bridge_01:stop();
	SUnit_Rom_T_10.uc:take_control();
	SUnit_Rom_T_10.uc:occupy_zone(v(-200, -466), true);
end;

function SUnit_Rom_T_11.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_11, POS_NW_Plaza, Alliance_Sam, AI_Roman_Town_Defence_NW_Plaza, 50);
end;

function SUnit_Rom_T_12.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_12, POS_N_Gate_Plaza, Alliance_Sam, AI_Roman_Town_Defence_N_Gate_Plaza, 50);
end;

function SUnit_Rom_T_13.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_13, POS_N_Gate_Ext, Alliance_Sam, AI_Roman_Town_Defence_N_Gate_Ext, 30);
end;

function SUnit_Rom_T_14.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_14, POS_S_Gate_Plaza, Alliance_Sam, AI_Roman_Town_Defence_S_Gate_Plaza, 50);
end;

function SUnit_Rom_T_15.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_15, POS_N_Bridge_Street, Alliance_Sam, AI_Roman_Town_Defence_N_Bridge_Street, 35);
end;

function SUnit_Rom_T_16.Town_Defence_Action_01()
	SUnit_Rom_T_16.uc:release_control();		-- failsafe, should be routing
end;

function SUnit_Rom_T_17.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_17, POS_S_Gate_Plaza, Alliance_Sam, AI_Roman_Town_Defence_S_Gate_Plaza, 50);
end;

function SUnit_Rom_T_18.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_18, POS_SE_Plaza, Alliance_Sam, AI_Roman_Town_Defence_SE_Plaza, 50);
end;

function SUnit_Rom_T_19.Town_Defence_Action_01()
	-- do nothing, slingers are already on the walls
end;

function SUnit_Rom_T_20.Town_Defence_Action_01()
	-- do nothing, slingers are already on the walls
end;






















--
-- Samnite Town Attack
--

POS_Bridgehead_Ford = v(-130, -110);
POS_Bridgehead_North = v(60, -343);
POS_Bridgehead_Mid = v(105, -449);
POS_Bridgehead_South = v(111, -533);


function SUnit_Sam_M_01.Town_Attack_Action_01()
	SUnit_Sam_M_01.PM_Town_Attack_01 = patrol_manager:new("Sam_M_01_Town_Attack_01", SUnit_Sam_M_01, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_01.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_01.uc:release_control() end);
	SUnit_Sam_M_01.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_01.PM_Town_Attack_01:add_waypoint(POS_SE_Plaza, false, 0);
	SUnit_Sam_M_01.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, false, 30000);
	SUnit_Sam_M_01.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, false, 0);
	
	bm:callback(function() SUnit_Sam_M_01.PM_Town_Attack_01:start() end, 30000);
end;

function SUnit_Sam_M_02.Town_Attack_Action_01()
	SUnit_Sam_M_02.PM_Town_Attack_01 = patrol_manager:new("Sam_M_02_Town_Attack_01", SUnit_Sam_M_02, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_02.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_02.uc:release_control() end);
	SUnit_Sam_M_02.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_02.PM_Town_Attack_01:add_waypoint(POS_SE_Plaza, false, 0);
	SUnit_Sam_M_02.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, false, 30000);
	SUnit_Sam_M_02.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, false, 0);
	
	bm:callback(function() SUnit_Sam_M_02.PM_Town_Attack_01:start() end, 31000);
end;

function SUnit_Sam_M_03.Town_Attack_Action_01()
	SUnit_Sam_M_03.PM_Town_Attack_01 = patrol_manager:new("Sam_M_03_Town_Attack_01", SUnit_Sam_M_03, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_03.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_03.uc:release_control() end);
	SUnit_Sam_M_03.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_03.PM_Town_Attack_01:add_waypoint(POS_SE_Plaza, false, 0);
	SUnit_Sam_M_03.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, false, 30000);
	SUnit_Sam_M_03.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, false, 0);
	
	bm:callback(function() SUnit_Sam_M_03.PM_Town_Attack_01:start() end, 32000);
end;


function SUnit_Sam_M_04.Town_Attack_Action_01()
	SUnit_Sam_M_04.PM_Town_Attack_01 = patrol_manager:new("Sam_M_04_Town_Attack_01", SUnit_Sam_M_04, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_04.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_04.uc:release_control() end);
	SUnit_Sam_M_04.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_04.PM_Town_Attack_01:add_waypoint(POS_SE_Plaza, true, 0);
	SUnit_Sam_M_04.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_04.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 0);
	SUnit_Sam_M_04.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_05.Town_Attack_Action_01()
	SUnit_Sam_M_05.PM_Town_Attack_01 = patrol_manager:new("Sam_M_05_Town_Attack_01", SUnit_Sam_M_05, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_05.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_05.uc:release_control() end);
	SUnit_Sam_M_05.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_05.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_Mid, false);
	SUnit_Sam_M_05.PM_Town_Attack_01:add_waypoint(POS_S_Bridge_Street, true, 30000);
	SUnit_Sam_M_05.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_05.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_05.PM_Town_Attack_01:add_waypoint(POS_NW_Plaza, true, 30000);
	SUnit_Sam_M_05.PM_Town_Attack_01:start();
end;

function SUnit_Sam_M_06.Town_Attack_Action_01()
	SUnit_Sam_M_06.PM_Town_Attack_01 = patrol_manager:new("Sam_M_06_Town_Attack_01", SUnit_Sam_M_06, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_06.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_06.uc:release_control() end);
	SUnit_Sam_M_06.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_06.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_Mid, false);
	SUnit_Sam_M_06.PM_Town_Attack_01:add_waypoint(POS_S_Bridge_Street, true, 0);
	SUnit_Sam_M_06.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 0);
	SUnit_Sam_M_06.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 0);
	SUnit_Sam_M_06.PM_Town_Attack_01:add_waypoint(POS_NW_Plaza, true, 30000);
	SUnit_Sam_M_06.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_07.Town_Attack_Action_01()
	SUnit_Sam_M_07.PM_Town_Attack_01 = patrol_manager:new("Sam_M_07_Town_Attack_01", SUnit_Sam_M_07, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_07.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_07.uc:release_control() end);
	SUnit_Sam_M_07.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_07.PM_Town_Attack_01:add_waypoint(v(-80, -452), true, 0);
	SUnit_Sam_M_07.PM_Town_Attack_01:add_waypoint(v(-190, -370), true, 0);
	SUnit_Sam_M_07.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_07.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_07.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_08.Town_Attack_Action_01()
	SUnit_Sam_M_08.PM_Town_Attack_01 = patrol_manager:new("Sam_M_08_Town_Attack_01", SUnit_Sam_M_08, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_08.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_08.uc:release_control() end);
	SUnit_Sam_M_08.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_08.PM_Town_Attack_01:add_waypoint(v(-90, -454), true, 0);
	SUnit_Sam_M_08.PM_Town_Attack_01:add_waypoint(v(-180, -370), false, 0);
	SUnit_Sam_M_08.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_08.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_08.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_09.Town_Attack_Action_01()
	SUnit_Sam_M_09.PM_Town_Attack_01 = patrol_manager:new("Sam_M_09_Town_Attack_01", SUnit_Sam_M_09, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_09.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_09.uc:release_control() end);
	SUnit_Sam_M_09.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_09.PM_Town_Attack_01:add_waypoint(POS_N_Bridge_Street, true, 30000);
	SUnit_Sam_M_09.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Ext, true, 30000);
	SUnit_Sam_M_09.PM_Town_Attack_01:add_waypoint(POS_NW_Plaza, true, 30000);
	SUnit_Sam_M_09.PM_Town_Attack_01:add_waypoint(POS_W_Plaza, true, 30000);
	SUnit_Sam_M_09.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_10.Town_Attack_Action_01()
	SUnit_Sam_M_10.PM_Town_Attack_01 = patrol_manager:new("Sam_M_10_Town_Attack_01", SUnit_Sam_M_10, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_10.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_10.uc:release_control() end);
	SUnit_Sam_M_10.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_10.PM_Town_Attack_01:add_waypoint(POS_N_Bridge_Street, true, 0);
	SUnit_Sam_M_10.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Ext, true, 0);
	SUnit_Sam_M_10.PM_Town_Attack_01:add_waypoint(POS_NW_Plaza, true, 0);
	SUnit_Sam_M_10.PM_Town_Attack_01:add_waypoint(POS_W_Plaza, true, 0);
	SUnit_Sam_M_10.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 0);
	SUnit_Sam_M_10.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_11.Town_Attack_Action_01()
	SUnit_Sam_M_11.PM_Town_Attack_01 = patrol_manager:new("Sam_M_11_Town_Attack_01", SUnit_Sam_M_11, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_11.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_11.uc:release_control() end);
	SUnit_Sam_M_11.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_11.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_South, false);
	SUnit_Sam_M_11.PM_Town_Attack_01:add_waypoint(POS_SE_Plaza, true, 0);
	SUnit_Sam_M_11.PM_Town_Attack_01:add_waypoint(POS_W_Plaza, true, 30000);
	SUnit_Sam_M_11.PM_Town_Attack_01:add_waypoint(POS_NW_Plaza, true, 30000);
	SUnit_Sam_M_11.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_12.Town_Attack_Action_01()
	SUnit_Sam_M_12.PM_Town_Attack_01 = patrol_manager:new("Sam_M_12_Town_Attack_01", SUnit_Sam_M_12, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_12.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_12.uc:release_control() end);
	SUnit_Sam_M_12.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_12.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_South, false);
	SUnit_Sam_M_12.PM_Town_Attack_01:add_waypoint(POS_S_Bridge_Street, true, 0);
	SUnit_Sam_M_12.PM_Town_Attack_01:add_waypoint(POS_N_Bridge_Street, true, 0);
	SUnit_Sam_M_12.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Ext, true, 0);
	SUnit_Sam_M_12.PM_Town_Attack_01:add_waypoint(POS_NW_Plaza, true, 30000);
	SUnit_Sam_M_12.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_13.Town_Attack_Action_01()
	SUnit_Sam_M_13.PM_Town_Attack_01 = patrol_manager:new("Sam_M_13_Town_Attack_01", SUnit_Sam_M_13, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_13.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_13.uc:release_control() end);
	SUnit_Sam_M_13.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_13.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_Mid, false);
	SUnit_Sam_M_13.PM_Town_Attack_01:add_waypoint(POS_S_Bridge_Street, true, 0);
	SUnit_Sam_M_13.PM_Town_Attack_01:add_waypoint(POS_N_Bridge_Street, true, 10000);
	SUnit_Sam_M_13.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Ext, true, 0);
	SUnit_Sam_M_13.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_13.PM_Town_Attack_01:add_waypoint(POS_W_Plaza, true, 30000);
	SUnit_Sam_M_13.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_14.Town_Attack_Action_01()
	SUnit_Sam_M_14.PM_Town_Attack_01 = patrol_manager:new("Sam_M_14_Town_Attack_01", SUnit_Sam_M_14, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_14.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_14.uc:release_control() end);
	SUnit_Sam_M_14.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_14.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_North, false);
	SUnit_Sam_M_14.PM_Town_Attack_01:add_waypoint(v(-80, -452), true, 0);
	SUnit_Sam_M_14.PM_Town_Attack_01:add_waypoint(v(-190, -370), true, 0);
	SUnit_Sam_M_14.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_14.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_14.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_15.Town_Attack_Action_01()
	SUnit_Sam_M_15.PM_Town_Attack_01 = patrol_manager:new("Sam_M_15_Town_Attack_01", SUnit_Sam_M_15, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_15.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_15.uc:release_control() end);
	SUnit_Sam_M_15.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_15.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_North, false);
	SUnit_Sam_M_15.PM_Town_Attack_01:add_waypoint(v(-90, -454), true, 0);
	SUnit_Sam_M_15.PM_Town_Attack_01:add_waypoint(v(-180, -370), false, 0);
	SUnit_Sam_M_15.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_15.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_15.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_16.Town_Attack_Action_01()
	SUnit_Sam_M_16.PM_Town_Attack_01 = patrol_manager:new("Sam_M_16_Town_Attack_01", SUnit_Sam_M_16, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_16.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_16.uc:release_control() end);
	SUnit_Sam_M_16.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_16.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_South, false);
	SUnit_Sam_M_16.PM_Town_Attack_01:add_waypoint(POS_S_Bridge_Street, true, 0);
	SUnit_Sam_M_16.PM_Town_Attack_01:add_waypoint(POS_SE_Plaza, true, 0);
	SUnit_Sam_M_16.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 0);
	SUnit_Sam_M_16.PM_Town_Attack_01:start();	
end;


function SUnit_Sam_M_17.Town_Attack_Action_01()
	SUnit_Sam_M_17.PM_Town_Attack_01 = patrol_manager:new("Sam_M_17_Town_Attack_01", SUnit_Sam_M_17, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_17.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_17.uc:release_control() end);
	SUnit_Sam_M_17.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_17.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_Mid, false);
	SUnit_Sam_M_17.PM_Town_Attack_01:add_waypoint(POS_S_Bridge_Street, true, 0);
	SUnit_Sam_M_17.PM_Town_Attack_01:add_waypoint(POS_NW_Plaza, true, 0);
	SUnit_Sam_M_17.PM_Town_Attack_01:start();	
end;


function SUnit_Sam_M_18.Town_Attack_Action_01()
	SUnit_Sam_M_18.PM_Town_Attack_01 = patrol_manager:new("Sam_M_18_Town_Attack_01", SUnit_Sam_M_18, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_18.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_18.uc:release_control() end);
	SUnit_Sam_M_18.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_18.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_North, false);
	SUnit_Sam_M_18.PM_Town_Attack_01:add_waypoint(v(-78.1, -460.7), true, -1, r_to_d(-1.93), 41.5);
	SUnit_Sam_M_18.PM_Town_Attack_01:start();	
end;


function SUnit_Sam_M_19.Town_Attack_Action_01()
	SUnit_Sam_M_19.PM_Town_Attack_01 = patrol_manager:new("Sam_M_19_Town_Attack_01", SUnit_Sam_M_19, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_19.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_19.uc:release_control() end);
	SUnit_Sam_M_19.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_19.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_South, false);
	SUnit_Sam_M_19.PM_Town_Attack_01:add_waypoint(POS_S_Bridge_Street, true, 0);
	SUnit_Sam_M_19.PM_Town_Attack_01:add_waypoint(POS_SE_Plaza, true, 0);
	SUnit_Sam_M_19.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 0);
	SUnit_Sam_M_19.PM_Town_Attack_01:start();	
end;


function SUnit_Sam_M_20.Town_Attack_Action_01()
	SUnit_Sam_M_20.PM_Town_Attack_01 = patrol_manager:new("Sam_M_20_Town_Attack_01", SUnit_Sam_M_20, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_20.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_20.uc:release_control() end);
	SUnit_Sam_M_20.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_20.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_South, false);
	SUnit_Sam_M_20.PM_Town_Attack_01:add_waypoint(POS_N_Bridge_Street, true, 0);
	SUnit_Sam_M_20.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 0);
	SUnit_Sam_M_20.PM_Town_Attack_01:start();	
end;


function SUnit_Sam_M_21.Town_Attack_Action_01()
	SUnit_Sam_M_21.PM_Town_Attack_01 = patrol_manager:new("Sam_M_21_Town_Attack_01", SUnit_Sam_M_21, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_21.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_21.uc:release_control() end);
	SUnit_Sam_M_21.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_21.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_Mid, false);
	SUnit_Sam_M_21.PM_Town_Attack_01:add_waypoint(v(-90, -454), true, 0);
	SUnit_Sam_M_21.PM_Town_Attack_01:add_waypoint(v(-180, -370), false, 0);
	SUnit_Sam_M_21.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_21.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_21.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_22.Town_Attack_Action_01()
	SUnit_Sam_M_22.PM_Town_Attack_01 = patrol_manager:new("Sam_M_22_Town_Attack_01", SUnit_Sam_M_22, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_22.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_22.uc:release_control() end);
	SUnit_Sam_M_22.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_22.PM_Town_Attack_01:add_waypoint(v(-90, -454), true, 0);
	SUnit_Sam_M_22.PM_Town_Attack_01:add_waypoint(v(-180, -370), false, 0);
	SUnit_Sam_M_22.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_22.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_22.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_23.Town_Attack_Action_01()
	SUnit_Sam_M_23.PM_Town_Attack_01 = patrol_manager:new("Sam_M_23_Town_Attack_01", SUnit_Sam_M_23, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_23.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_23.uc:release_control() end);
	SUnit_Sam_M_23.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_23.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_North, false);
	SUnit_Sam_M_23.PM_Town_Attack_01:add_waypoint(POS_N_Bridge_Street, true, 10000);
	SUnit_Sam_M_23.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Ext, true, 0);
	SUnit_Sam_M_23.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_23.PM_Town_Attack_01:add_waypoint(POS_W_Plaza, true, 30000);
	SUnit_Sam_M_23.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_24.Town_Attack_Action_01()
	SUnit_Sam_M_24.PM_Town_Attack_01 = patrol_manager:new("Sam_M_24_Town_Attack_01", SUnit_Sam_M_24, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_24.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_24.uc:release_control() end);
	SUnit_Sam_M_24.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_24.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_North, false);
	SUnit_Sam_M_24.PM_Town_Attack_01:add_waypoint(POS_N_Bridge_Street, true, 10000);
	SUnit_Sam_M_24.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Ext, true, 0);
	SUnit_Sam_M_24.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_24.PM_Town_Attack_01:add_waypoint(POS_W_Plaza, true, 30000);
	SUnit_Sam_M_24.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_25.Town_Attack_Action_01()
	SUnit_Sam_M_25.PM_Town_Attack_01 = patrol_manager:new("Sam_M_25_Town_Attack_01", SUnit_Sam_M_25, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_25.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_25.uc:release_control() end);
	SUnit_Sam_M_25.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_25.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_North, false);
	SUnit_Sam_M_25.PM_Town_Attack_01:add_waypoint(POS_N_Bridge_Street, true, 10000);
	SUnit_Sam_M_25.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Ext, true, 0);
	SUnit_Sam_M_25.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_25.PM_Town_Attack_01:add_waypoint(POS_W_Plaza, true, 30000);
	SUnit_Sam_M_25.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_26.Town_Attack_Action_01()
	SUnit_Sam_M_26.PM_Town_Attack_01 = patrol_manager:new("Sam_M_26_Town_Attack_01", SUnit_Sam_M_26, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_26.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_26.uc:release_control() end);
	SUnit_Sam_M_26.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_26.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_South, false);
	SUnit_Sam_M_26.PM_Town_Attack_01:add_waypoint(POS_SE_Plaza, true, 10000);
	SUnit_Sam_M_26.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_26.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_27.Town_Attack_Action_01()
	SUnit_Sam_M_27.PM_Town_Attack_01 = patrol_manager:new("Sam_M_27_Town_Attack_01", SUnit_Sam_M_27, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_27.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_27.uc:release_control() end);
	SUnit_Sam_M_27.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_27.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_South, false);
	SUnit_Sam_M_27.PM_Town_Attack_01:add_waypoint(POS_SE_Plaza, true, 10000);
	SUnit_Sam_M_27.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_27.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_28.Town_Attack_Action_01()
	SUnit_Sam_M_28.PM_Town_Attack_01 = patrol_manager:new("Sam_M_28_Town_Attack_01", SUnit_Sam_M_28, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_28.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_28.uc:release_control() end);
	SUnit_Sam_M_28.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_28.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_Mid, false);
	SUnit_Sam_M_28.PM_Town_Attack_01:add_waypoint(POS_S_Bridge_Street, true, 10000);
	SUnit_Sam_M_28.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_28.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_28.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_29.Town_Attack_Action_01()
	SUnit_Sam_M_29.PM_Town_Attack_01 = patrol_manager:new("Sam_M_29_Town_Attack_01", SUnit_Sam_M_29, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_29.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_29.uc:release_control() end);
	SUnit_Sam_M_29.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_29.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_Mid, false);
	SUnit_Sam_M_29.PM_Town_Attack_01:add_waypoint(POS_S_Bridge_Street, true, 10000);
	SUnit_Sam_M_29.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_29.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_29.PM_Town_Attack_01:start();
end;


function SUnit_Sam_M_30.Town_Attack_Action_01()
	SUnit_Sam_M_30.PM_Town_Attack_01 = patrol_manager:new("Sam_M_30_Town_Attack_01", SUnit_Sam_M_30, Alliance_Rom:armies(), 30);
	SUnit_Sam_M_30.PM_Town_Attack_01:set_completion_callback(function() SUnit_Sam_M_30.uc:release_control() end);
	SUnit_Sam_M_30.PM_Town_Attack_01:set_intercept_time(30000);
	SUnit_Sam_M_30.PM_Town_Attack_01:add_waypoint(POS_Bridgehead_North, false);
	SUnit_Sam_M_30.PM_Town_Attack_01:add_waypoint(v(-90, -454), true, 0);
	SUnit_Sam_M_30.PM_Town_Attack_01:add_waypoint(v(-180, -370), false, 0);
	SUnit_Sam_M_30.PM_Town_Attack_01:add_waypoint(POS_N_Gate_Plaza, true, 30000);
	SUnit_Sam_M_30.PM_Town_Attack_01:add_waypoint(POS_S_Gate_Plaza, true, 30000);
	SUnit_Sam_M_30.PM_Town_Attack_01:start();
end;







--
--	Player's units teleport to City Attack start position
--

SUnit_Rom_01.Pos_City_Attack_Pre_Start = v(29.1619,62.221)
SUnit_Rom_01.Orient_City_Attack_Pre_Start = r_to_d(-3.05128)
SUnit_Rom_01.Width_City_Attack_Pre_Start = 14.3375

SUnit_Rom_02.Pos_City_Attack_Pre_Start = v(13.5234,63.9104)
SUnit_Rom_02.Orient_City_Attack_Pre_Start = r_to_d(-3.05531)
SUnit_Rom_02.Width_City_Attack_Pre_Start = 13.4094

SUnit_Rom_03.Pos_City_Attack_Pre_Start = v(61.4691,59.5559)
SUnit_Rom_03.Orient_City_Attack_Pre_Start = r_to_d(1.65354)
SUnit_Rom_03.Width_City_Attack_Pre_Start = 9.18065

SUnit_Rom_04.Pos_City_Attack_Pre_Start = v(45.3172,60.8559)
SUnit_Rom_04.Orient_City_Attack_Pre_Start = r_to_d(1.65775)
SUnit_Rom_04.Width_City_Attack_Pre_Start = 8.93573

SUnit_Rom_05.Pos_City_Attack_Pre_Start = v(-1.90904,65.317)
SUnit_Rom_05.Orient_City_Attack_Pre_Start = r_to_d(-3.05348)
SUnit_Rom_05.Width_City_Attack_Pre_Start = 13.6101

SUnit_Rom_06.Pos_City_Attack_Pre_Start = v(12.2068,80.9322)
SUnit_Rom_06.Orient_City_Attack_Pre_Start = r_to_d(-3.04208)
SUnit_Rom_06.Width_City_Attack_Pre_Start = 35.7384

SUnit_Rom_07.Pos_City_Attack_Pre_Start = v(50.2042,77.6616)
SUnit_Rom_07.Orient_City_Attack_Pre_Start = r_to_d(-3.06144)
SUnit_Rom_07.Width_City_Attack_Pre_Start = 38.0995

SUnit_Rom_01.Pos_City_Attack_Start = v(25.8652,49.3258)
SUnit_Rom_01.Orient_City_Attack_Start = r_to_d(-2.9137)
SUnit_Rom_01.Width_City_Attack_Start = 13.5101

SUnit_Rom_02.Pos_City_Attack_Start = v(11.0215,53.0669)
SUnit_Rom_02.Orient_City_Attack_Start = r_to_d(-2.92166)
SUnit_Rom_02.Width_City_Attack_Start = 13.4951

SUnit_Rom_03.Pos_City_Attack_Start = v(56.7865,41.2339)
SUnit_Rom_03.Orient_City_Attack_Start = r_to_d(-2.9068)
SUnit_Rom_03.Width_City_Attack_Start = 14.3774

SUnit_Rom_04.Pos_City_Attack_Start = v(41.1,45.2296)
SUnit_Rom_04.Orient_City_Attack_Start = r_to_d(-2.89529)
SUnit_Rom_04.Width_City_Attack_Start = 14.3717

SUnit_Rom_05.Pos_City_Attack_Start = v(-3.49198,56.6892)
SUnit_Rom_05.Orient_City_Attack_Start = r_to_d(-2.91188)
SUnit_Rom_05.Width_City_Attack_Start = 14.0702

SUnit_Rom_06.Pos_City_Attack_Start = v(11.8301,67.4779)
SUnit_Rom_06.Orient_City_Attack_Start = r_to_d(-2.91092)
SUnit_Rom_06.Width_City_Attack_Start = 37.6569

SUnit_Rom_07.Pos_City_Attack_Start = v(50.1753,58.2085)
SUnit_Rom_07.Orient_City_Attack_Start = r_to_d(-2.91715)
SUnit_Rom_07.Width_City_Attack_Start = 37.6596


function Teleport_Rom_Army_City_Attack_Pre_Start()
	for i = 1, #Player_Sunits do
		local current_sunit = Player_Sunits[i];
				
		current_sunit.uc:teleport_to_location(current_sunit.Pos_City_Attack_Pre_Start, current_sunit.Orient_City_Attack_Pre_Start, current_sunit.Width_City_Attack_Pre_Start);
	end;
end;


function Move_Rom_Army_City_Attack_Pre_Start()
	for i = 1, #Player_Sunits do
		local current_sunit = Player_Sunits[i];
		
		current_sunit.uc:goto_location_angle_width(current_sunit.Pos_City_Attack_Start, current_sunit.Orient_City_Attack_Start, current_sunit.Width_City_Attack_Start, true);
	end;
end;


function Teleport_Rom_Army_City_Attack_Start()
	for i = 1, #Player_Sunits do
		local current_sunit = Player_Sunits[i];
				
		current_sunit.uc:teleport_to_location(current_sunit.Pos_City_Attack_Start, current_sunit.Orient_City_Attack_Start, current_sunit.Width_City_Attack_Start);
	end;
end;










--
--	Samnite units teleport to City Attack start position
--

SUnit_Sam_M_04.WP_City_Attack_Start = waypoint:new(POS_Bridge_Combat_South, false, -1, r_to_d(-1.6), 8.1);
SUnit_Sam_M_07.WP_City_Attack_Start = waypoint:new(v(53, -535), false, -1, r_to_d(-1.6), 8.1);

SUnit_Sam_M_08.WP_City_Attack_Start = waypoint:new(POS_Bridge_Combat_Mid, false, -1, r_to_d(-1.62), 8.1);
SUnit_Sam_M_09.WP_City_Attack_Start = waypoint:new(v(52, -453), false, -1, r_to_d(-1.62), 8.1);

SUnit_Sam_M_10.WP_City_Attack_Start = waypoint:new(POS_Bridge_Combat_North, false, -1, r_to_d(-2.46), 8.1);
SUnit_Sam_M_22.WP_City_Attack_Start = waypoint:new(v(12, -391.3), false, -1, r_to_d(-2.46), 8.1);


















--
-- Roman/Lucanian allies
--

SUnit_Rom_R_01.Pos_Reinforcement_Start = v(413.214,-204.291)
SUnit_Rom_R_01.Orient_Reinforcement_Start = r_to_d(-2.20864)
SUnit_Rom_R_01.Width_Reinforcement_Start = 19.2542

SUnit_Rom_R_02.Pos_Reinforcement_Start = v(405.546,-186.135)
SUnit_Rom_R_02.Orient_Reinforcement_Start = r_to_d(-2.19455)
SUnit_Rom_R_02.Width_Reinforcement_Start = 19.3594

SUnit_Rom_R_03.Pos_Reinforcement_Start = v(395.815,-170.258)
SUnit_Rom_R_03.Orient_Reinforcement_Start = r_to_d(-2.21478)
SUnit_Rom_R_03.Width_Reinforcement_Start = 19.557

SUnit_Rom_R_04.Pos_Reinforcement_Start = v(387.113,-153.394)
SUnit_Rom_R_04.Orient_Reinforcement_Start = r_to_d(-2.16291)
SUnit_Rom_R_04.Width_Reinforcement_Start = 19.3267

SUnit_Rom_R_05.Pos_Reinforcement_Start = v(379.233,-135.395)
SUnit_Rom_R_05.Orient_Reinforcement_Start = r_to_d(-2.20097)
SUnit_Rom_R_05.Width_Reinforcement_Start = 19.4252

SUnit_Rom_R_06.Pos_Reinforcement_Start = v(368.117,-120.019)
SUnit_Rom_R_06.Orient_Reinforcement_Start = r_to_d(-2.19302)
SUnit_Rom_R_06.Width_Reinforcement_Start = 19.4885

SUnit_Rom_R_11.Pos_Reinforcement_Start = v(355.114,-105.5)
SUnit_Rom_R_11.Orient_Reinforcement_Start = r_to_d(-2.17365)
SUnit_Rom_R_11.Width_Reinforcement_Start = 19.1955

SUnit_Rom_R_12.Pos_Reinforcement_Start = v(341.236,-91.6981)
SUnit_Rom_R_12.Orient_Reinforcement_Start = r_to_d(-2.22533)
SUnit_Rom_R_12.Width_Reinforcement_Start = 19.1441

SUnit_Rom_R_13.Pos_Reinforcement_Start = v(327.824,-78.534)
SUnit_Rom_R_13.Orient_Reinforcement_Start = r_to_d(-2.11593)
SUnit_Rom_R_13.Width_Reinforcement_Start = 19.4969

SUnit_Rom_R_14.Pos_Reinforcement_Start = v(311.561,-67.3708)
SUnit_Rom_R_14.Orient_Reinforcement_Start = r_to_d(-2.20932)
SUnit_Rom_R_14.Width_Reinforcement_Start = 19.4914

SUnit_Rom_R_01.Pos_Reinforcement_Walkon = v(399.539,-214.425)
SUnit_Rom_R_01.Orient_Reinforcement_Walkon = r_to_d(-2.22293)
SUnit_Rom_R_01.Width_Reinforcement_Walkon = 19.2545

SUnit_Rom_R_02.Pos_Reinforcement_Walkon = v(387.447,-199.307)
SUnit_Rom_R_02.Orient_Reinforcement_Walkon = r_to_d(-2.20864)
SUnit_Rom_R_02.Width_Reinforcement_Walkon = 19.3607

SUnit_Rom_R_03.Pos_Reinforcement_Walkon = v(381.655,-180.64)
SUnit_Rom_R_03.Orient_Reinforcement_Walkon = r_to_d(-2.22945)
SUnit_Rom_R_03.Width_Reinforcement_Walkon = 19.5641

SUnit_Rom_R_04.Pos_Reinforcement_Walkon = v(370.971,-163.472)
SUnit_Rom_R_04.Orient_Reinforcement_Walkon = r_to_d(-2.23443)
SUnit_Rom_R_04.Width_Reinforcement_Walkon = 19.3246

SUnit_Rom_R_05.Pos_Reinforcement_Walkon = v(362.08,-146.275)
SUnit_Rom_R_05.Orient_Reinforcement_Walkon = r_to_d(-2.2561)
SUnit_Rom_R_05.Width_Reinforcement_Walkon = 19.4247

SUnit_Rom_R_06.Pos_Reinforcement_Walkon = v(353.512,-129.5)
SUnit_Rom_R_06.Orient_Reinforcement_Walkon = r_to_d(-2.23961)
SUnit_Rom_R_06.Width_Reinforcement_Walkon = 19.4969

SUnit_Rom_R_11.Pos_Reinforcement_Walkon = v(337.171,-118.196)
SUnit_Rom_R_11.Orient_Reinforcement_Walkon = r_to_d(-2.19714)
SUnit_Rom_R_11.Width_Reinforcement_Walkon = 19.199

SUnit_Rom_R_12.Pos_Reinforcement_Walkon = v(323.916,-103.97)
SUnit_Rom_R_12.Orient_Reinforcement_Walkon = r_to_d(-2.26233)
SUnit_Rom_R_12.Width_Reinforcement_Walkon = 19.1456

SUnit_Rom_R_13.Pos_Reinforcement_Walkon = v(311.537,-90.994)
SUnit_Rom_R_13.Orient_Reinforcement_Walkon = r_to_d(-2.23156)
SUnit_Rom_R_13.Width_Reinforcement_Walkon = 17.5021

SUnit_Rom_R_14.Pos_Reinforcement_Walkon = v(296.641,-79.5692)
SUnit_Rom_R_14.Orient_Reinforcement_Walkon = r_to_d(-2.30078)
SUnit_Rom_R_14.Width_Reinforcement_Walkon = 19.5303

SUnit_Rom_R_01.Pos_Charge = POS_Bridgehead_South;
SUnit_Rom_R_02.Pos_Charge = POS_Bridgehead_South;
SUnit_Rom_R_03.Pos_Charge = POS_Bridgehead_South;
SUnit_Rom_R_04.Pos_Charge = POS_Bridgehead_Mid;
SUnit_Rom_R_05.Pos_Charge = POS_Bridgehead_Mid;
SUnit_Rom_R_06.Pos_Charge = POS_Bridgehead_Mid;
SUnit_Rom_R_11.Pos_Charge = POS_Bridgehead_North;
SUnit_Rom_R_12.Pos_Charge = POS_Bridgehead_North;
SUnit_Rom_R_13.Pos_Charge = POS_Bridgehead_Ford;
SUnit_Rom_R_14.Pos_Charge = POS_Bridgehead_Ford;


--
-- Battle sounds
--

SFX_Rom_Pro_Capua_SI_Intro_02 = new_sfx("Play_Rom_Pro_Capua_SI_Intro_02_1");
SFX_Rom_Pro_Capua_SI_Intro_03 = new_sfx("Play_Rom_Pro_Capua_SI_Intro_03_1");
SFX_Rom_Pro_Capua_SI_Intro_04 = new_sfx("Play_Rom_Pro_Capua_SI_Intro_04_1");
SFX_Rom_Pro_Capua_SI_Intro_05 = new_sfx("Play_Rom_Pro_Capua_SI_Intro_05_1");
SFX_Rom_Pro_Capua_SI_Intro_06 = new_sfx("Play_Rom_Pro_Capua_SI_Intro_06_1");

POS_Play_Sound = v(0,0);

