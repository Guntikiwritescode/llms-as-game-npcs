-----------------------------------------------------------
-- Army Declarations
-----------------------------------------------------------

Alliances = bm:alliances();

Alliance_Rom = Alliances:item(1);
Armies_Rom = Alliance_Rom:armies();

Army_Rom_01 = Armies_Rom:item(1);
Units_Rom_01 = Army_Rom_01:units();

Army_Rom_02 = Armies_Rom:item(2);
Units_Rom_02 = Army_Rom_02:units();

Alliance_Car = Alliances:item(2); 
Armies_Car = Alliance_Car:armies();

Army_Car = Armies_Car:item(1);
Units_Car = Army_Car:units();

-----------------------------------------------------------
-- Declare units and individual unitcontrollers
-----------------------------------------------------------

--
-- Roman army #1 :: Main landing force
--

SUnit_Rom_Main_01 = script_unit:new(Army_Rom_01, "Rom_Main_01_Mid_St_01");
SUnit_Rom_Main_02 = script_unit:new(Army_Rom_01, "Rom_Main_02_Main_St_02");
SUnit_Rom_Main_03 = script_unit:new(Army_Rom_01, "Rom_Main_03_Main_St_01");
SUnit_Rom_Main_04 = script_unit:new(Army_Rom_01, "Rom_Main_04_Mid_St_02");
SUnit_Rom_Main_05 = script_unit:new(Army_Rom_01, "Rom_Main_05_Dock_St_01");
SUnit_Rom_Main_06 = script_unit:new(Army_Rom_01, "Rom_Main_06_Dock_St_03");
SUnit_Rom_Main_07 = script_unit:new(Army_Rom_01, "Rom_Main_07_Dock_St_05");
SUnit_Rom_Main_08 = script_unit:new(Army_Rom_01, "Rom_Main_08_Dock_St_06");
SUnit_Rom_Main_09 = script_unit:new(Army_Rom_01, "Rom_Main_09_Dock_St_04");
SUnit_Rom_Main_10 = script_unit:new(Army_Rom_01, "Rom_Main_10_Main_St_05");
SUnit_Rom_Main_11 = script_unit:new(Army_Rom_01, "Rom_Main_11_Mid_St_04");
SUnit_Rom_Main_12 = script_unit:new(Army_Rom_01, "Rom_Main_12_Dock_St_07");
SUnit_Rom_Main_13 = script_unit:new(Army_Rom_01, "Rom_Main_13_Dock_St_02");
SUnit_Rom_Main_14 = script_unit:new(Army_Rom_01, "Rom_Main_14_Main_St_03");
SUnit_Rom_Main_15 = script_unit:new(Army_Rom_01, "Rom_Main_15_Main_St_04");
SUnit_Rom_Beach_01 = script_unit:new(Army_Rom_01, "Rom_Beach_01_Dock_St_Arch_01");
SUnit_Rom_Beach_02 = script_unit:new(Army_Rom_01, "Rom_Beach_02_Mid_St_Arch_01");
SUnit_Rom_Beach_03 = script_unit:new(Army_Rom_01, "Rom_Beach_03");
SUnit_Rom_Beach_04 = script_unit:new(Army_Rom_01, "Rom_Beach_04_Mid_St_03");
SUnit_Rom_Beach_05 = script_unit:new(Army_Rom_01, "Rom_Beach_05_Main_St_Arch_01");
SUnit_Rom_Beach_06 = script_unit:new(Army_Rom_01, "Rom_Beach_06");

Unitcontroller_Rom_01_All = unitcontroller_from_army(Army_Rom_01);
Unitcontroller_Rom_01_All:take_control();

-- unitcontroller for nearly everyone

Unitcontroller_Rom_01_Nearly_All = Army_Rom_01:create_unit_controller();

for i = 2, Units_Rom_01:count() do
	Unitcontroller_Rom_01_Nearly_All:add_units(Units_Rom_01:item(i));
end;

Unitcontroller_Rom_01_Nearly_All:take_control();

--
-- Roman army #2 :: land units
--

SUnit_Rom_West_01 = script_unit:new(Army_Rom_02, "Rom_West_01");
SUnit_Rom_West_02 = script_unit:new(Army_Rom_02, "Rom_West_02");
SUnit_Rom_West_03 = script_unit:new(Army_Rom_02, "Rom_West_03");
SUnit_Rom_West_05 = script_unit:new(Army_Rom_02, "Rom_West_05");
SUnit_Rom_West_06 = script_unit:new(Army_Rom_02, "Rom_West_06");
SUnit_Rom_West_08 = script_unit:new(Army_Rom_02, "Rom_West_08");
SUnit_Rom_West_10 = script_unit:new(Army_Rom_02, "Rom_West_10");
SUnit_Rom_West_11 = script_unit:new(Army_Rom_02, "Rom_West_11");
SUnit_Rom_West_12 = script_unit:new(Army_Rom_02, "Rom_West_12");
SUnit_Rom_West_13 = script_unit:new(Army_Rom_02, "Rom_West_13");
SUnit_Rom_West_14 = script_unit:new(Army_Rom_02, "Rom_West_14");
SUnit_Rom_West_15 = script_unit:new(Army_Rom_02, "Rom_West_15");
SUnit_Rom_West_16 = script_unit:new(Army_Rom_02, "Rom_West_16");
SUnit_Rom_West_Art_01 = script_unit:new(Army_Rom_02, "Rom_West_Art_01");
SUnit_Rom_West_Art_03 = script_unit:new(Army_Rom_02, "Rom_West_Art_03");
SUnit_Rom_Harbour_01 = script_unit:new(Army_Rom_02, "Rom_Harbour_01");
SUnit_Rom_Harbour_02 = script_unit:new(Army_Rom_02, "Rom_Harbour_02");
SUnit_Rom_Harbour_03 = script_unit:new(Army_Rom_02, "Rom_Harbour_03");

