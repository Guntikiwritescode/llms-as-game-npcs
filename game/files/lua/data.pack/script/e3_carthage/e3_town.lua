
SUnit_Rom_Dock_St_01 = SUnit_Rom_Main_05;
SUnit_Rom_Dock_St_02 = SUnit_Rom_Main_13;
SUnit_Rom_Dock_St_03 = SUnit_Rom_Main_06;
SUnit_Rom_Dock_St_04 = SUnit_Rom_Main_09;
SUnit_Rom_Dock_St_05 = SUnit_Rom_Main_07;
SUnit_Rom_Dock_St_06 = SUnit_Rom_Main_08;
SUnit_Rom_Dock_St_07 = SUnit_Rom_Main_12;
SUnit_Rom_Dock_St_Arch_01 = SUnit_Rom_Beach_01;

Rom_Dock_St = {
	SUnit_Rom_Dock_St_01,
	SUnit_Rom_Dock_St_02,
	SUnit_Rom_Dock_St_03,
	SUnit_Rom_Dock_St_04,
	SUnit_Rom_Dock_St_05,
	SUnit_Rom_Dock_St_06,
	SUnit_Rom_Dock_St_07,
	SUnit_Rom_Dock_St_Arch_01
};

Car_Dock_St = {
	SUnit_Car_Dock_01,
	SUnit_Car_Dock_02,
	SUnit_Car_Dock_03,
	SUnit_Car_Dock_04,
	SUnit_Car_Dock_05,
	SUnit_Car_Dock_06
};

SUnit_Rom_Mid_St_01 = SUnit_Rom_Main_01;
SUnit_Rom_Mid_St_02 = SUnit_Rom_Main_04;
SUnit_Rom_Mid_St_03 = SUnit_Rom_Beach_04;
SUnit_Rom_Mid_St_04 = SUnit_Rom_Main_11;
SUnit_Rom_Mid_St_Arch_01 = SUnit_Rom_Beach_02;

Rom_Mid_St = {
	SUnit_Rom_Mid_St_01,
	SUnit_Rom_Mid_St_02,
	SUnit_Rom_Mid_St_03,
	SUnit_Rom_Mid_St_04,
	SUnit_Rom_Mid_St_Arch_01
};

Car_Mid_St = {
	SUnit_Car_Mid_01,
	SUnit_Car_Mid_02,
	SUnit_Car_Mid_03,
	SUnit_Car_Mid_04
};

SUnit_Rom_Main_St_01 = SUnit_Rom_Main_03;
SUnit_Rom_Main_St_02 = SUnit_Rom_Main_02;
SUnit_Rom_Main_St_03 = SUnit_Rom_Main_14;
SUnit_Rom_Main_St_04 = SUnit_Rom_Main_15;
SUnit_Rom_Main_St_05 = SUnit_Rom_Main_10;
SUnit_Rom_Main_St_Arch_01 = SUnit_Rom_Beach_05;

Rom_Main_St = {
	SUnit_Rom_Main_St_01,
	SUnit_Rom_Main_St_02,
	SUnit_Rom_Main_St_03,
	SUnit_Rom_Main_St_04,
	SUnit_Rom_Main_St_05,
	SUnit_Rom_Main_St_Arch_01
};

Car_Main_St = {
	SUnit_Car_Main_01,
	SUnit_Car_Main_02,
	SUnit_Car_Main_03,
	SUnit_Car_Main_04,
	SUnit_Car_Main_05
};

SUnit_Rom_Back_St_01 = SUnit_Rom_West_13;
SUnit_Rom_Back_St_02 = SUnit_Rom_West_14;
SUnit_Rom_Back_St_03 = SUnit_Rom_West_15;
SUnit_Rom_Back_St_04 = SUnit_Rom_West_16;


--Carth ranged move close to wall inside settlement
function Ranged_Move_Near_Wall()
	Main_St_Ranged_Move_Near_Wall();
	Mid_St_Ranged_Move_Near_Wall();
end;

--
-- E3 Town - controls town assault phase
--

function Start_Town_Entry()
	bm:out("Starting Town Entry");
	
	Start_Back_St_Attack();
	
	Limit_Roman_Casualties_Town();
	
	-- Set the Carthaginian artillery to fire at will
	Stop_Art_Cluster(SUnit_Car_Art_01.name);
	Stop_Art_Cluster(SUnit_Car_Art_02.name);
	Stop_Art_Cluster(SUnit_Car_Art_03.name);
	Stop_Art_Cluster(SUnit_Car_Art_04.name);
	Stop_Art_Cluster("SUnit_Car_Art_05");
	SUnit_Car_Art_01.uc:fire_at_will(true);
	SUnit_Car_Art_02.uc:fire_at_will(true);
	SUnit_Car_Art_03.uc:fire_at_will(true);
	SUnit_Car_Art_04.uc:fire_at_will(true);
	
	bm:callback(function() Start_Main_St_First_Intercept() end, 10000);
	bm:callback(function() Start_Mid_St_First_Intercept() end, 12000);
end;



--
-- BOATS IN HARBOUR
--

Pos_Rom_Harbour_01_In_Harbour = v(142.14, -129.39)
Orient_Rom_Harbour_01_In_Harbour = r_to_d(-0.93)
Width_Rom_Harbour_01_In_Harbour = 27

function Send_Boats_Into_Harbour()
	bm:out("Send_Boats_Into_Harbour() called");

	SUnit_Rom_Harbour_01.uc:loose_formation(false);
	SUnit_Rom_Harbour_01.uc:goto_location_angle_width(Pos_Rom_Harbour_01_In_Harbour, Orient_Rom_Harbour_01_In_Harbour, Width_Rom_Harbour_01_In_Harbour);
end;




--
-- BACK STREET
--


function Start_Back_St_Attack()
	PM_Rom_Back_St_01:start();
	bm:callback(function() PM_Rom_Back_St_02:start() end, 500);
	bm:callback(function() PM_Rom_Back_St_03:start() end, 1000);
	bm:callback(function() PM_Rom_Back_St_04:start() end, 1500);
end;

--
-- MAIN STREET
--

function Refresh_Main_Street_Combatants()
	refresh_sunits(Rom_Main_St);
	refresh_sunits(Car_Main_St);
end;



Pos_Car_Main_04_Near_Wall = v(-230.15,-96.85)
Orient_Car_Main_04_Near_Wall = r_to_d(-3.08)
Width_Car_Main_04_Near_Wall = 26.89

Pos_Car_Main_05_Near_Wall = v(-234,-88.25)
Orient_Car_Main_05_Near_Wall = r_to_d(3.14)
Width_Car_Main_05_Near_Wall = 21.1

function Main_St_Ranged_Move_Near_Wall()
	SUnit_Car_Main_04.uc:fire_at_will(false);
	SUnit_Car_Main_05.uc:fire_at_will(false);
	
	SUnit_Car_Main_04.uc:morale_behavior_fearless();
	SUnit_Car_Main_05.uc:morale_behavior_fearless();
	
	SUnit_Car_Main_04.uc:goto_location_angle_width(Pos_Car_Main_04_Near_Wall, Orient_Car_Main_04_Near_Wall, Width_Car_Main_04_Near_Wall, true);
	SUnit_Car_Main_05.uc:goto_location_angle_width(Pos_Car_Main_05_Near_Wall, Orient_Car_Main_05_Near_Wall, Width_Car_Main_05_Near_Wall, true);
