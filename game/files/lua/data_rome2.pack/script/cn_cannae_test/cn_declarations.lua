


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

Alliance_Car = Alliances:item(1);
Army_Car_01 = Alliance_Car:armies():item(1);

Alliance_Rom = Alliances:item(2); 
Army_Rom_01 = Alliance_Rom:armies():item(1);




--
-- Carthage Units
--

SUnit_Car_01 = script_unit:new(Army_Car_01, "Car_01");
SUnit_Car_02 = script_unit:new(Army_Car_01, "Car_02");
SUnit_Car_03 = script_unit:new(Army_Car_01, "Car_03");
SUnit_Car_04 = script_unit:new(Army_Car_01, "Car_04");
SUnit_Car_05 = script_unit:new(Army_Car_01, "Car_05");
SUnit_Car_06 = script_unit:new(Army_Car_01, "Car_06");
SUnit_Car_07 = script_unit:new(Army_Car_01, "Car_07");
SUnit_Car_08 = script_unit:new(Army_Car_01, "Car_08");
SUnit_Car_09 = script_unit:new(Army_Car_01, "Car_09");
SUnit_Car_10 = script_unit:new(Army_Car_01, "Car_10");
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

UC_Car_01_All = unitcontroller_from_army(Army_Car_01);

Car_Sunits = {
	SUnit_Car_01,
	SUnit_Car_02,
	SUnit_Car_03,
	SUnit_Car_04,
	SUnit_Car_05,
	SUnit_Car_06,
	SUnit_Car_07,
	SUnit_Car_08,
	SUnit_Car_09,
	SUnit_Car_10,
	SUnit_Car_11,
	SUnit_Car_12,
	SUnit_Car_13,
	SUnit_Car_14,
	SUnit_Car_15,
	SUnit_Car_16,
	SUnit_Car_17,
	SUnit_Car_18,
	SUnit_Car_19,
	SUnit_Car_20,
	SUnit_Car_21,
	SUnit_Car_22,
	SUnit_Car_23
};

Car_Main_Sunits = {
	SUnit_Car_01,
	SUnit_Car_02,
	SUnit_Car_03,
	SUnit_Car_04,
	SUnit_Car_05,
	SUnit_Car_06,
	SUnit_Car_07,
	SUnit_Car_08,
	SUnit_Car_09,
	SUnit_Car_10,
	SUnit_Car_11,
	SUnit_Car_12,
	SUnit_Car_13,
	SUnit_Car_14,
	SUnit_Car_15,
	SUnit_Car_16,
	SUnit_Car_17
};

SUnit_Car_01.POS_Intro_Start = v(605.985,228.83)
SUnit_Car_01.Orient_Intro_Start = r_to_d(-2.06809)
SUnit_Car_01.Width_Intro_Start = 26.4701

SUnit_Car_02.POS_Intro_Start = v(588.899,176.694)
SUnit_Car_02.Orient_Intro_Start = r_to_d(-2.02227)
SUnit_Car_02.Width_Intro_Start = 19.1032

SUnit_Car_03.POS_Intro_Start = v(580.64,195.124)
SUnit_Car_03.Orient_Intro_Start = r_to_d(-2.02735)
SUnit_Car_03.Width_Intro_Start = 18.0139

SUnit_Car_04.POS_Intro_Start = v(643.792,116.956)
SUnit_Car_04.Orient_Intro_Start = r_to_d(-2.0168)
SUnit_Car_04.Width_Intro_Start = 17.9496

SUnit_Car_05.POS_Intro_Start = v(576.131,257.99)
SUnit_Car_05.Orient_Intro_Start = r_to_d(-2.02802)
SUnit_Car_05.Width_Intro_Start = 16.7091

SUnit_Car_06.POS_Intro_Start = v(633.74,134.05)
SUnit_Car_06.Orient_Intro_Start = r_to_d(-2.02399)
SUnit_Car_06.Width_Intro_Start = 17.9283

SUnit_Car_07.POS_Intro_Start = v(566.536,274.068)
SUnit_Car_07.Orient_Intro_Start = r_to_d(-2.02351)
SUnit_Car_07.Width_Intro_Start = 16.9286

SUnit_Car_08.POS_Intro_Start = v(625.816,151.661)
SUnit_Car_08.Orient_Intro_Start = r_to_d(-2.02131)
SUnit_Car_08.Width_Intro_Start = 16.9324

