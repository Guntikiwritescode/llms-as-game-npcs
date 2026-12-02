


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
eh = event_handler:new(AddEventCallBack);
start_advice_tickbox_listener(eh);
Advice_Progress_Button = false;

--
-- Army Declarations
--

Alliances = bm:alliances();

Alliance_Rom = Alliances:item(1);
Army_Rom_01 = Alliance_Rom:armies():item(1);

Alliance_Sam = Alliances:item(2); 
Army_Sam_01 = Alliance_Sam:armies():item(1);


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

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);

Rom_Sunits = {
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
	SUnit_Rom_14
};

Rom_Main_Sunits = {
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

Rom_Static_Sunits = {
	SUnit_Rom_01,
	SUnit_Rom_02,
	SUnit_Rom_03,
	SUnit_Rom_04,
	SUnit_Rom_05,
	SUnit_Rom_06,
	SUnit_Rom_07,
	SUnit_Rom_08
};

Rom_Hidden_Cav_Sunits = {
	SUnit_Rom_11,
	SUnit_Rom_12,
	SUnit_Rom_13,
	SUnit_Rom_14
};











SUnit_Sam_01 = script_unit:new(Army_Sam_01, "Sam_01");
SUnit_Sam_02 = script_unit:new(Army_Sam_01, "Sam_02");
SUnit_Sam_03 = script_unit:new(Army_Sam_01, "Sam_03");
SUnit_Sam_04 = script_unit:new(Army_Sam_01, "Sam_04");
SUnit_Sam_05 = script_unit:new(Army_Sam_01, "Sam_05");
SUnit_Sam_06 = script_unit:new(Army_Sam_01, "Sam_06");
SUnit_Sam_07 = script_unit:new(Army_Sam_01, "Sam_07");
SUnit_Sam_08 = script_unit:new(Army_Sam_01, "Sam_08");
SUnit_Sam_09 = script_unit:new(Army_Sam_01, "Sam_09");
SUnit_Sam_10 = script_unit:new(Army_Sam_01, "Sam_10");
SUnit_Sam_11 = script_unit:new(Army_Sam_01, "Sam_11");
SUnit_Sam_12 = script_unit:new(Army_Sam_01, "Sam_12");
SUnit_Sam_13 = script_unit:new(Army_Sam_01, "Sam_13");
SUnit_Sam_14 = script_unit:new(Army_Sam_01, "Sam_14");
SUnit_Sam_15 = script_unit:new(Army_Sam_01, "Sam_15");
SUnit_Sam_16 = script_unit:new(Army_Sam_01, "Sam_16");

UC_Sam_01_All = unitcontroller_from_army(Army_Sam_01);
UC_Sam_01_All:take_control();



Sam_Sunits = {
	SUnit_Sam_01,
	SUnit_Sam_02,
	SUnit_Sam_03,
	SUnit_Sam_04,
	SUnit_Sam_05,
	SUnit_Sam_06,
	SUnit_Sam_07,
	SUnit_Sam_08,
	SUnit_Sam_09,
	SUnit_Sam_10,
	SUnit_Sam_11,
	SUnit_Sam_12,
	SUnit_Sam_13,
	SUnit_Sam_14,
	SUnit_Sam_15,
	SUnit_Sam_16
};

Sam_Main_Sunits = {
	SUnit_Sam_01,
	SUnit_Sam_02,
	SUnit_Sam_03,
	SUnit_Sam_04,
	SUnit_Sam_05,
	SUnit_Sam_06,
	SUnit_Sam_07,
	SUnit_Sam_08,
	SUnit_Sam_09,
	SUnit_Sam_10
};

Sam_Skirmisher_Sunits = {
	SUnit_Sam_11,
	SUnit_Sam_12,
	SUnit_Sam_13,
	SUnit_Sam_14,
	SUnit_Sam_15,
	SUnit_Sam_16
};

AI_Sam_Skirmishers = Alliance_Sam:create_ai_unit_planner();
AI_Sam_Main = Alliance_Sam:create_ai_unit_planner();


--
-- Buildings
--

-- Building_01 = get_building_near(bm, 0, 0);









--
-- Convex Areas
--


Area_Combat_Zone = convex_area:new(
	{
		v(-120, -740),
		v(-90, -60),
		v(200, 230),
		v(760, -100)
	}
);


Area_Cav_Visible_Zone = convex_area:new(
	{
		v(-160, -390),
		v(-80, -130),
		v(190, 170),
		v(340, 90)
	}
);


Area_Samnite_Skirmisher_Advance = convex_area:new(
	{
		v(370, -204),
		v(200, -375),
		v(240, -240)
	}
);



--
-- Start Positions for hidden Roman cavalry
--

SUnit_Rom_11.Pos_Start = v(-458.5, -57.1)
SUnit_Rom_11.Orient_Start = r_to_d(1.92)
SUnit_Rom_11.Width_Start = 19

SUnit_Rom_12.Pos_Start = v(-465.9, -76.7)
SUnit_Rom_12.Orient_Start = r_to_d(1.92)
SUnit_Rom_12.Width_Start = 17

SUnit_Rom_13.Pos_Start = v(-488, -46.3)
SUnit_Rom_13.Orient_Start = r_to_d(1.94)
SUnit_Rom_13.Width_Start = 17

SUnit_Rom_14.Pos_Start = v(-495.3, -64.9)
SUnit_Rom_14.Orient_Start = r_to_d(1.94)
SUnit_Rom_14.Width_Start = 17

function Hide_Rom_Cav()
	for i = 1, #Rom_Hidden_Cav_Sunits do
		local current_sunit = Rom_Hidden_Cav_Sunits[i];
		
		Hide_Units(current_sunit.uc);
	end;
end;





function Teleport_Rom_Cav_Into_Forest()
	for i = 1, #Rom_Hidden_Cav_Sunits do
		local current_sunit = Rom_Hidden_Cav_Sunits[i];
		
		current_sunit.uc:teleport_to_location(current_sunit.Pos_Start, current_sunit.Orient_Start, current_sunit.Width_Start);
	end;
end;


SUnit_Rom_11.Pos_Walkon = v(-434.7, -66)
SUnit_Rom_11.Orient_Walkon = r_to_d(1.93)
SUnit_Rom_11.Width_Walkon = 19

SUnit_Rom_12.Pos_Walkon = v(-442.1, -85.5)
SUnit_Rom_12.Orient_Walkon = r_to_d(1.93)
SUnit_Rom_12.Width_Walkon = 17

SUnit_Rom_13.Pos_Walkon = v(-464, -54.9)
SUnit_Rom_13.Orient_Walkon = r_to_d(1.95)
SUnit_Rom_13.Width_Walkon = 17

SUnit_Rom_14.Pos_Walkon = v(-471.5, -73.6)
SUnit_Rom_14.Orient_Walkon = r_to_d(1.95)
SUnit_Rom_14.Width_Walkon = 17


function Reveal_Rom_Cav()
	for i = 1, #Rom_Hidden_Cav_Sunits do
		local current_sunit = Rom_Hidden_Cav_Sunits[i];
		
		Show_Units(current_sunit.uc);
		
		current_sunit.uc:goto_location_angle_width(current_sunit.Pos_Walkon, current_sunit.Orient_Walkon, current_sunit.Width_Walkon);
		current_sunit.uc:release_control();
	end;
end;











-- Main army

SUnit_Sam_01.Pos_Advance = v(150.133,-244.049)
SUnit_Sam_01.Orient_Advance = r_to_d(-0.846662)
SUnit_Sam_01.Width_Advance = 17.8846

SUnit_Sam_02.Pos_Advance = v(163.203,-229.302)
SUnit_Sam_02.Orient_Advance = r_to_d(-0.851072)
SUnit_Sam_02.Width_Advance = 17.9539

SUnit_Sam_03.Pos_Advance = v(176.394,-214.576)
SUnit_Sam_03.Orient_Advance = r_to_d(-0.849346)
SUnit_Sam_03.Width_Advance = 17.9524

SUnit_Sam_04.Pos_Advance = v(189.561,-199.835)
SUnit_Sam_04.Orient_Advance = r_to_d(-0.848387)
SUnit_Sam_04.Width_Advance = 17.9007

SUnit_Sam_05.Pos_Advance = v(202.761,-185.469)
SUnit_Sam_05.Orient_Advance = r_to_d(-0.849729)
SUnit_Sam_05.Width_Advance = 17.0323

SUnit_Sam_06.Pos_Advance = v(215.385,-171.448)
SUnit_Sam_06.Orient_Advance = r_to_d(-0.851551)
SUnit_Sam_06.Width_Advance = 17.0099

SUnit_Sam_07.Pos_Advance = v(153.795,-268.283)
SUnit_Sam_07.Orient_Advance = r_to_d(-0.876574)
SUnit_Sam_07.Width_Advance = 29.1378

SUnit_Sam_08.Pos_Advance = v(236.891,-172.299)
SUnit_Sam_08.Orient_Advance = r_to_d(-0.852318)
SUnit_Sam_08.Width_Advance = 28.5418

SUnit_Sam_09.Pos_Advance = v(158.614,-214.55)
SUnit_Sam_09.Orient_Advance = r_to_d(-0.868041)
SUnit_Sam_09.Width_Advance = 40.8015

SUnit_Sam_10.Pos_Advance = v(186.535,-182.558)
SUnit_Sam_10.Orient_Advance = r_to_d(-0.868329)
SUnit_Sam_10.Width_Advance = 40.9989

-- Skirmishers

SUnit_Sam_11.Pos_Advance = v(230.161,-329.323)
SUnit_Sam_11.Orient_Advance = r_to_d(-0.8)
SUnit_Sam_11.Width_Advance = 27.7

SUnit_Sam_12.Pos_Advance = v(250.29,-308.725)
SUnit_Sam_12.Orient_Advance = r_to_d(-0.8)
SUnit_Sam_12.Width_Advance = 25.9

SUnit_Sam_13.Pos_Advance = v(269.784,-288.761)
SUnit_Sam_13.Orient_Advance = r_to_d(-0.8)
SUnit_Sam_13.Width_Advance = 25.9

SUnit_Sam_14.Pos_Advance = v(289.278,-268.798)
SUnit_Sam_14.Orient_Advance = r_to_d(-0.8)
SUnit_Sam_14.Width_Advance = 25.9

SUnit_Sam_15.Pos_Advance = v(308.762,-248.845)
SUnit_Sam_15.Orient_Advance = r_to_d(-0.8)
SUnit_Sam_15.Width_Advance = 25.9

SUnit_Sam_16.Pos_Advance = v(328.266,-228.891)
SUnit_Sam_16.Orient_Advance = r_to_d(-0.8)
SUnit_Sam_16.Width_Advance = 25.9



function Advance_Sam_Main_Army()
	for i = 1, #Sam_Main_Sunits do
		local current_sunit = Sam_Main_Sunits[i];
		
		current_sunit.uc:goto_location_angle_width(current_sunit.Pos_Advance, current_sunit.Orient_Advance, current_sunit.Width_Advance);
	end;
end;