end;


Pos_Car_Main_01_First_Intercept = v(-234,-76)
Orient_Car_Main_01_First_Intercept = r_to_d(3.11619)
Width_Car_Main_01_First_Intercept = 20

Pos_Car_Main_02_First_Intercept = v(-229,-52)
Orient_Car_Main_02_First_Intercept = r_to_d(-3.00881)
Width_Car_Main_02_First_Intercept = 31.1498

Pos_Rom_Main_St_05_First_Blockade = v(-235.4,-111.6)
Orient_Rom_Main_St_05_First_Blockade = 0
Width_Rom_Main_St_05_First_Blockade = 37.07

function Start_Main_St_First_Intercept()

	bm:out("Start_Main_St_First_Intercept() called");
	
	Refresh_Main_Street_Combatants();
	
	-- first Car Melee responder
	bm:callback(function() SUnit_Car_Main_01.uc:goto_location_angle_width(Pos_Car_Main_01_First_Intercept, Orient_Car_Main_01_First_Intercept, Width_Car_Main_01_First_Intercept, true) end, 5000);
	kill_on_rout(bm, SUnit_Car_Main_01);
	
	-- Car ranged pull back from gate (initial)
	SUnit_Car_Main_04.uc:goto_location_angle_width(v(-234.33,-68.18), r_to_d(3.13), 19.4, true);
	
	-- Further Car ranged pull back
	bm:watch(
		function() 
			return is_close_to_position(Units_Rom_01, SUnit_Car_Main_05.unit:position(), 55)
		end,
		0,
		function()
			SUnit_Car_Main_05.uc:goto_location_angle_width(v(-225.88,37.06), r_to_d(3.14), 37, true);
			bm:callback(function() SUnit_Car_Main_04.uc:goto_location_angle_width(v(-232.229,-40.009), r_to_d(3.09222), 25.5141, true) end, 1500);
		end
	);
	
	-- first Roman attacker
	SUnit_Rom_Main_St_01.uc:goto_location_angle_width(v(-230, -43), 0, 25);
	bm:callback(
		function()
			Move_To_Attack(bm, SUnit_Rom_Main_St_01, v(-230, -43), 0, 25, SUnit_Car_Main_01, 60, function() Main_St_First_Intercept_Engaged() end, 0.8, function() Start_Main_St_Second_Intercept() end)
		end, 
		10000
	);
	
	-- second Roman attacker
	bm:callback(function() SUnit_Rom_Main_St_02.uc:goto_location_angle_width(v(-230, -43), 0, 25) end, 5000);
	bm:callback(
		function()
			Move_To_Attack(bm, SUnit_Rom_Main_St_02, v(-230, -43), 0, 25, SUnit_Car_Main_01, 60, nil, 0.8, nil)
		end, 
		20000
	);

	-- second Car defender
	bm:callback(function() SUnit_Car_Main_02.uc:goto_location_angle_width(Pos_Car_Main_02_First_Intercept, Orient_Car_Main_02_First_Intercept, Width_Car_Main_02_First_Intercept, true) end, 25000);
	bm:watch(function() return SUnit_Car_Main_02.unit:position():distance_xz(Pos_Car_Main_02_First_Intercept) < 30 end, 0, function() SUnit_Car_Main_01.uc:morale_behavior_rout(); SUnit_Car_Main_02.uc:attack_unit(SUnit_Rom_Main_St_02.unit, true, true) end);
	
	-- Roman velites
	bm:callback(
		function() 
			SUnit_Rom_Main_St_05.uc:goto_location_angle_width(Pos_Rom_Main_St_05_First_Blockade, Orient_Rom_Main_St_05_First_Blockade, Width_Rom_Main_St_05_First_Blockade);
		end,
		5000
	);
	bm:callback(
		function() 
			SUnit_Rom_Main_St_05.uc:goto_location_angle_width(Pos_Rom_Main_St_05_First_Blockade, Orient_Rom_Main_St_05_First_Blockade, Width_Rom_Main_St_05_First_Blockade, true)
		end,
		15000
	);
	
	-- background Roman attackers
	bm:callback(function() SUnit_Rom_Main_St_03.uc:goto_location_angle_width(v(-213.79, -190.49), r_to_d(0.042), 18.7) end, 20000);
end;


function Main_St_First_Intercept_Engaged()
	SUnit_Rom_Main_St_Arch_01.uc:goto_location_angle_width(v(-235.77, -124), 0, 43.9, true);
end;


Pos_Car_Main_03_Second_Intercept = v(-228.82,-12.2)
Orient_Car_Main_03_Second_Intercept = r_to_d(-3.10641)
Width_Car_Main_03_Second_Intercept = 25.004

Pos_Car_Main_04_Second_Intercept = v(-225,0)
Orient_Car_Main_04_Second_Intercept = r_to_d(-3.09442)
Width_Car_Main_04_Second_Intercept = 34

Pos_Rom_Main_St_05_Second_Blockade = v(-233.38,-83.05)
Orient_Rom_Main_St_05_Second_Blockade = 0
Width_Rom_Main_St_05_Second_Blockade = 21.3

Pos_Rom_Main_St_Arch_01_Second_Blockade = v(-233.95,-113.7)
Orient_Rom_Main_St_Arch_01_Second_Blockade = 0
Width_Rom_Main_St_Arch_01_Second_Blockade = 34.1

function Start_Main_St_Second_Intercept()
	bm:out("Start_Main_St_Second_Intercept() called");
	
	Refresh_Main_Street_Combatants();
	
	-- Car ranged retreat
	SUnit_Car_Main_04.uc:goto_location_angle_width(Pos_Car_Main_04_Second_Intercept, Orient_Car_Main_04_Second_Intercept, Width_Car_Main_04_Second_Intercept, true);
	
	-- Roman melee attack
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Main_St_01, v(-225, 48), 0, 25, SUnit_Car_Main_02, 60, nil, 0.8, function() Start_Main_St_Third_Intercept() end) end, 3000);
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Main_St_02, v(-205, 50), 0, 25, SUnit_Car_Main_02, 50, nil, 0.8, function() SUnit_Car_Main_02.uc:morale_behavior_rout() end) end, 5000);					
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Main_St_03, v(-205, 50), 0, 25, SUnit_Car_Main_02, 50, nil, 0.8, function() SUnit_Car_Main_02.uc:morale_behavior_rout() end) end, 5000);					
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Main_St_04, v(-205, 50), 0, 25, SUnit_Car_Main_02, 50, nil, 0.8, function() SUnit_Car_Main_02.uc:morale_behavior_rout() end) end, 10000);					
	
	-- Move next wave of Car melee up, when it gets into position rout the current wave
	SUnit_Car_Main_03.uc:goto_location_angle_width(Pos_Car_Main_03_Second_Intercept, Orient_Car_Main_03_Second_Intercept, Width_Car_Main_03_Second_Intercept, true);
	bm:watch(function() return SUnit_Car_Main_03.unit:position():distance_xz(Pos_Car_Main_03_Second_Intercept) < 30 end, 0, function() SUnit_Car_Main_02.uc:morale_behavior_rout() end);
	
	-- Roman velites
	bm:callback(function() SUnit_Rom_Main_St_05.uc:goto_location_angle_width(Pos_Rom_Main_St_05_Second_Blockade, Orient_Rom_Main_St_05_Second_Blockade, Width_Rom_Main_St_05_Second_Blockade, true) end, 10000);
	
	-- Roman archers
	SUnit_Rom_Main_St_Arch_01.uc:goto_location_angle_width(Pos_Rom_Main_St_Arch_01_Second_Blockade, Orient_Rom_Main_St_Arch_01_Second_Blockade, Width_Rom_Main_St_Arch_01_Second_Blockade, true);
