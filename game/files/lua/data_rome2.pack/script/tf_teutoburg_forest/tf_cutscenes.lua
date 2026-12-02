


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------




Basic_Intro_Duration = 77000;
Extended_Intro_Duration = 35000;

Intro_Duration = Basic_Intro_Duration;

if BOOL_Benchmark_Mode then 
	Intro_Duration = Basic_Intro_Duration + Extended_Intro_Duration;
end;

POS_Cam_Cutscene_Intro_Final = v(494.9, 22.7, -191.7);
Targ_Cam_Cutscene_Intro_Final = v(495.255, 22.518, -174.194);

Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 								-- unique string name for cutscene
	UC_Rom_All, 									-- unitcontroller over player's army
	Intro_Duration, 								-- duration of cutscene in ms
	function() Post_Cutscene_Intro_Action() end 	-- what to call when cutscene is finished
);

Cutscene_Intro:set_skip_camera(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final);
-- Cutscene_Intro:enable_debug_timestamps();
-- Cutscene_Intro:set_post_cutscene_fade_time(0.5);
-- Cutscene_Intro:set_debug();

function Play_Cutscene_Intro()
	local subtitles = Cutscene_Intro:subtitles();
	subtitles:set_alignment("bottom_centre");
	subtitles:clear();
				
	if BOOL_Benchmark_Mode then
		Cutscene_Intro:set_skippable(false);
		Cutscene_Intro:enable_ui_on_end(false);
		Cutscene_Intro:action(function() bm:cindy_playback("Script\\TF_Teutoburg_Forest\\Cutscene\\Teutoburg_Intro_Extended.CindySceneManager", true) end, 0);
	else
		Cutscene_Intro:set_skippable(true, function() Skip_Cutscene_Intro() end);
		Cutscene_Intro:action(function() bm:cindy_playback("Script\\TF_Teutoburg_Forest\\Cutscene\\Teutoburg_Intro.CindySceneManager", true) end, 0);
	end;
	
	Cutscene_Intro:action(function() cam:fade(false, 0) end, 0);
	Cutscene_Intro:action(function() bm:set_volume(VOLUME_TYPE_SFX, 0) end, 0);
	
	Cutscene_Intro:action(function() Populate_German_Intro_Speech_Audience() end, 0);
	
	Cutscene_Intro:action(function() play_sound(POS_Play_Sound, SFX_HB_TF_Intro_SFX_01) end, 0);
		
	--Augustus: "Varus … O! Quintillus Varus… give me back my legions!"
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_HB_TF_Intro_01) end, 5200); 
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.TF.Intro_01") end, 5600); 
	
	Cutscene_Intro:action(function() Rom_Teleport_To_Intro_Patrol_01() end, 9000);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 11000);
	Cutscene_Intro:action(function() subtitles:set_alignment("mid_centre") end, 11000);
	
	Cutscene_Intro:action(function() bm:show_objective("Rom.HB.TF.Intro_Date", 2500, 500) end, 13900);
	Cutscene_Intro:action(function() UIComponent(bm:ui_component("objective_panel")):SetDockingPoint(1, 5) end, 13900);
	--Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.TF.Intro_Date") end, 13900);
	
	Cutscene_Intro:action(function() bm:fade_volume(VOLUME_TYPE_SFX, 100, 1) end, 15000);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 17400);
	
	-- Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.TF.Intro_Text_01") end, 18000);
	Cutscene_Intro:action(function() bm:show_objective("Rom.HB.TF.Intro_Text_01", 7000, 500) end, 18000);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 26500);
	
	Cutscene_Intro:action(function() bm:show_objective("Rom.HB.TF.Intro_Text_02", 3500, 500) end, 26500);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 31000);
	Cutscene_Intro:action(function() subtitles:set_alignment("bottom_centre") end, 31000);
	
	--Segestes: "You are walking into a trap, Varus!"
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_HB_TF_Intro_02) end, 32000); 
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.TF.Intro_02") end, 32000); 
	
	-- slow the infantry right down at this point	
	Cutscene_Intro:action(
		function()
			local slow_speed = 0.1;
			
			bm:out("Slowing infantry down");
			
			PM_Rom_03_Intro_01:set_walk_speed(slow_speed);
			PM_Rom_04_Intro_01:set_walk_speed(slow_speed);
			PM_Rom_05_Intro_01:set_walk_speed(slow_speed);
			SUnit_Rom_03.uc:change_current_walk_speed(slow_speed);
			SUnit_Rom_04.uc:change_current_walk_speed(slow_speed);
			SUnit_Rom_05.uc:change_current_walk_speed(slow_speed);
		end,
		32000
	);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 34000);
	
	--"Arminius will betray you.  He will betray Rome!"
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_HB_TF_Intro_03) end, 35000); 
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.TF.Intro_03") end, 35000); 
	
	Cutscene_Intro:action(function() subtitles:clear() end, 41000);
	
	--Varus: "The german? A traitor? I think not."
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_HB_TF_Intro_04) end, 42000);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.TF.Intro_04") end, 42000);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 45000);
	
	-- back to normal speed	
	Cutscene_Intro:action(
		function()
			local normal_speed = 1;
			
			bm:out("Speeding infantry up");
			
			PM_Rom_03_Intro_01:set_walk_speed(normal_speed);
			PM_Rom_04_Intro_01:set_walk_speed(normal_speed);
			PM_Rom_05_Intro_01:set_walk_speed(normal_speed);
			SUnit_Rom_03.uc:change_current_walk_speed(normal_speed);
			SUnit_Rom_04.uc:change_current_walk_speed(normal_speed);
			SUnit_Rom_05.uc:change_current_walk_speed(normal_speed);
		end,
		35500
	);
	
	Cutscene_Intro:action(function() PM_Rom_AR_Intro_01:set_force_run(true) end, 49500);
		
	--Arminius: "Rome may have raised me, trained me."
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_HB_TF_Intro_05) end, 54900);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.TF.Intro_05") end, 54900);
                
	--Arminius: "But my loyalty is to my people."
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_HB_TF_Intro_06) end, 58500);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.TF.Intro_06") end, 58500);

	Cutscene_Intro:action(function() German_Intro_Speech_Audience_Cheer() end, 51000);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 62500);
		
	Cutscene_Intro:action(function() Prepare_Final_Intro_Walkon(false) end, 64000);
		
	--menny sounds
	Cutscene_Intro:action(function() play_sound(v(210, 24, 40), SFX_TF_Group_Taunt_Mid) end, 65800);
	Cutscene_Intro:action(function() play_sound(v(310, 30, 0), SFX_TF_Group_Taunt_Mid) end, 66200);
	Cutscene_Intro:action(function() play_sound(v(286, 18, -127), SFX_TF_Group_Taunt_Mid) end, 67100);
	Cutscene_Intro:action(function() play_sound(v(315, 20, -171), SFX_TF_Group_Taunt_Mid) end, 67600);
	Cutscene_Intro:action(function() play_sound(v(500, 48, -80), SFX_TF_Group_Taunt_Mid) end, 69900);
	Cutscene_Intro:action(function() play_sound(v(530, 50, -90), SFX_TF_Group_Taunt_Mid) end, 70300);
	Cutscene_Intro:action(function() play_sound(v(525, 31, -340), SFX_TF_Group_Taunt_Mid) end, 74300);
	
	Cutscene_Intro:action(function() Restore_German_Intro_Speech_Audience() end, 70000);
	
	Cutscene_Intro:action(function() play_sound(POS_Play_Sound, SFX_HB_TF_Intro_SFX_02) end, Basic_Intro_Duration - 28000);
	
	-- first wave of fireballs
	Cutscene_Intro:action(function() Launch_Initial_Fireballs() end, Basic_Intro_Duration - 5000);
	
	Cutscene_Intro:action(function() UC_Rom_All:halt() end, Basic_Intro_Duration - 2000);
	
	if not BOOL_Benchmark_Mode then
		Cutscene_Intro:action(function() cam:move_to(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final, 0, true, 0) end, Basic_Intro_Duration);
	else
		-- do extended cutscene actions
		Cutscene_Intro:action(function() Start_S1_Attack(); end, Basic_Intro_Duration);
		Cutscene_Intro:action(function() Start_S3_Attack("benchmarking mode"); end, Basic_Intro_Duration);
		
		Cutscene_Intro:action(function() Start_S2_Attack() end, Basic_Intro_Duration + 5000);
	
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_07, Alliance_Ger) end, Basic_Intro_Duration + 10000);
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_08, Alliance_Ger) end, Basic_Intro_Duration + 11000);
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_09, Alliance_Ger) end, Basic_Intro_Duration + 11000);
	
		Cutscene_Intro:action(function() SUnit_Rom_06.uc:attack_unit(SUnit_Ger_S2_02.unit, true, true) end, Basic_Intro_Duration + 12500);
	
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_10, Alliance_Ger) end, Basic_Intro_Duration + 15000);
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_11, Alliance_Ger) end, Basic_Intro_Duration + 15000);
	
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_01, Alliance_Ger) end, Basic_Intro_Duration + 20000);
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_02, Alliance_Ger) end, Basic_Intro_Duration + 21000);
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_03, Alliance_Ger) end, Basic_Intro_Duration + 22000);
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_04, Alliance_Ger) end, Basic_Intro_Duration + 23000);
		Cutscene_Intro:action(function() Attack_Closest_Enemy(SUnit_Rom_05, Alliance_Ger) end, Basic_Intro_Duration + 24000);
	
		Cutscene_Intro:action(function() cam:fade(true, 3) end, Intro_Duration - 4500);
	end;
	
	Cutscene_Intro:start();
