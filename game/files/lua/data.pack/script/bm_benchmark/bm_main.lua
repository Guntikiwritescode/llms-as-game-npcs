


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
	-- Play_Cutscene_Intro();
	Start_Battle_No_Cutscene();
end;


function Start_Battle_No_Cutscene()
	cam:fade(false, 0.5);
	
	Start_Battle();
end;



-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");

	-- cindy scene
	bm:cindy_playback("Script\\BM_Benchmark\\Benchmark_Battle.CindySceneManager", true)
	
	--start rout manager
	bm:start_rout_manager(1);
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	-- set up Roman defence
	for i = 1, #Rom_Sunits do
		AI_Rom:add_units(Rom_Sunits[i].unit);
	end;
	
	-- Romans defend the current position of their general
	AI_Rom:defend_position(SUnit_Rom_Cav_01.unit:position(), 200);
	
	-- set up Roman defence
	for i = 1, #Ger_Sunits do
		AI_Ger:add_units(Ger_Sunits[i].unit);
	end;
	
	-- Germans attack Roman general
	AI_Ger:attack_unit(SUnit_Rom_Cav_01.unit);
end;








BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
					
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
							
			bm:callback(function() bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
			
			bm:callback(function() bm:end_battle() end, 10000);
		end;
	end;
end;
