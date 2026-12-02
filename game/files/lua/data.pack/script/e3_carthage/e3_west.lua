------------------------------------------------------------------------------------------------
--------------------------------------- FIRST PHASE --------------------------------------------
------------------------------------------------------------------------------------------------

function Start_Roman_West_Assault()
	PM_Rom_West_01:start();
	PM_Rom_West_02:start();
	PM_Rom_West_03:start();
	PM_Rom_West_05:start();
	PM_Rom_West_06:start();
	PM_Rom_West_10:start();
	PM_Rom_West_11:start();
	PM_Rom_West_12:start();
	unit_max_casualties(SUnit_Car_Wall_10, 0.60);
	unit_max_casualties(SUnit_Car_Wall_07, 0.60);
	unit_max_casualties(SUnit_Car_Wall_05, 0.60);
	SUnit_Rom_West_Art_01.uc:fire_at_will(false);
	SUnit_Rom_West_Art_03.uc:fire_at_will(false);
	bm:callback(function() Bombardment_West_Phase_1_A() end, 1000);
	bm:callback(function() Bombardment_West_Phase_1_B() end, 1000);
	bm:callback(function() Start_West_Effects_Phase_1() end, 40000);
	SUnit_Car_Wall_10.uc:morale_behavior_fearless();
	SUnit_Car_Wall_07.uc:morale_behavior_fearless();
	SUnit_Car_Wall_05.uc:morale_behavior_fearless();
	SUnit_Car_Wall_09.uc:morale_behavior_fearless();
	unit_max_casualties(SUnit_Car_Wall_09, 0.50);
end;

------------------------------------------
-------------- Artillery -----------------
------------------------------------------


function Bombardment_West_Phase_1_A()
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-514.6, 15, -525.3), v(-546, 20, -208)) end, 28000, "Salvo 1, fire!_1");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-522.2, 15, -527.6), v(-557, 26, -161)) end, 31000, "Salvo 1, fire!_2");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-529.9, 15, -528.6), v(-595, 22, -190)) end, 26000, "Salvo 1, fire!_3");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-536.5, 15, -530.0), v(-638, 24, -199)) end, 33000, "Salvo 1, fire!_4");
end;

function Bombardment_West_Phase_1_B()
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-928.1, 12.5, -430.0), v(-654, 20, -205)) end, 46000, "Salvo 2, fire!_1");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-933.8, 12.5, -423.9), v(-658, 20, -204)) end, 38000, "Salvo 2, fire!_2");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-938.2, 12.5, -417.9), v(-703, 18, -187)) end, 42000, "Salvo 2, fire!_3");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-943, 12.5, -410), v(-698, 20, -170)) end, 50000, "Salvo 2, fire!_4");
end;


--------------------------------------
-------------- Infantry --------------
--------------------------------------

PM_Rom_West_01 = patrol_manager:new(
	"Rom_West_01",                                                           
	SUnit_Rom_West_01,
	Armies_Car,                                                              
	10,
	20,
	20
);

--PM_Rom_West_01:set_debug_all();
PM_Rom_West_01:set_width(12.4);
PM_Rom_West_01:add_waypoint(v(-865.384, -634.784), true);
PM_Rom_West_01:add_waypoint(v(-864.571, -517.46), true);
PM_Rom_West_01:add_waypoint(v(-795.001, -461.3), true);
PM_Rom_West_01:add_waypoint(v(-743.286, -484.952), true);

PM_Rom_West_02 = patrol_manager:new(
	"Rom_West_02",                                                       
	SUnit_Rom_West_02,
	Armies_Car,                                                      
	10,
	20,
	20
);

PM_Rom_West_02:set_completion_callback(function() Phase_2_allied_assault_siege_tower_1() end);

PM_Rom_West_02:set_width(12.4);
PM_Rom_West_02:add_waypoint(v(-836.781, -635.601), true);
PM_Rom_West_02:add_waypoint(v(-831.994, -522.832), true);
PM_Rom_West_02:add_waypoint(v(-791.284, -459.169), true);
PM_Rom_West_02:add_waypoint(v(-735.099, -475.968), true);
PM_Rom_West_02:add_waypoint(v(-730.4, -462.943), true);

PM_Rom_West_03 = patrol_manager:new(
	"Rom_West_03",
	SUnit_Rom_West_03,
	Armies_Car,
	10,
	20,
	20
);

