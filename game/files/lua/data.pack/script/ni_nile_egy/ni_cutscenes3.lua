


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
SFX_E3_Intro_10 = new_sfx("Play_Rom_HB_NI_E3_Intro_10_1");
SFX_E3_Intro_11 = new_sfx("Play_Rom_HB_NI_E3_Intro_11_1");
SFX_E3_Intro_13 = new_sfx("Play_Rom_HB_NI_E3_Intro_13_1");
SFX_E3_Intro_14 = new_sfx("Play_Rom_HB_NI_E3_Intro_14_1");
SFX_E3_Intro_15 = new_sfx("Play_Rom_HB_NI_E3_Intro_15_1");
SFX_E3_Intro_16 = new_sfx("Play_Rom_HB_NI_E3_Intro_16_1");


POS_Cam_Cutscene_Intro_End = v(-133.4432678222656, 149.2937927246094, -169.1509094238281);
Targ_Cam_Cutscene_Intro_End = v(-70.51242065429688, 106.0833587646484, -252.2497863769531);

Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 							-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	46000, 										-- duration of cutscene in ms
	function() Cutscene_Intro_End() end			-- what to call when cutscene is finished
);

Cutscene_Intro:set_skippable(true, function() Cutscene_Intro_Skipped() end);
Cutscene_Intro:set_skip_camera(POS_Cam_Cutscene_Intro_End, Targ_Cam_Cutscene_Intro_End);

function Play_Cutscene_Intro()
	local subtitles = Cutscene_Intro:subtitles();
	subtitles:set_alignment("bottom_centre");

	Cutscene_Intro:action(function() bm:cindy_playback("Script\\NI_Nile_Egy\\Cutscene\\Nile.CindySceneManager", true) end, 0);
	
	Cutscene_Intro:action(function() cam:fade(false, 1) end, 0);
	
	-- The Romans are attacking in force, but we hold an excellent defensive position on the hill. Maintain the high ground, and the advantage it offers, at all costs.
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_10) end, 1000);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_10") end, 1000);
	
	-- Our war elephants and scythed-chariots will smash through their front lines as they approach.
	Cutscene_Intro:action(function() subtitles:clear() end, 10300);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_11) end, 11300);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_11") end, 11300);
	
	-- Our ballistae will rain down the fires of Zeus-Amun upon their heads.
	Cutscene_Intro:action(function() subtitles:clear() end, 18500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_14) end, 19500);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_14") end, 19500);
	
	-- The Roman fleet attacks from the south. Beware, as they may disembark troops to bolster their land forces.
	Cutscene_Intro:action(function() subtitles:clear() end, 24600);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_15) end, 25600);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_15") end, 25600);
	
	-- However, our ships stand ready to intercept. Armed with ballistae and our finest archers, they are more than a match for the Roman fleet. Our first priority should be to send them forwards.
	Cutscene_Intro:action(function() subtitles:clear() end, 32000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_E3_Intro_16) end, 33000);
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.NI.E3_Intro_16") end, 33000);
	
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