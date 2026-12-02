-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-- Battle of E3_Carthage -- <authorname>
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

battle_name = "E3_Carthage"

system.ClearRequiredFiles();

package.path = package.path .. ";data/Script/" .. battle_name .. "/?.lua"

--require "Scripting_Library_Header";
require "lua_scripts.Battle_Script_Header";

bm = battle_manager:new(empire_battle:new()); --set to true to enable debug output

subtitles = bm:subtitles();
subtitles:clear();
cam = bm:camera();

bm:out("==============");
bm:out("==============");
bm:out("==============");
bm:out("Script started: Battle of " .. battle_name);
bm:out("==============");

require "E3_Common";
require "E3_Armies";
require "E3_West";
require "E3_Town";
require "E3_Effects";
require "E3_Scripted_Audio";
require "E3_Patrol_Managers";
require "E3_Boats";

-----------------------------------------------------------
-- Script Start
-----------------------------------------------------------

bm:set_music_auto_playback(false);

POS_play_sound = v(0, 0);

cam:fade(true, 0.0);

bm:register_phase_change_callback("Deployment", function() Deployment_Phase() end);
bm:setup_battle(function() Start_Battle() end);

function Deployment_Phase()
	bm:out("Deployment phase is being called");
	
	-- specific seed for the RN generator
	math.randomseed(284961);
	
	Start_Initial_Effects();
	
	bm:set_volume(VOLUME_TYPE_SFX, 0);
	bm:set_volume(VOLUME_TYPE_VO, 0);
	bm:set_volume(VOLUME_TYPE_MUSIC, 100);

	-- Set all ships to loose formation
	Unitcontroller_Rom_01_All:loose_formation(true);
	SUnit_Rom_Harbour_01.uc:loose_formation(true);
	SUnit_Rom_Harbour_02.uc:loose_formation(true);
	SUnit_Rom_Harbour_03.uc:loose_formation(true);
	
	-- Roman attackers on beach onto palisades
	SUnit_Rom_Beach_01.uc:occupy_zone(v(-216, -260), true);
	SUnit_Rom_Beach_02.uc:occupy_zone(v(-216, -318), true);
	SUnit_Rom_Beach_03.uc:occupy_zone(v(-370, -418), true);
	SUnit_Rom_Beach_04.uc:loose_formation(false);
	SUnit_Rom_Beach_04.uc:occupy_zone(v(-308, -374), true);
	SUnit_Rom_Beach_05.uc:loose_formation(false);
	SUnit_Rom_Beach_05.uc:occupy_zone(v(-278, -346), true);
	SUnit_Rom_Beach_06.uc:occupy_zone(v(-408, -464), true);
	

	-- Carthaginian defenders onto walls
	SUnit_Car_Wall_01.uc:occupy_zone(v(0, -215), true);
	SUnit_Car_Wall_02.uc:occupy_zone(v(-40, -176), true);
	SUnit_Car_Wall_03.uc:occupy_zone(v(-140, -147), true);
	SUnit_Car_Wall_04.uc:occupy_zone(v(-235, -147), true);
	SUnit_Car_Wall_05.uc:occupy_zone(v(-410, -181), true);
	SUnit_Car_Wall_06.uc:occupy_zone(v(-488, -263), true);
	SUnit_Car_Wall_07.uc:occupy_zone(v(-535, -310), true);	
	SUnit_Car_Wall_08.uc:occupy_zone(v(-606, -327), true);
	SUnit_Car_Wall_09.uc:occupy_zone(v(-690, -327), true);	
	SUnit_Car_Wall_10.uc:occupy_zone(v(-775, -300), true);
	SUnit_Car_Wall_11.uc:occupy_zone(v(-330, -147), true);
		
	Hide_Elephants();
	
	bm:end_current_battle_phase();
end;


function Set_Up_Armies()
	-- Set Roman melee ammo to zero (no pilums)	
	SUnit_Rom_Main_01.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_04.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_05.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_06.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_07.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_08.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_09.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_10.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_12.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_13.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_14.unit:set_current_ammo_unary(0);
	SUnit_Rom_Main_15.unit:set_current_ammo_unary(0);
	
	-- Make Romans fearless
	Unitcontroller_Rom_01_All:morale_behavior_fearless();
	Unitcontroller_Rom_02_All:morale_behavior_fearless();

	-- Romans cant take too many casualties
	Limit_Roman_Casualties_Start()
	
	-- Turn on fire at will on all units
	Unitcontroller_Rom_01_All:fire_at_will(true);
	Unitcontroller_Rom_02_All:fire_at_will(true);
	Unitcontroller_Car_All:fire_at_will(true);

	-- And then off again for Carthaginian artillery
	SUnit_Car_Art_01.uc:fire_at_will(false);
	SUnit_Car_Art_02.uc:fire_at_will(false);
	SUnit_Car_Art_03.uc:fire_at_will(false);
	SUnit_Car_Art_04.uc:fire_at_will(false);
	
	-- Cavalry invulnerable	
	SUnit_Rom_West_13.uc:set_invincible(true);
	SUnit_Rom_West_14.uc:set_invincible(true);
	SUnit_Rom_West_15.uc:set_invincible(true);
	SUnit_Rom_West_16.uc:set_invincible(true);
	
	-- Set up wall defenders
	SUnit_Car_Wall_01.uc:morale_behavior_fearless();
	SUnit_Car_Wall_02.uc:morale_behavior_fearless();
	SUnit_Car_Wall_03.uc:morale_behavior_fearless();
	SUnit_Car_Wall_04.uc:morale_behavior_fearless();
	SUnit_Car_Wall_05.uc:morale_behavior_fearless();
	
	unit_max_casualties(SUnit_Car_Wall_03, 0.8);
	unit_max_casualties(SUnit_Car_Wall_04, 0.8);
