



-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	ADDITIONAL DEMO SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

bm:out("Loading additional demo script");

BOOL_Demo_Script_Loaded = true;

function TF_unit_max_casualties(sunit, proportion, should_release)
	if is_routing_or_dead(sunit.unit) then
		bm:out("TF_unit_max_casualties() called on " .. sunit.name .. " with proportion " .. tostring(proportion) .. " but unit is routing");
		sunit.uc:set_invincible(false);
		sunit.uc:release_control();
		
		return;
	end;
	
	bm:out("TF_unit_max_casualties() called on " .. sunit.name .. " with proportion " .. tostring(proportion));
	
	if sunit.tf_is_dying then
		bm:out(sunit.name .. " is marked to die, so doing nothing");
		sunit.uc:morale_behavior_default();
		sunit.uc:set_invincible(false);
		return;
	end;

	if proportion > 0 then
		if sunit.tf_is_abandoned then
			sunit.tf_is_abandoned = false;
			bm:out(sunit.name .. " is no longer abandoned");
		end;
		sunit.uc:morale_behavior_fearless();
	else
		if not sunit.tf_is_abandoned then
			bm:out(sunit.name .. " is being abandoned !!");
			sunit.tf_is_abandoned = true;
		end;
		sunit.uc:morale_behavior_default();
	end;
	
	return unit_max_casualties(sunit, proportion, should_release);
end;



-- initial setup
bm:watch(function() return BOOL_Battle_Started end, 0, function() DEMO_Setup_Roman_Army_Start() end)

function DEMO_Setup_Roman_Army_Start()
	bm:out("DEMO_Setup_Roman_Army_Start() called");
	
	-- set Roman max casualty rates at start
	local rom_cas_rate = 0.8;
	
	if BOOL_Short_Battle then
		rom_cas_rate = 0.7;
	end;
	
	TF_unit_max_casualties(SUnit_Rom_01, rom_cas_rate, true);
	TF_unit_max_casualties(SUnit_Rom_02, rom_cas_rate, true);
	TF_unit_max_casualties(SUnit_Rom_03, rom_cas_rate, true);
	TF_unit_max_casualties(SUnit_Rom_04, rom_cas_rate, true);
	TF_unit_max_casualties(SUnit_Rom_05, rom_cas_rate, true);
	TF_unit_max_casualties(SUnit_Rom_06, rom_cas_rate, true);
	TF_unit_max_casualties(SUnit_Rom_07, rom_cas_rate, true);
	TF_unit_max_casualties(SUnit_Rom_08, rom_cas_rate, true);
	TF_unit_max_casualties(SUnit_Rom_09, rom_cas_rate, true);
	TF_unit_max_casualties(SUnit_Rom_10, 0.4, true);
	TF_unit_max_casualties(SUnit_Rom_11, 0.4, true);
	
	-- S2 Germans can't die initially
	SUnit_Ger_S2_01.uc:morale_behavior_fearless();
	SUnit_Ger_S2_02.uc:morale_behavior_fearless();
	TF_unit_max_casualties(SUnit_Ger_S2_01, 0.75);
	TF_unit_max_casualties(SUnit_Ger_S2_02, 0.75);
	
	-- when S2 defence is set up, allow S3 attack to start if it hasn't already
	bm:callback(
		function()
			bm:watch(function() return SUnit_Rom_09.unit:is_moving() end, 7000, function() Start_S3_Attack("SUnit_Rom_09 is moving") end);
		end,
		5000
	);
	
	-- Allow S2 Germans to die when the player cav has done damage
	bm:watch(
		function() return unit_proportion_alive(SUnit_Ger_S3_05.unit) < 1 end,
		0,
		function()
			SUnit_Ger_S2_01.uc:morale_behavior_default();
			SUnit_Ger_S2_02.uc:morale_behavior_default();
			TF_unit_max_casualties(SUnit_Ger_S2_01, 0);
			TF_unit_max_casualties(SUnit_Ger_S2_02, 0);
		end
	);
	
	-- S3 Germans can't die initially
	TF_unit_max_casualties(SUnit_Ger_S3_01, 0.55);
	TF_unit_max_casualties(SUnit_Ger_S3_02, 0.55);
	TF_unit_max_casualties(SUnit_Ger_S3_03, 0.55);
	TF_unit_max_casualties(SUnit_Ger_S3_04, 0.55);
	
	-- S3 German skirmishers attacking player general cannot die until S2 is clear,
	-- then when it's dead tell the player cav to halt (to stop it chasing)
	TF_unit_max_casualties(SUnit_Ger_S3_05, 0.4);
	SUnit_Ger_S3_05.uc:morale_behavior_fearless();
	bm:watch(
		function() return is_routing_or_dead(SUnit_Ger_S2_01.unit) and is_routing_or_dead(SUnit_Ger_S2_02.unit) end, 
		0, 
		function()
			TF_unit_max_casualties(SUnit_Ger_S3_05, 0);
			SUnit_Ger_S3_05.uc:morale_behavior_default();
			bm:watch(
				function() return is_routing_or_dead(SUnit_Ger_S3_05.unit) end, 
				0, 
				function() 
					SUnit_Rom_01.uc:halt(); 
					SUnit_Rom_02.uc:halt(); 
					SUnit_Rom_01.uc:release_control(); 
					SUnit_Rom_02.uc:release_control(); 
				end
			);
		end
	);
		
	bm:watch(function() return BOOL_S2_Second_Attack_Started end, 0, function() DEMO_Setup_Roman_Army_S1_Evac() end);
