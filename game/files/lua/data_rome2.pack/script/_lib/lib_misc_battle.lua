







---------------------------------------------------------------
--
-- slow_game_over_time()
--
-- changes game speed from one value to another over a total
-- time (note that this will be elongated by the slowing
-- action) over a given number of steps. Note that the script
-- engine only updates once ever 1/10th of a second so
-- specifying steps of less than this will have weird results
--
---------------------------------------------------------------

function slow_game_over_time(start_game_speed, target_game_speed, total_time, steps)
	local bm = get_bm();

	for i = 1, steps do
		bm:callback(
			function()
				local new_battle_speed = start_game_speed - (((start_game_speed - target_game_speed) / steps) * i);
				--bm:out("Changing battle speed to " .. new_battle_speed);
				bm:modify_battle_speed(new_battle_speed)
			end, 
			((total_time / steps) * i)
		);
	end;
end;







---------------------------------------------------------------
--
-- Shorthand way of creating sound effects
--
---------------------------------------------------------------

function new_sfx(soundfile)
	local retval = battle_sound_effect:new();
	retval:load(soundfile);
	
	return retval;
end;


---------------------------------------------------------------
--
-- Plays a sound file if it exists
--
---------------------------------------------------------------

function play_sound(position, sound)
	if is_vector(position) and not is_nil(sound) then
		sound:play3D(position);
	end;
end;


---------------------------------------------------------------
--
-- Stops a sound file if it exists
--
---------------------------------------------------------------

function stop_sound(sound)
	if not is_nil(sound) then
		sound:stop();
	end;
end;





---------------------------------------------------------------
--
-- Creates a unitcontroller over a whole army
--
---------------------------------------------------------------

function unitcontroller_from_army(army)
	if not is_army(army) then
		script_error("unitcontroller_from_army called but supplied parameter is " .. tostring(army) .. " and not an army!");
		
		return nil;
	end;

	local uc = army:create_unit_controller();
	local units = army:units();
	
	for i = 1, units:count() do
		uc:add_units(units:item(i));
	end;
	
	-- try and put in reinforcing units too
	local r_units = army:get_reinforcement_units()
	
	if is_units(r_units) then
		for i = 1, r_units:count() do
			uc:add_units(r_units:item(i));		
		end;		
	end;
	
	return uc;
end;


---------------------------------------------------------------
--
-- Shorthand way of creating unitcontrollers
--
---------------------------------------------------------------

function create_unitcontroller(army, ...)
	if not is_army(army) then
		script_error("ERROR: create_unitcontroller() called but first parameter " .. tostring(army) .. " is not an army, exiting");
	
		return false;
	end;

	local uc = army:create_unit_controller();
	
	if not is_unitcontroller(uc) then
		script_error("ERROR: create_unitcontroller() couldn't create a unitcontroller on the army, possibly everyone in the army is dead? The army (" .. tostring(army) .. ") thinks it has " .. army:count() .. " units");
		return nil;
	end;
	
	for i = 1, arg.n do
		if is_unit(arg[i]) then
			uc:add_units(arg[i]);
		end;
	end;
	
	return uc;
end;






---------------------------------------------------------------
--
-- Shorthand way of creating unitcontrollers
--
---------------------------------------------------------------

function create_ai_planner(t)
	
	if not is_table(t) or #t == 0 then
		script_error("ERROR: create_ai_planner() called but supplied parameter [" .. t .. "] is not a filled table, exiting");
			
		return false;
	end;
	
	local alliance = nil;
			
	-- type-check
	for i = 1, #t do
		local current_sunit = t[i];
	
		if not is_scriptunit(current_sunit) then
			script_error("ERROR: create_ai_planner() called but table element [" .. i .. "] is not a script unit, exiting");
			
			return false;
		end;
	
		if i == 1 then
			alliance = current_sunit.alliance;
			
		elseif current_sunit.alliance ~= alliance then
			script_error("ERROR: create_ai_planner() called but script unit " .. current_sunit.name .. " at element [" .. i .. "] is not a member of alliance " .. tostring(alliance));
			
			return false;
		end;
	end;
	
	-- we can be sure that the unit planner creation will not fail now, so create it
	local ai_planner = alliance:create_ai_unit_planner();
	
	for i = 1, #t do
		local current_sunit = t[i];
	
		ai_planner:add_units(current_sunit.unit);
	end;
	
	return ai_planner;
end;







---------------------------------------------------------------
--
-- is_routing_or_dead
--
-- Are all units in a collection routing or dead. Supported 
-- collections are unit, sunit, units, army, armies, alliance 
-- and table
--
---------------------------------------------------------------

