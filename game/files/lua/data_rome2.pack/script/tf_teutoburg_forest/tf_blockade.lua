


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	BLOCKADE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

function Start_Varus_Escape()
	PM_Rom_Var_Escape:start();
end;

BOOL_Arminius_Chase_Started = false;

function Start_Arminius_Chase()
	if BOOL_Arminius_Chase_Started then
		return;
	end;
	
	BOOL_Arminius_Chase_Started = true;

	-- Arminius follows
	bm:callback(
		function()
			PM_Ger_AR_01_Escape:start();
		end,
		2000
	);
	
	bm:callback(
		function()
			PM_Ger_AR_02_Escape:start();
		end,
		2500
	);
	
	bm:callback(
		function()
			PM_Ger_AR_04_Escape:start();
		end,
		2900
	);
	
	bm:callback(
		function()
			PM_Ger_AR_03_Escape:start();
			PM_Ger_AR_05_Escape:start();
		end,
		3300
	);
end;



POS_Blockade_Approach_A = v(-295, 140);
POS_Blockade_Approach_B = v(-185, 0);

BOOL_Blockade_Started = false;

function Start_Blockade()
	bm:out("Starting Blockade!");
	
	bm:add_ping_icon(-360, 42, 85, 2, false);
	
	BOOL_Blockade_Started = true;
			
	-- Setup German army
	unit_rout_on_casualties(SUnit_Ger_F1_01, 0.75);
	unit_rout_on_casualties(SUnit_Ger_F1_02, 0.5);
	unit_rout_on_casualties(SUnit_Ger_F1_03, 0.5);
	unit_rout_on_casualties(SUnit_Ger_F1_04, 0.5);
	unit_rout_on_casualties(SUnit_Ger_F1_05, 0.75);
	
	unit_rout_on_casualties(SUnit_Ger_F3_01, 0.7);
	unit_rout_on_casualties(SUnit_Ger_F3_02, 0.8);
	unit_rout_on_casualties(SUnit_Ger_F3_03, 0.8);
	unit_rout_on_casualties(SUnit_Ger_F3_04, 0.8);
	unit_rout_on_casualties(SUnit_Ger_F3_05, 0.95);
	unit_rout_on_casualties(SUnit_Ger_F3_06, 0.8);
	unit_rout_on_casualties(SUnit_Ger_F3_07, 0.8);
	unit_rout_on_casualties(SUnit_Ger_F3_08, 0.8);
	
	unit_rout_on_casualties(SUnit_Ger_F4_01, 0.8);
	unit_rout_on_casualties(SUnit_Ger_F4_02, 0.8);
	unit_rout_on_casualties(SUnit_Ger_F4_03, 0.8);
	unit_rout_on_casualties(SUnit_Ger_F4_04, 0.8);
	
	
	-- watch for forest being escaped
	bm:watch(function() return Is_Forest_Escaped() end, 0, function() Forest_Escaped() end, "Forest_Escaped_Monitor");
	
	
	-- Officer advice
	bm:callback(function() bm:queue_advisor("Rom.HB.TF_Gameplay_05", 8000) end, 3000);
	bm:callback(function() bm:close_advisor() end, 13000);
	
	-- remove "Varus" from player sunits list
	for i = 1, #Rom_Sunits do
		if Rom_Sunits[i] == SUnit_Rom_Var then
			table.remove(Rom_Sunits, i);
			break;
		end;
	end;
	
	-- Player's army released
	for i = 1, #Rom_Sunits do
		Rom_Sunits[i].uc:release_control();
	end;
	
	-- watch for player's army going places they shouldn't
	bm:watch(
		function() return Players_Army_Moving_Away_From_Blockade() end,
		0,
		function() Start_Berserker_March("Player moving away from blockade") end,
		"Berserker_March_On"
	);
	
	-- failsafe
	local delay_after_berserker_approach = 20000;
	bm:watch(function() return has_crossed_line(Rom_Sunits, POS_Blockade_Approach_A, POS_Blockade_Approach_B, true) end, delay_after_berserker_approach, function() Start_Berserker_March(tostring(delay_after_berserker_approach) .. "ms after blockade approach tripwire passed [failsafe]") end, "Berserker_March_On");
	
	-- super-failsafe
	local failsafe_berserker = 100000;
	bm:callback(function() Start_Berserker_March(tostring(failsafe_berserker) .. "ms after section started [super-failsafe!]") end, failsafe_berserker, "Berserker_March_On");
end;