end;


function Post_Cutscene_Intro_Action()
	if BOOL_Benchmark_Mode then
		bm:end_benchmark();
	else
		Start_Battle();
	end;
end;


function Populate_German_Intro_Speech_Audience()
	Show_Units(SUnit_Ger_M3_01.uc);
	Show_Units(SUnit_Ger_M3_02.uc);
	Show_Units(SUnit_Ger_M3_03.uc);
	Show_Units(SUnit_Ger_M3_04.uc);
	
	SUnit_Ger_M3_01.uc:set_always_visible_to_all(true);
	SUnit_Ger_M3_02.uc:set_always_visible_to_all(true);
	SUnit_Ger_M3_03.uc:set_always_visible_to_all(true);
	SUnit_Ger_M3_04.uc:set_always_visible_to_all(true);
	
	SUnit_Ger_M3_01.uc:teleport_to_location(v(56.1, 184.2), r_to_d(-3.04), 13.5);
	SUnit_Ger_M3_02.uc:teleport_to_location(v(65.2, 196.8), r_to_d(-3.03), 20.7);
	SUnit_Ger_M3_03.uc:teleport_to_location(v(40.9, 181.5), r_to_d(2.75), 17.6);
	SUnit_Ger_M3_04.uc:teleport_to_location(v(45.8, 195.1), r_to_d(2.82), 19);
