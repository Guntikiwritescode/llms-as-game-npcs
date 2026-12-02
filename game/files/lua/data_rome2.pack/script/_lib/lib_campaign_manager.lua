

-------------------------------------------------------
-------------------------------------------------------
--	CAMPAIGN MANAGER
-------------------------------------------------------
-------------------------------------------------------

-- __is_loaded_game value, used by faction_start script
__is_loaded_game = false;


function get_cm()
	if __campaign_manager then
		return __campaign_manager;
	else
		script_error("get_cm() called but no campaign manager created as yet");
	end;
end;


__campaign_manager = nil;
scripting = nil;

campaign_manager = {				-- default values should not be nil, otherwise they'll fail if looked up
	name = "",
	core = false,
	scripting = false,
	game_interface = false,
	game_interface_created = false,
	factions = {},
	session_created_callbacks = {},
	ui_created_callbacks = {},
	first_tick_callbacks = {},
	saving_game_callbacks = {},
	loading_game_callbacks = {},
	game_loaded = false,
	default_zoom_limit_h_max = false,
	default_zoom_limit_h_min = false,
	cinematic_zoom_limit_h_max = 1.15,
	cinematic_zoom_limit_h_min = 0.15,
	is_multiplayer_campaign = false,
	local_faction = ""
};


-- allow campaign_manager to inherit from the game_interface object. If a function is called on the campaign
-- manager which hasn't been explicitly set up, this is passed through to the game_interface object
function campaign_manager:__index(key)
 	local field = rawget(getmetatable(self), key);
	local retval = nil;
		
	if type(field) == "nil" then
		-- key doesn't exist in self, look for it in the prototype object
		local proto = rawget(self, "game_interface");
		
		-- if the prototype object (game_interface) hasn't been set up, then throw an error
		if not proto then
			script_error("ERROR: function called or value looked up [" .. key .. "] on the campaign manager which doesn't exist on the campaign manager object, but before the game_interface is created! This needs to happen after the OnNewSession event! See Steve for details")
			return nil;
		end;
		
		field = proto and proto[key];
					
		if type(field) == "function" then
			-- key exists as a function on the prototype object
			retval = function(obj, ...)
				return field(proto, ...);
			end;
		else
			-- return whatever this key refers to on the prototype object
			retval = field;
		end;
	else
		-- key exists in self
		if type(field) == "function" then
			-- key exists as a function on the self object
			retval = function(obj, ...)
				return field(self, ...);
			end;
		else
			-- return whatever this key refers to on the self object
			retval = field;
		end;
	end;
	
	return retval;
end;


-----------------------------------------------------------------------------
-- tostring and type functions
-----------------------------------------------------------------------------

function campaign_manager:__tostring()
	return TYPE_CAMPAIGN_MANAGER;
end;


function campaign_manager:__type()
	return TYPE_CAMPAIGN_MANAGER;
end;



-----------------------------------------------------------------------------
-- creation
-----------------------------------------------------------------------------