end;

Pos_Car_Main_04_Third_Intercept = v(-225,20)
Orient_Car_Main_04_Third_Intercept = r_to_d(-3.09442)
Width_Car_Main_04_Third_Intercept = 34

Pos_Rom_Main_St_05_Third_Intercept = v(-233, -62.8)
Orient_Rom_Main_St_05_Third_Intercept = 0
Width_Rom_Main_St_05_Third_Intercept = 21.9


function Start_Main_St_Third_Intercept()
	bm:out("Start_Main_St_Third_Intercept() called");
	
	Refresh_Main_Street_Combatants();
	
	-- Car ranged retreat
	SUnit_Car_Main_04.uc:goto_location_angle_width(Pos_Car_Main_04_Third_Intercept, Orient_Car_Main_04_Third_Intercept, Width_Car_Main_04_Third_Intercept, true);

	-- Car melee defense will fight forever
	SUnit_Car_Main_03.uc:morale_behavior_fearless();
	unit_max_casualties(SUnit_Car_Main_03, 0.75);
	
	-- Roman melee attack
	Move_To_Attack(bm, SUnit_Rom_Main_St_01, v(-225, 48), 0, 25, SUnit_Car_Main_03, 60, nil, 0.5, function() Main_St_Third_Intercept_Defeated() end);
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Main_St_02, v(-205, 50), 0, 25, SUnit_Car_Main_03, 50, nil, 0.5, function() SUnit_Car_Main_03.uc:morale_behavior_rout() end) end, 2000);
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Main_St_03, v(-205, 50), 0, 25, SUnit_Car_Main_03, 50, nil, 0.5, function() SUnit_Car_Main_03.uc:morale_behavior_rout() end) end, 8000);
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Main_St_04, v(-205, 50), 0, 25, SUnit_Car_Main_03, 50, nil, 0.5, function() SUnit_Car_Main_03.uc:morale_behavior_rout() end) end, 12000);
	
	-- Roman velites
	bm:callback(function() SUnit_Rom_Main_St_05.uc:goto_location_angle_width(Pos_Rom_Main_St_05_Third_Intercept, Orient_Rom_Main_St_05_Third_Intercept, Width_Rom_Main_St_05_Third_Intercept, true) end, 15000);
end;


function Main_St_Third_Intercept_Defeated()
	bm:out("Main_St_Third_Intercept_Defeated() called :: how?");
end;









--
-- MID STREET
--

function Refresh_Mid_Street_Combatants()
	refresh_sunits(Rom_Mid_St);
	refresh_sunits(Car_Mid_St);
end;

Pos_Car_Mid_04_Near_Wall = v(-180,-55)
Orient_Car_Mid_04_Near_Wall = r_to_d(3.141)
Width_Car_Mid_04_Near_Wall = 29

function Mid_St_Ranged_Move_Near_Wall()
	SUnit_Car_Mid_04.uc:goto_location_angle_width(Pos_Car_Mid_04_Near_Wall, Orient_Car_Mid_04_Near_Wall, Width_Car_Mid_04_Near_Wall, true);
	SUnit_Car_Mid_04.uc:morale_behavior_fearless();
	SUnit_Car_Mid_04.uc:fire_at_will(false);
end;

Pos_Car_Mid_01_First_Intercept = v(-184.448,-83.3612)
Orient_Car_Mid_01_First_Intercept = r_to_d(-3.02559)
Width_Car_Mid_01_First_Intercept = 17.0323


function Start_Mid_St_First_Intercept()
	-- Car melee defense move to position
	--kill_on_rout(bm, SUnit_Car_Mid_01);
	SUnit_Car_Mid_01.uc:goto_location_angle_width(Pos_Car_Mid_01_First_Intercept, Orient_Car_Mid_01_First_Intercept, Width_Car_Mid_01_First_Intercept, true);
	
	Refresh_Mid_Street_Combatants();
	
	-- Start additional particle effects
	Start_East_Effects_Phase_2();
	
	-- Roman melee attack
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Mid_St_01, v(-182, -47), 0, 25, SUnit_Car_Mid_01, 60, nil, 0.85, function() Start_Mid_St_Second_Intercept() end) end, 10000, "Mid_St_First_Attack");
	
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Mid_St_02, v(-182, -47), 0, 25, SUnit_Car_Mid_01, 60, function() Mid_St_First_Intercept_Engaged() end, 0.85, function() Start_Mid_St_Second_Intercept() end) end, 5000, "Mid_St_First_Attack");
	
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Mid_St_03, v(-182, -47), 0, 25, SUnit_Car_Mid_01, 60, nil, 0.85, function() Start_Mid_St_Second_Intercept() end) end, 35000, "Mid_St_First_Attack");
	
	-- Roman velites
	SUnit_Rom_Mid_St_04.uc:goto_location_angle_width(v(-190.3,-108.17), r_to_d(0.02), 37.67, true);
	
	-- Roman archers
	bm:callback(function() SUnit_Rom_Mid_St_Arch_01.uc:goto_location_angle_width(v(-189.77, -124), 0, 42.1, true) end, 20000, "Mid_St_First_Attack");
	
	-- background Roman attackers
	bm:callback(function() SUnit_Rom_Mid_St_03.uc:goto_location_angle_width(v(-193.11, -191.36), r_to_d(0.042), 18.7) end, 15000, "Mid_St_First_Attack");
end;


function Mid_St_First_Intercept_Engaged()
	
end;


Pos_Rom_Mid_St_03_Second_Intercept = v(-97.63, -41.054)
Orient_Rom_Mid_St_03_Second_Intercept = 0
Width_Rom_Mid_St_03_Second_Intercept = 40.75

Pos_Car_Mid_02_Second_Intercept = v(-102.24, -47.21)
Orient_Car_Mid_02_Second_Intercept = r_to_d(-1.582)
Width_Car_Mid_02_Second_Intercept = 19.98

Pos_Car_Mid_03_Second_Intercept = v(-95.6, 9.74)
Orient_Car_Mid_03_Second_Intercept = r_to_d(3.141)
Width_Car_Mid_03_Second_Intercept = 14.5

Pos_Rom_Mid_St_04_Second_Intercept = v(-153.7, -49.4)
Orient_Rom_Mid_St_04_Second_Intercept = r_to_d(1.58)
Width_Rom_Mid_St_04_Second_Intercept = 16.7

