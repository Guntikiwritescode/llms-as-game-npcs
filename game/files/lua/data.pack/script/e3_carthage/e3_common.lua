
--
-- Ship beaching behaviour
--


-- Send the ship to the shore along the supplied path
function Beach_Ship(bm, ship, sea_path, beach_path, callback, is_close_formation)

	local next_position = sea_path:get_next();
	
	if not next_position then
		Land_Ship_On_Shore(bm, ship, beach_path, callback);
		
		return;
	else
		ship.uc:goto_location(next_position);
		if not is_close_formation then
			ship.uc:loose_formation(false);
		end;
		
		bm:watch(function() return ship.unit:position():distance_xz(next_position) < 40 end, 1000, function() Beach_Ship(bm, ship, sea_path, beach_path, callback, true) end, ship.name .. "_Beaching");
	end;
end;


-- The ship has arrived offshore, give it the disembark order
function Land_Ship_On_Shore(bm, ship, beach_path, callback)

	ship.uc:perform_special_ability("dismount");

	--bm:watch(function() return ship.unit:is_idle() end, 0, function() bm:out("Script now thinks " .. ship.name .. " is idle -> in 25s the unit will be sent onwards") end);
	bm:watch(function() return ship.unit:is_idle() end, 25000, function() Move_Unit_Up_Beach(bm, ship, beach_path, callback, true) end, ship.name .. "_Beaching");
end;


-- The unit is now off the ship, move it up the beach to the beach_pos and then activate the callback
function Move_Unit_Up_Beach(bm, ship, beach_path, callback, is_first)

	--bm:out(ship.name .. " is moving up the beach");

	local next_loc = beach_path:get_next();
	
	if not next_loc then
		if callback then 
			callback();
			
			return;
		end;
	else
		local should_run = true;
		
		if next_loc.speed == false then
			should_run = false;
		end;
		
		if is_number(next_loc.bearing) then
			if is_first then
				ship.uc:goto_location_angle_width_q(next_loc.position, next_loc.bearing, next_loc.width, should_run);
			else
				ship.uc:goto_location_angle_width(next_loc.position, next_loc.bearing, next_loc.width, should_run);
			end;
		else
			if is_first then
				ship.uc:goto_location_q(next_loc.position, should_run);
			else
				ship.uc:goto_location(next_loc.position, should_run);
			end;
		end;
		
		bm:watch(function() return ship.unit:position():distance_xz(next_loc.position) < 30 end, 0, function() Move_Unit_Up_Beach(bm, ship, beach_path, callback, false) end, ship.name .. "_Beaching");
	end;
end;



function Stop_Beaching(bm, sunit)
	bm:remove_process(sunit.name .. "_Beaching");
end;


--
-- Siege tower docking behaviour
--

function Use_Siege_Tower(bm, sunit, siege_tower, building, callback, docking_callback)
	bm:out(sunit.name .. " is being told to go and pick up a siege tower at " .. v_to_s(siege_tower:position()));
	
	sunit.uc:occupy_vehicle(siege_tower, true);
	sunit.uc:set_invincible(true);
	
	bm:watch(
		function() 
			return sunit.unit:is_idle() 
		end, 
		0, 
		function() 
			bm:out(sunit.name .. " reckons it has now picked its siege tower up, in 10s we go to the walls");
			bm:callback(function() Push_Siege_Tower_To_Wall(bm, sunit, siege_tower, building, callback, docking_callback) end, 15000);
		end
	);
end;


function Push_Siege_Tower_To_Wall(bm, sunit, siege_tower, building, callback, docking_callback)

	-- Failsafe :: test that the sunit position is the same as the siege tower position.
	-- Sometimes the unit fails to get on the siege tower and we get through to here.
	-- If this happens grab the siege tower instead.
	
	if not (math.floor(sunit.unit:position():get_x()) == math.floor(siege_tower:position():get_x()) and
		math.floor(sunit.unit:position():get_z()) == math.floor(siege_tower:position():get_z())) then
		
		bm:out("WARNING :: " .. sunit.name .. " was instructed to push a siege tower to the wall but is not on top of it. Will try to grab the siege tower instead and go around again");
		bm:out("\t\t" .. sunit.name .. " is at " .. v_to_s(sunit.unit:position()) .. " and the target siege tower is at " .. v_to_s(siege_tower:position()));
		
		Use_Siege_Tower(bm, sunit, siege_tower, building, callback, docking_callback);
		
		return;
	end;


	if docking_callback then
		docking_callback();
	end;

	bm:out(sunit.name .. " pushing siege tower to wall");
	
	bm:out(sunit.name .. " is at " .. v_to_s(sunit.unit:position()) .. " and siege tower is at " .. v_to_s(siege_tower:position()));
	
	sunit.uc:attack_building(building);
	
	bm:watch(
		function() 
			return siege_tower:position():distance_xz(building:position()) < 30
		end, 
		0, 
		function() 
			bm:out(sunit.name .. " has a siege tower within 30m of the wall, going to next phase in 30 seconds!"); 
			
			-- if the unit was not invincible before picking up the siege tower via unit_max_casualties then set it to be not invincible again
			if not sunit.is_invincible_e3 then
				sunit.uc:set_invincible(false);
			end;
			
			bm:callback(function() callback() end, 30000) 
		end
	);