SUnit_Car_09.POS_Intro_Start = v(570.57,212.125)
SUnit_Car_09.Orient_Intro_Start = r_to_d(-2.02255)
SUnit_Car_09.Width_Intro_Start = 17.9308

SUnit_Car_10.POS_Intro_Start = v(561.965,229.934)
SUnit_Car_10.Orient_Intro_Start = r_to_d(-2.02409)
SUnit_Car_10.Width_Intro_Start = 17.8992

SUnit_Car_11.POS_Intro_Start = v(558.551,290.542)
SUnit_Car_11.Orient_Intro_Start = r_to_d(-2.02466)
SUnit_Car_11.Width_Intro_Start = 15.9169

SUnit_Car_12.POS_Intro_Start = v(617.636,168.555)
SUnit_Car_12.Orient_Intro_Start = r_to_d(-2.0215)
SUnit_Car_12.Width_Intro_Start = 16.9643

SUnit_Car_13.POS_Intro_Start = v(550.826,306.533)
SUnit_Car_13.Orient_Intro_Start = r_to_d(-2.02265)
SUnit_Car_13.Width_Intro_Start = 15.9465

SUnit_Car_14.POS_Intro_Start = v(584.333,138.778)
SUnit_Car_14.Orient_Intro_Start = r_to_d(-2.0262)
SUnit_Car_14.Width_Intro_Start = 37.8638

SUnit_Car_15.POS_Intro_Start = v(567,174.613)
SUnit_Car_15.Orient_Intro_Start = r_to_d(-2.02351)
SUnit_Car_15.Width_Intro_Start = 37.7518

SUnit_Car_16.POS_Intro_Start = v(549.547,210.198)
SUnit_Car_16.Orient_Intro_Start = r_to_d(-2.0215)
SUnit_Car_16.Width_Intro_Start = 37.5443

SUnit_Car_17.POS_Intro_Start = v(532.33,245.875)
SUnit_Car_17.Orient_Intro_Start = r_to_d(-2.02131)
SUnit_Car_17.Width_Intro_Start = 37.6166

SUnit_Car_18.POS_Intro_Start = v(692.537,12.4774)
SUnit_Car_18.Orient_Intro_Start = r_to_d(-1.9982)
SUnit_Car_18.Width_Intro_Start = 30.1044

SUnit_Car_19.POS_Intro_Start = v(524.413,370.533)
SUnit_Car_19.Orient_Intro_Start = r_to_d(-1.95956)
SUnit_Car_19.Width_Intro_Start = 30.3137

SUnit_Car_20.POS_Intro_Start = v(680.153,40.6651)
SUnit_Car_20.Orient_Intro_Start = r_to_d(-1.99044)
SUnit_Car_20.Width_Intro_Start = 30.5577

SUnit_Car_21.POS_Intro_Start = v(512.297,398.781)
SUnit_Car_21.Orient_Intro_Start = r_to_d(-1.96215)
SUnit_Car_21.Width_Intro_Start = 29.6536

SUnit_Car_22.POS_Intro_Start = v(670.258,70.3248)
SUnit_Car_22.Orient_Intro_Start = r_to_d(-1.94029)
SUnit_Car_22.Width_Intro_Start = 31.3345

SUnit_Car_23.POS_Intro_Start = v(542.015,345.668)
SUnit_Car_23.Orient_Intro_Start = r_to_d(-1.95324)
SUnit_Car_23.Width_Intro_Start = 27.8987


function Teleport_Car_Army_Intro_Start()
	for i = 1, #Car_Sunits do
		local current_sunit = Car_Sunits[i];
		current_sunit.uc:teleport_to_location(current_sunit.POS_Intro_Start, current_sunit.Orient_Intro_Start, current_sunit.Width_Intro_Start);
	end;
end;

function Move_Car_Army_Intro_Start()
	for i = 1, #Car_Sunits do
		local current_sunit = Car_Sunits[i];
		current_sunit:goto_start_location();
	end;
end;

function Teleport_Car_Army_Battle_Start()
	for i = 1, #Car_Sunits do
		local current_sunit = Car_Sunits[i];
		current_sunit:teleport_to_start_location();
	end;
	bm:out("Teleporting Carthage army to start pos...");
end;


