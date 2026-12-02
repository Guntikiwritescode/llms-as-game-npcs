


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	GENERAL BATTLE SCRIPT
--	for non-specific battles on the prologue campaign
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

----------------------------------------------
--
--  Startup
--
----------------------------------------------



-- clear out loaded files
system.ClearRequiredFiles();

-- load in battle script library
require "lua_scripts.Battle_Script_Header";

-- declare battlemanager object
bm = battle_manager:new(empire_battle:new());
cam = bm:camera();

battle_name = "Bovianum";

bm:out("==============");
bm:out("==============");
bm:out("==============");
bm:out("Script started: Battle of " .. battle_name);
bm:out("==============");

-- register functions to be called on phase changes
bm:register_phase_change_callback("Deployment", function() Deployment_Phase() end);			-- optional deployment phase callback
bm:register_phase_change_callback("Deployed", function() Start_Battle() end);
bm:suspend_contextual_advice(true);

eh = event_handler:new(AddEventCallBack);
start_advice_tickbox_listener(eh);


----------------------------------------------
--
--  Declarations
--
----------------------------------------------

Alliances = bm:alliances();
Local_Alliance = bm:local_alliance();
Alliance_Rom = Alliances:item(Local_Alliance);

local Rom_Armies = {};

for i = 1, Alliance_Rom:armies():count() do
	Rom_Armies[i] = Alliance_Rom:armies():item(1);
end;


Army_Rom_01 = Alliance_Rom:armies():item(1);

Alliance_AI = Alliances:item(2); 
Army_AI_01 = Alliance_AI:armies():item(1);

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);







----------------------------------------------
--
--  Main 
--
----------------------------------------------


function Deployment_Phase()
	bm:out("Battle in deployment phase");
	
	-- Men carrying ladders can be used to scale the city walls, those manning the battering ram can be ordered to smash the gate. They will be vulnerable to missile fire, so need protection!
	bm:callback(
		function() 
			bm:queue_advisor("Rom.Pro.Camp2.AD.301", 20000);
			add_infotext(2, "Rom.Pro.Camp2.Info.460", "Rom.Pro.Camp2.Info.461", "Rom.Pro.Camp2.Info.462", "Rom.Pro.Camp2.Info.463", "Rom.Pro.Camp2.Info.464", "Rom.Pro.Camp2.Info.465");
		end, 
		2000
	);
end;


----------------------------------------------
--
--  Is Silanus on battlefield
--
----------------------------------------------

Army_Silanus = nil;
BOOL_Silanus_Is_Present = false;

function Get_Silanus_Army()
	for i = 1, Alliance_Rom:armies():count() do
		if Alliance_Rom:armies():item(i):is_commander_invincible() then
			return Alliance_Rom:armies():item(i);
		end;
	end;

	return nil;
end;



function Start_Battle()
	-- don't close advisor window by default
	bm:dont_close_queue_advice();
	
	-- start rout manager
	-- bm:start_rout_manager(1);
	
	Army_Silanus = Get_Silanus_Army();
	
	if Army_Silanus then
		BOOL_Silanus_Is_Present = true;
	end;
	
	-- startup advice
	-- Come, men! The Samnites cower behind their walls, but they know the end draws near for them! Bovianum will fall today!
	bm:callback(
		function() 
			bm:queue_advisor("Rom.Pro.Camp2.SI.301", 20000)
		end, 
		2000
	);
	
	-- Have the siege weapons target the walls and the gate. They won't stand for long.
	bm:callback(
		function() 
			bm:queue_advisor("Rom.Pro.Camp2.SI.302", 20000);
		end, 
		30000
	);
	
	-- Kill every Samnite you find, men, give no quarter! Scour the city, Rutilus must be found, alive or dead.
	bm:watch(function() return distance_between_forces(Alliance_Rom, Alliance_AI, true) < 100 end, 30000, function() bm:queue_advisor("Rom.Pro.Camp2.SI.303", 10000) end);
		
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
		
	-- watch allied general (if there is one)
	if BOOL_Silanus_Is_Present then
		if Army_Silanus:is_commander_alive() then
			bm:out("Silanus is alive, listening for him \"dying\"");
			bm:watch(function() return not Army_Silanus:is_commander_alive() end, 0, function() Play_Random_Silanus_Injured_Advice() end, "General_Watch");
		else
			bm:out("Silanus is present but not alive? How can this be? Show Steve.");
		end;
	else
		if Alliance_Rom:armies():item(1):is_commander_alive() then
			bm:out("Silanus is not present but another allied commander is: watching for him dying.");
			bm:watch(function() return not Alliance_Rom:armies():item(1):is_commander_alive() end, 0, function() Play_Random_Roman_General_Dies_Advice() end, "General_Watch");
		else
			bm:out("Silanus is not present and neither is any other allied commander.");
		end;
	end;
	
	-- watch enemy general (if there is one)
	if Army_AI_01:is_commander_alive() then
		bm:out("Enemy commander is alive, listening for him dying");
		bm:watch(function() return not Army_AI_01:is_commander_alive() end, 0, function() Play_Random_Enemy_General_Dies_Advice() end, "General_Watch");
	else
		bm:out("No enemy commander alive.");
	end;