end;


function German_Intro_Speech_Audience_Cheer()
	SUnit_Ger_M3_01.uc:start_celebrating();
	bm:callback(function() SUnit_Ger_M3_02.uc:start_celebrating() end, 300);
	bm:callback(function() SUnit_Ger_M3_03.uc:start_celebrating() end, 500);
	bm:callback(function() SUnit_Ger_M3_04.uc:start_celebrating() end, 900);
end;


function Skip_Cutscene_Intro()
	cam:fade(true, 0);
	
	Restore_German_Intro_Speech_Audience();
	
	bm:remove_process("Roman_Intro_Teleport");
	
	bm:stop_cindy_playback(true);
	
	stop_sound(SFX_HB_TF_Intro_01);
	stop_sound(SFX_HB_TF_Intro_02);
	stop_sound(SFX_HB_TF_Intro_03);
	stop_sound(SFX_HB_TF_Intro_04);
	stop_sound(SFX_HB_TF_Intro_05);
	stop_sound(SFX_HB_TF_Intro_06);
	stop_sound(SFX_HB_TF_Intro_SFX_01);
	stop_sound(SFX_HB_TF_Intro_SFX_02);
	
	-- will need tidying up;
	if not BOOL_Initial_Fireballs_Launched then
		Launch_Initial_Fireballs();
	end;
	
	Prepare_Final_Intro_Walkon(true);	
	
	UC_Rom_All:release_control();
	
	cam:fade(false, 0.5);
end;


BOOL_German_Intro_Speech_Audience_Restored = false;