Pos_Car_Mid_04_Second_Intercept_Initial = v(-77.97, -46.7);
Pos_Car_Mid_04_Second_Intercept_Final = v(-95, -25.8);

BOOL_Mid_St_Second_Intercept_Started = false;

function Start_Mid_St_Second_Intercept()
	if BOOL_Mid_St_Second_Intercept_Started then
		return;
	end;
		
	BOOL_Mid_St_Second_Intercept_Started = true;
	
	bm:out("Starting Mid St Second Intercept");
	
	bm:remove_process("Mid_St_First_Attack");
		
	Boats_Fire_Inside_City_02();
	
	Refresh_Mid_Street_Combatants();
		
	-- Move Car melee defense in, make it undefeatable until we say otherwise
	bm:callback(function() SUnit_Car_Mid_02.uc:goto_location_angle_width(Pos_Car_Mid_02_Second_Intercept, Orient_Car_Mid_02_Second_Intercept, Width_Car_Mid_02_Second_Intercept, true) end, 5000);
	--kill_on_rout(bm, SUnit_Car_Mid_02);
	SUnit_Car_Mid_02.uc:morale_behavior_fearless();
	unit_max_casualties(SUnit_Car_Mid_02, 0.8);

	-- Car melee defense will start to take casualties when flanked from Dock St.
	bm:watch(
		function()
			return SUnit_Car_Mid_02.unit:position():distance_xz(SUnit_Rom_Dock_St_04.unit:position()) < 30
		end, 
		0, 
		function()
			unit_max_casualties(SUnit_Car_Mid_02, 0)
		end
	);
	
	-- Roman melee attack moves up
	SUnit_Rom_Mid_St_02.uc:halt();
	SUnit_Rom_Mid_St_03.uc:halt();
	Move_To_Attack(bm, SUnit_Rom_Mid_St_01, v(-96, -2), 0, 20, SUnit_Car_Mid_02, 30, function() Mid_St_Second_Intercept_Engaged() end, 0.7, function() Start_Mid_St_Third_Intercept() end);
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Mid_St_02, v(-96, -2), 0, 20, SUnit_Car_Mid_02, 30, function() Mid_St_Second_Intercept_Engaged() end, 0.7, function() Start_Mid_St_Third_Intercept() end) end, 10000);
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Mid_St_03, v(-96, -2), 0, 20, SUnit_Car_Mid_02, 30, function() Mid_St_Second_Intercept_Engaged() end, 0.7, function() Start_Mid_St_Third_Intercept() end) end, 18000);
	
	-- Roman velites move up
	bm:callback(function() SUnit_Rom_Mid_St_04.uc:goto_location_angle_width(Pos_Rom_Mid_St_04_Second_Intercept, Orient_Rom_Mid_St_04_Second_Intercept, Width_Rom_Mid_St_04_Second_Intercept, true) end, 20000);
	
	-- Car archers retreat
	SUnit_Car_Mid_04.uc:goto_location_angle_width(Pos_Car_Mid_04_Second_Intercept_Initial, r_to_d(1.578), 22.2, true);
	
	bm:watch(
		function()
			return SUnit_Car_Mid_04.unit:position():distance_xz(Pos_Car_Mid_04_Second_Intercept_Initial) < 30
		end,
		0,
		function()
			SUnit_Car_Mid_04.uc:goto_location_angle_width(v(-95, 76.8), 180, 13, true);
			
			bm:watch(
				function()
					return SUnit_Car_Mid_04.unit:position():distance_xz(Pos_Car_Mid_04_Second_Intercept_Final) < 30
				end,
				8000,
				function()
					SUnit_Car_Mid_04.uc:goto_location_angle_width(Pos_Car_Mid_04_Second_Intercept_Final, 180, 13, true);
				end
			);
		end
	);
	
	-- Some safety script for now - cache the health of the Car archers and rout/kill them if they get into combat (during this intercept)
	local Car_Mid_04_Health = SUnit_Car_Mid_04.unit:number_of_men_alive();
	bm:watch(
		function() 
			return SUnit_Car_Mid_04.unit:number_of_men_alive() < (Car_Mid_04_Health - 8)
		end, 
		0, 
		function() 
			SUnit_Car_Mid_04.uc:morale_behavior_rout();
			Really_kill_on_rout(bm, SUnit_Car_Mid_04);
			bm:callback(
				function()
					SUnit_Rom_Mid_St_02.uc:attack_unit(SUnit_Car_Mid_02.unit, true, true);
				end,
				8000
			);
		end, 
		"Car_Mid_04_Health"
	);
end;


Pos_Rom_Mid_St_Arch_01_Second_Blockade = v(-233.95,-113.7)
Orient_Rom_Mid_St_Arch_01_Second_Blockade = 0
Width_Rom_Mid_St_Arch_01_Second_Blockade = 34.1

BOOL_Mid_St_Second_Intercept_Engaged = false;

function Mid_St_Second_Intercept_Engaged()
	if BOOL_Mid_St_Second_Intercept_Engaged then
		return;
	end;

	BOOL_Mid_St_Second_Intercept_Engaged = true;
	
	bm:out("Mid_St_Second_Intercept_Engaged() called");
	
	--Start environment lerp
	--battle:start_lighting_environment_cross_fade(180);
	
	if BOOL_Dock_St_Second_Intercept_Started then
		SUnit_Rom_Dock_St_04.uc:attack_unit(SUnit_Car_Mid_02.unit, true, true);
	end;
	
	-- Kick some more smoke off
	Start_East_Effects_Phase_3();
	
	-- Roman archers
	SUnit_Rom_Mid_St_Arch_01.uc:goto_location_angle_width(Pos_Rom_Mid_St_Arch_01_Second_Blockade, Orient_Rom_Mid_St_Arch_01_Second_Blockade, Width_Rom_Mid_St_Arch_01_Second_Blockade, true);
	
	-- Next Carthaginian melee comes in, when it's in position rout the current lot
	SUnit_Car_Mid_03.uc:goto_location_angle_width(Pos_Car_Mid_03_Second_Intercept, Orient_Car_Mid_03_Second_Intercept, Width_Car_Mid_03_Second_Intercept, true);
	bm:watch(
		function()
			return SUnit_Car_Mid_03.unit:position():distance_xz(Pos_Car_Mid_03_Second_Intercept) < 50
		end,
		0,
		function()
			bm:out("Routing SUnit_Car_Mid_02");
			SUnit_Car_Mid_02.uc:morale_behavior_rout();
		end
	);
end;

Pos_Rom_Mid_St_04_Third_Intercept = v(-96.36, -25.35)
Orient_Rom_Mid_St_04_Third_Intercept = 0
Width_Rom_Mid_St_04_Third_Intercept = 13.3

BOOL_Mid_St_Third_Intercept_Started = false;

