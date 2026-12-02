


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
	-- Draw swords, men! We must secure these hills for Rome!
	bm:callback(function() bm:queue_advisor("Rom.HB.PY.001", 8000) end, 2000);
	
	-- objective
	bm:callback(function() set_objective("Rom.HB.PY.Objective_01") end, 5000);
	
	-- Tell the main Macedonian army to defend
	SAI_Mac_Main = script_ai_planner:new("SAI_Mac_Main", SUnits_Mac_Main);
	SAI_Mac_Main:defend_position(v(435, -200), 200);
	
	-- Teleport ambushers into position
	Position_Ambushers();
	
	Watch_For_Player_Attempting_Flank();
		
	bm:watch(
		function()
			--returns true if the player's general is dead
			return not Army_Rom_01:is_commander_alive()
		end,
		0,
		function()
			-- The enemy have wounded our general, commander, and he can no longer influence the battle! The news has already reached the men, they are disheartened!
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.PY.003", 6000);
		end,
		"Allied_Commander_Watch"
	);
end;








BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
					
		if is_routing_or_dead(Alliance_Mac) then
			bm:out("Player has won !");
		
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.PY.004", 8000);
			complete_objective("Rom.HB.PY.Objective_01")
			
			--  achievement
			local difficulty = Army_Rom_01:army_handicap();
	
			if difficulty <= 0 then			-- difficulty is "normal" or harder
				bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_5");
			end;
			
			bm:callback(function() bm:end_battle() end, 12000);
		else
			bm:out("Player has lost, army is routing");
		
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.PY.005", 8000);
			fail_objective("Rom.HB.PY.Objective_01")
							
			bm:callback(function() bm:end_battle() end, 10000);
		end;
	end;
end;









--
--	Hiding place logic
--



Area_Ambush_NW = convex_area:new(
	{
		v(-20, 63),
		v(-1020, -45),
		v(-1020, 1020),
		v(20, 1020)
	}
);

HP_Ambush_NW = hiding_place:new("HP_Ambush_NW");
HP_Ambush_NW:add_position(v(-208.6, 260.6), r_to_d(2.83), 18.9);
HP_Ambush_NW:add_position(v(-229.4, 253.9),r_to_d(2.83), 18.9);
HP_Ambush_NW:add_position(v(-250.3, 247.1), r_to_d(2.83), 18.9);
HP_Ambush_NW:add_position(v(-219.4, 291.6), r_to_d(2.80), 20.7);
HP_Ambush_NW:add_position(v(-240.8, 284.1), r_to_d(2.80), 20.7);
HP_Ambush_NW:add_position(v(-262.3, 276.5), r_to_d(2.80), 20.7);
-- HP_Ambush_NW:set_trigger_radius(140);
-- HP_Ambush_NW:add_trigger_area(Area_Ambush_NW);
HP_Ambush_NW:set_taken_callback(function() NW_Ambush_Spot_Taken() end);




Area_Ambush_SW = convex_area:new(
	{
		v(-205, -534),
		v(276, -653),
		v(475, -1050),
		v(-450, -1050)
	}
);

HP_Ambush_SW = hiding_place:new("HP_Ambush_SW");
HP_Ambush_SW:add_position(v(60.1, -754.84), r_to_d(-0.96), 20.8);
HP_Ambush_SW:add_position(v(73.2, -736.21), r_to_d(-0.96), 20.8);
HP_Ambush_SW:add_position(v(86.37, -717.57), r_to_d(-0.96), 20.8);
HP_Ambush_SW:add_position(v(75.93, -764.86), r_to_d(-0.95), 20.8);
HP_Ambush_SW:add_position(v(88.87, -746.69), r_to_d(-0.95), 19.8);
HP_Ambush_SW:add_position(v(101.52, -728.94), r_to_d(-0.95), 19.8);
-- HP_Ambush_SW:set_trigger_radius(140);
-- HP_Ambush_SW:add_trigger_area(Area_Ambush_SW);
HP_Ambush_SW:set_taken_callback(function() SW_Ambush_Spot_Taken() end);





Area_Ambush_SE = convex_area:new(
	{
		v(180, -643),
		v(1020, -390),
		v(1020, -1020),
		v(180, -1020)
	}
);

