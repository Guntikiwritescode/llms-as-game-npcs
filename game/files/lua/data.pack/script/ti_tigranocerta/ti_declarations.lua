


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

Alliance_Car = Alliances:item(2); 
Army_Car_01 = Alliance_Car:armies():item(1);




--
-- Script Unit Declarations
--

SUnit_Rom_01 = script_unit:new(Army_Rom_01, "Rom_01");
SUnit_Rom_02 = script_unit:new(Army_Rom_01, "Rom_02");
SUnit_Rom_03 = script_unit:new(Army_Rom_01, "Rom_03");
SUnit_Rom_04 = script_unit:new(Army_Rom_01, "Rom_04");

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);


SUnit_Car_01 = script_unit:new(Army_Car_01, "Car_01");
SUnit_Car_02 = script_unit:new(Army_Car_01, "Car_02");
SUnit_Car_03 = script_unit:new(Army_Car_01, "Car_03");
SUnit_Car_04 = script_unit:new(Army_Car_01, "Car_04");

UC_Car_01_All = unitcontroller_from_army(Army_Car_01);
UC_Car_01_All:take_control();

Car_Sunits = {
	SUnit_Car_01,
	SUnit_Car_02,
	SUnit_Car_03,
	SUnit_Car_04
};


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