function is_routing_or_dead(obj, shattered_only)
	if is_unit(obj) then
		if shattered_only then
			if obj:is_shattered() or obj:number_of_men_alive() == 0 then	
				return true;
			end;
		else
			if obj:is_routing() or obj:number_of_men_alive() == 0 then
				return true;
			end;
		end;
	
		return false;
	elseif is_scriptunit(obj) then
		return is_routing_or_dead(obj.unit, shattered_only);
		
	elseif is_units(obj) then
		for i = 1, obj:count() do
			if not is_routing_or_dead(obj:item(i)) then
				return false;
			end;
		end;
		
		return true;
		
	elseif is_army(obj) then
		-- consider reinforcing units
		local r_units = obj:get_reinforcement_units();
		
		if is_units(r_units) then
			return is_routing_or_dead(obj:units()) and is_routing_or_dead(r_units);
		else
			return is_routing_or_dead(obj:units());
		end;
		
	elseif is_armies(obj) then
		for i = 1, obj:count() do
			if not is_routing_or_dead(obj:item(i):units()) then
				return false;
			end;
		end;
		
		return true;
	elseif is_alliance(obj) then
		return is_routing_or_dead(obj:armies());
		
	elseif is_table(obj) then
		for i = 1, #obj do
			if not is_routing_or_dead(obj[i]) then
				return false;
			end;
			
		end;

		return true;
	else
		script_error("ERROR: is_routing_or_dead() called but didn't recognise parameter " .. tostring(obj));
	end;
	
	return false;
end;


function is_shattered_or_dead(obj)
	return is_routing_or_dead(obj, true);
end;












---------------------------------------------------------------
--
-- num_units_routing
--
-- How many units/sunits in a collection are routing. Supported
-- collections are units, army, armies, alliance and table
--
---------------------------------------------------------------

function num_units_routing(obj, shattered_only)
	local count = 0;
	
	if is_units(obj) then
		for i = 1, obj:count() do
			if shattered_only then
				if is_shattered_or_dead(obj:item(i)) then
					count = count + 1;
				end;
			else
				if is_routing_or_dead(obj:item(i)) then
					count = count + 1;
				end;
			end;
		end;
		
	elseif is_army(obj) then
		count = num_units_routing(obj:units());
		
		-- try reinforcing units too
		local r_units = obj:get_reinforcement_units();
		
		if is_units(r_units) then
			count = count + num_units_routing(r_units);
		end;
		
	elseif is_armies(obj) then
		for i = 1, obj:count() do
			count = count + num_units_routing(obj:item(i):units());
		end;

	elseif is_alliance(obj) then
		count = num_units_routing(obj:armies());
		
	elseif is_table(obj) then
		for i = 1, #obj do
			local current_obj = obj[i];
			if is_unit(current_obj) then
				if is_routing_or_dead(current_obj) then
					count = count + 1;
				end;
			elseif is_scriptunit(current_obj) then
				if is_routing_or_dead(obj[i].unit) then
					count = count + 1
				end;
			end;
		end;
	else
		script_error("ERROR: num_units_routing() called but didn't recognise parameter, returning 0");
	end;

	return count;
end;


function num_units_shattered(obj)
	return num_units_routing(obj, true);
end;










---------------------------------------------------------------
--
-- rout_all_units
--
-- Rout all units in a collection. Supported collections 
-- are army, armies and alliance
--
---------------------------------------------------------------

function rout_all_units(obj)
	if is_army(obj) then
		local uc = unitcontroller_from_army(obj);
		
		-- insure any reinforcing units are actually on the battlefield
		local r_units = obj:get_reinforcement_units();

		if is_units(r_units) then
			for i = 1, r_units:count() do
				r_units:item(i):deploy_reinforcement(true);
			end;
		end;
		
		uc:morale_behavior_rout();
		
	elseif is_armies(obj) then
		for i = 1, obj:count() do
			rout_all_units(obj:item(i));
		end;
		
	elseif is_alliance(obj) then
		rout_all_units(obj:armies());

	else
		script_error("ERROR: rout_all_units() called but supplied object " .. tostring(obj) .. " wasn't recognised!");
	end;
	
	return;
end;















---------------------------------------------------------------
--
-- number_close_to_position
--
-- Returns the number of units or sunits in a supplied collection
-- within a given range of a given position. Supported containers
-- are units, army, armies, alliance and table.
--
---------------------------------------------------------------

