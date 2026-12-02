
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
	
	local new_name = new_ref;
	
	if not is_string(new_ref) then
		if not is_number(new_ref) then
			script_error("ERROR: Couldn't create script unit, name parameter " .. tostring(new_ref) .. " is not a string or a number");
		
			return false;
		else
			--reference is a number
			new_name = "UNIT_" .. tostring(new_ref);
		end;
	end;
		
	local new_unit = nil;
	
	-- try and reference this unit
	if pcall(function() new_unit = new_army:units():item(new_ref) end) then
		-- call succeeded
		
	elseif pcall(function() new_unit = new_army:get_reinforcement_units():item(new_ref) end) then
		-- call succeeded
		
	else		
		script_error("ERROR: Couldn't create script unit -> could not find a unit in army " .. tostring(new_army) .. " with the name " .. tostring(new_ref));
		
		return false;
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


function script_unit:teleport_to_start_location()
	self.uc:teleport_to_location(self.start_position, self.start_bearing, self.start_width); 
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
