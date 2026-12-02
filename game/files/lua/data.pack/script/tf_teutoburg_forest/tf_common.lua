


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	COMMON SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------


function Attack_Closest_Enemy(sunit, enemy_alliance)
	local closest_enemy = get_closest_unit(enemy_alliance, sunit.unit:position());

	sunit.uc:attack_unit(closest_enemy, true, true);
end;



function Disappear_Units(sunit, suppress_comment)
	if not suppress_comment then
		bm:out("Disappearing " .. sunit.name);
	end;
	
	sunit.uc:kill();
	Hide_Units(sunit.uc);
end;

function Hide_Units(uc)
	uc:change_behaviour_active("fire_at_will", false);
	uc:change_enabled(false);
	uc:set_invisible_to_all(true);
end;

function Show_Units(uc)
	uc:change_behaviour_active("fire_at_will", true);
	uc:change_enabled(true);
	uc:set_invisible_to_all(false);
	uc:halt();
end;


function Prevent_Rallying(sunits, verbose)
	local bm = get_bm();
	
	for i = 1, #sunits do
		local current_sunit = sunits[i];
	
		bm:watch(
			function() 
				return is_routing_or_dead(current_sunit.unit) 
			end, 
			0, 
			function() 
				if verbose then
					bm:out(current_sunit.name .. ":: forcing rout");
				end;
				
				current_sunit.uc:morale_behavior_fearless();
				current_sunit.uc:morale_behavior_rout();
			end
		);
	end;
end;



function unit_rout_on_casualties(sunit, proportion)
	local bm = get_bm();
	local name = sunit.name;
	
	if not name then
		script_error("unit_rout_on_casualties() called but sunit " .. tostring(sunit) .. " doesn't exist?")
	end;
	
	local watchname = name .. "_rout_on_casualties";

	bm:remove_process(watchname);
	
	if proportion == 0 then
		return;
	end;
	
	bm:watch(function() return unit_proportion_alive(sunit.unit) < proportion end, 0, function() sunit.uc:morale_behavior_rout() end, watchname)
	bm:watch(function() return is_routing_or_dead(sunit.unit) end, 0, function() bm:remove_process(watchname) end, watchname);
end;



function unit_fearless_until_casualties(sunit, proportion)
	local bm = get_bm();
	local name = sunit.name;
	
	if not name then
		script_error("unit_fearless_until_casualties() called but sunit " .. tostring(sunit) .. " doesn't exist?")
	end;
	
	local watchname = name .. "_fearless_until_casualties";

	bm:remove_process(watchname);
	
	if proportion == 0 then
		return;
	end;
	
	if unit_proportion_alive(sunit.unit) > proportion then
		sunit.uc:morale_behavior_fearless();
	end;
	
	bm:watch(function() return unit_proportion_alive(sunit.unit) < proportion end, 0, function() sunit.uc:morale_behavior_default() end, watchname)
	bm:watch(function() return is_routing_or_dead(sunit.unit) end, 0, function() bm:remove_process(watchname) end, watchname);
end;





function Get_Closest_Visible_Unit(unit, units)
	local closest_distance = 5000;
	local closest_unit = nil;
	local current_distance = 0;
	local current_unit = nil;
	
	if not is_units(units) then
		script_error("Get_Closest_Visible_Unit() called but parameter " .. tostring(units) .. " is not a units collection!");
	end;

	for i = 1, units:count() do
		current_unit = units:item(i);
		current_distance = unit:position():distance(current_unit:position());
		
		if current_distance < closest_distance and current_unit:is_valid_target() and not is_routing_or_dead(current_unit) then
			closest_unit = current_unit;
			closest_distance = current_distance;
		end;
	end;
	
	return closest_unit;
end;