function campaign_manager:new(name)
	
	if __campaign_manager then
		script_error("WARNING: Cannot create more than one campaign manager!");
		return __campaign_manager;
	end;

	if not is_string(name) then
		script_error("ERROR: Attempted to create campaign manager but no campaign name was supplied, or supplied name [" .. tostring(name) .. "] is not a string!");
		return false;
	end;
		
	local core = require "ui/CoreUtils";
	local my_scripting = core.Require "lua_scripts.EpisodicScripting";
	my_scripting.SetCampaign(name);
	local game_interface = my_scripting.game_interface;
	
	-- hold your nose - code expects the scripting and EpisodicScripting objects to be set up with these names to be able to clean up the campaign on shutdown
	scripting = my_scripting;
	EpisodicScripting = scripting;
	
	-- set up campaign manager object
	local cm = {};
	
	setmetatable(cm, campaign_manager);
	__campaign_manager = cm;
	
	cm.name = name;
	cm.core = core;
	cm.scripting = my_scripting;
	cm.factions = {};
	cm.session_created_callbacks = {};
	cm.ui_created_callbacks = {};
	cm.first_tick_callbacks = {};
	cm.saving_game_callbacks = {};
	cm.loading_game_callbacks = {};
		
	-- initialise event handler mechanism, so that we can listen for events
	local eh = event_handler:new(scripting.AddEventCallBack);
	cm.eh = eh;
	
	-- initialise timer system, so that we can use the nicer callback system
	initialise_timers(eh);
	
	-- initialise advice, this allows us to use progress_on_advice_dismissed and progress_on_advice_completed
	initialise_advice(scripting, eh);
	
	-- starts the campaign selection listener, which tracks what character or settlement the player has selected for script purposes
	start_campaign_selection_listener(eh);
	
	-- output
	out.ting("Starting campaign manager for " .. name .. " campaign");
	
	-- start listener for the NewSession event: when it happens create a link to the
	-- game object, which should have been created in EpisodicScripting.lua by now
	eh:add_listener(
		name .. "_NewSession_Listener",
		"NewSession",
		true,
		function(context)			
			cm:new_session_created(context);
		end,
		true
	);
	
	-- start listener for the UICreated event: when it happens set up the local
	-- faction name. The model() interface should be safe to use at this point
	eh:add_listener(
		name .. "_UICreated_Listener",
		"UICreated",
		true,
		function(context)			
			cm:ui_created(context);
		end,
		true
	);
	
	-- start listener for the FirstTickAfterWorldCreated event: generally used
	-- by users to kick off startup scripts
	eh:add_listener(
		self.name .. "_first_tick_callback",
		"FirstTickAfterWorldCreated",
		true,
		function(context)
			cm:first_tick(context);
		end,
		true
	);
	
	
	-- start listeners for the SavingGame and LoadingGame events
	eh:add_listener(
		self.name .. "_savegame_callback",
		"SavingGame",
		true,
		function(context)
			cm:saving_game(context);
		end,
		true
	);
	
	eh:add_listener(
		self.name .. "_loadgame_callback",
		"LoadingGame",
		true,
		function(context)
			cm:loading_game(context);
		end,
		true
	);
				
	return cm;
end;


-----------------------------------------------------------------------------
--	new_session_created - sets up the game_interface object
--	warning: scripts that attach to this should beware that the model()
--	interface is probably uninitialised and will crash if used
-----------------------------------------------------------------------------


function campaign_manager:register_session_created_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_session_created_callback called but supplied callback [" .. tostring(callback) .. "] is not a function");
	end;
	
	table.insert(self.session_created_callbacks, callback);
end;


function campaign_manager:new_session_created(context)
	cache_tab();
	output("");
	output("********************************************************************************");
	output(self.name .. " event has occurred:: NewSession");
	inc_tab();

	-- set up proper link to game_interface object, now that it's been created
	self.game_interface = self.scripting.game_interface;
	
	self.game_interface_created = true;
	
	-- set up camera zoom extents if they've been specified
	if self.zoom_limit_x and self.zoom_limit_y then
		self.game_interface:set_zoom_limit(self.zoom_limit_x, self.zoom_limit_y);
	end;
	
	local model = self.game_interface:model();
	
	-- stash whether this is a multiplayer game
	self.is_multiplayer_game = model:is_multiplayer();
		
	-- process all the registered session_created callbacks
	self:process_session_created_callbacks(context);
	
	dec_tab();
	output("********************************************************************************");
	output("");
	restore_tab();
end;


function campaign_manager:process_session_created_callbacks(context)
	for i = 1, #self.session_created_callbacks do
		self.session_created_callbacks[i](context);
	end;
end;


-----------------------------------------------------------------------------
--	ui_created - sets up local faction name
--	when this event occurs it's assumed that the model() interface is
--	safe to use
-----------------------------------------------------------------------------