end;


function DEMO_Setup_Roman_Army_S1_Evac(count)

	-- abandon S1 Romans
	DEMO_Abandon_S1_Romans();
	
	-- mid S3 units
	TF_unit_max_casualties(SUnit_Ger_S3_03, 0);
	TF_unit_max_casualties(SUnit_Ger_S3_04, 0);
	unit_rout_on_casualties(SUnit_Ger_S3_03, 0.6);
	unit_rout_on_casualties(SUnit_Ger_S3_04, 0.6);
	
	bm:callback(
		function()
			-- S3 blockage units
			TF_unit_max_casualties(SUnit_Ger_S3_01, 0);
			TF_unit_max_casualties(SUnit_Ger_S3_02, 0);
			unit_rout_on_casualties(SUnit_Ger_S3_01, 0.65);
			unit_rout_on_casualties(SUnit_Ger_S3_02, 0.65);

			kill_over_time(SUnit_Ger_S3_01, 15);
			kill_over_time(SUnit_Ger_S3_02, 15);
			kill_over_time(SUnit_Ger_S3_03, 15);
			kill_over_time(SUnit_Ger_S3_04, 15);
		
			-- something for the cav to chew on
			SUnit_Ger_S3_27.uc:morale_behavior_fearless();
			TF_unit_max_casualties(SUnit_Ger_S3_27, 0.7);
			unit_rout_on_casualties(SUnit_Ger_S3_27, 0.5);
			bm:watch(
				function() return BOOL_Mid_Attack_Prepped end,
				0, 
				function()
					SUnit_Ger_S3_27.uc:morale_behavior_default();
					TF_unit_max_casualties(SUnit_Ger_S3_27, 0);
					unit_rout_on_casualties(SUnit_Ger_S3_27, 0.6);
				end
			);
		end,
		5000
	);	
	
	bm:watch(function() return BOOL_Mid_Attack_Launched end, 0, function() DEMO_Setup_Roman_Army_Mid_Attack() end);
end;


function DEMO_Abandon_S1_Romans(count)
	count = count or 0;
	
	if count == 0 then
		bm:out("DEMO_Abandon_S1_Romans() starting");
	end;
	
	if count == 5 then
		bm:out("DEMO_Abandon_S1_Romans() finished");
		
		return;
	end;
	
	local rom_cas_rate = 0.65;
	
	if BOOL_Short_Battle then
		rom_cas_rate = 0.5;
	end;
	
	for i = 1, #Rom_Sunits do
		if Area_S1:is_in_area(Rom_Sunits[i].unit) then
			TF_unit_max_casualties(Rom_Sunits[i], 0, true);
			-- nasty
			kill_over_time(Rom_Sunits[i], 5, 0.2);
		else
			TF_unit_max_casualties(Rom_Sunits[i], rom_cas_rate, true);
		end;
	end;
	
	bm:callback(function() DEMO_Abandon_S1_Romans(count + 1) end, 5000, "DEMO_Abandon_S1_Romans");
