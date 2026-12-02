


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
bm:enable_cinematic_ui(true, true, true);

--
-- Army Declarations
--

Alliances = bm:alliances();

Alliance_Rom = Alliances:item(1);
Army_Rom_01 = Alliance_Rom:armies():item(1);

Alliance_Egy = Alliances:item(2); 
Army_Egy_01 = Alliance_Egy:armies():item(1);
Army_Egy_02 = Alliance_Egy:armies():item(2);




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
SUnit_Rom_08 = script_unit:new(Army_Rom_01, "Rom_08");
SUnit_Rom_09 = script_unit:new(Army_Rom_01, "Rom_09");
SUnit_Rom_10 = script_unit:new(Army_Rom_01, "Rom_10");
SUnit_Rom_11 = script_unit:new(Army_Rom_01, "Rom_11");
SUnit_Rom_12 = script_unit:new(Army_Rom_01, "Rom_12");
SUnit_Rom_13 = script_unit:new(Army_Rom_01, "Rom_13");
SUnit_Rom_14 = script_unit:new(Army_Rom_01, "Rom_14");
SUnit_Rom_15 = script_unit:new(Army_Rom_01, "Rom_10");
SUnit_Rom_16 = script_unit:new(Army_Rom_01, "Rom_16");
SUnit_Rom_17 = script_unit:new(Army_Rom_01, "Rom_17");
SUnit_Rom_18 = script_unit:new(Army_Rom_01, "Rom_18");
SUnit_Rom_19 = script_unit:new(Army_Rom_01, "Rom_19");
SUnit_Rom_20 = script_unit:new(Army_Rom_01, "Rom_20");
SUnit_Rom_21 = script_unit:new(Army_Rom_01, "Rom_Ship_1");
SUnit_Rom_22 = script_unit:new(Army_Rom_01, "Rom_Ship_2");
SUnit_Rom_23 = script_unit:new(Army_Rom_01, "Rom_Ship_3");
SUnit_Rom_24 = script_unit:new(Army_Rom_01, "Rom_Ship_4");
SUnit_Rom_25 = script_unit:new(Army_Rom_01, "Rom_Ship_5");
SUnit_Rom_26 = script_unit:new(Army_Rom_01, "Rom_Ship_6");

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);

Rom_SUnits = {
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
	SUnit_Rom_11,
	SUnit_Rom_12,
	SUnit_Rom_13,
	SUnit_Rom_14,
	SUnit_Rom_15,
	SUnit_Rom_16,
	SUnit_Rom_17,
	SUnit_Rom_18,
	SUnit_Rom_19,
	SUnit_Rom_20,
	SUnit_Rom_21,
	SUnit_Rom_22,
	SUnit_Rom_23,
	SUnit_Rom_24,
	SUnit_Rom_25,
	SUnit_Rom_26
};

Rom_Land_SUnits = {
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
	SUnit_Rom_11,
	SUnit_Rom_12,
	SUnit_Rom_13,
	SUnit_Rom_14,
	SUnit_Rom_15,
	SUnit_Rom_16,
	SUnit_Rom_17,
	SUnit_Rom_18,
	SUnit_Rom_19,
	SUnit_Rom_20
};

Rom_Navy_SUnits = {
	SUnit_Rom_21,
	SUnit_Rom_22,
	SUnit_Rom_23,
	SUnit_Rom_24,
	SUnit_Rom_25,
	SUnit_Rom_26
};









