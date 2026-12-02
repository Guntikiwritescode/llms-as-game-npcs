-- Start script of the stand-alone battle: replaces the slot's <xx>_start.lua.
system.ClearRequiredFiles();
require "lua_scripts.Battle_Script_Header";
bm = battle_manager:new(empire_battle:new());
cam = bm:camera();

-- battle.lua goes here
--@@BATTLE_BLOCK@@

-- set-up as in the game's ra_start.lua
bm:setup_battle(function() cam:fade(false, 0.5) end);
