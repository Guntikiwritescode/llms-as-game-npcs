

---------------------------------------------------------------
--
-- Prints a script error
--
---------------------------------------------------------------

function script_error(msg)
	local ast_line = "";
		
	for i = 1, 20 do
		ast_line = ast_line .. "*";
	end;
	
	local output = nil;

	if __game_mode == __lib_type_battle then
		local bm = get_bm(true);
		output = 
			function(msg)
				bm:out(msg);
			end;
	else
		output = 
			function(msg)
				out.ting(msg);
			end;
	end;
		
	-- do output
	output(ast_line);
	output("SCRIPT ERROR:");
	output(msg);
	output("");
	output(debug.traceback());
	output(ast_line);
	
	if __game_mode == __lib_type_battle then
		bm:error(msg .. "\n" .. debug.traceback());
	else
		assert(true, msg .. "\n" .. debug.traceback());
	end;
end;



---------------------------------------------------------------
--
-- Returns the folder name and shortform of the calling file
--  
---------------------------------------------------------------

function get_folder_name_and_shortform()	
	-- path of the file that called this function
	local calling_file_path = debug.getinfo(2).source;
	
	local path_separator = "\\";
	local folder_start = string.find(calling_file_path, path_separator);
	
	if not folder_start then
		path_separator = "/";
		folder_start = string.find(calling_file_path, path_separator);
	end;
	
	local folder_start = string.find(calling_file_path, path_separator) + 1;
	local folder_end = string.find(calling_file_path, path_separator, folder_start) - 1;
	
	local folder = string.sub(calling_file_path, folder_start, folder_end);
		
	local shortform_end = string.find(folder, "_");
	
	-- if we didn't find a "_" character pass back the whole folder name as a single return value
	if not shortform_end then
		return folder;
	end;
	
	-- pass back the substring before the first "_" as the folder shortform
	local shortform = string.sub(folder, 1, shortform_end - 1);
	
	return folder, shortform;
end;


---------------------------------------------------------------
--
-- Some type-checking functions
--
---------------------------------------------------------------

function is_nil(obj)
	if type(obj) == "nil" then
		return true;
	end;
	
	return false;
end;

function is_number(obj)
	if type(obj) == "number" then
		return true;
	end;
	
	return false;
end;

function is_function(obj)
	if type(obj) == "function" then
		return true;
	end;
	
	return false;
end;

function is_string(obj)
	if type(obj) == "string" then
		return true;
	end;
	
	return false;
end;

function is_boolean(obj)
	if type(obj) == "boolean" then
		return true;
	end;
	
	return false;
end;

function is_bool(obj)
	return is_boolean(obj);
end;

function is_table(obj)
	if type(obj) == "table" then
		return true;
	end;
	
	return false;
end;

function is_battlesoundeffect(obj)
	if string.sub(tostring(obj), 1, 20) == "battle_sound_effect " then
		return true;
	end;
	
	return false;
end;

function is_battle(obj)
	if string.sub(tostring(obj), 1, 14) == "empire_battle " then
		return true;
	end;
	
	return false;
end;

function is_alliances(obj)
	if string.sub(tostring(obj), 1, 17) == "battle.alliances " then
		return true;
	end;
	
	return false;
end;

function is_alliance(obj)
	if string.sub(tostring(obj), 1, 16) == "battle.alliance " then
		return true;
	end;
	
	return false;
end;

function is_armies(obj)
	if string.sub(tostring(obj), 1, 14) == "battle.armies " then
		return true;
	end;
	
	return false;
end;

function is_army(obj)
	if string.sub(tostring(obj), 1, 12) == "battle.army " then
		return true;
	end;
	
	return false;
end;

function is_units(obj)
	if string.sub(tostring(obj), 1, 13) == "battle.units " then
		return true;
	end;
	
	return false;
end;

function is_unit(obj)
	if string.sub(tostring(obj), 1, 12) == "battle.unit " then
		return true;
	end;
	
	return false;
end;

function is_unitcontroller(obj)
	if string.sub(tostring(obj), 1, 23) == "battle.unit_controller " then
		return true;
	end;
	
	return false;
end;

function is_battlemanager(obj)
	if tostring(obj) == TYPE_BATTLE_MANAGER then
		return true;
	end;
	
	return false;
end;

function is_campaignmanager(obj)
	if tostring(obj) == TYPE_CAMPAIGN_MANAGER then
		return true;
	end;
	
	return false;
end;

function is_factionstart(obj)
	if tostring(obj) == TYPE_FACTION_START then
		return true;
	end;
	
	return false;
