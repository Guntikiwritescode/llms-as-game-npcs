

---------------------------------------------------------------
--
-- Shorthand way of creating vectors
--
---------------------------------------------------------------

function v(x, y, z)
	if (not is_number(x)) or (not is_number(y)) then
		script_error("ERROR: v() called but didn't get at least two numeric parameters: " .. tostring(x) .. " and " .. tostring(y));
		
		return false;
	end;

	local retval = battle_vector:new();

	if is_number(z) then
		-- we are creating a 3D vector
		retval:set(x, y, z);
	else
		-- we are creating a 2D vector
		retval:set(x, 0, y);
	end;
	
	return retval;
end;



---------------------------------------------------------------
--
-- v_offset()
--
-- Offsets the given vector by supplied co-ords and return
-- the resulting position
--
---------------------------------------------------------------

function v_offset(vector, x, y, z)
	-- set default parameters
	local x = x or 0;
	local y = y or 0;
	local z = z or 0;

	return v(vector:get_x() + x, vector:get_y() + y, vector:get_z() + z);
end;



---------------------------------------------------------------
--
-- v_add()
--
-- Adds one vector to another
--
---------------------------------------------------------------

function v_add(vector_a, vector_b)
	return v(vector_a:get_x() + vector_b:get_x(), vector_a:get_y() + vector_b:get_y(), vector_a:get_z() + vector_b:get_z());
end;



---------------------------------------------------------------
--
-- v_subtract()
--
-- Subtracts one vector from another
--
---------------------------------------------------------------

function v_subtract(vector_a, vector_b)
	return v(vector_a:get_x() - vector_b:get_x(), vector_a:get_y() - vector_b:get_y(), vector_a:get_z() - vector_b:get_z());
end;





---------------------------------------------------------------
--
-- position_along_line()
--
-- Takes two vector positions as parameters and a distance
-- in metres, and returns a position which is that distance
-- from the first vector in the direction of the second vector
--
---------------------------------------------------------------

function position_along_line(vector_a, vector_b, dist)
	dist = dist or 1;
	
	local magnitude = vector_a:distance(vector_b);
	
	local x = dist * (vector_b:get_x() - vector_a:get_x()) / magnitude;
	local y = dist * (vector_b:get_y() - vector_a:get_y()) / magnitude;
	local z = dist * (vector_b:get_z() - vector_a:get_z()) / magnitude;
	
	return v_add(vector_a, v(x, y, z));
end;








---------------------------------------------------------------
--
-- v_to_s()
--
-- Returns a vector in string form
--
---------------------------------------------------------------

function v_to_s(pos)
	if not is_vector(pos) then
		return "[[not a vector, actually " .. tostring(pos) .. "]]";
	end;
	
	return "[" .. pos:get_x() .. ", " .. pos:get_y() .. ", " .. pos:get_z() .. "]";
end;



---------------------------------------------------------------
--
-- 	dot()
--	normal()
--
-- 	Implement dot and normal functions
--
---------------------------------------------------------------

function dot(vector_a, vector_b)
      return (vector_a:get_x() * vector_b:get_x()) + (vector_a:get_z() * vector_b:get_z())
end;

function normal(vector_a, vector_b)
	return v(vector_a:get_x() + vector_b:get_z() - vector_a:get_z(), 0, vector_a:get_z() + vector_a:get_x() - vector_b:get_x());
end;

function dot3d(vector_a, vector_b)
      return (vector_a:get_x() * vector_b:get_x()) + (vector_a:get_y() * vector_b:get_y()) + (vector_a:get_z() * vector_b:get_z())
end;




---------------------------------------------------------------
--
-- 	distance_to_line()
--
-- 	returns the distance from a specified line to a
--	third supplied position
--
---------------------------------------------------------------

function distance_to_line(line_a, line_b, position)
	if line_a:get_x() == line_b:get_x() and line_a:get_z() == line_b:get_z() then
		return 0;
	end;

	--reposition everything as if line_a was the origin
	local new_line_a = v(0,0,0);
	local new_line_b = v(line_b:get_x() - line_a:get_x(), 0, line_b:get_z() - line_a:get_z());
	local new_position = v(position:get_x() - line_a:get_x(), 0, position:get_z() - line_a:get_z());

	return (dot(normal(new_line_a, new_line_b), new_position) / new_line_a:distance(new_line_b));