function number_close_to_position(obj, pos, range, two_d, standing_only, return_bool)
	local count = 0;
	
	local two_d = two_d or false;
	local standing_only = standing_only or false;
	local return_bool = return_bool or false;
	
	if is_unit(obj) then
		-- assemble a check
		if two_d then
			range_check = function() return obj:position():distance_xz(pos) < range end;
		else
			range_check = function() return obj:position():distance(pos) < range end;
		end;
			
		-- if we either don't care about rout status, or we do and the unit isn't routing
		-- then return whether the unit passes the range check
		if (not standing_only) or (standing_only and not is_routing_or_dead(obj)) then
			return range_check();
		end;
		
		return false;
	end;
	
	if is_sunit(obj) then
		return number_close_to_position(obj.unit, pos, range, two_d, standing_only, return_bool);
	end;
	
	-- do param check now (otherwise it would spam an error for each unit in the collection)
	if not is_vector(pos) then
		script_error("ERROR: number_close_to_position() called but position given " .. tostring(pos) .. " is not a vector!");
			
		return nil;
	end;
		
	if not is_number(range) or range <= 0 then
		script_error("ERROR: number_close_to_position() called but range given " .. tostring(range) .. " is not a positive number!");
			
		return nil;
	end;
	
	if is_units(obj) then			
		for i = 1, obj:count() do
			result = number_close_to_position(obj:item(i), pos, range, two_d, standing_only, return_bool);
			
			if result then
				if return_bool then
					return true;
				else
					count = count + 1;
				end;
			end;				
		end;
	
	elseif is_army(obj) then
		local result = number_close_to_position(obj:units(), pos, range, two_d, standing_only, return_bool);
		
		if return_bool then 
			if result then
				return true;
			end;
		else
			count = count + result;
		end;
		
		-- try reinforcing units
		local r_units = obj:get_reinforcement_units();
		
		if is_units(r_units) then
			result = number_close_to_position(r_units, pos, range, two_d, standing_only, return_bool);
			
			if return_bool then
				return result;
			else
				count = count + result;
			end;
		end;
	
	elseif is_armies(obj) then
		local result = nil;
	
		for i = 1, obj:count() do
			result = number_close_to_position(obj:item(i), pos, range, two_d, standing_only, return_bool);
			
			if return_bool then
				if result then
					return true;
				end;
			else
				count = count + result;
			end;				
		end;
	
	elseif is_alliance(obj) then
		return number_close_to_position(obj:armies(), pos, range, two_d, standing_only, return_bool);
	
	elseif is_table(obj) then
		local result = nil;
		
		for i = 1, #obj do
			result = number_close_to_position(obj[i], pos, range, two_d, standing_only, return_bool);
			
			if return_bool then
				if result then
					return true;
				end;
			else
				count = count + result;
			end;
		end;
		
	else
		script_error("ERROR: number_close_to_position() called but supplied collection type " .. tostring(obj) .. " not recognised!");
	end;
	
	if return_bool then
		return false;
	end;
	
	return count;
end;


function standing_number_close_to_position(obj, pos, range, two_d)
	return number_close_to_position(obj, pos, range, two_d, true);
end;


function is_close_to_position(obj, pos, range, two_d, standing_only)
	return number_close_to_position(obj, pos, range, two_d, standing_only, true);
end;


function standing_is_close_to_position(obj, pos, range, two_d)
	return is_close_to_position(obj, pos, range, two_d, true);
end;























function distance_between_forces_test(unit, obj, standing_only)

	-- do the test if we're not only searching for routing units AND the unit is routing
	if not (is_routing_or_dead(unit) and standing_only) then
		local closest_unit = get_closest_unit(obj, unit:position(), standing_only)
		
		if is_unit(closest_unit) then
			return closest_unit:position():distance(unit:position());
		end;
	end;
	
	return 50000;
end;




function distance_between_forces(a, b, standing_only)
	local closest_distance = 50000;

	if is_table(a) then
		for i = 1, #a do
			local current_obj = a[i];
			local current_distance = 50000;
			
			if is_unit(current_obj) then
				current_distance = distance_between_forces_test(current_obj, b, standing_only)
			elseif is_scriptunit(current_obj) then
				current_distance = distance_between_forces_test(current_obj.unit, b, standing_only)
			else
				current_distance = distance_between_forces(current_obj, b, standing_only);
			end;
			
			if current_distance < closest_distance then
				closest_distance = current_distance;
			end;
		end;
	
	elseif is_units(a) then
		for i = 1, a:count() do
			local current_unit = a:item(i);
			
			local current_distance = distance_between_forces_test(current_unit, b, standing_only)
			
			if current_distance < closest_distance then
				closest_distance = current_distance;
			end;
		end;
		
	elseif is_army(a) then
		closest_distance = distance_between_forces(a:units(), b, standing_only);
		
		local r_units = a:get_reinforcement_units();
		
		if is_units(r_units) then
			local r_distance = distance_between_forces(r_units, b, standing_only);
			
			if r_distance < closest_distance then
				closest_distance = r_distance;
			end;
		end;
	
	elseif is_armies(a) then
		for i = 1, a:count() do
			local current_distance = distance_between_forces(a:item(i):units(), b, standing_only);
			
			if current_distance < closest_distance then
				closest_distance = current_distance;
			end;
		end;
	
	elseif is_alliance(a) then
		return distance_between_forces(a:armies(), b, standing_only);
	else
		script_error("ERROR: distance_between_forces() called but first force " .. tostring(a) .. " is not a recognised unit container, returning false")

		return false;
	end;
	
	return closest_distance;
end;










---------------------------------------------------------------
--
-- get_closest_unit
--
-- Returns the closest unit in the supplied container to
-- a supplied position. Supported containers
-- are units, army, armies, alliance and table.
--
---------------------------------------------------------------