end;

function is_campaigncutscene(obj)
	if tostring(obj) == TYPE_CAMPAIGN_CUTSCENE then
		return true;
	end;
	
	return false;
end;

function is_iterator(obj)
	if tostring(obj) == TYPE_ITERATOR then
		return true;
	end;
	
	return false;
end;

function is_cutscene(obj)
	if tostring(obj) == TYPE_CUTSCENE_MANAGER then
		return true;
	end;
	
	return false;
end;

function is_vector(obj)
	if string.sub(tostring(obj), 1, 14) == "battle_vector " then
		return true;
	end;
	
	return false;
end;

function is_building(obj)
	if string.sub(tostring(obj), 1, 16) == "battle.building " then
		return true;
	end;
	
	return false;
end;

function is_buildings(obj)
	if string.sub(tostring(obj), 1, 17) == "battle.buildings " then
		return true;
	end;
	
	return false;
end;

function is_convexarea(obj)
	if tostring(obj) == TYPE_CONVEX_AREA then
		return true;
	end;
	
	return false;
end;

function is_scriptunit(obj)
	if tostring(obj) == TYPE_SCRIPT_UNIT then
		return true;
	end;
	
	return false;
end;

function is_sunit(obj)
	return is_scriptunit(obj);
end;

function is_hurtarea(obj)
	if tostring(obj) == TYPE_HURT_AREA then
		return true;
	end;
	
	return false;
end;

function is_firestormmanager(obj)
	if tostring(obj) == TYPE_FIRESTORM_MANAGER then
		return true;
	end;
	
	return false;
end;


function is_hidingplace(obj)
	if tostring(obj) == TYPE_HIDING_PLACE then
		return true;
	end;
	
	return false;
end;


function is_teleportsquad(obj)
	if tostring(obj) == TYPE_TELEPORT_SQUAD then
		return true;
	end;
	
	return false;
end;


function is_subtitles(obj)
	if string.sub(tostring(obj), 1, 17) == "battle.subtitles " then
		return true;
	end;
	
	return false;
end;


function is_zonemanager(obj)
	if tostring(obj) == TYPE_ZONE_MANAGER then
		return true;
	end;
	
	return false;
end;


function is_zonecontroller(obj)
	if tostring(obj) == TYPE_ZONE_CONTROLLER then
		return true;
	end;
	
	return false;
end;


function is_decisionpoint(obj)
	if tostring(obj) == TYPE_DECISION_POINT then
		return true;
	end;
	
	return false;
end;


function is_escaperoute(obj)
	if tostring(obj) == TYPE_ESCAPE_ROUTE then
		return true;
	end;
	
	return false;
end;


function is_escapemanager(obj)
	if tostring(obj) == TYPE_ESCAPE_MANAGER then
		return true;
	end;
	
	return false;
end;


function is_patrolmanager(obj)
	if tostring(obj) == TYPE_PATROL_MANAGER then
		return true;
	end;
	
	return false;
end;


function is_waypoint(obj)
	if tostring(obj) == TYPE_WAYPOINT then
		return true;
	end;
	
	return false;
end;


function is_eventhandler(obj)
	if tostring(obj) == TYPE_EVENT_HANDLER then
		return true;
	end;
	
	return false;
end;


function is_scriptaiplanner(obj)
	if tostring(obj) == TYPE_SCRIPT_AI_PLANNER then
		return true;
	end;
	
	return false;
end;


function is_fehbsequence(obj)
	if tostring(obj) == TYPE_FE_HB_SEQUENCE then
		return true;
	end;
	
	return false;
end;


function is_timermanager(obj)
	if tostring(obj) == TYPE_TIMER_MANAGER then
		return true;
	end;
	
	return false;
end;


function is_uioverride(obj)
	if tostring(obj) == TYPE_UI_OVERRIDE then
		return true;
	end;
	
	return false;
end;


function is_uicomponent(obj)
	if string.sub(tostring(obj), 1, 12) == "UIComponent " then
		return true;
	end;
	
	return false;
end;


function is_barricadeattackgroup(obj)
	if tostring(obj) == TYPE_BARRICADE_ATTACK_GROUP then
		return true;
	end;
	
	return false;
end;


function is_campaigndefense(obj)
	if tostring(obj) == TYPE_CAMPAIGN_DEFENSE then
		return true;
	end;
	
	return false;
end;


function is_scriptmessager(obj)
	if tostring(obj) == TYPE_SCRIPT_MESSAGER then
		return true;
	end;
	
	return false;