function Restore_German_Intro_Speech_Audience()
	if BOOL_German_Intro_Speech_Audience_Restored then
		return;
	end;
	
	BOOL_German_Intro_Speech_Audience_Restored = true;
	
	SUnit_Ger_M3_01.uc:teleport_to_location(SUnit_Ger_M3_01.start_position, SUnit_Ger_M3_01.start_bearing, SUnit_Ger_M3_01.start_width);
	SUnit_Ger_M3_02.uc:teleport_to_location(SUnit_Ger_M3_02.start_position, SUnit_Ger_M3_02.start_bearing, SUnit_Ger_M3_02.start_width);
	SUnit_Ger_M3_03.uc:teleport_to_location(SUnit_Ger_M3_03.start_position, SUnit_Ger_M3_03.start_bearing, SUnit_Ger_M3_03.start_width);
	SUnit_Ger_M3_04.uc:teleport_to_location(SUnit_Ger_M3_04.start_position, SUnit_Ger_M3_04.start_bearing, SUnit_Ger_M3_04.start_width);
	
	Hide_Units(SUnit_Ger_M3_01.uc);
	Hide_Units(SUnit_Ger_M3_02.uc);
	Hide_Units(SUnit_Ger_M3_03.uc);
	Hide_Units(SUnit_Ger_M3_04.uc);
end;



function Prepare_Final_Intro_Walkon(cutscene_skipped)
	bm:out("Prepare_Final_Intro_Walkon(" .. tostring(cutscene_skipped) .. ") called");

	Stop_Intro_Patrols();
	Hide_Roman_Arminius();
	Unhide_S2_Germans();
	
	if cutscene_skipped then
		for i = 1, #Rom_Sunits do
			local current_sunit = Rom_Sunits[i];
	
			--bm:out("Teleporting " .. current_sunit.name .. " to position " .. v_to_s(current_sunit.start_position) .. ", orientation " .. tostring(current_sunit.start_bearing) .. " and width " .. tostring(current_sunit.start_width));
			current_sunit.uc:teleport_to_location(current_sunit.start_position, current_sunit.start_bearing, current_sunit.start_width);
		end;
	else
		Rom_Teleport_To_Pre_Ambush();
	end;
end;






--Mid_Cutscene_Duration = 21500;
Mid_Cutscene_Duration = 21400;

Cutscene_Mid = cutscene:new(
	"Cutscene_Mid",								-- unique string name for cutscene
	UC_Rom_All,									-- unitcontroller over player's army
	Mid_Cutscene_Duration,						-- duration of cutscene in ms
	function() Play_Cutscene_Varus_Exit() end	-- what to call when cutscene is finished
);

Cutscene_Mid:set_skippable(true, function() Cutscene_Mid_Skipped() end);
--Cutscene_Mid:set_debug();

function Play_Cutscene_Mid()
	bm:out("SFX_TF_Group_Taunt_Mid is " .. tostring(SFX_TF_Group_Taunt_Mid));
	
	play_sound(POS_Ger_AR_01_Emerge_From_Forest, SFX_TF_Group_Taunt_Near);
	play_sound(POS_Ger_AR_02_Emerge_From_Forest, SFX_TF_Group_Taunt_Near);
	play_sound(POS_Ger_AR_03_Emerge_From_Forest, SFX_TF_Group_Taunt_Near);
	play_sound(POS_Ger_AR_04_Emerge_From_Forest, SFX_TF_Group_Taunt_Near);
	play_sound(POS_Ger_AR_05_Emerge_From_Forest, SFX_TF_Group_Taunt_Near);
	
	play_sound(SUnit_Ger_AR_01.start_position, SFX_TF_Group_Taunt_Mid);
	play_sound(SUnit_Ger_AR_02.start_position, SFX_TF_Group_Taunt_Mid);
	play_sound(SUnit_Ger_AR_03.start_position, SFX_TF_Group_Taunt_Mid);
	play_sound(SUnit_Ger_AR_04.start_position, SFX_TF_Group_Taunt_Mid);
	play_sound(SUnit_Ger_AR_05.start_position, SFX_TF_Group_Taunt_Mid);
	
	Advance_Arminius();
	
	Cutscene_Mid:action(function() Move_Rom_Army_Blockade_Cutscene() end, 500);
	Cutscene_Mid:action(function() cam:fade(false, 0.2) end, 900);
		
	Cutscene_Mid:action(function() bm:cindy_playback("Script\\TF_Teutoburg_Forest\\Cutscene\\Teutoburg_Mid.CindySceneManager", true) end, 0); 

	Cutscene_Mid:action(function() SUnit_Rom_Var.uc:halt(); UC_Rom_All:halt() end, 7400);
	
	
	
	--Cutscene_Mid:action(function() play_sound(POS_Play_Sound, SFX_HB_TF_Gameplay_03) end, 18500);
		
	Cutscene_Mid:action(function() cam:fade(true, 0.2) end, Mid_Cutscene_Duration - 400);
	
	Cutscene_Mid:start();