end;






function DEMO_Setup_Roman_Army_Mid_Attack(count)
	bm:out("DEMO_Setup_Roman_Army_Mid_Attack() called");
	
	-- stop previous abandoning-of-Romans endeavour
	bm:remove_process("DEMO_Abandon_S1_Romans");
	
	-- start abandoning Romans in S1 and S2
	DEMO_Abandon_S1_S2_Romans();
				
	bm:watch(function() return BOOL_M1_Ambush_Launched end, 0, function() DEMO_Setup_M1_Ambush() end);
	
	bm:watch(function() return BOOL_M2_Dogs_Are_Attacking end, 0, function() DEMO_Dogs_About_To_Attack() end);
end;




function DEMO_Abandon_S1_S2_Romans(count)
	count = count or 0;

	if count == 0 then
		bm:out("DEMO_Abandon_S1_S2_Romans() starting");
	end;
	
	if count == 5 then
		bm:out("DEMO_Abandon_S1_S2_Romans() finished");
		
		return;
	end;
	
	for i = 1, #Rom_Sunits do
		if Area_S1:is_in_area(Rom_Sunits[i].unit) or Area_S2:is_in_area(Rom_Sunits[i].unit) then
			TF_unit_max_casualties(Rom_Sunits[i], 0, true);
		else
			-- postpone reduction in casualty cap so we can do it when the dogs are upon us
			Rom_Sunits[i].TF_is_in_mid_section = true;
		end;
	end;
	
	bm:callback(function() DEMO_Abandon_S1_Romans(count + 1) end, 5000, "DEMO_Abandon_S1_Romans");
end;



function DEMO_Dogs_About_To_Attack()
	bm:out("DEMO_Dogs_About_To_Attack() called");
	
	local rom_cas_rate = 0.55;
	
	if BOOL_Short_Battle then
		rom_cas_rate = 0;
	end;
	
	bm:callback(
		function()
			for i = 1, #Rom_Sunits do
				local current_sunit = Rom_Sunits[i];
				
				if current_sunit.TF_is_in_mid_section then
					TF_unit_max_casualties(current_sunit, rom_cas_rate, true);
				end;
			end;
		end,
		100
	);
end;









function DEMO_Setup_M1_Ambush()
	bm:out("DEMO_Setup_M1_Ambush() called");
	
	-- find out who tripped the ambush
	local ambush_sunit = get_closest_sunit(Rom_Sunits, SUnit_Ger_M1_02.unit:position());
	
	if ambush_sunit == SUnit_Rom_02 then
		TF_unit_max_casualties(SUnit_Rom_02, 0, true);
		bm:callback(
			function() 
				bm:out("Beginning to kill Rom_02 now");
				SUnit_Rom_02.tf_is_dying = true;
				kill_over_time(SUnit_Rom_02, 20, 0);
			end, 
			15000
		);
	else
		bm:out("Ambush wasn't triggered by Rom_02, it was triggered by " .. ambush_sunit.name .. " - eek!");
	end;
	
	bm:callback(function() SUnit_Ger_M1_01.uc:morale_behavior_rout() end, 5000);
	
	
	
	bm:callback(
		function()
			unit_rout_on_casualties(SUnit_Ger_M1_02, 0.85);
			--unit_rout_on_casualties(SUnit_Ger_M1_03, 0.75);
		end, 
		20000
	);
end;




bm:watch(function() return BOOL_Blockade_Started end, 0, function() DEMO_Setup_Roman_Army_Blockade() end)

function DEMO_Setup_Roman_Army_Blockade()
	if not BOOL_M3_Second_Attack_Started then
		-- we have skipped here
		bm:out("Killing portion of Roman army");
		
		for i = 1, #Rom_Sunits do
			Rom_Sunits[i].uc:set_invincible(false);
		end;
		
		kill_unit_proportion(SUnit_Rom_01.unit, 0.6, true);
		kill_unit_proportion(SUnit_Rom_02.unit, 1, true);
		kill_unit_proportion(SUnit_Rom_03.unit, 0.6, true);
		kill_unit_proportion(SUnit_Rom_04.unit, 0.6, true);
		kill_unit_proportion(SUnit_Rom_05.unit, 0.6, true);
		kill_unit_proportion(SUnit_Rom_06.unit, 0.6, true);
		kill_unit_proportion(SUnit_Rom_07.unit, 0.6, true);
		kill_unit_proportion(SUnit_Rom_08.unit, 0.6, true);
		kill_unit_proportion(SUnit_Rom_09.unit, 0.6, true);
		kill_unit_proportion(SUnit_Rom_10.unit, 1, true);
		kill_unit_proportion(SUnit_Rom_11.unit, 1, true);
	end;
	
	-- delay rest of setup
	bm:callback(function() DEMO_Finish_Setup_Roman_Army_Blockade() end, 500);
