--
-- Roman Boats
--


Pos_Rom_Harbour_01_Attack = v(68,-460)
Orient_Rom_Harbour_01_Attack = r_to_d(-0.105174)
Width_Rom_Harbour_01_Attack = 97.9342

Pos_Rom_Harbour_02_Attack = v(-35.4,-492.87)
Orient_Rom_Harbour_02_Attack = r_to_d(-0.396)
Width_Rom_Harbour_02_Attack = 77

Pos_Rom_Harbour_03_Attack = v(-140.3,-544)
Orient_Rom_Harbour_03_Attack = r_to_d(-0.5)
Width_Rom_Harbour_03_Attack = 77


function Advance_Roman_Siege_Ships()
	SUnit_Rom_Harbour_01.uc:guard_mode(true);
	SUnit_Rom_Harbour_02.uc:guard_mode(true);
	SUnit_Rom_Harbour_03.uc:guard_mode(true);
	
	SUnit_Rom_Harbour_01.uc:goto_location_angle_width(Pos_Rom_Harbour_01_Attack, Orient_Rom_Harbour_01_Attack, Width_Rom_Harbour_01_Attack);
	SUnit_Rom_Harbour_02.uc:goto_location_angle_width(Pos_Rom_Harbour_02_Attack, Orient_Rom_Harbour_02_Attack, Width_Rom_Harbour_02_Attack);
	SUnit_Rom_Harbour_03.uc:goto_location(v(-140, -600));

	bm:callback(function() SUnit_Rom_Harbour_03.uc:goto_location_angle_width(Pos_Rom_Harbour_03_Attack, Orient_Rom_Harbour_03_Attack, Width_Rom_Harbour_03_Attack) end, 25000);
	
	bm:watch(function() return SUnit_Rom_Harbour_01.unit:position():distance_xz(Pos_Rom_Harbour_01_Attack) < 10 end, 5000, function() Rom_Harbour_01_In_Position() end);
	bm:watch(function() return SUnit_Rom_Harbour_02.unit:position():distance_xz(Pos_Rom_Harbour_02_Attack) < 10 end, 5000, function() Rom_Harbour_02_In_Position() end);
	bm:watch(function() return SUnit_Rom_Harbour_03.unit:position():distance_xz(Pos_Rom_Harbour_03_Attack) < 10 end, 5000, function() Rom_Harbour_03_In_Position() end);
end;


function Rom_Harbour_01_In_Position()
	Building_Wall_Breach_Point_01:change_is_destructible(true);
	SUnit_Rom_Harbour_01.uc:attack_building(Building_Wall_Breach_Point_01);
	bm:callback(function() Building_Wall_Breach_Point_01:change_is_destructible(false) end, 1000);
end;


function Rom_Harbour_02_In_Position()
	Rom_Harbour_02_Fires_On_Wall_Breach();
	
	bm:watch(function() return Building_Wall_Breach_Point_02:health() < 0.6 end, 0, function() Building_Wall_Breach_Point_02:change_is_destructible(false) end, "Breach_Point_HP_Watch");
end;


function Rom_Harbour_03_In_Position()
	Rom_Harbour_03_Fires_On_Beach();
end;


Rom_Art_Harbour_01 = {
	v(125, 15, -105),
	v(110, 15, -118)
};


Rom_Art_01_Docks_Target_List = {
	v(-20, 7, -25),
	v(-5, 7, -27)
};


Rom_Art_Harbour_02 = {
	v(-15, 20, -450),
	v(-46, 20, -467),
	v(-79, 20, -480)
};


Rom_Art_Harbour_03 = {
	v(-123, 20, -502),
	v(-154, 20, -519),
	v(-185, 20, -535)	
};
	

Rom_Art_02_Beach_Target_List = {
	v(-20, 14, -208)
};

	
Rom_Art_03_Beach_Target_List = {
	v(-362, 20, -160),
	v(-335, 20, -160),
	v(-172, 20, -160),
	v(-73, 20, -160)
};


Rom_Art_Int_01_Target_List = {
	v(-242, 16, -75),
	v(-256, 25, -91),
	v(-209, 32, -79),
	v(-177, 20, -80),
	v(-162, 27, -102),
	v(-8, 20, -143),
	v(15, 14, -91)
};


Rom_Art_Int_02_Target_List = {
	v(-129, 28, -75),
	v(-104, 30, -85),
	v(-85, 32, -85),
	v(-5, 12, -45),
	v(18, 10, -40),
	v(-95, 20, -30),
	v(-235, 18, -35),
	v(-220, 18, -28)
};

