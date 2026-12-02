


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

-- mountable artillery
Unit_Rom_Artillery_01 = Army_Rom_01:units():mountable_artillery_item(1);
UC_Rom_Artillery_01 = Army_Rom_01:create_unit_controller();
UC_Rom_Artillery_01:add_units(Unit_Rom_Artillery_01);
UC_Rom_Artillery_01:change_enabled(false);
-- UC_Rom_Artillery_01:set_invisible_to_all(true);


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






All_Roman_City_SUnits = {
	SUnit_Rom_01,
	SUnit_Rom_02,
	SUnit_Rom_03,
	SUnit_Rom_04,
	SUnit_Rom_05,
	SUnit_Rom_06,
	SUnit_Rom_07,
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
	SUnit_Rom_T_20,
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

-- turn off skirmish behaviour for Village Sunits
for i = 1, #Samnite_Village_Sunits do
	local curr_sunit = Samnite_Village_Sunits[i];
	curr_sunit.uc:change_behaviour_active("skirmish", false);
end;




SUnit_Sam_S_01 = script_unit:new(Army_Sam_02, "Sam_S_01");
SUnit_Sam_S_02 = script_unit:new(Army_Sam_02, "Sam_S_02");
SUnit_Sam_S_03 = script_unit:new(Army_Sam_02, "Sam_S_03");
SUnit_Sam_S_04 = script_unit:new(Army_Sam_02, "Sam_S_04");
SUnit_Sam_S_05 = script_unit:new(Army_Sam_02, "Sam_S_05");
--SUnit_Sam_S_06 = script_unit:new(Army_Sam_02, "Sam_S_06");
--SUnit_Sam_S_07 = script_unit:new(Army_Sam_02, "Sam_S_07");

UC_Sam_S_All = unitcontroller_from_army(Army_Sam_02);
UC_Sam_S_All:fire_at_will(false);		-- prevent siege weapons from randomly firing
UC_Sam_S_All:take_control();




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

Samnite_Siege_Position_All_Sunits = {
	SUnit_Sam_S_01,
	SUnit_Sam_S_02,
	SUnit_Sam_S_03,
	SUnit_Sam_S_04,
	SUnit_Sam_S_05
}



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
SUnit_Sam_V_01.PM_Advance:set_intercept_time(3600000);
SUnit_Sam_V_01.PM_Advance:add_waypoint(v(-564.6, 267.3), true, -1, r_to_d(-2.39), 34.21);

SUnit_Sam_V_02.PM_Advance = patrol_manager:new("Sam_V_02", SUnit_Sam_V_02, Alliance_Rom:armies(), 80);
SUnit_Sam_V_02.PM_Advance:set_intercept_time(3600000);
SUnit_Sam_V_02.PM_Advance:add_waypoint(v(-236.28, 270.63), true, -1, r_to_d(-2.01), 68);

SUnit_Sam_V_03.PM_Advance = patrol_manager:new("Sam_V_03", SUnit_Sam_V_03, Alliance_Rom:armies(), 50);
SUnit_Sam_V_03.PM_Advance:set_intercept_time(3600000);
SUnit_Sam_V_03.PM_Advance:add_waypoint(v(-230.35, 179.57), true, -1, r_to_d(-1.52), 17.8);

SUnit_Sam_V_04.PM_Advance = patrol_manager:new("Sam_V_04", SUnit_Sam_V_04, Alliance_Rom:armies(), 50);
SUnit_Sam_V_04.PM_Advance:set_intercept_time(3600000);
SUnit_Sam_V_04.PM_Advance:add_waypoint(v(-229.34, 199.35), true, -1, r_to_d(-1.52), 17.8);
SUnit_Sam_V_04.PM_Advance:add_waypoint(v(-289.3, 214.59), false, -1, r_to_d(-1.63), 17.8);

SUnit_Sam_V_05.PM_Advance = patrol_manager:new("Sam_V_05", SUnit_Sam_V_05, Alliance_Rom:armies(), 80);
SUnit_Sam_V_05.PM_Advance:set_intercept_time(3600000);
SUnit_Sam_V_05.PM_Advance:add_waypoint(v(-540.85, 412.1), true, -1, r_to_d(-0.35), 34.85);

SUnit_Sam_V_01.PM_Attack = patrol_manager:new("Sam_V_01_Attack", SUnit_Sam_V_01, Alliance_Rom:armies(), 60);
SUnit_Sam_V_01.PM_Attack:set_intercept_time(3600000);
-- SUnit_Sam_V_01.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_01.PM_Attack:set_completion_callback(function() SUnit_Sam_V_01.PM_Attack_02:start() end);
SUnit_Sam_V_01.PM_Attack:add_waypoint(v(-489, 265), false, 0, r_to_d(2.62), 33.57);

SUnit_Sam_V_01.PM_Attack_02 = patrol_manager:new("Sam_V_01_Attack_02", SUnit_Sam_V_01, Alliance_Rom:armies(), 100);
SUnit_Sam_V_01.PM_Attack_02:set_intercept_time(3600000);
SUnit_Sam_V_01.PM_Attack_02:add_waypoint(v(-370.06, 246.07), true, -1, r_to_d(2.62), 33.57);

SUnit_Sam_V_02.PM_Attack = patrol_manager:new("Sam_V_02_Attack", SUnit_Sam_V_02, Alliance_Rom:armies(), 80);
SUnit_Sam_V_02.PM_Attack:set_intercept_time(3600000);
-- SUnit_Sam_V_02.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_02.PM_Attack:set_completion_callback(function() SUnit_Sam_V_02.PM_Attack_02:start() end);
SUnit_Sam_V_02.PM_Attack:add_waypoint(v(-258.5, 210.7), true, 0, r_to_d(-1.8), 50);

SUnit_Sam_V_02.PM_Attack_02 = patrol_manager:new("Sam_V_02_Attack_02", SUnit_Sam_V_02, Alliance_Rom:armies(), 200);
SUnit_Sam_V_02.PM_Attack_02:set_intercept_time(3600000);
SUnit_Sam_V_02.PM_Attack_02:add_waypoint(v(-258.5, 210.7), true, -1, r_to_d(-1.8), 50);

SUnit_Sam_V_03.PM_Attack = patrol_manager:new("Sam_V_03_Attack", SUnit_Sam_V_03, Alliance_Rom:armies(), 50);
SUnit_Sam_V_03.PM_Attack:set_intercept_time(3600000);
-- SUnit_Sam_V_03.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_03.PM_Attack:set_completion_callback(function() SUnit_Sam_V_03.PM_Attack_02:start() end);
SUnit_Sam_V_03.PM_Attack:add_waypoint(v(-247.9, 184), true);
SUnit_Sam_V_03.PM_Attack:add_waypoint(SUnit_Allied_01.unit, true);

SUnit_Sam_V_03.PM_Attack_02 = patrol_manager:new("Sam_V_03_Attack_02", SUnit_Sam_V_03, Alliance_Rom:armies(), 150);
SUnit_Sam_V_03.PM_Attack_02:set_intercept_time(3600000);
SUnit_Sam_V_03.PM_Attack_02:add_waypoint(SUnit_Allied_02.unit, true);
SUnit_Sam_V_03.PM_Attack_02:add_waypoint(SUnit_Allied_03.unit, true);

SUnit_Sam_V_04.PM_Attack = patrol_manager:new("Sam_V_04_Attack", SUnit_Sam_V_04, Alliance_Rom:armies(), 50);
SUnit_Sam_V_04.PM_Attack:set_intercept_time(3600000);
-- SUnit_Sam_V_04.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_04.PM_Attack:set_completion_callback(function() SUnit_Sam_V_04.PM_Attack_02:start() end);
SUnit_Sam_V_04.PM_Attack:add_waypoint(v(-248, 200.7), true);
SUnit_Sam_V_04.PM_Attack:add_waypoint(SUnit_Allied_01.unit, true);

SUnit_Sam_V_04.PM_Attack_02 = patrol_manager:new("Sam_V_04_Attack_02", SUnit_Sam_V_04, Alliance_Rom:armies(), 150);
SUnit_Sam_V_04.PM_Attack_02:set_intercept_time(3600000);
SUnit_Sam_V_04.PM_Attack_02:add_waypoint(SUnit_Allied_03.unit, true);
SUnit_Sam_V_04.PM_Attack_02:add_waypoint(SUnit_Allied_02.unit, true);

SUnit_Sam_V_05.PM_Attack = patrol_manager:new("Sam_V_05_Attack", SUnit_Sam_V_05, Alliance_Rom:armies(), 60);
SUnit_Sam_V_05.PM_Attack:set_intercept_time(3600000);
-- SUnit_Sam_V_05.PM_Attack:set_stop_on_intercept();
SUnit_Sam_V_05.PM_Attack:set_completion_callback(function() SUnit_Sam_V_05.PM_Attack_02:start() end);
SUnit_Sam_V_05.PM_Attack:add_waypoint(v(-450, 340), false, 0, r_to_d(3.01), 33);

SUnit_Sam_V_05.PM_Attack_02 = patrol_manager:new("Sam_V_05_Attack_02", SUnit_Sam_V_05, Alliance_Rom:armies(), 100);
SUnit_Sam_V_05.PM_Attack_02:set_intercept_time(3600000);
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

Pos_Rom_05_Siege_Attack_Start = v(-368.285,265.22)
Orient_Rom_05_Siege_Attack_Start = r_to_d(2)
Width_Rom_05_Siege_Attack_Start = 11.97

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

SUnit_Sam_M_04.Pos_Advance_01 = v(136.7, -519.8)
SUnit_Sam_M_04.Orient_Advance_01 = r_to_d(-1.71)
SUnit_Sam_M_04.Width_Advance_01 = 14.2

SUnit_Sam_M_05.Pos_Advance_01 = v(123.7,-428.2)
SUnit_Sam_M_05.Orient_Advance_01 = r_to_d(-1.74)
SUnit_Sam_M_05.Width_Advance_01 = 14.7

SUnit_Sam_M_06.Pos_Advance_01 = v(129.4,-461.1)
SUnit_Sam_M_06.Orient_Advance_01 = r_to_d(-1.74)
SUnit_Sam_M_06.Width_Advance_01 = 14.7

SUnit_Sam_M_07.Pos_Advance_01 = v(139.0, -535.9)
SUnit_Sam_M_07.Orient_Advance_01 = r_to_d(-1.71)
SUnit_Sam_M_07.Width_Advance_01 = 14.2

SUnit_Sam_M_08.Pos_Advance_01 = v(108.8,-465.0)
SUnit_Sam_M_08.Orient_Advance_01 = r_to_d(-1.87)
SUnit_Sam_M_08.Width_Advance_01 = 9.7

SUnit_Sam_M_09.Pos_Advance_01 = v(105.4,-453.8)
SUnit_Sam_M_09.Orient_Advance_01 = r_to_d(-1.87)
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

SUnit_Sam_M_16.Pos_Advance_01 = v(97,-415.9)
SUnit_Sam_M_16.Orient_Advance_01 = r_to_d(-1.87)
SUnit_Sam_M_16.Width_Advance_01 = 32.6

SUnit_Sam_M_17.Pos_Advance_01 = v(141,-439.1)
SUnit_Sam_M_17.Orient_Advance_01 = r_to_d(-1.75)
SUnit_Sam_M_17.Width_Advance_01 = 57.3

SUnit_Sam_M_18.Pos_Advance_01 = v(82.9,-320.7)
SUnit_Sam_M_18.Orient_Advance_01 = r_to_d(-2.36)
SUnit_Sam_M_18.Width_Advance_01 = 48.8

SUnit_Sam_M_19.Pos_Advance_01 = v(115.9,-487.8)
SUnit_Sam_M_19.Orient_Advance_01 = r_to_d(-1.87)
SUnit_Sam_M_19.Width_Advance_01 = 10.6

SUnit_Sam_M_20.Pos_Advance_01 = v(112.3,-476.2)
SUnit_Sam_M_20.Orient_Advance_01 = r_to_d(-1.87)
SUnit_Sam_M_20.Width_Advance_01 = 9.7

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
Pos_Samnite_Town_Attack_Mid_Bridge = v(10, -495);
Pos_Samnite_Town_Attack_South_Bridge = v(19, -520);

SUnit_Sam_M_19.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_South_Bridge, true)};
SUnit_Sam_M_20.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_South_Bridge, true)};

