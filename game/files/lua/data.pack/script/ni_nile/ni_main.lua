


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
	
	--
	-- SCRIPTED BEHAVIOUR
	--	
	
	--Release_SUnits_To_AI(Egy_Main_SUnits);
	--Release_SUnits_To_AI(Egy_Naval_SUnits);
	
	Set_West_Ambush();
	Set_East_Ambush();
	--Set_Chariot_Ambush();
	Set_Elephant_Ambush();
	--Start_Naval_Patrol();
	Start_Egy_Artillery_Group(Egy_Artillery_SUnits); 
	--Start_Egy_Main_Defence() 
	--Start_Egy_Secondary_Defence() 
	Start_Roman_Attack();
	Start_Roman_Land_Army_Release_Listener();
		
	-- wait a while before summoning Egyptian reinforcements
	bm:callback(function() Summon_Egyptian_Reinforcements() end, 800000);
	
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
	bm:watch(
		function()
			return distance_between_forces(Rom_SUnitsAI, Egy_West_Ambush_SUnits, true) < 200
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
	
	bm:remove_process("West_Ambush");
	
	SAI_Egy_West_Ambushers = script_ai_planner:new("SAI_Egy_Ambushers", Egy_West_Ambush_SUnits);
	SAI_Egy_West_Ambushers:set_debug();
	local unit_to_attack = get_closest_unit(Rom_SUnits, Egy_West_Ambush_SUnits[1].unit:position(), true);
	bm:out("\tattacking unit at " .. v_to_s(unit_to_attack:position()));
	SAI_Egy_West_Ambushers:attack_unit(unit_to_attack);
	
	--Release_SUnits_To_AI(Egy_Main_SUnits);
end;


----------------------------------------------
--
--	Roman Attack
--
----------------------------------------------

function Start_Roman_Attack()
	bm:out ("Start_Roman_Attack() called");

	-- hide unit cards
	for i = 1, #Rom_SUnitsAI do
		Rom_SUnitsAI[i].uc:hide_unit_card();
		Rom_SUnitsAI[i].uc:release_control();
	end;
	
	SAI_RomAI = script_ai_planner:new("SAI_RomAI", Rom_SUnitsAI);
	SAI_RomAI:set_debug();
	-- SAI_RomAI:patrol(Rom_Waypoints, Egy_Land_SUnits);
	SAI_RomAI:attack_unit(SUnit_Egy_01.unit);
end;


function Start_Roman_Land_Army_Release_Listener()
	bm:register_esc_key_callback("Rom_Army_Release_Listener", function() Release_Roman_Land_Army_To_Player() end);
end;


function Release_Roman_Land_Army_To_Player()
      bm:out("Release_Roman_Land_Army_To_Player() called");
      
      bm:unregister_esc_key_callback("Rom_Army_Release_Listener");
      
      SAI_RomAI:remove_sunits(Rom_SUnitsAI);
      
      -- update this units card if it's not routing
      for i = 1, #Rom_SUnitsAI do
            local current_sunit = Rom_SUnitsAI[i];
            if not is_routing_or_dead(current_sunit) then
                  current_sunit.uc:update_card_existance_on_HUD();
                  current_sunit.uc:release_control();
            end;
      end;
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
	
	bm:watch(
		function()
			return distance_between_forces(Rom_SUnitsAI, Egy_East_Ambush_SUnits, true) < 200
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
			return distance_between_forces(Rom_SUnitsAI, Egy_Elephant_Ambush_SUnits, true) < 500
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
	
	for i = 1, #art_sunits do
		local current_sunit = art_sunits[i];

		-- set it to fire-at-will and take control of it so the AI doesn't move it
		--current_sunit.uc:change_behaviour_active("fire_at_will", true);
		--current_sunit.uc:change_shot_type("artillery_flammable"); 
		current_sunit.uc:take_control(); 
	
	--Release_SUnits_To_AI(Egy_Main_SUnits);
	end;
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
		current_sunit.uc:change_shot_type("artillery_flammable"); 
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

