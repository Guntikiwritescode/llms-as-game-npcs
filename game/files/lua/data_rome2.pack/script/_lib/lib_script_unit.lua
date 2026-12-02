
----------------------------------------------------------------------------------------------------------
-- **************************************************************************************************** --
----------------------------------------------------------------------------------------------------------
--
--	SCRIPT UNIT
--
--	An encapsulation of the way we tend to set up units and a shorthand method of setting that data up.
--  Scripters can save themselves a fair bit of copy+pasting by setting up a script unit in place of individual
--	units and unitcontrollers, and then get the data out of the script unit later when they need it.
--
--
--	PARAMETERS:
--	On Creation:
--	ARMY that the unit belongs to
--	STRING name for the unit (must match given name in xml

--	Once a script unit is created, the actual unit it contains can be retrieved by referring to
--	sunit.unit
--
--	It's unitcontroller can be retrieved via:-
--
--	sunit.uc;
--
--	The position the unit started the battle in can be retrieved via:-
--
--	sunit.start_position;
--	sunit.start_bearing;
--	sunit.start_width;

----------------------------------------------------------------------------------------------------------

--[[

	SAMPLE USAGE:
			
	SUnit_Player_01 = script_unit:new(Army_Player, "Player_General"); -- declare/set-up the unit, controller and other stuff
	SUnit_Player_02 = script_unit:new(Army_Player, "Player_Cav_01");
	SUnit_Enemy_01 = script_unit:new(Army_Enemy, "Enemy_Inf_01");
	
	-- sample script sending player unit #1 to attack enemy unit #1, and player unit #2 to move to player unit #1's start position
	
	SUnit_Player_01.uc:attack_unit(SUnit_Enemy_01.unit);
	SUnit_Player_02.uc:goto_location_angle_width(SUnit_Player_01.start_position, SUnit_Player_01.start_bearing, SUnit_Player_01.start_width);
]]


script_unit = {
	bm = nil,
	alliance = nil,
	army = nil,
	unit = nil,
	uc = nil,
	start_position = nil,
	start_bearing = nil,
	start_width = nil
};


function script_unit:new(new_army, new_ref)
	bm = get_bm();
	
	-- type check our startup parameters
	if not is_army(new_army) then
		script_error("ERROR: Couldn't create script unit, army parameter " .. tostring(new_army) .. " is invalid");
		
		return false;
	end;
	
	if not is_string(new_ref) then
		if not is_number(new_ref) then
			script_error("ERROR: Couldn't create script unit, name parameter " .. tostring(new_ref) .. " is not a string or a number");
		
			return false;
		end;
	end;
		
	local new_unit = nil;
	local is_reinforcement = false;
	local reinforcing_ref = new_ref;
	
	-- try and reference this unit
	if pcall(function() new_unit = new_army:units():item(new_ref) end) then
		-- call succeeded
		
	else
		-- if new_ref is a number at this point, then subtract the number of units in the regular army to make the ref for the reinforcing army
		-- so that if the first army contains 15 units and we're looking for unit #16, this will look for unit #1 in the reinforcing army				
		if is_number(reinforcing_ref) then
			reinforcing_ref = reinforcing_ref - new_army:units():count();
		end;
	
		if pcall(function() new_unit = new_army:get_reinforcement_units():item(reinforcing_ref) end) then
			is_reinforcement = true;
			if is_number(reinforcing_ref) then
				new_ref = "R_" .. reinforcing_ref;
			end;
			-- call succeeded
		else		
			script_error("ERROR: Couldn't create script unit -> could not find a unit in army " .. tostring(new_army) .. " with the name " .. tostring(new_ref) .. " or a unit in the reinforcing units with the name " .. tostring(reinforcing_ref));
			return false;
		end;
	end;
	
	
	-- set up the script unit
	su = {};
	setmetatable(su, self);
	
	self.__index = self;
	self.__tostring = function() return TYPE_SCRIPT_UNIT end;
	
	su.bm = bm;
	su.name = new_ref;
	su.army = new_army;
	
	-- work out which alliance this unit is in
	local alliances = bm:alliances();
	for i = 1, alliances:count() do
		if contains_unit(alliances:item(i), new_unit) then
			su.alliance = alliances:item(i);	
			break;
		end;
	end;
	
	-- check that we found an alliance for it
	if not su.alliance then
		script_error("WARNING: Trying to create script_unit " .. new_ref .. " but couldn't work out which alliance it belongs to");
	end;
	
	su.unit = new_unit;	
	su.uc = create_unitcontroller(new_army, new_unit);
			
	su.start_position = new_unit:ordered_position();
	su.start_bearing = new_unit:bearing();
	su.start_width = new_unit:ordered_width();
	
	return su;
end;


function script_unit:goto_start_location(should_run)
	get_bm():out(self.name .. " moving to start location " .. v_to_s(self.start_position));
	self.uc:goto_location_angle_width(self.start_position, self.start_bearing, self.start_width, should_run); 
end;


function script_unit:teleport_to_start_location()
	self.uc:teleport_to_location(self.start_position, self.start_bearing, self.start_width); 
end;


function script_unit:teleport_to_start_location_offset(x_offset, z_offset)
	if not is_number(x_offset) then
		script_error(self.name .. " ERROR: teleport_to_start_location_offset() called but suppled x_offset [" .. tostring(x_offset) .. "] is not a number");
		return;
	end;
	
	if not is_number(z_offset) then
		script_error(self.name .. " ERROR: teleport_to_start_location_offset() called but suppled z_offset [" .. tostring(z_offset) .. "] is not a number");
		return;
	end;

	local bearing = d_to_r(self.start_bearing);
	local x_pos = self.start_position:get_x() + x_offset * math.cos(bearing) + z_offset * math.sin(bearing);
	local z_pos = self.start_position:get_z() - x_offset * math.sin(bearing) + z_offset * math.cos(bearing);
	local destination = v(x_pos, z_pos);
		
	-- get_bm():out(self.name .. " teleporting from " .. v_to_s(self.start_position) .. " to " .. v_to_s(destination));

	self.uc:teleport_to_location(destination, self.start_bearing, self.start_width); 
end;





function script_unit:move_to_position_offset(x_offset, z_offset, should_run)
	if not is_number(x_offset) then
		script_error(self.name .. " ERROR: move_to_position_offset() called but suppled x_offset [" .. tostring(x_offset) .. "] is not a number");
		return;
	end;
	
	if not is_number(z_offset) then
		script_error(self.name .. " ERROR: move_to_position_offset() called but suppled z_offset [" .. tostring(z_offset) .. "] is not a number");
		return;
	end;

	local bearing = d_to_r(self.start_bearing);
	local x_pos = self.unit:position():get_x() + x_offset * math.cos(bearing) + z_offset * math.sin(bearing);
	local z_pos = self.unit:position():get_z() - x_offset * math.sin(bearing) + z_offset * math.cos(bearing);
	local destination = v(x_pos, z_pos);
		
	-- get_bm():out(self.name .. " teleporting from " .. v_to_s(self.start_position) .. " to " .. v_to_s(destination));

	self.uc:goto_location(destination, should_run); 
end;








function script_unit:set_current_patrol(pm)
	if is_patrolmanager(pm) then
		self.current_patrol = pm;
	else
		script_error(self.name .. " ERROR: set_current_patrol() called but supplied object is not a patrol manager");
	end;
end;


function script_unit:stop_current_patrol()
	if self.current_patrol and is_patrolmanager(self.current_patrol) and self.current_patrol.is_running then
		self.current_patrol:stop();
	end;
end;


function script_unit:teleport_to_cached_location()
	if is_vector(self.cached_pos) and is_number(self.cached_bearing) and is_number(self.cached_width) then
		self.uc:teleport_to_location(self.cached_pos, self.cached_bearing, self.cached_width);
	end;
end;














function cache_position(obj)
	if is_scriptunit(obj) then
		obj.cached_pos = obj.unit:position();
		obj.cached_bearing = obj.unit:bearing();
		obj.cached_width = obj.unit:ordered_width();
	elseif is_table(obj) then
		for i = 1, #obj do
			cache_position(obj[i]);
		end;
	end;
end;


function has_moved(obj, pos, dist)
	if is_scriptunit(obj) then
		if not is_nil(pos) and not is_vector(pos) then
			script_error("ERROR: has_moved() called but supplied position " .. tostring(pos) .. " is not a vector!");
			
			return false;
		end;
		
		if not is_number(dist) then
			if not is_nil(dist) then 
				script_error("ERROR: has_moved() called but supplied distance " .. tostring(pos) .. " is not a number!");
			
				return false;
			end;
			
			dist = 3;
		end;
	
		local cached_pos = obj.cached_pos;
				
		if not cached_pos then
			script_error(obj.name .. " ERROR: has_moved() called but position was never cached with cache_position()!")
			
			return false;
		end;
		
		if pos then
			-- return true if the unit is currently more than 3m closer to the specified pos than it was
			return obj.unit:position():distance(pos) + dist < cached_pos:distance(pos);
		end;
		
		return obj.unit:position():distance(cached_pos) > 1;

	elseif is_table(obj) then
		for i = 1, #obj do
			has_moved(obj[i], pos, dist);
		end;
	end;
end;






function cache_health(obj)
	if is_scriptunit(obj) then
		obj.cached_hp = unit_proportion_alive(obj.unit);
	elseif is_table(obj) then
		for i = 1, #obj do
			cache_health(obj[i]);
		end;
	end;
end;


function has_taken_casualties(obj)
	if is_scriptunit(obj) then
		local cached_hp = obj.cached_hp;
		
		if not cached_hp then
			script_error(obj.name .. " ERROR: has_taken_casualties() called but hp was never cached with cache_health()!")
			
			return false;
		end;
		
		return unit_proportion_alive(obj.unit) < cached_hp;
	elseif is_table(obj) then
		for i = 1, #obj do
			has_taken_casualties(obj[i]);
		end;
	end;
end;