SUnit_Sam_M_08.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_Mid_Bridge, true)};
SUnit_Sam_M_09.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_Mid_Bridge, true)};

SUnit_Sam_M_10.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_North_Bridge, true)};
SUnit_Sam_M_22.WP_List_Attack_Bridge_01 = {waypoint:new(Pos_Samnite_Town_Attack_North_Bridge, true)};















--
-- Roman town response
--

POS_Bridge_Combat_South = v(56, -497);
POS_Bridge_Combat_Mid = v(52, -488);
POS_Bridge_Combat_North = v(7, -384);


-- north bridge melee
SUnit_Rom_T_02.WP_Defence_Bridge_01 = waypoint:new(POS_Bridge_Combat_North, false, -1, r_to_d(0.73), 8.2);	-- for checkpoint teleport later
SUnit_Rom_T_02.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_02_Defence_Bridge_01", SUnit_Rom_T_02, Alliance_Sam:armies(), 80);
SUnit_Rom_T_02.PM_Defence_Bridge_01:set_intercept_time(45000);
SUnit_Rom_T_02.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_02.start_position, true, -1, SUnit_Rom_T_02.start_bearing, SUnit_Rom_T_02.start_width);

-- north bridge ranged
SUnit_Rom_T_09.WP_Defence_Bridge_01 = waypoint:new(v(-14.1, -439.7), true, 0, r_to_d(1.13), 59.07);
SUnit_Rom_T_09.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_09_Defence_Bridge_01", SUnit_Rom_T_09, Alliance_Sam:armies(), 0);
SUnit_Rom_T_09.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_09.WP_Defence_Bridge_01);

