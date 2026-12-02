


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

--
-- Army Declarations
--

Alliances = bm:alliances();

Alliance_Rom = Alliances:item(1);
Army_Rom_01 = Alliance_Rom:armies():item(1);

Alliance_Ger = Alliances:item(2); 
Army_Ger_01 = Alliance_Ger:armies():item(1);




--
-- Script Unit Declarations
--

SUnit_Rom_Cav_01 = script_unit:new(Army_Rom_01, "Rom_Cav_01");
SUnit_Rom_Cav_02 = script_unit:new(Army_Rom_01, "Rom_Cav_02");
SUnit_Rom_Cav_03 = script_unit:new(Army_Rom_01, "Rom_Cav_03");
SUnit_Rom_Cav_04 = script_unit:new(Army_Rom_01, "Rom_Cav_04");
SUnit_Rom_Cav_05 = script_unit:new(Army_Rom_01, "Rom_Cav_05");
SUnit_Rom_Cav_06 = script_unit:new(Army_Rom_01, "Rom_Cav_06");
SUnit_Rom_Cav_07 = script_unit:new(Army_Rom_01, "Rom_Cav_07");
SUnit_Rom_Cav_08 = script_unit:new(Army_Rom_01, "Rom_Cav_08");
SUnit_Rom_Cav_09 = script_unit:new(Army_Rom_01, "Rom_Cav_09");
SUnit_Rom_Inf_01 = script_unit:new(Army_Rom_01, "Rom_Inf_01");
SUnit_Rom_Inf_02 = script_unit:new(Army_Rom_01, "Rom_Inf_02");
SUnit_Rom_Inf_03 = script_unit:new(Army_Rom_01, "Rom_Inf_03");
SUnit_Rom_Inf_04 = script_unit:new(Army_Rom_01, "Rom_Inf_04");
SUnit_Rom_Inf_05 = script_unit:new(Army_Rom_01, "Rom_Inf_05");
SUnit_Rom_Inf_06 = script_unit:new(Army_Rom_01, "Rom_Inf_06");
SUnit_Rom_Inf_07 = script_unit:new(Army_Rom_01, "Rom_Inf_07");
SUnit_Rom_Inf_08 = script_unit:new(Army_Rom_01, "Rom_Inf_08");
SUnit_Rom_Inf_09 = script_unit:new(Army_Rom_01, "Rom_Inf_09");
SUnit_Rom_Inf_10 = script_unit:new(Army_Rom_01, "Rom_Inf_10");
SUnit_Rom_Inf_11 = script_unit:new(Army_Rom_01, "Rom_Inf_11");
SUnit_Rom_Inf_12 = script_unit:new(Army_Rom_01, "Rom_Inf_12");
SUnit_Rom_Inf_13 = script_unit:new(Army_Rom_01, "Rom_Inf_13");
SUnit_Rom_Inf_14 = script_unit:new(Army_Rom_01, "Rom_Inf_14");
SUnit_Rom_Inf_15 = script_unit:new(Army_Rom_01, "Rom_Inf_15");
SUnit_Rom_Inf_16 = script_unit:new(Army_Rom_01, "Rom_Inf_16");
SUnit_Rom_Rng_01 = script_unit:new(Army_Rom_01, "Rom_Rng_01");
SUnit_Rom_Rng_02 = script_unit:new(Army_Rom_01, "Rom_Rng_02");
SUnit_Rom_Rng_03 = script_unit:new(Army_Rom_01, "Rom_Rng_03");
SUnit_Rom_Rng_04 = script_unit:new(Army_Rom_01, "Rom_Rng_04");
SUnit_Rom_Rng_05 = script_unit:new(Army_Rom_01, "Rom_Rng_05");
SUnit_Rom_Art_01 = script_unit:new(Army_Rom_01, "Rom_Art_01");
SUnit_Rom_Art_02 = script_unit:new(Army_Rom_01, "Rom_Art_02");

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);

Rom_Sunits = {
	SUnit_Rom_Cav_01,
	SUnit_Rom_Cav_02,
	SUnit_Rom_Cav_03,
	SUnit_Rom_Cav_04,
	SUnit_Rom_Cav_05,
	SUnit_Rom_Cav_06,
	SUnit_Rom_Cav_07,
	SUnit_Rom_Cav_08,
	SUnit_Rom_Cav_09,
	SUnit_Rom_Inf_01,
	SUnit_Rom_Inf_02,
	SUnit_Rom_Inf_03,
	SUnit_Rom_Inf_04,
	SUnit_Rom_Inf_05,
	SUnit_Rom_Inf_06,
	SUnit_Rom_Inf_07,
	SUnit_Rom_Inf_08,
	SUnit_Rom_Inf_09,
	SUnit_Rom_Inf_10,
	SUnit_Rom_Inf_11,
	SUnit_Rom_Inf_12,
	SUnit_Rom_Inf_13,
	SUnit_Rom_Inf_14,
	SUnit_Rom_Inf_15,
	SUnit_Rom_Inf_16,
	SUnit_Rom_Rng_01,
	SUnit_Rom_Rng_02,
	SUnit_Rom_Rng_03,
	SUnit_Rom_Rng_04,
	SUnit_Rom_Rng_05,
	SUnit_Rom_Art_01,
	SUnit_Rom_Art_02
};

AI_Rom = Alliance_Rom:create_ai_unit_planner();