PM_Rom_West_03:set_width(12.4);
PM_Rom_West_03:add_waypoint(v(-766.461, -530.696), true);
PM_Rom_West_03:add_waypoint(v(-699.461, -520.622), true);
PM_Rom_West_03:add_waypoint(v(-704.266, -484.497), true);

PM_Rom_West_05 = patrol_manager:new(
	"Rom_West_05",                                                           
	SUnit_Rom_West_05,
	Armies_Car,
	10,
	20,
	20
);

PM_Rom_West_05:set_completion_callback(function() Phase_2_allied_assault_siege_tower_2() end);

PM_Rom_West_05:set_width(12.4);
PM_Rom_West_05:add_waypoint(v(-681.466, -551.56), true);
PM_Rom_West_05:add_waypoint(v(-677.288, -479.398), true);
PM_Rom_West_05:add_waypoint(v(-621.953, -476.113), true);

PM_Rom_West_06 = patrol_manager:new(
	"Rom_West_06",
	SUnit_Rom_West_06,
	Armies_Car,
	10,
	20,
	20
);

PM_Rom_West_06:set_width(12.4);
PM_Rom_West_06:add_waypoint(v(-659.574, -660.759), true);
PM_Rom_West_06:add_waypoint(v(-560.263, -495.783), true);
PM_Rom_West_06:add_waypoint(v(-566.335, -499.338), true);

--------------------------------------
-------------- Projectile ------------
--------------------------------------

PM_Rom_West_10 = patrol_manager:new(
	"Rom_West_10",
	SUnit_Rom_West_10,
	Armies_Car,
	10,
	20,
	20
);

PM_Rom_West_10:set_completion_callback(function() Phase_2_allied_assault_Rom_West_10() end);

PM_Rom_West_10:set_width(16.9);
PM_Rom_West_10:add_waypoint(v(-739.645, -523.421), true);
PM_Rom_West_10:add_waypoint(v(-683.89, -538.07), true);
PM_Rom_West_10:add_waypoint(v(-680.381, -485.325), true);

function Phase_2_allied_assault_Rom_West_10()
	SUnit_Rom_West_10.uc:goto_location_angle_width(v(-666.975, -460.368), r_to_d(0.050142), 57.7462, true);
	SUnit_Rom_West_10.uc:fire_at_will(true);
	unit_max_casualties(SUnit_Rom_West_10, 0.80);
end;

PM_Rom_West_11 = patrol_manager:new(
	"Rom_West_11",
	SUnit_Rom_West_11,
	Armies_Car,                                                             
	10,                                                                      
	20,                                                                     
	20
);

PM_Rom_West_11:set_completion_callback(function() Phase_2_allied_assault_Rom_West_11() end);

PM_Rom_West_11:set_width(16.9);
PM_Rom_West_11:add_waypoint(v(-857.266, -621.76), true);
PM_Rom_West_11:add_waypoint(v(-834.254, -522.049), true);
PM_Rom_West_11:add_waypoint(v(-795.612, -455.336), true);

function Phase_2_allied_assault_Rom_West_11()
	SUnit_Rom_West_11.uc:goto_location_angle_width(v(-773.63, -441.382), r_to_d(0.355788), 68.1557, true);
	SUnit_Rom_West_11.uc:fire_at_will(true);
	unit_max_casualties(SUnit_Rom_West_11, 0.80);
end;

PM_Rom_West_12 = patrol_manager:new(
	"Rom_West_12",
	SUnit_Rom_West_12,
	Armies_Car,
	10,
	20,
	20
);

PM_Rom_West_12:set_completion_callback(function() Phase_2_allied_assault_Rom_West_12() end);

PM_Rom_West_12:set_width(16.9);
PM_Rom_West_12:add_waypoint(v(-675.314, -568.931), true);
PM_Rom_West_12:add_waypoint(v(-550.201, -525.59), true);

function Phase_2_allied_assault_Rom_West_12()
	SUnit_Rom_West_12.uc:goto_location_angle_width(v(-534.915, -452.817), r_to_d(-0.366526), 69.8545, true);
	SUnit_Rom_West_12.uc:fire_at_will(true);
	SUnit_Car_Wall_10.uc:fire_at_will(true);
	unit_max_casualties(SUnit_Rom_West_12, 0.80);
	PM_Rom_West_13:start();
	PM_Rom_West_14:start();
	PM_Rom_West_15:start();
	PM_Rom_West_16:start();