-- mid bridge melee
SUnit_Rom_T_16.WP_Defence_Bridge_01 = waypoint:new(POS_Bridge_Combat_Mid, false, -1, r_to_d(1.45), 8.3);	-- for checkpoint teleport later
SUnit_Rom_T_16.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_16_Defence_Bridge_01", SUnit_Rom_T_16, Alliance_Sam:armies(), 75);
SUnit_Rom_T_16.PM_Defence_Bridge_01:set_intercept_time(45000);
SUnit_Rom_T_16.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_16.start_position, true, -1, SUnit_Rom_T_16.start_bearing, SUnit_Rom_T_16.start_width);

-- south bridge melee
SUnit_Rom_T_05.WP_Defence_Bridge_01 = waypoint:new(POS_Bridge_Combat_South, false, -1, r_to_d(1.52), 8.5);	-- for checkpoint teleport later
SUnit_Rom_T_05.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_05_Defence_Bridge_01", SUnit_Rom_T_05, Alliance_Sam:armies(), 50);
SUnit_Rom_T_05.PM_Defence_Bridge_01:set_intercept_time(45000);
SUnit_Rom_T_05.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_05.start_position, true, -1, SUnit_Rom_T_05.start_bearing, SUnit_Rom_T_05.start_width);


-- south bridge ranged
SUnit_Rom_T_10.WP_Defence_Bridge_01 = waypoint:new(v(22.4, -550.5), true, 0, r_to_d(1.01), 37.05);
SUnit_Rom_T_10.PM_Defence_Bridge_01 = patrol_manager:new("Rom_T_10_Defence_Bridge_01", SUnit_Rom_T_10, Alliance_Sam:armies(), 0);
SUnit_Rom_T_10.PM_Defence_Bridge_01:add_waypoint(SUnit_Rom_T_10.WP_Defence_Bridge_01);














