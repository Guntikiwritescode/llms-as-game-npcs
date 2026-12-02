


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	SIEGE BATTLE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

function Clean_Up_Skipped_Village_Attack()
	Add_Village_Units_To_Players_Army();
	
	-- disappear initial Roman village units
	for i = 1, #Allied_Village_Sunits do
		Disappear_Units(Allied_Village_Sunits[i]);
	end;
end;


function Init_Siege_Position_Attack()
	Clean_Up_Skipped_Village_Attack();
	
	Teleport_Village_Romans_To_Siege_Position_Attack();
	
	-- Samnite artillery
	Start_Samnite_Artillery_Firing();
	
	-- Samnite army invincible
	Set_Max_Casualties(Samnite_City_Sunits, 0.8);
		
	bm:callback(function() Play_Siege_Attack_Intro_Cutscene() end, 200);
end;


siege_position_timeout = 600000;

POS_Siege_Position_Forest_Approach_A = v(-270, -112);
POS_Siege_Position_Forest_Approach_B = v(-230, 225);

function Start_Siege_Position_Attack()
	bm:out("Start_Siege_Position_Attack() called");
	
	-- prevent players units from dying
	for i = 1, #Player_Sunits do
		local current_sunit = Player_Sunits[i]
		current_sunit.uc:morale_behavior_fearless();
		unit_max_casualties(current_sunit, 0.75, true);
	end;
	
	-- Roman army can't take colossal casualties
	Set_Max_Casualties(Roman_City_Sunits, 0.6);
	
	-- start Roman town response
	bm:callback(function() Start_Roman_Town_Defence_At_Bridge() end, 5000);
	
	-- start Samnite defence at siege position
	Start_Samnite_Siege_Position_Defence();
	
	-- startup infotext
	add_infotext("Rom.Pro.Capua.Info.100", "Rom.Pro.Capua.Info.101", "Rom.Pro.Capua.Info.102");
		
	-- watch for player moving and add more infotext
	for i = 1, #Player_Sunits do
		local current_sunit = Player_Sunits[i];
		cache_position(current_sunit);
		
		bm:watch(
			function() 
				return has_moved(current_sunit) 
			end, 
			2000, 
			function()
				bm:remove_process("Player_Starts_Moving_Towards_Siege_Position_Attack");
				add_infotext("Rom.Pro.Capua.Info.103", "Rom.Pro.Capua.Info.104");
			end,
			"Player_Starts_Moving_Towards_Siege_Position_Attack"
		);
	end;
	
	-- objective
	objectives:InterfaceFunction("set_objective", "Rom.Pro.Capua.Objective_06");
	
	-- watch for player crossing into forest
	bm:watch(
		function() return has_crossed_line(Player_Sunits, POS_Siege_Position_Forest_Approach_A, POS_Siege_Position_Forest_Approach_B, true) end, 
		0, 
		function() Player_Crosses_SP_First_Forest_Tripwire() end,
		"Siege_Position_Attack"
	);
	
	-- if all the units guarding the siege engines have routed and at least one of the siege engines also, rout the rest
	bm:watch(
		function() 
			return num_units_routing(Samnite_Siege_Position_Sunits) == #Samnite_Siege_Position_Sunits
				and num_units_routing(Samnite_Siege_Position_Engines) > 0
		end, 
		0, 
		function() 
			for i = 1, #Samnite_Siege_Position_Engines do
				Samnite_Siege_Position_Engines[i].uc:morale_behavior_rout();
			end;
		end, 
		"Siege_Position_Attack"
	);
	
	-- watch for siege-position units routing (player victory)
	bm:watch(
		function() 
			return num_units_routing(Samnite_Siege_Position_Engines) == #Samnite_Siege_Position_Engines 
		end, 
		0, 
		function() 
			Set_Up_Siege_Position_Captured() 
		end, 
		"Siege_Position_Attack"
	);
	
	-- watch for player wandering off or taking too long (player defeat)
	bm:watch(function() return Should_Player_Lose_Siege_Position() end, 0, function() Set_Up_Siege_Position_Failure() end, "Siege_Position_Failure_Watch");
	
	bm:callback(
		function()
			bm:out("Player has exceeded Siege Position timeout of " .. tostring(siege_position_timeout) .. "ms!"); 
			BOOL_Player_Taken_Too_Long_Siege_Position = true 
		end, 
		siege_position_timeout, 
		"Siege_Position_Failure_Watch"
	);
end;


