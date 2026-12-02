
__event_panel_auto_open_enabled = true;

-- toggle event panel auto open
function enable_event_panel_auto_open(new_value)
	local cm = get_cm();
	
	if new_value then
		if not __event_panel_auto_open_enabled then
			cm:override_ui("disable_event_panel_auto_open", false);
			__event_panel_auto_open_enabled = true;
		end;
	else
		if __event_panel_auto_open_enabled then			
			cm:override_ui("disable_event_panel_auto_open", true);
			__event_panel_auto_open_enabled = false;
		end;
	end;
end;


-- toggles lots of things to do with cinematics on or off
function activate_cinematic_cam(value)
	local cm = get_cm();

	enable_event_panel_auto_open(not value);
	
	if value then
		output("Activating cinematic cam");
		CampaignUI.ToggleCinematicBorders(true);
		cm:take_shroud_snapshot();
		cm:make_neighbouring_regions_visible_in_shroud();
		-- cm:override_ui("disable_settlement_labels", true);
		cm:override_ui("disable_advice_changes", true);
		cm:steal_user_input(true);
		cm:set_cinematic_zoom_limit();
	else
		output("De-activating cinematic cam");
		cm:restore_shroud_from_snapshot();
		-- cm:override_ui("disable_settlement_labels", false);
		cm:override_ui("disable_advice_changes", false);
		scripting.game_interface:steal_user_input(false);
		CampaignUI.ToggleCinematicBorders(false);
		cm:restore_zoom_limit();
	end
end;



-------------------------------------------------------
-------------------------------------------------------
--	CAMPAIGN CUTSCENE SCRIPT
-------------------------------------------------------
-------------------------------------------------------

__campaign_cutscene_debug = false;
__campaign_cutscene_list = {};



campaign_cutscene = {
	name = "",
	cutscene_length = 0,
	action_list = {},
	skip_callback = nil,
	is_debug = false,
	is_skippable = true,
	is_running = false,
	was_skipped = false,
	wait_offset = 0,
	skip_callback = nil,
	end_callback = nil,
	advisor_wait = false,
	skip_cam_x = false,
	skip_cam_y = false,
	skip_cam_h = false,
	skip_cam_r = false
};





function campaign_cutscene:new(name, length, end_callback)
	-- type-check our parameters
	if not is_string(name) then
		script_error("ERROR: tried to create a campaign_cutscene but supplied name [" .. tostring(name) .."] is not a string");
		return false;
	end;
	
	local full_name = "Campaign_Cutscene_" .. name;
	
	if not is_number(length) then
		script_error(full_name .. " ERROR: tried to create a campaign_cutscene but supplied length [" .. tostring(length) .. "] is not a number");
		return false;
	end;
	
	if not is_function(end_callback) then
		script_error(full_name .. " ERROR: tried to create a campaign_cutscene but supplied end callback [" .. tostring(end_callback) .. "] is not a function");
		return false;
	end;
		
	cc = {};
	
	setmetatable(cc, campaign_cutscene);
	self.__tostring = function() return TYPE_CAMPAIGN_CUTSCENE end;
	self.__index = self;
	
	cc.cm = get_cm();
	cc.name = full_name;
	cc.cutscene_length = length;
	cc.end_callback = end_callback;
	
	table.insert(__campaign_cutscene_list, cc);
	
	cc.action_list = {};
	
	return cc;
end;


function campaign_cutscene:set_debug(is_debug)
	if is_debug == nil then
		self.is_debug = true;
	else
		self.is_debug = is_debug;
	end;
end;


function campaign_cutscene:set_debug_all(is_debug)
	if is_debug == nil then
		__campaign_cutscene_debug = true;
	else
		__campaign_cutscene_debug = is_debug;
	end;
end;


function campaign_cutscene:set_skippable(skippable, callback)
	if value == nil then
		self.is_skippable = true;
	else
		self.is_skippable = skippable;
	end;
	
	if is_function(callback) then
		self.skip_callback = callback;
	end;
end;


function campaign_cutscene:set_skip_camera(x, y, h, r)
	if not is_number(x) or x < 0 then
		script_error(self.name .. " ERROR: set_skip_camera() called but supplied x value [" .. tostring(x) "] .. is not a positive number!");
		return false;
	end;
	
	if not is_number(y) or y < 0 then
		script_error(self.name .. " ERROR: set_skip_camera() called but supplied y value [" .. tostring(y) "] .. is not a positive number!");
		return false;
	end;
	
	if not is_number(h) or h < 0 then
		h = 1;
	end;
	
	if not is_number(r) or r < 0 then
		r = 0;
	end;
	
	if self.is_debug or __campaign_cutscene_debug then
		output(self.name .. " setting skip camera to x:" .. tostring(x) .. ", y:" .. tostring(y) .. ", h:" .. tostring(h) .. ", r:" .. tostring(r));
	end;
	
	self.skip_cam_x = x;
	self.skip_cam_y = y;
	self.skip_cam_h = h;
	self.skip_cam_r = r;
