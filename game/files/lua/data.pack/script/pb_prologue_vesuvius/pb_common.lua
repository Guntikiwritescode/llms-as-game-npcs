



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