Unitcontroller_Rom_02_All = unitcontroller_from_army(Army_Rom_02);
Unitcontroller_Rom_02_All:take_control();


--
-- Carthaginian army
--

SUnit_Car_Dock_01 = script_unit:new(Army_Car, "Car_Dock_01");
SUnit_Car_Dock_02 = script_unit:new(Army_Car, "Car_Dock_02");
SUnit_Car_Dock_03 = script_unit:new(Army_Car, "Car_Dock_03");
SUnit_Car_Dock_04 = script_unit:new(Army_Car, "Car_Dock_04");
SUnit_Car_Dock_05 = script_unit:new(Army_Car, "Car_Dock_05");
SUnit_Car_Dock_06 = script_unit:new(Army_Car, "Car_Dock_06");
SUnit_Car_Mid_01 = script_unit:new(Army_Car, "Car_Mid_01");
SUnit_Car_Mid_02 = script_unit:new(Army_Car, "Car_Mid_02");
SUnit_Car_Mid_03 = script_unit:new(Army_Car, "Car_Mid_03");
SUnit_Car_Mid_04 = script_unit:new(Army_Car, "Car_Mid_04");
SUnit_Car_Main_01 = script_unit:new(Army_Car, "Car_Main_01");
SUnit_Car_Main_02 = script_unit:new(Army_Car, "Car_Main_02");
SUnit_Car_Main_03 = script_unit:new(Army_Car, "Car_Main_03");
SUnit_Car_Main_04 = script_unit:new(Army_Car, "Car_Main_04");
SUnit_Car_Main_05 = script_unit:new(Army_Car, "Car_Main_05");
SUnit_Car_Wall_01 = script_unit:new(Army_Car, "Car_Wall_01");
SUnit_Car_Wall_02 = script_unit:new(Army_Car, "Car_Wall_02");
SUnit_Car_Wall_03 = script_unit:new(Army_Car, "Car_Wall_03");
SUnit_Car_Wall_04 = script_unit:new(Army_Car, "Car_Wall_04");
SUnit_Car_Wall_05 = script_unit:new(Army_Car, "Car_Wall_05");
SUnit_Car_Wall_06 = script_unit:new(Army_Car, "Car_Wall_06");
SUnit_Car_Wall_07 = script_unit:new(Army_Car, "Car_Wall_07");
SUnit_Car_Wall_08 = script_unit:new(Army_Car, "Car_Wall_08");
SUnit_Car_Wall_09 = script_unit:new(Army_Car, "Car_Wall_09");
SUnit_Car_Wall_10 = script_unit:new(Army_Car, "Car_Wall_10");
SUnit_Car_Wall_11 = script_unit:new(Army_Car, "Car_Wall_11");
SUnit_Car_Art_01 = script_unit:new(Army_Car, "Car_Art_01");
SUnit_Car_Art_02 = script_unit:new(Army_Car, "Car_Art_02");
SUnit_Car_Art_03 = script_unit:new(Army_Car, "Car_Art_03");
SUnit_Car_Art_04 = script_unit:new(Army_Car, "Car_Art_04");
SUnit_Car_Ele_01 = script_unit:new(Army_Car, "Car_Ele_01");

-- All Carthaginian units

Unitcontroller_Car_All = unitcontroller_from_army(Army_Car);
Unitcontroller_Car_All:take_control();

Unitcontroller_Car_Nearly_All = Army_Car:create_unit_controller();

for i = 1, Units_Car:count()-1 do
	Unitcontroller_Car_Nearly_All:add_units(Units_Car:item(i));
end;

Unitcontroller_Car_Nearly_All:take_control();

--
-- Buildings
--

Building_Wall_Breach_Point_01 = get_building_near(35, -245);
Building_Wall_Breach_Point_02 = get_building_near(-5, -207);
Building_Wall_Breach_Point_03 = get_building_near(-810, -180);		-- West script

Building_Wall_Dock_Point_Main = get_building_near(-240, -150);
Building_Wall_Dock_Point_East = get_building_near(-120, -150);
Building_Wall_Dock_Point_Mid = get_building_near(-492, -267);
Building_Wall_Dock_Point_6 = get_building_near(-608, -324);
Building_Wall_Dock_Point_5 = get_building_near(-680, -324); 
--Building_Wall_Dock_Point_5 = get_building_near(-700, -324); 

