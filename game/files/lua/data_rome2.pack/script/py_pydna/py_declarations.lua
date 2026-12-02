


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

Alliance_Mac = Alliances:item(2); 
Army_Mac_01 = Alliance_Mac:armies():item(1);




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
SUnit_Rom_15 = script_unit:new(Army_Rom_01, "Rom_15");
SUnit_Rom_16 = script_unit:new(Army_Rom_01, "Rom_16");
SUnit_Rom_17 = script_unit:new(Army_Rom_01, "Rom_17");
SUnit_Rom_18 = script_unit:new(Army_Rom_01, "Rom_18");

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);

SUnits_Rom_All = {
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
	SUnit_Rom_18
};





















SUnit_Mac_01 = script_unit:new(Army_Mac_01, "Mac_01");
SUnit_Mac_02 = script_unit:new(Army_Mac_01, "Mac_02");
SUnit_Mac_03 = script_unit:new(Army_Mac_01, "Mac_03");
SUnit_Mac_04 = script_unit:new(Army_Mac_01, "Mac_04");
SUnit_Mac_05 = script_unit:new(Army_Mac_01, "Mac_05");
SUnit_Mac_06 = script_unit:new(Army_Mac_01, "Mac_06");
SUnit_Mac_07 = script_unit:new(Army_Mac_01, "Mac_07");
SUnit_Mac_08 = script_unit:new(Army_Mac_01, "Mac_08");
SUnit_Mac_09 = script_unit:new(Army_Mac_01, "Mac_09");
SUnit_Mac_10 = script_unit:new(Army_Mac_01, "Mac_10");
SUnit_Mac_11 = script_unit:new(Army_Mac_01, "Mac_11");
SUnit_Mac_12 = script_unit:new(Army_Mac_01, "Mac_12");
SUnit_Mac_13 = script_unit:new(Army_Mac_01, "Mac_13");
SUnit_Mac_14 = script_unit:new(Army_Mac_01, "Mac_14");
SUnit_Mac_15 = script_unit:new(Army_Mac_01, "Mac_15");
SUnit_Mac_16 = script_unit:new(Army_Mac_01, "Mac_16");
SUnit_Mac_17 = script_unit:new(Army_Mac_01, "Mac_17");
SUnit_Mac_18 = script_unit:new(Army_Mac_01, "Mac_18");
SUnit_Mac_19 = script_unit:new(Army_Mac_01, "Mac_19");
SUnit_Mac_20 = script_unit:new(Army_Mac_01, "Mac_20");
SUnit_Mac_21 = script_unit:new(Army_Mac_01, "Mac_21");
SUnit_Mac_22 = script_unit:new(Army_Mac_01, "Mac_22");
SUnit_Mac_23 = script_unit:new(Army_Mac_01, "Mac_23");
SUnit_Mac_24 = script_unit:new(Army_Mac_01, "Mac_24");
SUnit_Mac_25 = script_unit:new(Army_Mac_01, "Mac_25");
SUnit_Mac_26 = script_unit:new(Army_Mac_01, "Mac_26");
SUnit_Mac_27 = script_unit:new(Army_Mac_01, "Mac_27");
SUnit_Mac_28 = script_unit:new(Army_Mac_01, "Mac_28");
SUnit_Mac_29 = script_unit:new(Army_Mac_01, "Mac_29");
SUnit_Mac_30 = script_unit:new(Army_Mac_01, "Mac_30");
SUnit_Mac_31 = script_unit:new(Army_Mac_01, "Mac_31");
SUnit_Mac_32 = script_unit:new(Army_Mac_01, "Mac_32");

UC_Mac_01_All = unitcontroller_from_army(Army_Mac_01);
UC_Mac_01_All:take_control();

SUnits_Mac_All = {
	SUnit_Mac_01,
	SUnit_Mac_02,
	SUnit_Mac_03,
	SUnit_Mac_04,
	SUnit_Mac_05,
	SUnit_Mac_06,
	SUnit_Mac_07,
	SUnit_Mac_08,
	SUnit_Mac_09,
	SUnit_Mac_10,
	SUnit_Mac_11,
	SUnit_Mac_12,
	SUnit_Mac_13,
	SUnit_Mac_14,
	SUnit_Mac_15,
	SUnit_Mac_16,
	SUnit_Mac_17,
	SUnit_Mac_18,
	SUnit_Mac_19,
	SUnit_Mac_20,
	SUnit_Mac_21,
	SUnit_Mac_22,
	SUnit_Mac_23,
	SUnit_Mac_24,
	SUnit_Mac_25,
	SUnit_Mac_26,
	SUnit_Mac_27,
	SUnit_Mac_28,
	SUnit_Mac_29,
	SUnit_Mac_30,
	SUnit_Mac_31,
	SUnit_Mac_32
};


SUnits_Mac_Main = {
	SUnit_Mac_01,
	SUnit_Mac_02,
	SUnit_Mac_03,
	SUnit_Mac_04,
	SUnit_Mac_05,
	SUnit_Mac_06,
	SUnit_Mac_07,
	SUnit_Mac_08,
	SUnit_Mac_09,
	SUnit_Mac_10,
	SUnit_Mac_11,
	SUnit_Mac_12,
	SUnit_Mac_13,
	SUnit_Mac_14,
	SUnit_Mac_15,
	SUnit_Mac_16,
	SUnit_Mac_17,
	SUnit_Mac_18,
	SUnit_Mac_19,
	SUnit_Mac_20
};


SUnits_Mac_Cav_01 = {
	SUnit_Mac_21,
	SUnit_Mac_22,
	SUnit_Mac_23,
	SUnit_Mac_24,
	SUnit_Mac_25,
	SUnit_Mac_26
};


SUnits_Mac_Cav_02 = {
	SUnit_Mac_27,
	SUnit_Mac_28,
	SUnit_Mac_29,
	SUnit_Mac_30,
	SUnit_Mac_31,
	SUnit_Mac_32
};


SUnits_Mac_Cav_All = {
	SUnit_Mac_21,
	SUnit_Mac_22,
	SUnit_Mac_23,
	SUnit_Mac_24,
	SUnit_Mac_25,
	SUnit_Mac_26,
	SUnit_Mac_27,
	SUnit_Mac_28,
	SUnit_Mac_29,
	SUnit_Mac_30,
	SUnit_Mac_31,
	SUnit_Mac_32
};
