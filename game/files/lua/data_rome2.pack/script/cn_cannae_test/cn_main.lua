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


Roman_Attack_Timeout = 600000; -- 10 mins
Roman_Attempt_To_Reacquire_Target_Time = 15000;
Prox_Detect_Scan_Time = 5000;
Car_To_Centre_Min_Range = 100;
Army_Engagement_Range = 65;
Reorder_Offset = 40;


POS_Last_Dest = v(2000, 2000);


-- the interactive battle has started

function Start_Battle()
	--start rout manager
	-- bm:start_rout_manager(1);
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	-- Watch_For_Roman_Army_Engagement()
	-- Watch_For_Roman_Cav_Approach()
	
	bm:callback(
		function()
			--"The Romans Advance, all pomp and spectacle! Let us show them how a real army fights. Smash them into the river!
			bm:queue_advisor("Rom.HB.CN.001", 8000);
		end,
		2000
	);
	
	-- objective
	bm:callback(function() set_objective("Rom.HB.CN.Objective_01") end, 5000);

	bm:watch(
		function()
            --returns true if the commander of Army_Car is dead
			return not Army_Car_01:is_commander_alive() 
		end, 
		0, 
		function()
            --“Hannibal has been knocked from his horse and carried from the field! His presence no longer rallies the men, they are disheartened!”
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.CN.007", 6000);
		end, 
		"Allied_Commander_Watch"
	);

	bm:watch(
		function()
            --returns true if the commander of Army_Rom is dead
			return not Army_Rom_01:is_commander_alive() 
		end, 
		0, 
		function()
            --“Varro is dead! Press his men back! Back into the river!”
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.HB.CN.006", 6000);
		end, 
		"Allied_Commander_Watch"
	);
	
	-- set the Romans off towards Carth army, reacquiring every so often
	-- Roman_Main_Advance();
	-- bm:repeat_callback(function() Check_Main_Army_Proximity() end, Prox_Detect_Scan_Time, "Roman_Advance");
	-- bm:repeat_callback(function() Roman_Main_Advance() end, Roman_Attempt_To_Reacquire_Target_Time, "Roman_Advance");
	-- set the Romans to attack regardless after a certain timeout
	-- bm:callback(function() Romans_Attack("Timeout") end, Roman_Attack_Timeout,"Roman_Advance");
	
	-- create a script planner for the first cavalry group and set them off towards the first Carthaginian Cavalry
	SAI_Rom_Cav_One = script_ai_planner:new("SAI_Rom_Cav_One", Rom_SUnits_Cav_One);
	SAI_Rom_Cav_One:set_debug_all();
	SAI_Rom_Cav_One:defend_position_of_sunit(SUnit_Car_18, 100);

	-- create a script planner for the second cavalry and set them off towards the second Carthaginian Cavalry
	SAI_Rom_Cav_Two = script_ai_planner:new("SAI_Rom_Cav_Two", Rom_SUnits_Cav_Two);
	--SAI_Rom_Cav_Two:defend_position_of_sunit(SUnit_Car_21, 100);
	--SAI_Rom_Cav_Two:patrol({v(188, 243), v(360, 300)}, Car_Sunits, function() SAI_Rom_Cav_Two:defend_position_of_sunit(SUnit_Car_21, 100) end);
	SAI_Rom_Cav_Two:defend_position(v(-60, 350), 100);

	-- prevent SAI_Rom_Cav_Two reordering
	-- bm:callback(function() bm:remove_process(SAI_Rom_Cav_Two.name) end, 1000);
end;

	

function Check_Main_Army_Proximity()
	--if distance_between_forces(Car_Main_Sunits, Rom_Sunits_Inf, true) < Army_Engagement_Range then
	if distance_between_forces(Car_Sunits, Rom_Sunits_Inf, true) < Army_Engagement_Range then
		Romans_Attack("Roman army is close to Carthaginian army");
	end;
end;


function Roman_Main_Advance()
	local centre_pos = Find_Centre_Point_Of_Army(Car_Main_Sunits);
	
	-- should Roman advance
	if not is_close_to_position(Car_Main_Sunits, centre_pos, Car_To_Centre_Min_Range) then
		bm:out("Stopping Roman advance as no Carthaginian unit is within " .. Car_To_Centre_Range .. "m of Carthaginian centre position " .. v_to_s(centre_pos) .. " - is player trying to kite the Romans?");
		Romans_Attack("No Car units close to centre pos");
	elseif centre_pos:distance_xz(POS_Last_Dest) > Reorder_Offset then
		bm:out("Romans attacking, now training on " .. v_to_s(centre_pos))
		UC_Rom_Main:goto_location(centre_pos);
		POS_Last_Dest = centre_pos;
	end;
end;