function Start_Mid_St_Third_Intercept()

	if BOOL_Mid_St_Third_Intercept_Started then
		return;
	end;

	BOOL_Mid_St_Third_Intercept_Started = true;
	
	bm:out("Starting Mid St Third Intercept");
	
	Refresh_Mid_Street_Combatants();
	
	bm:remove_process("Car_Mid_04_Health");
		
	-- Carth ranged retreat (inc temp guard against crash)
	if SUnit_Car_Mid_04.unit:number_of_men_alive() > 0 then
		SUnit_Car_Mid_04.uc:goto_location_angle_width(v(-100.581, 81.178), r_to_d(3.12194), 27.4129, true);
	end;

	-- Roman melee move
	SUnit_Rom_Mid_St_02.uc:halt();
	SUnit_Rom_Mid_St_03.uc:halt();
	SUnit_Rom_Dock_St_04.uc:halt();
	Move_To_Attack(bm, SUnit_Rom_Mid_St_01, v(-96, 52), 0, 20, SUnit_Car_Mid_03, 60, function() Mid_St_Third_Intercept_Engaged() end, 0.75, function() Mid_St_Third_Intercept_Defeated() end);
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Mid_St_02, v(-96, 52), 0, 20, SUnit_Car_Mid_03, 60, function() Mid_St_Third_Intercept_Engaged() end, 0.75, function() Mid_St_Third_Intercept_Defeated() end) end, 10000);
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Dock_St_04, v(-96, 52), 0, 20, SUnit_Car_Mid_03, 60, function() Mid_St_Third_Intercept_Engaged() end, 0.75, function() Mid_St_Third_Intercept_Defeated() end) end, 24000);
	bm:callback(function() Move_To_Attack(bm, SUnit_Rom_Mid_St_03, v(-96, -2), 0, 20, SUnit_Car_Mid_03, 60, function() Mid_St_Third_Intercept_Engaged() end, 0.75, function() Mid_St_Third_Intercept_Defeated() end) end, 30000);
	
	-- Roman ranged move
	bm:callback(function() SUnit_Rom_Mid_St_04.uc:goto_location_angle_width(Pos_Rom_Mid_St_04_Third_Intercept, Orient_Rom_Mid_St_04_Third_Intercept, Width_Rom_Mid_St_04_Third_Intercept, true) end, 10000);
	
	-- Carth melee unkillable until we want them to be (they get flanked)
	SUnit_Car_Mid_03.uc:morale_behavior_fearless();
	kill_on_rout(bm, SUnit_Car_Mid_03);
	unit_max_casualties(SUnit_Car_Mid_03, 0.85);
end;

BOOL_Mid_St_Third_Intercept_Engaged = false;

function Mid_St_Third_Intercept_Engaged()
	if BOOL_Mid_St_Third_Intercept_Engaged then
		return;
	end;

	BOOL_Mid_St_Third_Intercept_Engaged = true;
	
	bm:out("Mid_St_Third_Intercept_Engaged() called");

	-- borrow units from Dock St
	--SUnit_Rom_Dock_St_01.uc:attack_unit(SUnit_Car_Mid_03.unit, true, true);
	SUnit_Rom_Dock_St_02.uc:attack_unit(SUnit_Car_Mid_03.unit, true, true);
	
	bm:watch(
		function()
			return SUnit_Car_Mid_03.unit:position():distance_xz(SUnit_Rom_Dock_St_01.unit:position()) < 50 or
				SUnit_Car_Mid_03.unit:position():distance_xz(SUnit_Rom_Dock_St_02.unit:position()) < 50
		end,
		0,
		function()
			SUnit_Car_Mid_03.uc:morale_behavior_default();
			unit_max_casualties(SUnit_Car_Mid_03, 0);
		end
	);
end;


POS_Mid_St_Third_Intercept_Defeated = v(-97.06, 7.1);
POS_Mid_St_General_Third_Intercept_Defeated = v(-95.63, 18.85);

BOOL_Mid_St_Third_Intercept_Defeated = false;

function Mid_St_Third_Intercept_Defeated()
	if BOOL_Mid_St_Third_Intercept_Defeated then
		return;
	end;
	
	BOOL_Mid_St_Third_Intercept_Defeated = true;

	bm:out("Mid_St_Third_Intercept_Defeated() called");
	
	-- advance the general's unit if it's in the vicinity, otherwise advance the unit that flanked
	if SUnit_Rom_Mid_St_01.unit:position():distance_xz(POS_Mid_St_Third_Intercept_Defeated) < 25 then
		bm:out("Advancing Roman General");
	
		SUnit_Rom_Mid_St_01.uc:goto_location_angle_width(POS_Mid_St_General_Third_Intercept_Defeated, 0, 16.37);
		SUnit_Rom_Dock_St_02.uc:halt();
		
		--[[
		bm:watch(
			function()
				return SUnit_Rom_Mid_St_01.unit:position():distance_xz(POS_Mid_St_General_Third_Intercept_Defeated) < 15
			end,
			0,
			function()
				Launch_Projectile_At_Carthaginian_Tower();
			end
		);
		]]
	else
		bm:out("Advancing Roman stand-in General");
	
		SUnit_Rom_Dock_St_02.uc:goto_location_angle_width(POS_Mid_St_General_Third_Intercept_Defeated, 0, 16.37);
		--[[
		bm:watch(
			function()
				return SUnit_Rom_Dock_St_02.unit:position():distance_xz(POS_Mid_St_General_Third_Intercept_Defeated) < 15
			end,
			0,
			function()
				Launch_Projectile_At_Carthaginian_Tower();
			end
		);
		]]
	end;
		
	SUnit_Rom_Mid_St_02.uc:halt();	
	SUnit_Rom_Mid_St_03.uc:halt();	
	SUnit_Rom_Dock_St_01.uc:halt();	
	SUnit_Rom_Dock_St_04.uc:halt();
	
	bm:callback(function() Launch_Projectile_At_Carthaginian_Tower() end, 1000);
end;


function Launch_Projectile_At_Carthaginian_Tower()
	bm:out("Launching projectile at Carthaginian Tower");
	
	Building_Carthaginian_Tower:change_is_destructible(true);
	
	bm:trigger_projectile_launch("rock_large_flammable", v(100, 30, -90), v(-131, 35, 52));
	bm:callback(function() bm:trigger_projectile_launch("rock_large_flammable", v(110, 30, -78), v(-131, 33, 50)) end, 200);
	bm:callback(function() bm:trigger_projectile_launch("rock_large_flammable", v(120, 30, -72), v(-131, 33, 50)) end, 500);
	
	bm:steal_input_focus();
	cam:move_to(v(-98.14, 24.6, 14.66), v(-94.96, 19.86, 0.85), 3, false, 0);
	
	bm:callback(function() SUnit_Car_Mid_03.uc:kill() end, 1000);
	
	Start_North_Effects();
	
	Check_Carthaginian_Tower();
end;


function Check_Carthaginian_Tower()
	if Building_Carthaginian_Tower:health() < 1 then
		Destroy_Carthaginian_Tower();
	else
		bm:callback(function() Check_Carthaginian_Tower() end, 100);
	end;
end;


