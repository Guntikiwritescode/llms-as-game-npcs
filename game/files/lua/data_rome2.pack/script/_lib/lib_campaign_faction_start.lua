

-------------------------------------------------------
-------------------------------------------------------
--	FACTION START SCRIPT
-------------------------------------------------------
-------------------------------------------------------

__faction_start_playing = false;	-- failsafe, there should be only one intro but we check this just in case

faction_start = {
	name = "",
	default_x = 0,
	default_y = 0,
	default_heading = 0,
	default_zoom = 0,
	intro_cutscene_callback = nil,
	new_sp_game_callback = nil,
	each_sp_game_callback = nil,
	new_mp_game_callback = nil,
	each_mp_game_callback = nil
};


function faction_start:new(name, x, y, zoom, heading)
	-- type-check our parameters
	if not is_string(name) then
		script_error("ERROR: tried to create a faction_start but supplied name [" .. tostring(name) .."] is not a string");
		return false;
	end;
	
	local full_name = "Faction_Start_" .. name;
	
	if not is_number(x) then
		script_error(full_name .. " ERROR: tried to create a faction_start but supplied default x camera co-ordinate [" .. tostring(x) .."] is not a number");
		return false;
	end;

	if not is_number(y) then
		script_error(full_name .. " ERROR: tried to create a faction_start but supplied default y camera co-ordinate [" .. tostring(y) .."] is not a number");
		return false;
	end;
	
	heading = heading or 0;
	zoom = zoom or 1;
	
	if not is_number(heading) then
		script_error(full_name .. " ERROR: tried to create a faction_start but supplied default heading [" .. tostring(heading) .."] is not a number");
		return false;
	end;
	
	if not is_number(zoom) then
		script_error(full_name .. " ERROR: tried to create a faction_start but supplied default zoom [" .. tostring(zoom) .."] is not a number");
		return false;
	end;
	
	fs = {};
	
	setmetatable(fs, faction_start);
	self.__tostring = function() return TYPE_FACTION_START end;
	self.__index = self;
	
	local cm = get_cm();
	fs.cm = cm;
	fs.name = full_name;
	
	-- if the x or y co-ordinates are 0 or less then we use the display position of the faction leader instead
	fs.default_x = x;
	fs.default_y = y;
		
	fs.default_heading = heading;
	fs.default_zoom = zoom;
	
	return fs;
end;


function faction_start:register_intro_cutscene_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_intro_cutscene_callback() called but supplied object [" .. tostring(callback) .. "] is not a function");
		return false;
	end;
	
	self.intro_cutscene_callback = callback;
	
	-- hack: if this is the first turn, suppress the event panel
	enable_event_panel_auto_open(false);	
end;


function faction_start:register_new_sp_game_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_new_sp_game_callback() called but supplied object [" .. tostring(callback) .. "] is not a function");
	end;
	
	self.new_sp_game_callback = callback;
end;


function faction_start:register_each_sp_game_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_each_sp_game_callback() called but supplied object [" .. tostring(callback) .. "] is not a function");
	end;
	
	self.each_sp_game_callback = callback;
end;


function faction_start:register_new_mp_game_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_new_mp_game_callback() called but supplied object [" .. tostring(callback) .. "] is not a function");
	end;
	
	self.new_mp_game_callback = callback;
end;


function faction_start:register_each_mp_game_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: register_each_mp_game_callback() called but supplied object [" .. tostring(callback) .. "] is not a function");
	end;
	
	self.each_mp_game_callback = callback;
end;


-- this faction_start is starting. There should only be one
function faction_start:start(should_show_cutscene)
	if __faction_start_playing then
		script_error(self.name .. " ERROR: Tried to start a faction_start but another faction_start " .. tostring(__faction_start_playing) .. " is already playing - there should be only one of these!");
		return false;
	end;
	
	local is_multiplayer = CampaignUI.IsMultiplayer();
		
	-- if it's a new game, then call the appropriate new game callback
	if self.cm:is_new_game() then
		if is_multiplayer then
			-- this is a new multiplayer game. Call our new game function, if 
			-- we have one, then set the camera to the default position
			if is_function(self.new_mp_game_callback) then
				self.new_mp_game_callback();
			end;
		else
			-- this is a new singleplayer game
			
			-- call new game callback, if we have one
			if is_function(self.new_sp_game_callback) then
				self.new_sp_game_callback();
			end;
		end;
	end;
	
	-- the new game callback has now been called, if it existed.
	-- next, call the each game callback (if it exists)
	if is_multiplayer then
		if is_function(self.each_mp_game_callback) then
			self.each_mp_game_callback();
		end;
	else
		if is_function(self.each_sp_game_callback) then
			self.each_sp_game_callback();
		end;
	end;
	
	-- all stuff that needs to be set up is now set up. Now we work
	-- out what to do with the camera/intro cutscene/etc
	
	if self.cm:is_new_game() then
		self.cm:set_new_game(false);
		
		if self.intro_cutscene_callback and should_show_cutscene and not is_multiplayer then
			-- this is a new game, we have a cutscene, we should show it and it's a sp campaign,
			-- so show the cutscene!
			self.intro_cutscene_callback();
			return;
		end;
		
		-- otherwise, set the camera to the default position
		self:set_camera_to_default();
	end;
			
	enable_event_panel_auto_open(true);
	self.cm:restore_zoom_limit();
end;


function faction_start:set_camera_to_default()
	output(self.name .. ": starting camera at default position");
	
	CampaignUI.SetCameraZoom(self.default_zoom);
	CampaignUI.SetCameraHeading(self.default_heading);	
	CampaignUI.SetCameraTargetInstant(self.default_x, self.default_y);
end;