end;


function Limit_Roman_Casualties_Start()
	unit_max_casualties(SUnit_Rom_Main_01, 0.7);
	unit_max_casualties(SUnit_Rom_Main_02, 0.6);
	unit_max_casualties(SUnit_Rom_Main_03, 0.5);
	unit_max_casualties(SUnit_Rom_Main_04, 0.6);
	unit_max_casualties(SUnit_Rom_Main_05, 0.7);
	unit_max_casualties(SUnit_Rom_Main_06, 0.6);
	unit_max_casualties(SUnit_Rom_Main_07, 0.65);
	unit_max_casualties(SUnit_Rom_Main_08, 0.55);
	unit_max_casualties(SUnit_Rom_Main_09, 0.5);
	unit_max_casualties(SUnit_Rom_Main_10, 0.55);
	unit_max_casualties(SUnit_Rom_Main_11, 0.5);
	unit_max_casualties(SUnit_Rom_Main_12, 0.6);
	unit_max_casualties(SUnit_Rom_Main_13, 0.65);
	unit_max_casualties(SUnit_Rom_Main_14, 0.5);
	unit_max_casualties(SUnit_Rom_Main_15, 0.65);

	unit_max_casualties(SUnit_Rom_Beach_01, 0.6);
	unit_max_casualties(SUnit_Rom_Beach_02, 0.6);
	unit_max_casualties(SUnit_Rom_Beach_03, 0.6);
	unit_max_casualties(SUnit_Rom_Beach_04, 0.6);
	unit_max_casualties(SUnit_Rom_Beach_05, 0.6);
	unit_max_casualties(SUnit_Rom_Beach_06, 0.6);
end;


function Limit_Roman_Casualties_Town()
	unit_max_casualties(SUnit_Rom_Main_01, 0.55);
	unit_max_casualties(SUnit_Rom_Main_02, 0.4);
	unit_max_casualties(SUnit_Rom_Main_03, 0.45);
	unit_max_casualties(SUnit_Rom_Main_04, 0.4);
	unit_max_casualties(SUnit_Rom_Main_05, 0.55);
	unit_max_casualties(SUnit_Rom_Main_06, 0.45);
	unit_max_casualties(SUnit_Rom_Main_07, 0.45);
	unit_max_casualties(SUnit_Rom_Main_08, 0.5);
	unit_max_casualties(SUnit_Rom_Main_09, 0.45);
	unit_max_casualties(SUnit_Rom_Main_10, 0.45);
	unit_max_casualties(SUnit_Rom_Main_11, 0.45);
	unit_max_casualties(SUnit_Rom_Main_12, 0.5);
	unit_max_casualties(SUnit_Rom_Main_13, 0.4);
	unit_max_casualties(SUnit_Rom_Main_14, 0.45);
	unit_max_casualties(SUnit_Rom_Main_15, 0.4);

	unit_max_casualties(SUnit_Rom_Beach_01, 0.5);
	unit_max_casualties(SUnit_Rom_Beach_02, 0.5);
	unit_max_casualties(SUnit_Rom_Beach_03, 0.5);
	unit_max_casualties(SUnit_Rom_Beach_04, 0.5);
	unit_max_casualties(SUnit_Rom_Beach_05, 0.5);
end;


function Start_Battle()	
	bm:out("Battle is Starting");
	
	Set_Up_Armies();
	
	Prepare_For_Intro_Movie();
end;


function Prepare_For_Intro_Movie()
	-- steal focus and hide ui
	bm:enable_cinematic_camera(true);
	bm:steal_input_focus();
	bm:enable_cinematic_ui(true, false, false);
	
	cam:move_to(v(145.5, -4.3, -965.7), v(145, 2, -958.8), 0, false, 0);
	
	bm:callback(function() Play_Intro_Movie() end, 1500);
end;


function Play_Intro_Movie()
	BOOL_Senate_Intro_Is_Playing = true;
	
	local movie_name = "RomeII_Senators_Movie.ca_vp8";
	
	bm:out("Playing movie " .. movie_name);
	bm:play_music("music_R2_Placeholder_A");
	bm:play_movie(movie_name, false);
	
	
	bm:modify_battle_speed(0.5);
	
	-- lairy bit of script to make the scene end after 48100ms
	bm:callback(
		function()
			bm:modify_battle_speed(1);
			bm:callback(function() Intro_Movie_Has_Finished(false) end, 100, "Senate_Movie");
		end,
		24000,
		"Senate_Movie"
	);
		
	--bm:callback(function() Intro_Movie_Has_Finished(false) end, 48100, "Senate_Movie_Is_Playing");
	
	bm:callback(function() CheckIfMovieFinished() end, 100);
	--Intro_Movie_Has_Finished();
end;


BOOL_Test = false;


