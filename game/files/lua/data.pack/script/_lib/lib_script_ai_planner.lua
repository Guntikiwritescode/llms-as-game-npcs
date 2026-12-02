

---------------------------------------------------------------
--
-- SCRIPT AI PLANNER
--
---------------------------------------------------------------


SCRIPT_AI_PLANNER_NO_ORDER = 0;
SCRIPT_AI_PLANNER_DEFEND_POSITION = 1;
SCRIPT_AI_PLANNER_ATTACK_UNIT = 2;
SCRIPT_AI_PLANNER_MERGE_INTO = 3;
SCRIPT_AI_PLANNER_PATROL = 4;
SCRIPT_AI_PLANNER_DEFEND_POSITION_OF_SUNIT = 5;
SCRIPT_AI_PLANNER_MOVE_TO_POSITION = 6;
SCRIPT_AI_PLANNER_MOVE_TO_POSITION_OF_SUNIT = 7;

__script_ai_planner_debug = false;


script_ai_planner = {
	bm = nil,
	name = "",
	alliance = nil,
	planner = nil,
	current_order = SCRIPT_AI_PLANNER_NO_ORDER,
	current_dest = nil,
	current_radius = nil,
	is_debug = false,
	merge_target = false,
	merge_distance = 120,
	enemy_distance = 100,
	waypoint_distance = 75,
	sunit_list = {}
};

function script_ai_planner:new(new_name, new_sunit_list)
	local bm = get_bm();

	local sai = {};
	
	setmetatable(sai, self);
	self.__index = self;
	self.__tostring = function() return TYPE_SCRIPT_AI_PLANNER end;
	
	if not is_string(new_name) then
		script_error("ERROR: tried to create script_ai_planner but supplied name " .. tostring(name) .. " is not a string!");
		
		return false;
	end;
	
	if not is_table(new_sunit_list) then
		script_error("ERROR: tried to create script_ai_planner but supplied sunit list " .. tostring(new_sunit_list) .. " is not a table!");
		
		return false;
	end;
	
	if not is_scriptunit(new_sunit_list[1]) then
		script_error("ERROR: tried to create script_ai_planner but first element in sunit list is not a sunit, it is a " .. tostring(new_sunit_list[1]));
		
		return false;
	end;
	
	-- cache alliance
	sai.alliance = new_sunit_list[1].alliance;
	
	sai.planner = sai.alliance:create_ai_unit_planner();
	
	sai.bm = bm;
	sai.name = new_name;
	sai.sunit_list = {};
	sai.waypoint_list = {};
	
	if not sai:add_sunits(new_sunit_list) then
		return false;
	end;
	
	return sai;
end;


function script_ai_planner:set_debug(value)
	if value or value == nil then
		self.is_debug = true;
	else
		self.is_debug = false;
	end; 	
end;


function script_ai_planner:set_debug_all(value)
	if value or value == nil then
		__script_ai_planner_debug = true;
	else
		__script_ai_planner_debug = false;
	end
end;