function get_closest_unit(obj, pos, standing_only)
	if not is_vector(pos) then
		script_error("ERROR: get_closest_unit() called but supplied position " .. tostring(pos) .. " is not a vector!");
		
		return false;
	end;
		
	local standing_only = standing_only or false;
	local current_unit = nil;
	local current_distance = 0;
	local closest_unit = nil;
	local closest_distance = 50000;
	local closest_sunit = nil;
	
	if is_units(obj) then
		for i = 1, obj:count() do
			current_unit = obj:item(i);
			
			current_distance = get_closest_unit_test(current_unit, pos, standing_only);
			
			if current_distance < closest_distance then
				closest_distance = current_distance;
				closest_unit = current_unit;
			end;
		end;
		
	elseif is_army(obj) then
		closest_unit, closest_distance = get_closest_unit(obj:units(), pos, standing_only);
		
		-- try reinforcing units
		local r_units = obj:get_reinforcement_units();
		
		if is_units(r_units) then
			current_unit, current_distance = get_closest_unit(r_units, pos, standing_only);
			
			if current_distance < closest_distance then
				closest_distance = current_distance;
				closest_unit = current_unit;
			end;
		end;
	
	elseif is_armies(obj) then
		for i = 1, obj:count() do
			current_unit, current_distance = get_closest_unit(obj:item(i), pos, standing_only);
			
			if current_distance < closest_distance then
				closest_distance = current_distance;
				closest_unit = current_unit;
			end;
		end;
	
	elseif is_alliance(obj) then
		return get_closest_unit(obj:armies(), pos, standing_only);
	
	elseif is_table(obj) then
		for i = 1, #obj do
			local current_obj = obj[i];
			
			if is_unit(current_obj) then	
				current_distance = get_closest_unit_test(current_obj, pos, standing_only);
			
				if current_distance < closest_distance then
					closest_distance = current_distance;
					closest_unit = current_obj;
				end;
				
			elseif is_scriptunit(current_obj) then
				current_distance = get_closest_unit_test(current_obj.unit, pos, standing_only);
			
				if current_distance < closest_distance then
					closest_distance = current_distance;
					closest_unit = current_obj.unit;
					closest_sunit = current_obj;
				end;
				
			else
				current_unit, current_distance = get_closest_unit(current_obj, pos, standing_only);
			
				if current_distance < closest_distance then
					closest_distance = current_distance;
					closest_unit = current_unit;
				end;
			end;
		end;
	
	else
		script_error("ERROR: get_closest_unit() called but supplied collection " .. tostring(obj) .. " is not supported!");
		
		return nil;
	end;
		
	return closest_unit, closest_distance, closest_sunit;
end;


function get_closest_standing_unit(obj, pos)
	return get_closest_unit(obj, pos, true);
end;




function get_closest_unit_test(unit, pos, standing_only, closest_distance)
	-- if we're only considering standing units and the unit is routing return massive distance, otherwise return actual distance
	if not (standing_only and is_routing_or_dead(unit)) then
		return unit:position():distance(pos);
	end;
			
	-- unit is not closer
	return 50000;
end;











---------------------------------------------------------------
--
-- get_position_near_target()
--
-- Returns a vector at a random position near to a supplied 
-- vector. Other parameters control distance/position from 
-- the returned vector to the input position. Min_dist and 
-- max_dist are self explanatory, min_angle and max_angle 
-- allow the user to define an angle range from the given 
-- vector in which the random vector is constrained.
--
---------------------------------------------------------------

function get_position_near_target(pos, min_dist, max_dist, min_angle, max_angle)
	local bm = get_bm();
	local retval = v(0,0);
	local my_min_dist = 20;
	local my_max_dist = 50;
	local my_min_angle = 0;
	local my_max_angle = 360;
		
	if is_number(min_dist) and is_number(max_dist) and min_dist <= max_dist and min_dist >= 0 then
		my_min_dist = min_dist;
		my_max_dist = max_dist;
	end;
	
	if is_number(min_angle) and is_number(max_angle) and min_angle >= max_angle and min_angle >= 0 and max_angle <= 360 then
		my_min_angle = min_angle;
		my_max_angle = max_angle;
	end;
	
	local my_dist = math.random(my_min_dist, my_max_dist);
	local my_angle = math.random(my_min_angle, my_max_angle);
	
	retval:set_x(pos:get_x() + (my_dist * math.cos(d_to_r(my_angle))));
	retval:set_y(pos:get_y());
	retval:set_z(pos:get_z() + (my_dist * math.sin(d_to_r(my_angle))));
	
	--bm:out("Get_Position_Near_Target :: input position " .. Vector_To_String(pos) .. " and output position " .. Vector_To_String(retval) .. " :: my_dist was " .. my_dist .. " and my_angle was " .. my_angle);
	
	return retval;
end;



















---------------------------------------------------------------
--
-- contains_unit
--
-- Returns true is the supplied container contains the
-- supplied unit, otherwise returns false. Supported containers
-- are units, army, armies, alliance and table.
--
---------------------------------------------------------------

