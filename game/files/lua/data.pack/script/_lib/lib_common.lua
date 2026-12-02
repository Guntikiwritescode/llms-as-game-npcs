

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


