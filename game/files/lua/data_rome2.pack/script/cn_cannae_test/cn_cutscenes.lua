


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

POS_Cam_Cutscene_Intro_Final = v(518.9, 257, 181.3);
Targ_Cam_Cutscene_Intro_Final = v(442.8, 222.9, 138.9);

SFX_Rom_HB_CN_Intro_02 = new_sfx("Play_Rom_HB_CN_Intro_02_1");
SFX_Rom_HB_CN_Intro_03 = new_sfx("Play_Rom_HB_CN_Intro_03_1");
SFX_Rom_HB_CN_Intro_04 = new_sfx("Play_Rom_HB_CN_Intro_04_1");
SFX_Rom_HB_CN_Intro_05 = new_sfx("Play_Rom_HB_CN_Intro_05_1");
SFX_Rom_HB_CN_Intro_06 = new_sfx("Play_Rom_HB_CN_Intro_06_1");


Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 					-- unique string name for cutscene
	UC_Car_01_All, 						-- unitcontroller over player's army
	52000, 								-- duration of cutscene in ms
	function() Start_Battle() end 		-- what to call when cutscene is finished
);

Cutscene_Intro:set_skippable(true, function() Skip_Cutscene_Intro() end);
Cutscene_Intro:set_skip_camera(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final);
--Cutscene_Intro:set_debug(true);

BOOL_Car_Army_In_Start_Position = false;
BOOL_Rom_Army_In_Start_Position = false;


function Play_Cutscene_Intro()

	local subtitles = Cutscene_Intro:subtitles();
	subtitles:set_alignment("bottom_centre");
	
	Teleport_Car_Army_Intro_Start();
	
	
	Teleport_Rom_Army_Intro_Start();
	
	Cutscene_Intro:action(function() cam:move_to(v(-1.1, 217.4, 622.4), v(-21, 212.9, 544.6), 0, true, 35) end, 0);
	Cutscene_Intro:action(function() cam:move_to(v(-1.1, 217.4, 622.4), v(-21, 212.9, 544.6), 7, true, 33) end, 0);
	Cutscene_Intro:action(function() cam:fade(false, 0.5) end, 0);
	
	-- August 2nd, 216 BC
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.CN.Intro_01") end, 2000);

	Cutscene_Intro:action(function() subtitles:clear() end, 5000);

	-- After two days of skirmishing, Roman and Carthaginian forces finally meet on the banks of the Aufidus River. 8
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.CN.Intro_02") end, 6000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_CN_Intro_02) end, 6000);
	
	Cutscene_Intro:action(function() cam:move_to(v(999.4, 237.3, -221.4), v(629.6, 198, -46.1), 0, true, 40) end, 6000);
	Cutscene_Intro:action(function() cam:move_to(v(670.3, 237.3, -387.5), v(337.3, 194, -150.4), 10, true, 40) end, 6500);
          
	Cutscene_Intro:action(function() subtitles:clear() end, 14000);
	
	-- Start moving armies
	Cutscene_Intro:action (function() Move_Car_Army_Intro_Start() end, 13000);
	Cutscene_Intro:action (function() Move_Rom_Army_Intro_Start() end, 13000);
	
	-- Rome has brought what it hopes will be an overwhelming force to the field. 5
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.CN.Intro_03") end, 15000);           
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_CN_Intro_03) end, 15000);
	
	Cutscene_Intro:action(function() cam:move_to(v(3.7, 236.3, -46.3), v(-109.7, 226.7, -43.7), 0, true, 35) end, 15000);
	Cutscene_Intro:action(function() cam:move_to(v(45.8, 236.3, -133.2), v(-67.6, 226.7, -130.6), 8, true, 35) end, 15500);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 20000);
      
	-- Although inferior in number, Hannibal's army is highly manouevrable, with superior cavalry.7
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.CN.Intro_04") end, 21000);           
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_CN_Intro_04) end, 21000);
	
	Cutscene_Intro:action(function() cam:move_to(v(639.7, 233.8, 135.3), v(528, 220, 118.7), 0, true, 35) end, 21000);
	Cutscene_Intro:action(function() cam:move_to(v(639.7, 233.8, 135.3), v(528, 220, 118.7), 2, true, 33) end, 21000);
	Cutscene_Intro:action(function() cam:move_to(v(664.8, 228.9, 87.2), v(607.6, 209.5, -9.2), 4.5, true, 35) end, 23000);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 28000);
	
	-- The Roman army is relying on brute strength to smash through the Carthaginians. Hannibal could use this relentless push against them. 10
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.CN.Intro_05") end, 29000);           
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_CN_Intro_05) end, 29000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-60.8, 216.3, -106.4), v(-216.3, 213.3, -122.5), 0, true, 40) end, 29000);
	Cutscene_Intro:action(function() cam:move_to(v(-60.8, 216.3, -106.4), v(-216.3, 213.3, -122.5), 8, true, 48) end, 29500);
	
	Cutscene_Intro:action(function() Teleport_Car_Army_Battle_Start(); BOOL_Car_Army_In_Start_Position = true end, 31500);
			
	Cutscene_Intro:action(function() subtitles:clear() end, 39000);
	
	-- If Hannibal's line can hold, and his cavalry can dominate the flanks, then he can control the Legion's advance. The Roman numbers will mean nothing. 12
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.CN.Intro_06") end, 40000);	
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_CN_Intro_06) end, 40000);
	
	Cutscene_Intro:action(function() cam:move_to(v(363.2, 231.8, 105.6), v(433.4, 201.5, 241.7), 0, true, 50) end, 40000);
	Cutscene_Intro:action(function() cam:move_to(v(401.5, 231.8, 40.3), v(471.7, 201.5, 176.4), 8, true, 50) end, 40500);
	
	Cutscene_Intro:action(function() Teleport_Rom_Army_Battle_Start(); BOOL_Rom_Army_In_Start_Position = true end, 42500);
	
	Cutscene_Intro:action(function() cam:move_to(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final, 4, false, 0) end, 48000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 52000);	
	Cutscene_Intro:action(function() subtitles:clear() end, 52000);           
	
	Cutscene_Intro:start();
end;



function Skip_Cutscene_Intro()
	cam:fade(true, 0);
	
	stop_sound(SFX_Rom_HB_CN_Intro_02);
	stop_sound(SFX_Rom_HB_CN_Intro_03);
	stop_sound(SFX_Rom_HB_CN_Intro_04);
	stop_sound(SFX_Rom_HB_CN_Intro_05);
	stop_sound(SFX_Rom_HB_CN_Intro_06);
	
	if not BOOL_Car_Army_In_Start_Position then
		Teleport_Car_Army_Battle_Start();
	end;
	
	if not BOOL_Rom_Army_In_Start_Position then
		Teleport_Rom_Army_Battle_Start();
	end;
	
	bm:callback(function() cam:fade(false, 0.5) end, 1000);
end;