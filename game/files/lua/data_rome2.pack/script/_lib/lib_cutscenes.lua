
__Cutscene_List = {}
--[[
function Esc_Key_Pressed()
	--bm:out("Esc_Key_Pressed!!! Size of __Cutscene_List is " .. #__Cutscene_List);

	if #__Cutscene_List == 0 then
		return;
	end;
	
	for i = 1, #__Cutscene_List do
		if __Cutscene_List[i]:is_active() then
			__Cutscene_List[i]:skip();
			return;
		end;
	end;
end;
]]

----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------
--
--	CUTSCENES
--
--	Wrapper for all cutscene functionality
--
----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------

POS_Sound_Origin = v(0, 0);

cutscene = {
	-- startup and internal params
	bm = nil,
	my_subtitles = nil,
	cam = nil,
	name = "",
	uc_playersarmy = nil,
	end_callback = nil,
	cutscene_length = 0,
	action_list = nil,
	action_ptr = 1,
	cumulative_time = 0,
	is_running = false,
	start_time = 0,
	wait_offset = 0,
	advisor_wait = false,
	vo_wait = false,
	restore_cam_pos = nil,
	restore_cam_target = nil,
	
	-- skipping params
	skippable = true,
	skip_cam_pos = nil,
	skip_cam_target = nil,
	skip_callback = nil,
	
	-- debug
	is_debug = false,
	hide_ui_in_debug = false,
	
	-- music
	music = nil,
	music_fade_in = nil,
	music_fade_out = nil,
	music_resume_auto_playback = true,
	
	-- misc params
	intro_pan_time = 0,
	do_not_end = false,
	post_cutscene_fade_time = 0.5,
	relative_mode = false,
	restore_cam_time = -1,
	suppress_unit_vo = true,
	close_advisor_on_end = true,
	wait_for_advisor_on_end = true,
	wait_for_vo_on_end = true,
	should_enable_ui_on_end = true,
	debug_timestamps = false,
	should_release_players_army = true,
	show_cinematic_bars = true
}




function cutscene:new(name, uc_playersarmy, cutscene_length, end_callback)
	if not is_string(name) then
		script_error("ERROR: Tried to create cutscene but given name " .. tostring(name) .. " is not a string!");
		
		return false;
	end;
	
	if not is_unitcontroller(uc_playersarmy) then
		script_error("ERROR: Tried to create cutscene " .. name .. " but the given player's unitcontroller " .. tostring(uc_playersarmy) .. " is not a valid unitcontroller!");
		
		return false;
	end;
	
	if not is_number(cutscene_length) or cutscene_length <= 0 then
		script_error("ERROR: Tried to create cutscene " .. name .. " but given length " .. tostring(cutscene_length) .. " is not a positive number!");
		
		return false;
	end;
	
	if not is_function(end_callback) then
		script_error("ERROR: Tried to create cutscene " .. name .. " but given callback " .. tostring(end_callback) .. " is not a function!");
		
		return false;
	end;
	
	local c = {};
	setmetatable(c, self);
	self.__tostring = function() return TYPE_CUTSCENE_MANAGER end;
	self.__index = self;
		
	c.bm = get_bm();
	c.my_subtitles = get_bm():subtitles();
	c.my_subtitles:change_if_borders_drawn(false);
	c.cam = bm:camera();
	c.action_list = {};
	c.sounds = {};
	c.name = name;
	c.uc_playersarmy = uc_playersarmy;
	c.cutscene_length = cutscene_length;
	c.end_callback = end_callback;
	
	table.insert(__Cutscene_List, c);
	
	return c;
end;

--
-- returns subtitles object
--
function cutscene:subtitles()
	return self.my_subtitles;
end;

--
-- set skipping params
--
function cutscene:set_skippable(skippable, skip_callback)
	if self.is_running then
		script_error(self.name .. " ERROR: trying to set skippable status of a running cutscene!");
		
		return false;
	end;

	self.skippable = skippable;
	
	if is_function(skip_callback) then
		self.skip_callback = skip_callback;
	end;
end;


function cutscene:set_skip_camera(skip_cam_pos, skip_cam_target)
	if self.is_running then
		script_error(self.name .. " ERROR: trying to set skip cam on a running cutscene!");
		
		return false;
	end;

	if not is_vector(skip_cam_pos) then
		script_error(self.name .. " ERROR: tried to set skip cam but position given " .. tostring(skip_cam_pos) .. " is not a valid vector!");
		
		return false;
	end;
	
	if not is_vector(skip_cam_target) then
		script_error(self.name .. " ERROR: tried to set skip cam but target given " .. tostring(skip_cam_target) .. " is not a valid vector!");
		
		return false;
	end;
	
	self.skip_cam_pos = skip_cam_pos;
	self.skip_cam_target = skip_cam_target;
end;


--
-- set debug
--

function cutscene:set_debug(is_debug, hide_ui_in_debug)
	if is_debug == nil then
		self.is_debug = true;
	else
		self.is_debug = is_debug;
	end;
	
	self.hide_ui_in_debug = hide_ui_in_debug;
end;



--
--	set up music
--

function cutscene:set_music(music_event, fade_in, fade_out)
	if self.is_running then
		script_error(self.name .. " ERROR: trying to set music on a running cutscene");
		
		return false;
	end;
	
	if not is_string(music_event) then
		script_error(self.name .. " ERROR: trying to set music but supplied event argument " .. tostring(music_event) .. " is not a string");
		
		return false;
	end;
	
	if (not is_nil(fade_in)) and (not is_number(fade_in)) then
		script_error(self.name .. " ERROR: trying to set music but supplied fade_in argument " .. tostring(fade_in) .. " is not a number");
		
		return false;
	end;
	
	if (not is_nil(fade_out)) and (not is_number(fade_out)) then
		script_error(self.name .. " ERROR: trying to set music but supplied fade_out argument " .. tostring(fade_out) .. " is not a number");
		
		return false;
	end;

	self.music = music_event;
	self.music_fade_in = fade_in;
	self.music_fade_out = fade_out;
end;


function cutscene:set_music_resume_auto_playback(new_value)
	if not is_boolean(new_value) then
		script_error(self.name .. " ERROR: set_music_resume_auto_playback() called with a non boolean parameter " .. tostring(new_value));
	
		return false;
	end;
	
	self.music_resume_auto_playback = new_value;
end;


--
--	set up misc parameters
--

function cutscene:set_do_not_end(new_value)
	if new_value == false then
		self.do_not_end = false;
	else
		self.do_not_end = true;
	end;
end;


function cutscene:set_intro_pan_time(new_value)
	if not is_number(new_value) or new_value < 0 then
		script_error(self.name .. " ERROR: set_intro_pan_time called but supplied time [" .. tostring(new_value) .."] is not a non-negative number");
		return false;
	end;
	
	self.intro_pan_time = new_value;
end;


function cutscene:set_post_cutscene_fade_time(new_value)
	if not is_number(new_value) or new_value < 0 then
		script_error(self.name .. " ERROR: set_post_cutscene_fade_time called with an invalid parameter " .. tostring(new_value));
		
		return false;
	end;
	
	self.post_cutscene_fade_time = new_value;
end;


function cutscene:suppress_unit_voices(new_value)
	if self.is_running then
		script_error(self.name .. " ERROR: trying to suppress unit voices on a running cutscene");
		
		return false;
	end;
	
	if new_value then
		self.suppress_unit_vo = true;
	else
		self.suppress_unit_vo = false;
	end;
end;


function cutscene:set_relative_mode()
	if #self.action_list > 0 then
		script_error(self.name .. " ERROR: trying to set relative mode after already adding actions");

		return false;
	end;
	
	self.relative_mode = true;
end;


function cutscene:set_wait_for_advisor_on_end(new_value)
	if new_value == false then
		self.wait_for_advisor_on_end = false;
	else
		self.wait_for_advisor_on_end = true;
	end;
end;


function cutscene:set_wait_for_vo_on_end(new_value)
	if new_value == false then
		self.wait_for_vo_on_end = false;
	else
		self.wait_for_vo_on_end = true;
	end;
end;


function cutscene:set_close_advisor_on_end(new_value)
	if new_value == nil then
		self.close_advisor_on_end = true;
	else
		self.close_advisor_on_end = new_value;
	end;
end;


function cutscene:set_restore_cam_time(new_value)
	if not is_number(new_value) then
		script_error(self.name .. " ERROR: trying to set restore cam time but value given " .. tostring(new_value) .. " is not a number!");
		
		return false;
	end;
	
	self.restore_cam_time = new_value;
end;


function cutscene:set_restore_cam(new_pos, new_targ)
	if not is_vector(new_pos) then
		script_error(self.name .. " ERROR: trying to set restore cam but position given [" .. tostring(new_pos) .. "] is not a vector!");
		
		return false;
	end;
	
	if not is_vector(new_targ) then
		script_error(self.name .. " ERROR: trying to set restore cam but target given [" .. tostring(new_targ) .. "] is not a vector!");
		
		return false;
	end;
	
	self.restore_cam_pos = new_pos;
	self.restore_cam_target = new_targ;
end;


function cutscene:enable_debug_timestamps(new_value)
	if new_value == nil or new_value then
		self.debug_timestamps = true;
	else
		self.debug_timestamps = false;
	end;
end;


function cutscene:enable_ui_on_end(new_value)
	if new_value == nil or new_value then
		self.should_enable_ui_on_end = true;
	else
		self.should_enable_ui_on_end = false;
	end;
end;


function cutscene:set_should_release_players_army(new_value)
	if new_value == nil or new_value then
		self.should_release_players_army = true;
	else
		self.should_release_players_army = false;
	end;
end;


function cutscene:set_show_cinematic_bars(new_value)
	if new_value == nil or new_value then
		self.show_cinematic_bars = true;
	else
		self.show_cinematic_bars = false;
	end;
end;


function cutscene:is_any_cutscene_running()
	if #__Cutscene_List == 0 then
		return false;
	end;
	
	for i = 1, #__Cutscene_List do
		if __Cutscene_List[i]:is_active() then
			return true;
		end;
	end;
	
	return false;
end;


-- returns whether the cutscene is currently active
function cutscene:is_active()
	return self.is_running;
end;



--
--	Start the cutscene
--

function cutscene:start()
	if self:is_any_cutscene_running() then
		script_error(self.name .. " ERROR: cannot start, another cutscene is running!");
		
		return false;
	end;
	
	self.start_time = timestamp_tick;
	
	bm:out("Starting cutscene " .. self.name);
			
	-- increase max camera height, disable shake and anchor
	bm:callback(function() bm:out(self.name .. " changing height range"); self.cam:change_height_range(0, 100) end, self.intro_pan_time, self.name);
	self.cam:disable_shake();
	self.cam:disable_anchor_to_army();
	
	-- clear advisor
	self.bm:stop_advisor_queue();
	
	-- prevent user input
	if not self.is_debug then
		self.bm:steal_input_focus();
	end;
	
	-- set camera mode to TW-cam
	self.bm:enable_cinematic_camera(true);
	
	-- set battle speed to normal
	self.bm:modify_battle_speed(1);	
	
	-- prevent battle time from elapsing
	self.bm:change_conflict_time_update_overridden(true);
	
	-- show or hide the ui depending on flag setup
	if self.is_debug then
		if self.hide_ui_in_debug then
			-- hide the ui
			bm:out("Hiding UI");
			self.bm:enable_cinematic_ui(true, true, false);
		else
			-- show the ui
			bm:out("Showing UI");
			self.bm:enable_cinematic_ui(false, true, false);
		end;
	elseif self.show_cinematic_bars then
		-- hide the UI
		self.bm:enable_cinematic_ui(true, false, true);
	else
		-- hide the UI but with no cinematic bars
		self.bm:enable_cinematic_ui(true, false, false);
	end;
		
	-- subtitle alignment
	self.my_subtitles:set_alignment("bottom_centre");
	self.my_subtitles:begin("bottom_centre");

	-- sort out the music
	if self.music then
		self.bm:set_music_auto_playback(false);	
		
		-- music in
		if self.music_fade_in then
			self.bm:play_music_custom_fade(self.music, self.music_fade_in);
		else
			self.bm:play_music(self.music);
		end;
		
		-- music out
		if self.music_resume_auto_playback then
			if self.music_fade_out then
				self:action(function() self.bm:stop_music_custom_fade(self.music_fade_out) end, self.cutscene_length - (self.music_fade_out * 1000));
			else
				self:action(function() self.bm:stop_music() end, self.cutscene_length);
			end;
			
			self:action(function() self.bm:set_music_auto_playback(true) end, self.cutscene_length - self.music_fade_out);
		end;		
	end;
	
	-- suppress general unit vo (responses etc) during cutscene
	if self.suppress_unit_vo then
		self.bm:suppress_unit_voices(true);
		self.bm:suppress_unit_musicians(true);
	end;
		
	self.action_ptr = 1;
	
	-- a bit of hackery to force absolute timing when we queue up the end of the cutscene
	local temp_relative_mode = self.relative_mode;
	self.relative_mode = false;
	
	if not self.do_not_end then
		if self.wait_for_vo_on_end then
			self:action(function() self:wait_for_vo() end, self.cutscene_length);
		end;
		
		if self.wait_for_advisor_on_end then
			self:action(function() self:wait_for_advisor() end, self.cutscene_length);
		end
		
		self:action(function() self:finish() end, self.cutscene_length, true);
	end;
	
	self.relative_mode = temp_relative_mode;
	
	-- take control of the player's army to prevent the player from ordering it around during the cutscene
	self.uc_playersarmy:take_control();	
	
	-- set up restore camera if we need to
	if self.restore_cam_time >=0 and not self.restore_cam_pos and not self.restore_cam_target then
		self.restore_cam_pos = self.cam:position();
		self.restore_cam_target = self.cam:target();
	end;
	
	-- if this cutscene is skippable then register the ESC key listener
	if self.skippable then
		--self.bm:steal_escape_key();
		self.bm:register_esc_key_callback(self.name, function() self:skip() end);
	end;
	
	self.is_running = true;
	
	-- enable debug timestamps if necessary
	if self.debug_timestamps then
		self:output_debug_timestamp();
	end;
		
	-- start processing our actions
	self:process_next_action();
		
	return true;
end;


function cutscene:output_debug_timestamp(count)
	if not self.is_running then
		return;
	end;

	count = count or 0;
	
	self.bm:out("\t\t" .. self.name .. " tick " .. count .. " [" .. count * 100 .. "ms after start]");
	
	self.bm:callback(function() self:output_debug_timestamp(count + 1) end, 100, self.name);
end;


-- called if we want the cutscene system to wait for the advisor to finish speaking
function cutscene:play_sound(sound)
	if not is_battlesoundeffect(sound) then
		script_error(self.name .. " ERROR: play_sound() called but supplied object [" .. tostring(sound) .. "] is not a battle_sound_effect");
		return false;
	end;

	table.insert(self.sounds, sound);
	
	play_sound(POS_Sound_Origin, sound);
end;



function cutscene:is_playing_sound()
	for i = 1, #self.sounds do
		local curr_sound = self.sounds[i];
		
		if curr_sound:is_playing() then
			return true;
		end;
	end;
	
	return false;
end;



-- called if we want the cutscene system to wait for the advisor to finish speaking
function cutscene:wait_for_advisor()
	self.advisor_wait = true;
end;


-- called if we want the cutscene system to wait for some subtitled vo to finish speaking
function cutscene:wait_for_vo()
	self.vo_wait = true;
end;


-- perform the next action in the cutscene action list
function cutscene:process_next_action()
	if not self.is_running then
		script_error(self.name .. " WARNING:  tried to process an action while not active, the action didn't happen.");		
	
		return false;
	end;

	if self.action_ptr > #self.action_list then		
		return false;
	end;
		
	--action_time is the absolute time from the battle start that we reckon the next action should take place
	local action_time = self.start_time + self.action_list[self.action_ptr].delay + self.wait_offset;
		
	--if it's not time for the next action to be processed, then check again when it is
	if action_time > (timestamp_tick + time_increment_ms) then
		local next_time = self.action_list[self.action_ptr].delay + self.wait_offset - (timestamp_tick - self.start_time)
		self.bm:callback(function() self:process_next_action() end, next_time, self.name);
		
		return false;	
	end;
	
	--check if the advisor has finished (if we need to). If it's not finished, wait 500ms and try again
	if self.advisor_wait then
		if self:is_playing_sound() then
		-- if not self.bm:advice_finished() then
			self.wait_offset = self.wait_offset + 500;
			self.bm:callback(function() self:process_next_action() end, 500, self.name);
			
			return false;
		else
			self.advisor_wait = false;
		end;
	end;
	
	
	--check if subtitle vo has finished (if we need to). If it's not finished, wait 500ms and try again
	if self.vo_wait then
		-- if not self.bm:vo_finished() then
		if self:is_playing_sound() then
			self.wait_offset = self.wait_offset + 500;
			self.bm:callback(function() self:process_next_action() end, 500, self.name);
			
			return false;
		else
			self.vo_wait = false;
		end;
	end;
	
	if self.is_debug then
		self.bm:out(self.name .. " : processing action " .. self.action_ptr);
	end;
		
	--call the current action in the queue, and then speculatively try the next in the queue (unless this is the last action)
	self.action_list[self.action_ptr].callback();
	
	if not self.action_list[self.action_ptr].is_terminator then
		self.action_ptr = self.action_ptr + 1;
		
		-- can't remember why we do this :S Maybe in case the previous callback steals the escape key itself
		--if self.skippable and self.is_running then
			--self.bm:steal_escape_key();
		--end;
		
		self:process_next_action();
	end;
	
	return true;
end;


-- add an action to the cutscene
function cutscene:action(new_callback, new_delay, new_is_terminator)
	if self.is_running then
		script_error(self.name .. " WARNING: trying to add an action to a running cutscene! You can't do this!");
		
		return false;
	end;
	if new_delay > self.cutscene_length then
		script_error(self.name .. " WARNING: trying to add an action past the end of a cutscene! You can't do this!");
		
		return false;
	end;
	
	new_is_terminator = new_is_terminator or false;
	
	if self.relative_mode then
		-- add action to list in relative timing mode
		self.cumulative_time = self.cumulative_time + new_delay;
		
		table.insert(self.action_list, {callback = new_callback, delay = self.cumulative_time, is_terminator = new_is_terminator});
		return true;
	else
		-- add action to list in absolute timing mode
		for i = 1, #self.action_list do
			if self.action_list[i].delay > new_delay then
				table.insert(self.action_list, i, {callback = new_callback, delay = new_delay, is_terminator = new_is_terminator});
				return true;
			end;
		end;
		
		table.insert(self.action_list, {callback = new_callback, delay = new_delay, is_terminator = new_is_terminator});
		return true;
	end;
	
	return false;
end;


-- called when the cutscene is skipped
function cutscene:skip()
	if not self:is_active() then
		script_error(self.name .. " WARNING: skip() called when not running");
		
		return false;
	end;

	self.bm:remove_process(self.name);
	
	-- stop any currently-playing sounds
	for i = 1, #self.sounds do
		stop_sound(self.sounds[i]);
	end;
	
	-- unregister this function as an ESC key listener
	self.bm:unregister_esc_key_callback(self.name);
	
	-- fade to black over 0.1 seconds if there's a fade-in time
	if self.post_cutscene_fade_time > 0 then
		self.cam:fade(true, 0.1);
	end;
	
	-- after 0.2 seconds, skip the cutscene
	self.bm:callback(
		function()
			-- stop music
			if self.music then
				self.bm:stop_music();
				self.bm:set_music_auto_playback(true);
			end;
			
			-- if we're set to never end, then we will always come through here so don't bother with output
			if not self.do_not_end then
				self.bm:out("Skipping remainder of cutscene " .. tostring(self.name));
			end;
			
			if self.skip_callback then
				self.skip_callback();
			end;
	
			if self.skip_cam_pos and self.skip_cam_target then
				self.bm:camera():move_to(self.skip_cam_pos, self.skip_cam_target, 0, false, 0);
			else
				if self.restore_cam_time >= 0 and self.restore_cam_pos and self.restore_cam_target then	
				
					-- if we have faded to black, then instruct the next function to cut rather than pan
					local should_cut = false;
				
					if self.post_cutscene_fade_time > 0 then
						should_cut = true;
					end;					
				
					self:restore_camera_and_release(should_cut);
				
					return;
				end;
			end;
			
			self:release()
		end,
		200
	);
end;


-- called when the cutscene finishes without skipping
function cutscene:finish()
	-- unregister this function as an ESC key listener
	self.bm:unregister_esc_key_callback(self.name);

	if self.restore_cam_time >= 0 and self.restore_cam_pos and self.restore_cam_target then		
		self:restore_camera_and_release();
		
		return;
	end;
		
	self:release();
end;


function cutscene:restore_camera_and_release(should_cut)
	local restore_time = self.restore_cam_time;
	
	if should_cut then
		restore_time = 0;
	end;

	-- move camera to end position
	self.bm:camera():move_to(self.restore_cam_pos, self.restore_cam_target, restore_time, false, 0);
		
	-- call release when we're back
	if restore_time == 0 then
		self:release();
	else
		self.bm:callback(function() self:release() end, (restore_time * 1000), self.name);
	end;
end;


function cutscene:release()
	if not self.is_debug then
		self.bm:release_input_focus();
	end;
			
	-- Set camera/ui back to default (make sure we haven't 
	-- launched straight into another cutscene first)
	self.bm:callback(
		function()				
			if not self:is_any_cutscene_running() then				
				-- disable the cinematic ui (if it's enabled)
				if self.should_enable_ui_on_end and (not self.is_debug or self.hide_ui_in_debug) then
					self.bm:enable_cinematic_ui(false, true, false);
				end;
			
				self.cam:enable_anchor_to_army();
				self.cam:change_height_range(-1, -1);
				self.cam:enable_shake();
				self.bm:enable_cinematic_camera(false);
				
				-- perform fade-in (if we have to)
				if self.post_cutscene_fade_time > 0 then
					self.cam:fade(false, self.post_cutscene_fade_time);
				end;
			end;
		end, 
		100,
		"Cutscene_Camera_Anchor"
	);
	
	-- wait a while before unsuppressing unit voices (so they
	-- don't start gabbling immediately after cutscene ends)
	self.bm:callback(
		function()
			if not self:is_any_cutscene_running() and self.suppress_unit_vo then
				self.bm:suppress_unit_voices(false);
				self.bm:suppress_unit_musicians(false);
			end;
		end,
		2000,
		"Cutscene_Unsuppress_Unit_Voices"
	);
		
	-- allow battle time to start elapsing
	self.bm:change_conflict_time_update_overridden(false);
	
	self.bm:out("Ending cutscene " .. tostring(self.name));
	self.is_running = false;
	
	-- the cutscene may have been delayed due to waiting for stuff, if so inform the user
	if self.wait_offset > 0 then
		self.bm:out("Cutscene " .. self.name .. " was " .. self.wait_offset .. "ms longer than specified due to waiting for VO to complete.");
	end;
	
	-- release the player's army
	if self.should_release_players_army then
		self.uc_playersarmy:release_control();
	end;
	
	-- don't catch the ESC key any more
	--if self.skippable then	
	--	self.bm:release_escape_key();
	--end;
	
	-- clear advisor and subtitles
	if self.close_advisor_on_end then
		self.bm:stop_advisor_queue();
	end;
	
	if self.my_subtitles then
		self.my_subtitles:clear();
	end;
	
	-- end callback (must happen last!)
	self.end_callback();
end;




--
--	function to track the movement of a unit commander. returns a vector of a camera position from the unit commander.
--	parameters are the unit to track, its movement speed (look in battle_entities table), the horizontal tracking angle in degrees (zero being looking head on at the general), 
--	the vertical tracking angle in degrees (positive being above the unit, negative below), the camera distance to target (2D, height not considered),
--	the height of the unit above ground level to track (i.e. distance from commanders feet to head), and the time into the future to return the camera position.
--	predictive results assume that the unit is moving on a straight course on level ground
--


function track_unit_commander(unit, movement_speed, tracking_angle_h, tracking_angle_v, tracking_distance, tracking_height, t)
	local angle_of_unit_movement = unit:bearing();
	local commander_position = unit:position_of_officer();
	local commander_position_x = commander_position:get_x();
	local commander_position_y = commander_position:get_y();
	local commander_position_z = commander_position:get_z();

	local pos_x = commander_position_x + movement_speed * t * math.sin(d_to_r(angle_of_unit_movement)) + tracking_distance * math.sin(d_to_r(angle_of_unit_movement + tracking_angle_h));
	local pos_y = commander_position_y + tracking_height + tracking_distance * math.tan(d_to_r(tracking_angle_v));
	local pos_z = commander_position_z + movement_speed * t * math.cos(d_to_r(angle_of_unit_movement)) + tracking_distance * math.cos(d_to_r(angle_of_unit_movement + tracking_angle_h));
	
	return v(pos_x, pos_y, pos_z);
end;





--
--	function to predict the position of a units commander in the future. Assumes the unit is travelling in a straight line on level ground.
--	Takes the unit, its movement speed (from the battle_entities table, hopefully we will be able to look this up automatically in future), the
--	time offset in seconds, and a height by which to offset the returned position by in m (as the position of a unit is flat on the ground)
--	Returns a vector of the predicted commander position.
--

function predict_commander_position(unit, movement_speed, t, height_offset)
	local angle_of_unit_movement = unit:bearing();
	
	local commander_position = unit:position_of_officer();
	local commander_position_x = commander_position:get_x();
	local commander_position_y = commander_position:get_y();
	local commander_position_z = commander_position:get_z();
	
	local ret_pos_x = commander_position_x + movement_speed * t * math.sin(d_to_r(angle_of_unit_movement));
	local ret_pos_y = commander_position_y + height_offset;
	local ret_pos_z = commander_position_z + movement_speed * t * math.cos(d_to_r(angle_of_unit_movement));
	
	return v(ret_pos_x, ret_pos_y, ret_pos_z);
end;



--
--	Gets a camera tracking offset from a position. Intended to be used in conjunction with predict_commander_position to be able to track a commander
--	marching into battle during a cutscene, but could be used with any position.
--	Takes a vector position, a horizontal tracking bearing (from north) in degrees, a vertical tracking bearing in degrees (positive being above the position, negative below),
--	and a 2D distance in m that the camera should be.
--	Returns a vector of the camera position.
--

function get_tracking_offset(pos, tracking_angle_h, tracking_angle_v, tracking_distance)
	local pos_x = pos:get_x();
	local pos_y = pos:get_y();
	local pos_z = pos:get_z();
	
	local ret_pos_x = pos_x + tracking_distance * math.sin(d_to_r(tracking_angle_h));
	local ret_pos_y = pos_y + tracking_distance * math.tan(d_to_r(tracking_angle_v));
	local ret_pos_z = pos_z + tracking_distance * math.cos(d_to_r(tracking_angle_h));
	
	return v(ret_pos_x, ret_pos_y, ret_pos_z);
end;