function campaign_manager:register_ui_created_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_ui_created_callback called but supplied callback [" .. tostring(callback) .. "] is not a function");
	end;
	
	table.insert(self.ui_created_callbacks, callback);
end;


function campaign_manager:ui_created(context)
	cache_tab();
	output("");
	output("********************************************************************************");
	output(self.name .. " event has occurred:: UICreated");
	inc_tab();

	local model = self.game_interface:model();

	-- stash the name of the local faction
	self.local_faction = get_local_faction_name(model);
	
	self:process_ui_created_callbacks(context);
	
	dec_tab();
	output("********************************************************************************");
	output("");
	restore_tab();
end;


function campaign_manager:process_ui_created_callbacks(context)
	for i = 1, #self.ui_created_callbacks do
		self.ui_created_callbacks[i](context);
	end;
end;


-----------------------------------------------------------------------------
-- FirstTickAfterWorldCreated callback
-----------------------------------------------------------------------------


function campaign_manager:register_first_tick_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_first_tick_callback() called but supplied callback [" .. tostring(callback) .. "] is not a function");
		return false;
	end;
	
	table.insert(self.first_tick_callbacks, callback);
end;
	
	
function campaign_manager:first_tick(context)
	cache_tab();
	output("");
	output("********************************************************************************");
	output(self.name .. " event has occurred:: FirstTickAfterWorldCreated");
	inc_tab();
	
	self:process_first_tick_callbacks(context);
	
	dec_tab();
	output("********************************************************************************");
	output("");
	restore_tab();
end;
	

function campaign_manager:process_first_tick_callbacks(context)
	for i = 1, #self.first_tick_callbacks do
		self.first_tick_callbacks[i](context);
	end;
end;



-----------------------------------------------------------------------------
-- SavingGame callback
-----------------------------------------------------------------------------

function campaign_manager:register_saving_game_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_saving_game_callback() called but supplied callback [" .. tostring(callback) .. "] is not a function");
		return false;
	end;
	
	table.insert(self.saving_game_callbacks, callback);
end;
	
	
function campaign_manager:saving_game(context)
	cache_tab();
	output("");
	output("********************************************************************************");
	output(self.name .. " event has occurred:: SavingGame");
	inc_tab();
	
	-- saving library values
	self:save_value("__is_loaded_game", __is_loaded_game, context);
	__campaign_defense_loadstring = generate_campaign_defense_loadstring();
	self:save_value("__campaign_defense_loadstring", __campaign_defense_loadstring, context);
	
	self:process_saving_game_callbacks(context);
	
	dec_tab();
	output("********************************************************************************");
	output("");
	restore_tab();
end;
	

function campaign_manager:process_saving_game_callbacks(context)
	for i = 1, #self.saving_game_callbacks do
		self.saving_game_callbacks[i](context);
	end;
end;






-----------------------------------------------------------------------------
-- LoadingGame callback
-----------------------------------------------------------------------------

function campaign_manager:register_loading_game_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_loading_game_callback() called but supplied callback [" .. tostring(callback) .. "] is not a function");
		return false;
	end;
	
	table.insert(self.loading_game_callbacks, callback);
end;
	
	
function campaign_manager:loading_game(context)
	cache_tab();
	output("");
	output("********************************************************************************");
	output(self.name .. " event has occurred:: LoadingGame");
	inc_tab();
	
	self.game_loaded = true;
	
	-- loading library values
	__is_loaded_game = self:load_value("__is_loaded_game", false, context);
	__campaign_defense_loadstring = self:load_value("__campaign_defense_loadstring", "", context)
	
	self:process_loading_game_callbacks(context);
	
	dec_tab();
	output("********************************************************************************");
	output("");
	restore_tab();
end;
	

function campaign_manager:process_loading_game_callbacks(context)
	for i = 1, #self.loading_game_callbacks do
		self.loading_game_callbacks[i](context);
	end;
end;