--
-- Roman town defence 01
--

AI_Roman_Town_Defence_N_Victory_Point = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_NW_Gate = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_M_Victory_Point = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_NW_Victory_Point = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_S_Breach = Alliance_Rom:create_ai_unit_planner();
AI_Roman_Town_Defence_M_Gate = Alliance_Rom:create_ai_unit_planner();


POS_N_Victory_Point = v(-255, -390);
POS_NE_Gate = v(-275, -500);
POS_M_Victory_Point = v(-334, -644);
POS_NW_Victory_Point = v(-380, -465);
-- POS_S_Breach = v(-158, -775);
POS_S_Breach = v(-115, -630);
POS_M_Gate = v(-130, -568);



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
	Send_Unit_To_Defend_Position(SUnit_Rom_T_01, POS_M_Victory_Point, Alliance_Sam, AI_Roman_Town_Defence_M_Victory_Point, 80);
end;

function SUnit_Rom_T_02.Town_Defence_Action_01()
	SUnit_Rom_T_02.uc:release_control();		-- failsafe, should be routing
end;

function SUnit_Rom_T_03.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_03, POS_NE_Gate, Alliance_Sam, AI_Roman_Town_Defence_NW_Gate, 100);
end;

function SUnit_Rom_T_04.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_04, POS_NE_Gate, Alliance_Sam, AI_Roman_Town_Defence_NW_Gate, 100);
end;