end;


function DEMO_Finish_Setup_Roman_Army_Blockade()
	local rom_cas_rate = 0.45;
	
	if BOOL_Short_Battle then
		rom_cas_rate = 0;
	end;

	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
	
		TF_unit_max_casualties(current_sunit, rom_cas_rate, true);
		
		bm:watch(
			function() return is_close_to_position(Berserker_Units, current_sunit.unit:position(), 50, true, true) end,
			0,
			function() DEMO_Roman_Unit_Abandoned_To_Berserkers(current_sunit) end
		);
	end;
	
	TF_unit_max_casualties(SUnit_Ger_F1_01, 0.8);
	TF_unit_max_casualties(SUnit_Ger_F1_02, 0.8);
	TF_unit_max_casualties(SUnit_Ger_F1_03, 0.8);
	TF_unit_max_casualties(SUnit_Ger_F1_04, 0.8);
		
	bm:watch(function() return BOOL_Berserker_Attack_Started end, 0, function() DEMO_Setup_Berserker_Attack_Start() end);	
	
	bm:watch(function() return BOOL_Final_Attack_01_Started end, 0, function() DEMO_Setup_Roman_Army_Final_Attack_01() end);
end;


function DEMO_Roman_Unit_Abandoned_To_Berserkers(sunit)
	bm:out(sunit.name .. " is close to the Berserkers");

	TF_unit_max_casualties(sunit, 0, true);
	
	bm:repeat_callback(
		function() 
			if is_close_to_position(Berserker_Units, sunit.unit:position(), 20, true, true) then
				kill_unit_proportion(sunit.unit, 0.2);
			end;
		end,
		3000
	);
end;




function DEMO_Setup_Berserker_Attack_Start()
	bm:callback(
		function() 
			TF_unit_max_casualties(SUnit_Ger_F1_01, 0);
			TF_unit_max_casualties(SUnit_Ger_F1_02, 0);
			TF_unit_max_casualties(SUnit_Ger_F1_03, 0);
			TF_unit_max_casualties(SUnit_Ger_F1_04, 0);
		end,
		10000
	);
end;


function DEMO_Setup_Roman_Army_Final_Attack_01()
	local rom_cas_rate = 0.4;
	
	if BOOL_Short_Battle then
		rom_cas_rate = 0;
	end;
	
	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		
		if not current_sunit.tf_is_abandoned then
			TF_unit_max_casualties(current_sunit, rom_cas_rate, true);
		end;
	end;
	
	bm:watch(function() return BOOL_Final_Attack_02_Started end, 0, function() DEMO_Setup_Roman_Army_Final_Attack_02() end);
end;


function DEMO_Setup_Roman_Army_Final_Attack_02()
	local rom_cas_rate = 0.32;
	
	if BOOL_Short_Battle then
		rom_cas_rate = 0;
	end;

	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		
		if not current_sunit.tf_is_abandoned then
			TF_unit_max_casualties(current_sunit, rom_cas_rate, true);
		end;
	end;
	
	bm:watch(function() return BOOL_Final_Attack_03_Started end, 0, function() DEMO_Setup_Roman_Army_Final_Attack_03() end);
end;


function DEMO_Setup_Roman_Army_Final_Attack_03()
	local rom_cas_rate = 0.25;
	
	if BOOL_Short_Battle then
		rom_cas_rate = 0;
	end;

	for i = 1, #Rom_Sunits do
		local current_sunit = Rom_Sunits[i];
		
		if not current_sunit.tf_is_abandoned then
			TF_unit_max_casualties(current_sunit, rom_cas_rate, true);
		end;
	end;
end;