--
-- Roman Units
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
SUnit_Rom_19 = script_unit:new(Army_Rom_01, "Rom_19");
SUnit_Rom_20 = script_unit:new(Army_Rom_01, "Rom_20");
SUnit_Rom_21 = script_unit:new(Army_Rom_01, "Rom_21");
SUnit_Rom_22 = script_unit:new(Army_Rom_01, "Rom_22");
SUnit_Rom_23 = script_unit:new(Army_Rom_01, "Rom_23");
SUnit_Rom_24 = script_unit:new(Army_Rom_01, "Rom_24");
SUnit_Rom_25 = script_unit:new(Army_Rom_01, "Rom_25");
SUnit_Rom_26 = script_unit:new(Army_Rom_01, "Rom_26");

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);
UC_Rom_01_All:take_control();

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

Rom_Sunits_Inf = {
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
	SUnit_Rom_21
};

UC_Rom_Main = Army_Rom_01:create_unit_controller();
UC_Rom_Main_Attack = Army_Rom_01:create_unit_controller();

UC_Rom_Main:add_group(
	SUnit_Rom_01.unit,
	SUnit_Rom_02.unit,
	SUnit_Rom_03.unit,
	SUnit_Rom_04.unit,
	SUnit_Rom_05.unit,
	SUnit_Rom_06.unit,
	SUnit_Rom_07.unit,
	SUnit_Rom_08.unit,
	SUnit_Rom_09.unit,
	SUnit_Rom_10.unit,
	SUnit_Rom_11.unit,
	SUnit_Rom_12.unit,
	SUnit_Rom_13.unit,
	SUnit_Rom_14.unit,
	SUnit_Rom_15.unit,
	SUnit_Rom_16.unit,
	SUnit_Rom_17.unit,
	SUnit_Rom_18.unit,
	SUnit_Rom_19.unit,
	SUnit_Rom_20.unit,
	SUnit_Rom_21.unit
);

-- Left cav (river)
Rom_SUnits_Cav_One = {
	SUnit_Rom_22,
	SUnit_Rom_23,
	SUnit_Rom_24
}

-- Right cav
Rom_SUnits_Cav_Two = {
	SUnit_Rom_25,
	SUnit_Rom_26
}

SUnit_Rom_01.POS_Intro_Start = v(-186.226,-131.0656)
SUnit_Rom_01.Orient_Intro_Start = r_to_d(1.16554)
SUnit_Rom_01.Width_Intro_Start = 26.4452

SUnit_Rom_02.POS_Intro_Start = v(-155.033,-27.0768)
SUnit_Rom_02.Orient_Intro_Start = r_to_d(1.14071)
SUnit_Rom_02.Width_Intro_Start = 15.9699

SUnit_Rom_03.POS_Intro_Start = v(-128.436,-35.4733)
SUnit_Rom_03.Orient_Intro_Start = r_to_d(1.13764)
SUnit_Rom_03.Width_Intro_Start = 15.9558

SUnit_Rom_04.POS_Intro_Start = v(-147.225,-44.1562)
SUnit_Rom_04.Orient_Intro_Start = r_to_d(1.14051)
SUnit_Rom_04.Width_Intro_Start = 15.9003

SUnit_Rom_05.POS_Intro_Start = v(-120.957,-51.6524)
SUnit_Rom_05.Orient_Intro_Start = r_to_d(1.14234)
SUnit_Rom_05.Width_Intro_Start = 15.921

SUnit_Rom_06.POS_Intro_Start = v(-139.75,-60.3168)
SUnit_Rom_06.Orient_Intro_Start = r_to_d(1.13917)
SUnit_Rom_06.Width_Intro_Start = 15.9235

SUnit_Rom_07.POS_Intro_Start = v(-113.497,-67.8258)
SUnit_Rom_07.Orient_Intro_Start = r_to_d(1.13965)
SUnit_Rom_07.Width_Intro_Start = 15.88

SUnit_Rom_08.POS_Intro_Start = v(-132.3,-76.4948)
SUnit_Rom_08.Orient_Intro_Start = r_to_d(1.13936)
SUnit_Rom_08.Width_Intro_Start = 15.9283

SUnit_Rom_09.POS_Intro_Start = v(-106.019,-83.9719)
SUnit_Rom_09.Orient_Intro_Start = r_to_d(1.14272)
SUnit_Rom_09.Width_Intro_Start = 15.9639

SUnit_Rom_10.POS_Intro_Start = v(-124.83,-92.6486)
SUnit_Rom_10.Orient_Intro_Start = r_to_d(1.13946)
SUnit_Rom_10.Width_Intro_Start = 15.9306