SUnit_Egy_01 = script_unit:new(Army_Egy_01, "Egy_01");
SUnit_Egy_02 = script_unit:new(Army_Egy_01, "Egy_02");
SUnit_Egy_03 = script_unit:new(Army_Egy_01, "Egy_03");
SUnit_Egy_04 = script_unit:new(Army_Egy_01, "Egy_04");
SUnit_Egy_05 = script_unit:new(Army_Egy_01, "Egy_05");
SUnit_Egy_06 = script_unit:new(Army_Egy_01, "Egy_06");
SUnit_Egy_07 = script_unit:new(Army_Egy_01, "Egy_07");
SUnit_Egy_08 = script_unit:new(Army_Egy_01, "Egy_08");
SUnit_Egy_09 = script_unit:new(Army_Egy_01, "Egy_09");
SUnit_Egy_10 = script_unit:new(Army_Egy_01, "Egy_10");
SUnit_Egy_11 = script_unit:new(Army_Egy_01, "Egy_11");
SUnit_Egy_12 = script_unit:new(Army_Egy_01, "Egy_12");
SUnit_Egy_13 = script_unit:new(Army_Egy_01, "Egy_13");
SUnit_Egy_14 = script_unit:new(Army_Egy_01, "Egy_14");
SUnit_Egy_15 = script_unit:new(Army_Egy_01, "Egy_15");
SUnit_Egy_16 = script_unit:new(Army_Egy_01, "Egy_16");
SUnit_Egy_17 = script_unit:new(Army_Egy_01, "Egy_17");
SUnit_Egy_18 = script_unit:new(Army_Egy_01, "Egy_18");
SUnit_Egy_19 = script_unit:new(Army_Egy_01, "Egy_18");
SUnit_Egy_20 = script_unit:new(Army_Egy_01, "Egy_18");
SUnit_Egy_21 = script_unit:new(Army_Egy_01, "Egy_18");
SUnit_Egy_22 = script_unit:new(Army_Egy_01, "Egy_18");
SUnit_Egy_30 = script_unit:new(Army_Egy_02, "Egy_Naval_1");
SUnit_Egy_31 = script_unit:new(Army_Egy_02, "Egy_Naval_2");
SUnit_Egy_32 = script_unit:new(Army_Egy_02, "Egy_Naval_3");
SUnit_Egy_33 = script_unit:new(Army_Egy_02, "Egy_Naval_4");
SUnit_Egy_34 = script_unit:new(Army_Egy_02, "Egy_Naval_5");


UC_Egy_01_All = unitcontroller_from_army(Army_Egy_01);
UC_Egy_02_All = unitcontroller_from_army(Army_Egy_02);
--UC_Egy_01_All:take_control();



Egy_SUnits = {
	SUnit_Egy_01,
	SUnit_Egy_02,
	SUnit_Egy_03,
	SUnit_Egy_04,
	SUnit_Egy_05,
	SUnit_Egy_06,
	SUnit_Egy_07,
	SUnit_Egy_08,
	SUnit_Egy_09,
	SUnit_Egy_10,
	SUnit_Egy_11,
	SUnit_Egy_12,
	SUnit_Egy_13,
	SUnit_Egy_14,
	SUnit_Egy_15,
	SUnit_Egy_16,
	SUnit_Egy_17,
	SUnit_Egy_18,
	SUnit_Egy_19,
	SUnit_Egy_20,
	SUnit_Egy_21,
	SUnit_Egy_22,
	SUnit_Egy_30,
	SUnit_Egy_31,
	SUnit_Egy_32,
	SUnit_Egy_33,
	SUnit_Egy_34
};

Egy_Land_SUnits = {
	SUnit_Egy_01,
	SUnit_Egy_02,
	SUnit_Egy_03,
	SUnit_Egy_04,
	SUnit_Egy_05,
	SUnit_Egy_06,
	SUnit_Egy_07,
	SUnit_Egy_08,
	SUnit_Egy_09,
	SUnit_Egy_10,
	SUnit_Egy_11,
	SUnit_Egy_12,
	SUnit_Egy_13,
	SUnit_Egy_14,
	SUnit_Egy_15,
	SUnit_Egy_16,
	SUnit_Egy_17,
	SUnit_Egy_18,
	SUnit_Egy_19,
	SUnit_Egy_20,
	SUnit_Egy_21,
	SUnit_Egy_22
};


Egy_Naval_SUnits = {
	SUnit_Egy_30,
	SUnit_Egy_31,
	SUnit_Egy_32,
	SUnit_Egy_33,
	SUnit_Egy_34
};





--
-- Battle sounds
--

SFX_HB_NI_Pre_01 = new_sfx("Play_Rom_HB_NI_Pre_01_1");
SFX_HB_NI_Pre_02 = new_sfx("Play_Rom_HB_NI_Pre_02_1");
SFX_HB_NI_Pre_03 = new_sfx("Play_Rom_HB_NI_Pre_03_1");
SFX_HB_NI_Pre_04 = new_sfx("Play_Rom_HB_NI_Pre_04_1");
SFX_HB_NI_Pre_05 = new_sfx("Play_Rom_HB_NI_Pre_05_1");