end;


--------------------------------------
-------------- Cavalry ---------------
--------------------------------------


PM_Rom_West_13 = patrol_manager:new(
	"Rom_West_13",
	SUnit_Rom_West_13,
	Armies_Car,
	10,
	20,
	20
);

PM_Rom_West_13:set_width(15.4);
PM_Rom_West_13:add_waypoint(v(-755.179, -585.561), false);

PM_Rom_West_14 = patrol_manager:new(
	"Rom_West_14",
	SUnit_Rom_West_14,
	Armies_Car,
	10,
	20,
	20
);

PM_Rom_West_14:set_width(15.4);
PM_Rom_West_14:add_waypoint(v(-661.884, -672.484), false);
PM_Rom_West_14:add_waypoint(v(-480.927, -448.679), false);

PM_Rom_West_15 = patrol_manager:new(
	"Rom_West_15",
	SUnit_Rom_West_15,
	Armies_Car,
	10,
	20,
	20
);

PM_Rom_West_15:set_width(15.4);
PM_Rom_West_15:add_waypoint(v(-649.475, -686.032), false);
PM_Rom_West_15:add_waypoint(v(-450.963, -458.314), false);
PM_Rom_West_15:add_waypoint(v(-464.358, -482.478), false);
PM_Rom_West_15:add_waypoint(v(-463.328, -443.133), false);

PM_Rom_West_16 = patrol_manager:new(
	"Rom_West_16",
	SUnit_Rom_West_16,
	Armies_Car,
	10,
	20,
	20
);
									
PM_Rom_West_16:set_width(15.4);
PM_Rom_West_16:add_waypoint(v(-493.741, -478.55), false);

------------------------------------------------------------------------------------------------
--------------------------------------- SECOND PHASE -------------------------------------------
------------------------------------------------------------------------------------------------

POS_Rom_allies_rally_01 = v(-683, -303);
POS_Rom_allies_rally_02 = v(-674, -290);
POS_Car_allies_rally_01 = v(-484.427, -233.594);
POS_Car_allies_rally_02 = v(-781, -246);

unit_max_casualties(SUnit_Rom_West_02, 0.60);
unit_max_casualties(SUnit_Rom_West_05, 0.60);
SUnit_Rom_West_02.uc:morale_behavior_fearless();
SUnit_Rom_West_05.uc:morale_behavior_fearless();


function Phase_2_allied_assault_siege_tower_1()
	bm:out("Allied_unit_1_use_siege() called");
	Use_Siege_Tower(
						bm,
						SUnit_Rom_West_02,
						Siege_Tower_05, 
						Building_Wall_Dock_Point_5,
						function()
							SUnit_Car_Wall_09.uc:morale_behavior_default();
							unit_max_casualties(SUnit_Car_Wall_09, 0);
							SUnit_Rom_West_02.uc:attack_unit(SUnit_Car_Wall_09.unit, true, true);	
							SUnit_Car_Wall_09.uc:attack_unit(SUnit_Rom_West_02.unit, true, true);
							bm:watch(function() return is_routing_or_dead(SUnit_Car_Wall_09.unit) end, 0, function() Phase_2_allied_assault_on_walls() end);
						end
					);
	
	--Start_Audio_Call_And_Response_Test();

end;

function Phase_2_allied_assault_siege_tower_2()
	bm:out("Allied_unit_2_use_siege() called");
	Use_Siege_Tower(
						bm,
						SUnit_Rom_West_05,
						Siege_Tower_04, 
						Building_Wall_Dock_Point_6, 
						function() 
							SUnit_Rom_West_05.uc:attack_unit(SUnit_Car_Wall_08.unit, true, true);	
							SUnit_Car_Wall_08.uc:attack_unit(SUnit_Rom_West_05.unit, true, true);
						end
					);
	bm:watch(function() return is_routing_or_dead(SUnit_Car_Wall_08.unit) end, 0, function() Phase_2_allied_assault_on_walls_2() end);
end;