-----------------------------------------------------------------------------
-- Saving and Loading values - writes the values and outputs to console
-----------------------------------------------------------------------------

function campaign_manager:save_value(name, value, context)
	output("Saving value " .. name .. " [" .. tostring(value) .. "]");
	self.game_interface:save_named_value(name, value, context);
end;


function campaign_manager:load_value(name, default, context)
	local retval = self.game_interface:load_named_value(name, default, context);
	output("Loading value " .. name .. " [" .. tostring(retval) .. "]");
	return retval;
end;


-----------------------------------------------------------------------------
-- is_multiplayer, returns true if this is a multiplayer game. Must only
-- be called after the game interface is created
-----------------------------------------------------------------------------

function campaign_manager:is_multiplayer()
	if not self.game_interface_created then
		script_error(self.name .. " ERROR: is_multiplayer() called before game_interface has been created!");
		return false;
	end;
	
	return self.is_multiplayer_campaign;
end;


-----------------------------------------------------------------------------
-- is_new_game, returns true if this is a new game, false otherwise.
-- Note that if this is called before the game has been loaded this will
-- return false and throw a script assert
-----------------------------------------------------------------------------

function campaign_manager:is_new_game()
	if not self.game_loaded then
		script_error(self.name .. " WARNING: is_new_game() called before the game has loaded, this call should happen later in the loading process. Returning false.");
		return false;
	end;
	
	return not __is_loaded_game;
end;


function campaign_manager:set_new_game(value)
	__is_loaded_game = not value;
end;


-----------------------------------------------------------------------------
-- get_local_faction, returns the name of the local faction (there should
-- only be one). If it doesn't exist yet throw an error
-----------------------------------------------------------------------------

function campaign_manager:get_local_faction()
	if not self.game_interface_created then
		script_error(self.name .. " ERROR: get_local_faction() called before game_interface has been created!");
		return "";
	end;
	
	return self.local_faction;
end;




-----------------------------------------------------------------------------
-- event_handler functions - these are passed to the
-- internally-created event_handler object
-----------------------------------------------------------------------------

function campaign_manager:add_listener(...)
	return self.eh:add_listener(...);
end;


function campaign_manager:remove_listener(...)
	return self.eh:remove_listener(...);
end;







-----------------------------------------------------------------------------
-- camera zoom limit
-----------------------------------------------------------------------------

-- if the game interface has been set up then call set_zoom_limit() on it immediately
function campaign_manager:set_default_zoom_limit(h_max, h_min)
	self.default_zoom_limit_h_max = h_max;
	self.default_zoom_limit_h_min = h_min;

	self:restore_zoom_limit();
end;


function campaign_manager:restore_zoom_limit()
	if self.game_interface_created and self.default_zoom_limit_h_max and self.default_zoom_limit_h_min then
		self.game_interface:set_zoom_limit(self.default_zoom_limit_h_max, self.default_zoom_limit_h_min);
	end;
end;


function campaign_manager:set_cinematic_zoom_limit()
	if self.game_interface_created then
		self.game_interface:set_zoom_limit(self.cinematic_zoom_limit_h_max, self.cinematic_zoom_limit_h_min);
	end;
end;













-----------------------------------------------------------------------------
-- create_force override - outputs to console, and attempts to verify that
-- the force was actually created
-----------------------------------------------------------------------------