end;











---------------------------------------------------------------
--
-- 	has_crossed_line()
--
-- 	Returns true if any element of the target collection
--	has crossed a demarked line. Supported object types are
--	are vector, unit, sunit, units, army, armies, alliance and table.
--	Also supports standing_only flag which only considers
--	non-routing or dead units.
--
---------------------------------------------------------------

function has_crossed_line(obj, line_a, line_b, standing_only)
	if is_vector(obj) then
		if not is_vector(line_a) then
			script_error("ERROR: has_crossed_line called but first line point " .. tostring(line_a) .. " is not a vector!");
			
			return false;
		end;
		
		if not is_vector(line_b) then
			script_error("ERROR: has_crossed_line called but second line point " .. tostring(line_b) .. " is not a vector!");
			
			return false;
		end;
		
		if (distance_to_line(line_a, line_b, obj) > 0) then
			--position is on the right side of the line defined by line_a -> line_b
			return true;
		end;
	
	elseif is_unit(obj) then
		if (not standing_only) or (standing_only and not is_routing_or_dead(obj)) then
			return has_crossed_line(obj:position(), line_a, line_b, standing_only);		
		end;
		
	elseif is_scriptunit(obj) then
		return has_crossed_line(obj.unit, line_a, line_b, standing_only);
	
	elseif is_units(obj) then
		for i = 1, obj:count() do
			if has_crossed_line(obj:item(i), line_a, line_b, standing_only) then
				return true;
			end;
		end;
	
	elseif is_army(obj) then
		if has_crossed_line(obj:units(), line_a, line_b, standing_only) then
			return true;
		end;
		
		local r_units = obj:get_reinforcement_units();
		
		if is_units(r_units) then
			return has_crossed_line(r_units, line_a, line_b, standing_only);
		end;
			
	elseif is_armies(obj) then
		for i = 1, obj:count() do
			if has_crossed_line(obj:item(i), line_a, line_b, standing_only) then
				return true;
			end;
		end;
	
	elseif is_alliance(obj) then
		return has_crossed_line(obj:armies(), line_a, line_b, standing_only);
	
	elseif is_table(obj) then
		for i = 1, #obj do
			if has_crossed_line(obj[i], line_a, line_b, standing_only) then
				return true;
			end;
		end;
	
	else
		script_error("ERROR: has_crossed_line didn't recognise object " .. tostring(obj) .. " to test!");
	end;
	
	return false;	
end;













----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------
--
--	CONVEX AREA
--
--	Allows you to define a convex hull on the battlefield via a series of vectors (i.e. a 2D trigger area), 
--	and then test to see if a given position/unit is within that convex hull. This should allow the user to 
--	precisely determine whether a unit is within an arbritrary-shaped area of the battlefield. The convex 
--	hull object must be created before use by supplying a table of vectors. They must be supplied in clockwise 
--	order around the circumference of the hull. 
--
----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------

convex_area = {
	bm = nil,
	my_points = {}
}

function convex_area:new(point_list)	
	local bm = get_bm();
	
	local ca = {};
	setmetatable(ca, self);
	self.__index = self;
	self.__tostring = function() return TYPE_CONVEX_AREA end;
	
	local valid, error_msg = ca:process_points(point_list)
	
	if not valid then
		script_error("ERROR: tried to create convex area but supplied points list was invalid! " .. error_msg);
		
		return false;
	end;
	  
	ca.bm = bm;
	
	return ca;
end;


function convex_area:validate_points(a, b, c)
	if not has_crossed_line(a, b, c) then
		return false, (" Point " .. v_to_s(c) .. " is not on the right side of the line defined by preceding points " .. v_to_s(a) .. " and " .. v_to_s(b));
	end;
	
	return true;
end;