function Phase_2_allied_assault_on_walls()
	bm:out("Allies, to the rally point West");
		SUnit_Rom_West_01.uc:goto_location_angle_width(v(-840, -125), r_to_d(0.0423762), 12.4, true);
		SUnit_Rom_West_03.uc:goto_location_angle_width(v(-860, -165), r_to_d(0.144674), 12.4, true);
		SUnit_Rom_West_06.uc:goto_location_angle_width(v(-864.433, -132.779), r_to_d(-0.320794), 12.4, true);
		SUnit_Rom_West_02.uc:goto_location_angle_width(v(-726, -305), r_to_d(0.0250231), 12.4, true);
		SUnit_Car_Wall_10.uc:goto_location_angle_width(v(-784.719, -243.311), r_to_d(1.61413), 46.567, true);
		SUnit_Car_Wall_05.uc:goto_location_angle_width(v(-536.121, -281.635), r_to_d(-0.772935), 51.5343, true);
		SUnit_Car_Wall_07.uc:goto_location_angle_width(v(-489.594, -224.346), r_to_d(-0.769771), 31.0525, true);
	bm:watch(function() return SUnit_Car_Wall_10.unit:position():distance_xz(v(-784.719, -243.311)) < 30 end, 50000, function() Allied_city_street_battle_1() end);
	bm:watch(function() return SUnit_Car_Wall_07.unit:position():distance_xz(v(-489.594, -224.346)) < 30 end, 50000, function() Allied_city_street_battle_2() end);
	bm:callback(function() Bombardment_West_Phase_2_A() end, 1000);
	bm:callback(function() Bombardment_West_Phase_2_B() end, 1000);
	Start_West_Effects_Phase_2()
	Start_Mid_Beach_Attack();
end;

function Phase_2_allied_assault_on_walls_2()
	bm:out("Allies, to the rally point East");
		SUnit_Rom_West_05.uc:goto_location_angle_width(v(-596, -324), r_to_d(1.51337), 29, true);
		SUnit_Car_Wall_08.uc:goto_location_angle_width(POS_Car_allies_rally_01, r_to_d(0.0423762), 20, true);
end;

function Bombardment_West_Phase_2_A()
	bm:remove_process("Salvo 1, fire!_1");
	bm:remove_process("Salvo 1, fire!_2");
	bm:remove_process("Salvo 1, fire!_3");
	bm:remove_process("Salvo 1, fire!_4");
	bm:out("Salvo 1, fire again!");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-514.6, 15, -525.3), v(-521, 28, -93)) end, 28000, "Salvo 1, fire again!_1");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-522.2, 15, -527.6), v(-551, 26, -122)) end, 31000, "Salvo 1, fire again!_2");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-529.9, 15, -528.6), v(-563, 26, -63)) end, 26000, "Salvo 1, fire again!_3");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-536.5, 15, -530.0), v(-568, 26, -122)) end, 33000, "Salvo 1, fire again!_4");
end;

function Bombardment_West_Phase_2_B()
	bm:remove_process("Salvo 2, fire!_1");
	bm:remove_process("Salvo 2, fire!_2");
	bm:remove_process("Salvo 2, fire!_3");
	bm:remove_process("Salvo 2, fire!_4");
	bm:out("Salvo 2, fire again!");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-928.1, 12.5, -430.0), v(-600, 26, -126)) end, 46000, "Salvo 2, fire again!_1");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-933.8, 12.5, -423.9), v(-618, 26, -110)) end, 38000, "Salvo 2, fire again!_2");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-938.2, 12.5, -417.9), v(-588, 26, -80)) end, 42000, "Salvo 2, fire again!_3");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-943, 12.5, -410), v(-635, 26, -84)) end, 50000, "Salvo 2, fire again!_4");
end;


------------------------------------------------------------------------------------------------
--------------------------------------- THIRD PHASE --------------------------------------------
------------------------------------------------------------------------------------------------


function Allied_city_street_battle_1()
	bm:out("Allies, Fight them in the streets_West");
	kill_on_rout(bm, SUnit_Car_Wall_09)
	SUnit_Rom_West_02.uc:goto_location(POS_Rom_allies_rally_01, true);
	SUnit_Rom_West_10.uc:goto_location(POS_Rom_allies_rally_01, true);
	SUnit_Rom_West_11.uc:goto_location(POS_Rom_allies_rally_01, true);
	SUnit_Car_Wall_10.uc:goto_location_angle_width(v(-648, -14), r_to_d(0.0), 20, true);
	bm:watch(function() return SUnit_Car_Wall_10.unit:position():distance_xz (v(-648, -14)) < 20 end, 1000, function() Allied_Final_Battle_1() end);