function SUnit_Rom_T_05.Town_Defence_Action_01()
	SUnit_Rom_T_05.uc:release_control();		-- failsafe, should be routing
end;

function SUnit_Rom_T_06.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_06, POS_M_Gate, Alliance_Sam, AI_Roman_Town_Defence_M_Gate, 50);
end;

function SUnit_Rom_T_07.Town_Defence_Action_01()	
	Send_Unit_To_Defend_Position(SUnit_Rom_T_07, POS_S_Breach, Alliance_Sam, AI_Roman_Town_Defence_S_Breach, 100);
end;

function SUnit_Rom_T_08.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_08, POS_N_Victory_Point, Alliance_Sam, AI_Roman_Town_Defence_N_Victory_Point, 100);
end;

function SUnit_Rom_T_09.Town_Defence_Action_01()
	SUnit_Rom_T_09.PM_Defence_Bridge_01:stop();
	SUnit_Rom_T_09.uc:take_control();
	SUnit_Rom_T_09.uc:occupy_zone(v(-226, -500), true);
end;

function SUnit_Rom_T_10.Town_Defence_Action_01()
	SUnit_Rom_T_10.PM_Defence_Bridge_01:stop();
	SUnit_Rom_T_10.uc:take_control();
	SUnit_Rom_T_10.uc:occupy_zone(v(-155, -630), true);
end;

function SUnit_Rom_T_11.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_11, POS_N_Victory_Point, Alliance_Sam, AI_Roman_Town_Defence_N_Victory_Point, 100);
end;
--
function SUnit_Rom_T_12.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_12, POS_N_Victory_Point, Alliance_Sam, AI_Roman_Town_Defence_N_Victory_Point, 100);
end;

function SUnit_Rom_T_13.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_13, POS_M_Victory_Point, Alliance_Sam, AI_Roman_Town_Defence_M_Victory_Point, 80);
end;