HP_Ambush_SE = hiding_place:new("HP_Ambush_SE");
HP_Ambush_SE:add_position(v(420.6, -716.94), r_to_d(1.48), 20.8);
HP_Ambush_SE:add_position(v(418.5, -694.24), r_to_d(1.47), 20.8);
HP_Ambush_SE:add_position(v(416.32, -671.54), r_to_d(1.47), 20.8);
HP_Ambush_SE:add_position(v(401.71, -718.16), r_to_d(1.48), 19.8);
HP_Ambush_SE:add_position(v(399.77, -696.45), r_to_d(1.48), 19.8);
HP_Ambush_SE:add_position(v(397.78, -674.23), r_to_d(1.48), 20.8);
HP_Ambush_SE:set_trigger_radius(140);
HP_Ambush_SE:add_trigger_area(Area_Ambush_SE);






Area_Ambush_NE = convex_area:new(
	{
		v(200, 95),
		v(-95, 105),
		v(-95, 1050),
		v(1050, 1050)
	}
);

HP_Ambush_NE = hiding_place:new("HP_Ambush_NE");
HP_Ambush_NE:add_position(v(110.6, 340.7), r_to_d(-0.03), 20.8);
HP_Ambush_NE:add_position(v(87.82, 340.0), r_to_d(-0.03), 20.8);
HP_Ambush_NE:add_position(v(65.02, 339.3), r_to_d(-0.03), 20.8);
HP_Ambush_NE:add_position(v(110.62, 321.76), r_to_d(-0.03), 19.8);
HP_Ambush_NE:add_position(v(88.82, 321.2), r_to_d(-0.03), 19.8);
HP_Ambush_NE:add_position(v(66.53, 320.64), r_to_d(-0.03), 20.8);
HP_Ambush_NE:set_trigger_radius(140);
HP_Ambush_NE:add_trigger_area(Area_Ambush_NE);












function NW_Ambush_Spot_Taken()
	bm:out("NW_Ambush_Spot_Taken() called");
	
	bm:watch(
		function()
			return Area_Ambush_NW:is_in_area(SUnits_Rom_All)
		end,
		0,
		function()
			Player_Is_Approaching_NW_Ambush()
		end,
		"West_Ambush_Approach"
	);
end;


function Player_Is_Approaching_NW_Ambush()
	if not HP_Ambush_NE:is_taken() then
		HP_Ambush_NW:taken_by():force_teleport(HP_Ambush_NE);
	elseif not HP_Ambush_SE:is_taken() then
		HP_Ambush_NW:taken_by():force_teleport(HP_Ambush_SE);
	else
		script_error("WARNING :: Player_Is_Approaching_NW_Ambush() called but both HP_Ambush_NE and HP_Ambush_SE are taken, how can this be? Triggering ambush");
		Mac_Cav_01_Ambush_Provoked();
		Mac_Cav_02_Ambush_Provoked();
	end;
end;





function SW_Ambush_Spot_Taken()
	bm:out("SW_Ambush_Spot_Taken() called");
	
	bm:watch(
		function()
			return Area_Ambush_SW:is_in_area(SUnits_Rom_All)
		end,
		0,
		function()
			Player_Is_Approaching_SW_Ambush()
		end,
		"West_Ambush_Approach"
	);
end;


function Player_Is_Approaching_SW_Ambush()
	if not HP_Ambush_SE:is_taken() then
		HP_Ambush_SW:taken_by():force_teleport(HP_Ambush_SE);
	elseif not HP_Ambush_NE:is_taken() then
		HP_Ambush_SW:taken_by():force_teleport(HP_Ambush_NE);
	else
		script_error("WARNING :: Player_Is_Approaching_SW_Ambush() called but both HP_Ambush_NE and HP_Ambush_SE are taken, how can this be? Triggering ambush");
		Mac_Cav_01_Ambush_Provoked();
		Mac_Cav_02_Ambush_Provoked();
	end;
end;
















function Hide_Ambushers(sunits, value)
	for i = 1, #sunits do
		sunits[i].uc:set_invisible_to_all(value);
	end;
end;