end;

function Allied_city_street_battle_2()
	bm:out("Allies, Fight them in the streets_East");
	kill_on_rout(bm, SUnit_Car_Wall_08)
	SUnit_Rom_West_05.uc:goto_location(POS_Rom_allies_rally_02, true);
	SUnit_Rom_West_12.uc:goto_location(POS_Rom_allies_rally_02, true);
	SUnit_Car_Wall_07.uc:goto_location_angle_width(v(-521.591, 27.0381), r_to_d(0.0), 20, true);
	SUnit_Car_Wall_05.uc:goto_location_angle_width(v(-522.591, -86.0381), r_to_d(0.0), 15, true);
	bm:watch(function() return SUnit_Car_Wall_05.unit:position():distance_xz (v(-525, -101)) < 20 end, 1000, function() Allied_Final_Battle_2() end);
	bm:watch(function() return SUnit_Car_Wall_07.unit:position():distance_xz (v(-531, -27)) < 20 end, 1000, function() Allied_Final_Battle_3() end);
end;


------------------------------------------------------------------------------------------------
--------------------------------------- FINAL PHASE --------------------------------------------
------------------------------------------------------------------------------------------------


function Allied_Final_Battle_1()
	bm:out("Allies, FINAL PUSH WEST");
	SUnit_Rom_West_01.uc:attack_unit(SUnit_Car_Wall_10.unit, true, true);
	SUnit_Rom_West_02.uc:attack_unit(SUnit_Car_Wall_10.unit, true, true);
	SUnit_Rom_West_03.uc:attack_unit(SUnit_Car_Wall_10.unit, true, true);
	bm:callback(function() Bombardment_West_Phase_3_A() end, 1000);
	bm:callback(function() Bombardment_West_Phase_3_B() end, 1000);
	Start_West_Effects_Phase_3()
	SUnit_Rom_West_11.uc:attack_unit(SUnit_Car_Wall_10.unit, true, true);
end;

function Allied_Final_Battle_2()
	bm:out("Allies, FINAL PUSH EAST");
	SUnit_Rom_West_05.uc:attack_unit(SUnit_Car_Wall_07.unit, true, true);
	SUnit_Rom_West_03.uc:attack_unit(SUnit_Car_Wall_07.unit, true, true);
	SUnit_Rom_West_10.uc:attack_unit(SUnit_Car_Wall_07.unit, true, true);
end;

function Allied_Final_Battle_3()
	bm:out("Allies, FINAL PUSH NORTH");
	SUnit_Rom_West_06.uc:attack_unit(SUnit_Car_Wall_05.unit, true, true);
	SUnit_Rom_West_12.uc:attack_unit(SUnit_Car_Wall_05.unit, true, true);
end;

function Bombardment_West_Phase_3_A()
	bm:remove_process("Salvo 1, fire again!_1");
	bm:remove_process("Salvo 1, fire again!_2");
	bm:remove_process("Salvo 1, fire again!_3");
	bm:remove_process("Salvo 1, fire again!_4");
	bm:out("Salvo 1, Final Bombardment!");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-514.6, 15, -525.3), v(-521, 28, -93)) end, 28000);
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-522.2, 15, -527.6), v(-551, 26, -122)) end, 31000);
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-529.9, 15, -528.6), v(-563, 26, -63)) end, 26000);
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-536.5, 15, -530.0), v(-568, 26, -122)) end, 33000);
end;

function Bombardment_West_Phase_3_B()
	bm:remove_process("Salvo 2, fire again!_1");
	bm:remove_process("Salvo 2, fire again!_2");
	bm:remove_process("Salvo 2, fire again!_3");
	bm:remove_process("Salvo 2, fire again!_4");
	bm:out("Salvo 2, Final Bombardment!");
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-928.1, 12.5, -430.0), v(-600, 26, -126)) end, 46000);
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-933.8, 12.5, -423.9), v(-618, 26, -110)) end, 38000);
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-938.2, 12.5, -417.9), v(-588, 26, -80)) end, 42000);
	bm:repeat_callback(function() bm:trigger_projectile_launch("rock_large_flammable",  v(-943, 12.5, -410), v(-635, 26, -84)) end, 50000);
end;
