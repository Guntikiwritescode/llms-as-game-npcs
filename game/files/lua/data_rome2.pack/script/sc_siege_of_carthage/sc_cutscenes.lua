


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

POS_Cam_Cutscene_Intro_Final = v(69.6, 64.2, -940.8);
Targ_Cam_Cutscene_Intro_Final = v(68.0, 41.7, -882.5);

SFX_Rom_HB_SC_Intro_01 = new_sfx("Play_Rom_HB_SC_Pre_01_1");
SFX_Rom_HB_SC_Intro_02 = new_sfx("Play_Rom_HB_SC_Pre_02_1");
SFX_Rom_HB_SC_Intro_03 = new_sfx("Play_Rom_HB_SC_Pre_03_1");
SFX_Rom_HB_SC_Intro_04 = new_sfx("Play_Rom_HB_SC_Pre_04_1");
SFX_Rom_HB_SC_Intro_05 = new_sfx("Play_Rom_HB_SC_Pre_05_1");


Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 							-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	47000, 										-- duration of cutscene in ms
	function() Start_Battle() end 				-- what to call when cutscene is finished
);

Cutscene_Intro:set_skippable(true, function() Skip_Cutscene_Intro() end);
Cutscene_Intro:set_skip_camera(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final);
-- Cutscene_Intro:set_debug();


