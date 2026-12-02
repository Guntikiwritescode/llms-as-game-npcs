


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



-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");
			
	--start rout manager
	bm:start_rout_manager(1);
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	-- startup advice
	bm:callback(
		function()
			bm:queue_advisor("Rom.HB.SC.001", 10000);
		end,
		2000
	);
	
	-- watch player's general
	bm:watch(function() return not Army_Rom_01:is_commander_alive() end, 0, function() bm:queue_advisor("Rom.HB.SC.007", 10000) end, "Allied_Commander_Watch");
	
	-- trigger ambush
	bm:watch(function() return Should_Carthage_Release_Ambush() end, 0, function() Release_Carthage_Ambush() end, "Carthage_Ambush");
	
	UC_Car_01_All:release_control();
end;





function Should_Carthage_Release_Ambush()
	return Area_Ambush_Trigger:is_in_area(Army_Rom_01, true);
end;


function Release_Carthage_Ambush()
	bm:out("Releasing Carthaginian extra units");
	
	UC_Car_02_All:set_invisible_to_all(false);
	UC_Car_02_All:change_enabled(true);
	
	SAI_Car_Ambush = script_ai_planner:new("SAI_Car_Ambush", SUnits_Car_Ambush);
	
	-- SAI_RomAI:patrol(Rom_Waypoints, Egy_Land_SUnits);
	SAI_Car_Ambush:attack_unit(get_closest_unit(Alliance_Rom, v(-220, 300), true));
	
	-- advice
	bm:callback(
		function()
			bm:queue_advisor("Rom.HB.SC.006", 10000);
		end,
		10000,
		"Carthage_Ambush"
	);
end;











BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
		
		bm:remove_process("Allied_Commander_Watch");
		bm:remove_process("Carthage_Ambush");
					
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
			
			bm:queue_advisor("Rom.HB.SC.008", 10000);
							
			bm:callback(function() bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
			
			bm:queue_advisor("Rom.HB.SC.009", 10000);
			
			bm:callback(function() bm:end_battle() end, 10000);
		end;
	end;
end;