end;


function is_generatedbattle(obj)
	if tostring(obj) == TYPE_GENERATED_BATTLE then
		return true;
	end;
	
	return false;
end;


function is_generatedarmy(obj)
	if tostring(obj) == TYPE_GENERATED_ARMY then
		return true;
	end;
	
	return false;
end;

---------------------------------------------------------------
--
-- Angle conversions
--
---------------------------------------------------------------


function r_to_d(value)
	if not is_number(value) then
		return false;
	else
		return value * 57.29578;
	end;
end;


function d_to_r(value)
	if not is_number(value) then
		return false;
	else
		return value * 0.017453;
	end;
end;





---------------------------------------------------------------
--
-- iterator
--
-- Useful if you need to iterate through a table of items.
--
-- PARAMETERS:
-- On Creation:
-- TABLE collection of objects
--
-- Next:	     i:get_next();
-- no parameters--
---------------------------------------------------------------

iterator = {
	my_table = {},
	my_index = 1
}

function iterator:new(new_t)
	if not is_table(new_t) or #new_t == 0 then
		script_error("ERROR: iterator:new() called but supplied parameter " .. tostring(new_t) .. " is not a filled table!");
	
		return false;
	end;
	
	it = {};
	setmetatable(it, self);
	self.__index = self;
	self.__tostring = function() return TYPE_ITERATOR end;
	
	it.my_table = new_t;
	it.my_index = 1;
	
	return it;
end;

function iterator:get_next()
	local retval = nil;
	
	if self.my_index <= #self.my_table then
		retval = self.my_table[self.my_index];
		self.my_index = self.my_index + 1;
	end;
	
	return retval;
end;

function iterator:reset()
	self.my_index = 1;
end;

--[[ SAMPLE USAGE:

battle = empire_battle:new();

made_up_var_01 = "cabbage!";
made_up_var_02 = 7;
made_up_var_03 = 210;
made_up_var_04 = "cabbage again!";

made_up_table = {made_up_var_01, made_up_var_02, made_up_var_03, made_up_var_04};
iter = iterator:new(made_up_table);

-- some time later

output_value = iter:get_next();		--get the first value

while output_value do
	battle:out(output_value);
	output_value = iter:get_next();
end;

battle:out("List is finished!");


--	SAMPLE USAGE OUTPUT:
--
--	cabbage!
--	7
--	210
--	cabbage again!
--	List is finished!

]]








---------------------------------------------------------------
--
-- Randomly sort a table
--
---------------------------------------------------------------

function random_sort(t)
	local retval = {};
	local table_size = #t;
	local n = 0;
			
	for i = 1, table_size do
			
		-- pick an entry from t, add it to retval, then remove it from t
		n = math.random(#t);
				
		table.insert(retval, t[n]);
		table.remove(t, n);
	end;
	
	return retval;
end;








---------------------------------------------------------------
--
-- Takes an input table, a min size and a max size
-- Returns a second table which is a random size between the
-- supplied min and max, which contains a random subset of the
-- input table.
--
---------------------------------------------------------------

function random_subset(input_table, min_size, max_size)
	-- check parameters
	if not is_table(input_table) or #input_table == 0 then
		script_error("ERROR: random_subset() called but supplied input_table [" .. tostring(input_table) .. "] is not a table of size > 0");
		return false;
	end;
		
	if not is_number(min_size) or min_size < 0 then
		script_error("ERROR: random_subset() called but supplied min_size [" .. tostring(min_size) .. "] is not a number or is less than zero");
		return false;
	end;
	
	if not is_number(max_size) or max_size < min_size then
		script_error("ERROR: random_subset() called but supplied max_size [" .. tostring(max_size) .. "] is not a number or is less than the min_size [" .. tostring(min_size) .."]");
		return false;
	end
	
	if max_size > #input_table then
		script_error("ERROR: random_subset() called but supplied max_size [" .. tostring(max_size) .. "] is greater than the size of the input table, which is " .. tostring(#input_table));
		return false;
	end;
	
	-- clone our input table
	local ret_table = {};
	
	for i = 1, #input_table do
		ret_table[i] = input_table[i];
	end;
	
	-- get the size of our returned table	
	local elements_to_remove = #input_table - math.random(min_size, max_size);
	
	-- remove a random element, up to the size of elements_to_remove
	for i = 1, elements_to_remove do
		local index_to_remove = math.random(#ret_table);
		
		table.remove(ret_table, index_to_remove);
	end;
	
	return ret_table;
end;