function contains_unit(obj, unit)	
	if is_units(obj) then
		if not is_unit(unit) then
			script_error("ERROR: contains_unit() called but second parameter given " .. tostring(unit) .. " is not a unit!");
		
			return false;
		end;
	
		for i = 1, obj:count() do
			if obj:item(i) == unit then
				return true;
			end;
		end;
		
		return false;
		
		
	elseif is_army(obj) then		
		if contains_unit(obj:units(), unit) then
			return true;
		end;
		
		local r_units = obj:get_reinforcement_units();
		
		if is_units(r_units) and contains_unit(r_units, unit) then
			return true;	
		end;
		
		return false;
		
	elseif is_armies(obj) then
		for i = 1, obj:count() do
			if contains_unit(obj:item(i), unit) then
				return true;
			end;
		end;
	
		return false;
		
	elseif is_alliance(obj) then
		return contains_unit(obj:armies(), unit);
	
	elseif is_table(obj) then
		for i = 1, #obj do
			if contains_unit(obj[i]) then
				return true;
			end;
		end;
		
		return false;
	else
		script_error("ERROR: contains_unit() called but first parameter " .. tostring(obj) .. " was not recognised!");
	end;
	
	return false;
end;

















---------------------------------------------------------------
--
-- Tops up a unit's ammo to the given level
--
---------------------------------------------------------------

function refill_ammo(unit, quantity)
	if not is_unit(unit) then
		script_error("ERROR! refill_ammo() called but first parameter " .. tostring(unit) .. " is not a unit!");
		
		return false;
	end;
	
	if not is_number(quantity) or quantity <= 0 then
		script_error("ERROR! refill_ammo() called but quantity " .. tostring(quantity) .. " is not a positive number!");
		
		return false;
	end;
	
	local starting_ammo = unit:starting_ammo();
		
	if starting_ammo > 0 and unit:ammo_left() / starting_ammo < quantity then
		unit:set_current_ammo_unary(quantity);
	end;
	
	return;
end;



---------------------------------------------------------------
--
-- refresh_sunit()
-- refresh_sunits()
--
-- refreshes a sunit between combat stages. Currently resets
-- ammo and fatigue (may attach other behaviours in future).
-- Use refresh_sunits to pass over a table of sunits.
--
---------------------------------------------------------------

function refresh_sunits(sunit_list)
	for i = 1, #sunit_list do
		if not is_routing_or_dead(sunit_list[i].unit) then
			refresh_sunit(sunit_list[i]);
		end;
	end;
end;

function refresh_sunit(sunit)
	sunit.unit:set_current_ammo_unary(1);
	sunit.uc:change_fatigue_amount(0.1);
end;











---------------------------------------------------------------
--
-- enable
--
-- Supply a unitcontroller, scriptunit or a table, and a 
-- value. Enables the unit (makes it visible/active) if the value 
-- is true, disables it if it's false. 
--
---------------------------------------------------------------

function enable(obj, value)
	if is_unitcontroller(obj) then
		obj:change_enabled(value);
		obj:set_invisible_to_all((not value));		
	
	elseif is_scriptunit(obj) then
		enable(obj.uc, value);
				
	elseif is_table(obj) then
		for i = 1, #obj do
			enable(obj[i], value);
		end;
	
	else
		script_error("ERROR: enable() called but supplied object [" .. tostring(obj) .. "] not recognised as a unitcontroller, scriptunit or a collection!");
	end;
end;

















---------------------------------------------------------------
--
-- print_buildings
--
-- Debug output of all building positions
--
---------------------------------------------------------------

function print_buildings(start_index, end_index)
	local bm = get_bm();

	if not start_index or not is_number(start_index) or start_index < 1 then
		start_index = 1;
	end;
	
	if not end_index or not is_number(end_index) or end_index > battle:buildings():count() then
		end_index = battle:buildings():count();
	end;

	for i = start_index, end_index do
		bm:out("Building " .. i .. " is at position " .. v_to_s(battle:buildings():item(i):position()));
	end;
end;



---------------------------------------------------------------
--
-- print_buildings_near
--
-- Debug output of all buildings near a position
--
---------------------------------------------------------------


function print_buildings_near(x, y, range)
	local bm = get_bm();

	if not x or not is_number(x) or x < -1000 or x > 1000 then
		script_error("ERROR: print_buildings_near(x, y) called but first parameter " .. tostring(x) .. " is not a number!");
		
		return false;
	end;
	
	if not y or not is_number(y) or y < -1000 or y > 1000 then
		script_error("ERROR: print_buildings_near(x, y) called but second parameter " .. tostring(y) .. " is not a number!");
		
		return false;
	end;
	
	if not is_number(range) or range <= 0 then
		range = 50;
	end;
	
	local pos = v(x, y);
	
	bm:out("Printing list of buildings within " .. range .. "m of " .. v_to_s(pos));
	bm:out("*****");
	
	for i = 1, bm:buildings():count() do
		if pos:distance_xz(bm:buildings():item(i):position()) < range then
			bm:out("Building " .. i .. " is at position " .. v_to_s(bm:buildings():item(i):position()));
		end;
	end;
	
	bm:out("*****");
end;