-- Checks if movie played every second, once finishes calls intro movie has finished function
function CheckIfMovieFinished()
	local movie_playing_poll_frequency = 100;	--check if movie played once a second
	bm:callback(
		function()
			local is_movie_playing = bm:is_movie_playing();
			
			if not BOOL_Test then
				bm:out("is_movie_playing is " .. tostring(is_movie_playing));
				BOOL_Test = true;
			end;
			
			if is_movie_playing then
				CheckIfMovieFinished();
			else
				bm:out("Skipping senate movie");
				Intro_Movie_Has_Finished(true);
			end;
		end,
		movie_playing_poll_frequency,
		"Senate_Movie"
	);
end;


function Intro_Movie_Has_Finished(was_skipped)
	if not BOOL_Senate_Intro_Is_Playing then
		return;
	end;
	
	bm:out("Intro movie has finished");
	bm:remove_process("Senate_Movie");
	
	bm:modify_battle_speed(1);
	
	BOOL_Senate_Intro_Is_Playing = false;
	
	Fade_Volume(bm, VOLUME_TYPE_SFX, 0, 100, 1);
	Fade_Volume(bm, VOLUME_TYPE_VO, 0, 100, 1);
	
	if was_skipped then
		bm:out("Senate movie was skipped, killing music immediately");
		bm:stop_music_custom_fade(0);
		bm:play_music("music_R2_Placeholder_B");
	else
		bm:out("Senate movie was not skipped, killing music in a bit");
		bm:callback(
			function() 
				bm:play_music("music_R2_Placeholder_B") 
			end, 
			800
		);
	end;
	
	Play_Boat_Intro_Cutscene();	
end;	


intro_sound = new_sfx("INTRO");

function Play_Boat_Intro_Cutscene()
	bm:out("Playing boat intro cutscene");
	
	cam:fade(false, 0.5);
	
	Launch_Beach_Invasion();
	Start_Roman_West_Assault();
	
	BOOL_Boat_Intro_Is_Playing = true;
	
	bm:steal_escape_key();
	
	bm:callback(function() play_sound(POS_play_sound, intro_sound) end, 19800, "Boat_Cutscene");

	bm:cindy_playback_no_camera("Script\\E3_Carthage\\cinematics\\intro\\Intro_Char.xml", true); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\intro\\Intro_01.xml", false); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\intro\\Intro_02.xml", false); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\intro\\Intro_03.xml", false); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\intro\\Intro_04.xml", false); 
	bm:cindy_playback("Script\\E3_Carthage\\cinematics\\intro\\Intro_05.xml", false, true);
	
	bm:callback(function() End_Boat_Intro_Cutscene(false) end, 32000, "Boat_Cutscene");
end;


POS_Final_Cam = v(-52.3, 18.5, -358.8);
Targ_Final_Cam = v(-47.5, 2, -671.3);

function End_Boat_Intro_Cutscene(was_skipped)
	bm:out("Ending boat intro cutscene");
	
	BOOL_Boat_Intro_Is_Playing = false;
	bm:release_escape_key();
	
	bm:remove_process("Boat_Cutscene");
	
	if was_skipped then
		cam:fade(true, 0);
		
		bm:callback(
			function() 
				bm:stop_cindy_playback(true);
				bm:stop_cindy_playback_no_camera(true);
						
				stop_sound(intro_sound);
		
				cam:move_to(Targ_Final_Cam, POS_Final_Cam, 0, false, 0);
			end,
			100
		);
		
		bm:callback(
			function() 
				cam:fade(false, 1);
				bm:enable_cinematic_camera(false);
				bm:enable_cinematic_ui(false, true, false);
				bm:enable_cinematic_ui(true, true, false);
				bm:release_input_focus();
			end, 
			500
		);
	else
		cam:move_to(v(-80.4, 3.3, -583.1), v(-81.3, 4.5, -574.0), 0, false, 30);
		cam:move_to(v(-83.5, 6.5, -564), v(-84.4, 7.7, -554.9), 3, true, 32);
		bm:callback(function() cam:move_to(Targ_Final_Cam, POS_Final_Cam, 5, false, 0) end, 2500);
			
		bm:callback(
			function()
				bm:enable_cinematic_camera(false);
				bm:enable_cinematic_ui(false, true, false);
				bm:enable_cinematic_ui(true, true, false);
				bm:release_input_focus();
			end,
			6500
		);
	end;
	
	-- Start Carthaginian artillery (turns off fire at will)
	Start_Car_Artillery();

	--bm:callback(function() Launch_Projectile_At_Carthaginian_Tower() end, 10000);
end;

	
	
function Hide_Elephants()
	SUnit_Car_Ele_01.uc:change_enabled(false);
	SUnit_Car_Ele_01.uc:set_invisible_to_all(true);
end;


function Show_Elephants()
	SUnit_Car_Ele_01.uc:change_enabled(true);
	SUnit_Car_Ele_01.uc:set_invisible_to_all(false);
end;



POS_Rom_Main_01_Beach_Tripwire_A = v(-233, -365);
POS_Rom_Main_01_Beach_Tripwire_B = v(-253, -377);

