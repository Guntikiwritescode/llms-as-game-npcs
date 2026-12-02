--------------------------------------------------
--
--	Campaign_Script_Header.lua
--
--------------------------------------------------
--	Loads the campaign script library
--

function force_require(file)
	package.loaded[file] = nil;
	require (file);
end;

force_require("lua_scripts.lib_types");

__game_mode = __lib_type_campaign;

-- path to the script folder
package.path = package.path .. ";data/Script/_Lib/?.lua"

-- header file
force_require("Lib_Header");