


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	COMMON SCRIPT
--
--	Useful functions go in here
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------





-- make skirmishers skirmish

function Set_Skirmish(sunits, value)
	bm:out("Set skirmish behaviour on " .. #sunits .. " units to " .. tostring(value));

	for i = 1, #sunits do
		sunits[i].uc:change_behaviour_active("skirmish", value);
	end;
end;



-- take control of all sunits in a table

function Take_Control_Of_SUnits(sunits)
	bm:out("Taking control of " .. #sunits .. " units");

	for i = 1, #sunits do
		sunits[i].uc:take_control();
	end;
end;



-- takes a table of scripted units and releases them to the generic AI
function Release_SUnits_To_AI(sunits)
	if not is_table(sunits) then
		script_error("ERROR! Release_SUnits_To_AI() called but supplied parameter [" .. tostring(sunits) .. "] is not a table!");
		return false;
	end;
	
	if #sunits then
		return false;
	end;
	
	local uc = nil;
	local army = nil;
	local output = {};
	
	for i = 1, #sunits do
		local current_sunit = sunits[i];
		
		if not is_scriptunit(current_sunit) then
			script_error("ERROR! Release_SUnits_To_AI() called but table item " .. i .. " is not a scriptunit, it's [" .. tostring(current_sunit) .. "] instead");
			return false;
		end;
	
		if not uc then
			army = current_sunit.army;
			uc = army:create_unit_controller();
			
		elseif current_sunit.army ~= army then
			script_error("ERROR! Release_SUnits_To_AI() called but sunit " .. i .. " is not a member of army " .. tostring(army) .. " but of army " .. tostring(current_sunit.army) .. "] instead");
			return false;
		end;
		
		uc:add_units(current_sunit.unit);
		table.insert(output, current_sunit.name);
	end;

	local outputstr = "Releasing units ["
	for i = 1, #output do
		outputstr = outputstr .. output[i];
	end;
	outputstr = outputstr .. "] to AI"
	
	uc:release_control();
end;