function Rom_Harbour_02_Fires_On_Wall_Breach()
	Start_Art_Cluster(SUnit_Rom_Harbour_02, Rom_Art_Harbour_02, nil, Rom_Art_02_Beach_Target_List, 8000, 2, 10);
end;


function Rom_Harbour_02_Fires_On_Beach()
	Start_Art_Cluster(SUnit_Rom_Harbour_02, Rom_Art_Harbour_02, nil, Rom_Art_03_Beach_Target_List, 8000, 30, 60);
end;


function Rom_Harbour_03_Fires_On_Beach()
	Start_Art_Cluster(SUnit_Rom_Harbour_03, Rom_Art_Harbour_03, nil, Rom_Art_03_Beach_Target_List, 8000, 30, 60);
end;


function Boats_Fire_Inside_City_01()
	Start_Art_Cluster(SUnit_Rom_Harbour_02, Rom_Art_Harbour_02, nil, Rom_Art_Int_01_Target_List, 10000, 30, 60);
	Start_Art_Cluster(SUnit_Rom_Harbour_03, Rom_Art_Harbour_03, nil, Rom_Art_Int_01_Target_List, 10000, 30, 60);
end;


function Boats_Fire_Inside_City_02()	
	Start_Art_Cluster(SUnit_Rom_Harbour_02, Rom_Art_Harbour_02, nil, Rom_Art_Int_02_Target_List, 10000, 30, 60);
	Start_Art_Cluster(SUnit_Rom_Harbour_03, Rom_Art_Harbour_03, nil, Rom_Art_Int_02_Target_List, 10000, 30, 60);
end;


function Rom_Harbour_01_Fires_On_Docks()
	Start_Art_Cluster(SUnit_Rom_Harbour_01, Rom_Art_Harbour_01, nil, Rom_Art_01_Docks_Target_List, 6000, 8, 10);
end;


function Stop_Rom_Harbour_01_Firing_On_Docks()
	Stop_Art_Cluster(SUnit_Rom_Harbour_01.name);
end;


POS_Car_Art_01_01 = v(-414, 32, -79);
POS_Car_Art_01_02 = v(-421, 32, -82);
POS_Car_Art_01_03 = v(-428, 32, -85);
POS_Car_Art_01_04 = v(-435, 32, -88);

Car_Art_01 = {
	POS_Car_Art_01_01,
	POS_Car_Art_01_02,
	POS_Car_Art_01_03,
	POS_Car_Art_01_04
};

POS_Car_Art_02_01 = v(-319, 20, 72);
POS_Car_Art_02_02 = v(-327, 20, 71);
POS_Car_Art_02_03 = v(-334, 20, 69);
POS_Car_Art_02_04 = v(-342, 20, 67);

Car_Art_02 = {
	POS_Car_Art_02_01,
	POS_Car_Art_02_02,
	POS_Car_Art_02_03,
	POS_Car_Art_02_04
};

POS_Car_Art_03_01 = v(-321, 20, 102);
POS_Car_Art_03_02 = v(-329, 20, 100);
POS_Car_Art_03_03 = v(-337, 20, 98);
POS_Car_Art_03_04 = v(-345, 20, 96);

Car_Art_03 = {
	POS_Car_Art_03_01,
	POS_Car_Art_03_02,
	POS_Car_Art_03_03,
	POS_Car_Art_03_04
};

POS_Car_Art_04_01 = v(22, 10, 72);
POS_Car_Art_04_02 = v(14, 10, 72);
POS_Car_Art_04_03 = v(6, 10, 72);
POS_Car_Art_04_04 = v(-2, 10, 72);

Car_Art_04 = {
	POS_Car_Art_04_01,
	POS_Car_Art_04_02,
	POS_Car_Art_04_03,
	POS_Car_Art_04_04
};

POS_Car_Art_05_01 = v(-170, 18, 108);
POS_Car_Art_05_02 = v(-178, 18, 108);
POS_Car_Art_05_03 = v(-186, 18, 108);
POS_Car_Art_05_04 = v(-194, 18, 108);

Car_Art_05 = {
	POS_Car_Art_05_01,
	POS_Car_Art_05_02,
	POS_Car_Art_05_03,
	POS_Car_Art_05_04
};

Art_01_Target_List = {
	SUnit_Rom_Beach_03,
	SUnit_Rom_Beach_04,
	SUnit_Rom_Beach_05,
	SUnit_Rom_Beach_06,
	SUnit_Rom_Main_03,
	SUnit_Rom_Main_04,
	SUnit_Rom_Main_10
}