SUnit_Ger_Cav_01 = script_unit:new(Army_Ger_01, "Ger_Cav_01");
SUnit_Ger_Cav_02 = script_unit:new(Army_Ger_01, "Ger_Cav_02");
SUnit_Ger_Cav_03 = script_unit:new(Army_Ger_01, "Ger_Cav_03");
SUnit_Ger_Cav_04 = script_unit:new(Army_Ger_01, "Ger_Cav_04");
SUnit_Ger_Cav_05 = script_unit:new(Army_Ger_01, "Ger_Cav_05");
SUnit_Ger_Cav_06 = script_unit:new(Army_Ger_01, "Ger_Cav_06");
SUnit_Ger_Cav_07 = script_unit:new(Army_Ger_01, "Ger_Cav_07");
SUnit_Ger_Cav_08 = script_unit:new(Army_Ger_01, "Ger_Cav_08");
SUnit_Ger_Cav_09 = script_unit:new(Army_Ger_01, "Ger_Cav_09");
SUnit_Ger_Cav_10 = script_unit:new(Army_Ger_01, "Ger_Cav_10");
SUnit_Ger_Cav_11 = script_unit:new(Army_Ger_01, "Ger_Cav_11");
SUnit_Ger_Cav_12 = script_unit:new(Army_Ger_01, "Ger_Cav_12");
SUnit_Ger_Inf_01 = script_unit:new(Army_Ger_01, "Ger_Inf_01");
SUnit_Ger_Inf_02 = script_unit:new(Army_Ger_01, "Ger_Inf_02");
SUnit_Ger_Inf_03 = script_unit:new(Army_Ger_01, "Ger_Inf_03");
SUnit_Ger_Inf_04 = script_unit:new(Army_Ger_01, "Ger_Inf_04");
SUnit_Ger_Inf_05 = script_unit:new(Army_Ger_01, "Ger_Inf_05");
SUnit_Ger_Inf_06 = script_unit:new(Army_Ger_01, "Ger_Inf_06");
SUnit_Ger_Inf_07 = script_unit:new(Army_Ger_01, "Ger_Inf_07");
SUnit_Ger_Inf_08 = script_unit:new(Army_Ger_01, "Ger_Inf_08");
SUnit_Ger_Inf_09 = script_unit:new(Army_Ger_01, "Ger_Inf_09");
SUnit_Ger_Inf_10 = script_unit:new(Army_Ger_01, "Ger_Inf_10");
SUnit_Ger_Inf_11 = script_unit:new(Army_Ger_01, "Ger_Inf_11");
SUnit_Ger_Inf_12 = script_unit:new(Army_Ger_01, "Ger_Inf_12");
SUnit_Ger_Inf_13 = script_unit:new(Army_Ger_01, "Ger_Inf_13");
SUnit_Ger_Inf_14 = script_unit:new(Army_Ger_01, "Ger_Inf_14");
SUnit_Ger_Inf_15 = script_unit:new(Army_Ger_01, "Ger_Inf_15");
SUnit_Ger_Inf_16 = script_unit:new(Army_Ger_01, "Ger_Inf_16");
SUnit_Ger_Inf_17 = script_unit:new(Army_Ger_01, "Ger_Inf_17");
SUnit_Ger_Rng_01 = script_unit:new(Army_Ger_01, "Ger_Rng_01");
SUnit_Ger_Rng_02 = script_unit:new(Army_Ger_01, "Ger_Rng_02");
SUnit_Ger_Rng_03 = script_unit:new(Army_Ger_01, "Ger_Rng_03");
SUnit_Ger_Rng_04 = script_unit:new(Army_Ger_01, "Ger_Rng_04");
SUnit_Ger_Rng_05 = script_unit:new(Army_Ger_01, "Ger_Rng_05");
SUnit_Ger_Rng_06 = script_unit:new(Army_Ger_01, "Ger_Rng_06");

UC_Ger_01_All = unitcontroller_from_army(Army_Ger_01);
UC_Ger_01_All:take_control();

Ger_Sunits = {
	SUnit_Ger_Cav_01,
	SUnit_Ger_Cav_02,
	SUnit_Ger_Cav_03,
	SUnit_Ger_Cav_04,
	SUnit_Ger_Cav_05,
	SUnit_Ger_Cav_06,
	SUnit_Ger_Cav_07,
	SUnit_Ger_Cav_08,
	SUnit_Ger_Cav_09,
	SUnit_Ger_Cav_10,
	SUnit_Ger_Cav_11,
	SUnit_Ger_Cav_12,
	SUnit_Ger_Inf_01,
	SUnit_Ger_Inf_02,
	SUnit_Ger_Inf_03,
	SUnit_Ger_Inf_04,
	SUnit_Ger_Inf_05,
	SUnit_Ger_Inf_06,
	SUnit_Ger_Inf_07,
	SUnit_Ger_Inf_08,
	SUnit_Ger_Inf_09,
	SUnit_Ger_Inf_10,
	SUnit_Ger_Inf_11,
	SUnit_Ger_Inf_12,
	SUnit_Ger_Inf_13,
	SUnit_Ger_Inf_14,
	SUnit_Ger_Inf_15,
	SUnit_Ger_Inf_16,
	SUnit_Ger_Inf_17,
	SUnit_Ger_Rng_01,
	SUnit_Ger_Rng_02,
	SUnit_Ger_Rng_03,
	SUnit_Ger_Rng_04,
	SUnit_Ger_Rng_05,
	SUnit_Ger_Rng_06
};

AI_Ger = Alliance_Ger:create_ai_unit_planner();


--
-- Buildings
--

-- Building_01 = get_building_near(bm, 0, 0);









--
-- Convex Areas
--

--[[
Area_01 = convex_area:new(
	{
		v(-500, -500),
		v(-500, 0),
		v(0, 0),
		v(0, -500)
	}
);
]]





--
-- Patrol_Managers
--

--PM_Car_01 = patrol_manager:new("Car_01", SUnit_Car_01, Alliance_Rom:armies(), 100);
--PM_Car_01:add_waypoint(v(120, 70), false, 5000);