function Destroy_Carthaginian_Tower()
	bm:out("Destroying Carthaginian Tower");

	Building_Carthaginian_Tower:change_is_destructible(true);
	Building_Carthaginian_Tower:destroy();
	
	bm:callback(function() SUnit_Car_Mid_03.uc:kill() end, 5000);

	--bm:callback(function() Spawn_Elephants() end, 12000);
	Spawn_Elephants();
end;


function Spawn_Elephants()
	bm:out("Spawning Elephants");
	
	SUnit_Car_Mid_04.uc:teleport_to_location(v(-180, 75), 180, 30);
	
	bm:stop_music_custom_fade(0);
	bm:play_music("music_R2_Placeholder_C");

	local ELEPHANTS_SOUND = new_sfx("ELEPHANTS");
	local Elephant_Scene_Length = 14100;
	local POS_Elephant_Scene = v(-94.29, 14.6, 25.38);
	
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\elephants\\Elephants_Scene.xml", false, true); 
	
	bm:callback(function() play_sound(POS_Elephant_Scene, ELEPHANTS_SOUND) end, 8600);

	bm:out("Fade out");
	bm:callback(
		function() 
			cam:fade(true, 0.2);
			-- steal focus and hide ui
			
			bm:callback(
				function()
					bm:enable_cinematic_ui(true, false, true);
					
					bm:set_volume(VOLUME_TYPE_SFX, 0);
					bm:set_volume(VOLUME_TYPE_VO, 0);
				end,
				200
			);
		end, 
		Elephant_Scene_Length - 250
	);

	bm:callback(function() Transition_To_Outro() end, Elephant_Scene_Length + 500);
end;


function Transition_To_Outro()
	bm:out("Transition_To_Outro() called");
	
	cam:move_to(v(-634, 194.6, 620.5), v(-681.5, 220, 659), 0, true, 0);
	
	Unitcontroller_Rom_01_Nearly_All:set_invincible(false);
	Unitcontroller_Rom_01_Nearly_All:kill();
	Unitcontroller_Rom_02_All:set_invincible(false);
	Unitcontroller_Rom_02_All:kill();
	Unitcontroller_Car_Nearly_All:set_invincible(false);
	Unitcontroller_Car_Nearly_All:kill();
	
	bm:callback(function() Start_Outro() end, 3000);
end;


function Start_Outro()
	bm:out("Start_Outro() called");
	
	local Outro_Length = 38070;
	
	cam:fade(false, 1);
	
	Fade_Volume(bm, VOLUME_TYPE_SFX, 0, 100, 1);
	Fade_Volume(bm, VOLUME_TYPE_VO, 0, 100, 1);
	
	local OUTRO_SOUND = new_sfx("OUTRO");

	bm:out("Playing outro audio");
	play_sound(POS_play_sound, OUTRO_SOUND);

	bm:out("Playing outro cutscene sequence");
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\outro\\Outro_01.xml", false); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\outro\\Outro_02.xml", false); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\outro\\Outro_03.xml", false); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\outro\\Outro_04.xml", false); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\outro\\Outro_05.xml", false); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\outro\\Outro_06.xml", true, true);

	bm:callback(function() Outro_Cutscene_Has_Finished() end, (Outro_Length - 4500));
end;
	
	
function Outro_Cutscene_Has_Finished()
	bm:out("Outro_Cutscene_Has_Finished");
	
	cam:fade(true, 2);
	
	bm:callback(
		function()
			bm:set_volume(VOLUME_TYPE_SFX, 75);
			bm:set_volume(VOLUME_TYPE_VO, 75);
			bm:set_volume(VOLUME_TYPE_MUSIC, 75);
		end, 
		1400
	);
		
	bm:callback(
		function()
			bm:set_volume(VOLUME_TYPE_SFX, 50);
			bm:set_volume(VOLUME_TYPE_VO, 50);
			bm:set_volume(VOLUME_TYPE_MUSIC, 50);
		end, 
		1600
	);
	
	bm:callback(
		function()
			bm:set_volume(VOLUME_TYPE_SFX, 25);
			bm:set_volume(VOLUME_TYPE_VO, 25);
			bm:set_volume(VOLUME_TYPE_MUSIC, 25);
		end, 
		1800
	);
		
	bm:callback(
		function()
			bm:set_volume(VOLUME_TYPE_SFX, 0);
			bm:set_volume(VOLUME_TYPE_VO, 0);
			bm:set_volume(VOLUME_TYPE_MUSIC, 0);
		end, 
		2000
	);
	
	bm:callback(function() bm:play_movie("RomeII_Demo_Logo.ca_vp8", false) end, 3500);
	
	-- additional call to make the battle end
	bm:callback(function() End_Battle() end, 30000);
end;


function End_Battle()
	bm:out("Ending battle");
	Unitcontroller_Rom_01_All:morale_behavior_rout();
	Unitcontroller_Rom_02_All:morale_behavior_rout();
	Unitcontroller_Car_All:morale_behavior_rout();
	bm:change_victory_countdown_limit(0);
end;






--
-- DOCK STREET
--

Pos_Car_Dock_01_First_Intercept = v(-8.49217,-140.066)
Orient_Car_Dock_01_First_Intercept = r_to_d(2.81898)
Width_Car_Dock_01_First_Intercept = 17.11

Pos_Car_Dock_02_First_Intercept = v(-27.2438,-146.4)
Orient_Car_Dock_02_First_Intercept = r_to_d(2.81361)
Width_Car_Dock_02_First_Intercept = 17.0997

Pos_Car_Dock_06_First_Intercept = v(-14.55,-110)
Orient_Car_Dock_06_First_Intercept = r_to_d(-3.11)
Width_Car_Dock_06_First_Intercept = 22.53

Pos_Rom_Dock_St_07_First_Intercept = v(-6.06,-170.27)
Orient_Rom_Dock_St_07_First_Intercept = r_to_d(-0.31)
Width_Rom_Dock_St_07_First_Intercept = 32.73

POS_Car_Dock_04_Second_Intercept_Waypoint = v(-19, 9);

POS_Wall_Breach = v(-17, -213);

POS_Car_Dock_06_Far_Retreat = v(9.3, 182);
Orient_Car_Dock_06_Far_Retreat = 180;
Width_Car_Dock_06_Far_Retreat = 24.15;

function Refresh_Dock_Street_Combatants()
	refresh_sunits(Rom_Dock_St);
	refresh_sunits(Car_Dock_St);
end;

