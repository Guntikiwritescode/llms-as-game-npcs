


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
SUnit_Rom_11 = script_unit:new(Army_Rom_01, "Mith_1");
--SUnit_Rom_12 = script_unit:new(Army_Rom_01, "Mith_2");
--SUnit_Rom_13 = script_unit:new(Army_Rom_01, "Mith_3");
--SUnit_Rom_14 = script_unit:new(Army_Rom_01, "Mith_4");
SUnit_Rom_15 = script_unit:new(Army_Rom_01, "Mith_5");
SUnit_Rom_16 = script_unit:new(Army_Rom_01, "Mith_6");
SUnit_Rom_17 = script_unit:new(Army_Rom_01, "Mith_7");
SUnit_Rom_18 = script_unit:new(Army_Rom_01, "Mith_8");
SUnit_Rom_19 = script_unit:new(Army_Rom_01, "Rom_Ship_1");
SUnit_Rom_20 = script_unit:new(Army_Rom_01, "Rom_Ship_2");
SUnit_Rom_21 = script_unit:new(Army_Rom_01, "Rom_Ship_3");
SUnit_Rom_22 = script_unit:new(Army_Rom_01, "Rom_Ship_4");
SUnit_Rom_23 = script_unit:new(Army_Rom_01, "Rom_Ship_5");
SUnit_Rom_24 = script_unit:new(Army_Rom_01, "Rom_Ship_6");
SUnit_Rom_25 = script_unit:new(Army_Rom_01, "Mith_9");
SUnit_Rom_26 = script_unit:new(Army_Rom_01, "Mith_10");
UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);

Rom_SUnitsAI = {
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
	--SUnit_Rom_12,
	--SUnit_Rom_13,
	--SUnit_Rom_14,
	SUnit_Rom_15,
	SUnit_Rom_16,
	SUnit_Rom_17,
	SUnit_Rom_18,
	SUnit_Rom_25,
	SUnit_Rom_26
};









SUnit_Egy_01 = script_unit:new(Army_Egy_01, "Egy_01");
SUnit_Egy_02 = script_unit:new(Army_Egy_01, "Egy_02");
SUnit_Egy_03 = script_unit:new(Army_Egy_01, "Egy_03");
SUnit_Egy_04 = script_unit:new(Army_Egy_01, "Egy_04");
SUnit_Egy_05 = script_unit:new(Army_Egy_01, "Egy_05");
SUnit_Egy_06 = script_unit:new(Army_Egy_01, "Egy_06");
--SUnit_Egy_07 = script_unit:new(Army_Egy_01, "Egy_07");
SUnit_Egy_08 = script_unit:new(Army_Egy_01, "Egy_08");
SUnit_Egy_09 = script_unit:new(Army_Egy_01, "Egy_09");
SUnit_Egy_10 = script_unit:new(Army_Egy_01, "Egy_10");
SUnit_Egy_11 = script_unit:new(Army_Egy_01, "Egy_11");
SUnit_Egy_13 = script_unit:new(Army_Egy_01, "Egy_13");
SUnit_Egy_14 = script_unit:new(Army_Egy_01, "Egy_14");
SUnit_Egy_15 = script_unit:new(Army_Egy_01, "Egy_15");
SUnit_Egy_16 = script_unit:new(Army_Egy_01, "Egy_16");
SUnit_Egy_17 = script_unit:new(Army_Egy_01, "Egy_17");
SUnit_Egy_18 = script_unit:new(Army_Egy_01, "Egy_18");
SUnit_Egy_21 = script_unit:new(Army_Egy_02, "Egy_Naval_1");
SUnit_Egy_22 = script_unit:new(Army_Egy_02, "Egy_Naval_2");
SUnit_Egy_24 = script_unit:new(Army_Egy_02, "Egy_Naval_3");
SUnit_Egy_25 = script_unit:new(Army_Egy_02, "Egy_Naval_4");
SUnit_Egy_26 = script_unit:new(Army_Egy_02, "Egy_Naval_5");
SUnit_Egy_23 = script_unit:new(Army_Egy_01, "Egy_21");
--SUnit_Egy_28 = script_unit:new(Army_Egy_01, "Egy_26");
SUnit_Egy_29 = script_unit:new(Army_Egy_01, "Egy_27");
UC_Egy_01_All = unitcontroller_from_army(Army_Egy_01);
--UC_Egy_01_All:take_control();

