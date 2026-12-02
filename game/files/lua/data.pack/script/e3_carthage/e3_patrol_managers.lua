-- patrol manager declarations

PM_Rom_Beach_04_Lower_Beach = patrol_manager:new(
	"Rom_Beach_04_Lower_Beach",
	SUnit_Rom_Beach_04,
	Armies_Car,
	5,
	20,
	20
);

PM_Rom_Beach_04_Lower_Beach:add_waypoint(v(-252.4, -317.05), true, r_to_d(-0.673), 9.26);
PM_Rom_Beach_04_Lower_Beach:add_waypoint(v(-236.7,-273.38), true, r_to_d(0.143), 22.5);


PM_Rom_Beach_05_Lower_Beach = patrol_manager:new(
	"Rom_Beach_05_Lower_Beach",
	SUnit_Rom_Beach_05,
	Armies_Car,
	5,
	20,
	20
);

PM_Rom_Beach_05_Lower_Beach:set_completion_callback(
	function()
		SUnit_Rom_Beach_05.uc:occupy_zone(v(-300, -243), true);
		SUnit_Rom_Beach_05.uc:attack_unit_q(SUnit_Car_Wall_11.unit, true, true);
		SUnit_Car_Wall_11.uc:attack_unit(SUnit_Rom_Beach_05.unit, true, true);
	end
);

PM_Rom_Beach_05_Lower_Beach:add_waypoint(v(-271.794, -293.705), true, r_to_d(-0.72), 13.44);



PM_Rom_Main_10_Upper_Beach = patrol_manager:new(
	"Rom_Beach_10_Lower_Beach",
	SUnit_Rom_Main_10,
	Armies_Car,
	1
);

PM_Rom_Main_10_Upper_Beach:add_waypoint(v(-252.257, -236.42), false, r_to_d(0.11), 23.13);
PM_Rom_Main_10_Upper_Beach:add_waypoint(v(-256.227, -200.97), true, r_to_d(0.046), 39.85);







PM_Rom_West_13_Upper_Beach = patrol_manager:new(
	"Rom_West_13_Upper_Beach",
	SUnit_Rom_West_13,
	Armies_Car,
	10
);

PM_Rom_West_13_Upper_Beach:add_waypoint(v(-450.9, -303), true, r_to_d(0.857), 20.25);
PM_Rom_West_13_Upper_Beach:add_waypoint(v(-391, -241), true, r_to_d(0.848), 17.5);
PM_Rom_West_13_Upper_Beach:add_waypoint(v(-305, -183), true, r_to_d(0.848), 17.5);
PM_Rom_West_13_Upper_Beach:add_waypoint(v(-229.17, -180.22), true, r_to_d(0.049), 17.2);






PM_Rom_West_14_Upper_Beach = patrol_manager:new(
	"Rom_West_14_Upper_Beach",
	SUnit_Rom_West_14,
	Armies_Car,
	10
);

PM_Rom_West_14_Upper_Beach:add_waypoint(v(-476, -324), true, r_to_d(0.857), 20.25);
PM_Rom_West_14_Upper_Beach:add_waypoint(v(-382.373, -227.77), true, r_to_d(0.848), 17.5);
PM_Rom_West_14_Upper_Beach:add_waypoint(v(-305, -183), true, r_to_d(0.848), 17.5);
PM_Rom_West_14_Upper_Beach:add_waypoint(v(-209.99, -181.15), true, r_to_d(0.049), 17.2);




PM_Rom_West_15_Upper_Beach = patrol_manager:new(
	"Rom_West_15_Upper_Beach",
	SUnit_Rom_West_15,
	Armies_Car,
	10
);

PM_Rom_West_15_Upper_Beach:add_waypoint(v(-460.9, -318), true, r_to_d(0.857), 20.25);
PM_Rom_West_15_Upper_Beach:add_waypoint(v(-300.07, -180.85), true, r_to_d(1.288), 18.3);
PM_Rom_West_15_Upper_Beach:add_waypoint(v(-305, -183), true, r_to_d(0.848), 17.5);
PM_Rom_West_15_Upper_Beach:add_waypoint(v(-190.82, -182.08), true, r_to_d(0.049), 17.2);




