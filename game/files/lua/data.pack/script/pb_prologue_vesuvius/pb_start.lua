


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	INITIAL SCRIPT SETUP
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

-- clear out loaded files
system.ClearRequiredFiles();

-- load in battle script library
require "lua_scripts.Battle_Script_Header";

-- declare battlemanager object
bm = battle_manager:new(empire_battle:new());

-- get battle name from folder, and print header
battle_name, battle_shortform = get_folder_name_and_shortform();

bm:out("==============");
bm:out("==============");
bm:out("==============");
bm:out("Script started: Battle of " .. battle_name);
bm:out("==============");

-- load in other script files associated with this battle
package.path = package.path .. ";data/Script/" .. battle_name .. "/?.lua";

require (battle_shortform .. "_Common");
require (battle_shortform .. "_Declarations");
require (battle_shortform .. "_Cutscenes");
require (battle_shortform .. "_Main");

-- register functions to be called on phase changes
bm:register_phase_change_callback("Deployment", function() Deployment_Phase() end);			-- optional deployment phase callback
bm:register_phase_change_callback("Deployed", function() Start_Battle() end);
bm:suspend_contextual_advice(true);