--
-- Egyptian reinforcements
--


SUnit_Egy_R_01 = script_unit:new(Army_Egy_02, "Egy_R_01");
SUnit_Egy_R_02 = script_unit:new(Army_Egy_02, "Egy_R_02");
SUnit_Egy_R_03 = script_unit:new(Army_Egy_02, "Egy_R_03");
SUnit_Egy_R_04 = script_unit:new(Army_Egy_02, "Egy_R_04");
SUnit_Egy_R_05 = script_unit:new(Army_Egy_02, "Egy_R_05");
SUnit_Egy_R_06 = script_unit:new(Army_Egy_02, "Egy_R_06");
SUnit_Egy_R_07 = script_unit:new(Army_Egy_02, "Egy_R_07");
SUnit_Egy_R_08 = script_unit:new(Army_Egy_02, "Egy_R_08");
SUnit_Egy_R_09 = script_unit:new(Army_Egy_02, "Egy_R_09");
SUnit_Egy_R_10 = script_unit:new(Army_Egy_02, "Egy_R_10");
SUnit_Egy_R_11 = script_unit:new(Army_Egy_02, "Egy_R_11");
SUnit_Egy_R_12 = script_unit:new(Army_Egy_02, "Egy_R_12");
SUnit_Egy_R_13 = script_unit:new(Army_Egy_02, "Egy_R_13");
SUnit_Egy_R_14 = script_unit:new(Army_Egy_02, "Egy_R_14");
SUnit_Egy_R_15 = script_unit:new(Army_Egy_02, "Egy_R_15");
SUnit_Egy_R_16 = script_unit:new(Army_Egy_02, "Egy_R_16");
SUnit_Egy_R_17 = script_unit:new(Army_Egy_02, "Egy_R_17");
SUnit_Egy_R_18 = script_unit:new(Army_Egy_02, "Egy_R_18");





Egy_Land_SUnits = {
  SUnit_Egy_01,
  SUnit_Egy_02,
  SUnit_Egy_03,
  SUnit_Egy_04,
  SUnit_Egy_05,
  SUnit_Egy_06,
  --SUnit_Egy_07,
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
  SUnit_Egy_23,
  SUnit_Egy_27,
  SUnit_Egy_R_01,
  SUnit_Egy_R_02,
  SUnit_Egy_R_03,
  SUnit_Egy_R_04,
  SUnit_Egy_R_05,
  SUnit_Egy_R_06,
  SUnit_Egy_R_07,
  SUnit_Egy_R_08,
  SUnit_Egy_R_09,
  SUnit_Egy_R_10,
  SUnit_Egy_R_11,
  SUnit_Egy_R_12,
  SUnit_Egy_R_13,
  SUnit_Egy_R_14,
  SUnit_Egy_R_15,
  SUnit_Egy_R_16,
  SUnit_Egy_R_17,
  SUnit_Egy_R_18
};


Egy_Reinforcements_SUnits = {
	SUnit_Egy_R_01,
	SUnit_Egy_R_02,
	SUnit_Egy_R_03,
	SUnit_Egy_R_04,
	SUnit_Egy_R_05,
	SUnit_Egy_R_06,
	SUnit_Egy_R_07,
	SUnit_Egy_R_08,
	SUnit_Egy_R_09,
	SUnit_Egy_R_10,
	SUnit_Egy_R_11,
	SUnit_Egy_R_12,
	SUnit_Egy_R_13,
	SUnit_Egy_R_14,
	SUnit_Egy_R_15,
	SUnit_Egy_R_16,
	SUnit_Egy_R_17,
	SUnit_Egy_R_18
};



Egy_Main_SUnits = {
	--SUnit_Egy_01,
	--SUnit_Egy_02,
	--SUnit_Egy_03,
	--SUnit_Egy_04,
	--SUnit_Egy_05,
	--SUnit_Egy_06,
	--SUnit_Egy_07,
	--SUnit_Egy_10,
	--SUnit_Egy_11,
	--SUnit_Egy_16
	
};