function SUnit_Rom_T_14.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_14, POS_NW_Victory_Point, Alliance_Sam, AI_Roman_Town_Defence_NW_Victory_Point, 50);
end;

function SUnit_Rom_T_15.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_15, POS_N_Victory_Point, Alliance_Sam, AI_Roman_Town_Defence_N_Victory_Point, 100);
end;

function SUnit_Rom_T_16.Town_Defence_Action_01()
	SUnit_Rom_T_16.uc:release_control();		-- failsafe, should be routing
end;

function SUnit_Rom_T_17.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_17, POS_M_Gate, Alliance_Sam, AI_Roman_Town_Defence_M_Gate, 75);
end;

function SUnit_Rom_T_18.Town_Defence_Action_01()
	Send_Unit_To_Defend_Position(SUnit_Rom_T_18, POS_S_Breach, Alliance_Sam, AI_Roman_Town_Defence_S_Breach, 100);
end;

function SUnit_Rom_T_19.Town_Defence_Action_01()
	-- do nothing, slingers are already on the walls
end;

function SUnit_Rom_T_20.Town_Defence_Action_01()
	-- do nothing, slingers are already on the walls
end;

























--
--	SAMNITE CITY ATTACK (WITH SAI GROUPS)
--



SUnits_Sam_City_01 = {};		-- leading attack on NW Gate/Victory Point	
SUnits_Sam_City_02 = {};		-- welcoming committee for player
SUnits_Sam_City_03 = {};		-- following attack on N Victory Point	
SUnits_Sam_City_04 = {};		-- ranged, hangs around bridgehead
SUnits_Sam_City_05 = {};		-- attacks through M gate	
SUnits_Sam_City_06 = {};		-- attack on S Breach	



table.insert(SUnits_Sam_City_05, SUnit_Sam_M_01);
table.insert(SUnits_Sam_City_02, SUnit_Sam_M_02);
table.insert(SUnits_Sam_City_02, SUnit_Sam_M_03);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_04);
table.insert(SUnits_Sam_City_05, SUnit_Sam_M_05);
table.insert(SUnits_Sam_City_05, SUnit_Sam_M_06);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_07);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_08);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_09);
table.insert(SUnits_Sam_City_01, SUnit_Sam_M_10);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_11);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_12);
table.insert(SUnits_Sam_City_05, SUnit_Sam_M_13);
table.insert(SUnits_Sam_City_03, SUnit_Sam_M_14);
table.insert(SUnits_Sam_City_02, SUnit_Sam_M_15);
table.insert(SUnits_Sam_City_04, SUnit_Sam_M_16);
table.insert(SUnits_Sam_City_05, SUnit_Sam_M_17);
table.insert(SUnits_Sam_City_04, SUnit_Sam_M_18);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_19);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_20);
table.insert(SUnits_Sam_City_05, SUnit_Sam_M_21);
table.insert(SUnits_Sam_City_01, SUnit_Sam_M_22);
table.insert(SUnits_Sam_City_03, SUnit_Sam_M_23);
table.insert(SUnits_Sam_City_03, SUnit_Sam_M_24);
table.insert(SUnits_Sam_City_03, SUnit_Sam_M_25);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_26);
table.insert(SUnits_Sam_City_06, SUnit_Sam_M_27);
table.insert(SUnits_Sam_City_05, SUnit_Sam_M_28);
table.insert(SUnits_Sam_City_03, SUnit_Sam_M_29);
table.insert(SUnits_Sam_City_03, SUnit_Sam_M_30);