function Find_Centre_Point_Of_Army(sunit_list)
	local t = {};
	
	-- build a list of Carthaginian unit positions
	for i = 1, #sunit_list do
		t[i] = sunit_list[i].unit:position();
	end;
	
	return centre_point_table(t);
end;



BOOL_Romans_Are_Attacking = false;

function Romans_Attack(reason)
	if BOOL_Romans_Are_Attacking then
		return false;
	end;
	
	BOOL_Romans_Are_Attacking = true;

	-- TO MAKE BETTER
	bm:out("Romans are attacking, reason: " .. tostring(reason));
	bm:remove_process("Roman_Advance");
	
	UC_Rom_Main:clear_all();
	
	-- wait a bit
	bm:callback(
		function()
			for i = 1, #Rom_Sunits_Inf do
				bm:callback(
					function() 
						UC_Rom_Main_Attack:add_units(Rom_Sunits_Inf[i].unit);
						UC_Rom_Main_Attack:release_control();
					end, 
					(i - 1) * 200
				);
			end;
		end,
		500
	);
end;





BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
		
         bm:remove_process("Roman_Army_Watch");
		
		if is_routing_or_dead(Alliance_Car) then	
			bm:out("Player has lost, army is routing");
			
			bm:stop_advisor_queue();
            bm:queue_advisor("Rom.HB.CN.008", 8000);
			fail_objective("Rom.HB.CN.Objective_01")
							
			bm:callback(function() bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
			
			bm:stop_advisor_queue();
            bm:queue_advisor("Rom.HB.CN.009", 8000);
			complete_objective("Rom.HB.CN.Objective_01");

			--  achievement
			local difficulty = Army_Car_01:army_handicap();
	
			if difficulty <= 0 then			-- difficulty is "normal" or harder
				bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_3");
			end;
			
			bm:callback(function() bm:end_battle() end, 10000);
		end;
	end;
end;

-------------------------------------------------------
--
--	ROMAN CAV BEHAVIOUR WATCHES
--
-------------------------------------------------------

-- the distance in m the Roman cav will trigger their approach warning 
Roman_Cav_Approach_Threshold = 250;

function Watch_For_Roman_Cav_Approach()
	-- Roman right/player's left
	bm:watch(
		function()
			return distance_between_forces(Rom_SUnits_Cav_One, Car_Sunits, true) < Roman_Cav_Approach_Threshold
		end,
		0,
		function()
			bm:out("Roman right wing cavalry have approached to within " .. Roman_Cav_Approach_Threshold .. " of Carthaginian army, warning player");
			bm:queue_advisor("Rom.HB.CN.003", 8000);
			Roman_Cav_Wing_Has_Approached_Player();
		end,
		"Roman_Army_Watch"
	);
	
	-- Roman left/player's right
	bm:watch(
		function()
			return distance_between_forces(Rom_SUnits_Cav_Two, Car_Sunits, true) < Roman_Cav_Approach_Threshold
		end,
		0,
		function()
			bm:out("Roman left wing cavalry have approached to within " .. Roman_Cav_Approach_Threshold .. " of Carthaginian army, warning player");
			bm:queue_advisor("Rom.HB.CN.004", 8000);
			Roman_Cav_Wing_Has_Approached_Player();
		end,
		"Roman_Army_Watch"
	);
end;


Count_Roman_Cav_Approached = 0;

function Roman_Cav_Wing_Has_Approached_Player()
	Count_Roman_Cav_Approached = Count_Roman_Cav_Approached + 1;
	
	if Count_Roman_Cav_Approached > 1 then
		Watch_For_Roman_Cav_Routing();
	end;
end;


function Watch_For_Roman_Cav_Routing()
	bm:watch(
		function()
			return is_routing_or_dead(Rom_SUnits_Cav_One) and is_routing_or_dead(Rom_SUnits_Cav_Two)
		end,
		0,
		function()
			bm:out("Roman cavalry are routing, informing player");
			bm:queue_advisor("Rom.HB.CN.005");
		end,
		"Roman_Army_Watch"
	);
end;





-------------------------------------------------------
--
--	ROMAN ARMY BEHAVIOUR WATCH
--
-------------------------------------------------------

-- the distance in m from the Roman main force to the player's main force at which the engagement timer will start ticking down 
Roman_Main_Approach_Dist_Threshold = 50;

-- the time in ms after the Roman army approaches the player's army that advice will be delivered 
Roman_Main_Approach_Countdown = 60000;

function Watch_For_Roman_Army_Engagement()
	bm:watch(
		function()
			return distance_between_forces(Car_Main_Sunits, Rom_Sunits_Inf, true) < Roman_Main_Approach_Dist_Threshold
		end,
		Roman_Main_Approach_Countdown,
		function()
			bm:out("Delivering Romans pressing centre advice");
			bm:queue_advisor("Rom.HB.CN.002");
		end,
		"Roman_Army_Watch"
	);
end;