function Should_Player_Lose_Siege_Position()
	if BOOL_Player_Taken_Too_Long_Siege_Position then
		return true;
	end;

	for i = 1, #Player_Sunits do
		local current_sunit = Player_Sunits[i];
			
		if not Area_SP_Attack:is_in_area(current_sunit.unit) and not is_routing_or_dead(current_sunit.unit) then
			bm:out("Found " .. current_sunit.name .. " outside Area_SP_Attack at " .. v_to_s(current_sunit.unit:position()) .. ", player will lose soon!");
		
			return true;
		end;
	end;
end;





function Siege_Position_Engines_Routing()
	for i = 1, #Samnite_Siege_Position_Engines do
		if not is_routing_or_dead(Samnite_Siege_Position_Engines[i]) then
			return false;
		end;
	end;
	
	return true;
end;



function Start_Roman_Town_Defence_At_Bridge()
	bm:out("Start_Roman_Town_Defence_At_Bridge() called");
	
	-- melee bridge defenders
	SUnit_Rom_T_02.PM_Defence_Bridge_01:start();
	SUnit_Rom_T_05.PM_Defence_Bridge_01:start();
	SUnit_Rom_T_16.PM_Defence_Bridge_01:start();
	
	-- ranged bridge defenders
	SUnit_Rom_T_09.PM_Defence_Bridge_01:start();
	bm:callback(function() SUnit_Rom_T_10.PM_Defence_Bridge_01:start() end, 3000);
end;


POS_Siege_Position_Forest_Mid_A = v(-230, -112);
POS_Siege_Position_Forest_Mid_B = v(-190, 225);



function Issue_SP_Forest_Advice()
	bm:out("Issue_SP_Forest_Advice() called");
	
	-- This forest will cover our approach if we move with care! The terrain is to our advantage!
	bm:stop_advisor_queue();
	bm:queue_advisor("Rom.Pro.Capua.SI.102", 6000);
	
	-- infotext
	add_infotext(2, "Rom.Pro.Capua.Info.105", "Rom.Pro.Capua.Info.106", "Rom.Pro.Capua.Info.107", "Rom.Pro.Capua.Info.108", "Rom.Pro.Capua.Info.109");
end;


function Player_Crosses_SP_First_Forest_Tripwire()
	Issue_SP_Forest_Advice();

	-- watch for player approaching enemy units
	bm:watch(
		function() return Has_Player_Approached_SP_Defenders(160, 0.95) end,
		0,
		function() Player_Is_Approaching_SP_Defenders() end,
		"Siege_Position_Attack"
	);
end;




function Has_Player_Approached_SP_Defenders(distance, proportion)
	for i = 1, #Samnite_Siege_Position_Sunits do
		local current_sunit = Samnite_Siege_Position_Sunits[i];
		
		--if is_close_to_position(Player_Sunits, current_sunit.unit:position(), distance) or unit_proportion_alive(current_sunit.unit) < proportion then		-- need to reinstate this at some point
		if is_close_to_position(Player_Sunits, current_sunit.unit:position(), distance) then
			return true;
		end;
	end;
	
	return false;
end;


function Player_Is_Approaching_SP_Defenders()
	bm:out("Player_Is_Approaching_SP_Defenders() called");
	
	-- Our slingers can be placed upon the hill to rain fire upon the enemy below. Keep them out of the fray!
	bm:stop_advisor_queue();
	bm:queue_advisor("Rom.Pro.Capua.AD.100", 9000);
	
	-- infotext
	add_infotext(2, "Rom.Pro.Capua.Info.110", "Rom.Pro.Capua.Info.111", "Rom.Pro.Capua.Info.112", "Rom.Pro.Capua.Info.113");
		
	-- watch for player closing right up on Samnites
	bm:watch(
		function() return Has_Player_Approached_SP_Defenders(100, 0.7) end,
		0,
		function() Player_Is_Upon_SP_Defenders() end,
		"Siege_Position_Attack"
	);
end;



function Player_Is_Upon_SP_Defenders()
	bm:out("Player_Is_Upon_SP_Defenders() called");
	
	bm:stop_advisor_queue();
	bm:queue_advisor("Rom.Pro.Capua.SI.103", 6000);
	
	-- force the siege position defenders to attack
	bm:callback(function() AI_Sam_Siege_Pos_Defence:attack_unit(SUnit_Rom_01.unit) end, 3000);
end;








AI_Sam_Siege_Pos_Defence = Alliance_Sam:create_ai_unit_planner();

function Start_Samnite_Siege_Position_Defence()
	AI_Sam_Siege_Pos_Defence:add_units(SUnit_Sam_S_01.unit, SUnit_Sam_S_02.unit, SUnit_Sam_S_03.unit);
	
	AI_Sam_Siege_Pos_Defence:defend_position(v(60, 25), 75);
