-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------


POS_Cam_Cutscene_Intro_Final = v(-214.1, 324.3, -440.5);
Targ_Cam_Cutscene_Intro_Final = v(-149.1, 275.1, -339.4);

SFX_Rom_HB_RA_Intro_02 = new_sfx("Play_Rom_HB_RA_Intro_02_1");
SFX_Rom_HB_RA_Intro_03 = new_sfx("Play_Rom_HB_RA_Intro_03_1");
SFX_Rom_HB_RA_Intro_04 = new_sfx("Play_Rom_HB_RA_Intro_04_1");
SFX_Rom_HB_RA_Intro_05 = new_sfx("Play_Rom_HB_RA_Intro_05_1");
SFX_Rom_HB_RA_Intro_06 = new_sfx("Play_Rom_HB_RA_Intro_06_1");


Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 							-- unique string name for cutscene
	UC_Egy_01_All, 								-- unitcontroller over player's army
	45000, 										-- duration of cutscene in ms
	function() Start_Battle() end 				-- what to call when cutscene is finished
);


Cutscene_Intro:set_skippable(true, function() Skip_Cutscene_Intro() end);
Cutscene_Intro:set_skip_camera(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final);
-- Cutscene_Intro:set_debug();

BOOL_Egy_Army_In_Start_Position = false;
BOOL_Sel_Army_In_Start_Position = false;


function Play_Cutscene_Intro()

	local subtitles = Cutscene_Intro:subtitles();
	subtitles:set_alignment("bottom_centre");
	subtitles:clear();
	
	Teleport_Egy_Army_Intro_Start();
	Move_Egy_Army_Intro_Start();
	
	Teleport_Sel_Army_Intro_Start();
	Move_Sel_Army_Intro_Start();
	Show_Sel_Army(true);
	
	Cutscene_Intro:action(function() cam:move_to(v(575.2, 334.8, 480.2), v(532.9, 328.9, 502.2), 0, true, 35) end, 0);
	Cutscene_Intro:action(function() cam:move_to(v(575.2, 334.8, 480.2), v(532.9, 328.9, 502.2), 7, true, 33) end, 0);
	Cutscene_Intro:action(function() cam:fade(false, 0.5) end, 0);
	
	-- 22 June, 217BC
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.RA.Intro_01") end, 2500);

	Cutscene_Intro:action(function() subtitles:clear() end, 5500);
	
	
	-- Antiochus, conqueror of Syria, and his Seleucid army now marches on Egypt. 
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.RA.Intro_02") end, 6000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_RA_Intro_02) end, 6000);
	
	Cutscene_Intro:action(function() cam:move_to(v(90.4, 292.0, 430.1), v(135.8, 291.6, 414.3), 0, false, 25) end, 6000);
	Cutscene_Intro:action(function() cam:move_to(v(89.2, 292.0, 427.0), v(133.7, 291.5, 408.9), 4, true, 25) end, 6000);
	
	Cutscene_Intro:action(function() cam:move_to(v(142.0, 292.1, 469.5), v(128.7, 287.8, 423.5), 0, false, 25) end, 10000);
	Cutscene_Intro:action(function() cam:move_to(v(142.0, 292.1, 469.5), v(128.1, 288.5, 423.6), 5, true, 23) end, 10000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 14000);
	Cutscene_Intro:action(function() subtitles:clear() end, 14000);
	
	-- Ptolemy has amassed a large and varied force to meet the Seleucid threat.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.RA.Intro_03") end, 14000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_RA_Intro_03) end, 14000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-182.0, 275.2, -297.2), v(-140.2, 275.1, -247.7), 0, false, 30) end, 14000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-235.8, 273.4, -267.5), v(-199.2, 270.0, -320.8), 0, false, 30) end, 17500);
	Cutscene_Intro:action(function() cam:move_to(v(-235.8, 273.4, -267.5), v(-194.1, 270.0, -316.9), 5, true, 30) end, 17500);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 21000);
	Cutscene_Intro:action(function() subtitles:clear() end, 21000);
	
	-- However, Ptolemy’s African elephants are panicked by the larger Indian breed commanded by Antiochus.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.RA.Intro_04") end, 22000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_RA_Intro_04) end, 22000);

	Cutscene_Intro:action(function() cam:move_to(v(-129, 278.0, -374.8), v(-106.3, 61.9, -3083.0), 0, true, 43) end, 22000);
	Cutscene_Intro:action(function() cam:move_to(v(-129, 278.0, -374.8), v(488.4, 69.2, -3022.8), 4, true, 44) end, 22000);
	
	Cutscene_Intro:action(function() cam:move_to(v(175.8, 296.9, 277.2), v(2847.4, 484.4, -224.0), 0, true, 20) end, 26000);
	Cutscene_Intro:action(function() cam:move_to(v(174.6, 296.9, 272.4), v(2803.3, 443.6, -429.2), 8, true, 22) end, 26000);
	
	Cutscene_Intro:action(function() Teleport_Egy_Army_Battle_Start(); BOOL_Egy_Army_In_Start_Position = true end, 26500);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 32000);
	Cutscene_Intro:action(function() subtitles:clear() end, 32000);
	
	-- They will not bear being close to them in the coming battle.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.RA.Intro_05") end, 33000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_RA_Intro_05) end, 33000);
	
	Cutscene_Intro:action(function() cam:move_to(v(209.3, 306.4, 303.9), v(195.8, 298.7, 258.3), 0, true, 27) end, 33000);
	Cutscene_Intro:action(function() cam:move_to(v(209.3, 306.4, 303.9), v(193.5, 299.6, 258.9), 8, true, 27) end, 33000);
	
	Cutscene_Intro:action(
		function() 
			for i = 1, #Egyptian_Sunits do
				local current_sunit = Egyptian_Sunits[i];
				current_sunit.uc:step_forward();
			end;
		end,
		33000
	);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 39000);
	Cutscene_Intro:action(function() subtitles:clear() end, 39000);
	
	-- Ptolemy must be victorious at Raphia or his kingdom will surely fall.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.RA.Intro_06") end, 40000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_RA_Intro_06) end, 40000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-182.1, 281.3, -195.6), v(-166.5, 265.4, -240.2), 0, true, 0) end, 40000);
	
	Cutscene_Intro:action(function() Teleport_Sel_Army_Battle_Start(); BOOL_Sel_Army_In_Start_Position = true end, 40500);
	
	Cutscene_Intro:action(function() cam:move_to(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final, 4, false, 0) end, 41000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 45000);
	Cutscene_Intro:action(function() subtitles:clear() end, 45000);
	
	Cutscene_Intro:start();
end;


function Skip_Cutscene_Intro()
	cam:fade(true, 0);
	
	stop_sound(SFX_Rom_HB_RA_Intro_02);
	stop_sound(SFX_Rom_HB_RA_Intro_03);
	stop_sound(SFX_Rom_HB_RA_Intro_04);
	stop_sound(SFX_Rom_HB_RA_Intro_05);
	stop_sound(SFX_Rom_HB_RA_Intro_06);
	
	if not BOOL_Egy_Army_In_Start_Position then
		Teleport_Egy_Army_Battle_Start();
	end;
	
	if not BOOL_Sel_Army_In_Start_Position then
		Teleport_Sel_Army_Battle_Start();
	end;
		
	bm:callback(function() cam:fade(false, 0.5) end, 1000);
end;