end;



----------------------------------------------
--
--  Random advice
--
----------------------------------------------

silanus_start_advice = {
	"Rom.Pro.Camp2.SI.201",
	"Rom.Pro.Camp2.SI.202",
	"Rom.Pro.Camp2.SI.203"
};

silanus_victory_advice = {
	"Rom.Pro.Camp2.SI.206",
	"Rom.Pro.Camp2.SI.207",
	"Rom.Pro.Camp2.SI.208"
};

advisor_start_advice = {
	"Rom.Pro.Camp2.AD.210",
	"Rom.Pro.Camp2.AD.211",
	"Rom.Pro.Camp2.AD.212"
};

advisor_victory_advice = {
	"Rom.Pro.Camp2.AD.220",
	"Rom.Pro.Camp2.AD.221",
	"Rom.Pro.Camp2.AD.222"
};

advisor_silanus_injured_advice = {
	"Rom.Pro.Camp2.AD.230",
	"Rom.Pro.Camp2.AD.231"
};

advisor_defeat_advice = {
	"Rom.Pro.Camp2.AD.201",
	"Rom.Pro.Camp2.AD.202",
	"Rom.Pro.Camp2.AD.203"
};

advisor_roman_general_dies_advice = {
	"Rom.Pro.Camp2.AD.250",
	"Rom.Pro.Camp2.AD.251"
};

advisor_enemy_general_dies_advice = {
	"Rom.Pro.Camp2.AD.240",
	"Rom.Pro.Camp2.AD.241",
	"Rom.Pro.Camp2.AD.242"
};


function Play_Random_Advice(advice_table)
	local random_advice = advice_table[math.random(#advice_table)];
	bm:queue_advisor(random_advice);
	bm:out("Playing advice " .. random_advice);
end;


function Play_Random_Silanus_Start_Advice()
	Play_Random_Advice(silanus_start_advice);
end;


function Play_Random_Advisor_Start_Advice()
	Play_Random_Advice(advisor_start_advice);
end;


function Play_Random_Silanus_Victory_Advice()
	Play_Random_Advice(silanus_victory_advice);
end;


function Play_Random_Advisor_Victory_Advice()
	Play_Random_Advice(advisor_victory_advice);
end;


function Play_Random_Defeat_Advice()
	Play_Random_Advice(advisor_defeat_advice);
end;


function Play_Random_Silanus_Injured_Advice()
	Play_Random_Advice(advisor_silanus_injured_advice);
end;


function Play_Random_Roman_General_Dies_Advice()
	Play_Random_Advice(advisor_roman_general_dies_advice);
end;


function Play_Random_Enemy_General_Dies_Advice()
	Play_Random_Advice(advisor_enemy_general_dies_advice);
end;



----------------------------------------------
--
--  Battle end
--
----------------------------------------------


BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
		
		bm:remove_process("General_Watch");
					
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
			
			Play_Random_Defeat_Advice();
			
			bm:callback(function() bm:end_battle() end, 10000);	
		else
			bm:out("Player has won !");
			
			bm:change_victory_countdown_limit(-1);
			
			-- The Samnite capital has fallen, they are lost! Roman strength and courage have won this war! Glory to Rome!
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.Pro.Camp2.AD.302", 10000, false);
			
			bm:callback(function() Prepare_To_Play_Outro_Movie() end, 10000);
			
			-- achievement
			bm:callback(function() bm:unlock_achievement("ACHIEVEMENT_COMPLETE_PROLOGUE_CAMPAIGN") end, 1000);
		end;
	end;
end;


function Prepare_To_Play_Outro_Movie()
	bm:out("Prepare_To_Play_Outro_Movie() called");
	
	bm:advice_cease();
	
	cam:fade(true, 1.5);
	
	bm:fade_volume(VOLUME_TYPE_MUSIC, 0, 1.5);
	bm:fade_volume(VOLUME_TYPE_SFX, 0, 1.5);
	bm:fade_volume(VOLUME_TYPE_ADVISOR, 0, 1.5);
	
	bm:callback(function() Play_Outro_Movie() end, 4000);
end;


function Play_Outro_Movie()
	bm:out("Play_Outro_Movie() called");
	
	bm:set_volume(VOLUME_TYPE_MOVIE, 100);
	bm:play_movie("RomeII/prologue", true);
		
	bm:callback(
		function() 
			bm:watch(function() return not bm:is_movie_playing() end, 0, function() Outro_Movie_Finished() end);
		end, 
		4000
	);
end;


function Outro_Movie_Finished()
	bm:out("Outro_Movie_Finished() called");
	
	bm:set_volume(VOLUME_TYPE_MOVIE, 0);
		
	UIComponent(UIComponent(bm:ui_component("layout")):Parent()):InterfaceFunction("QuitForScript", true);
end;