end












--
-- Samnite Advance on town
--

Count_Samnite_Units_At_River_South = 0;
Count_Samnite_Units_At_River_North = 0;


function Samnite_Unit_At_River_South()
	Count_Samnite_Units_At_River_South = Count_Samnite_Units_At_River_South + 1;
	
	--bm:out("Samnite_Unit_At_River_South() called");
	
	if Count_Samnite_Units_At_River_South >= #Samnite_City_Sunits_South then
		Start_Samnite_Town_Attack_Bridge_South();
	end;
end;


function Samnite_Unit_At_River_North()
	Count_Samnite_Units_At_River_North = Count_Samnite_Units_At_River_North + 1;
	
	--bm:out("Samnite_Unit_At_River_North() called");
	
	if Count_Samnite_Units_At_River_North >= #Samnite_City_Sunits_North then
		Start_Samnite_Town_Attack_Bridge_North();
	end;
end;






function Start_Samnite_Town_Attack_Bridge_South()
	bm:out("Starting Samnite Town Attack Bridge South");
	
	Start_Samnite_Town_Attack(Samnite_City_Sunits_South);
end;


function Start_Samnite_Town_Attack_Bridge_North()
	bm:out("Starting Samnite Town Attack Bridge North");
	
	Start_Samnite_Town_Attack(Samnite_City_Sunits_North);
end;






function Start_Samnite_Town_Attack(t)
	for i = 1, #t do
		local current_sunit = t[i];
		
		current_sunit.PM_Attack_Bridge_01 = patrol_manager:new(current_sunit.name .. "_Attack_Bridge_01", current_sunit, Alliance_Rom:armies(), 75);
		
		if current_sunit.WP_List_Attack_Bridge_01 then
			for i = 1, #current_sunit.WP_List_Attack_Bridge_01 do
				local current_wp = current_sunit.WP_List_Attack_Bridge_01[i];
			
				current_sunit.PM_Attack_Bridge_01:add_waypoint(current_wp.pos, current_wp.speed, current_wp.wait_time, current_wp.orient, current_wp.width);		
			end;
		else
			current_sunit.PM_Attack_Bridge_01:add_waypoint(current_sunit.Pos_Advance_01, true, -1, current_sunit.Orient_Advance_01, current_sunit.Width_Advance_01);
		end;

		current_sunit.PM_Attack_Bridge_01:set_intercept_time(45000);
		current_sunit.PM_Attack_Bridge_01:start();
	end;
end;













function Set_Up_Siege_Position_Captured()
	bm:out("Set_Up_Siege_Position_Captured() called");
	
	bm:remove_process("Siege_Position_Failure");
	bm:remove_process("Siege_Position_Failure_Watch");
	bm:remove_process("Siege_Position_Attack");
		
	-- give the Roman bridge defenders a kicking so that hopefully they will rout
	SUnit_Rom_T_02.uc:morale_behavior_default();
	SUnit_Rom_T_05.uc:morale_behavior_default();
	SUnit_Rom_T_16.uc:morale_behavior_default();
	
	unit_max_casualties(SUnit_Rom_T_02, 0);
	unit_max_casualties(SUnit_Rom_T_05, 0);
	unit_max_casualties(SUnit_Rom_T_16, 0);
	
	kill_over_time(SUnit_Rom_T_02, 10, 0.5);
	kill_over_time(SUnit_Rom_T_05, 10, 0.5);
	kill_over_time(SUnit_Rom_T_16, 10, 0.5);
	
	-- objective completion
	objectives:InterfaceFunction("complete_objective", "Rom.Pro.Capua.Objective_06");
	
	bm:callback(function() Siege_Position_Captured() end, 10000);
end;


function Siege_Position_Captured()

	-- rout Romans on bridge
	SUnit_Rom_T_02.uc:morale_behavior_rout();
	SUnit_Rom_T_05.uc:morale_behavior_rout();
	SUnit_Rom_T_16.uc:morale_behavior_rout();
	
	-- halt Samnites on bridge, so they don't immediately surge forward
	do
		SUnit_Sam_M_05.PM_Attack_Bridge_01:stop();
		SUnit_Sam_M_06.PM_Attack_Bridge_01:stop();	
		SUnit_Sam_M_09.PM_Attack_Bridge_01:stop();
		SUnit_Sam_M_10.PM_Attack_Bridge_01:stop();
	
		SUnit_Sam_M_05.uc:halt();
		SUnit_Sam_M_06.uc:halt();
		SUnit_Sam_M_09.uc:halt();
		SUnit_Sam_M_10.uc:halt();
	end;
	
	-- rout Samnite Siege-Position defenders
	for i = 1, #Samnite_Siege_Position_Sunits do
		Samnite_Siege_Position_Sunits[i].uc:morale_behavior_rout();
	end;
	
	for i = 1, #Samnite_Siege_Position_Engines do
		Samnite_Siege_Position_Engines[i].uc:morale_behavior_rout();
	end;
	
	-- army movements
	Battle_Moves_Into_Town();
	
	-- launch Romans-falling-back cutscene
	Play_Cutscene_Bridge_Retreat();
