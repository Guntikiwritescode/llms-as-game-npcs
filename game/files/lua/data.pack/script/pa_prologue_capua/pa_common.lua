


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	COMMON SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

function Hide_Units(uc)
	uc:fire_at_will(false);
	uc:change_enabled(false);
	uc:set_invisible_to_all(true);
end;

function Show_Units(uc)
	uc:fire_at_will(true);
	uc:change_enabled(true);
	uc:set_invisible_to_all(false);
	uc:halt();
end;

function Disappear_Units(sunit, suppress_comment)
	if not suppress_comment then
		bm:out("Disappearing " .. sunit.name);
	end;
	
	sunit.uc:kill();
	Hide_Units(sunit.uc);
end;


function Clear_Subtitles()
	local bm = get_bm();
	local subtitles = bm:subtitles();
	
	subtitles:end_subtitles();	
	subtitles:clear();	
end;

function Display_Subtitles(text, duration, position)
	local bm = get_bm();
	local subtitles = bm:subtitles();
	local position = position or "top_centre";

	bm:out("Displaying subtitle [" .. text .. "] for " .. tostring(duration) .. "ms");
	
	bm:remove_process("Subtitle_Clear");
	
	subtitles:end_subtitles();	
	subtitles:clear();
	subtitles:begin(position);
	subtitles:push_back_subtitle_entry(0, duration, text);
	
	bm:callback(function() subtitles:end_subtitles() end, duration, "Subtitle_Clear");
end;


function Active_Units_Outside_Areas(sunits, areas)
	for i = 1, #sunits do
		local current_sunit = sunits[i];
		
		-- if it's not routing and not in any of our designated areas then return true
		if (not is_routing_or_dead(current_sunit.unit)) then		
			if is_convexarea(areas) then
				-- one area
				if not areas:is_in_area(current_sunit.unit) then
					return true;
				end;
			
			else
				-- table of areas
				for j = 1, #areas do
					if not areas[i]:is_in_area(current_sunit.unit) then
						return true;
					end;
				end;
			end;
		end;
	end;
	
	return false;
end;


function Any_Units_Under_Missile_Attack(sunits)
	for i = 1, #sunits do
		if sunits[i].unit:is_under_missile_attack() then
			return true;
		end;
	end;
	
	return false;
end;


function Any_Units_Taken_Casualties(sunits, proportion)
	for i = 1, #sunits do
		if unit_proportion_alive(sunits[i].unit) < proportion then
			return true;
		end;
	end;
	
	return false;
end;


function Any_Units_Moving_Fast(sunits)
	for i = 1, #sunits do
		local current_sunit = sunits[i];
		if current_sunit.unit:is_moving_fast() then
			return true;
		end;
	end;
	return false;
end;


function rout_on_next_casualty(sunit)
	local current_proportion_alive = unit_proportion_alive(sunit.unit);
	
	get_bm():watch(function() return unit_proportion_alive(sunit.unit) < current_proportion_alive end, 0, function() sunit.uc:morale_behavior_rout() end, sunit.name .. "_rout_on_next_casualty");
end;


function stop_rout_on_next_casualty(sunit)
	get_bm():remove_process(sunit.name .. "_rout_on_next_casualty");
end;


function Set_Max_Casualties(sunit_list, casualty_rate, should_release)
	for i = 1, #sunit_list do
		local current_sunit = sunit_list[i];
		
		if casualty_rate > 0 then
			current_sunit.uc:morale_behavior_fearless();
		end;
		
		unit_max_casualties(current_sunit, casualty_rate, should_release);
	end;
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
				sunit.unit:kill_number_of_men(men_to_kill_per_tick, false) 
			end, 
			tick_time * i, 
			callback_name
		);
	end;
end;











function cache_position(obj)
	if is_scriptunit(obj) then
		obj.cached_pos = obj.unit:position();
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