SFX_HB_NI_Intro_02 = new_sfx("Play_Rom_HB_NI_Intro_02_1");
SFX_HB_NI_Intro_03 = new_sfx("Play_Rom_HB_NI_Intro_03_1");
SFX_HB_NI_Intro_04 = new_sfx("Play_Rom_HB_NI_Intro_04_1");

SFX_HB_NI_001 = new_sfx("Play_Rom_HB_NI_001_1");
SFX_HB_NI_002 = new_sfx("Play_Rom_HB_NI_002_1");
SFX_HB_NI_003 = new_sfx("Play_Rom_HB_NI_003_1");
SFX_HB_NI_004 = new_sfx("Play_Rom_HB_NI_004_1");
SFX_HB_NI_005 = new_sfx("Play_Rom_HB_NI_005_1");
SFX_HB_NI_006 = new_sfx("Play_Rom_HB_NI_006_1");

SFX_HB_NI_Post_01 = new_sfx("Play_Rom_HB_NI_Post_01_1");
SFX_HB_NI_Post_02 = new_sfx("Play_Rom_HB_NI_Post_02_1");

POS_Play_Sound = v(0,0);





--
-- Buildings
--

-- Building_01 = get_building_near(bm, 0, 0);






SUnit_Rom_01.POS_Intro_Start = v(89.5156,-909.17)
SUnit_Rom_01.Orient_Intro_Start = r_to_d(0.0428556)
SUnit_Rom_01.Width_Intro_Start = 15.2661

SUnit_Rom_02.POS_Intro_Start = v(36.9461,-855.847)
SUnit_Rom_02.Orient_Intro_Start = r_to_d(0.00441019)
SUnit_Rom_02.Width_Intro_Start = 17.9816

SUnit_Rom_03.POS_Intro_Start = v(36.9384,-878.394)
SUnit_Rom_03.Orient_Intro_Start = r_to_d(-0.00383495)
SUnit_Rom_03.Width_Intro_Start = 17.9499

SUnit_Rom_04.POS_Intro_Start = v(65.2692,-855.556)
SUnit_Rom_04.Orient_Intro_Start = r_to_d(0.000383495)
SUnit_Rom_04.Width_Intro_Start = 18.0491

SUnit_Rom_05.POS_Intro_Start = v(66.4759,-878.536)
SUnit_Rom_05.Orient_Intro_Start = r_to_d(0.0736311)
SUnit_Rom_05.Width_Intro_Start = 20.8747

SUnit_Rom_06.POS_Intro_Start = v(10.4563,-855.685)
SUnit_Rom_06.Orient_Intro_Start = r_to_d(0.000862864)
SUnit_Rom_06.Width_Intro_Start = 17.9331

SUnit_Rom_07.POS_Intro_Start = v(10.5757,-878.497)
SUnit_Rom_07.Orient_Intro_Start = r_to_d(0.000671117)
SUnit_Rom_07.Width_Intro_Start = 18.2032

SUnit_Rom_08.POS_Intro_Start = v(-41.6934,-906.828)
SUnit_Rom_08.Orient_Intro_Start = r_to_d(-0.0464988)
SUnit_Rom_08.Width_Intro_Start = 27.2103

SUnit_Rom_09.POS_Intro_Start = v(-41.6147,-866.981)
SUnit_Rom_09.Orient_Intro_Start = r_to_d(-0.0325012)
SUnit_Rom_09.Width_Intro_Start = 26.79

SUnit_Rom_10.POS_Intro_Start = v(-74.848,-903.112)
SUnit_Rom_10.Orient_Intro_Start = r_to_d(-0.0147646)
SUnit_Rom_10.Width_Intro_Start = 35.1336

SUnit_Rom_11.POS_Intro_Start = v(-104.055,-903.524)
SUnit_Rom_11.Orient_Intro_Start = r_to_d(-0.0552233)
SUnit_Rom_11.Width_Intro_Start = 20.2773

SUnit_Rom_12.POS_Intro_Start = v(93.6188,-858.43)
SUnit_Rom_12.Orient_Intro_Start = r_to_d(0.0156274)
SUnit_Rom_12.Width_Intro_Start = 18.1822