-- return true if any of the player's units are in any of the boundary areas
function Players_Army_Moving_Away_From_Blockade()
	for i = 1, #Rom_Sunits do
		local curr_sunit = Rom_Sunits[i];
		
		for j = 1, #Blockade_Boundary_Areas do
			local curr_area = Blockade_Boundary_Areas[j];
			
			if curr_area:standing_is_in_area(curr_sunit.unit) then
				return true;
			end;
		end;
	end;
	
	return false;
end;




Ger_Blockade_Sunits = {
	SUnit_Ger_S1_02,
	SUnit_Ger_S1_03,
	SUnit_Ger_S1_04
};



function Start_Berserker_March_Delayed(reason)
	bm:callback(function() Start_Berserker_March(reason) end, 10000);
end;


BOOL_Berserkers_Marching_On = false;

function Start_Berserker_March(reason)
	if BOOL_Berserkers_Marching_On then
		return false;
	end;
	
	BOOL_Berserkers_Marching_On = true;
	
	bm:remove_process("Berserker_March_On");

	bm:out("Starting Berserker walk on, reason is " .. tostring(reason));
	
	Show_Units(SUnit_Ger_F2_01.uc);
	Show_Units(SUnit_Ger_F2_02.uc);
	Show_Units(SUnit_Ger_F2_03.uc);
	Show_Units(SUnit_Ger_F2_04.uc);
	Show_Units(SUnit_Ger_F2_05.uc);
	Show_Units(SUnit_Ger_F2_06.uc);
	Show_Units(SUnit_Ger_F2_07.uc);
	Show_Units(SUnit_Ger_F2_08.uc);
	Show_Units(SUnit_Ger_F2_09.uc);
	Show_Units(SUnit_Ger_F2_10.uc);
	Show_Units(SUnit_Ger_F2_11.uc);
	Show_Units(SUnit_Ger_F2_12.uc);
	
	SUnit_Ger_F2_01.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_02.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_03.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_04.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_05.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_06.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_07.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_08.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_09.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_10.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_11.uc:set_always_visible_to_all(true);
	SUnit_Ger_F2_12.uc:set_always_visible_to_all(true);
	
	PM_Ger_F2_01_Berserker_Attack_Start:start();
	
	bm:callback(
		function()
			PM_Ger_F2_02_Berserker_Attack_Start:start();
			PM_Ger_F2_03_Berserker_Attack_Start:start();
		end,
		2500
	);
	
	bm:callback(
		function()
			PM_Ger_F2_04_Berserker_Attack_Start:start();
			PM_Ger_F2_05_Berserker_Attack_Start:start();
			PM_Ger_F2_06_Berserker_Attack_Start:start();
			PM_Ger_F2_07_Berserker_Attack_Start:start();
			PM_Ger_F2_08_Berserker_Attack_Start:start();
			PM_Ger_F2_09_Berserker_Attack_Start:start();
			PM_Ger_F2_10_Berserker_Attack_Start:start();
			PM_Ger_F2_11_Berserker_Attack_Start:start();
			PM_Ger_F2_12_Berserker_Attack_Start:start();
		end,
		6000
	);
end;


BOOL_Berserkers_In_Position = false;

function Berserkers_In_Position(berserkers_intercepted)
	if BOOL_Berserkers_In_Position then
		return false;
	end;
	
	BOOL_Berserkers_In_Position = true;

	local berserkers_intercepted = berserkers_intercepted or false;
	
	bm:remove_ping_icon(-360, 42, 85);
	
	if berserkers_intercepted then
		bm:out("Berserkers in position - they were intercepted!");
		
		Start_Berserker_Attack();
	else
		bm:out("Berserkers in position - they were not intercepted!");
		
		Play_Cutscene_Berserkers();
	end;
end;


POS_Berserker_End_A = v(-488, -4);
POS_Berserker_End_B = v(-447, -50);

BOOL_Berserker_Attack_Started = false;