function Launch_Beach_Invasion()
	local Iter_Rom_Main_01_Waypoints_Sea = iterator:new({v(-173, -440)});
	
	local Loc_Rom_Main_01_Lower_Beach_01 = location:new(v(-235.8, -340.5), r_to_d(-0.496), 10.6);
	local Loc_Rom_Main_01_Lower_Beach_02 = location:new(v(-246, -273.3), r_to_d(0.15), 17.95);
	local Iter_Rom_Main_01_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_01_Lower_Beach_01, Loc_Rom_Main_01_Lower_Beach_02});
	
	Beach_Ship(bm, SUnit_Rom_Main_01, Iter_Rom_Main_01_Waypoints_Sea, Iter_Rom_Main_01_Waypoints_Lower_Beach, function() Roman_General_Use_Siege_Tower() end);
	
	bm:watch(
		function() 
			return has_crossed_line(POS_Rom_Main_01_Beach_Tripwire_A, POS_Rom_Main_01_Beach_Tripwire_B, SUnit_Rom_Main_01.unit:position())
		end, 
		0, 
		function()
			PM_Rom_Beach_04_Lower_Beach:start();
			PM_Rom_Beach_05_Lower_Beach:start();
			bm:callback(function() Prepare_Mid_Beach_Attack() end, 10000);
		end
	);
	
	
	
	local Loc_Rom_Main_02_Lower_Beach_01 = location:new(v(-444.5,-465.5), r_to_d(0.17), 11.4);
	local Loc_Rom_Main_02_Lower_Beach_02 = location:new(v(-336.49,-306.42), r_to_d(0.794), 11.73);
	local Loc_Rom_Main_02_Lower_Beach_03 = location:new(v(-237.7,-291.8), r_to_d(0.143), 22.5);
	local Iter_Rom_Main_02_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_02_Lower_Beach_01, Loc_Rom_Main_02_Lower_Beach_02, Loc_Rom_Main_02_Lower_Beach_03});

	local Iter_Rom_Main_02_Waypoints_Sea = iterator:new({v(-323, -573)});
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_02, Iter_Rom_Main_02_Waypoints_Sea, Iter_Rom_Main_02_Waypoints_Lower_Beach, nil)
		end,
		100--0
	);
	
	
	
	local Loc_Rom_Main_03_Lower_Beach_01 = location:new(v(-356.387,-353.534), r_to_d(-0.364), 8.4);
	local Loc_Rom_Main_03_Lower_Beach_02 = location:new(v(-261.37,-270.08), r_to_d(0.137), 21.85);
	local Iter_Rom_Main_03_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_03_Lower_Beach_01, Loc_Rom_Main_03_Lower_Beach_02});
	
	local Iter_Rom_Main_03_Waypoints_Sea = iterator:new({v(-268, -509)});
	
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_03, Iter_Rom_Main_03_Waypoints_Sea, Iter_Rom_Main_03_Waypoints_Lower_Beach, nil)
		end,
		100--0
	);

	
	
	local Loc_Rom_Main_04_Lower_Beach_01 = location:new(v(-258, -310), r_to_d(-0.673), 9.26);
	local Loc_Rom_Main_04_Lower_Beach_02 = location:new(v(-212.19,-278.073), r_to_d(0.21), 22.88);
	local Iter_Rom_Main_04_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_04_Lower_Beach_01, Loc_Rom_Main_04_Lower_Beach_02});

	local Iter_Rom_Main_04_Waypoints_Sea = iterator:new({v(-246, -473)});
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_04, Iter_Rom_Main_04_Waypoints_Sea, Iter_Rom_Main_04_Waypoints_Lower_Beach, nil)
		end,
		100--00
	);
	
	

	local Loc_Rom_Main_05_Lower_Beach_01 = location:new(v(-150.726,-318.827), r_to_d(0.099), 10.84);
	local Loc_Rom_Main_05_Lower_Beach_02 = location:new(v(-130.963,-288.28), r_to_d(-0.079), 17);
	local Iter_Rom_Main_05_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_05_Lower_Beach_01, Loc_Rom_Main_05_Lower_Beach_02});
	
	local Iter_Rom_Main_05_Waypoints_Sea = iterator:new({v(-108, -400)});
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_05, Iter_Rom_Main_05_Waypoints_Sea, Iter_Rom_Main_05_Waypoints_Lower_Beach, nil)
		end,
		500--0
	);
	

	
	
	local Loc_Rom_Main_06_Lower_Beach_01 = location:new(v(-65, -290), r_to_d(-0.272761), 40.5);
	local Iter_Rom_Main_06_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_06_Lower_Beach_01});
	
	local Iter_Rom_Main_06_Waypoints_Sea = iterator:new({v(-44, -370)});
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_06, Iter_Rom_Main_06_Waypoints_Sea, Iter_Rom_Main_06_Waypoints_Lower_Beach, function() SUnit_Rom_Main_06.uc:occupy_zone(v(-85, -270), true) end)
		end,
		500--0
	);
	
	
	
	local Loc_Rom_Main_07_Lower_Beach_01 = location:new(v(-246.74,-402.16), r_to_d(0.9), 11.71);
	local Loc_Rom_Main_07_Lower_Beach_02 = location:new(v(-145.945,-296.68), r_to_d(1.2), 15.86, false);
	local Loc_Rom_Main_07_Lower_Beach_03 = location:new(v(-64.48,-234.787), r_to_d(0.727), 20.5, false);
	local Iter_Rom_Main_07_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_07_Lower_Beach_01, Loc_Rom_Main_07_Lower_Beach_02, Loc_Rom_Main_07_Lower_Beach_03});	
	
	local Iter_Rom_Main_07_Waypoints_Sea = iterator:new({v(-450, -885)});
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_07, Iter_Rom_Main_07_Waypoints_Sea, Iter_Rom_Main_07_Waypoints_Lower_Beach, function() SUnit_Rom_Main_07.uc:change_fatigue_amount(0.1) end)
		end,
		300--0
	);
	
	

	local Loc_Rom_Main_08_Lower_Beach_01 = location:new(v(-246.74,-402.16), r_to_d(0.9), 11.71);	
	local Loc_Rom_Main_08_Lower_Beach_02 = location:new(v(-145.945,-296.68), r_to_d(1.2), 15.86, false);
	local Loc_Rom_Main_08_Lower_Beach_03 = location:new(v(-47.67,-249.74), r_to_d(0.727), 20.5, false);
	local Iter_Rom_Main_08_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_08_Lower_Beach_01, Loc_Rom_Main_08_Lower_Beach_02, Loc_Rom_Main_08_Lower_Beach_03});
	
	local Iter_Rom_Main_08_Waypoints_Sea = iterator:new({v(-430, -855)});	
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_08, Iter_Rom_Main_08_Waypoints_Sea, Iter_Rom_Main_08_Waypoints_Lower_Beach, function() SUnit_Rom_Main_08.uc:change_fatigue_amount(0.1) end)
		end,
		300--0
	);
	
	
	
	
	local Loc_Rom_Main_09_Lower_Beach_01 = location:new(v(-405.26,-512.12), r_to_d(0.315), 12.46, false);
	local Loc_Rom_Main_09_Lower_Beach_01 = location:new(v(-375,-474), r_to_d(0.315), 12.46, false);
	local Loc_Rom_Main_09_Lower_Beach_02 = location:new(v(-171.546,-343.98), r_to_d(1.1), 15.7);
	local Loc_Rom_Main_09_Lower_Beach_03 = location:new(v(-30.85,-264.69), r_to_d(0.727), 20.5, false);
	local Iter_Rom_Main_09_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_09_Lower_Beach_01, Loc_Rom_Main_09_Lower_Beach_02, Loc_Rom_Main_09_Lower_Beach_03});
	
	local Iter_Rom_Main_09_Waypoints_Sea = iterator:new({v(-235, -639), v(-331, -585)});
	
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_09, Iter_Rom_Main_09_Waypoints_Sea, Iter_Rom_Main_09_Waypoints_Lower_Beach, nil)
		end,
		300--0
	);

	
	
	local Loc_Rom_Main_10_Lower_Beach_01 = location:new(v(-337.94,-456.36), r_to_d(-0.447), 21.8);
	local Loc_Rom_Main_10_Lower_Beach_02 = location:new(v(-341.5,-345), r_to_d(0.23), 16.28);
	local Loc_Rom_Main_10_Lower_Beach_03 = location:new(v(-288,-266.65), r_to_d(0.097), 27.5);
	local Iter_Rom_Main_10_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_10_Lower_Beach_01, Loc_Rom_Main_10_Lower_Beach_02, Loc_Rom_Main_10_Lower_Beach_03});
	
	local Iter_Rom_Main_10_Waypoints_Sea = iterator:new({v(-278, -538)});
	bm:callback(
		function() 								
			Beach_Ship(bm, SUnit_Rom_Main_10, Iter_Rom_Main_10_Waypoints_Sea, Iter_Rom_Main_10_Waypoints_Lower_Beach, nil)
		end,
		300--0
	);
	
	
	local Loc_Rom_Main_11_Lower_Beach_01 = location:new(v(-237, -392), 0, 22.5);
	local Loc_Rom_Main_11_Lower_Beach_02 = location:new(v(-192.487,-310.12), r_to_d(0.064), 10.1);
	local Loc_Rom_Main_11_Lower_Beach_03 = location:new(v(-186.52,-288.39), r_to_d(0.2), 28.8);
	local Iter_Rom_Main_11_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_11_Lower_Beach_01, Loc_Rom_Main_11_Lower_Beach_02, Loc_Rom_Main_11_Lower_Beach_03});
	
	local Iter_Rom_Main_11_Waypoints_Sea = iterator:new({v(-205, -474)});
	bm:callback(
		function()
			Beach_Ship(
				bm, 
				SUnit_Rom_Main_11, 
				Iter_Rom_Main_11_Waypoints_Sea, 
				Iter_Rom_Main_11_Waypoints_Lower_Beach,
				nil
			)
		end,
		300--0
	);
	
	
	local Loc_Rom_Main_12_Lower_Beach_01 = location:new(v(-150.726,-318.827), r_to_d(0.099), 10.84);
	local Loc_Rom_Main_12_Lower_Beach_02 = location:new(v(-155.33,-293.37), r_to_d(0.093), 32.3);
	local Iter_Rom_Main_12_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_12_Lower_Beach_01, Loc_Rom_Main_12_Lower_Beach_02});
	
	local Iter_Rom_Main_12_Waypoints_Sea = iterator:new({v(-135, -423)});
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_12, Iter_Rom_Main_12_Waypoints_Sea, Iter_Rom_Main_12_Waypoints_Lower_Beach, nil)
		end,
		300--0
	);					
	
	
	
	local Loc_Rom_Main_13_Lower_Beach_01 = location:new(v(-45.3872,-278.237), r_to_d(0.364608), 22.4402);
	local Iter_Rom_Main_13_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_13_Lower_Beach_01});
	
	local Iter_Rom_Main_13_Waypoints_Sea = iterator:new({v(-19, -354)});
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_13, Iter_Rom_Main_13_Waypoints_Sea, Iter_Rom_Main_13_Waypoints_Lower_Beach, nil)
		end,
		300--0
	);

	

	
	
	
	local Loc_Rom_Main_14_Lower_Beach_01 = location:new(v(-356, -325), r_to_d(0.69), 13.7);
	local Loc_Rom_Main_14_Lower_Beach_02 = location:new(v(-249.52, -228.15), r_to_d(0.15), 20.5);
	local Iter_Rom_Main_14_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_14_Lower_Beach_01, Loc_Rom_Main_14_Lower_Beach_02});

	local Iter_Rom_Main_14_Waypoints_Sea = iterator:new({v(-417, -821)});
	bm:callback(
		function()	
			Beach_Ship(bm, SUnit_Rom_Main_14, Iter_Rom_Main_14_Waypoints_Sea, Iter_Rom_Main_14_Waypoints_Lower_Beach, function() SUnit_Rom_Main_14.uc:change_fatigue_amount(0.1) end)
		end, 
		500--0
	);
	

	
	local Loc_Rom_Main_15_Lower_Beach_01 = location:new(v(-356, -325), r_to_d(0.69), 13.7);
	local Loc_Rom_Main_15_Lower_Beach_02 = location:new(v(-227.275, -231.5), r_to_d(0.15), 20.5);
	local Iter_Rom_Main_15_Waypoints_Lower_Beach = iterator:new({Loc_Rom_Main_15_Lower_Beach_01, Loc_Rom_Main_15_Lower_Beach_02});
			
	local Iter_Rom_Main_15_Waypoints_Sea = iterator:new({v(-400, -787)});
	bm:callback(
		function()
			Beach_Ship(bm, SUnit_Rom_Main_15, Iter_Rom_Main_15_Waypoints_Sea, Iter_Rom_Main_15_Waypoints_Lower_Beach, function() SUnit_Rom_Main_15.uc:change_fatigue_amount(0.1) end)
		end,
		500--0
	);
	
	-- Roman missile ships
	bm:callback(
		function()
			bm:out("Advancing siege ships");
			Advance_Roman_Siege_Ships()
		end,
		10000
	);