---------------------------------------------------------------
--
-- get_building_near
--
-- Returns the nearest building to a position
--
---------------------------------------------------------------

function get_building_near(x, y)
	local bm = get_bm();

	if not x or not is_number(x) or x < -1000 or x > 1000 then
		bm:out("get_building_near :: x co-ordinate is not valid (supplied value is (" .. tostring(x) .. ")");
	
		return false;
	end;
	
	if not y or not is_number(y) or y < -1000 or y > 1000 then
		bm:out("get_building_near :: y co-ordinate is not valid (supplied value is (" .. tostring(y) .. ")");
	
		return false;
	end;
	
	local pos = v(x, y);
	local current_distance = 0;
	local closest_distance = 50000;
	local closest_index = false;
	
	for i = 1, bm:buildings():count() do
		current_distance = pos:distance_xz(bm:buildings():item(i):central_position());
				
		if current_distance < closest_distance then
			closest_distance = current_distance;
			closest_index = i;
		end;
	end;
	
	if not closest_index then
		bm:out("get_building_near :: did not find any buildings on the map!");
		
		return nil;
	end;
	
	bm:out("get_building_near :: found building #" .. closest_index .. " at " .. v_to_s(bm:buildings():item(closest_index):position()) .. "(centre position is " .. v_to_s(bm:buildings():item(closest_index):central_position()) .. " which is " .. closest_distance .. " from " .. v_to_s(pos) .. ")");
	
	local debugdrawing = bm:debug_drawing();
	debugdrawing:draw_white_circle_on_terrain(bm:buildings():item(closest_index):central_position(), 5, 500);
	
	return bm:buildings():item(closest_index);
end;









---------------------------------------------------------------
--
-- number_alive
--
-- Returns the number of men in a collection that are 
-- alive and the initial number of men
-- Supported collections are alliance, armies, army,
-- units, unit, scriptunit and table
--
---------------------------------------------------------------

function number_alive(obj)	
	if is_unit(obj) then
		return obj:number_of_men_alive(), obj:initial_number_of_men();
	elseif is_scriptunit(obj) then
		return number_alive(obj.unit);
	elseif is_alliance(obj) then
		return number_alive(obj:armies());
	elseif is_army(obj) then
		local total_men_alive, total_men = number_alive(obj:units());
		local r_units = obj:get_reinforcement_units();
		local total_r_men_alive = 0;
		local total_r_men = 0;
		if is_units(r_units) then
			total_r_men_alive, total_r_men = number_alive(r_units);
		end;
			
		return total_men_alive + total_r_men_alive, total_men + total_r_men;
	end;
	
	local total_men = 0;
	local total_men_alive = 0;
	
	if is_armies(obj) or is_units(obj) then
		for i = 1, obj:count() do
			local additional_men_alive, additional_men = number_alive(obj:item(i));
			
			total_men_alive = total_men_alive + additional_men_alive;
			total_men = total_men + additional_men;
		end;
	elseif is_table(obj) then
		for i = 1, #obj do
			local additional_men_alive, additional_men = number_alive(obj[i]);
			
			total_men_alive = total_men_alive + additional_men_alive;
			total_men = total_men + additional_men;
		end;
	else
		script_error("number_alive ERROR: didn't recognise object [" .. tostring(obj) .. "]");
		return 0, 0;
	end;
		
	return total_men_alive, total_men;
end;


---------------------------------------------------------------
--
-- proportion_alive
--
-- Returns the unary proportion of a unit collection that's 
-- still alive
-- Supported collections are alliance, armies, army,
-- units, unit, scriptunit and table
--
---------------------------------------------------------------


function proportion_alive(obj)
	local total_men_alive, total_men = number_alive(obj);
	
	return total_men_alive / total_men;
end;











---------------------------------------------------------------
--
-- unit_proportion_alive
--
-- Returns the unary proportion of a unit that's still alive
--
---------------------------------------------------------------

function unit_proportion_alive(unit)
	if not is_unit(unit) then
		script_error("ERROR: unit_proportion_alive() called but supplied parameter " .. tostring(unit) .. " is not a unit!");
	
		return false;
	end;
	
	return unit:number_of_men_alive() / unit:initial_number_of_men();
end;








---------------------------------------------------------------
--
-- 	kill_unit_proportion(unit)
--
-- 	Kills a unary proportion of the unit
--
---------------------------------------------------------------

function kill_unit_proportion(unit, proportion, preserve)
	if not is_unit(unit) then
		script_error("ERROR: kill_unit_proportion() called but supplied parameter " .. tostring(unit) .. " is not a unit!");
	
		return false;
	end;
	
	if not is_number(proportion) or proportion < 0 or proportion > 1 then
		script_error("ERROR: kill_unit_proportion() called but supplied parameter " .. tostring(proportion) .. " is not a number between 0 and 1!");
	
		return false;
	end;
	
	local preserve = preserve or false;
	local proportion_to_kill = proportion;
	
	
	-- preserve flag prevents kill_unit_proportion from reducing unit strength to below supplied proportion
	if preserve_proportion then
		proportion_to_kill = proportion - (1 - unit_proportion_alive);
	end;
		
	unit:kill_number_of_men(unit:initial_number_of_men() * proportion_to_kill, false);