function Start_Berserker_Attack()
	bm:out("Starting Berserker Attack!");
	
	bm:add_ping_icon(-550, 35, -98, 2, false);
	
	BOOL_Berserker_Attack_Started = true;
	
	-- ambient barbarian taunts
	bm:out("SFX_TF_Group_Taunt_Mid is " .. tostring(SFX_TF_Group_Taunt_Mid));
	Start_Ambient_Taunts(Taunts_F_Mid, SFX_TF_Group_Taunt_Mid);
	bm:out("SFX_TF_Group_Taunt_Far is " .. tostring(SFX_TF_Group_Taunt_Far));
	Start_Ambient_Taunts(Taunts_F_Far, SFX_TF_Group_Taunt_Far);
	bm:out("SFX_TF_Dog_Taunt is " .. tostring(SFX_TF_Dog_Taunt));
	Start_Ambient_Taunts(Dogs_F_Far, SFX_TF_Dog_Taunt);	
		
	bm:callback(function() bm:queue_advisor("Rom.HB.TF_Gameplay_08", 8000) end, 1500);
	bm:callback(function() bm:close_advisor() end, 10000);
	
	Train_On_Closest_Enemy(SUnit_Ger_F2_01, Units_Rom, false, 90, 90000, 0, function() return has_crossed_line(SUnit_Ger_F2_01.unit, POS_Berserker_End_A, POS_Berserker_End_B) end, function() PM_Ger_F2_01_Guard:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_F2_02, Units_Rom, false, 90, 90000, 0, function() return has_crossed_line(SUnit_Ger_F2_02.unit, POS_Berserker_End_A, POS_Berserker_End_B) end, function() PM_Ger_F2_02_Guard:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_F2_03, Units_Rom, false, 90, 90000, 0, function() return has_crossed_line(SUnit_Ger_F2_03.unit, POS_Berserker_End_A, POS_Berserker_End_B) end, function() PM_Ger_F2_03_Guard:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_F2_04, Units_Rom, false, 90, 90000, 0, function() return has_crossed_line(SUnit_Ger_F2_04.unit, POS_Berserker_End_A, POS_Berserker_End_B) end, function() PM_Ger_F2_04_Guard:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_F2_05, Units_Rom, false, 90, 90000, 0, function() return has_crossed_line(SUnit_Ger_F2_05.unit, POS_Berserker_End_A, POS_Berserker_End_B) end, function() PM_Ger_F2_05_Guard:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_F2_06, Units_Rom, false, 90, 90000, 0, function() return has_crossed_line(SUnit_Ger_F2_06.unit, POS_Berserker_End_A, POS_Berserker_End_B) end, function() PM_Ger_F2_06_Guard:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_F2_07, Units_Rom, false, 90, 90000);
	Train_On_Closest_Enemy(SUnit_Ger_F2_08, Units_Rom, false, 90, 90000);
	Train_On_Closest_Enemy(SUnit_Ger_F2_09, Units_Rom, false, 90, 90000);
	Train_On_Closest_Enemy(SUnit_Ger_F2_10, Units_Rom, false, 90, 90000, 0, function() return has_crossed_line(SUnit_Ger_F2_10.unit, POS_Berserker_End_A, POS_Berserker_End_B) end, function() PM_Ger_F2_10_Guard:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_F2_11, Units_Rom, false, 90, 90000, 0, function() return has_crossed_line(SUnit_Ger_F2_11.unit, POS_Berserker_End_A, POS_Berserker_End_B) end, function() PM_Ger_F2_11_Guard:start() end);
	Train_On_Closest_Enemy(SUnit_Ger_F2_12, Units_Rom, false, 90, 90000, 0, function() return has_crossed_line(SUnit_Ger_F2_12.unit, POS_Berserker_End_A, POS_Berserker_End_B) end, function() PM_Ger_F2_12_Guard:start() end);
	
	--sounds
	SUnit_Ger_F2_01.unit:trigger_sound_warcry();
	bm:callback(function() SUnit_Ger_F2_02.unit:trigger_sound_warcry() end, 300);
	bm:callback(function() SUnit_Ger_F2_03.unit:trigger_sound_warcry() end, 500);
	SUnit_Ger_F2_04.unit:trigger_sound_warcry();
	SUnit_Ger_F2_05.unit:trigger_sound_warcry();
	SUnit_Ger_F2_06.unit:trigger_sound_warcry();
	bm:callback(function() play_sound(SUnit_Ger_F2_07.unit:position(), SFX_TF_Group_Response_M) end, 1000);
	bm:callback(function() play_sound(SUnit_Ger_F2_08.unit:position(), SFX_TF_Group_Response_M) end, 1800);
	bm:callback(function() play_sound(SUnit_Ger_F2_09.unit:position(), SFX_TF_Group_Response_L) end, 800);
	bm:callback(function() play_sound(SUnit_Ger_F2_10.unit:position(), SFX_TF_Group_Response_L) end, 1500);
	
	bm:watch(
		function() 
			return (is_routing_or_dead(SUnit_Ger_F1_03.unit) and is_routing_or_dead(SUnit_Ger_F1_02.unit)) or 
				is_routing_or_dead(SUnit_Ger_F1_04.unit) 
		end,
		0,
		function()
			Start_Final_Attack_01()
		end
	);
end;



POS_Final_Attack_02_A = v(-327, 68);
POS_Final_Attack_02_B = v(-255, -2);

BOOL_Final_Attack_01_Started = false;