function Start_Dock_St_First_Intercept()
	bm:out("Start_Dock_St_First_Intercept() called");
	
	Refresh_Dock_Street_Combatants();
	
	-- move first unit and the the second when the first nears the breach
	Move_To_Attack(bm, SUnit_Rom_Dock_St_02, v(-35.00, -144.80), r_to_d(6.22), 24.1, SUnit_Car_Dock_02, 30, function() Dock_St_First_Blockade_Engaged() end, 0.75, function() SUnit_Car_Dock_01.uc:morale_behavior_rout(); Start_Dock_St_Second_Intercept() end);
	Move_To_Attack(bm, SUnit_Rom_Dock_St_03, v(-7.95, -143.19), r_to_d(6.22), 24.1, SUnit_Car_Dock_01, 30, function() Dock_St_First_Blockade_Engaged() end, 0.75, function() SUnit_Car_Dock_02.uc:morale_behavior_rout(); Start_Dock_St_Second_Intercept() end);
	
	-- Car javelin run in to cover entrance and then retreat when melee come through
	SUnit_Car_Dock_06.uc:morale_behavior_fearless();
	SUnit_Car_Dock_06.uc:goto_location(v(-9, -160), true);
	bm:watch(
		function() 
			return SUnit_Car_Dock_06.unit:unit_distance(SUnit_Rom_Dock_St_02.unit) < 40 or
			SUnit_Car_Dock_06.unit:unit_distance(SUnit_Rom_Dock_St_03.unit) < 40
		end, 
		0, 
		function()		
			SUnit_Car_Dock_06.uc:goto_location_angle_width(POS_Car_Dock_06_Far_Retreat, Orient_Car_Dock_06_Far_Retreat, Width_Car_Dock_06_Far_Retreat, true);			
			
			bm:watch(
				function()
					return SUnit_Car_Dock_06.unit:position():distance_xz(Pos_Car_Dock_06_First_Intercept) < 30
				end,
				8000,
				function()				
					SUnit_Car_Dock_06.uc:goto_location_angle_width(Pos_Car_Dock_06_First_Intercept, Orient_Car_Dock_06_First_Intercept, Width_Car_Dock_06_First_Intercept, true)
				end
			);	
		end
	);
	
	SUnit_Car_Dock_01.uc:goto_location_angle_width(Pos_Car_Dock_01_First_Intercept, Orient_Car_Dock_01_First_Intercept, Width_Car_Dock_01_First_Intercept, true);	
	SUnit_Car_Dock_02.uc:goto_location_angle_width(Pos_Car_Dock_02_First_Intercept, Orient_Car_Dock_02_First_Intercept, Width_Car_Dock_02_First_Intercept, true);
	
	kill_on_rout(bm, SUnit_Car_Dock_02);
	kill_on_rout(bm, SUnit_Car_Dock_01);
	
	bm:callback(function() SUnit_Rom_Dock_St_07.uc:goto_location_angle_width(Pos_Rom_Dock_St_07_First_Intercept, Orient_Rom_Dock_St_07_First_Intercept, Width_Rom_Dock_St_07_First_Intercept, true) end, 20000);
	
	--[[
	bm:callback(
							function()
								Move_To_Attack(bm, SUnit_Rom_Dock_St_01, v(-35.00, -144.80), r_to_d(6.22), 24.1, SUnit_Car_Wall_02, 40, function() Dock_St_First_Blockade_Engaged() end, 0.75, function() Start_Dock_St_Second_Intercept() end);
							end,
							25000, -- can't be less than 20000
							"Roman_Second_Enters_Town"
						);
	]]
						
	-- move next wave Car melee unit closer
	bm:callback(function() SUnit_Car_Dock_04.uc:goto_location_angle_width(v(-55.86, 146.1), r_to_d(1.57), 21.5, true) end, 10000);	
end;



Pos_Car_Dock_03_Second_Intercept = v(-1.44,-36.97)
Orient_Car_Dock_03_Second_Intercept = r_to_d(-3.1)
Width_Car_Dock_03_Second_Intercept = 17.5

Pos_Car_Dock_04_Second_Intercept = v(-20.93,-36.23)
Orient_Car_Dock_04_Second_Intercept = r_to_d(-3.1)
Width_Car_Dock_04_Second_Intercept = 17.5

Pos_Car_Dock_05_Second_Intercept = v(-4.94861,36.3542)
Orient_Car_Dock_05_Second_Intercept = r_to_d(-3.13392)
Width_Car_Dock_05_Second_Intercept = 26.9543

Pos_Car_Dock_06_Second_Intercept = v(-11.69,-0.189)
Orient_Car_Dock_06_Second_Intercept = r_to_d(3.09)
Width_Car_Dock_06_Second_Intercept = 36.73

Pos_Rom_Dock_St_07_Second_Intercept = v(-13.85,-88.34)
Orient_Rom_Dock_St_07_Second_Intercept = 0
Width_Rom_Dock_St_07_Second_Intercept = 26.8


BOOL_Dock_St_First_Intercept_Engaged = false;

function Dock_St_First_Blockade_Engaged()
	if BOOL_Dock_St_First_Intercept_Engaged then
		return;
	end;
	
	BOOL_Dock_St_First_Intercept_Engaged = true;
	
	Prepare_Dock_St_Second_Blockade();

	bm:callback(
		function()
			if not BOOL_Dock_St_Second_Intercept_Started then
				SUnit_Rom_Dock_St_04.uc:attack_unit(SUnit_Car_Dock_02.unit, true, true);
				SUnit_Rom_Dock_St_05.uc:change_fatigue_amount(0.1);
				SUnit_Rom_Dock_St_06.uc:change_fatigue_amount(0.1);
				bm:out("Ordering SUnit_Rom_Dock_St_05 and SUnit_Rom_Dock_St_06 into Dock St");
				Move_To_Attack(bm, SUnit_Rom_Dock_St_05, v(-35.00, -144.80), r_to_d(6.22), 24.1, SUnit_Car_Dock_02, 60, nil, 0.82, nil);
				Move_To_Attack(bm, SUnit_Rom_Dock_St_06, v(-7.95, -143.19), r_to_d(6.22), 24.1, SUnit_Car_Dock_01, 60, nil, 0.82, nil);
			end;
		end,
		100
	);
end;

function Prepare_Dock_St_Second_Blockade()

	-- start the next Car melee defense line moving
	SUnit_Car_Dock_03.uc:goto_location_angle_width(Pos_Car_Dock_03_Second_Intercept, Orient_Car_Dock_03_Second_Intercept, Width_Car_Dock_03_Second_Intercept, true);
	SUnit_Car_Dock_04.uc:goto_location_angle_width(Pos_Car_Dock_04_Second_Intercept, Orient_Car_Dock_04_Second_Intercept, Width_Car_Dock_04_Second_Intercept, true);
end;

Pos_Rom_Dock_St_Arch_01_Second_Blockade = v(-14.86, -132.42);
Orient_Rom_Dock_St_Arch_01_Second_Blockade = 0;
Width_Rom_Dock_St_Arch_01_Second_Blockade = 35.43

BOOL_Dock_St_Second_Intercept_Started = false;