end;








function Move_To_Attack(bm, sunit, position, orientation, width, target_sunit, engage_distance, engage_callback, rout_proportion, rout_callback)
	sunit.uc:goto_location_angle_width(position, orientation, width, true);
	--bm:repeat_callback(function() sunit.uc:goto_location_angle_width(position, orientation, width, true) end, 10000, sunit.name .. "_Move_To_Attack");
	
	bm:watch(function() return sunit.unit:position():distance(target_sunit.unit:position()) < engage_distance end, 0, function() Move_To_Attack_Engage(bm, sunit, target_sunit, rout_proportion, engage_callback, rout_callback) end, sunit.name .. "_Move_To_Attack");
end;


function Move_To_Attack_Engage(bm, sunit, target_sunit, rout_proportion, engage_callback, rout_callback)
	bm:remove_process(sunit.name .. "_Move_To_Attack");

	bm:out(sunit.name .. " is moving to attack " .. target_sunit.name);
	
	if engage_callback then
		engage_callback();
	end;
	
	sunit.uc:attack_unit(target_sunit.unit, true, true);
	bm:callback(function() target_sunit.uc:attack_unit(sunit.unit, true, true) end, 4000, sunit.name .. "_Move_To_Attack");
	
	if rout_callback then
		if not is_number(rout_proportion) or rout_proportion < 0 or rout_proportion > 1 then
			bm:out("Warning:: assigned to watch a Move_To_Attack fight but the rout proportion is invalid. Source unit is " .. sunit.name .. ", target is " .. target_sunit.name .. " and rout_proportion is " .. tostring(rout_proportion));
			
			return;
		end;
	
		bm:watch(function() return is_routing_or_dead(target_sunit.unit) or unit_proportion_alive(target_sunit.unit) < rout_proportion end, 0, function() target_sunit.uc:morale_behavior_rout(); rout_callback() end, sunit.name .. "_Move_To_Attack");
	end;
end;




function kill_on_rout(bm, sunit)
	--bm:watch(function() return is_routing_or_dead(sunit.unit) end, 0, function() bm:out(sunit.name .. " is routing, killing it"); kill_on_rout_Action(bm, sunit) end);
end;


function Really_kill_on_rout(bm, sunit)
	bm:watch(function() return is_routing_or_dead(sunit.unit) end, 0, function() bm:out(sunit.name .. " is routing, killing it"); kill_on_rout_Action(bm, sunit) end);
end;



function kill_on_rout_Action(bm, sunit)
	if unit_proportion_alive(sunit.unit) > 0 then
		kill_unit_proportion(sunit.unit, 0.1);
		
		bm:callback(function() kill_on_rout_Action(bm, sunit) end, 1000);
	end;
end;



function Fade_Volume(bm, volume_type, start_value, end_value, t)
	local steps = math.floor(t * 10);
	local volume_step = (start_value - end_value) / steps;
	local new_volume = 0;
		
	for i = 1, steps do
		bm:callback(
			function()
				new_volume = math.floor(start_value - (volume_step * i));
				bm:out("Changing volume type " .. volume_type .. " to " .. new_volume);
				bm:set_volume(volume_type, math.floor(volume_step * i));
			end,
			(i * 100)
		);
	end;
	
	bm:callback(function() bm:set_volume(volume_type, end_volume) end, t);
end;



BOOL_Boat_Intro_Is_Playing = false;
BOOL_Elephant_Outro_Is_Playing = false;

function Esc_Key_Pressed()
	bm:out("Escape key has been pressed");
	
	if BOOL_Boat_Intro_Is_Playing then
		bm:out("Skipping boat intro");
		End_Boat_Intro_Cutscene(true);
	elseif BOOL_Elephant_Outro_Is_Playing then
		bm:out("Skipping elephant outro");
	end;
end;


-- location stuff
location = {
	position = nil,
	bearing = nil,
	width = nil,
	speed = nil
};

function location:new(new_pos, new_bearing, new_width, new_speed)
	
	-- type check our startup parameters

	if not is_vector(new_pos) then
		return false;
	end;
	
	loc = {};
	setmetatable(loc, self);
	
	self.__index = self;
	self.__tostring = function() return TYPE_LOCATION end;
	
	loc.position = new_pos;
	
	if is_number(new_bearing) and is_number(new_width) then
		loc.bearing = new_bearing;
		loc.width = new_width;
	end;
	
	if not is_nil(new_speed) then
		loc.speed = new_speed;
	end;
	
	return loc;
end;
