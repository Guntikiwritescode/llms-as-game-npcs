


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
SUnit_Egy_19 = script_unit:new(Army_Egy_01, "Egy_19");
SUnit_Egy_20 = script_unit:new(Army_Egy_01, "Egy_20");
SUnit_Egy_21 = script_unit:new(Army_Egy_01, "Egy_21");
SUnit_Egy_22 = script_unit:new(Army_Egy_01, "Egy_22");
SUnit_Egy_23 = script_unit:new(Army_Egy_01, "Egy_23");
SUnit_Egy_24 = script_unit:new(Army_Egy_01, "Egy_24");
SUnit_Egy_25 = script_unit:new(Army_Egy_01, "Egy_25");

UC_Egy_01_All = unitcontroller_from_army(Army_Egy_01);

Egyptian_Sunits = {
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
	SUnit_Egy_23,
	SUnit_Egy_24,
	SUnit_Egy_25
};


SUnit_Sel_01 = script_unit:new(Army_Sel_01, "Sel_01");
SUnit_Sel_02 = script_unit:new(Army_Sel_01, "Sel_02");
SUnit_Sel_03 = script_unit:new(Army_Sel_01, "Sel_03");
SUnit_Sel_04 = script_unit:new(Army_Sel_01, "Sel_04");
SUnit_Sel_05 = script_unit:new(Army_Sel_01, "Sel_05");
SUnit_Sel_06 = script_unit:new(Army_Sel_01, "Sel_06");
SUnit_Sel_07 = script_unit:new(Army_Sel_01, "Sel_07");
SUnit_Sel_08 = script_unit:new(Army_Sel_01, "Sel_08");
--SUnit_Sel_09 = script_unit:new(Army_Sel_01, "Sel_09");
--SUnit_Sel_10 = script_unit:new(Army_Sel_01, "Sel_10");
SUnit_Sel_11 = script_unit:new(Army_Sel_01, "Sel_11");
SUnit_Sel_12 = script_unit:new(Army_Sel_01, "Sel_12");
SUnit_Sel_13 = script_unit:new(Army_Sel_01, "Sel_13");
SUnit_Sel_14 = script_unit:new(Army_Sel_01, "Sel_14");
SUnit_Sel_15 = script_unit:new(Army_Sel_01, "Sel_15");
SUnit_Sel_16 = script_unit:new(Army_Sel_01, "Sel_16");
SUnit_Sel_17 = script_unit:new(Army_Sel_01, "Sel_17");
SUnit_Sel_18 = script_unit:new(Army_Sel_01, "Sel_18");
SUnit_Sel_19 = script_unit:new(Army_Sel_01, "Sel_19");
--SUnit_Sel_20 = script_unit:new(Army_Sel_01, "Sel_20");
SUnit_Sel_21 = script_unit:new(Army_Sel_01, "Sel_21");
SUnit_Sel_22 = script_unit:new(Army_Sel_01, "Sel_22");
SUnit_Sel_23 = script_unit:new(Army_Sel_01, "Sel_23");
SUnit_Sel_24 = script_unit:new(Army_Sel_01, "Sel_24");
SUnit_Sel_25 = script_unit:new(Army_Sel_01, "Sel_25");
--SUnit_Sel_26 = script_unit:new(Army_Sel_01, "Sel_26");

UC_Sel_01_All = unitcontroller_from_army(Army_Sel_01);
UC_Sel_01_All:take_control();

Seleucid_Sunits = {
	SUnit_Sel_01,
	SUnit_Sel_02,
	SUnit_Sel_03,
	SUnit_Sel_04,
	SUnit_Sel_05,
	SUnit_Sel_06,
	SUnit_Sel_07,
	SUnit_Sel_08,
	--SUnit_Sel_09,
	--SUnit_Sel_10,
	SUnit_Sel_11,
	SUnit_Sel_12,
	SUnit_Sel_13,
	SUnit_Sel_14,
	SUnit_Sel_15,
	SUnit_Sel_16,
	SUnit_Sel_17,
	SUnit_Sel_18,
	SUnit_Sel_19,
	--SUnit_Sel_20,
	SUnit_Sel_21,
	SUnit_Sel_22,
	SUnit_Sel_23,
	SUnit_Sel_24,
	SUnit_Sel_25,
	--SUnit_Sel_26
};







SUnit_Egy_01.POS_Intro_Start = v(-207.625,-426.028)
SUnit_Egy_01.Orient_Intro_Start = r_to_d(0.560095)
SUnit_Egy_01.Width_Intro_Start = 21.5896