function convex_area:process_points(p)
	if not p or not is_table(p) or #p < 3 then
		return false, " No points list given!";
	end;
	
	if not is_table(p) then
		return false, " Points list is not a table!";	
	end;
	
	if #p < 3 then
		return false, " Points list does not contain at least three points!";
	end;
	
	for i = 1, #p do
		if not is_vector(p[i]) then
			return false, " List item " .. i .. " (" .. tostring(p[i]) .. " is not a vector!";
		end;
	end;
	
	-- walk the line and make sure that each point is on the
	-- correct side of the line formed of the two prior points
	local valid, error_msg = false, "";
	
	for j = 1, (#p - 2) do
		valid, error_msg = self:validate_points(p[j], p[j+1], p[j+2]);
		if not valid then
			-- outer edge of shape has turned anti-clockwise, bad !
			return false, error_msg;
		end;
	end;

	-- need to specifically validate last two point clusters as they wrap around the list
	valid, error_msg = self:validate_points(p[#p - 1], p[#p], p[1]);
	if not valid then
		return false, error_msg;
	end;
	
	valid, error_msg = self:validate_points(p[#p], p[1], p[2]);
	if not valid then
		return false, error_msg;
	end;
	
	self.my_points = p;
	
	return true;
end;


function convex_area:item(index)
	if index > 0 and index <= #self.my_points then
		return self.my_points[index];
	end;
	
	return false;
end;

function convex_area:count(index)
	return #self.my_points;
end;











---------------------------------------------------------------
--
-- 	convex_area:is_in_area()
--
-- 	Returns true if any element of the target collection
--	is in the convex area, false otherwise. Supported object
--	types are vector, unit, scriptunit, units, army, armies,  
--  alliance and table. Also supports standing_only flag which 
--	only considers non-routing or dead units.
--
---------------------------------------------------------------

function convex_area:is_in_area(obj, standing_only)
	if is_vector(obj) then
		for i = 1, #self.my_points-1 do
			if not has_crossed_line(self.my_points[i], self.my_points[i+1], obj) then
				return false;
			end;
		end;
	
		if not has_crossed_line(self.my_points[#self.my_points], self.my_points[1], obj) then
			return false;
		end;
	
		return true;
	
	elseif is_unit(obj) then
		if (not standing_only) or (standing_only and not is_routing_or_dead(obj)) then
			return self:is_in_area(obj:position(), standing_only);
		end;
	
	elseif is_scriptunit(obj) then
		return self:is_in_area(obj.unit:position(), standing_only);
		
	elseif is_units(obj) then
		for i = 1, obj:count() do
			if self:is_in_area(obj:item(i), standing_only) then
				return true;
			end;
		end;
			
	elseif is_army(obj) then
		if self:is_in_area(obj:units(), standing_only) then
			return true;
		end;
		
		local r_units = obj:get_reinforcement_units();
		
		if is_units(r_units) then
			return self:is_in_area(r_units, standing_only);
		end;
			
	elseif is_armies(obj) then
		for i = 1, obj:count() do
			if self:is_in_area(obj:item(i), standing_only) then
				return true;
			end;
		end;
	
	elseif is_alliance(obj) then
		return self:is_in_area(obj:armies(), standing_only);
	
	elseif is_table(obj) then
		for i = 1, #obj do
			if self:is_in_area(obj[i], standing_only) then
				return true;
			end;
		end;
		
	else
		script_error("ERROR: convex_area:is_in_area() called but parameter " .. tostring(obj) .. " not supported!")
	end;
	
	return false;
end;


function convex_area:standing_is_in_area(obj)
	return self:is_in_area(obj, true);
end;














---------------------------------------------------------------
--
-- 	convex_area:number_in_area()
--
-- 	Returns the number of elements in the target collection
--	that fall in the convex area. Supported object
--	types are units, scriptunits, army, armies, alliance and 
--  table. Also supports standing_only flag which only considers
--	non-routing or dead units.
--
---------------------------------------------------------------

function convex_area:number_in_area(obj, standing_only)
	local count = 0;
	
	if is_vector(obj) then
		if self:is_in_area(obj) then
			return 1;
		end;
		
	elseif is_unit(obj) then
		if self:is_in_area(obj, standing_only) then
			return 1;
		end;
		
	elseif is_scriptunit(obj) then
		if self:is_in_area(obj.unit, standing_only) then
			return 1;
		end;

	elseif is_units(obj) then
		for i = 1, obj:count() do
			if self:is_in_area(obj:item(i), standing_only) then
				count = count + 1;
			end;
		end;
			
	elseif is_army(obj) then
		count = count + self:number_in_area(obj:units(), standing_only);
		
		local r_units = obj:get_reinforcement_units();
		
		if is_units(r_units) then
			count = count + self:number_in_area(r_units, standing_only);
		end;
			
	elseif is_armies(obj) then
		for i = 1, obj:count() do
			count = count + self:number_in_area(obj:item(i), standing_only);
		end;
	
	elseif is_alliance(obj) then
		return self:number_in_area(obj:armies(), standing_only);
	
	elseif is_table(obj) then
		for i = 1, #obj do
			count = count + self:number_in_area(obj[i], standing_only);
		end;
		
	else
		script_error("ERROR: convex_area:is_in_area() called but parameter " .. tostring(obj) .. " not supported!")
	end;
	
	return count;
end;


function convex_area:standing_number_in_area(obj)
	return self:number_in_area(obj, true);
end;


















----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------
--
--	HURT AREA
--
--	Allows the user to specify a convex area as a hurt area, within which units will take damage.
--
----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------


hurt_area = {
	bm = nil,
	name = "",
	area = nil,
	damage = 0.2,		-- 20% of the unit will die per tick
	is_debug = false
}

function hurt_area:new(new_name, new_area)
	local bm = get_bm();
	
	if not is_string(new_name) then
		script_error("ERROR: couldn't create hurt area, given name " .. tostring(new_name) .. " is not a string!");
	
		return false;
	end;
	
	if not is_convexarea(new_area) then
		script_error("ERROR: Couldn't create hurt area, area parameter " .. tostring(new_area) .. " is invalid");
		
		return false;
	end;

	ha = {};
	setmetatable(ha, self);
	self.__index = self;
	self.__tostring = function() return TYPE_HURT_AREA end;
	
	ha.bm = get_bm();
	ha.area = new_area;
	
	return ha;
end;


function hurt_area:set_debug(value)
	if self.is_running then
		self.bm:out(self.name .. " warning :: trying to change debug state of a running hurt area. This is undesirable, but doing it anyway.");
	end;

	if is_boolean(value) then
		self.is_debug = value;
	else
		self.is_debug = true;
	end;
end;


function hurt_area:set_damage_per_tick(value)
	if not is_number(value) or value < 0 or value > 1 then
		self.bm:out(self.name .. " error :: can't set damage value, number between 0 and 1 wasn't supplied");
		
		return false;
	end;
	
	self.damage = value;
end;


function hurt_area:start()
	if self.is_debug then
		self.bm:out(self.name .. " :: hurt area starting");
	end;
	
	local alliances = self.bm:alliances();
	
	self.bm:repeat_callback(function() self:process(alliances) end, 3000, "hurt_area_" .. self.name);
end;


function hurt_area:stop()
	if self.is_debug then
		self.bm:out(self.name .. " :: hurt area stopping");
	end;
	
	self.bm:remove_process("hurt_area_" .. self.name);
end;


function hurt_area:process(obj)	
	if is_units(obj) then
		for i = 1, obj:count() do			
			if self.area:is_in_area(obj:item(i):position()) then
				if self.is_debug then
					self.bm:out(self.name .. " :: unit " .. tostring(obj:item(i)) .. " found in area, killing " .. tostring(self.damage) .. " (unary) of it's starting strength");
				end;
				
				kill_unit_proportion(obj:item(i), self.damage);
			end;
		end;
	
	elseif is_armies(obj) then
		local r_units = nil;
	
		for i = 1, obj:count() do
			self:process(obj:item(i):units());
			
			r_units = obj:item(i):get_reinforcement_units();
			
			if is_units(r_units) then
				self:process(r_units);
			end;
		end;
	
	elseif is_alliances(obj) then
		for i = 1, obj:count() do
			self:process(obj:item(i):armies());
		end;	
	else
		script_error(self.name .. " ERROR: hurt_area:process() has been called but the given parameter type " .. tostring(obj) .. " wasn't recognised");
	end;
end;