end;


function Cutscene_Mid_Skipped()
	bm:stop_cindy_playback();
end;



POS_Cam_Blockade_Start = v(-18.4, 55.3, 169.3);
POS_Targ_Blockade_Start = v(-71.2, 31.2, 171.2);

Varus_Exit_Cutscene_Duration = 18200;

Cutscene_Varus_Exit = cutscene:new(
	"Cutscene_Varus_Exit",					-- unique string name for cutscene
	UC_Rom_All,								-- unitcontroller over player's army
	Varus_Exit_Cutscene_Duration,			-- duration of cutscene in ms
	function() Start_Blockade() end			-- what to call when cutscene is finished
);

Cutscene_Varus_Exit:set_skippable(true, function() Cutscene_Varus_Exit_Skipped() end);
--Cutscene_Varus_Exit:set_debug(true);
--Cutscene_Varus_Exit:enable_debug_timestamps();

function Play_Cutscene_Varus_Exit()
	--bm:stop_cindy_playback();
	
	stop_sound(SFX_TF_Group_Taunt_Near);
	stop_sound(SFX_TF_Group_Taunt_Mid);

	-- Teleport German blockade into position
	Teleport_Blockade();

	-- Teleport Romans into final position
	Teleport_Rom_Army_Blockade_Start();
	
	-- Varus runs off
	bm:callback(function() Start_Varus_Escape() end, 2000);
	
	-- Varus advice
	bm:callback(function() bm:queue_advisor("Rom.HB.TF_Gameplay_04", 6000) end, 3100);
	bm:callback(function() bm:close_advisor() end, 9000);
	
	
	Cutscene_Varus_Exit:action(function() cam:fade(false, 0.5) end, 1500);
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-62.2, 26.1, 175.3), v(-116.3, 8, 186.5), 0, true, 45) end, 1500);
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-69.1, 26.1, 176.7), v(-123.2, 8, 187.9), 10, true, 45) end, 1500);
	
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-107.1, 10.8, 222.5), v(-78.4, 20.9, 173.1), 0, false, 36) end, 4000);
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-107.1, 10.8, 222.5), v(-78.4, 20.9, 173.1), 4.5, true, 40) end, 4000);
	
	--Cutscene_Varus_Exit:action(function() cam:fade(true, 0.1) end, 6300);
	
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-90.2, 13.9, 224.5), v(-147.6, 7.3, 222.1), 0, false, 27) end, 6500);
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-90.2, 13.9, 224.5), v(-147.6, 9.2, 222.1), 4, false, 23) end, 6500);
	
	--Cutscene_Varus_Exit:action(function() cam:fade(false, 0.2) end, 6600);
	
	Cutscene_Varus_Exit:action(function() Start_Arminius_Chase() end, 6900);
	
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-237.8, 9, 167.1), v(-289.5, 4.3, 193), 0, true, 50) end, 9700);
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-237.8, 9, 167.1), v(-284.6, 3.5, 200.8), 4, false, 50) end, 9700);
		
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-281.2, 13.6, 173), v(-235.6, -5.9, 203), 0, true, 0) end, 11500);
	Cutscene_Varus_Exit:action(function() cam:move_to(v(-281.2, 13.6, 173), v(-235.6, 0.7, 206.4), 6, true, 0) end, 11500);
		
	Cutscene_Varus_Exit:action(function() cam:move_to(POS_Cam_Blockade_Start, POS_Targ_Blockade_Start, 1.8, false, 0) end, Varus_Exit_Cutscene_Duration - 2000);
	
	Cutscene_Varus_Exit:start();
