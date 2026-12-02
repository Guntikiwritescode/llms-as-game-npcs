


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
--battle_name, battle_shortform = get_folder_name_and_shortform();

battle_name = "TF_Teutoburg_Forest";
battle_shortform = "TF";

bm:out("==============");
bm:out("==============");
bm:out("==============");
bm:out("Script started: Battle of " .. battle_name);

if BOOL_Short_Battle then
	bm:out("\t!! Short version !!");
end;

bm:out("==============");

-- benchmarking check
BOOL_Benchmark_Mode = false;

if bm:is_benchmarking_mode() then
	BOOL_Benchmark_Mode = true;
end;


-- load in other script files associated with this battle
package.path = package.path .. ";data/Script/" .. battle_name .. "/?.lua";

require (battle_shortform .. "_Common");
require (battle_shortform .. "_Declarations");
require (battle_shortform .. "_Cutscenes");
require (battle_shortform .. "_Main");
require (battle_shortform .. "_Blockade");
-- require (battle_shortform .. "_Demo");	-- remove for game version

-- register functions to be called on phase changes
bm:register_phase_change_callback("Deployment", function() Deployment_Phase() end);			-- optional deployment phase callback
bm:setup_battle(function() End_Deployment_Phase() end);										-- called when battle starts