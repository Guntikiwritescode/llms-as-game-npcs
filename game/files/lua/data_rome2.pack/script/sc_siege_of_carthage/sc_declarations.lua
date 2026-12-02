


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


Roman_SUnits_All = {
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
	SUnit_Rom_15,
	SUnit_Rom_16,
	SUnit_Rom_21,
	SUnit_Rom_22,
	SUnit_Rom_23,
	SUnit_Rom_24,
	SUnit_Rom_25,
	SUnit_Rom_26,
	SUnit_Rom_31,
	SUnit_Rom_32,
	SUnit_Rom_33,
	SUnit_Rom_34,
	SUnit_Rom_35,
	SUnit_Rom_36,
	SUnit_Rom_37,
	SUnit_Rom_41,
	SUnit_Rom_42,
	SUnit_Rom_43,
	SUnit_Rom_44,
	SUnit_Rom_45,
	SUnit_Rom_46 
};

Roman_Ship_SUnits = {
	SUnit_Rom_01,
	SUnit_Rom_02,
	SUnit_Rom_03,
	SUnit_Rom_04,
	SUnit_Rom_05,
	SUnit_Rom_06,
	SUnit_Rom_07,
	SUnit_Rom_08,
	SUnit_Rom_09,
	SUnit_Rom_10
};

Roman_Land_SUnits = {
	SUnit_Rom_21,
	SUnit_Rom_22,
	SUnit_Rom_23,
	SUnit_Rom_24,
	SUnit_Rom_25,
	SUnit_Rom_26,
	SUnit_Rom_31,
	SUnit_Rom_32,
	SUnit_Rom_33,
	SUnit_Rom_34,
	SUnit_Rom_35,
	SUnit_Rom_36,
	-- SUnit_Rom_37,
	SUnit_Rom_41,
	SUnit_Rom_42,
	SUnit_Rom_43,
	SUnit_Rom_44,
	SUnit_Rom_45,
	SUnit_Rom_46
};

Roman_Ranged_SUnits = {
	SUnit_Rom_41,
	SUnit_Rom_42,
	SUnit_Rom_43,
	SUnit_Rom_44,
	SUnit_Rom_45,
	SUnit_Rom_46	
};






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
--SUnit_Car_17 = script_unit:new(Army_Car_01, "Car_17");
--SUnit_Car_18 = script_unit:new(Army_Car_01, "Car_18");
SUnit_Car_19 = script_unit:new(Army_Car_01, "Car_19");
SUnit_Car_20 = script_unit:new(Army_Car_01, "Car_20");
--SUnit_Car_21 = script_unit:new(Army_Car_01, "Car_21");
SUnit_Car_22 = script_unit:new(Army_Car_01, "Car_22");
--SUnit_Car_23 = script_unit:new(Army_Car_01, "Car_23");
--SUnit_Car_24 = script_unit:new(Army_Car_01, "Car_24");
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
--SUnit_Car_43 = script_unit:new(Army_Car_01, "Car_43");
--SUnit_Car_44 = script_unit:new(Army_Car_01, "Car_44");
SUnit_Car_45 = script_unit:new(Army_Car_01, "Car_45");
SUnit_Car_46 = script_unit:new(Army_Car_01, "Car_46");
SUnit_Car_47 = script_unit:new(Army_Car_01, "Car_47");
--SUnit_Car_48 = script_unit:new(Army_Car_01, "Car_48");

UC_Car_01_All = unitcontroller_from_army(Army_Car_01);
UC_Car_01_All:take_control();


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

SUnits_Carthage = {
	SUnit_Car_01,
	SUnit_Car_02,
	SUnit_Car_03,
	SUnit_Car_04,
	SUnit_Car_05,
	SUnit_Car_06,
	SUnit_Car_11,
	SUnit_Car_12,
	SUnit_Car_13,
	SUnit_Car_14,
	SUnit_Car_15,
	SUnit_Car_16,
	--SUnit_Car_17,
	--SUnit_Car_18,
	SUnit_Car_19,
	SUnit_Car_20,
	--SUnit_Car_21,
	SUnit_Car_22,
	--SUnit_Car_23,
	--SUnit_Car_24,
	SUnit_Car_25,
	SUnit_Car_26,
	SUnit_Car_27,
	SUnit_Car_28,
	SUnit_Car_29,
	SUnit_Car_30,
	SUnit_Car_31,
	SUnit_Car_32,
	SUnit_Car_33,
	SUnit_Car_34,
	SUnit_Car_35,
	SUnit_Car_36,
	SUnit_Car_41,
	SUnit_Car_42,
	--SUnit_Car_43,
	--SUnit_Car_44,
	SUnit_Car_45,
	SUnit_Car_46,
	SUnit_Car_47,
	--SUnit_Car_48,
	SUnit_Car_51,
	SUnit_Car_52,
	SUnit_Car_53,
	SUnit_Car_54,
	SUnit_Car_55,
	SUnit_Car_56,
	SUnit_Car_57
};