function Start_Final_Attack_01()
	if BOOL_Final_Attack_01_Started then
		return false;
	end;
	
	BOOL_Final_Attack_01_Started = true;

	bm:out("Starting Final Blockade 01");
		
	Show_Units(SUnit_Ger_F3_02.uc);
	Train_On_Closest_Enemy(SUnit_Ger_F3_02, Units_Rom, true);
	bm:callback(function() play_sound(SUnit_Ger_F2_02.unit:position(), SFX_TF_Group_Response_S) end, 1900);
	
	Show_Units(SUnit_Ger_F3_03.uc);
	PM_Ger_F3_03:start();
	bm:callback(function() play_sound(SUnit_Ger_F2_03.unit:position(), SFX_TF_Group_Response_S) end, 2100);
	
	bm:watch(function() return has_crossed_line(Units_Rom, POS_Final_Attack_02_A, POS_Final_Attack_02_B, true) end, 0, function() Start_Final_Attack_02() end);
end;


POS_Final_Attack_03_A = v(-392, 51);
POS_Final_Attack_03_B = v(-276, -67);

BOOL_Final_Attack_02_Started = false;

function Start_Final_Attack_02()
	if BOOL_Final_Attack_02_Started then
		return false;
	end;
	
	BOOL_Final_Attack_02_Started = true;
	
	bm:out("Starting Final Blockade 02");
	
	bm:callback(
		function()
			bm:queue_advisor("Rom.HB.TF_Gameplay_06", 8000);
			bm:callback(function() bm:close_advisor() end, 10000)
		end,
		2000
	);
	
	Show_Units(SUnit_Ger_F3_04.uc);
	PM_Ger_F3_04:start();
	bm:callback(function() play_sound(SUnit_Ger_F3_04.unit:position(), SFX_TF_Group_Response_S) end, 400);
	
	Show_Units(SUnit_Ger_F4_01.uc);
	PM_Ger_F4_01:start();
	bm:callback(function() play_sound(SUnit_Ger_F4_01.unit:position(), SFX_TF_Group_Response_S) end, 900);
	
	Show_Units(SUnit_Ger_F4_04.uc);
	Train_On_Closest_Enemy(SUnit_Ger_F4_04, Units_Rom, false, 150, 90000);
	bm:callback(function() play_sound(SUnit_Ger_F4_04.unit:position(), SFX_TF_Group_Response_M) end, 1600);
	
	-- F3 berserkers
	bm:callback(
		function()
			Show_Units(SUnit_Ger_F3_06.uc);
			Train_On_Closest_Enemy(SUnit_Ger_F3_06, Units_Rom, false, 150, 120000);
			bm:callback(function() play_sound(SUnit_Ger_F3_06.unit:position(), SFX_TF_Group_Response_S) end, 1600);
		end,
		20000
	);
	
	bm:watch(function() return has_crossed_line(Units_Rom, POS_Final_Attack_03_A, POS_Final_Attack_03_B, true) end, 0, function() Start_Final_Attack_03() end);
end;


BOOL_Final_Attack_03_Started = false;

function Start_Final_Attack_03()
	if BOOL_Final_Attack_03_Started then
		return false;
	end;
	
	BOOL_Final_Attack_03_Started = true;
	
	-- forest exit guard
	Show_Units(SUnit_Ger_F3_01.uc);
	PM_Ger_F3_01:start();
	bm:callback(function() play_sound(SUnit_Ger_F3_01.unit:position(), SFX_TF_Group_Response_S) end, 1600);
	
	-- forest exit guard
	Show_Units(SUnit_Ger_F3_08.uc);
	PM_Ger_F3_08:start();
	bm:callback(function() play_sound(SUnit_Ger_F3_08.unit:position(), SFX_TF_Group_Response_M) end, 200);
	
	Show_Units(SUnit_Ger_F3_05.uc);
	PM_Ger_F3_05:start();
	bm:callback(function() play_sound(SUnit_Ger_F3_05.unit:position(), SFX_TF_Group_Response_S) end, 900);
	
	Show_Units(SUnit_Ger_F4_02.uc);
	PM_Ger_F4_02:start();
	bm:callback(function() play_sound(SUnit_Ger_F4_02.unit:position(), SFX_TF_Group_Response_S) end, 300);
	
	Show_Units(SUnit_Ger_F4_03.uc);
	Train_On_Closest_Enemy(SUnit_Ger_F4_03, Units_Rom, false, 150, 120000);
	bm:callback(function() play_sound(SUnit_Ger_F4_03.unit:position(), SFX_TF_Group_Response_S) end, 2200);
	
	-- F3 berserkers
	bm:callback(
		function()
			Show_Units(SUnit_Ger_F3_07.uc);
			Train_On_Closest_Enemy(SUnit_Ger_F3_07, Units_Rom, false, 150, 120000);
			bm:callback(function() play_sound(SUnit_Ger_F3_07.unit:position(), SFX_TF_Group_Response_M) end, 300);
		end,
		20000
	);
	
	bm:out("Starting Final Blockade 03");