function Position_Ambushers()
	-- make cavalry units invisible
	Hide_Ambushers(SUnits_Mac_Cav_01, true);
	Hide_Ambushers(SUnits_Mac_Cav_02, true);
	
	-- set up teleport squads
	TS_Mac_Cav_01 = teleport_squad:new("Mac_Cav_01", SUnits_Rom_All);
	TS_Mac_Cav_01:add_sunits(SUnits_Mac_Cav_01);
	TS_Mac_Cav_01:add_hiding_places(HP_Ambush_NW, HP_Ambush_NE, HP_Ambush_SW, HP_Ambush_SE);
	TS_Mac_Cav_01:set_attack_callback(function() Mac_Cav_01_Ambush_Provoked() end);
	TS_Mac_Cav_01:set_should_attack(false);
	
	TS_Mac_Cav_02 = teleport_squad:new("Mac_Cav_02", SUnits_Rom_All);
	TS_Mac_Cav_02:add_sunits(SUnits_Mac_Cav_02);
	TS_Mac_Cav_02:add_hiding_places(HP_Ambush_NW, HP_Ambush_NE, HP_Ambush_SW, HP_Ambush_SE);
	TS_Mac_Cav_02:set_attack_callback(function() Mac_Cav_02_Ambush_Provoked() end);
	TS_Mac_Cav_02:set_should_attack(false);
	
	-- teleport the cavalry into position
	TS_Mac_Cav_01:teleport();
	TS_Mac_Cav_02:teleport();
	
	-- unhide the cavalry after a short while
	bm:callback(
		function() 
			Hide_Ambushers(SUnits_Mac_Cav_01, false);
			Hide_Ambushers(SUnits_Mac_Cav_02, false);
		end, 
		10000
	);
	
	-- start additional monitors - should the player approach the enemy army the ambushers get triggered
	bm:watch(
		function()
			return distance_between_forces(SUnits_Mac_Main, SUnits_Rom_All, true) < 120
		end, 
		0, 
		function()
			TS_Mac_Cav_01:attack("Romans have approached main Macedonian army");
			TS_Mac_Cav_02:attack("Romans have approached main Macedonian army");
		end,
		"force_proximity_watch"
	);
	
	-- test script
	--[[
	bm:callback(
		function()
			TS_Mac_Cav_01:attack("Romans have approached main Macedonian army");
			TS_Mac_Cav_02:attack("Romans have approached main Macedonian army");
		end,
		5000
	);
	]]
end;





Mac_Cav_01_Distance_To_Romans = 5000;
Mac_Cav_02_Distance_To_Romans = 5000;

function Mac_Cav_01_Ambush_Provoked()
	Ambush_Provoked();
	Train_Mac_Cav_01();
end;


function Mac_Cav_02_Ambush_Provoked()
	Ambush_Provoked();
	Train_Mac_Cav_02();
end;









BOOL_Stop_All_Trains = false;

SAI_Mac_Cav_01 = nil;
SAI_Mac_Cav_02 = nil;

function Train_Mac_Cav_01()
	if BOOL_Stop_All_Trains then
		return;
	end;

	-- bm:out("Train_Mac_Cav_01() called");

	if not Train_Mac_Cav_On_Romans(SUnits_Mac_Cav_01, SUnits_Rom_All) then
		-- couldn't retrain for whatever reason, so set up an AI group and attack
		bm:out("\tSetting up SAI_Mac_Cav_01 and sending it to attack");
		
		SAI_Mac_Cav_01 = script_ai_planner:new("Mac_Cav_01", SUnits_Mac_Cav_01);
		SAI_Mac_Cav_01:attack_force(SUnits_Rom_All);
		
		return;
	end;
	
	bm:callback(function() Train_Mac_Cav_01() end, 10000);
end;


function Train_Mac_Cav_02()
	if BOOL_Stop_All_Trains then
		return;
	end;

	-- bm:out("Train_Mac_Cav_02() called");

	if not Train_Mac_Cav_On_Romans(SUnits_Mac_Cav_02, SUnits_Rom_All) then
		-- couldn't retrain for whatever reason, so set up an AI group and attack
		bm:out("\tSetting up SAI_Mac_Cav_02 and sending it to attack");
		
		SAI_Mac_Cav_02 = script_ai_planner:new("Mac_Cav_02", SUnits_Mac_Cav_02);
		SAI_Mac_Cav_02:attack_force(SUnits_Rom_All);
		
		return;
	end;
	
	bm:callback(function() Train_Mac_Cav_02() end, 10000);
end;







function Train_Mac_Cav_On_Romans(sunits, enemy_sunits)
	for i = 1, #sunits do
		local current_sunit = sunits[i];
	
		-- clear current target, if it has one
		if current_sunit.target_sunit then
			current_sunit.target_sunit.marked_as_target = false;
		end;
		
		local current_position = current_sunit.unit:position();		
		local target = Find_Closest_Unmarked_Roman_SUnit(current_position);
		
		if not target then
			bm:out("\tTrain_Mac_Cav_On_Romans() couldn't find a target for " .. current_sunit.name .. ", they are all taken?");
			return false;
		end;
		
 		-- we have a target of some description
		target.marked_as_target = true;
		current_sunit.target_sunit = target;
		
		local target_position = target.unit:position();
		local target_distance = current_position:distance_xz(target_position);
					
		if target_distance < 100 then
			bm:out("\tTrain_Mac_Cav_On_Romans() tried to assign target for " .. current_sunit.name .. " but it's too close");
			return false;
		end;
	end;
	
	-- we have successfully assigned a target for all our sunits, send them to attack
	for i = 1, #sunits do
		local current_sunit = sunits[i];
		local current_position = current_sunit.unit:position();
		local target = current_sunit.target_sunit;
		local target_position = target.unit:position();
		
		-- bm:out("\tTrain_Mac_Cav_On_Romans() is sending " .. current_sunit.name .. " at position " .. v_to_s(current_position) .. " to attack " .. target.name .. " at position " .. v_to_s(target_position));
		current_sunit.uc:goto_location(target_position, true);
	end;

	return true;
