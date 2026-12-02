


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
Army_Car_02 = Alliance_Car:armies():item(2);




--
-- Script Unit Declarations
--

-- ships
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

-- on beach
SUnit_Rom_15 = script_unit:new(Army_Rom_01, "Rom_15");
SUnit_Rom_16 = script_unit:new(Army_Rom_01, "Rom_16");

-- cav
SUnit_Rom_21 = script_unit:new(Army_Rom_01, "Rom_21");
SUnit_Rom_22 = script_unit:new(Army_Rom_01, "Rom_22");
SUnit_Rom_23 = script_unit:new(Army_Rom_01, "Rom_23");
SUnit_Rom_24 = script_unit:new(Army_Rom_01, "Rom_24");
SUnit_Rom_25 = script_unit:new(Army_Rom_01, "Rom_25");
SUnit_Rom_26 = script_unit:new(Army_Rom_01, "Rom_26");

-- inf
SUnit_Rom_31 = script_unit:new(Army_Rom_01, "Rom_31");
SUnit_Rom_32 = script_unit:new(Army_Rom_01, "Rom_32");
SUnit_Rom_33 = script_unit:new(Army_Rom_01, "Rom_33");
SUnit_Rom_34 = script_unit:new(Army_Rom_01, "Rom_34");
SUnit_Rom_35 = script_unit:new(Army_Rom_01, "Rom_35");
SUnit_Rom_36 = script_unit:new(Army_Rom_01, "Rom_36");
SUnit_Rom_37 = script_unit:new(Army_Rom_01, "Rom_37");

-- ranged
SUnit_Rom_41 = script_unit:new(Army_Rom_01, "Rom_41");
SUnit_Rom_42 = script_unit:new(Army_Rom_01, "Rom_42");
SUnit_Rom_43 = script_unit:new(Army_Rom_01, "Rom_43");
SUnit_Rom_44 = script_unit:new(Army_Rom_01, "Rom_44");
SUnit_Rom_45 = script_unit:new(Army_Rom_01, "Rom_45");
SUnit_Rom_46 = script_unit:new(Army_Rom_01, "Rom_46");

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);








-- cav
SUnit_Car_01 = script_unit:new(Army_Car_01, "Car_01");
SUnit_Car_02 = script_unit:new(Army_Car_01, "Car_02");
SUnit_Car_03 = script_unit:new(Army_Car_01, "Car_03");
SUnit_Car_04 = script_unit:new(Army_Car_01, "Car_04");
SUnit_Car_05 = script_unit:new(Army_Car_01, "Car_05");
SUnit_Car_06 = script_unit:new(Army_Car_01, "Car_06");

-- inf
SUnit_Car_11 = script_unit:new(Army_Car_01, "Car_11");
SUnit_Car_12 = script_unit:new(Army_Car_01, "Car_12");
SUnit_Car_13 = script_unit:new(Army_Car_01, "Car_13");
SUnit_Car_14 = script_unit:new(Army_Car_01, "Car_14");
SUnit_Car_15 = script_unit:new(Army_Car_01, "Car_15");
SUnit_Car_16 = script_unit:new(Army_Car_01, "Car_16");
SUnit_Car_17 = script_unit:new(Army_Car_01, "Car_17");
SUnit_Car_18 = script_unit:new(Army_Car_01, "Car_18");
SUnit_Car_19 = script_unit:new(Army_Car_01, "Car_19");
SUnit_Car_20 = script_unit:new(Army_Car_01, "Car_20");
SUnit_Car_21 = script_unit:new(Army_Car_01, "Car_21");
SUnit_Car_22 = script_unit:new(Army_Car_01, "Car_22");
SUnit_Car_23 = script_unit:new(Army_Car_01, "Car_23");
SUnit_Car_24 = script_unit:new(Army_Car_01, "Car_24");
SUnit_Car_25 = script_unit:new(Army_Car_01, "Car_25");
SUnit_Car_26 = script_unit:new(Army_Car_01, "Car_26");
SUnit_Car_27 = script_unit:new(Army_Car_01, "Car_27");
SUnit_Car_28 = script_unit:new(Army_Car_01, "Car_28");
SUnit_Car_29 = script_unit:new(Army_Car_01, "Car_29");
SUnit_Car_30 = script_unit:new(Army_Car_01, "Car_30");

-- ranged
SUnit_Car_31 = script_unit:new(Army_Car_01, "Car_31");
SUnit_Car_32 = script_unit:new(Army_Car_01, "Car_32");
SUnit_Car_33 = script_unit:new(Army_Car_01, "Car_33");
SUnit_Car_34 = script_unit:new(Army_Car_01, "Car_34");
SUnit_Car_35 = script_unit:new(Army_Car_01, "Car_35");
SUnit_Car_36 = script_unit:new(Army_Car_01, "Car_36");

-- art
SUnit_Car_41 = script_unit:new(Army_Car_01, "Car_41");
SUnit_Car_42 = script_unit:new(Army_Car_01, "Car_42");
SUnit_Car_43 = script_unit:new(Army_Car_01, "Car_43");
SUnit_Car_44 = script_unit:new(Army_Car_01, "Car_44");
SUnit_Car_45 = script_unit:new(Army_Car_01, "Car_45");
SUnit_Car_46 = script_unit:new(Army_Car_01, "Car_46");
SUnit_Car_47 = script_unit:new(Army_Car_01, "Car_47");
SUnit_Car_48 = script_unit:new(Army_Car_01, "Car_48");

UC_Car_01_All = unitcontroller_from_army(Army_Car_01);
--UC_Car_01_All:take_control();


-- hidden additionals

SUnit_Car_51 = script_unit:new(Army_Car_02, "Car_51");
SUnit_Car_52 = script_unit:new(Army_Car_02, "Car_52");
SUnit_Car_53 = script_unit:new(Army_Car_02, "Car_53");
SUnit_Car_54 = script_unit:new(Army_Car_02, "Car_54");
SUnit_Car_55 = script_unit:new(Army_Car_02, "Car_55");
SUnit_Car_56 = script_unit:new(Army_Car_02, "Car_56");
SUnit_Car_57 = script_unit:new(Army_Car_02, "Car_57");

UC_Car_02_All = unitcontroller_from_army(Army_Car_02);
UC_Car_02_All:take_control();

UC_Car_02_All:set_invisible_to_all(true);
UC_Car_02_All:change_enabled(false);

SUnits_Car_Ambush = {
	SUnit_Car_51,
	SUnit_Car_52,
	SUnit_Car_53,
	SUnit_Car_54,
	SUnit_Car_55,
	SUnit_Car_56,
	SUnit_Car_57
};



--
-- Buildings
--

-- Building_01 = get_building_near(bm, 0, 0);









--
-- Convex Areas
--

Area_Ambush_Trigger = convex_area:new(
	{
		v(-20, 627),
		v(150, 290),
		v(-220, 30),
		v(-685, 525)
	}
);


--
-- Patrol_Managers
--

--PM_Car_01 = patrol_manager:new("Car_01", SUnit_Car_01, Alliance_Rom:armies(), 100);
--PM_Car_01:add_waypoint(v(120, 70), false, 5000);