end;


function Allow_Breach_Point_To_Partially_Collapse()
	bm:out("Allowing breach point to partially collapse");

	Building_Wall_Breach_Point_02:change_is_destructible(true);
	bm:remove_process("Breach_Point_HP_Watch");
	
	bm:watch(function() return Building_Wall_Breach_Point_02:health() < 0.3 end, 0, function() Building_Wall_Breach_Point_02:change_is_destructible(false) end, "Breach_Point_HP_Watch");
end;



--
-- Roman General getting onto wall
-- 

function Roman_General_Use_Siege_Tower()

	bm:out("Roman_General_Use_Siege_Tower() called");
	
	-- safe mode, onager strikes shouldn't hit near towers
	BOOL_Dont_Risk_Hitting_Siege_Tower = true;

	Use_Siege_Tower(
						bm,
						SUnit_Rom_Main_01,
						Siege_Tower_01, 
						Building_Wall_Dock_Point_Main, 
						function() Roman_General_Is_On_Wall() end,
						function() 
							SUnit_Car_Wall_11.uc:attack_unit(SUnit_Rom_Beach_05.unit, true, true);
							Advance_Romans_To_Upper_Beach(); 
							Allow_Breach_Point_To_Partially_Collapse(); 
							Ranged_Move_Near_Wall();
						end
					);
						
	bm:callback(function() Roman_Second_Use_East_Siege_Tower() end, 25000);
		
	bm:watch(function() return Siege_Tower_01:position():distance_xz(Building_Wall_Dock_Point_Main:position()) < 23 end, 0, function() Play_Scipio_Siege_Tower_Speech() end);