function Start_Samnite_SAI_Attack_On_City()
	bm:out("Start_Samnite_SAI_Attack_On_City() called");

	SAI_Sam_City_01 = script_ai_planner:new("SAI_Sam_City_01", SUnits_Sam_City_01);
	SAI_Sam_City_02 = script_ai_planner:new("SAI_Sam_City_02", SUnits_Sam_City_02);
	SAI_Sam_City_03 = script_ai_planner:new("SAI_Sam_City_03", SUnits_Sam_City_03);
	SAI_Sam_City_04 = script_ai_planner:new("SAI_Sam_City_04", SUnits_Sam_City_04);
	SAI_Sam_City_05 = script_ai_planner:new("SAI_Sam_City_05", SUnits_Sam_City_05);
	SAI_Sam_City_06 = script_ai_planner:new("SAI_Sam_City_06", SUnits_Sam_City_06);
	
	SAI_Sam_City_01:set_debug();
	SAI_Sam_City_02:set_debug();
	SAI_Sam_City_03:set_debug();
	SAI_Sam_City_04:set_debug();
	SAI_Sam_City_05:set_debug();
	SAI_Sam_City_06:set_debug();
	
	SAI_Sam_City_01:set_perform_patrol_prox_test(false);
	SAI_Sam_City_02:set_perform_patrol_prox_test(false);
	SAI_Sam_City_03:set_perform_patrol_prox_test(false);
	SAI_Sam_City_04:set_perform_patrol_prox_test(false);
	SAI_Sam_City_05:set_perform_patrol_prox_test(false);
	SAI_Sam_City_06:set_perform_patrol_prox_test(false);

	SAI_Sam_City_01:patrol({POS_NE_Gate, POS_NW_Victory_Point, POS_M_Victory_Point, POS_N_Victory_Point}, All_Roman_City_SUnits);
	
	-- wait at the opposite bridgehead for the player to advance
	SAI_Sam_City_02:defend_position(v(70, -260), 75);
	SAI_Sam_City_03:defend_position(v(140, -380), 100);	
	SAI_Sam_City_04:defend_position(v(-85, -425), 100);
	SAI_Sam_City_05:defend_position(v(140, -380), 100);
	
	bm:callback(function() SAI_Sam_City_06:patrol({POS_S_Breach, POS_M_Victory_Point, POS_N_Victory_Point, POS_NW_Victory_Point}, All_Roman_City_SUnits) end, 10000);
end;

























--
--	Player's units teleport to City Attack start position
--
SUnit_Rom_01.Pos_City_Attack_Pre_Start = v(1.98916,33.3713)
SUnit_Rom_01.Orient_City_Attack_Pre_Start = r_to_d(-2.80488)
SUnit_Rom_01.Width_City_Attack_Pre_Start = 13.1481

SUnit_Rom_02.Pos_City_Attack_Pre_Start = v(-13.2131,35.9356)
SUnit_Rom_02.Orient_City_Attack_Pre_Start = r_to_d(-2.83585)
SUnit_Rom_02.Width_City_Attack_Pre_Start = 13.4661

SUnit_Rom_03.Pos_City_Attack_Pre_Start = v(31.2641,19.8472)
SUnit_Rom_03.Orient_City_Attack_Pre_Start = r_to_d(-2.8301)
SUnit_Rom_03.Width_City_Attack_Pre_Start = 14.4462

SUnit_Rom_04.Pos_City_Attack_Pre_Start = v(16.0537,25.1411)
SUnit_Rom_04.Orient_City_Attack_Pre_Start = r_to_d(-2.82147)
SUnit_Rom_04.Width_City_Attack_Pre_Start = 14.4372

SUnit_Rom_05.Pos_City_Attack_Pre_Start = v(-27.3281,40.7951)
SUnit_Rom_05.Orient_City_Attack_Pre_Start = r_to_d(-2.80498)
SUnit_Rom_05.Width_City_Attack_Pre_Start = 13.6756

SUnit_Rom_06.Pos_City_Attack_Pre_Start = v(-21.0171,53.0547)
SUnit_Rom_06.Orient_City_Attack_Pre_Start = r_to_d(-2.82483)
SUnit_Rom_06.Width_City_Attack_Pre_Start = 37.5058

