


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
SFX_E3_Intro_02 = new_sfx("Play_Rom_HB_NI_E3_Intro_02_1");
SFX_E3_Intro_03 = new_sfx("Play_Rom_HB_NI_E3_Intro_03_1");
SFX_E3_Intro_04 = new_sfx("Play_Rom_HB_NI_Intro_04_1");
SFX_E3_Intro_05 = new_sfx("Play_Rom_HB_NI_E3_Intro_05_1");
SFX_E3_Intro_06 = new_sfx("Play_Rom_HB_NI_E3_Intro_06_1");
SFX_E3_Intro_07 = new_sfx("Play_Rom_HB_NI_E3_Intro_07_1");
SFX_E3_Intro_08 = new_sfx("Play_Rom_HB_NI_E3_Intro_08_1");
SFX_E3_Intro_09 = new_sfx("Play_Rom_HB_NI_E3_Intro_09_1");


POS_Cam_Cutscene_Intro_End = v(-71.89286804199219, 56.75508880615234, -934.2026977539063);
Targ_Cam_Cutscene_Intro_End = v(-26.25979614257813, 44.23145294189453, -893.2705078125);

Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 							-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	58000, 										-- duration of cutscene in ms
	function() Cutscene_Intro_End() end			-- what to call when cutscene is finished
);

Cutscene_Intro:set_skippable(true, function() Cutscene_Intro_Skipped() end);
Cutscene_Intro:set_skip_camera(POS_Cam_Cutscene_Intro_End, Targ_Cam_Cutscene_Intro_End);

function Play_Cutscene_Intro()
	local subtitles = Cutscene_Intro:subtitles();
	subtitles:set_alignment("bottom_centre");

	Cutscene_Intro:action(function() bm:cindy_playback("Script\\NI_Nile_Small\\Cutscene\\Nile.CindySceneManager", true) end, 0);
	Cutscene_Intro:action(function() cam:fade(false, 1) end, 0);
	
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_02) end, 800);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_02") end, 800);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 5600);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_03) end, 6600);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_03") end, 6600);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 17000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_04) end, 18000);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.Intro_04") end, 18000);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 24500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_05) end, 25500);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_05") end, 25500);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 31500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_06) end, 32500);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_06") end, 32500);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 35500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_07) end, 36500);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_07") end, 36500);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 40000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_08) end, 41000);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_08") end, 41000);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 49500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_09) end, 50500);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_09") end, 50500);
	
	Cutscene_Intro:start();
end;


function Cutscene_Intro_Skipped()
	cam:fade(true, 0);
	bm:stop_cindy_playback(true);
	
	bm:callback(function() cam:fade(false, 0.5) end, 500);
end;



function Cutscene_Intro_End()
	cam:move_to(POS_Cam_Cutscene_Intro_End,Targ_Cam_Cutscene_Intro_End, 0, true, 0);
	
	Start_Battle();
end;
