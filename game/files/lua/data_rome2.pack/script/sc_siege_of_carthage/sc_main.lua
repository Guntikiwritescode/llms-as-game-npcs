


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
	
	-- move the Roman units that should have been given siege towers to the siege tower positions which should stop them pivoting around whilst sorting themselves out
	SUnit_Rom_15.uc:goto_location_angle_width(v(-240, -297), 0, 10);
	SUnit_Rom_37.uc:goto_location_angle_width(v(-730, -530), 0, 10);
	
	-- position Carthaginian units on walls
	SUnit_Car_31.uc:occupy_zone(v(-381, -157));
	SUnit_Car_32.uc:occupy_zone(v(-552, -324));
	SUnit_Car_33.uc:occupy_zone(v(-605, -325));
	SUnit_Car_34.uc:occupy_zone(v(-660, -328));
	SUnit_Car_35.uc:occupy_zone(v(-190, -145));
	SUnit_Car_36.uc:occupy_zone(v(-290, -145));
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
	
	-- teleport some units back that were moved in the intro cutscene
	SUnit_Car_04:teleport_to_cached_location();
	SUnit_Car_05:teleport_to_cached_location();
	SUnit_Car_25:teleport_to_cached_location();
	SUnit_Car_26:teleport_to_cached_location();
	SUnit_Car_27:teleport_to_cached_location();
	SUnit_Car_28:teleport_to_cached_location();
	
	-- boost starting ammo
	Boost_Ammo(Roman_Ranged_SUnits, 3);	
	Boost_Ammo(SUnits_Carthage_Ranged, 3);	
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	-- startup advice
	bm:callback(
		function()
			bm:queue_advisor("Rom.HB.SC.001", 10000);
		end,
		2000
	);
	
	-- objective
	bm:callback(function() set_objective("Rom.HB.SC.Objective_01") end, 5000);
	
	-- watch player's general
	bm:watch(function() return not Army_Rom_01:is_commander_alive() end, 0, function() bm:queue_advisor("Rom.HB.SC.007", 10000) end, "Allied_Commander_Watch");
	
	-- trigger ambush
	bm:watch(function() return Should_Carthage_Release_Ambush() end, 0, function() Release_Carthage_Ambush() end, "Carthage_Ambush");
	
	UC_Car_01_All:release_control();
end;


function Boost_Ammo(sunits, modifier)
	for i = 1, #sunits do
		local current_sunit = sunits[i];
		refill_ammo(current_sunit.unit, modifier);
	end;
end;




function Are_Ambush_Units_Visible()
	for i = 1, #SUnits_Car_Ambush do
		local current_sunit = SUnits_Car_Ambush[i];
		if current_sunit.unit:is_visible_to_alliance(Alliance_Rom) then
			return true;
		end;
	end;

	return false;
end;


function Should_Carthage_Release_Ambush()
	if Area_Ambush_Trigger:is_in_area(Army_Rom_01, true) then
		bm:out("Army_Rom_01 is in Area_Ambush_Trigger");
		return true;
	-- elseif Are_Ambush_Units_Visible() then
	--	bm:out("Ambushing units are visible to the Romans");
	--	return true;
	elseif num_units_routing(SUnits_Carthage) > 20 then
		bm:out("More than 20 Carthaginian units are routing");
		return true;
	end;
	
	return false;
end;


function Release_Carthage_Ambush()
	bm:out("Releasing Carthaginian extra units");
	
	UC_Car_02_All:set_invisible_to_all(false);
	UC_Car_02_All:change_enabled(true);
	
	SAI_Car_Ambush = script_ai_planner:new("SAI_Car_Ambush", SUnits_Car_Ambush);
	
	-- SAI_RomAI:patrol(Rom_Waypoints, Egy_Land_SUnits);
	SAI_Car_Ambush:attack_force(Roman_SUnits_All);
	
	-- advice
	bm:callback(
		function()
			bm:queue_advisor("Rom.HB.SC.006", 10000);
		end,
		20000,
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
			fail_objective("Rom.HB.SC.Objective_01");
							
			bm:callback(function() bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
			
			bm:queue_advisor("Rom.HB.SC.009", 10000);
			complete_objective("Rom.HB.SC.Objective_01");
			
			--  achievement
			local difficulty = Army_Rom_01:army_handicap();
	
			if difficulty <= 0 then			-- difficulty is "normal" or harder
				bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_6");
			end;
			
			bm:callback(function() bm:end_battle() end, 10000);
		end;
	end;
end;