SUnit_Egy_02.POS_Intro_Start = v(-273.346,-338.143)
SUnit_Egy_02.Orient_Intro_Start = r_to_d(0.604484)
SUnit_Egy_02.Width_Intro_Start = 31.6758

SUnit_Egy_03.POS_Intro_Start = v(-246.237,-356.108)
SUnit_Egy_03.Orient_Intro_Start = r_to_d(0.587131)
SUnit_Egy_03.Width_Intro_Start = 30.2753

SUnit_Egy_04.POS_Intro_Start = v(-220.042,-373.371)
SUnit_Egy_04.Orient_Intro_Start = r_to_d(0.581475)
SUnit_Egy_04.Width_Intro_Start = 31.0396

SUnit_Egy_05.POS_Intro_Start = v(-195.053,-390.715)
SUnit_Egy_05.Orient_Intro_Start = r_to_d(0.582146)
SUnit_Egy_05.Width_Intro_Start = 30.7219

SUnit_Egy_06.POS_Intro_Start = v(-169.122,-407.486)
SUnit_Egy_06.Orient_Intro_Start = r_to_d(0.594034)
SUnit_Egy_06.Width_Intro_Start = 30.1992

SUnit_Egy_07.POS_Intro_Start = v(-73.0689,-477.569)
SUnit_Egy_07.Orient_Intro_Start = r_to_d(0.598348)
SUnit_Egy_07.Width_Intro_Start = 33.8024

SUnit_Egy_08.POS_Intro_Start = v(-140.87,-423.807)
SUnit_Egy_08.Orient_Intro_Start = r_to_d(0.602471)
SUnit_Egy_08.Width_Intro_Start = 30.6936

SUnit_Egy_09.POS_Intro_Start = v(-204.118,-354.682)
SUnit_Egy_09.Orient_Intro_Start = r_to_d(0.588953)
SUnit_Egy_09.Width_Intro_Start = 36.1006

SUnit_Egy_10.POS_Intro_Start = v(-173.445,-375.033)
SUnit_Egy_10.Orient_Intro_Start = r_to_d(0.59087)
SUnit_Egy_10.Width_Intro_Start = 35.5783

SUnit_Egy_11.POS_Intro_Start = v(-142.717,-395.442)
SUnit_Egy_11.Orient_Intro_Start = r_to_d(0.582433)
SUnit_Egy_11.Width_Intro_Start = 35.5706

SUnit_Egy_12.POS_Intro_Start = v(-109.807,-450.931)
SUnit_Egy_12.Orient_Intro_Start = r_to_d(0.574092)
SUnit_Egy_12.Width_Intro_Start = 45.6439

SUnit_Egy_13.POS_Intro_Start = v(-206.734,-322.92)
SUnit_Egy_13.Orient_Intro_Start = r_to_d(0.589528)
SUnit_Egy_13.Width_Intro_Start = 20.6699

SUnit_Egy_14.POS_Intro_Start = v(-187.448,-335.673)
SUnit_Egy_14.Orient_Intro_Start = r_to_d(0.590295)
SUnit_Egy_14.Width_Intro_Start = 20.6246

SUnit_Egy_15.POS_Intro_Start = v(-168.989,-348.493)
SUnit_Egy_15.Orient_Intro_Start = r_to_d(0.593459)
SUnit_Egy_15.Width_Intro_Start = 19.7301

SUnit_Egy_16.POS_Intro_Start = v(-150.101,-359.674)
SUnit_Egy_16.Orient_Intro_Start = r_to_d(0.593363)
SUnit_Egy_16.Width_Intro_Start = 20.7723

SUnit_Egy_17.POS_Intro_Start = v(-113.573,-387.993)
SUnit_Egy_17.Orient_Intro_Start = r_to_d(0.585981)
SUnit_Egy_17.Width_Intro_Start = 21.0757

SUnit_Egy_18.POS_Intro_Start = v(-132.525,-374.752)
SUnit_Egy_18.Orient_Intro_Start = r_to_d(0.59413)
SUnit_Egy_18.Width_Intro_Start = 22.4669

SUnit_Egy_19.POS_Intro_Start = v(-230.401,-308.489)
SUnit_Egy_19.Orient_Intro_Start = r_to_d(0.58972)
SUnit_Egy_19.Width_Intro_Start = 22.9198

SUnit_Egy_20.POS_Intro_Start = v(-93.3685,-401.184)
SUnit_Egy_20.Orient_Intro_Start = r_to_d(0.587994)
SUnit_Egy_20.Width_Intro_Start = 19.6739

SUnit_Egy_21.POS_Intro_Start = v(-235.143,-335.959)
SUnit_Egy_21.Orient_Intro_Start = r_to_d(0.588282)
SUnit_Egy_21.Width_Intro_Start = 27.0431

