


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

SFX_Rom_HB_NI_Intro_02 = new_sfx("Play_Rom_HB_NI_Intro_02_1");
SFX_Rom_HB_NI_Intro_03 = new_sfx("Play_Rom_HB_NI_Intro_03_1");
SFX_Rom_HB_NI_Intro_04 = new_sfx("Play_Rom_HB_NI_Intro_04_1");
SFX_Rom_HB_NI_Intro_05 = new_sfx("Play_Rom_HB_NI_Intro_05_1");


--POS_Cam_Cutscene_Intro_End = v(94.3, 50.8, -970.0);
--Targ_Cam_Cutscene_Intro_End = v(93.5, 29.5, -911.2);
POS_Cam_Cutscene_Intro_End = v(94.4, 38.2, -951.9);
Targ_Cam_Cutscene_Intro_End = v(93.3, 5.5, -868.0);

Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 							-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	31000, 										-- duration of cutscene in ms
	function() Cutscene_Intro_End() end			-- what to call when cutscene is finished
);

Cutscene_Intro:set_skippable(true, function() Cutscene_Intro_Skipped() end);
Cutscene_Intro:set_skip_camera(POS_Cam_Cutscene_Intro_End, Targ_Cam_Cutscene_Intro_End);
-- Cutscene_Intro:set_debug();

function Play_Cutscene_Intro()

	local subtitles = Cutscene_Intro:subtitles();
	subtitles:set_alignment("bottom_centre");
	subtitles:clear();
	
	Teleport_Rom_Army_Intro_Start();
	Move_Rom_Army_Intro_Start();
	Teleport_Rom_Navy_Intro_Start();
	
	Show_Egy_Army(true);
	
	Cutscene_Intro:action(function() cam:move_to(v(422.5, 28.5, -722.0), v(362.9, 25.6, -703.3), 0, true, 35) end, 0);
	Cutscene_Intro:action(function() cam:move_to(v(422.5, 28.5, -722.0), v(362.9, 25.6, -703.3), 8, true, 33) end, 0);
	Cutscene_Intro:action(function() cam:fade(false, 0.5) end, 0);
	
	-- February, 47BC
	
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.Intro_01") end, 2500);
	Cutscene_Intro:action(function() subtitles:clear() end, 5500);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 5000);
	Cutscene_Intro:action(function() subtitles:clear() end, 5000);

	-- Julius Caesar has joined forces with his allies and is marching on Ptolemy’s army.
	
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.Intro_02") end, 6000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_NI_Intro_02) end, 6000);
	
	Cutscene_Intro:action(function() cam:move_to(v(89.3, 5.7, -895.7), v(88.9, 1.3, -958.0), 0, true, 30) end, 6000);
	Cutscene_Intro:action(function() cam:move_to(v(89.3, 6.3, -887.0), v(90.6, 1.9, -933.2), 3, true, 31) end, 6000);
	
	Cutscene_Intro:action(function() cam:move_to(v(92.9, 8.4, -930.3), v(92.1, 2.0, -868.1), 0, true, 35) end, 9000);
	Cutscene_Intro:action(function() cam:move_to(v(92.9, 8.4, -930.3), v(92.1, 9.3, -867.8), 6, true, 34) end, 9000);
		
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 12000);
	Cutscene_Intro:action(function() subtitles:clear() end, 12000);
	
	-- Ptolemy’s position is fortified by nature. His hilltop camp is guarded by the Nile to the east, steep terrain to the south and surrounded by marshes.
	
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.Intro_03") end, 13000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_NI_Intro_03) end, 13000);
	
	Cutscene_Intro:action(function() Move_Rom_Navy_Intro_Start() end, 13000);
	Cutscene_Intro:action(function() Teleport_Rom_Army_Battle_Start() end, 13000);
	
	Cutscene_Intro:action(function() cam:move_to(v(91.7, 149.5, -306.5), v(45.6, 132.5, -267.8), 0, true, 35) end, 13000);
	Cutscene_Intro:action(function() cam:move_to(v(109.7, 149.5, -281.7), v(57.2, 132.9, -252.1), 6, true, 35) end, 13000);
	
	Cutscene_Intro:action(function() cam:move_to(v(514.8, 5.0, -820.8), v(470.1, 5.4, -777.1), 0, true, 30) end, 16500);
	Cutscene_Intro:action(function() cam:move_to(v(514.8, 5.0, -820.8), v(474.0, 7.9, -773.5), 6, true, 29) end, 16500);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 23000);
	Cutscene_Intro:action(function() subtitles:clear() end, 23000);
	
	-- Caesar must find a way to overcome Ptolemy’s superior position and put an end to the Alexandrine War.
	
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.Intro_04") end, 24000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_NI_Intro_04) end, 24000);
	
	Cutscene_Intro:action(function() cam:move_to(v(601.6, 31.1, -882.5), v(567.9, 20.4, -831.0), 0, true, 0) end, 24000);
	Cutscene_Intro:action(function() cam:move_to(POS_Cam_Cutscene_Intro_End, Targ_Cam_Cutscene_Intro_End, 5.5, false, 0) end, 25000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 31000);
	Cutscene_Intro:action(function() subtitles:clear() end, 31000);

	Cutscene_Intro:start();
end;


function Cutscene_Intro_Skipped()
	cam:fade(true, 0);
	
	Teleport_Rom_Army_Battle_Start();
	Teleport_Rom_Navy_Battle_Start();

	stop_sound(SFX_Rom_HB_NI_Intro_02);
	stop_sound(SFX_Rom_HB_NI_Intro_03);
	stop_sound(SFX_Rom_HB_NI_Intro_04);
	stop_sound(SFX_Rom_HB_NI_Intro_05);
	
	bm:callback(function() cam:fade(false, 0.5) end, 500);
end;



function Cutscene_Intro_End()
	cam:move_to(POS_Cam_Cutscene_Intro_End,Targ_Cam_Cutscene_Intro_End, 0, true, 0);
	
	Start_Battle();
end;