end;




---------------------------------------------------------------
--
-- 	unit_max_casualties(sunit, proportion)
--
-- 	Makes a sunit invincible if its size drops
--  below a given unary proportion
--
---------------------------------------------------------------

function unit_max_casualties(sunit, proportion, should_release)
	local bm = get_bm();
	local should_release = should_release or false;
	
	local watchname = sunit.name .. "_casualty_watch";

	bm:remove_process(watchname);
	sunit.uc:set_invincible(false);
	
	if should_release then
		sunit.uc:release_control();
	end;
	
	if proportion == 0 then
		return;
	end;
	
	bm:watch(
		function()
			--bm:out(sunit.name .. " unit_proportion_alive is " .. tostring(unit_proportion_alive(sunit.unit)) .. ", proportion given is " .. tostring(proportion));
			return unit_proportion_alive(sunit.unit) < proportion 
		end, 
		0, 
		function()
			bm:out("Making " .. sunit.name .. " invincible with " .. tostring(sunit.unit:number_of_men_alive()) .. " out of " .. tostring(sunit.unit:initial_number_of_men()) .. " remaining");
			sunit.uc:set_invincible(true);
			if should_release then
				sunit.uc:release_control()
			end;
			sunit.is_invincible = true 
		end, 
		watchname
	);
	bm:watch(function() return is_routing_or_dead(sunit.unit) end, 0, function() bm:remove_process(watchname) end, watchname);
end;





---------------------------------------------------------------
--
-- 	set_visible(obj, value)
--
-- 	sets visibility on a unitcontroller, a scriptunit or a
--	collection of the above to the given value using 
--	set_always_visible_to_all
--
---------------------------------------------------------------

function set_visible(obj, value)
	
	if is_unitcontroller(obj) then
		obj:set_always_visible_to_all(value);
		return true;
		
	elseif is_scriptunit(obj) then
		obj.uc:set_always_visible_to_all(value);
		return true;
		
	elseif is_table(obj) then
		for i = 1, #obj do
			set_visible(obj[i]);
		end;
		return true;
		
	else
		script_error("WARNING: set_visible() called but object [" .. tostring(obj) .. "] supplied not recognised");
	end;
	
	return false;
end;





---------------------------------------------------------------
--
-- 	is_visible_to_alliance(obj, alliance)
--
-- 	Returns true if any part of obj is visible to the specified
--	alliance by the rules of the visibility system. Supported 
--	objects are unit, units, army, armies, scriptunit and table.
--
---------------------------------------------------------------

function is_visible(obj, alliance)
	
	if is_unit(obj) then
		return obj:is_visible_to_alliance(alliance);
		
	elseif is_scriptunit(obj) then
		return obj.unit:is_visible_to_alliance(alliance);
		
	elseif is_units(obj) or is_armies(obj) then
		for i = 1, obj:count() do
			if is_visible(obj, alliance) then
				return true;
			end;
		end;
		
		return false;
	elseif is_army(obj) then
		return is_visible(obj:units(), alliance);
	elseif is_table(obj) then
		for i = 1, #obj do
			if is_visible(obj[i], alliance) then
				return true;
			end;
		end;
		
		return false;
	else
		script_error("WARNING: is_visible() called but object [" .. tostring(obj) .. "] supplied not recognised");
	end;
	
	return false;
end;













---------------------------------------------------------------
--
-- centre_point_table
--
-- Returns a vector that is the mean centre of a
-- table of supplied vectors (or buildings/units/scriptunits)
--
---------------------------------------------------------------