SUnit_Rom_11.POS_Intro_Start = v(-98.5854,-100.148)
SUnit_Rom_11.Orient_Intro_Start = r_to_d(1.14004)
SUnit_Rom_11.Width_Intro_Start = 15.9239

SUnit_Rom_12.POS_Intro_Start = v(-117.368,-108.836)
SUnit_Rom_12.Orient_Intro_Start = r_to_d(1.1408)
SUnit_Rom_12.Width_Intro_Start = 15.8984

SUnit_Rom_13.POS_Intro_Start = v(-91.1169,-116.311)
SUnit_Rom_13.Orient_Intro_Start = r_to_d(1.14282)
SUnit_Rom_13.Width_Intro_Start = 15.9466

SUnit_Rom_14.POS_Intro_Start = v(-109.927,-124.97)
SUnit_Rom_14.Orient_Intro_Start = r_to_d(1.13917)
SUnit_Rom_14.Width_Intro_Start = 15.914

SUnit_Rom_15.POS_Intro_Start = v(-83.6651,-132.471)
SUnit_Rom_15.Orient_Intro_Start = r_to_d(1.14282)
SUnit_Rom_15.Width_Intro_Start = 15.876

SUnit_Rom_16.POS_Intro_Start = v(-102.46,-141.141)
SUnit_Rom_16.Orient_Intro_Start = r_to_d(1.13984)
SUnit_Rom_16.Width_Intro_Start = 15.9467

SUnit_Rom_17.POS_Intro_Start = v(-76.2021,-148.63)
SUnit_Rom_17.Orient_Intro_Start = r_to_d(1.13908)
SUnit_Rom_17.Width_Intro_Start = 15.9365

SUnit_Rom_18.POS_Intro_Start = v(-94.9844,-157.302)
SUnit_Rom_18.Orient_Intro_Start = r_to_d(1.13793)
SUnit_Rom_18.Width_Intro_Start = 15.9275

SUnit_Rom_19.POS_Intro_Start = v(-68.7634,-164.789)
SUnit_Rom_19.Orient_Intro_Start = r_to_d(1.14157)
SUnit_Rom_19.Width_Intro_Start = 15.9098

SUnit_Rom_20.POS_Intro_Start = v(-87.5743,-173.464)
SUnit_Rom_20.Orient_Intro_Start = r_to_d(1.13869)
SUnit_Rom_20.Width_Intro_Start = 15.9167

SUnit_Rom_21.POS_Intro_Start = v(-135.873,-19.3183)
SUnit_Rom_21.Orient_Intro_Start = r_to_d(1.14147)
SUnit_Rom_21.Width_Intro_Start = 15.9226

SUnit_Rom_22.POS_Intro_Start = v(-68.3674,-203.72)
SUnit_Rom_22.Orient_Intro_Start = r_to_d(1.19459)
SUnit_Rom_22.Width_Intro_Start = 28.3889

SUnit_Rom_23.POS_Intro_Start = v(-57.2867,-230.505)
SUnit_Rom_23.Orient_Intro_Start = r_to_d(1.19075)
SUnit_Rom_23.Width_Intro_Start = 28.5612

SUnit_Rom_24.POS_Intro_Start = v(-46.2048,-257.671)
SUnit_Rom_24.Orient_Intro_Start = r_to_d(1.18193)
SUnit_Rom_24.Width_Intro_Start = 28.5259

SUnit_Rom_25.POS_Intro_Start = v(-175.461,46.2357)
SUnit_Rom_25.Orient_Intro_Start = r_to_d(1.18836)
SUnit_Rom_25.Width_Intro_Start = 28.3796

SUnit_Rom_26.POS_Intro_Start = v(-164.378,19.3704)
SUnit_Rom_26.Orient_Intro_Start = r_to_d(1.18347)
SUnit_Rom_26.Width_Intro_Start = 28.3877


function Teleport_Rom_Army_Intro_Start()
	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		current_sunit.uc:teleport_to_location(current_sunit.POS_Intro_Start, current_sunit.Orient_Intro_Start, current_sunit.Width_Intro_Start);
	end;
end;

function Move_Rom_Army_Intro_Start()
	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		current_sunit:goto_start_location();
	end;
end;

function Teleport_Rom_Army_Battle_Start()
	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		current_sunit:teleport_to_start_location();
	end;
	bm:out("Teleporting Roman army to start pos...");
end;