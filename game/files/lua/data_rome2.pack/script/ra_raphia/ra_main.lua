


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	MAIN BATTLE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------


BOOL_Should_Release_To_AI = true;


-- called at start of deployment phase
function Deployment_Phase()
	bm:out("Battle is in deployment phase");
end;



-- end of deployment phase i.e. battle start
function End_Deployment_Phase()
		
	-- launch cutscene, or straight into battle without it
	Play_Cutscene_Intro();
	
	-- force units to be visible for cutscene
	Force_Visibility(Seleucid_Sunits, true);
	bm:out("Forcing Seleucid units to be visible");
	-- Start_Battle_No_Cutscene();
end;


function Start_Battle_No_Cutscene()
	cam:fade(false, 0.5);
	
	Start_Battle();
end;



-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");
	
	-- hide units again
	Force_Visibility(Seleucid_Sunits, false);
	bm:out("Forcing Seleucid units to be hidden");
		
	--start rout manager
	bm:start_rout_manager(1);
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	-- create seleucid ai planner
	--bm:callback(
		--function()
			--SAI_Sel_All = script_ai_planner:new("SAI_Sel_All", Seleucid_Sunits);
			--SAI_Sel_All:set_debug_all();
			--SAI_Sel_All:move_to_position_of_sunit(SUnit_Egy_01);
			--SAI_Sel_All:attack_force(Egyptian_Sunits);
		--end,
		--1000
	--);
		
	-- startup advice
	bm:callback(function() bm:queue_advisor("Rom.HB.RA.001", 8000) end, 2000);
	
	-- objective
	bm:callback(function() set_objective("Rom.HB.RA.Objective_01") end, 5000);

	-- start elephant monitors
	Start_Elephant_Monitor_External(SUnit_Egy_08, SUnit_Sel_16, true);
	Start_Elephant_Monitor_External(SUnit_Egy_08, SUnit_Sel_17, true);
	
	bm:watch(
		function()
			--returns true if the commander of Army_Egy is dead
			return not Army_Egy_01:is_commander_alive()
		end,
		0,
		function()
			--"Ptolemy has been wounded and carried to his tent! His absense will be noticed by the men, commander!"
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.RA.006", 6000);
		end,
		"Allied_Commander_Watch"
	);
	
	if BOOL_Should_Release_To_AI then
		bm:out("\tReleasing all Seleucid units to AI");
		UC_Sel_01_All:release_control();
		return;
	end;
end;








BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
					
		if is_routing_or_dead(Alliance_Egy) then	
			bm:out("Player has lost, army is routing");
		
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.RA.005", 8000);
			fail_objective("Rom.HB.RA.Objective_01")
							
			bm:callback(function() bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
		
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.RA.004", 8000);
			complete_objective("Rom.HB.RA.Objective_01")
			
			--  achievement
			local difficulty = Army_Egy_01:army_handicap();
	
			if difficulty <= 0 then			-- difficulty is "normal" or harder
				bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_9");
			end;
			
			bm:callback(function() bm:end_battle() end, 12000);
		end;
	end;
end;



Elephant_Danger_Radius = 75;		-- in m
Elephant_Danger_Countdown = 30000; 	-- in ms

function Start_Elephant_Monitor_External(allied_sunit, enemy_sunit, is_starting)
	
	if is_starting then
		bm:out("Starting Elephant monitor on " .. allied_sunit.name .. " and " .. enemy_sunit.name);
		
		bm:watch(
			function() 
				return is_routing_or_dead(allied_sunit.unit) 
			end,
			0,
			function()
				-- the allied elephant is routing, shut the system down
				bm:out(allied_sunit.name .. " is routing, shutting down monitor");
				bm:remove_process(allied_sunit.name .. "_Danger_Monitor_" .. enemy_sunit.name);
				bm:remove_process(allied_sunit.name .. "_Rout_Monitor_" .. enemy_sunit.name);
			end,
			allied_sunit.name .. "_Rout_Monitor_" .. enemy_sunit.name
		);
		
	else
		bm:out("\t" .. allied_sunit.name .. " has passed out of danger radius (" .. Elephant_Danger_Radius .. "m) of " .. enemy_sunit.name);
	end;
	
	bm:watch(
		function()
			-- check if the Seleucid elephants are dead or routing
			return is_routing_or_dead(enemy_sunit.unit)
		end,
		0,
		function()
			-- if so, stop watching them
			bm:out(enemy_sunit.name .. " is routing or dead, shutting down monitor");
			bm:remove_process(allied_sunit.name .. "_Danger_Monitor_" .. enemy_sunit.name);
			bm:remove_process(allied_sunit.name .. "_Rout_Monitor_" .. enemy_sunit.name);
		end,
		allied_sunit.name .. "_Rout_Monitor_" .. enemy_sunit.name
	);

	bm:remove_process(allied_sunit.name .. "_Danger_Monitor_" .. enemy_sunit.name);

	bm:watch(
		function() 
			local dist = allied_sunit.unit:position():distance_xz(enemy_sunit.unit:position());
			-- bm:out("Distance from " .. allied_sunit.name .. " to " .. enemy_sunit.name .. " is " .. tostring(dist));
			return dist < Elephant_Danger_Radius
		end,
		0,
		function()
			Start_Elephant_Monitor_Internal(allied_sunit, enemy_sunit)
		end,
		allied_sunit.name .. "_Danger_Monitor_" .. enemy_sunit.name
	);
end;


function Start_Elephant_Monitor_Internal(allied_sunit, enemy_sunit)
	Warn_Of_Elephant_Proximity(allied_sunit);
	
	bm:out("\t" .. allied_sunit.name .. " has passed within danger radius (" .. Elephant_Danger_Radius .. "m) of " .. enemy_sunit.name .. " !");
	
	bm:watch(
		function() 
			local dist = allied_sunit.unit:position():distance_xz(enemy_sunit.unit:position());
			-- bm:out("Distance from " .. allied_sunit.name .. " to " .. enemy_sunit.name .. " is " .. tostring(dist));
			return dist >= Elephant_Danger_Radius
		end,
		0,
		function()
			Start_Elephant_Monitor_External(allied_sunit, enemy_sunit)
		end,
		allied_sunit.name .. "_Danger_Monitor_" .. enemy_sunit.name
	);
	
	bm:callback(function() Rout_Elephant(allied_sunit) end, Elephant_Danger_Countdown, allied_sunit.name .. "_Danger_Monitor_" .. enemy_sunit.name);
end;



BOOL_Dont_Warn_Of_Elephant_Proximity = false;
Elephant_Proximity_Warning_Cooldown = 30000;

function Warn_Of_Elephant_Proximity(sunit)
	if not BOOL_Dont_Warn_Of_Elephant_Proximity and not is_routing_or_dead(sunit) then
		bm:queue_advisor("Rom.HB.RA.002", 8000);
		
		BOOL_Dont_Warn_Of_Elephant_Proximity = true;
		
		bm:callback(function() BOOL_Dont_Warn_Of_Elephant_Proximity = false end, Elephant_Proximity_Warning_Cooldown, "Elephant_Proximity_Warning");
	end;
end;



BOOL_Elephant_Rout_Message_Delivered = false;

function Rout_Elephant(sunit)
	if not BOOL_Elephant_Rout_Message_Delivered and not is_routing_or_dead(sunit) then
		sunit.uc:morale_behavior_rout();
		
		bm:out("Routing elephant " .. sunit.name .. " !!!");
		
		BOOL_Elephant_Rout_Message_Delivered = true;
		
		bm:stop_advisor_queue();
		bm:queue_advisor("Rom.HB.RA.003", 8000);
	end;
end;






----------------------------------------------
--
--	FORCE VISIBILITY
--
----------------------------------------------

function Force_Visibility(sunits, value)

	for i = 1, #sunits do
		local current_sunit = sunits[i];
		
		current_sunit.uc:set_always_visible_to_all(value)
	end;
	
end;