function Train_On_Closest_Enemy(sunit, enemy_units, always_run, prox_threshold, prox_timeout, prox_timestamp, pos_test, pos_callback)
	local always_run = always_run or false;
	local name = sunit.name;
	
	local closest_enemy = Get_Closest_Visible_Unit(sunit.unit, enemy_units);
	
	if not is_unit(closest_enemy) then
		bm:out("Train_On_Closest_Enemy() exiting for " .. sunit.name .. " as no enemy units found, are they all routing or hiding?");
		return;
	end;	
	
	local should_run = true;
	local current_distance = 0;
	
	if not always_run then
		if pos_test and pos_test() then
			pos_callback();
			
			-- exit here
			return;
		end;
	
		current_distance = sunit.unit:position():distance(closest_enemy:position());
		--bm:out(name .. " about to test distance, it is " .. tostring(current_distance));
		if current_distance < prox_threshold then
			should_run = false;
		end;
			
			-- THIS SUBSYSTEM IS SHITE
			--[[
			if current_distance < prox_threshold * 0.6 then
				if not prox_timestamp then
					--bm:out(name .. " is now within inner proximity, starting timer");
					prox_timestamp = timestamp_tick;
				
				elseif prox_timestamp + prox_timeout > timestamp_tick then
					--bm:out(name .. " is within inner proximity, but hasn't reached timeout yet, timestamp_tick is " .. timestamp_tick .. ", prox_timestamp is " .. prox_timestamp .. " and prox_timeout is " .. prox_timeout);
				else
					bm:out(name .. " is within inner proximity and has exceeded timeout, timestamp_tick is " .. timestamp_tick .. ", prox_timestamp is " .. prox_timestamp .. " and prox_timeout is " .. prox_timeout);
					should_run = true;
				end;
			else
				--bm:out(name .. " is now within proximity, but not inner proximity");
			end;
		else
			--bm:out(name .. " is not within proximity");
			prox_timestamp = nil;
		end;
		]]
	end;
	
	if should_run then
		--bm:out(name .. " ordering to attack fast");
		sunit.uc:attack_unit(closest_enemy, true, true);
	else
		--bm:out(name .. " ordering to attack slow");
		
		if sunit.unit:is_moving_fast() then
			--bm:out(name .. " (halting first)");
			sunit.uc:halt();
		end;
		
		sunit.uc:attack_unit(closest_enemy, true, false);
	end;
		
	bm:callback(function() Train_On_Closest_Enemy(sunit, enemy_units, always_run, prox_threshold, prox_timeout, prox_timestamp, pos_test, pos_callback) end, 5000, name .. "_Train_On_Closest_Enemy");
end;


function Stop_Train(sunit)
	get_bm():remove_process(sunit.name .. "_Train_On_Closest_Enemy");
end;





function kill_over_time(sunit, t, min_proportion)
	if not is_sunit(sunit) then
		script_error("ERROR: kill_unit_over_time() called but first parameter " .. tostring(sunit) .. " is not a sunit, exiting");
		
		return false;
	end;
	
	if not is_number(t) or t <= 0 then
		script_error("ERROR: kill_unit_over_time() called but second parameter " .. tostring(t) .. " is not a positive number, exiting");
		
		return false;
	end;

	local bm = get_bm();
	local min_proportion = min_proportion or 0;
		
	local tick_time = 200;
	local current_men_alive = sunit.unit:number_of_men_alive();
	
	local min_men_alive = min_proportion * (sunit.unit:initial_number_of_men() / 100);
	local number_of_ticks = math.ceil(t * (1000 / tick_time));
	
	if number_of_ticks > current_men_alive then
		if t > 1000 then
			script_error("ERROR: kill_unit_over_time() called on " .. sunit.name .. " over duration " .. tostring(t) .. " but number_of_ticks works outs out to a LOT more than current_men_alive! Did you specify the duration in ms instead of s?");
		
			return false;
		end;
		
		number_or_ticks = current_men_alive;
	end;
	
	local callback_name = sunit.name .. "_kill_unit_over_time";
	
	bm:remove_process(callback_name);
	
	local men_to_kill_per_tick = math.ceil((current_men_alive - min_men_alive) / number_of_ticks);
	
	-- failsafe
	if men_to_kill_per_tick < 1 then
		men_to_kill_per_tick = 1;
	end;
	
	sunit.uc:set_invincible(false);
			
	for i = 1, number_of_ticks do
		bm:callback(
			function()
				sunit.unit:kill_number_of_men(men_to_kill_per_tick) 
			end, 
			tick_time * i, 
			callback_name
		);
	end;
end;



function get_closest_sunit(sunit_list, position, standing_only)
	local standing_only = standing_only or false;

	local closest_distance = 5000;
	local closest_sunit = false;
	local current_distance = 0;
	
	if not is_table(sunit_list) or #sunit_list == 0 then
		script_error("ERROR: get_closest_sunit() called but first parameter " .. tostring(sunit_list) .. " is not a list of sunits!");
		
		return false;
	end;
	
	if not is_vector(position) then
		script_error("ERROR: get_closest_sunit() called but second parameter " .. tostring(position) .. " is not a vector!");
		
		return false;
	end;

	for i = 1, #sunit_list do
		local current_sunit = sunit_list[i];
	
		-- if we're not limited to standing units, or we are and this unit IS standing, do the range test
		if not standing_only or (standing_only and not is_routing_or_dead(current_sunit.unit)) then
			current_distance = current_sunit.unit:position():distance(position);
		
			if current_distance < closest_distance then
				closest_distance = current_distance;
				closest_sunit = current_sunit;
			end;
		end;
	end;
	
	return closest_sunit, closest_distance;
end;