end;

function Find_Closest_Unmarked_Roman_SUnit(pos)
	local closest_sunit = nil;
	local closest_distance = 5000;

	for i = 1, #SUnits_Rom_All do
		local current_sunit = SUnits_Rom_All[i];
		local current_distance = current_sunit.unit:position():distance_xz(pos);
		
		if not current_sunit.marked_as_target and current_distance < closest_distance and not is_routing_or_dead(current_sunit) then
			closest_sunit = current_sunit;
			closest_distance = current_distance;
		end;
	end;
	
	return closest_sunit;
end;

















Count_Ambush_Provoked = 0;

function Ambush_Provoked()
	if Count_Ambush_Provoked == 0 then
		Count_Ambush_Provoked = 1;
		
		bm:remove_process("force_proximity_watch");
		
		bm:watch(
			function()
				return Num_Ambushers_Visible() >= 6
			end,
			5000,
			function()
				-- General! The enemy are sending their cavalry force at our flank. They seek to overwhelm us! We must act!
				bm:queue_advisor("Rom.HB.PH.002", 8000);
			end,
			"Ambush_Advice_Watch"
		);
		
		Release_Macedonian_Army();
		
	elseif Count_Ambush_Provoked == 1 then
		Count_Ambush_Provoked = 2;
		
		bm:out("Both ambushes now provoked");
		bm:remove_process("West_Ambush_Approach");
	end;
end;


function Num_Ambushers_Visible()
	local count = 0;
	
	for i = 1, #SUnits_Mac_Cav_01 do
		local current_sunit = SUnits_Mac_Cav_01[i];
		
		if current_sunit.unit:is_visible_to_alliance(Alliance_Rom) then
			count = count + 1;
		end;
	end;
	
	for i = 1, #SUnits_Mac_Cav_02 do
		local current_sunit = SUnits_Mac_Cav_02[i];
		
		if current_sunit.unit:is_visible_to_alliance(Alliance_Rom) then
			count = count + 1;
		end;
	end;
	
	return count;
end;



BOOL_Macedonian_Army_Released = false;

function Release_Macedonian_Army()
	if not BOOL_Macedonian_Army_Released then
		BOOL_Macedonian_Army_Released = true;
		bm:out("Macedonian army attacking");
		
		SAI_Mac_Main:set_debug();
		SAI_Mac_Main:set_should_reorder(false);
		SAI_Mac_Main:defend_force(SUnits_Rom_All, 200);
	end;
end;








Area_South_Flank = convex_area:new(
	{
		v(100, -650),
		v(1000, -780),
		v(1000, -1000),
		v(100, -1000)
	}
);

Area_North_Flank = convex_area:new(
	{
		v(-20, 160),
		v(-20, 1000),
		v(1000, 1000),
		v(1000, 160)
	}
);

function Watch_For_Player_Attempting_Flank()
	bm:watch(function() return Area_South_Flank:number_in_area(SUnits_Rom_All, true) > 4 end, 0, function() Player_Is_Attempting_Flank("south") end, "Player_Flank_Watch");
	bm:watch(function() return Area_North_Flank:number_in_area(SUnits_Rom_All, true) > 4 end, 0, function() Player_Is_Attempting_Flank("north") end, "Player_Flank_Watch");
end;

function Player_Is_Attempting_Flank(flank)
	bm:out("Player_Is_Attempting_Flank() called, flank is " .. tostring(flank));
	
	BOOL_Stop_All_Trains = true;
	BOOL_Macedonian_Army_Released = true;
	
	bm:remove_process("Player_Flank_Watch");
	bm:remove_process("Ambush_Advice_Watch");
	bm:remove_process("force_proximity_watch");
	bm:remove_process("West_Ambush_Approach");
	
	TS_Mac_Cav_01:stop_watches();
	TS_Mac_Cav_02:stop_watches();
	
	-- Tell the whole Macedonian army to defend
	SAI_Mac_All = script_ai_planner:new("SAI_Mac_All", SUnits_Mac_All);
	SAI_Mac_All:defend_position(v(-405, -275), 200);
end;