function script_ai_planner:add_sunits(input)	
	-- construct a table out of our input (if it's not already)
	if is_scriptunit(input) then
		input = {input};
	end;

	if not is_table(input) then
		script_error(self.name .. " ERROR: add_sunits() called but supplied list " .. tostring(input) .. " is not a table or a sunit!");
		
		return false;
	end;
	
	-- make a copy of our input in case bits of it start disappearing
	-- as we remove units from other script_ai_planners
	local new_sunits = {};
	
	for i = 1, #input do
		new_sunits[i] = input[i];
	end;
	
	local count_sunits_added = 0;
	
	for i = 1, #new_sunits do
		local new_sunit = new_sunits[i];
	
		if not is_scriptunit(new_sunit) then
			script_error(self.name .. " ERROR: add_sunits() called but object " .. i .. " in list is not a scriptunit but a " .. tostring(new_sunit));
			
			return false;
		end;
		
		-- check that this scriptunit is in the same alliance
		if new_sunit.alliance ~= self.alliance then
			script_error(self.name .. " ERROR: add_sunits() called but scriptunit " .. i .. " in list, " .. new_sunit.name .. ", is not of required alliance " .. tostring(self.alliance) .. " but of alliance " .. tostring(new_sunit.alliance) .. " instead");
			
			return false;
		end;
		
		-- check to see if we already have this sunit
		local skip_sunit = false;
		
		for j = 1, #self.sunit_list do
			if new_sunit.name == self.sunit_list[j].name then
				skip_sunit = true;
			end;
		end;
		
		if not skip_sunit then
			-- add this sunit to our internal list
								
			table.insert(self.sunit_list, new_sunit);
						
			-- if this sunit is currently attached to a different script_ai_planner, detach it
			if new_sunit.planner then
				new_sunit.planner:remove_sunits(new_sunit);
			end;
			
			-- add unit to planner
			self.planner:add_units(new_sunit.unit);
			
			-- register this planner on the sunit
			new_sunit.planner = self;
						
			count_sunits_added = count_sunits_added + 1;
		else
			skip_sunit = false;
		end;
	end;
	
	if self.is_debug or __script_ai_planner_debug then
		self.bm:out(self.name .. ":add_sunits() called, added " .. count_sunits_added .. " sunits");
	end;
	
	return true;
end;


function script_ai_planner:remove_sunits(input)
	local sunits = input;
	
	-- construct a table out of our input (if it's not already)
	if is_scriptunit(input) then
		sunits = {input};
	end; 
	
	if not is_table(sunits) then
		script_error(self.name .. " ERROR: remove_sunits() called but supplied list " .. tostring(sunits) .. " is not a table or a sunit!");
		
		return false;
	end;
	
	local count_sunits_deleted = 0;
	
	for i = 1, #sunits do
		local current_sunit = sunits[i];
	
		if not is_scriptunit(current_sunit) then
			script_error(self.name .. " ERROR: remove_sunits() called but object " .. i .. " in list is not a scriptunit but a " .. tostring(current_sunit));
			
			return false;
		end;

		-- try and remove this sunit
		for j = 1, #self.sunit_list do
			if current_sunit.name == self.sunit_list[j].name then
				count_sunits_deleted = count_sunits_deleted + 1;
								
				table.remove(self.sunit_list, j);
								
				-- remove from our planner object
				self.planner:remove_units(current_sunit.unit);
				
				-- unmark this sunit
				current_sunit.planner = nil;
				
				break;
			end;
		end;
	end;

	if self.is_debug or __script_ai_planner_debug then
		self.bm:out(self.name .. ":remove_sunits() called, removed " .. count_sunits_deleted .. " sunits");
	end;
end;



function script_ai_planner:defend_position(pos, radius)
	if not is_vector(pos) then
		script_error(self.name .. " ERROR: defend_position() called but supplied position " .. tostring(pos) .. " is not a vector!");
		
		return false;
	end;
	
	if not is_number(radius) then
		script_error(self.name .. " ERROR: defend_position() called but supplied radius " .. tostring(radius) .. " is not a number!");
		
		return false;
	end;
	
	self.bm:remove_process(self.name);
	
	self.current_order = SCRIPT_AI_PLANNER_DEFEND_POSITION;
	
	if (self.is_debug or __script_ai_planner_debug) then
		self.bm:out(self.name .. ":defend_position() called, position is " .. v_to_s(pos) .. ", radius is " .. tostring(radius));
	end;
	
	self:defend_position_action(pos, radius);
end;



-- part of defend_position that does the action. Not to be called externally as it doesn't cancel other processes
function script_ai_planner:defend_position_action(pos, radius)

	-- give the order to our units
	self.planner:defend_position(pos, radius);
		
	self.current_dest = pos;
	self.current_radius = radius;
end;



function script_ai_planner:defend_position_of_sunit(sunit, radius, rout_callback)
	if not is_scriptunit(sunit) then
		script_error(self.name .. " ERROR: defend_position_of_sunit() called but supplied sunit " .. tostring(sunit) .. " is not a scriptunit!");
		
		return false;
	end;
	
	if not is_number(radius) then
		script_error(self.name .. " ERROR: defend_position_of_sunit() called but supplied radius " .. tostring(radius) .. " is not a number!");
		
		return false;
	end;
	
	if not is_function(rout_callback) then
		rout_callback = nil;
	end;
	
	-- give the order to our units
	self.current_order = SCRIPT_AI_PLANNER_DEFEND_POSITION_OF_SUNIT;
	
	local pos = sunit.unit:position();
		
	if (self.is_debug or __script_ai_planner_debug) then
		self.bm:out(self.name .. ":defend_position_of_sunit() called, target is " .. sunit.name .. " at " .. v_to_s(pos));
	end;
	
	self:defend_position_action(pos, radius);
	
	-- watch for our target unit routing
	self.bm:watch(
		function()
			return is_routing_or_dead(sunit.unit)
		end,
		0,
		function()
			self:defend_position_of_sunit_complete(sunit, radius, rout_callback);
		end,
		self.name
	);
	
	-- watch for our target unit moving and update if it moves too far away from our current destination
	self.bm:watch(
		function()
			return sunit.unit:position():distance(self.current_dest) > 25
		end,
		0,
		function()
			self:defend_position_action(sunit.unit:position(), radius)
		end,
		self.name
	);
end;






function script_ai_planner:defend_position_of_sunit_complete(sunit, radius, rout_callback)
	if (self.is_debug or __script_ai_planner_debug) then
		self.bm:out(self.name .. ":defend_position_of_sunit() has completed, target " .. sunit.name .. " is routing or dead. Remaining at " .. v_to_s(self.current_dest) .. " until ordered otherwise");
	end;
	
	self.bm:remove_process(self.name);
	
	if is_function(rout_callback) then
		rout_callback();
	end;
end;



function script_ai_planner:move_to_position(pos)
	if not is_vector(pos) then
		script_error(self.name .. " ERROR: move_to_position() called but supplied position [" .. tostring(pos) .. "] is not a vector!");
		
		return false;
	end;
	
	self.bm:remove_process(self.name);
	
	if self.is_debug or __script_ai_planner_debug then
		self.bm:out(self.name .. ":move_to_position() called, position is " .. v_to_s(pos));
	end;
	
	self.current_order = SCRIPT_AI_PLANNER_MOVE_TO_POSITION;

	self:move_to_position_action(pos);
end;



-- part of move_to_position that does the action. Not to be called externally as it doesn't cancel other processes
function script_ai_planner:move_to_position_action(pos)

	-- give the order to our units
	self.planner:move_to_position(pos);
		
	self.current_dest = pos;
end;



function script_ai_planner:move_to_position_of_sunit(sunit, rout_callback)
	if not is_scriptunit(sunit) then
		script_error(self.name .. " ERROR: move_to_position_of_sunit() called but supplied sunit " .. tostring(sunit) .. " is not a scriptunit!");
		
		return false;
	end;
	
	if not is_function(rout_callback) then
		rout_callback = nil;
	end;
	
	-- give the order to our units
	self.current_order = SCRIPT_AI_PLANNER_MOVE_TO_POSITION_OF_SUNIT;
	
	local pos = sunit.unit:position();
		
	if (self.is_debug or __script_ai_planner_debug) then
		self.bm:out(self.name .. ":move_to_position_of_sunit() called, target is " .. sunit.name .. " at " .. v_to_s(pos));
	end;
	
	self:move_to_position_action(pos);
	
	-- watch for our target unit routing
	self.bm:watch(
		function()
			return is_routing_or_dead(sunit.unit)
		end,
		0,
		function()
			self:move_to_position_of_sunit_complete(sunit, rout_callback);
		end,
		self.name
	);
	
	-- watch for our target unit moving and update if it moves too far away from our current destination
	self.bm:watch(
		function()
			return sunit.unit:position():distance(self.current_dest) > 25
		end,
		0,
		function()
			self:move_to_position_action(sunit.unit:position())
		end,
		self.name
	);
end;



function script_ai_planner:move_to_position_of_sunit_complete(sunit, rout_callback)
	if (self.is_debug or __script_ai_planner_debug) then
		self.bm:out(self.name .. ":move_to_position_of_sunit() has completed, target " .. sunit.name .. " is routing or dead. Remaining at " .. v_to_s(self.current_dest) .. " until ordered otherwise");
	end;
	
	self.bm:remove_process(self.name);
	
	if is_function(rout_callback) then
		rout_callback();
	end;
end;


function script_ai_planner:attack_unit(unit)
	if not is_unit(unit) then
		script_error(self.name .. " ERROR: attack_unit() called but supplied unit " .. tostring(unit) .. " is not a unit!");
		
		return false;
	end;
	
	self.bm:remove_process(self.name);
	
	if self.is_debug or __script_ai_planner_debug then
		self.bm:out(self.name .. ":attack_unit() called, target is a unit at " .. v_to_s(unit:position()));
	end;

	-- give the order to our units
	self.planner:attack_unit(unit);
	
	self.current_order = SCRIPT_AI_PLANNER_ATTACK_UNIT;
	self.current_dest = unit;
end;


function script_ai_planner:merge_into(planner)
	if not is_scriptaiplanner(planner) then
		script_error(self.name .. " ERROR: merge_into() called but supplied object " .. tostring(planner) .. " is not a script ai planner!");
		
		return false;
	end;
	
	-- alliance check
	if self.alliance ~= planner.alliance then
		script_error(self.name .. " ERROR: merge_into() called but supplied planner " .. tostring(planner.name) .. " has an alliance of " .. tostring(planner.alliance) .. " instead of " .. tostring(self.alliance) .. " !");
		
		return false;
	end;
	
	self.bm:remove_process(self.name);
	
	self.current_order = SCRIPT_AI_PLANNER_MERGE_INTO;
	self.merge_target = planner;
	
	if self.is_debug or __script_ai_planner_debug then
		self.bm:out(self.name .. ":merge_into() called, merge target is " .. planner.name);
	end;
		
	-- repeatedly track this planner towards the target planner
	self.bm:repeat_callback(
		function()
			self.bm:out("About to call self:track_towards_merge_target() on timer");
			self:track_towards_merge_target()
		end,
		10000,
		self.name
	);
	
	-- do this after registering the repeat_callback above, so that it has a chance to cancel if the target is found immediately
	self:track_towards_merge_target();
end;


function script_ai_planner:track_towards_merge_target()
	-- calculate mean position of merge target
	local pos_list = {};
	
	self.bm:out(self.name .. ":track_towards_merge_target() called");
	
	for i = 1, #self.merge_target.sunit_list do
		table.insert(pos_list, self.merge_target.sunit_list[i].unit:position());
	end;
	
	local centre = centre_point_table(pos_list);
	
	-- we have arrived at our target if any of our units are within a certain distance of the centre of the target
	if standing_is_close_to_position(self.sunit_list, centre, self.merge_distance) then
		-- we have arrived, merge us into the target planner
		if self.is_debug or __script_ai_planner_debug then
			self.bm:out(self.name .. " has arrived within " .. self.merge_distance .. "m of " .. v_to_s(centre) .. ", merging into " .. self.merge_target.name);
		end;
		
		self.merge_target:add_sunits(self.sunit_list);
		
		self.merge_target = nil;
		self.current_order = SCRIPT_AI_PLANNER_NO_ORDER;
		
		self.bm:remove_process(self.name);
	else
		-- we have not arrived, track towards our target
		
		-- if our target is in a defensive action use defend_position_centre, if they're attacking use
		-- move_to_position to minimise reforming when contact is made
		local merge_target_order = self.merge_target.current_order;
		local move_posture = "defensive";
		
		if merge_target_order == SCRIPT_AI_PLANNER_DEFEND_POSITION or merge_target_order == SCRIPT_AI_PLANNER_DEFEND_POSITION_OF_SUNIT then
			self:defend_position_action(centre, 100);
		else
			self:move_to_position_action(centre);
			move_posture = "offensive";
		end;
		
		if self.is_debug or __script_ai_planner_debug then
			self.bm:out(self.name .. " is continuing tracking towards " .. self.merge_target.name .. " at " .. v_to_s(centre) .. ", movement posture is " .. move_posture);
		end;
	end;
end;



function script_ai_planner:patrol(waypoint_list, enemy_force, completion_callback)
	if not is_table(waypoint_list) then
		self.bm:out(self.name .. " patrol called but supplied waypoint list is not a table, but a " .. tostring(waypoint_list) .. " !");
		
		return false;
	end;
	
	if not is_table(enemy_force) then
		self.bm:out(self.name .. " patrol called but supplied enemy force is not a table, but an " .. tostring(enemy_force) .. " !");
		
		return false;
	end;
	
	self.bm:remove_process(self.name);
	
	if #waypoint_list == 0 then
		-- we have arrived at our destination
		if self.is_debug or __script_ai_planner_debug then
			self.bm:out(self.name .. " has completed patrol");
		end;
		
		self.current_order = SCRIPT_AI_PLANNER_NO_ORDER;
		
		if completion_callback and is_function(completion_callback) then
			completion_callback();
		end;
		
		return true;
	end;

	-- take one off the waypoint list each time we pass through this function
	local current_waypoint = waypoint_list[1];
	table.remove(waypoint_list, 1);
	
	self:move_to_position_action(current_waypoint);
	
	if self.is_debug or __script_ai_planner_debug then
		self.bm:out(self.name .. " now patrolling to " .. v_to_s(current_waypoint));
	end;
	
	-- assemble a proximity test to enemy force
	local prox_test_enemy = function() return distance_between_forces(self.sunit_list, enemy_force) < self.enemy_distance end;
	
	-- watch for getting close to enemy
	self.bm:watch(
		function()
			return prox_test_enemy();
		end,
		0,
		function()
			-- we have encountered our enemy, attack
			if self.is_debug or __script_ai_planner_debug then
				self.bm:out(self.name .. " is on patrol and has encountered an enemy");
			end;
			
			self.bm:remove_process(self.name);
			
			self:attack_closest_unit(enemy_force);
		end,
		self.name
	);
	
	-- watch for arriving at destination
	self.bm:watch(
		function()
			return is_close_to_position(self.sunit_list, current_waypoint, self.waypoint_distance);
		end,
		5000,
		function()
			-- go on to next waypoint
			self:patrol(waypoint_list, enemy_force, completion_callback);
		end,
		self.name
	);
end;



-- attacks the closest enemy unit to the first of our units (it'll probably do)
function script_ai_planner:attack_closest_unit(enemy_force, ignore_visibility)
	if not is_table(enemy_force) then
		self.bm:out(self.name .. " ERROR: attack_closest_unit() called but supplied force is not a table but a " .. tostring(enemy_force) .. " !");
		
		return false;
	end;

	local closest_unit = nil;
	
	if #self.sunit_list > 0 then
		closest_unit = get_closest_unit(enemy_force, self.sunit_list[1].unit:position());
	else
		if not is_scriptunit(enemy_force[1]) then
			self.bm:out(self.name .. " ERROR: attack_closest_unit() called but first element in supplied force is not a scriptunit but a " .. tostring(enemy_force[1]) .. " !");
		
			return false;
		end;
		
		closest_unit = enemy_force[1];
	end;
	
	if self.is_debug or __script_ai_planner_debug then
		self.bm:out(self.name .. ":attack_closest_unit() called");
	end;
	
	-- don't need to do this as attack_unit does it
	-- self.bm:remove_process(self.name);
	
	if ignore_visibility then
		self:move_to_position(closest_unit:position());
	else
		self:attack_unit(closest_unit);
	end;
end;