end;







-- Battle loss
-- The player has been naughty so we tell the onagers to target the Consul, 
-- kill him as soon as his unit takes casualties and take further action when that happens
function Set_Up_Siege_Position_Failure()
	bm:out("Set_Up_Siege_Position_Failure() called");
	
	SUnit_Sam_S_04.uc:attack_unit(SUnit_Rom_T_01.unit);
	SUnit_Sam_S_05.uc:attack_unit(SUnit_Rom_T_01.unit);
	-- SUnit_Sam_S_06.uc:attack_unit(SUnit_Rom_T_01.unit);
	-- SUnit_Sam_S_07.uc:attack_unit(SUnit_Rom_T_01.unit);
	
	local rom_consul_hp_cache = unit_proportion_alive(SUnit_Rom_T_01.unit);
	
	-- watch for the Roman Consul taking casualties
	bm:watch(function() return unit_proportion_alive(SUnit_Rom_T_01.unit) < rom_consul_hp_cache end, 0, function() Siege_Position_Failure() end, "Siege_Position_Failure")
end;


function Siege_Position_Failure()
	bm:out("Siege_Position_Failure() called");

	bm:remove_process("Siege_Position_Attack");
	bm:remove_process("Siege_Position_Failure_Watch");
	
	-- kill Roman Consul
	Army_Rom_03:units():kill_commander();
	
	-- immediately rout bridge defenders
	unit_max_casualties(SUnit_Rom_02, 0);
	unit_max_casualties(SUnit_Rom_05, 0);
	unit_max_casualties(SUnit_Rom_16, 0);
	SUnit_Rom_02.uc:morale_behavior_rout();
	SUnit_Rom_05.uc:morale_behavior_rout();
	SUnit_Rom_16.uc:morale_behavior_rout();

	bm:stop_advisor_queue();
	
	-- Tribune, word has reached us that Leanas has fallen and the defenders are withdrawing! The onagers struck the decisive blow! Capua is being overrun!
	bm:queue_advisor("Rom.Pro.Capua.AD.101", 12000);
	
	-- fail objective
	objectives:InterfaceFunction("fail_objective", "Rom.Pro.Capua.Objective_06");
	
	local rout_time = 0;
	local rout_time_step = 300;
	
	-- rout remainder of defenders
	for i = 1, #Roman_City_Sunits do
		local current_sunit = Roman_City_Sunits[i];
		
		rout_time = rout_time + rout_time_step;
	
		bm:callback(function() unit_max_casualties(current_sunit, 0); current_sunit.uc:morale_behavior_rout() end, rout_time);
	end;
	
	-- player loses
	bm:callback(
		function()
			for i = 1, #Player_Sunits do
				Player_Sunits[i].uc:morale_behavior_rout();
			end;
			
			bm:end_battle();
		end,
		12000
	);
end;



BOOL_Battle_Has_Moved_Into_Town = false;

function Battle_Moves_Into_Town()
	if BOOL_Battle_Has_Moved_Into_Town then
		return false;
	end;
	
	BOOL_Battle_Has_Moved_Into_Town = true;

	local t = 0;
	local t_inc = 200;
	
	-- Romans retreat
	for i = 1, #Roman_City_Sunits do
		t = t + t_inc;
	
		local current_sunit = Roman_City_Sunits[i];
			
		unit_max_casualties(current_sunit, 0);
		current_sunit.uc:morale_behavior_default();
		
		bm:callback(function() current_sunit.Town_Defence_Action_01() end, t)
	end;
	
	t = 2000;
	t_inc = 500;
	
	-- Samnites advance
	for i = 1, #Samnite_City_Sunits do
		local current_sunit = Samnite_City_Sunits[i];
		
		unit_max_casualties(current_sunit, 0);
		current_sunit.uc:morale_behavior_default();
		
		bm:callback(function() current_sunit.Town_Attack_Action_01() end, t);
		
		t = t + t_inc;
	end;
end;