function Play_Cutscene_Intro()

	Show_Car_Army(true);
	Teleport_Rom_Ships_Intro_Start();
	Teleport_Rom_Army_Intro_Start();
	
	local subtitles = Cutscene_Intro:subtitles();
	subtitles:set_alignment("bottom_centre");
	subtitles:clear();

	Cutscene_Intro:action(function() cam:move_to(v(644.0, 41.6, -365.8), v(594.1, 42.4, -328.1), 0, true, 25) end, 0);
	Cutscene_Intro:action(function() cam:move_to(v(644.0, 41.6, -365.8), v(594.1, 42.4, -328.1), 8, true, 23) end, 0);
	Cutscene_Intro:action(function() cam:fade(false, 0.5) end, 0);
	
	-- 22 June, 217BC
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.SC.Intro_01") end, 2500);

	Cutscene_Intro:action(function() subtitles:clear() end, 5500);
	
	-- Carthage had been subjugated by Rome since the conclusion of the Second Punic War.
	
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.SC.Pre_01") end, 6500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_SC_Intro_01) end, 6500);
		
	Cutscene_Intro:action(function() cam:move_to(v(-319.7, 108.7, 261.7), v(-363.3, 112.7, 306.3), 0, true, 25) end, 6500);
	Cutscene_Intro:action(function() cam:move_to(v(-319.7, 108.7, 261.7), v(-363.3, 112.7, 306.3), 5, true, 24) end, 6500);
	
	Cutscene_Intro:action(
		function()
			cache_position(SUnit_Car_25);
			cache_position(SUnit_Car_26);
			cache_position(SUnit_Car_27);
			cache_position(SUnit_Car_28);
			SUnit_Car_25.uc:teleport_to_location(v(-248, 3), 180, 19.6);
			SUnit_Car_26.uc:teleport_to_location(v(-248, 20), 180, 19.7);
			SUnit_Car_27.uc:teleport_to_location(v(-248, 37), 180, 19.7);
			SUnit_Car_28.uc:teleport_to_location(v(-248, 54), 180, 18.3);
		end, 
		7500
	);
	
	Cutscene_Intro:action(
		function()
			SUnit_Car_25.uc:goto_location(v(-248, -128));
			SUnit_Car_26.uc:goto_location(v(-248, -116));
			SUnit_Car_27.uc:goto_location(v(-248, -85));
			SUnit_Car_28.uc:goto_location(v(-248, -78));
		end, 
		7800
	);
	
	
	Cutscene_Intro:action(function() cam:move_to(v(-233.0, 10.9, -7.0), v(-257.3, 13.9, 31.2), 0, true, 35) end, 9500);
	Cutscene_Intro:action(function() cam:move_to(v(-233.0, 10.9, -7.0), v(-257.3, 13.9, 31.2), 5, true, 37) end, 9500);
	
	Cutscene_Intro:action(
		function()
			cache_position(SUnit_Car_04);
			cache_position(SUnit_Car_05);
			SUnit_Car_04.uc:teleport_to_location(v(-122, 75), 180, 16);
			SUnit_Car_05.uc:teleport_to_location(v(-122, 108), 180, 16);
		end, 
		10500
	);
	
	Cutscene_Intro:action(
		function() 
			SUnit_Car_04.uc:goto_location(v(-122, -40));
			SUnit_Car_05.uc:goto_location(v(-122, -40));
		end, 
		10700
	);
			
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 11500);
	Cutscene_Intro:action(function() subtitles:clear() end, 11500);
		
	-- For 50 years Carthage paid a crippling indemnity and submitted to Roman authority.
	
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.SC.Pre_02") end, 12500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_SC_Intro_02) end, 12500);
	
	Cutscene_Intro:action(function() cam:move_to(v(-100.7, 14.8, 54.7), v(-138.6, 18.8, 104.1), 0, true, 30) end, 12500);
	Cutscene_Intro:action(function() cam:move_to(v(-101.7, 14.8, 53.9), v(-139.7, 18.8, 103.3), 12, true, 30) end, 12500);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 18000);
	Cutscene_Intro:action(function() subtitles:clear() end, 18000);
	
	Cutscene_Intro:action(function() Move_Rom_Ships_Intro_Start() end, 18000);
	Cutscene_Intro:action(function() Move_Rom_Army_Intro_Start() end, 18000);
	
	-- By 151BC, the debt was paid. However Rome had her eye on Carthage's territory, and excuses were found to resume hostilities.
	
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.SC.Pre_03") end, 19000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_SC_Intro_03) end, 19000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-39.7, 2.3, -844.9), v(-60.8, 5.0, -786.1), 0, true, 20) end, 19000);
	Cutscene_Intro:action(function() bm:fade_volume(VOLUME_TYPE_SFX, 20, 0) end, 19000);
		
	Cutscene_Intro:action(function() cam:move_to(v(178.6, 5.2, -770.4), v(128.6, 7.6, -807.9), 0, true, 40) end, 25000);
	Cutscene_Intro:action(function() cam:move_to(v(178.4, 5.2, -775.0), v(125.1, 7.4, -802.8), 8, true, 38) end, 25000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 30000);
	Cutscene_Intro:action(function() subtitles:clear() end, 30000);	
	
	-- Carthage found itself under siege, but resisted Rome's attacks for two years.
	
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.SC.Pre_04") end, 31000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_SC_Intro_04) end, 31000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-573.0, 1.3, -644.7), v(-574.3, 8.8, -582.7), 0, true, 30) end, 31000);
	Cutscene_Intro:action(function() cam:move_to(v(-573.0, 1.3, -644.7), v(-574.3, 8.8, -582.7), 4, true, 29) end, 31000);
	
	Cutscene_Intro:action(function() bm:fade_volume(VOLUME_TYPE_SFX, 100, 4) end, 31000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-554.5, 5.4, -614.3), v(-579.1, -0.4, -671.5), 0, true, 40) end, 34500);
	Cutscene_Intro:action(function() cam:move_to(v(-554.5, 5.4, -614.3), v(-597.0, -1.4, -659.7), 10, true, 40) end, 34500);
	
	Cutscene_Intro:action(function() SUnit_Rom_01:teleport_to_start_location_offset(0, -32) end, 34500);
	Cutscene_Intro:action(function() SUnit_Rom_01:goto_start_location() end, 34700);
			
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 37000);
	Cutscene_Intro:action(function() subtitles:clear() end, 37000);	
	
	-- In 147BC Rome sent the popular young commander Scipio Aemilianus to end the war once and for all.
	
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.SC.Pre_05") end, 38000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_SC_Intro_05) end, 38000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-82.3, 5.7, -769.9), v(-51.3, 2.9, -793.8), 0, true, 0) end, 39500);
	Cutscene_Intro:action(function() cam:move_to(v(-86.9, 5.7, -781.9), v(-49.9, 2.8, -794.5), 6, true, 0) end, 39500);
	
	Cutscene_Intro:action(function() Teleport_Rom_Army_Battle_Start() end, 40000);
	
	Cutscene_Intro:action(function() cam:move_to(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final, 4, false, 0) end, 43000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 47000);
	Cutscene_Intro:action(function() subtitles:clear() end, 47000);	
	
	Cutscene_Intro:start();
end;


function Skip_Cutscene_Intro()
	cam:fade(true, 0);
	
	stop_sound(SFX_Rom_HB_SC_Intro_01);
	stop_sound(SFX_Rom_HB_SC_Intro_02);
	stop_sound(SFX_Rom_HB_SC_Intro_03);
	stop_sound(SFX_Rom_HB_SC_Intro_04);
	stop_sound(SFX_Rom_HB_SC_Intro_05);
	
	bm:fade_volume(VOLUME_TYPE_SFX, 100, 1);
	
	Teleport_Rom_Ships_Battle_Start();
	Teleport_Rom_Army_Battle_Start();
	
	bm:callback(function() cam:fade(false, 0.5) end, 1000);
end;



