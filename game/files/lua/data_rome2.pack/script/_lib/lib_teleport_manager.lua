
----------------------------------------------------------------------------------------------------------
-- **************************************************************************************************** --
----------------------------------------------------------------------------------------------------------



hiding_place = {
	bm = nil,
	name = "",
	places = {},
	taken = false,
	trigger_radius = 120,
	trigger_areas = {},
	taken_callback = nil
}


function hiding_place:new(new_name)
	local bm = get_bm();
	
	if not is_string(new_name) then
		script_error("ERROR :: trying to create hiding place but name given [" .. tostring(new_name) .. "] is not a string!");
		return false;		
	end;
	
	hp = {};
	setmetatable(hp, self);
	self.__index = self;
	self.__tostring = function() return TYPE_HIDING_PLACE end;
	
	hp.bm = bm;
	hp.name = "Hiding_Place_" .. new_name;
	hp.places = {};
	hp.trigger_areas = {};
	hp.taken = false;
	hp.trigger_radius = 120;
	
	return hp;
end;


function hiding_place:set_taken_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR :: set_taken_callback() called but supplied callback [" .. tostring(callback) .. "] is not a function");
		return false;
	end;
	
	self.taken_callback = callback;
end;


function hiding_place:add_position(new_position, new_bearing, new_width)
	if not is_vector(new_position) or not is_number(new_bearing) or not is_number(new_width) then
		script_error(self.name .. " ERROR :: trying to add position but some parameter is wrong!");
		
		return false;
	end;
	
	local to_add = {position = new_position, bearing = new_bearing, width = new_width}
	
	table.insert(self.places, to_add);
end;


function hiding_place:add_trigger_area(area)
	if not is_convexarea(area) then
		script_error(self.name .. " ERROR :: trying to set new trigger area but supplied parameter is not a convex area!");
		return false;
	end;
	
	table.insert(self.trigger_areas, area);
end;


function hiding_place:set_trigger_radius(new_radius)
	if not is_number(new_radius) then
		script_error(self.name .. " ERROR :: trying to set new radius but it's not a number!");
		
		return false;
	end;
	
	self.trigger_radius = new_radius;
end;


function hiding_place:get_trigger_radius()
	return self.trigger_radius;
end;



function hiding_place:is_taken()
	return not not self.taken; 		-- force boolean value
end;


function hiding_place:taken_by()
	return self.taken;
end;


function hiding_place:set_taken(obj)
	if obj == false then
		self.taken = false;
	elseif is_teleportsquad(obj) then
		self.taken = obj;
		
		if is_function(self.taken_callback) then
			self.taken_callback();
		end;
	else
		script_error(self.name .. " ERROR: set_taken() called but object supplied [" .. tostring(obj) .. "] is not a hiding place (or false)");
		return false;
	end;
end;



----------------------------------------------------------------------------------------------------------
-- **************************************************************************************************** --
----------------------------------------------------------------------------------------------------------


teleport_squad = {
	bm = nil,
	name = "",
	home_alliance = nil,
	enemy_force = nil,
	sunits = {},
	hiding_places = {},
	current_hiding_place = nil,
	planner = nil,
	attack_callback = nil,
	should_attack = true,
	is_attacking = false
};


function teleport_squad:new(new_name, new_enemy_force)
	local bm = get_bm();
	
	if not is_string(new_name) then
		script_error("ERROR :: trying to create teleport_squad but name given [" .. tostring(new_name) .. "] is not a string");
		return false;		
	end;

	if not is_table(new_enemy_force) then
		script_error(new_name .. " ERROR :: trying to create teleport_squad but enemy force given [" .. tostring(new_enemy_force) .. "] is not a table");
		return false;
	end;
	
	for i = 1, #new_enemy_force do
		local current_sunit = new_enemy_force[i];
		
		if not is_scriptunit(current_sunit) then
			script_error(new_name .. " ERROR :: trying to create teleport_squad but element " .. i .. " [" .. tostring(current_sunit) .. "] of supplied enemy force is not a scriptunit");
			return false;
		end;
	end;
	
	ts = {};
	setmetatable(ts, self);
	self.__index = self;
	self.__tostring = function() return TYPE_TELEPORT_SQUAD end;
	
	ts.bm = bm;
	ts.name = "Teleport_Squad_" .. new_name;
	ts.enemy_force = new_enemy_force;
	ts.sunits = {};
	ts.hiding_places = {};
		
	return ts;