PM_Rom_West_16_Upper_Beach = patrol_manager:new(
	"Rom_West_16_Upper_Beach",
	SUnit_Rom_West_16,
	Armies_Car,
	10
);

PM_Rom_West_16_Upper_Beach:add_waypoint(v(-450, -315), true, r_to_d(0.857), 20.25);
PM_Rom_West_16_Upper_Beach:add_waypoint(v(-304.07, -182.85), true, r_to_d(1.288), 18.3);
PM_Rom_West_16_Upper_Beach:add_waypoint(v(-305, -183), true, r_to_d(0.848), 17.5);
PM_Rom_West_16_Upper_Beach:add_waypoint(v(-171.636, -183.012), true, r_to_d(0.049), 17.2);








PM_Rom_Back_St_01 = patrol_manager:new(
	"Rom_Back_St_01",
	SUnit_Rom_Back_St_01,
	Armies_Car,
	1,
	15,
	15
 );
 
PM_Rom_Back_St_01:set_completion_callback(function() SUnit_Rom_Back_St_01.uc:attack_unit(SUnit_Car_Art_03.unit, true, true) end);

PM_Rom_Back_St_01:set_width(20);
PM_Rom_Back_St_01:add_waypoint(v(-200, -156), true);
PM_Rom_Back_St_01:add_waypoint(v(-200, -134), true);
--PM_Rom_Back_St_01:add_waypoint(v(-305, -107), true);
PM_Rom_Back_St_01:add_waypoint(v(-313, 20), true);


PM_Rom_Back_St_02 = patrol_manager:new(
	"Rom_Back_St_02",
	SUnit_Rom_Back_St_02,
	Armies_Car,
	1,
	15,
	15
);

PM_Rom_Back_St_02:set_completion_callback(function() SUnit_Rom_Back_St_02.uc:attack_unit(SUnit_Car_Art_02.unit, true, true) end);

PM_Rom_Back_St_02:set_width(20);
PM_Rom_Back_St_02:add_waypoint(v(-200, -156), true);
PM_Rom_Back_St_02:add_waypoint(v(-200, -134), true);
--PM_Rom_Back_St_02:add_waypoint(v(-305, -107), true);
PM_Rom_Back_St_02:add_waypoint(v(-313, 20), true);






PM_Rom_Back_St_03 = patrol_manager:new(
	"Rom_Back_St_03",
	SUnit_Rom_Back_St_03,
	Armies_Car,
	1,
	15,
	15
);

PM_Rom_Back_St_03:set_completion_callback(function() SUnit_Rom_Back_St_03.uc:attack_unit(SUnit_Car_Art_01.unit, true, true) end);

PM_Rom_Back_St_03:set_width(20);
PM_Rom_Back_St_03:add_waypoint(v(-200, -156), true);
PM_Rom_Back_St_03:add_waypoint(v(-200, -134), true);
--PM_Rom_Back_St_03:add_waypoint(v(-305, -107), true);
PM_Rom_Back_St_03:add_waypoint(v(-440, -37), true);




PM_Rom_Back_St_04 = patrol_manager:new(
	"Rom_Back_St_04",
	SUnit_Rom_Back_St_04,
	Armies_Car,
	1,
	15,
	15
);

PM_Rom_Back_St_04:set_completion_callback(function() SUnit_Rom_Back_St_04.uc:attack_unit(SUnit_Car_Art_02.unit, true, true) end);
									
PM_Rom_Back_St_04:set_width(20);
PM_Rom_Back_St_04:add_waypoint(v(-200, -156), true);
PM_Rom_Back_St_04:add_waypoint(v(-200, -134), true);
--PM_Rom_Back_St_04:add_waypoint(v(-305, -107), true);
PM_Rom_Back_St_04:add_waypoint(v(-313, 20), true);
	