end;


function campaign_cutscene:is_any_cutscene_running()
	if #__campaign_cutscene_list == 0 then
		return false;
	end;
	
	for i = 1, #__campaign_cutscene_list do
		if __campaign_cutscene_list[i]:is_active() then
			return true;
		end;
	end;
	
	return false;
end;


function campaign_cutscene:is_active()
	return self.is_running;
end;


function campaign_cutscene:action(new_callback, new_delay)
	-- type-check parameters
	if not is_function(new_callback) then
		script_error(self.name .. " ERROR: trying to add an action but supplied action [" .. tostring(new_callback) .."] is not a function");
		return false;
	end;
	
	if not is_number(new_delay) then
		script_error(self.name .. " ERROR: trying to add an action but supplied action [" .. tostring(new_delay) .."] is not a number");
		return false;
	end;
	
	-- debug output
	if self.is_debug or __campaign_cutscene_debug then
		output(self.name .. " adding action " .. tostring(new_callback) .. " with delay " .. tostring(new_delay));
	end;
	
	-- add action to our list
	for i = 1, #self.action_list do
		if self.action_list[i].delay > new_delay then
			table.insert(self.action_list, i, {callback = new_callback, delay = new_delay});
			return true;
		end;
	end;
	
	table.insert(self.action_list, {callback = new_callback, delay = new_delay});
	return true;
end;


function campaign_cutscene:start()
	if self:is_any_cutscene_running() then
		script_error(self.name .. " ERROR: cannot start, another cutscene is running!");
		
		return false;
	end;
		
	-- activate cinematic camera
	activate_cinematic_cam(true);
	
	-- start listening for advice dismissed if necessary
	if self.is_skippable then
		self.cm:add_listener(
			self.name .. "_advice_closed",
			"ComponentLClickUp",
			function(context) return context.string == "button_close" end,
			function() self:skip() end,
			false
		);
	end;
	
	self:action(function() self:finish() end, self.cutscene_length, self.name);
	
	-- set internal is_running flag
	self.is_running = true;
	
	-- debug output
	if self.is_debug or __campaign_cutscene_debug then
		output(self.name .. " is starting");
	end;
		
	-- start processing actions
	self:process_next_action(1);
	
	return true;
end;



-- performs the next action
function campaign_cutscene:process_next_action(action_ptr)
	if not self.is_running then
		script_error(self.name .. " WARNING:  tried to process an action while not active, the action didn't happen.");		
		return false;
	end;
		
	if action_ptr > #self.action_list then		
		return false;
	end;
	
	-- see if we have to wait for advice to complete
	if self.advisor_wait then
		if conditions.is_advice_audio_playing() then
			-- Advice is playing and we have been instructed to wait for it to complete.
			-- Let's try again in a bit and see if the advice has finished
			add_callback(function() self:process_next_action(action_ptr) end, 0.5, self.name);
			self.wait_offset = self.wait_offset + 500;
			return false;
		else
			-- advisor_wait is true but there is no advice playing, so we can set it to false again
			self.advisor_wait = false;
		end;	
	end;
		
	local next_action = self.action_list[action_ptr];
	local further_action = nil;
	
	if action_ptr < #self.action_list then
		further_action = self.action_list[action_ptr + 1];
	end;
	
	-- debug output
	if self.is_debug or __campaign_cutscene_debug then
		output(self.name .. " : processing action " .. action_ptr .. " [" .. tostring(next_action.callback) .. "]");
	end;
		
	-- call the next_action callback
	next_action.callback();
	
	-- if the further_action (what we do after next_action) is due to happen at a later time
	-- as the next_action then queue that up, else run it now. If further_action doesn't exist
	-- then do nothing, we have got to the end of the cutscene
	if further_action then
		if further_action.delay > next_action.delay then
			add_callback(function() self:process_next_action(action_ptr + 1) end, (further_action.delay - next_action.delay), self.name);
		else
			self:process_next_action(action_ptr + 1);
		end;
	end;
end;





-- called if we want the cutscene system to wait for the advisor to finish speaking
function campaign_cutscene:wait_for_advisor()
	self.advisor_wait = true;
end;




