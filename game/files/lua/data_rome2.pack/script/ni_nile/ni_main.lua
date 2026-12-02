


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	MAIN BATTLE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------



-- called at start of deployment phase
function Deployment_Phase()
	bm:out("Battle is in deployment phase");
end;



-- end of deployment phase i.e. battle start
function End_Deployment_Phase()
		
	-- launch cutscene, or straight into battle without it
	Play_Cutscene_Intro();
	-- Start_Battle_No_Cutscene();
end;


function Start_Battle_No_Cutscene()
	cam:fade(false, 0.5);
	
	Start_Battle();
end;


----------------------------------------------
--
--	START BATTLE
--
----------------------------------------------


-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");
	
	-- startup advice
	bm:callback(function() bm:queue_advisor("Rom.HB.NI.001", 10000) end, 2000);
	
	-- startup objective
	bm:callback(function() set_objective("Rom.HB.NI.Objective_01") end, 5000);
			
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	-- start rout manager
	bm:start_rout_manager(1);
	
	-- Egyptian Army
	UC_Egy_01_All:release_control();
	
	-- Egyptian Navy
	UC_Egy_02_All:release_control();
	
	-- rout Egyptian Navy if the land army routs
	bm:watch(
		function() return is_routing_or_dead(Egy_Land_SUnits) end,
		0,
		function()
			for i = 1, #Egy_Naval_SUnits do
				Egy_Naval_SUnits[i].uc:morale_behavior_rout();
			end
		end,
		"Egy_Navy_Behaviour"
	);
end;



----------------------------------------------
--
--	END OF BATTLE
--
----------------------------------------------


BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
		
		bm:remove_process("Egy_Navy_Behaviour");
							
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
			
			fail_objective("Rom.HB.NI.Objective_01");
			
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.NI.006", 10000);
							
			bm:callback(function() bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
			
			complete_objective("Rom.HB.NI.Objective_01");
			
			--  achievement
			local difficulty = Army_Rom_01:army_handicap();
	
			if difficulty <= 0 then			-- difficulty is "normal" or harder
				bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_7");
			end;
			
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.NI.005", 15000);
			
			bm:callback(function() bm:end_battle() end, 15000);
		end;
	end;
end;