end;


function Cutscene_Varus_Exit_Skipped()
	cam:move_to(POS_Cam_Blockade_Start, POS_Targ_Blockade_Start, 0, true, 0);
	cam:fade(false, 0.5);
	
	bm:callback(function() Start_Arminius_Chase() end, 3000);
end;





Cutscene_Berserkers_Duration = 9500;

Cutscene_Berserkers = cutscene:new(
	"Cutscene_Berserkers",							-- unique string name for cutscene
	UC_Rom_All, 									-- unitcontroller over player's army
	Cutscene_Berserkers_Duration, 					-- duration of cutscene in ms
	function() Start_Berserker_Attack() end			-- what to call when cutscene is finished
);

--Cutscene_Berserkers:set_post_cutscene_fade_time(0.5);
Cutscene_Berserkers:set_restore_cam_time(2);
--Cutscene_Berserkers:set_debug(true);

function Play_Cutscene_Berserkers()
	local subtitles = Cutscene_Berserkers:subtitles();

	-- panning over pass
	Cutscene_Berserkers:action(function() cam:move_to(v(-112.6, 13.6, 262.4), v(-85.1, 10.8, 313.5), 3, false, 50) end, 0);
	
	Cutscene_Berserkers:action(function() Cutscene_Berserkers:play_sound(SFX_HB_TF_Gameplay_07) end, 1000);
	
	Cutscene_Berserkers:action(function() cam:move_to(v(-108.6, 12.2, 282.6), v(-56.1, 21.3, 305.6), 0, false, 35) end, 5000);
	Cutscene_Berserkers:action(function() cam:move_to(v(-110, 11.6, 287.2), v(-57.5, 20.8, 310.2), 8, true, 35) end, 5000);
	
	Cutscene_Berserkers:action(function() cam:move_to(v(-130.7, 21.2, 231.7), v(-112.8, 11.9, 286.2), 0, false, 0) end, Cutscene_Berserkers_Duration - 1000);
	--Cutscene_Berserkers:action(function() cam:fade(true, 0.5) end, Cutscene_Berserkers_Duration - 500);
		
	Cutscene_Berserkers:start();
end;















Outro_Cutscene_Duration = 28700;

Cutscene_Outro = cutscene:new(
	"Cutscene_Outro", 							-- unique string name for cutscene
	UC_Rom_All, 								-- unitcontroller over player's army
	Outro_Cutscene_Duration, 					-- duration of cutscene in ms
	function() Cutscene_Outro_Finished() end	-- what to call when cutscene is finished
);

Cutscene_Outro:enable_ui_on_end(false);
-- Cutscene_Outro:set_debug();
-- Cutscene_Outro:enable_debug_timestamps();