end;

function Play_Scipio_Siege_Tower_Speech()
	local scipio_pos = SUnit_Rom_Main_01.unit:position_of_officer();

	bm:out("Play_Scipio_Siege_Tower_Speech() called, position of Scipio is " .. v_to_s(scipio_pos));
	
	local TOWER_SOUND = new_sfx("TOWER");

	play_sound(scipio_pos, TOWER_SOUND);
    SUnit_Rom_Main_01.unit:play_anim_for_captain("GENERAL_SPEECH_1", false);
end;


function Roman_General_Is_On_Wall()

	bm:out("Roman_General_Is_On_Wall() called");
		
	SUnit_Rom_Main_01.uc:attack_unit(SUnit_Car_Wall_04.unit, true, true);
	SUnit_Car_Wall_04.uc:attack_unit(SUnit_Rom_Main_01.unit, true, true);
	
	-- wait a short while before allowing the wall unit to rout (they tend to break pretty quick otherwise)
	unit_max_casualties(SUnit_Car_Wall_04, 0);
	bm:callback(
		function()
			SUnit_Car_Wall_04.uc:morale_behavior_default();
			kill_on_rout(bm, SUnit_Car_Wall_04);
		end,
		15000
	);
	
	-- wait before allowing the ground ranged defeders to fire
	SUnit_Car_Main_04.uc:fire_at_will(true);
	SUnit_Car_Main_05.uc:fire_at_will(true);
	SUnit_Car_Mid_04.uc:fire_at_will(true)
		
	bm:watch(function() return unit_proportion_alive(SUnit_Car_Wall_04.unit) < 0.7 end, 0, function() SUnit_Car_Wall_04.uc:morale_behavior_rout() end);
	bm:watch(function() return is_routing_or_dead(SUnit_Car_Wall_04.unit) end, 0, function() Roman_General_Takes_Wall() end);
