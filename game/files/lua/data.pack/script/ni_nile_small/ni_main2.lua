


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


BOOL_Should_Release_To_AI = false;

-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");
	
	-- startup advice
	bm:callback(function() bm:queue_advisor("Rom.HB.NI.001", 8000) end, 2000);
	
	-- startup objective
	bm:callback(function() set_objective("Rom.HB.NI.Objective_01") end, 4000);
			
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	-- start rout manager
	bm:start_rout_manager(1);
		
	-- should we just release to AI and not do anything scripted
	if BOOL_Should_Release_To_AI then
		bm:out("\tReleasing all Egyptian units to AI");
		UC_Egy_01_All:release_control();
		return;
	end;
		
	bm:watch(
		function()
			return is_routing_or_dead(Egy_Land_SUnits)
		end,
		0,
		function()
			bm:out("Egyptian army is routing -> routing Egyptian navy!");
			for i = 1, #Egy_Naval_SUnits do
				Egy_Naval_SUnits[i].uc:morale_behavior_rout();
			end;
		end,
		"Army_Rout_Watch"
	);

	
	Watch_Rolling_Ball_Deployable(Sunit_Egy_S3, v(-125, -285), Rome_Land_SUnits, Area_Deployable_03);
	Watch_Rolling_Ball_Deployable(Sunit_Egy_S1, v(-60, -275), Rome_Land_SUnits, Area_Deployable_01);
	Watch_Rolling_Ball_Deployable(Sunit_Egy_S2, v(00, -275), Rome_Land_SUnits, Area_Deployable_02);
	Watch_Rolling_Ball_Deployable(Sunit_Egy_S4, v(70, -275), Rome_Land_SUnits, Area_Deployable_04);	
	--
	-- SCRIPTED BEHAVIOUR
	--	
	
	--Release_SUnits_To_AI(Egy_Main_SUnits);
	--Release_SUnits_To_AI(Egy_Naval_SUnits);
	
	Set_West_Ambush();
	Set_East_Ambush();
	--Set_Chariot_Ambush();
	--Set_Elephant_Ambush();
	--Start_Naval_Patrol();
	Start_Egy_Artillery_Group(Egy_Artillery_SUnits); 
	--Start_Egy_Main_Defence() 
	--Start_Egy_Secondary_Defence() 
	--Start_Roman_Attack();

	-- wait a while before summoning Egyptian reinforcements
	bm:callback(function() Summon_Egyptian_Reinforcements() end, 540000);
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
		bm:remove_process("Army_Rout_Watch")		
		bm:remove_process("Egy_General_Watch");
		bm:remove_process("Rom_General_Watch");
		bm:remove_process("Egy_Elephant_Attack");
		bm:remove_process("Egy_Cavalry_Attack");
					
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
			
			fail_objective("Rom.HB.NI.Objective_01");
			
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.NI.006", 8000);
							
			bm:callback(function() bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
			
			complete_objective("Rom.HB.NI.Objective_01");
			
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.NI.005", 12000);
			
			bm:callback(function() bm:end_battle() end, 12000);
		end;
	end;
end;

--[[

]]







----------------------------------------------
--
--	WEST AMBUSH
--
----------------------------------------------

function Set_West_Ambush()
bm:out("Set_West_Ambush() called!");
	bm:watch(
		function()
			return distance_between_forces(Rome_Land_SUnits, Egy_West_Ambush_SUnits, true) < 200
		end,
		0,
		function()
			Trigger_West_Ambush()
		end,
		"West_Ambush"
	);
end;



function Trigger_West_Ambush()
	bm:out("Trigger_West_Ambush() called!");
                
	for i = 1, #Egy_West_Ambush_SUnits do
		current_sunit = Egy_West_Ambush_SUnits[i];
		
		Set_Unit_Attacking_Closest(current_sunit, Alliance_Rom, 15000 + (i * 3000));
	end;
end;

----------------------------------------------
--
--	Roman Attack
--
----------------------------------------------

function Start_Roman_Attack()
	bm:out ("Start_Roman_Attack() called");

	SAI_RomAI = script_ai_planner:new("SAI_RomAI", Rom_SUnitsAI);
	SAI_RomAI:set_debug();
	-- SAI_RomAI:patrol(Rom_Waypoints, Egy_Land_SUnits);
	SAI_RomAI:attack_unit(SUnit_Egy_01.unit);
end;



----------------------------------------------
--
--	Egyptian reinforcements
--
----------------------------------------------


function Summon_Egyptian_Reinforcements()
	bm:out("Summoning Egyptian Reinforcements");
	
	for i = 1, #Egy_Reinforcements_SUnits do
		local current_sunit = Egy_Reinforcements_SUnits[i];
		
		current_sunit.unit:deploy_reinforcement(true);
		current_sunit.uc:release_control();
	end;
	
	bm:out("\t" .. tostring(#Egy_Reinforcements_SUnits) .. " deployed");
end;



----------------------------------------------
--
--	EAST AMBUSH
--
----------------------------------------------

function Set_East_Ambush()
bm:out("Set_East_Ambush() called!");
	bm:watch(
		function()
			return distance_between_forces(Rome_Land_SUnits, Egy_East_Ambush_SUnits, true) < 225
		end,
		0,
		function()
			Trigger_East_Ambush()
		end,
		"East_Ambush"
	);
end;

function Trigger_East_Ambush()
	bm:out("Trigger_East_Ambush() called!");
	
	bm:remove_process("East_Ambush");
	
	SAI_Egy_East_Ambushers = script_ai_planner:new("SAI_Egy_Ambushers", Egy_East_Ambush_SUnits);
	SAI_Egy_East_Ambushers:set_debug();
	local unit_to_attack = get_closest_unit(Rom_SUnits, Egy_East_Ambush_SUnits[1].unit:position(), true);
	bm:out("\tattacking unit at " .. v_to_s(unit_to_attack:position()));
	SAI_Egy_East_Ambushers:attack_unit(unit_to_attack);
	
	--Release_SUnits_To_AI(Egy_Main_SUnits);
end;
function Trigger_East_Ambush()
	bm:out("Trigger_East_Ambush() called!");
                
	for i = 1, #Egy_East_Ambush_SUnits do
		current_sunit = Egy_East_Ambush_SUnits[i];
		
		Set_Unit_Attacking_Closest(current_sunit, Alliance_Rom, 15000 + (i * 3000));
	end;
end;








----------------------------------------------
--
--	CHARIOT AMBUSH
--
----------------------------------------------

function Set_Chariot_Ambush()
	
	bm:watch(
		function()
			return distance_between_forces(Rom_SUnits, Egy_Chariot_Ambush_SUnits, true) < 500
		end,
		0,
		function()
			Trigger_Chariot_Ambush()
		end,
		"Chariot_Ambush"
	);
end;
function Trigger_Chariot_Ambush()
	bm:out("Trigger_Chariot_Ambush() called!");
	
	bm:remove_process("Chariot_Ambush");
	
	SAI_Egy_Chariot_Ambushers = script_ai_planner:new("SAI_Egy_Ambushers", Egy_Chariot_Ambush_SUnits);
	SAI_Egy_Chariot_Ambushers:set_debug();
	local unit_to_attack = get_closest_unit(Rom_SUnits, Egy_Chariot_Ambush_SUnits[1].unit:position(), true);
	bm:out("\tattacking unit at " .. v_to_s(unit_to_attack:position()));
	SAI_Egy_Chariot_Ambushers:attack_unit(unit_to_attack);
	
	--Release_SUnits_To_AI(Egy_Main_SUnits);
end;








----------------------------------------------
--
--	ELEPHANT AMBUSH
--
----------------------------------------------

function Set_Elephant_Ambush()
	
	bm:watch(
		function()
			return distance_between_forces(Rom_SUnits, Egy_Elephant_Ambush_SUnits, true) < 350
		end,
		0,
		function()
			Trigger_Elephant_Ambush()
		end,
		"Elephant_Ambush"
	);
end;
function Trigger_Elephant_Ambush()
	bm:out("Trigger_Elephant_Ambush() called!");
	
	bm:remove_process("Elephant_Ambush");
	
	SAI_Egy_Elephant_Ambushers = script_ai_planner:new("SAI_Egy_Ambushers", Egy_Elephant_Ambush_SUnits);
	SAI_Egy_Elephant_Ambushers:set_debug();
	local unit_to_attack = get_closest_unit(Rom_SUnits, Egy_Elephant_Ambush_SUnits[1].unit:position(), true);
	bm:out("\tattacking unit at " .. v_to_s(unit_to_attack:position()));
	SAI_Egy_Elephant_Ambushers:attack_unit(unit_to_attack);
	
	--Release_SUnits_To_AI(Egy_Main_SUnits);
end;










----------------------------------------------
--
--	NAVAL ACTION
--
----------------------------------------------

--Naval_Waypoint_List = {
	--v(700, 500),
--	v(700, 200),
--	v(700, -200),
	--v(700, -800)
--};


function Start_Naval_Patrol()
	bm:out("Start_Naval_Patrol() called");
	
	SAI_Egy_Navy = script_ai_planner:new("SAI_Egy_Navy", Egy_Naval_SUnits);
	SAI_Egy_Navy:set_debug();
	SAI_Egy_Navy:defend_position(v(560, 260), 300);

end;

----------------------------------------------
--
--	Artillery 
--
----------------------------------------------

function Start_Egy_Artillery_Group(art_sunits)
	if not is_table(art_sunits) then
		script_error("Start_Egy_Artillery_Group() called but supplied parameter is not a table!");
		return false;
	end;
	
	-- do nothing if this artillery group contains no units
	if #art_sunits == 0 then
		bm:out("Start_Egy_Artillery_Group() called but supplied group contains no units");
		return;
	end;

	-- stash a unique name for this group based on the first unit in it
	local art_group_name = art_sunits[1].name .. "_Art_Group";

	bm:out("Start_Egy_Artillery_Group() called, name is " .. art_group_name);

	-- -- for each scriptunit 

	for i = 1, #art_sunits do
		local current_sunit = art_sunits[i];

		-- set it to fire-at-will and take control of it so the AI doesn't move it
		current_sunit.uc:change_behaviour_active("fire_at_will", true);
		current_sunit.uc:take_control(); 
	end;
	
	--bm:out("\tnow acting on " .. #art_sunits .. " units");

	-- when the enemy approaches any of these units, release them all to the AI
	--bm:watch(
	--	function()
	--		return distance_between_forces(art_sunits, Rom_SUnits, true) < 100
	--	end,
	--	0,
	--	function()
	--		Release_Egy_Artillery_Group(art_group_name, art_sunits);
	--	end,
	--	art_group_name
	--);
end;


function Release_Egy_Artillery_Group(art_group_name, art_sunits)
	bm:out("Releasing artillery group " .. art_group_name .. " to AI, it has been approached");
	
	bm:remove_process(art_group_name);
	
	-- release the artillery group to the AI
	for i = 1, #art_sunits do
		art_sunits[i].uc:release_control();
	end;
end;










----------------------------------------------
--
--	MAIN DEFENCE
--
----------------------------------------------

function Start_Egy_Main_Defence()
	SAI_Egy_Main_Defence = script_ai_planner:new("SAI_Egy_Main_Defence", Egy_Main_Defence_SUnits);
	SAI_Egy_Main_Defence:set_debug();

	SAI_Egy_Main_Defence:defend_position(v(-15, -80), 150);
end;


function Start_Egy_Secondary_Defence()
	SAI_Egy_Secondary_Defence = script_ai_planner:new("SAI_Egy_Secondary_Defence", Egy_Secondary_Defence_SUnits);
	SAI_Egy_Secondary_Defence:set_debug();

	SAI_Egy_Secondary_Defence:defend_position(v(-750, 90), 150);
end;












----------------------------------------------
--
--	TRIGGERING DEPLOYABLES
--
----------------------------------------------


function Watch_Rolling_Ball_Deployable(sunit, deployable, enemy_sunits, area)
	-- watch for the enemy entering the trigger area
	bm:watch(
		function()
			return area:is_in_area(enemy_sunits, true);
		end,
		0,
		function()
			Trigger_Rolling_Ball_Deployable(sunit, deployable, enemy_sunits, area)
		end,
		sunit.name .. "_Rolling_Ball_Deployable"
	);
	
	-- watch for this unit routing and cancel all this behaviour if so
	bm:watch(
		function()
			return is_routing_or_dead(sunit.unit);
		end,
		0,
		function()
			bm:remove_process(sunit.name .. "_Rolling_Ball_Deployable");
		end,
		sunit.name .. "_Rolling_Ball_Deployable_Rout_Watch"
	);
end;


function Trigger_Rolling_Ball_Deployable(sunit, deployable, enemy_sunits, area)
	bm:out(sunit.name .. " is setting off its rolling ball");

	-- send the unit to set off the deployable
	sunit.uc:interact_with_deployable(deployable, true, true);
	
	-- watch for the unit arriving at the deployable. Wait a while and hope that it's done it by then
	bm:watch(
		function()
			return sunit.unit:position():distance_xz(deployable) < 10
		end,
		15000,
		function() Trigger_Rolling_Ball_Deployable_Post_Attack(sunit, deployable, enemy_sunits, area) end,
		sunit.name .. "_Rolling_Ball_Deployable"
	);
end;


function Trigger_Rolling_Ball_Deployable_Post_Attack(sunit, deployable, enemy_sunits, area)
	bm:out(sunit.name .. " is attacking closest unit after setting off its rolling ball");

	local attack_cmd = function() sunit.uc:attack_unit(get_closest_unit(enemy_sunits, sunit.unit:position(), true), true, true) end;
		
	attack_cmd();
	bm:repeat_callback(function() attack_cmd() end, 15000, sunit.name .. "_Rolling_Ball_Deployable");
end;