SUnits_Carthage_Ranged = {
	SUnit_Car_31,
	SUnit_Car_32,
	SUnit_Car_33,
	SUnit_Car_34,
	SUnit_Car_35,
	SUnit_Car_36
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









SUnit_Rom_01.POS_Intro_Start = v(-113.688,-847.614)
SUnit_Rom_01.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_01.Width_Intro_Start = 10.4

SUnit_Rom_02.POS_Intro_Start = v(-73.498,-848.273)
SUnit_Rom_02.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_02.Width_Intro_Start = 10.4

SUnit_Rom_03.POS_Intro_Start = v(-33.0082,-848.897)
SUnit_Rom_03.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_03.Width_Intro_Start = 10.4

SUnit_Rom_04.POS_Intro_Start = v(7.27815,-849.692)
SUnit_Rom_04.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_04.Width_Intro_Start = 10.4

SUnit_Rom_05.POS_Intro_Start = v(47.7346,-850.249)
SUnit_Rom_05.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_05.Width_Intro_Start = 10.4

SUnit_Rom_06.POS_Intro_Start = v(248.535,-853.645)
SUnit_Rom_06.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_06.Width_Intro_Start = 10.4

SUnit_Rom_07.POS_Intro_Start = v(88.0984,-851.089)
SUnit_Rom_07.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_07.Width_Intro_Start = 10.4

SUnit_Rom_08.POS_Intro_Start = v(128.401,-851.666)
SUnit_Rom_08.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_08.Width_Intro_Start = 10.4

SUnit_Rom_09.POS_Intro_Start = v(168.858,-852.193)
SUnit_Rom_09.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_09.Width_Intro_Start = 10.4

SUnit_Rom_10.POS_Intro_Start = v(208.769,-852.137)
SUnit_Rom_10.Orient_Intro_Start = r_to_d(0.0162027)
SUnit_Rom_10.Width_Intro_Start = 9.12

SUnit_Rom_21.POS_Intro_Start = v(-627.838,-667.509)
SUnit_Rom_21.Orient_Intro_Start = r_to_d(0.060017)
SUnit_Rom_21.Width_Intro_Start = 20.1956

SUnit_Rom_22.POS_Intro_Start = v(-604.566,-663.443)
SUnit_Rom_22.Orient_Intro_Start = r_to_d(0.00738228)
SUnit_Rom_22.Width_Intro_Start = 19.7763

SUnit_Rom_23.POS_Intro_Start = v(-584.432,-663.263)
SUnit_Rom_23.Orient_Intro_Start = r_to_d(0.0193665)
SUnit_Rom_23.Width_Intro_Start = 19.7287

SUnit_Rom_24.POS_Intro_Start = v(-561.913,-660.497)
SUnit_Rom_24.Orient_Intro_Start = r_to_d(0.00997088)
SUnit_Rom_24.Width_Intro_Start = 19.4842

SUnit_Rom_25.POS_Intro_Start = v(-590.171,-727.917)
SUnit_Rom_25.Orient_Intro_Start = r_to_d(-0.116007)
SUnit_Rom_25.Width_Intro_Start = 22.1981

SUnit_Rom_26.POS_Intro_Start = v(-565.006,-724.188)
SUnit_Rom_26.Orient_Intro_Start = r_to_d(-0.0988459)
SUnit_Rom_26.Width_Intro_Start = 22.4788

SUnit_Rom_31.POS_Intro_Start = v(-606.967,-693.987)
SUnit_Rom_31.Orient_Intro_Start = r_to_d(-0.082835)
SUnit_Rom_31.Width_Intro_Start = 19.9518

SUnit_Rom_32.POS_Intro_Start = v(-584.285,-692.078)
SUnit_Rom_32.Orient_Intro_Start = r_to_d(-0.0792876)
SUnit_Rom_32.Width_Intro_Start = 20.0671

SUnit_Rom_33.POS_Intro_Start = v(-561.351,-690.222)
SUnit_Rom_33.Orient_Intro_Start = r_to_d(-0.0811092)
SUnit_Rom_33.Width_Intro_Start = 20.2456

SUnit_Rom_34.POS_Intro_Start = v(-604.474,-708.253)
SUnit_Rom_34.Orient_Intro_Start = r_to_d(-0.116583)
SUnit_Rom_34.Width_Intro_Start = 20.9297

SUnit_Rom_35.POS_Intro_Start = v(-582.438,-705.699)
SUnit_Rom_35.Orient_Intro_Start = r_to_d(-0.117637)
SUnit_Rom_35.Width_Intro_Start = 20.2241

SUnit_Rom_36.POS_Intro_Start = v(-560.646,-702.861)
SUnit_Rom_36.Orient_Intro_Start = r_to_d(-0.117733)
SUnit_Rom_36.Width_Intro_Start = 19.8945

SUnit_Rom_41.POS_Intro_Start = v(-605.29,-753.18)
SUnit_Rom_41.Orient_Intro_Start = r_to_d(-0.153)
SUnit_Rom_41.Width_Intro_Start = 20.6

SUnit_Rom_42.POS_Intro_Start = v(-581.97,-749.58)
SUnit_Rom_42.Orient_Intro_Start = r_to_d(-0.153)
SUnit_Rom_42.Width_Intro_Start = 20.6

SUnit_Rom_43.POS_Intro_Start = v(-558.65,-745.98)
SUnit_Rom_43.Orient_Intro_Start = r_to_d(-0.153)
SUnit_Rom_43.Width_Intro_Start = 20.6

SUnit_Rom_44.POS_Intro_Start = v(-535.32,-742.37)
SUnit_Rom_44.Orient_Intro_Start = r_to_d(-0.153)
SUnit_Rom_44.Width_Intro_Start = 20.6

SUnit_Rom_45.POS_Intro_Start = v(-582.03,-783.29)
SUnit_Rom_45.Orient_Intro_Start = r_to_d(-0.139)
SUnit_Rom_45.Width_Intro_Start = 23.54

SUnit_Rom_46.POS_Intro_Start = v(-553.76,-779.34)
SUnit_Rom_46.Orient_Intro_Start = r_to_d(-0.139)
SUnit_Rom_46.Width_Intro_Start = 23.54


function Teleport_Rom_Ships_Intro_Start()
	for i = 1, #Roman_Ship_SUnits do
		local current_sunit = Roman_Ship_SUnits[i];
		current_sunit:teleport_to_start_location_offset(0, -50);
	end;
end;

-- add some noise to the ship's movements so they don't all move together
SUnit_Rom_01.intro_delay = 0;
SUnit_Rom_02.intro_delay = 1000;
SUnit_Rom_03.intro_delay = 1500;
SUnit_Rom_04.intro_delay = 3500;
SUnit_Rom_05.intro_delay = 500;
SUnit_Rom_06.intro_delay = 4000;
SUnit_Rom_07.intro_delay = 5000;
SUnit_Rom_08.intro_delay = 3200;
SUnit_Rom_09.intro_delay = 800;
SUnit_Rom_10.intro_delay = 4500;


function Move_Rom_Ships_Intro_Start()
	for i = 1, #Roman_Ship_SUnits do
		local current_sunit = Roman_Ship_SUnits[i];
		bm:callback(function() current_sunit:goto_start_location() end, current_sunit.intro_delay);
	end;
end;

function Teleport_Rom_Ships_Battle_Start()
	for i = 1, #Roman_Ship_SUnits do
		local current_sunit = Roman_Ship_SUnits[i];
		current_sunit:teleport_to_start_location();
	end;
end;



function Teleport_Rom_Army_Intro_Start()
	for i = 1, #Roman_Land_SUnits do
		local current_sunit = Roman_Land_SUnits[i];
		current_sunit.uc:teleport_to_location(current_sunit.POS_Intro_Start, current_sunit.Orient_Intro_Start, current_sunit.Width_Intro_Start);
	end;
end;

function Move_Rom_Army_Intro_Start()
	for i = 1, #Roman_Land_SUnits do
		local current_sunit = Roman_Land_SUnits[i];
		current_sunit:move_to_position_offset(0, 100, false);
	end;
end;

function Teleport_Rom_Army_Battle_Start()
	for i = 1, #Roman_Land_SUnits do
		local current_sunit = Roman_Land_SUnits[i];
		current_sunit:teleport_to_start_location();
	end;
end;









function Show_Car_Army(value)
	for i = 1, #SUnits_Carthage do
		local current_sunit = SUnits_Carthage[i];
		current_sunit.uc:set_always_visible_to_all(value);
	end;
end;