function centre_point_table(t)
	local total_x = 0;
	local total_y = 0;
	local total_z = 0;

	if not is_table(t) then
		script_error("ERROR: centre_point_table() called but supplied object [" .. tostring(t) .. "] is not a table!");
	end;
	
	if #t == 0 then
		return v(0, 0, 0);
	end;
	
	for i = 1, #t do
		local curr_vector = false;
		
		if is_vector(t[i]) then
			curr_vector = t[i];
			
		elseif is_building(t[i]) then
			curr_vector = t[i]:central_position();
			
		elseif is_unit(t[i]) then
			curr_vector = t[i]:position();
			
		elseif is_scriptunit(t[i]) then
			curr_vector = t[i].unit:position();
			
		else
			script_error("ERROR: centre_point_table() called but list item " .. i .. " is not a vector, building, unit or scriptunit, but a [" .. tostring(t[i]) .. "]");		
			return false;
		end;
		
		total_x = total_x + curr_vector:get_x();
		total_y = total_y + curr_vector:get_y();
		total_z = total_z + curr_vector:get_z();
	end;
	
	return v( total_x / #t, total_y /#t, total_z / #t);
end;





---------------------------------------------------------------
--
-- get_extreme_object
--
-- Takes a subject vector and a table of 
-- vectors/units/sunits/buildings. Returns the index
-- of the vector in the table which is furthest or
-- nearest from the subject vector (depending on whether
-- get_nearest) is set. Users should call get_furthest()
-- or get_nearest() which will call this function
--
---------------------------------------------------------------


function get_extreme_object(subject, v_list, get_nearest)

	-- if get_nearest we are looking for the nearest point, otherwise we are looking for the furthest
	local func_name = "get_furthest()";
	
	if get_nearest then
		func_name = "get_nearest()";
	end;

	-- check parameters
	if not is_vector(subject) then
		script_error("ERROR: " .. func_name .. " called but supplied subject [" .. tostring(subject) .. "] is not a vector");
		return false;
	end;
	
	if not is_table(v_list) then
		script_error("ERROR: " .. func_name .. " called but supplied vector list [" .. tostring(v_list) .. "] is not a table");
		return false;
	end;
	
	if #v_list == 0 then
		script_error("ERROR: " .. func_name .. " called but supplied vector list is empty!");
		return false;
	end;
	
	local extreme_distance = 0;
	local extreme_index = nil;
	local comparison_test = false;
	
	if get_nearest then
		-- set up extreme distance and comparison test as if we were testing for the nearest distance
		extreme_distance = 5000;
		comparison_test = 
			function(vec_a, vec_b, curr_min)
				local curr_dist = vec_a:distance(vec_b);
				if curr_dist < curr_min then
					return curr_dist;
				else
					return false;
				end;
			end;
	else
		-- set up comparison test as if we were testing for the furthest distance
		comparison_test = 
			function(vec_a, vec_b, curr_max)
				local curr_dist = vec_a:distance(vec_b);
				if curr_dist > curr_max then
					return curr_dist;
				else
					return false;
				end;
			end;
	end;
	
	for i = 1, #v_list do
		local curr_list_item = v_list[i];
		local curr_list_vec = false;
		
		if is_vector(curr_list_item) then
			curr_list_vec = curr_list_item;
		elseif is_unit(curr_list_item) then
			curr_list_vec = curr_list_item:position();
		elseif is_scriptunit(curr_list_item) then
			curr_list_vec = curr_list_item.unit:position();
		elseif is_building(curr_list_item) then
			curr_list_vec = curr_list_item:central_position();
		else
			script_error("ERROR: " .. func_name .. " called but object " .. i .. " in vector list is not a vector, unit, scriptunit or building, but [" .. tostring(curr_list_vec) .. "]");
			return false;
		end;
		
		-- do the test, if it returns a value then we have a new max/min distance value
		local test_result = comparison_test(subject, curr_list_vec, extreme_distance);
		if test_result then
			extreme_distance = test_result;
			extreme_index = i;
		end;
	end;
		
	return extreme_index, extreme_distance;
end;


function get_furthest(subject, v_list)
	return get_extreme_object(subject, v_list, false);
end;


function get_nearest(subject, v_list)
	return get_extreme_object(subject, v_list, true);
end;























---------------------------------------------------------------
--
-- E3 NILE STUFF
--
-- To document or remove
--
---------------------------------------------------------------


BOOL_Stop_All_Attacking_Closest = false;

function Set_Unit_Attacking_Closest(sunit, enemy_alliance, repeat_timer)
	if BOOL_Stop_All_Attacking_Closest then
		return;
	end;

	if not is_scriptunit(sunit) then
		script_error("ERROR: Set_Unit_Attacking_Closest() called but supplied object " .. tostring(sunit) .. " is not a scriptunit");
		return false;
	end;
	
	if not is_alliance(enemy_alliance) then
		script_error("ERROR: Set_Unit_Attacking_Closest() called but supplied enemy alliance " .. tostring(enemy_alliance) .. " is not an alliance");
		return false;
	end;
	
	if not is_number(repeat_timer) or repeat_timer <= 100 then
		script_error("ERROR: Set_Unit_Attacking_Closest() called but supplied repeat timer " .. tostring(repeat_timer) .. " is not a number > 100");
		return false;
	end;

	local bm = get_bm();
	
	if is_routing_or_dead(sunit.unit) then
		bm:out("Set_Unit_Attacking_Closest() finishing as " .. sunit.name .. " is routing or dead");
		return;
	end
	
	local closest_unit = get_closest_unit(enemy_alliance, sunit.unit:position(), true);
	
	sunit.uc:attack_unit(closest_unit, true, true);
	
	bm:callback(function() Set_Unit_Attacking_Closest(sunit, enemy_alliance, repeat_timer) end, repeat_timer, "Set_Unit_Attacking_Closest");
end;





















-- for prologue battles
function start_advice_tickbox_listener(eh)
	eh:add_listener(
		"advice_tickbox_listener",
		"ComponentLClickUp", 
		function(context) return context.string == "button_newest" end,
		function(context) get_bm():close_advisor() end, 
		true
	);
end;


function stop_advice_tickbox_listener(eh)
	eh:remove_listener("advice_tickbox_listener");
end;