end;


function Roman_General_Takes_Wall()

	bm:out("Roman_General_Takes_Wall() called");
		
	BOOL_Roman_General_Has_Taken_Wall = true;
	
	Start_East_Effects_Phase_1();
		
	SUnit_Rom_Main_01.uc:halt();
	
	bm:callback(function() SUnit_Car_Wall_11.uc:morale_behavior_rout() end, 5000);
	
	bm:callback(function() Start_Town_Entry() end, 10000);
	bm:callback(function() Breach_Wall() end, 20000);
	
	Send_Boats_Into_Harbour();
end;


--
-- Roman Second getting onto wall
-- 


function Roman_Second_Use_East_Siege_Tower()
	bm:out("Roman_Second_Use_East_Siege_Tower() called");
		
	Use_Siege_Tower(
						bm,
						SUnit_Rom_Main_05,
						Siege_Tower_02, 
						Building_Wall_Dock_Point_East, 
						function() Roman_Second_Is_On_Wall() end,
						function() Advance_Romans_To_Upper_Beach_East() end
					);
end;


BOOL_Roman_Second_Is_On_Wall = false;

function Roman_Second_Is_On_Wall()

	bm:out("Roman_Second_Is_On_Wall() called");
		
	BOOL_Roman_Second_Is_On_Wall = true;
	
	SUnit_Rom_Main_05.uc:attack_unit(SUnit_Car_Wall_03.unit, true, true);
	SUnit_Car_Wall_03.uc:attack_unit(SUnit_Rom_Main_05.unit, true, true);
	
	Try_To_End_Roman_Second_Fight_On_Wall();
end;


function Try_To_End_Roman_Second_Fight_On_Wall()
	if BOOL_Roman_Second_Is_On_Wall and BOOL_Wall_Is_Breached then	
		bm:callback(function() End_Roman_Second_Fight_On_Wall() end, 10000);
	end;
end;


function End_Roman_Second_Fight_On_Wall()
	bm:out("Ending Roman Second's fight on wall");
	
	SUnit_Car_Wall_03.uc:morale_behavior_default();
	unit_max_casualties(SUnit_Car_Wall_03, 0);
end;


--
-- Wall Breach
-- 


BOOL_Wall_Is_Breached = false;
Cached_Wall_Health = 0;

function Breach_Wall()	
	bm:remove_process("Breach_Point_HP_Watch");
	
	-- Move Dock St. Troops into position
	SUnit_Rom_Dock_St_02.uc:goto_location_angle_width(v(-46.14, -228.37), r_to_d(0.75), 17.8, true);
	SUnit_Rom_Dock_St_03.uc:goto_location_angle_width(v(-30.92, -242.55), r_to_d(0.75), 17.8, true);
	SUnit_Rom_Dock_St_07.uc:goto_location_angle_width(v(-64.15, -200.12), r_to_d(0.74), 36.1, true);
	bm:callback(function() SUnit_Rom_Dock_St_Arch_01.uc:goto_location_angle_width(v(-73.23, -206.78), r_to_d(0.74), 41.3, true) end, 5000);
	
	-- Get all boats to target the breachable wall section
	SUnit_Rom_Harbour_01.uc:attack_building(Building_Wall_Breach_Point_02);
	
	Building_Wall_Breach_Point_02:change_is_destructible(true);
	
	Cached_Wall_Health = Building_Wall_Breach_Point_01:health();
	
	bm:watch(function() return Building_Wall_Breach_Point_02:health() < Cached_Wall_Health end, 0, function() Building_Wall_Breach_Point_02:destroy() end);
	
	-- remove this eventually
	--bm:callback(function() bm:out("Forceably breaching wall"); Building_Wall_Breach_Point_02:destroy() end, 10000);
	
	bm:watch(function() return Building_Wall_Breach_Point_02:health() < 0.1 end, 0, function() Wall_Is_Breached() end);
end;


BOOL_Roman_Second_Has_Finished_On_Wall = false;

function Wall_Is_Breached()
	bm:out("Wall is breached");

	BOOL_Wall_Is_Breached = true;
	
	Try_To_End_Roman_Second_Fight_On_Wall();
	
	Boats_Fire_Inside_City_01();
	
	SUnit_Car_Wall_01.uc:morale_behavior_rout();
	bm:callback(function() SUnit_Car_Wall_02.uc:morale_behavior_rout() end, 2000);
	
	bm:callback(
		function() 
			if not BOOL_Dock_St_Second_Intercept_Started then
				SUnit_Rom_Main_05.uc:attack_unit(SUnit_Car_Dock_02.unit, true, true);
			end;
		end, 
		12000
	);
		
	Start_Dock_St_First_Intercept();
end;


--
-- Mid-Beach Attack
--

function Prepare_Mid_Beach_Attack()
	SUnit_Rom_Beach_06.uc:morale_behavior_fearless();
	
	SUnit_Rom_Beach_06.uc:occupy_zone(v(-442, -377), true);
	SUnit_Rom_Beach_03.uc:occupy_zone(v(-378, -312), true);
	
	SUnit_Car_Wall_05.uc:morale_behavior_fearless();	
	--bm:callback(function() Start_Mid_Beach_Attack() end, 20000);