SUnit_Rom_13.POS_Intro_Start = v(93.583,-881.221)
SUnit_Rom_13.Orient_Intro_Start = r_to_d(0.00690291)
SUnit_Rom_13.Width_Intro_Start = 18.5217

SUnit_Rom_14.POS_Intro_Start = v(-14.799,-858.449)
SUnit_Rom_14.Orient_Intro_Start = r_to_d(-0.00604005)
SUnit_Rom_14.Width_Intro_Start = 18.3941

SUnit_Rom_15.POS_Intro_Start = v(-130.512,-856.158)
SUnit_Rom_15.Orient_Intro_Start = r_to_d(0)
SUnit_Rom_15.Width_Intro_Start = 43.0818

SUnit_Rom_16.POS_Intro_Start = v(-76.9011,-856.269)
SUnit_Rom_16.Orient_Intro_Start = r_to_d(-0.00249272)
SUnit_Rom_16.Width_Intro_Start = 42.7553

SUnit_Rom_17.POS_Intro_Start = v(129.044,-856.241)
SUnit_Rom_17.Orient_Intro_Start = r_to_d(-0.00325971)
SUnit_Rom_17.Width_Intro_Start = 42.8927

SUnit_Rom_18.POS_Intro_Start = v(182.497,-856.136)
SUnit_Rom_18.Orient_Intro_Start = r_to_d(-0.00325971)
SUnit_Rom_18.Width_Intro_Start = 43.3357

SUnit_Rom_19.POS_Intro_Start = v(120.458,-907.613)
SUnit_Rom_19.Orient_Intro_Start = r_to_d(-0.0330765)
SUnit_Rom_19.Width_Intro_Start = 27.1324

SUnit_Rom_20.POS_Intro_Start = v(147.207,-907.381)
SUnit_Rom_20.Orient_Intro_Start = r_to_d(-0.0117925)
SUnit_Rom_20.Width_Intro_Start = 26.4497


function Teleport_Rom_Army_Intro_Start()
	for i = 1, #Rom_Land_SUnits do
		local curr_sunit = Rom_Land_SUnits[i];
		curr_sunit.uc:teleport_to_location(curr_sunit.POS_Intro_Start, curr_sunit.Orient_Intro_Start, curr_sunit.Width_Intro_Start);
	end;
end;


function Move_Rom_Army_Intro_Start()
	for i = 1, #Rom_Land_SUnits do
		local curr_sunit = Rom_Land_SUnits[i];
		curr_sunit:goto_start_location();
	end;
end;


function Teleport_Rom_Army_Battle_Start()
	for i = 1, #Rom_Land_SUnits do
		local curr_sunit = Rom_Land_SUnits[i];
		curr_sunit:teleport_to_start_location();
	end;
end;


function Show_Egy_Army(value)
	for i = 1, #Egy_SUnits do
		local current_sunit = Egy_SUnits[i];
		current_sunit.uc:set_always_visible_to_all(value);
	end;
end;



Rom_Ships_Intro_Start_Z_Offset = -75;

function Teleport_Rom_Navy_Intro_Start()
	for i = 1, #Rom_Navy_SUnits do
		local curr_sunit = Rom_Navy_SUnits[i];
		curr_sunit.uc:teleport_to_location(v_offset(curr_sunit.start_position, 0, 0, Rom_Ships_Intro_Start_Z_Offset), curr_sunit.start_bearing, curr_sunit.start_width);
	end;
end;


function Move_Rom_Navy_Intro_Start()
	for i = 1, #Rom_Navy_SUnits do
		local curr_sunit = Rom_Navy_SUnits[i];
		curr_sunit:goto_start_location();
	end;
end;


function Teleport_Rom_Navy_Battle_Start()
	for i = 1, #Rom_Navy_SUnits do
		local curr_sunit = Rom_Navy_SUnits[i];
		curr_sunit:teleport_to_start_location();
	end;
end;







--
-- Convex Areas
--

--[[
Area_Village = convex_area:new(
	{
		v(80, -330),
		v(550, -340),
		v(580, -700),
		v(70, -570)
	}
);
]]




--
-- Patrol_Managers
--

--PM_Egy_01 = patrol_manager:new("Egy_01", SUnit_Egy_01, Alliance_Rom:armies(), 100);
--PM_Egy_01:add_waypoint(v(120, 70), false, 5000);