SUnit_Rom_07.Pos_City_Attack_Pre_Start = v(31.943,35.9689)
SUnit_Rom_07.Orient_City_Attack_Pre_Start = r_to_d(-2.83115)
SUnit_Rom_07.Width_City_Attack_Pre_Start = 37.8845



SUnit_Rom_01.Pos_City_Attack_Start = v(-2.66339,18.9003)
SUnit_Rom_01.Orient_City_Attack_Start = r_to_d(-2.77919)
SUnit_Rom_01.Width_City_Attack_Start = 13.1055

SUnit_Rom_02.Pos_City_Attack_Start = v(-17.7629,21.9364)
SUnit_Rom_02.Orient_City_Attack_Start = r_to_d(-2.79865)
SUnit_Rom_02.Width_City_Attack_Start = 13.5053

SUnit_Rom_03.Pos_City_Attack_Start = v(26.1497,4.37994)
SUnit_Rom_03.Orient_City_Attack_Start = r_to_d(-2.78906)
SUnit_Rom_03.Width_City_Attack_Start = 14.4546

SUnit_Rom_04.Pos_City_Attack_Start = v(11.114,10.147)
SUnit_Rom_04.Orient_City_Attack_Start = r_to_d(-2.77679)
SUnit_Rom_04.Width_City_Attack_Start = 14.4036

SUnit_Rom_05.Pos_City_Attack_Start = v(-31.7551,27.2303)
SUnit_Rom_05.Orient_City_Attack_Start = r_to_d(-2.78494)
SUnit_Rom_05.Width_City_Attack_Start = 13.5869

SUnit_Rom_06.Pos_City_Attack_Start = v(-25.0047,39.2487)
SUnit_Rom_06.Orient_City_Attack_Start = r_to_d(-2.79712)
SUnit_Rom_06.Width_City_Attack_Start = 37.5027

SUnit_Rom_07.Pos_City_Attack_Start = v(27.3637,20.4949)
SUnit_Rom_07.Orient_City_Attack_Start = r_to_d(-2.80009)
SUnit_Rom_07.Width_City_Attack_Start = 37.8149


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
SUnit_Sam_M_07.WP_City_Attack_Start = waypoint:new(POS_Bridge_Combat_South, false, -1, r_to_d(-1.6), 8.1);

SUnit_Sam_M_08.WP_City_Attack_Start = waypoint:new(POS_Bridge_Combat_Mid, false, -1, r_to_d(-1.62), 8.1);
SUnit_Sam_M_09.WP_City_Attack_Start = waypoint:new(POS_Bridge_Combat_Mid, false, -1, r_to_d(-1.62), 8.1);

SUnit_Sam_M_10.WP_City_Attack_Start = waypoint:new(POS_Bridge_Combat_North, false, -1, r_to_d(-2.46), 8.1);
SUnit_Sam_M_22.WP_City_Attack_Start = waypoint:new(POS_Bridge_Combat_North, false, -1, r_to_d(-2.46), 8.1);


















--
-- Roman/Lucanian allies
--

POS_Bridgehead_Ford = v(-105, -140);
POS_Bridgehead_North = v(60, -343);
POS_Bridgehead_South_A = v(140, -471);
POS_Bridgehead_South_B = v(120, -440);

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

SUnit_Rom_R_01.Pos_Charge = POS_Bridgehead_South_A;
SUnit_Rom_R_02.Pos_Charge = POS_Bridgehead_South_A;
SUnit_Rom_R_03.Pos_Charge = POS_Bridgehead_South_A;
SUnit_Rom_R_04.Pos_Charge = POS_Bridgehead_South_B;
SUnit_Rom_R_05.Pos_Charge = POS_Bridgehead_South_B;
SUnit_Rom_R_06.Pos_Charge = POS_Bridgehead_South_B;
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

SFX_Rom_Pro_Capua_Laenas_01 = new_sfx("Play_Rom_Pro_Capua_Leanas_01_1");

POS_Play_Sound = v(0,0);