function Start_Dock_St_Second_Intercept()	
	if BOOL_Dock_St_Second_Intercept_Started then
		return;
	end;
	
	BOOL_Dock_St_Second_Intercept_Started = true;
	
	bm:out("Start_Dock_St_Second_Intercept() called");
	
	Refresh_Dock_Street_Combatants();
	
	bm:remove_process("Roman_Second_Enters_Town");
	
	-- third wave Car melee move closer
	SUnit_Car_Dock_05.uc:goto_location_angle_width(Pos_Car_Dock_05_Second_Intercept, Orient_Car_Dock_05_Second_Intercept, Width_Car_Dock_05_Second_Intercept, true);

	-- hacky way of making the car ranged retreat nicely	
	SUnit_Car_Dock_06.uc:goto_location_angle_width(POS_Car_Dock_06_Far_Retreat, Orient_Car_Dock_06_Far_Retreat, Width_Car_Dock_06_Far_Retreat, true);			
	bm:watch(
		function()
			return SUnit_Car_Dock_06.unit:position():distance_xz(Pos_Car_Dock_06_Second_Intercept) < 30
		end,
		8000,
		function()			
			SUnit_Car_Dock_06.uc:goto_location_angle_width(Pos_Car_Dock_06_Second_Intercept, Orient_Car_Dock_06_Second_Intercept, Width_Car_Dock_06_Second_Intercept, true)
		end
	);

	-- Main Roman melee
	Move_To_Attack(bm, SUnit_Rom_Dock_St_02, v(-18, 13), 0, 24, SUnit_Car_Dock_04, 30, function() Dock_St_Second_Intercept_Start_Ship_Attack() end, 0.7, function() SUnit_Car_Dock_03.uc:morale_behavior_rout(); Dock_St_Start_Third_Intercept() end);
	Move_To_Attack(bm, SUnit_Rom_Dock_St_03, v(3, 13), 0, 24, SUnit_Car_Dock_03, 30, nil, 0.7, function() SUnit_Car_Dock_04.uc:morale_behavior_rout(); Dock_St_Start_Third_Intercept() end);
	
	-- Moves off to Mid St (or into a position to go off to Mid Street)
	if BOOL_Mid_St_Second_Intercept_Engaged then
		SUnit_Rom_Dock_St_04.uc:attack_unit(SUnit_Car_Mid_02.unit, true, true);
	else
		SUnit_Rom_Dock_St_04.uc:goto_location_angle_width(v(-14.4, -60.7), 0, 18.3, true);
	end;
	
	-- Additional Roman melee
	bm:callback(
		function()
			Move_To_Attack(bm, SUnit_Rom_Dock_St_01, v(-18, 13), 0, 24, SUnit_Car_Dock_04, 30, nil, 0.7, nil);
			Move_To_Attack(bm, SUnit_Rom_Dock_St_05, v(3, 13), 0, 24, SUnit_Car_Dock_03, 30, nil, 0.7, nil);
			Move_To_Attack(bm, SUnit_Rom_Dock_St_06, v(3, 13), 0, 24, SUnit_Car_Dock_03, 30, nil, 0.7, nil)
		end,
		2000
	);
	
	-- Roman archers
	SUnit_Rom_Dock_St_Arch_01.uc:goto_location_angle_width(Pos_Rom_Dock_St_Arch_01_Second_Blockade, Orient_Rom_Dock_St_Arch_01_Second_Blockade, Width_Rom_Dock_St_Arch_01_Second_Blockade, true);
	
	-- Roman velites
	bm:callback(
		function() 
			SUnit_Rom_Main_07.uc:change_fatigue_amount(0.1); 
			SUnit_Rom_Dock_St_07.uc:goto_location_angle_width(Pos_Rom_Dock_St_07_Second_Intercept, Orient_Rom_Dock_St_07_Second_Intercept, Width_Rom_Dock_St_07_Second_Intercept, true) 
		end, 
		18000
	);
	
	-- second intercept cannot be defeated until Mid St is in position
	unit_max_casualties(SUnit_Car_Dock_03, 0.8);
	unit_max_casualties(SUnit_Car_Dock_04, 0.8);
	SUnit_Car_Dock_03.uc:morale_behavior_fearless();
	SUnit_Car_Dock_04.uc:morale_behavior_fearless();
	bm:watch(
		function() 
			return BOOL_Mid_St_Second_Intercept_Engaged 
		end, 
		0, 
		function() 
			unit_max_casualties(SUnit_Car_Dock_03, 0);
			unit_max_casualties(SUnit_Car_Dock_04, 0);
			SUnit_Car_Dock_03.uc:morale_behavior_default();
			SUnit_Car_Dock_04.uc:morale_behavior_default()
		end
	);
end;


function Dock_St_Second_Intercept_Start_Ship_Attack()
	bm:out("Dock_St_Second_Intercept_Start_Ship_Attack() called");
	
	Rom_Harbour_01_Fires_On_Docks();	
end;

Pos_Car_Dock_06_Third_Intercept = v(-4.06,51.14)
Orient_Car_Dock_06_Third_Intercept = r_to_d(-3.13)
Width_Car_Dock_06_Third_Intercept = 35.93





BOOL_Dock_St_Third_Intercept_Started = false;

function Dock_St_Start_Third_Intercept()
	if BOOL_Dock_St_Third_Intercept_Started then
		return;
	end;
	
	BOOL_Dock_St_Third_Intercept_Started = true;
	
	bm:out("Dock_St_Start_Third_Intercept() called");
	
	Stop_Rom_Harbour_01_Firing_On_Docks();
	
	Refresh_Dock_Street_Combatants();
	
	-- halt boats
	SUnit_Rom_Harbour_01.uc:halt();
	
	-- Retreat Car ranged
	SUnit_Car_Dock_06.uc:goto_location_angle_width(Pos_Car_Dock_06_Third_Intercept, Orient_Car_Dock_06_Third_Intercept, Width_Car_Dock_06_Third_Intercept, true);

	-- Ensure previous wave are routed
	SUnit_Car_Dock_03.uc:morale_behavior_rout();
		
	-- Car defenders won't die
	SUnit_Car_Dock_05.uc:morale_behavior_fearless();
	unit_max_casualties(SUnit_Car_Dock_05, 0.7);
	
	SUnit_Car_Dock_06.uc:morale_behavior_fearless();
	unit_max_casualties(SUnit_Car_Dock_06, 0.7);
	
	SUnit_Car_Art_04.uc:morale_behavior_fearless();
	unit_max_casualties(SUnit_Car_Art_04, 0.7);
	
	-- set Roman attackers off
	bm:callback(
							function()
								if not BOOL_Mid_St_Third_Intercept_Engaged then
									-- Roman attackers that will divert to Dock St.
									SUnit_Rom_Dock_St_01.uc:attack_unit(SUnit_Car_Dock_05.unit);
									SUnit_Rom_Dock_St_02.uc:goto_location_angle_width(v(-18.12, 6.33), r_to_d(0.041), 16.5);
								end;
								SUnit_Rom_Dock_St_03.uc:attack_unit(SUnit_Car_Dock_05.unit, true, true);
								if not is_routing_or_dead(SUnit_Car_Dock_06.unit) then
									SUnit_Rom_Dock_St_05.uc:attack_unit(SUnit_Car_Dock_06.unit, true, true);
								else
									SUnit_Rom_Dock_St_05.uc:attack_unit(SUnit_Car_Dock_05.unit, true, true);
								end;
								SUnit_Rom_Dock_St_06.uc:attack_unit(SUnit_Car_Art_04.unit, true, true);
							end,
							5000
						);
					
	-- Roman ranged
	SUnit_Rom_Dock_St_07.uc:goto_location_angle_width(v(-10.87, 21.18), 0, 33.12, true);
	SUnit_Rom_Dock_St_Arch_01.uc:goto_location_angle_width(v(-11.9, -48.76), r_to_d(-0.41), 33.3, true);
end;