SUnit_Egy_22.POS_Intro_Start = v(-110.754,-418.54)
SUnit_Egy_22.Orient_Intro_Start = r_to_d(0.592021)
SUnit_Egy_22.Width_Intro_Start = 30.7825

SUnit_Egy_23.POS_Intro_Start = v(-177.569,-318.678)
SUnit_Egy_23.Orient_Intro_Start = r_to_d(0.595856)
SUnit_Egy_23.Width_Intro_Start = 29.9193

SUnit_Egy_24.POS_Intro_Start = v(-124.47,-355.102)
SUnit_Egy_24.Orient_Intro_Start = r_to_d(0.586364)
SUnit_Egy_24.Width_Intro_Start = 30.4782

SUnit_Egy_25.POS_Intro_Start = v(-150.925,-335.42)
SUnit_Egy_25.Orient_Intro_Start = r_to_d(0.583967)
SUnit_Egy_25.Width_Intro_Start = 30.3396



function Teleport_Egy_Army_Intro_Start()
	for i = 1, #Egyptian_Sunits do
		local current_sunit = Egyptian_Sunits[i];
		current_sunit.uc:teleport_to_location(current_sunit.POS_Intro_Start, current_sunit.Orient_Intro_Start, current_sunit.Width_Intro_Start);
	end;
end;

function Move_Egy_Army_Intro_Start()
	for i = 1, #Egyptian_Sunits do
		local current_sunit = Egyptian_Sunits[i];
		current_sunit:goto_start_location();
	end;
end;

function Teleport_Egy_Army_Battle_Start()
	for i = 1, #Egyptian_Sunits do
		local current_sunit = Egyptian_Sunits[i];
		current_sunit:teleport_to_start_location();
	end;
end;







SUnit_Sel_01.POS_Intro_Start = v(312.104,346.19)
SUnit_Sel_01.Orient_Intro_Start = r_to_d(-2.51333)
SUnit_Sel_01.Width_Intro_Start = 18.8492

SUnit_Sel_02.POS_Intro_Start = v(157.461,442.721)
SUnit_Sel_02.Orient_Intro_Start = r_to_d(-2.51285)
SUnit_Sel_02.Width_Intro_Start = 35.5914

SUnit_Sel_03.POS_Intro_Start = v(127.624,464.307)
SUnit_Sel_03.Orient_Intro_Start = r_to_d(-2.51017)
SUnit_Sel_03.Width_Intro_Start = 35.4511

SUnit_Sel_04.POS_Intro_Start = v(466.817,217.711)
SUnit_Sel_04.Orient_Intro_Start = r_to_d(-2.50911)
SUnit_Sel_04.Width_Intro_Start = 35.6642

SUnit_Sel_05.POS_Intro_Start = v(406.908,261.086)
SUnit_Sel_05.Orient_Intro_Start = r_to_d(-2.51391)
SUnit_Sel_05.Width_Intro_Start = 35.3848

SUnit_Sel_06.POS_Intro_Start = v(436.986,239.269)
SUnit_Sel_06.Orient_Intro_Start = r_to_d(-2.51372)
SUnit_Sel_06.Width_Intro_Start = 35.5464

SUnit_Sel_07.POS_Intro_Start = v(187.515,420.825)
SUnit_Sel_07.Orient_Intro_Start = r_to_d(-2.50998)
SUnit_Sel_07.Width_Intro_Start = 35.6469

SUnit_Sel_08.POS_Intro_Start = v(210.678,399.153)
SUnit_Sel_08.Orient_Intro_Start = r_to_d(-2.51439)
SUnit_Sel_08.Width_Intro_Start = 17.7745

--SUnit_Sel_09.POS_Intro_Start = v(286.286,344.172)
--SUnit_Sel_09.Orient_Intro_Start = r_to_d(-2.51314)
--SUnit_Sel_09.Width_Intro_Start = 17.8012

--SUnit_Sel_10.POS_Intro_Start = v(226.701,387.482)
--SUnit_Sel_10.Orient_Intro_Start = r_to_d(-2.51247)
--SUnit_Sel_10.Width_Intro_Start = 17.8768

SUnit_Sel_11.POS_Intro_Start = v(362.953,287.809)
SUnit_Sel_11.Orient_Intro_Start = r_to_d(-2.51333)
SUnit_Sel_11.Width_Intro_Start = 19.7944

SUnit_Sel_12.POS_Intro_Start = v(302.568,332.344)
SUnit_Sel_12.Orient_Intro_Start = r_to_d(-2.51467)
SUnit_Sel_12.Width_Intro_Start = 17.8849