Egy_Naval_SUnits = {
	SUnit_Egy_21,
	SUnit_Egy_22,
	SUnit_Egy_24,
	SUnit_Egy_25,
	SUnit_Egy_26
};


Egy_West_Ambush_SUnits = {
	SUnit_Egy_08
};

--Egy_Chariot_Ambush_SUnits = {
--	SUnit_Egy_13
--};


Egy_East_Ambush_SUnits = {
	SUnit_Egy_17,
	SUnit_Egy_18
};

Egy_Elephant_Ambush_SUnits = {
	SUnit_Egy_03
};

Egy_Artillery_SUnits = {
	SUnit_Egy_14,
	SUnit_Egy_15,
	--SUnit_Egy_28,
    SUnit_Egy_29,
};
Egy_Main_Defence_SUnits = {
--[[
	SUnit_Egy_01,
	SUnit_Egy_02,
	SUnit_Egy_04,
	SUnit_Egy_05,
	SUnit_Egy_06,
]]
	SUnit_Egy_07,
	SUnit_Egy_11,
	SUnit_Egy_16,
	Sunit_Egy_17
};

Egy_Secondary_Defence_SUnits = {
	SUnit_Egy_18,
	SUnit_Egy_19,
	SUnit_Egy_20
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


-- setting up unit states

Take_Control_Of_SUnits(Egy_West_Ambush_SUnits);		-- prevent these units from deploying
Take_Control_Of_SUnits(Egy_East_Ambush_SUnits);
Take_Control_Of_SUnits(Egy_Elephant_Ambush_SUnits);
--Take_Control_Of_SUnits(Egy_Naval_SUnits);
Take_Control_Of_SUnits(Egy_Artillery_SUnits);
Set_Skirmish(Egy_West_Ambush_SUnits, true);			-- set skirmishers to skirmish
--Set_Skirmish(Egy_East_Ambush_SUnits, true);		
--SUnit_Rom_22.uc:morale_behavior_fearless() 
--SUnit_Rom_23.uc:morale_behavior_fearless() 
--SUnit_Rom_24.uc:morale_behavior_fearless() 


--------
--Roman Stuff
-------

Rom_Waypoints = {
 -- v(18, -675),
 -- v(18, -400),
  v(18, -240),

};












--
-- Buildings
--

-- Building_01 = get_building_near(bm, 0, 0);





-- Various defensive positions around the battlefield
POS_Egy_Main = v(-130, -20);
POS_Egy_Ele = v(-270, -70);
POS_Egy_Cav = v(180, -40);
POS_Egy_Flank = v(200, -180);
POS_Egy_Response = v(30, -10);
POS_Egy_Main_Forward = v(-200, -260);
POS_Egy_Flank_Forward = v(180, -350);

Dist_Egy_Main = 175;
Dist_Egy_Ele = 100;
Dist_Egy_Cav = 100;
Dist_Egy_Flank = 90;
Dist_Egy_Response = 100;

Dist_Egy_Main_Forward = 250;
Dist_Egy_Flank_Forward = 200;


POS_Egy_Village = v(180, -460);
POS_Egy_Marsh_South = v(-40, -465);
POS_Egy_Marshes = v(-300, -330);

-- Enums to determine army positions
AT_MAIN = 0;
AT_RESPONSE = 1;
AT_FLANK = 2;
AT_MAIN_FORWARD = 3;
AT_FLANK_FORWARD = 4;





--
-- Convex Areas
--


Area_Village = convex_area:new(
	{
		v(80, -330),
		v(550, -340),
		v(580, -700),
		v(70, -570)
	}
);


Area_Main_Approach = convex_area:new(
	{
		v(-160, -420),
		v(-340, -320),
		v(-590, -150),
		v(-740, 330),
		v(30, 660),
		v(0, -140)
	}
);


Area_Flank_Approach = convex_area:new(
	{
		v(0, -140),
		v(30, 660),
		v(660, 660),
		v(580, -500),
		v(90, -530)
	}
);





--
-- Patrol_Managers
--

--PM_Egy_01 = patrol_manager:new("Egy_01", SUnit_Egy_01, Alliance_Rom:armies(), 100);
--PM_Egy_01:add_waypoint(v(120, 70), false, 5000);