function campaign_manager:create_force(faction_key, unit_list, region_key, x, y, id, command_queue, success_callback, fail_callback)
	if not is_string(faction_key) then
		script_error("ERROR: create_force() called but supplied faction key [" .. tostring(faction_key) .. "] is not a string");
		return;
	end;
	
	if not is_string(unit_list) then
		script_error("ERROR: create_force() called but supplied unit list [" .. tostring(unit_list) .. "] is not a string");
		return;
	end;
	
	if not is_string(region_key) then
		script_error("ERROR: create_force() called but supplied region key [" .. tostring(region_key) .. "] is not a string");
		return;
	end;
	
	if not is_number(x) or x < 0 then
		script_error("ERROR: create_force() called but supplied x co-ordinate [" .. tostring(x) .. "] is not a positive number");
		return;
	end;
	
	if not is_number(y) or y < 0 then
		script_error("ERROR: create_force() called but supplied y co-ordinate [" .. tostring(y) .. "] is not a positive number");
		return;
	end;
	
	if not is_string(id) then
		script_error("ERROR: create_force() called but supplied id [" .. tostring(id) .. "] is not a string");
		return;
	end;

	if not is_boolean(command_queue) then
		script_error("ERROR: create_force() called but supplied command queue switch [" .. tostring(command_queue) .. "] is not a boolean value");
		return;
	end;
	
	if not is_function(success_callback) and not is_nil(success_callback) then
		script_error("ERROR: create_force() called but supplied success callback [" .. tostring(success_callback) .. "] is not a function or nil");
		return;
	end;
	
	if not is_function(fail_callback) and not is_nil(fail_callback) then
		script_error("ERROR: create_force() called but supplied failure callback [" .. tostring(fail_callback) .. "] is not a function or nil");
		return;
	end;
	
	local faction = get_faction(scripting, faction_key);
	
	local num_forces = faction:military_force_list():num_items();
	
	-- if this command is going via the command queue then we won't be able to tell if the force was created immediately
	if command_queue then
		local listener_name = "campaign_manager_create_force_" .. id;
		self:add_listener(
			listener_name,
			"ScriptedForceCreated",
			true,
			function() self:force_created(id, listener_name, faction_key, x, y, success_callback, fail_callback) end,
			false
		);
		
		--Just a trigger after time???
		add_callback(function() self:force_not_created(id, listener_name, fail_callback) end, 0.5, listener_name);
	end;
	
	output("create_force() called:");
	inc_tab();
	
	output("faction_key: " .. faction_key);
	output("unit_list: " .. unit_list);
	output("region_key: " .. region_key);
	output("x: " .. tostring(x));
	output("y: " .. tostring(y));
	output("id: " .. id);
	output("command_queue: " .. tostring(command_queue));
	
	dec_tab();
	
	self.scripting.game_interface:create_force(faction_key, unit_list, region_key, x, y, id, command_queue);
	
	-- if we're not using the command queue then verify that the force was created immediately
	if not command_queue then
		if faction:military_force_list():num_items() > num_forces then
			self:force_created(id, listener_name, faction_key, x, y, success_callback, fail_callback);
			return true;
		else
			self:force_not_created(id, listener_name, fail_callback);
			return false;
		end;
	end;
end;


function campaign_manager:force_created(id, listener_name, faction_key, x, y, success_callback, fail_callback)
	if listener_name then
		cm:remove_listener(listener_name);
		remove_callback(listener_name);
	end;

	output("force with id " .. id .. " was created!");
	
	if not is_function(success_callback) then
		return;
	end;
	
	-- find the cqi of the force just created
	local character_list = get_faction(scripting, faction_key):character_list();
	
	for i = 0, character_list:num_items() - 1 do
		local char = character_list:item_at(i);
		
		if char:logical_position_x() == x and char:logical_position_y() == y then
			
			if char:has_military_force() and char:military_force():has_general() then
				success_callback(char:military_force():general_character():cqi());
				return;
			end;
		end;
	end;
	
	-- couldn't find a force in the specified position - not sure how this could be?
	output("Could not find the character with " .. id .. " what happened!!!!");
	
	if is_function(fail_callback) then
		output("I called the fail callback ")
		fail_callback();
	end;
end;


function campaign_manager:force_not_created(id, listener_name, fail_callback)
	if listener_name then
		cm:remove_listener(listener_name);
		remove_callback(listener_name);
	end;
	
	output("force with id " .. id .. " was not created!");
	
	if is_function(fail_callback) then
		fail_callback();
	end;
end;
