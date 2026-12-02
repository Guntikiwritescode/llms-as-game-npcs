-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
-- Battle of EMPTY -- <authorname>
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

battle_name = "Empty"
battle = empire_battle:new();

system.ClearRequiredFiles();

package.path = package.path .. ";data/Script/" .. battle_name .. "/?.lua"

require "Scripting_Library_Header";

bm = battle_manager:new(battle, true); --set to true to enable debug output

subtitles = battle:subtitles();
subtitles:clear();
cam = bm:camera();

bm:out("==============");
bm:out("==============");
bm:out("==============");
bm:out("Script started: Battle of " .. battle_name);
bm:out("==============");

-----------------------------------------------------------
-- Declare our armies, units and unitcontrollers
-----------------------------------------------------------

require "Empty_Armies";

-----------------------------------------------------------
-- Declare our patrol routes
-----------------------------------------------------------

require "Empty_Patrol_Routes";

-----------------------------------------------------------
-- Declare cutscenes
-----------------------------------------------------------

require "Empty_Cutscene"

-----------------------------------------------------------
-- Script Start
-----------------------------------------------------------

bm:setup_battle(function() End_Deployment_Phase() end);

function End_Deployment_Phase()
		
	-- launch cutscene, or straight into battle without it
	Play_Cutscene_Intro();
	-- Start_Battle_No_Cutscene();
end;

-----------------------------------------------------------
-- Start of Battle
-----------------------------------------------------------

function Start_Battle_No_Cutscene()
	Unitcontroller_Tok_All:release_control();
	
	Start_Battle();
end;


function Start_Battle()	
	bm:out("Battle is Starting");
	
	cam:fade(false, 0.5);
		
	-- continue suppressing unit vo for a few seconds after cutscene
	bm:suppress_unit_voices(true);
	bm:register_callback(function() bm:suppress_unit_voices(false) end, 3000);
				
	--start rout manager and results callbacks
	-- rm_victory = rout_manager:new(bm, "Player_Victory", Armies_Oda, Armies_Imp, 1);
	-- rm_victory:start();
	
	-- register post-battle victory and defeat VO callbacks
	bm:register_results_callbacks(function() Player_Has_Won_Advice() end, function() Player_Has_Lost_Advice() end);
	
	-- trigger advisor and then objective at the start of battle
	-- bm:register_callback(function() bm:queue_advisor("CreativeAssembly.HB_Anegawa_Extra_01", 10000) end, 2000);
	-- bm:register_callback(function() bm:close_advisor() end, 14000);
	-- bm:register_callback(function() Show_Objectives(subtitles, "CreativeAssembly.HB_Anegawa_Obj1", true) end, 14000);
	bm:register_callback(function()  battle:remaining_conflict_time() end, 10000)
	bm:register_callback(function() bm:out("BigExplosion called"); battle:start_terrain_effect("BigExplosion") end, 10000);
end;


function Player_Has_Won_Advice()
	bm:out("Player has won!");
	--bm:stop_advisor_queue();
	--bm:queue_advisor("CreativeAssembly.HB_Anegawa_Battle_Won", "");
end;


function Player_Has_Lost_Advice()
	bm:out("Player has lost!");
	--bm:stop_advisor_queue();
	--bm:show_advisor_message("CreativeAssembly.HB_Anegawa_Battle_Lost", "");
end;