Art_01_Target_Backup = {
	v(-310, -254),
	v(-300, -290),
	v(-315, -220),
	v(-350, -320),
	v(-300, -340)
};

Art_02_Target_List = Art_01_Target_List;
Art_03_Target_List = Art_01_Target_List;

Art_02_Target_Backup = Art_01_Target_Backup;
Art_03_Target_Backup = Art_01_Target_Backup;

Art_04_Target_List = {
	SUnit_Rom_Main_13,
	SUnit_Rom_Main_06
};

Art_04_Target_Backup = {
	v(-75, -270),
	v(-35, -300),
	v(-75, -230)
};

Art_05_Target_List = {
	SUnit_Rom_Beach_01,
	SUnit_Rom_Beach_02,
	SUnit_Rom_Main_11,
	SUnit_Rom_Main_12
};

Art_05_Target_Backup = {
	v(-190, -330),
	v(-220, -325),
	v(-200, -305)
};

-- supersafe mode
BOOL_Dont_Risk_Hitting_Siege_Tower = false;

function Start_Car_Artillery()
	bm:out("Starting Carthaginian artillery");
	
	Start_Art_Cluster(SUnit_Car_Art_01, Car_Art_01, Art_01_Target_List, Art_01_Target_Backup, 10000, 30, 60);
	Start_Art_Cluster(SUnit_Car_Art_02, Car_Art_02, Art_02_Target_List, Art_02_Target_Backup, 10000, 30, 60);
	Start_Art_Cluster(SUnit_Car_Art_03, Car_Art_03, Art_03_Target_List, Art_03_Target_Backup, 10000, 30, 60);
	Start_Art_Cluster(SUnit_Car_Art_04, Car_Art_04, Art_04_Target_List, Art_04_Target_Backup, 10000, 30, 60);
	Start_Art_Cluster("SUnit_Car_Art_05", Car_Art_05, Art_05_Target_List, Art_05_Target_Backup, 10000, 30, 60);
end;


function Start_Art_Cluster(sunit, art_list, target_list, backup_target_list, reload_time, max_offset_from_target, min_distance_to_tower)
	local cluster_name = "";
	
	if is_scriptunit(sunit) then
		cluster_name = sunit.name;
		
		sunit.uc:set_invincible(true);
	else
		cluster_name = sunit;
	end;
	
	Stop_Art_Cluster(cluster_name);
		

	for i = 1, #art_list do
		local start_offset = (math.random(0, 100) * 100);
		
		-- bm:out("Starting artillery cluster " .. cluster_name .. ", piece " .. i .. " in " .. start_offset .. "ms");
			
		bm:callback(
			function()						
				bm:repeat_callback(
					function()
						if BOOL_Dont_Risk_Hitting_Siege_Tower or not target_list then
							Fire_Art_Piece(bm, cluster_name..tostring(i), art_list[i], backup_target_list[math.random(1, #backup_target_list)], backup_target_list, max_offset_from_target, min_distance_to_tower);
						else
							Fire_Art_Piece(bm, cluster_name..tostring(i), art_list[i], target_list[math.random(1, #target_list)].unit:position(), backup_target_list, max_offset_from_target, min_distance_to_tower);
						end;
					end,
					reload_time,
					cluster_name .. "_Artillery"
				);
			end, 
			start_offset,
			cluster_name .. "_Artillery"
		);
	end;
end;


function Stop_Art_Cluster(sunit_name)
	bm:remove_process(sunit_name .. "_Artillery");
end;


function Fire_Art_Piece(bm, name, source, target_unit_pos, backup_target_list, max_offset_from_target, min_distance_to_tower)

	local target_pos = nil;
				
	if target_unit_pos:get_y() < 0 then
		target_pos = v(target_unit_pos:get_x(), 0, target_unit_pos:get_z());
	else
		target_pos = target_unit_pos;
	end;
	
	local target_pos_with_offset = get_position_near_target(target_pos, 0, max_offset_from_target);
	
	-- if the position we've picked is too close to any siege towers then re-enter this function with a position from the backup target list
	for i = 1, #assault_equipment_table do
		if target_pos_with_offset:distance_xz(assault_equipment_table[i]:position()) < min_distance_to_tower then
			Fire_Art_Piece(bm, name, source, backup_target_list[math.random(1, #backup_target_list)], backup_target_list, max_offset_from_target, min_distance_to_tower)
			
			return;
		end;
	end;
	
	--bm:out("triggering projectile " .. name .. " launch from " .. v_to_s(source) .. " to " .. v_to_s(target_pos_with_offset));
	
	bm:trigger_projectile_launch("rock_large_flammable", source, target_pos_with_offset);
end;