Building_Carthaginian_Tower = get_building_near(-122, 50);

Building_Rom_Boat_Target_Wall_01 = get_building_near(-370, -150);
Building_Rom_Boat_Target_Wall_02 = get_building_near(-330, -150);
Building_Rom_Boat_Target_Wall_03 = get_building_near(-180, -150);
Building_Rom_Boat_Target_Wall_04 = get_building_near(-70, -150);

Rom_Boat_Targets_Wall = {
	Building_Rom_Boat_Target_Wall_01:position(),
	Building_Rom_Boat_Target_Wall_02:position(),
	Building_Rom_Boat_Target_Wall_03:position(),
	Building_Rom_Boat_Target_Wall_04:position()
};

Building_Rom_Boat_Target_Int_01_01 = get_building_near(-253, -65);
Building_Rom_Boat_Target_Int_01_02 = get_building_near(-210, -80);
Building_Rom_Boat_Target_Int_01_03 = get_building_near(-180, -30);
Building_Rom_Boat_Target_Int_01_04 = get_building_near(-38, -108);
Building_Rom_Boat_Target_Int_01_05 = get_building_near(5, -122);
Building_Rom_Boat_Target_Int_01_06 = get_building_near(5, -97);

Rom_Boat_Targets_Int_01 = {
	Building_Rom_Boat_Target_Int_01_01:position(),
	Building_Rom_Boat_Target_Int_01_02:position(),
	Building_Rom_Boat_Target_Int_01_03:position(),
	Building_Rom_Boat_Target_Int_01_04:position(),
	Building_Rom_Boat_Target_Int_01_05:position(),
	Building_Rom_Boat_Target_Int_01_06:position()
};

Building_Rom_Boat_Target_Int_02_01 = get_building_near(-253, -20);
Building_Rom_Boat_Target_Int_02_02 = get_building_near(-250, 10);
Building_Rom_Boat_Target_Int_02_03 = get_building_near(-200, 15);
Building_Rom_Boat_Target_Int_02_04 = get_building_near(-105, -12);
Building_Rom_Boat_Target_Int_02_05 = get_building_near(-12, -12);
Building_Rom_Boat_Target_Int_02_06 = get_building_near(-41, -14);
Building_Rom_Boat_Target_Int_02_07 = get_building_near(20, 2);
Building_Rom_Boat_Target_Int_02_08 = get_building_near(18, -32);

Rom_Boat_Targets_Int_02 = {
	Building_Rom_Boat_Target_Int_02_01:position(),
	Building_Rom_Boat_Target_Int_02_02:position(),
	Building_Rom_Boat_Target_Int_02_03:position(),
	Building_Rom_Boat_Target_Int_02_04:position(),
	Building_Rom_Boat_Target_Int_02_05:position(),
	Building_Rom_Boat_Target_Int_02_06:position(),
	Building_Rom_Boat_Target_Int_02_07:position(),
	Building_Rom_Boat_Target_Int_02_08:position()
};

-- make all buildings invulnerable to damage
Buildings = bm:buildings();

function Make_Buildings_Invulnerable(bm, start_point, callback)
	local number_of_buildings = Buildings:count();

	if start_point > number_of_buildings then
		bm:out("Make_Buildings_Invulnerable :: processed " .. start_point - 1 .. " buildings");
		
		callback();
		
		return;
	end;

	local end_point = 0;

	if number_of_buildings <= (start_point + 100) then
		end_point = number_of_buildings;
	else
		end_point = start_point + 100;
	end;
	
	--bm:out("Make_Buildings_Invulnerable :: processing buildings " .. start_point .. " to " .. end_point);

	for i = start_point, end_point do
		local building = Buildings:item(i);
	
		building:change_is_destructible(false);
	end;
	
	bm:callback(function() Make_Buildings_Invulnerable(bm, end_point + 1, callback) end, 200);
end;


function All_Buildings_Now_Invulnerable()
	-- make breach point vulnerable again	
	Building_Wall_Breach_Point_02:change_is_destructible(true);
	Building_Wall_Breach_Point_03:change_is_destructible(true);
	Building_Wall_Breach_Point_03:destroy();
end;

Make_Buildings_Invulnerable(bm, 1, function() All_Buildings_Now_Invulnerable() end);



--
-- Siege Equipment
--

assault_equipment = bm:assault_equipment();

Siege_Tower_01 = assault_equipment:vehicle_item(1);
Siege_Tower_02 = assault_equipment:vehicle_item(2);
Siege_Tower_03 = assault_equipment:vehicle_item(3);
Siege_Tower_04 = assault_equipment:vehicle_item(4);
Siege_Tower_05 = assault_equipment:vehicle_item(5);

assault_equipment_table = {
	Siege_Tower_01,
	Siege_Tower_02,
	Siege_Tower_03,
	Siege_Tower_04,
	Siege_Tower_05
};