end;


function Start_Mid_Beach_Attack()
	bm:out("Starting Mid Beach Attack");

	SUnit_Rom_Beach_06.uc:goto_location_angle_width(v(-406.3, -367.8), r_to_d(-0.145), 20.8);
	
	bm:callback(
		function()
			Use_Siege_Tower(
				bm,
				SUnit_Rom_Beach_06,
				Siege_Tower_03, 
				Building_Wall_Dock_Point_Mid, 
				function() Roman_Mid_Is_On_Wall() end,
				nil
			)
		end,
		5000
	);
	
	bm:callback(function() SUnit_Car_Wall_06.uc:attack_unit(SUnit_Rom_Beach_03.unit, true, true) end, 15000);
end;


function Roman_Mid_Is_On_Wall()
	bm:out("Roman_Mid_Is_On_Wall() called");

	SUnit_Car_Wall_06.uc:attack_unit(SUnit_Rom_Beach_06.unit, true, true);
	SUnit_Rom_Beach_06.uc:attack_unit(SUnit_Car_Wall_06.unit, true, true);
	
	SUnit_Car_Wall_06.uc:morale_behavior_fearless();
	unit_max_casualties(SUnit_Rom_Beach_06, 0.35);
	unit_max_casualties(SUnit_Car_Wall_06, 0.25);
end;


Pos_Rom_West_13_Upper_Beach = v(-336.808, -186.845)
Orient_Rom_West_13_Upper_Beach = r_to_d(0.13547)
Width_Rom_West_13_Upper_Beach = 22.6
	
Pos_Rom_West_14_Upper_Beach = v(-313.325,-189.946)
Orient_Rom_West_14_Upper_Beach = r_to_d(0.13547)
Width_Rom_West_14_Upper_Beach = 20.8
	
Pos_Rom_West_15_Upper_Beach = v(-290.734,-193.025)
Orient_Rom_West_15_Upper_Beach = r_to_d(0.13547)
Width_Rom_West_15_Upper_Beach = 20.8

Pos_Rom_West_16_Upper_Beach = v(-268.143,-196.104)
Orient_Rom_West_16_Upper_Beach = r_to_d(0.13547)
Width_Rom_West_16_Upper_Beach = 20.8


function Advance_Romans_To_Upper_Beach()
	bm:out("Advance_Romans_To_Upper_Beach() called");
	
	-- melee
	Stop_Beaching(bm, SUnit_Rom_Main_03); 
	SUnit_Rom_Main_03.uc:goto_location_angle_width(v(-248.5, -218), r_to_d(0.15), 19.6);	
	SUnit_Rom_Beach_04.uc:goto_location_angle_width(v(-226.2, -221.4), r_to_d(0.15), 19.6);	
	SUnit_Rom_Main_04.uc:goto_location_angle_width(v(-203.84, -224.8), r_to_d(0.15), 19.6);
	bm:callback(function() Stop_Beaching(bm, SUnit_Rom_Main_02); SUnit_Rom_Main_02.uc:goto_location_angle_width(v(-205.027, -234.869), r_to_d(0.15), 20.5, true) end, 10000);
	bm:callback(function() SUnit_Rom_Main_04.uc:goto_location_angle_width(v(-203.84, -224.8), r_to_d(0.15), 19.6, true) end, 15000);
	
	--ranged
	bm:callback(function() PM_Rom_Main_10_Upper_Beach:start() end, 5000);
	bm:callback(function() SUnit_Rom_Main_11.uc:goto_location_angle_width(v(-212.8, -205.71), r_to_d(0.13), 44.6) end, 5000);
	bm:callback(function() SUnit_Rom_Main_11.uc:goto_location_angle_width(v(-212.8, -205.71), r_to_d(0.13), 44.24, true) end, 15000);
	bm:callback(function() SUnit_Rom_Beach_02.uc:goto_location_angle_width(v(-170.11, -227.49), r_to_d(0.04), 42.67, true) end, 20000);
		
	--cavalry
	Advance_Roman_Cavalry_To_Upper_Beach();	
end;


-- called when Roman second is on its siege tower
function Advance_Romans_To_Upper_Beach_East()

	bm:callback(function() SUnit_Rom_Main_12.uc:goto_location_angle_width(v(-163.113, -242.74), r_to_d(-0.102), 27.8) end, 15000);
	bm:callback(function() SUnit_Rom_Main_12.uc:goto_location_angle_width(v(-167.4, -208.9), r_to_d(0.038), 44.24, true) end, 40000);
end;


function Advance_Roman_Cavalry_To_Upper_Beach()
	PM_Rom_West_16:stop();
	PM_Rom_West_16_Upper_Beach:start();
	
	bm:callback(
		function() 
			PM_Rom_West_15:stop()
			PM_Rom_West_15_Upper_Beach:start();
		end, 
		3000
	);
	
	bm:callback(
		function() 
			PM_Rom_West_14:stop()
			PM_Rom_West_14_Upper_Beach:start();
		end, 
		6000
	);
	
	bm:callback(
		function() 
			PM_Rom_West_13:stop()
			PM_Rom_West_13_Upper_Beach:start();
		end, 
		9000
	);
end;

