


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

Alliance_Egy = Alliances:item(1);
Army_Egy_01 = Alliance_Egy:armies():item(1);

Alliance_Sel = Alliances:item(2); 
Army_Sel_01 = Alliance_Sel:armies():item(1);




--
-- Script Unit Declarations
--

SUnit_Egy_01 = script_unit:new(Army_Egy_01, "Egy_01");
SUnit_Egy_02 = script_unit:new(Army_Egy_01, "Egy_02");
SUnit_Egy_03 = script_unit:new(Army_Egy_01, "Egy_03");
SUnit_Egy_04 = script_unit:new(Army_Egy_01, "Egy_04");

UC_Egy_01_All = unitcontroller_from_army(Army_Egy_01);


SUnit_Sel_01 = script_unit:new(Army_Sel_01, "Sel_01");
SUnit_Sel_02 = script_unit:new(Army_Sel_01, "Sel_02");
SUnit_Sel_03 = script_unit:new(Army_Sel_01, "Sel_03");
SUnit_Sel_04 = script_unit:new(Army_Sel_01, "Sel_04");

UC_Sel_01_All = unitcontroller_from_army(Army_Sel_01);
UC_Sel_01_All:take_control();