end;


POS_Tripwire_Finish_A = v(-600, -102);
POS_Tripwire_Finish_B = v(-560, -142);

function Is_Forest_Escaped()
	for i = 1, #Rom_Eagle_Sunits do
		local current_sunit = Rom_Eagle_Sunits[i];
	
		if Area_Finish:standing_is_in_area(current_sunit.unit, true) then
			-- Roman unit has entered escape area

			if has_crossed_line(current_sunit.unit:position(), POS_Tripwire_Finish_A, POS_Tripwire_Finish_B) then
				-- Roman unit has crossed deep into escape area, so consider forest escaped
				return true;
			end;
				
			if is_routing_or_dead(SUnit_Ger_F3_01.unit) and is_routing_or_dead(SUnit_Ger_F3_08.unit) then
				-- German edge-of-forest guard are routing, consider forest escaped
				return true;
			end;
		end;
	end;
	
	return false;
end;









function Forest_Escaped()
	-- if we've already lost then do not process this
	if BOOL_Battle_Is_Ending then
		return;
	end;

	bm:out("Forest is escaped!");
	
	BOOL_Battle_Is_Ending = true;
	
	-- make all remaining Roman units invulnerable
	for i = 1, #Rom_Sunits do
		local curr_sunit = Rom_Sunits[i];
		
		if not is_routing_or_dead(curr_sunit.unit) then
			curr_sunit.uc:morale_behavior_fearless();
			curr_sunit.uc:set_invincible(true);
		end;
	end;
	
	bm:remove_ping_icon(-550, 35, -98);
	
	bm:remove_process("Player_Position_Monitor");
	bm:remove_process("Initial_Attack");
	bm:remove_process("Roman_Routing_Check");
	
	bm:unregister_esc_key_callback("Fade_To_End");
	
	BOOL_Dont_Play_Early_Advice = true;

	bm:stop_advisor_queue();
	bm:queue_advisor("Rom.HB.TF_Battle_Won_01", 7000);
	
	-- achievements	
	local difficulty = Army_Rom:army_handicap();
	
	if difficulty <= 0 then			-- difficulty is "normal" or harder
		if Count_Eagle_Units_Standing == 3 then
			bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_11");
			bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_14");
			bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_15");
		elseif Count_Eagle_Units_Standing == 2 then
			bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_11");
			bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_14");
		elseif Count_Eagle_Units_Standing == 1 then
			bm:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_11");
		else
			script_error("Teutoburg Forest battle won but no Legionary Eagles still standing - how can this be? Count_Eagle_Units_Standing is " .. tostring(Count_Eagle_Units_Standing));
		end;
	end;
	
	bm:callback(function() cam:fade(true, 1.5) end, 8000);
	bm:callback(
		function() 
			bm:fade_volume(VOLUME_TYPE_MUSIC, 0, 1.5);
			bm:fade_volume(VOLUME_TYPE_SFX, 0, 1.5);
			bm:fade_volume(VOLUME_TYPE_ADVISOR, 0, 1.5);
		end, 
		8000
	);
	
	bm:callback(
		function()
			stop_sound(SFX_TF_Group_Taunt_Mid);
			stop_sound(SFX_TF_Group_Taunt_Far);
			stop_sound(SFX_TF_Dog_Taunt);
			bm:stop_advisor_queue();
		end, 
		9000
	);
		
	bm:callback(
		function()
			Play_Cutscene_Outro()
			bm:fade_volume(VOLUME_TYPE_SFX, 50, 0.5);
			bm:fade_volume(VOLUME_TYPE_ADVISOR, 100, 0.5);
		end, 
		11000
	);
end;


function Cutscene_Outro_Finished()
	Show_Units(UC_Ger_01_All);
	Show_Units(UC_Ger_02_All);
	Show_Units(UC_Ger_03_All);
	
	bm:callback(function() Rout_German_Army() end, 200);
end;


function Rout_German_Army()
	bm:out("Routing all German units");
	
	UC_Ger_01_All:morale_behavior_rout();
	UC_Ger_02_All:morale_behavior_rout();
	UC_Ger_03_All:morale_behavior_rout();
	
	bm:end_battle();
end;