function Play_Cutscene_Outro()
	local subtitles = Cutscene_Outro:subtitles();

	Cutscene_Outro:action(function() cam:move_to(v(233.8, 82.94, 668.2), v(289.4, 78.8, 709.7), 0, false, 35) end, 0);
	
	Cutscene_Outro:action(function() Cutscene_Outro:play_sound(SFX_HB_TF_Outro_01) end, 0);
	Cutscene_Outro:action(function() subtitles:set_text("Rom.HB.TF.Outro_01") end, 0);
	
	Cutscene_Outro:action(function() Cutscene_Outro:wait_for_vo() end, 6800);
	Cutscene_Outro:action(function() subtitles:clear() end, 6800);
	
	Cutscene_Outro:action(function() Cutscene_Outro:play_sound(SFX_HB_TF_Outro_02) end, 7800);
	Cutscene_Outro:action(function() subtitles:set_text("Rom.HB.TF.Outro_02") end, 7800);
	
	Cutscene_Outro:action(function() Cutscene_Outro:wait_for_vo() end, 8600);
	Cutscene_Outro:action(function() subtitles:clear() end, 8600);
	
	Cutscene_Outro:action(function() Cutscene_Outro:play_sound(SFX_HB_TF_Outro_03) end, 9600);
	Cutscene_Outro:action(function() subtitles:set_text("Rom.HB.TF.Outro_03") end, 9600);
	
	Cutscene_Outro:action(function() Cutscene_Outro:wait_for_vo() end, 12000);
	Cutscene_Outro:action(function() subtitles:clear() end, 12000);
	
	Cutscene_Outro:action(function() cam:fade(false, 1) end, 12000);
	Cutscene_Outro:action(function() bm:fade_volume(VOLUME_TYPE_SFX, 100, 1) end, 12000);
	
	Cutscene_Outro:action(function() bm:cindy_playback("Script\\TF_Teutoburg_Forest\\Cutscene\\Teutoburg_Outro.CindySceneManager", true) end, 12000);
	Cutscene_Outro:action(function() play_sound(POS_Play_Sound, SFX_HB_TF_Outro_SFX_01) end, 12000);
	
	Cutscene_Outro:action(function() play_sound(POS_Play_Sound, SFX_HB_TF_Outro_SFX_02) end, 21000);
	
	Cutscene_Outro:action(function() play_sound(POS_Play_Sound, SFX_HB_TF_Outro_04) end, 24200);
	Cutscene_Outro:action(function() subtitles:set_text("Rom.HB.TF.Outro_04") end, 24200);
	
	Cutscene_Outro:action(function() subtitles:clear() end, 27500);
	Cutscene_Outro:action(function() bm:fade_volume(VOLUME_TYPE_SFX, 0, 1) end, 27500);
		
	Cutscene_Outro:action(function() cam:fade(true, 0) end, 27500);
	
	Cutscene_Outro:action(function() bm:set_volume(VOLUME_TYPE_MOVIE, 100) end, Outro_Cutscene_Duration);
	
	Cutscene_Outro:start();
end;




function Cutscene_Outro_Skipped()
	bm:stop_cindy_playback(true);
	
	bm:set_volume(VOLUME_TYPE_MOVIE, 100);
	
	stop_sound(SFX_HB_TF_Outro_01);
	stop_sound(SFX_HB_TF_Outro_02);
	stop_sound(SFX_HB_TF_Outro_03);
	stop_sound(SFX_HB_TF_Outro_04);
end;





Outro_Cutscene_No_Centurions_Duration = 16700;

Cutscene_Outro_No_Centurions = cutscene:new(
	"Cutscene_Outro_No_Centurions", 							-- unique string name for cutscene
	UC_Rom_All, 												-- unitcontroller over player's army
	Outro_Cutscene_No_Centurions_Duration,						-- duration of cutscene in ms
	function() Cutscene_Outro_Finished() end					-- what to call when cutscene is finished
);

Cutscene_Outro_No_Centurions:enable_ui_on_end(false);
-- Cutscene_Outro:set_debug();

function Play_Cutscene_Outro_No_Centurions()	
	Cutscene_Outro_No_Centurions:action(function() cam:fade(false, 1) end, 500);
	Cutscene_Outro_No_Centurions:action(function() bm:fade_volume(VOLUME_TYPE_SFX, 100, 1) end, 500);
	Cutscene_Outro_No_Centurions:action(function() bm:fade_volume(VOLUME_TYPE_ADVISOR, 100, 1) end, 500);
	
	Cutscene_Outro_No_Centurions:action(function() bm:cindy_playback("Script\\TF_Teutoburg_Forest\\Cutscene\\Teutoburg_Outro.CindySceneManager", true) end, 500);
	Cutscene_Outro_No_Centurions:action(function() play_sound(POS_Play_Sound, SFX_HB_TF_Outro_SFX_01) end, 500);
	
	Cutscene_Outro_No_Centurions:action(function() play_sound(POS_Play_Sound, SFX_HB_TF_Outro_SFX_02) end, 9500);
	
	Cutscene_Outro_No_Centurions:action(function() play_sound(POS_Play_Sound, SFX_HB_TF_Outro_04) end, 12700);
	
	Cutscene_Outro_No_Centurions:action(function() bm:fade_volume(VOLUME_TYPE_SFX, 0, 1) end, 17000);
	Cutscene_Outro_No_Centurions:action(function() bm:set_volume(VOLUME_TYPE_MOVIE, 100) end, 17000);
	
	Cutscene_Outro_No_Centurions:action(function() cam:fade(true, 0) end, 15500);
	
	Cutscene_Outro_No_Centurions:start();
end;