-- Takes a faction, region key, settlement position x, settlement position y and a threshold distance.
-- Function reveals the settlement for the given faction when the camera gets within the given
-- threshold of the given x/y position. If the cutscene finishes naturally without the condition
-- triggering, the cutscene will report how close the camera got.
function campaign_cutscene:reveal_region_by_proximity(region_name, prox)
	if not is_string(region_name) then
		script_error(self.name .. " ERROR: reveal_region_by_proximity() called but supplied region [" .. tostring(region_name) .. "] is not a string");
		return false;
	end;
	
	if not is_number(prox) or prox < 0 then
		script_error(self.name .. " ERROR: reveal_region_by_proximity() called but supplied proximity [" .. tostring(prox) "] .. is not a positive number");
		return false;
	end;
	
	local faction_name = self.cm:get_local_faction();
	local region = get_region(cm.scripting, region_name);
	
	if not region then
		script_error(self.name .. " ERROR: reveal_region_by_proximity() called but supplied region [" .. tostring(region_name) .. "] is not a valid region key");
		return false;
	end;
	
	local x = region:settlement():display_position_x();
	local y = region:settlement():display_position_y();
	
	-- output(self.name .. ":reveal_region_by_proximity() found " .. region_name .. " at [" .. x .. ", " .. y .. "]");
		
	self:reveal_region_by_proximity_action(faction_name, region_name, x, y, prox, 50000);
end;



-- business end of the function above
function campaign_cutscene:reveal_region_by_proximity_action(faction_name, region_name, x, y, prox, closest)
	if not self.is_running then
		if not self.was_skipped then
			output(self.name .. " WARNING: reveal_region_by_proximity() for region " .. region_name .. " is still running at the end of the cutscene, given proximity was " .. prox .. " but the camera didn't get closer than " .. closest .. " - adjust your proximity to fit");
		end;
		return false;
	end;
	
	local cam_x, cam_y = CampaignUI.GetCameraPosition();	
	local curr_distance = ((x - cam_x) ^ 2 + (y - cam_y) ^ 2) ^ 0.5;
	
	if curr_distance < prox then
		self.cm:make_region_visible_in_shroud(faction_name, region_name);
		--if self.is_debug or __campaign_cutscene_debug then
			output(self.name .. " making " .. region_name .. " visible for " .. faction_name .. ", camera is at distance " .. curr_distance .. " from [" .. x .. ", " .. y .."] which is less than the supplied proximity " .. prox);
		--end;
	else
		if curr_distance < closest then
			closest = curr_distance;
		end;
		
		add_callback(function() self:reveal_region_by_proximity_action(faction_name, region_name, x, y, prox, closest) end, 0.2, self.name);
	end;
end;








-- called when the campaign intro is skipped
function campaign_cutscene:skip()
	if not self.is_running then
		return false;
	end;
	
	output(self.name .. " has been skipped");
	
	self.cm:stop_camera();
	self.cm:dismiss_advice();
	
	self.was_skipped = true;
	
	-- kill any running process
	remove_callback(self.name);
	
	-- reposition camera if we have a skip camera
	if self.skip_cam_x then
		CampaignUI.SetCameraTargetInstant(self.skip_cam_x, self.skip_cam_y);
		CampaignUI.SetCameraZoom(self.skip_cam_h);
		CampaignUI.SetCameraHeading(self.skip_cam_r);
	end;
	
	-- run the skip callback if we have one
	if is_function(self.skip_callback) then
		self.skip_callback();
	end;
	
	self:release();
end




-- called when the campaign intro finishes without skipping
function campaign_cutscene:finish()
	if self.is_debug or __campaign_cutscene_debug then
		output(self.name .. " is finishing");
	end;
	
	self:release();
end




-- cleans up the campaign_cutscene, called when it finishes for either reason
function campaign_cutscene:release()
	-- deactivate cinematic camera
	activate_cinematic_cam(false);
	
	-- stop listening for advice being dismissed
	if self.is_skippable then
		self.cm:remove_listener(self.name .. "_advice_closed");
	end;
		
	-- set internal is_running flag
	self.is_running = false;
	
	if self.wait_offset > 0 then
		output(self.name .. " was " .. self.wait_offset .. "ms longer than specified due to waiting for advice to complete.");
	end;

	if is_function(self.end_callback) then
		self.end_callback();
	end;
end;




-- skips any running campaign cutscene
function skip_all_campaign_cutscenes()
	for i = 1, #__campaign_cutscene_list do
		local curr_cutscene = __campaign_cutscene_list[i];

		curr_cutscene:skip();
	end;
end;



function OnKeyPressed(key, is_key_up)
	if is_key_up == true then
		if key == "ESCAPE" or key == "SPACE" then
			output("Escape or space pressed");
			
			skip_all_campaign_cutscenes();
		end;
	end;
end;