SUnit_Sel_13.POS_Intro_Start = v(380.008,276.599)
SUnit_Sel_13.Orient_Intro_Start = r_to_d(-2.51218)
SUnit_Sel_13.Width_Intro_Start = 16.8316

SUnit_Sel_14.POS_Intro_Start = v(242.645,376.511)
SUnit_Sel_14.Orient_Intro_Start = r_to_d(-2.51381)
SUnit_Sel_14.Width_Intro_Start = 16.7957

SUnit_Sel_15.POS_Intro_Start = v(318.73,321.19)
SUnit_Sel_15.Orient_Intro_Start = r_to_d(-2.5141)
SUnit_Sel_15.Width_Intro_Start = 16.7685

SUnit_Sel_16.POS_Intro_Start = v(302.608,252.437)
SUnit_Sel_16.Orient_Intro_Start = r_to_d(-2.51918)
SUnit_Sel_16.Width_Intro_Start = 30.1926

SUnit_Sel_17.POS_Intro_Start = v(225.894,308.067)
SUnit_Sel_17.Orient_Intro_Start = r_to_d(-2.58505)
SUnit_Sel_17.Width_Intro_Start = 28.3386

SUnit_Sel_18.POS_Intro_Start = v(419.138,214.718)
SUnit_Sel_18.Orient_Intro_Start = r_to_d(-2.52858)
SUnit_Sel_18.Width_Intro_Start = 21.6786

SUnit_Sel_19.POS_Intro_Start = v(128.503,421.755)
SUnit_Sel_19.Orient_Intro_Start = r_to_d(-2.50624)
SUnit_Sel_19.Width_Intro_Start = 30.5348

--SUnit_Sel_20.POS_Intro_Start = v(152.813,408.36)
--SUnit_Sel_20.Orient_Intro_Start = r_to_d(-2.53241)
--SUnit_Sel_20.Width_Intro_Start = 21.5826

SUnit_Sel_21.POS_Intro_Start = v(395.906,229.863)
SUnit_Sel_21.Orient_Intro_Start = r_to_d(-2.50048)
SUnit_Sel_21.Width_Intro_Start = 25.1529

SUnit_Sel_22.POS_Intro_Start = v(175.925,390.423)
SUnit_Sel_22.Orient_Intro_Start = r_to_d(-2.48956)
SUnit_Sel_22.Width_Intro_Start = 29.0498

SUnit_Sel_23.POS_Intro_Start = v(369.911,248.17)
SUnit_Sel_23.Orient_Intro_Start = r_to_d(-2.52388)
SUnit_Sel_23.Width_Intro_Start = 27.1903

SUnit_Sel_24.POS_Intro_Start = v(339.237,303.103)
SUnit_Sel_24.Orient_Intro_Start = r_to_d(-2.42273)
SUnit_Sel_24.Width_Intro_Start = 27.8222

SUnit_Sel_25.POS_Intro_Start = v(264.281,358.963)
SUnit_Sel_25.Orient_Intro_Start = r_to_d(-2.46348)
SUnit_Sel_25.Width_Intro_Start = 25.7684

--SUnit_Sel_26.POS_Intro_Start = v(288.494,313.885)
--SUnit_Sel_26.Orient_Intro_Start = r_to_d(-2.46271)
--SUnit_Sel_26.Width_Intro_Start = 23.7773


function Teleport_Sel_Army_Intro_Start()
	for i = 1, #Seleucid_Sunits do
		local current_sunit = Seleucid_Sunits[i];
		current_sunit.uc:teleport_to_location(current_sunit.POS_Intro_Start, current_sunit.Orient_Intro_Start, current_sunit.Width_Intro_Start);
	end;
end;


function Move_Sel_Army_Intro_Start()
	for i = 1, #Seleucid_Sunits do
		local current_sunit = Seleucid_Sunits[i];
		current_sunit:goto_start_location();
	end;
end;

	
function Teleport_Sel_Army_Battle_Start()
	for i = 1, #Seleucid_Sunits do
		local current_sunit = Seleucid_Sunits[i];
		current_sunit:teleport_to_start_location();
	end;
end;


function Show_Sel_Army(value)
	for i = 1, #Seleucid_Sunits do
		local current_sunit = Seleucid_Sunits[i];
		current_sunit.uc:set_always_visible_to_all(value);
	end;
end;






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

--PM_Sel_01 = patrol_manager:new("Sel_01", SUnit_Sel_01, Alliance_Rom:armies(), 100);
--PM_Sel_01:add_waypoint(v(120, 70), false, 5000);