end;


function teleport_squad:add_sunits(...)
	for i = 1, arg.n do
		if not is_scriptunit(arg[i]) then
			if is_table(arg[i]) then
				for j = 1, #arg[i] do
					self:add_sunits(arg[i][j]);
				end;
				
				return;
			else
				script_error(self.name .. " error :: trying to add sunits, but supplied object " .. i .. " [" .. tostring(arg[i]) .. "] is not a script unit");
				return false;
			end;
		end;
		
		table.insert(self.sunits, arg[i]);
	end;
end;


function teleport_squad:add_hiding_places(...)
	if #self.sunits == 0 then
		script_error(self.name .. " ERROR :: trying to add hiding places, but no sunits added yet, do this first!");
		return false;
	end;

	for i = 1, arg.n do
		if not is_hidingplace(arg[i]) then
			script_error(self.name .. " ERROR :: trying to add hiding places, but supplied object " .. i .. " [" .. tostring(arg[i]) .. "] is not a hiding place!");
			return false;
		end;
		
		-- check that this hiding place has enough spaces available for our sunits
		if #arg[i].places < #self.sunits then
			script_error(self.name .. " WARNING :: trying to add hiding places but hiding place " .. i .. " only has " .. #arg[i].places .. " slots available when it needs " .. #self.sunits .. ", discarding it");
		else
			table.insert(self.hiding_places, arg[i]);
		end;
	end;
end;


function teleport_squad:set_should_attack(value)
	if value == false then
		self.should_attack = false;
	else
		self.should_attack = true;
	end;
end;


function teleport_squad:set_attack_callback(new_callback)
	if not is_function(new_callback) then
		script_error(self.name .. " ERROR :: trying to set callback, but the object supplied is not a function!");
		
		return false;
	end;
	
	self.attack_callback = new_callback;
end;


function teleport_squad:teleport()
	if #self.sunits == 0 then
		script_error(self.name .. " ERROR :: trying to teleport, but no sunits have been added to this squad!");
		return false;
	end;

	if #self.hiding_places == 0 then
		script_error(self.name .. " ERROR :: trying to teleport, but no hiding places have been added to this squad!");
		return false;
	end;

	-- randomly sort our hiding places
	self.hiding_places = random_sort(self.hiding_places);
		
	-- check each one in sequence
	for i = 1, #self.hiding_places do
		local curr_hiding_place = self.hiding_places[i];
		if not curr_hiding_place:is_taken() then

			-- this hiding place isn't taken, do the teleport
			self:do_teleport(curr_hiding_place);
									
			return true;
		end;
	end;
	
	self.bm:out(self.name .. " ERROR :: attempted to teleport but none of the places were available!!");
	
	return false;
end;


function teleport_squad:force_teleport(hiding_place)
	if not is_hidingplace(hiding_place) then
		script_error(self.name .. " ERROR :: force_teleport() called but supplied hiding place [" .. tostring(hiding_place) .. "] is not a hiding place");
		return false;
	end;
	
	-- check that we know about this hiding place
	for i = 1, #self.hiding_places do
		local curr_hiding_place = self.hiding_places[i];
					
		if curr_hiding_place == hiding_place then
			if not hiding_place:is_taken() then
				-- this hiding place isn't taken, do the teleport
				self:do_teleport(hiding_place);
										
				return true;
			else
				script_error(self.name .. " ERROR :: force_teleport() attempted to teleport to hiding place [" .. hiding_place.name .. "] but it is already taken");
				return false;
			end;
		end;
	end;
	
	script_error(self.name .. " ERROR :: force_teleport() couldn't find a hiding place called " .. hiding_place.name);
	return false;
end;






function teleport_squad:setup_planner()
	if #self.sunits == 0 then
		script_error(self.name .. " ERROR :: tried to setup a planner but there are no script units in this teleport squad");
		return false;
	end;
	
	self.planner = script_ai_planner:new(self.name, self.sunits);
end;


function teleport_squad:get_planner()
	return self.planner;
end;


function teleport_squad:do_teleport(hiding_place)
	if self.current_hiding_place then
		self:stop_watches()
		self.current_hiding_place:set_taken(false);
	end;

	self.bm:out(self.name .. " is teleporting to location " .. hiding_place.name .. ", sshhhhh!!!");

	for i = 1, #self.sunits do
		self.sunits[i].uc:teleport_to_location(hiding_place.places[i].position, hiding_place.places[i].bearing, hiding_place.places[i].width);
		self.bm:out("\t.. unit #" .. i .. " new position is " .. v_to_s(hiding_place.places[i].position));
	end;
	
	hiding_place:set_taken(self);
	
	self.current_hiding_place = hiding_place;
	
	-- start the various condition watches
	self:start_watches_for_hiding_place(self.current_hiding_place);
end;


function teleport_squad:is_enemy_in_trigger_areas(hiding_place)
	local trigger_areas = hiding_place.trigger_areas;
	
	for i = 1, #trigger_areas do
		if trigger_areas[i]:is_in_area(self.enemy_force) then
			return true;
		end;
	end;
	
	return false;
end;


function teleport_squad:is_visible_to_enemy()
	local enemy_alliance = self.enemy_force[1].alliance;

	for i = 1, #self.sunits do
		local current_sunit = self.sunits[i];
		
		if current_sunit.unit:is_visible_to_alliance(enemy_alliance) then
			return true;
		end;
	end;
	
	return false;
end;


function teleport_squad:start_watches_for_hiding_place(hiding_place)
	-- assemble a table of just the positions in our hiding place
	local hiding_positions = {};

	for i = 1, #hiding_place.places do
		hiding_positions[i] = hiding_place.places[i].position;
	end;

	-- get central point of the hiding place
	local centre_point = centre_point_table(hiding_positions);
	local radius = hiding_place:get_trigger_radius();
		
	-- watch for our enemy force approaching the hiding place
	self.bm:watch(function() return standing_is_close_to_position(self.enemy_force, centre_point, radius, true) end, 0, function() self:attack("enemy force approached hiding place") end, self.name .. "_Trigger_Watch");
	
	-- watch for our force becoming visible to the enemy (offset this a bit so our unit's visibility can be settled first)
	self.bm:callback(
		function()
			self.bm:watch(
				function() return self:is_visible_to_enemy() end,
				0, 
				function() self:attack("enemy force has spotted our units") end,
				self.name .. "_Trigger_Watch"
			);
		end,
		5000
	);
	
	-- watch for our enemy force entering the trigger area
	self.bm:watch(function() return self:is_enemy_in_trigger_areas(hiding_place) end, 0, function() self:attack("enemy force entered trigger area") end, self.name .. "_Trigger_Watch");
end;


function teleport_squad:stop_watches()
	self.bm:remove_process(self.name .. "_Trigger_Watch");
end;


function teleport_squad:attack(reason)
	if self.is_attacking then
		return;
	end;
	
	if not reason or not is_string(reason) then
		reason = "no reason given";
	end;
	
	self.is_attacking = true;

	self.bm:remove_process(self.name .. "Trigger_Watch");
	
	self.bm:out(self.name .. " has been provoked and is moving to attack, " .. reason);
	
	-- set up the ai planner (if we should)
	if self.should_attack then
		self:setup_planner();
		self.planner:attack_force(self.enemy_force);
	end;
	
	if is_function(self.attack_callback) then
		self.attack_callback();
	end;
end;


function teleport_squad:are_sunits_routing()
	for i = 1, #self.sunits do
		if not is_unit_routing_or_dead(self.sunits[i].unit) then
			return false;
		end;
	end;
	
	return true;
end;