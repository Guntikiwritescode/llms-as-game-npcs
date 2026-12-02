

-------------------------------------------------------
-------------------------------------------------------
--	CAMPAIGN SETUP
-------------------------------------------------------
-------------------------------------------------------

local scripting = nil;

function Setup_Campaign(name)
	local core = require "ui/CoreUtils";
	out.ting("core is " .. tostring(core));
	scripting = core.Require "lua_scripts.EpisodicScripting";
	scripting.SetCampaign(name);
	
	-- code expects this to be set up with this name to be able to clean up with

	return scripting;
end;


function suspend_contextual_advice_for_campaign()
	effect.suspend_contextual_advice(true);
	
	add_campaign_cleanup_action(function() effect.suspend_contextual_advice(false) end)
end;



-------------------------------------------------------
-------------------------------------------------------
--	CAMERA SCROLLING W/ OUTPUT
-------------------------------------------------------
-------------------------------------------------------

-- are the positions the same
function scroll_camera_position_check(source, dest)
	-- test the positions are the same
	return source[1] == dest[1] and source[2] == dest[2] and source[3] == dest[3] and source[4] == dest[4];
end;


function camera_position_to_string(pos)
	if is_number(pos[4]) then
		return "[" .. tostring(pos[1]) .. ", " .. tostring(pos[2]) .. ", " .. tostring(pos[3]) .. ", " .. tostring(pos[4]) .. "]";
	end;
	return "[" .. tostring(pos[1]) .. ", " .. tostring(pos[2]) .. ", " .. tostring(pos[3]) .. "]";
end;


function scroll_camera(t, source, dest)
	local output_str = camera_position_to_string(source) .. " to " .. camera_position_to_string(dest);

	if scroll_camera_position_check(source, dest) then
		output("NOT Scrolling camera from " .. output_str .. " as they are the same position");
		return;
	end;
	
	output("Scrolling camera from " .. output_str);

	scripting.game_interface:scroll_camera(t, source, dest);
end;


function scroll_camera_with_direction(t, source, dest)
	local output_str = camera_position_to_string(source) .. " to " .. camera_position_to_string(dest);

	if scroll_camera_position_check(source, dest) then
		output("NOT Scrolling camera with direction from " .. output_str .. " as they are the same position");
		return;
	end;
	
	output("Scrolling camera with direction from " .. output_str);

	scripting.game_interface:scroll_camera_with_direction(t, source, dest);
end;







-------------------------------------------------------
-------------------------------------------------------
--	CRUDE TIMER WRAPPER
-------------------------------------------------------
-------------------------------------------------------

script_timers = {};
script_timer_index = 0;

function add_callback(new_callback, new_t, new_name)
	if type(new_callback) ~= "function" then
		out.ting("add_callback() called but callback " .. tostring(new_callback) .. " is not a function !!");
		return false;
	end;
	if type(new_t) ~= "number" then
		out.ting("add_callback() called but time value " .. tostring(new_t) .. " is not a number !!");
		return false;
	end;
	
	-- generate unique id for this call
	local new_id = 0;
	
	while find_timer(new_id) do
		new_id = new_id + 1;
	end;
	
	scripting.game_interface:add_time_trigger(new_id, new_t);
	local new_timer = {id = new_id, callback = new_callback, name = new_name};
	
	--output("adding callback id:" .. tostring(new_timer.id) .. ", callback:" .. tostring(new_timer.callback) .. ", name:" .. tostring(new_timer.name));
		
	table.insert(script_timers, new_timer);
	
	--dump_timers();
end;


function find_timer(id)
	for i = 1, #script_timers do
		if script_timers[i].id == id then
			return true;
		end;
	end;
	
	return false;
end;


function remove_callback(name)
	for i = 1, #script_timers do
		local current_timer = script_timers[i];
		
		if current_timer.name == name then
			table.remove(script_timers, i);
			remove_callback(name);
			return;
		end;
	end;
end;


function initialise_timers(eh)
	output("Initialising script timer system");
	
	eh:add_listener(
		"script_timer_system",
		"TimeTrigger", 
		true,
		function(context) check_callbacks(context) end, 
		true
	);
end;


function check_callbacks(context)
	local str = context.string;
	
	--output("check_callbacks called");
	--dump_timers();
	
	for i = 1, #script_timers do		
		if tostring(script_timers[i].id) == str then
			local callback = script_timers[i].callback;
			table.remove(script_timers, i);
			callback();
			return;
		end;
	end;
end;

function dump_timers()
	output("Dumping timers");
	inc_tab();
	for i = 1, #script_timers do
		output("timer item " .. i .. ", id: " .. tostring(script_timers[i].id) .. ", name: " .. tostring(script_timers[i].name) .. ", callback: " .. tostring(script_timers[i].callback));
	end;
	dec_tab();
end;


-------------------------------------------------------
-------------------------------------------------------
--	PRINTING
-------------------------------------------------------
-------------------------------------------------------

local Count_Tab_Level = 0;
local Section_For_Output = "";

function inc_tab()
	Count_Tab_Level = Count_Tab_Level + 1;
end;

function dec_tab()
	if Count_Tab_Level > 0 then
		Count_Tab_Level = Count_Tab_Level - 1;
	end;
end;

function set_section_for_output(str)
	Section_For_Output = tostring(str);
end;

function output(str)
	local output_str = "";

	if Section_For_Output ~= "" then
		output_str = "[" .. Section_For_Output .. "]\t";
	else
		output_str = "\t";
	end;

	for i = 1, Count_Tab_Level do
		output_str = output_str .. "\t";
	end;
	
	output_str = output_str .. str;
	
	out.ting(output_str);
end;




-------------------------------------------------------
-------------------------------------------------------
--	ADVICE
-------------------------------------------------------
-------------------------------------------------------

__current_advice = nil;
__advice_scripting = nil;
__event_handler = nil;
__advice_allowed = true;

function show_advice(key, progress_button, highlight, playtime, callback, delay)
	if not __advice_allowed then
		return;
	end;

	__current_advice = key;
	effect.advance_scripted_advice_thread(key, 1);
	
	modify_advice(progress_button, highlight);
	
	if callback then
		if not is_function(callback) then
			script_error("show_advice() called but supplied callback [" .. tostring(callback) .. "] is not a function. Key is " .. tostring(key));
			return;
		end;
		
		if not is_number(playtime) then
			script_error("show_advice() called but supplied playtime [" .. tostring(playtime) .. "] is not a number. Key is " .. tostring(key));
			return;
		end;
		
		add_callback(function() progress_on_advice_finished(callback, delay, playtime) end, 0.5);
	end;
end;


-- stop any more campaign advice from triggering
function prevent_additional_advice()
	__advice_allowed = false;
end;


function modify_advice(progress_button, highlight)
	if progress_button then
		Show_Advisor_Progress_Button();
		
		__event_handler:remove_listener("dismiss_advice_listener");
		
		__event_handler:add_listener(
			"dismiss_advice_listener",
			"ComponentLClickUp", 
			function(context) return context.string == "button_newest" end,
			function(context) dismiss_advice() end, 
			false
		);
	else
		Hide_Advisor_Progress_Button();
	end;
	
	if highlight then
		scripting.HighlightComponent("button_newest", true, false);
	else
		scripting.HighlightComponent("button_newest", false, false);
	end;
end;


function dismiss_advice()
	if not __advice_scripting then
		script_error("ERROR: dismiss_advice() called but advice has not been initialised with initialise_advice()");
		return false;
	end;
	
	__current_advice = nil;
	__advice_scripting.game_interface:dismiss_advice();
	
	clear_infotext();
	
	Hide_Advisor_Progress_Button();
	scripting.HighlightComponent("button_newest", false, false);
end;


function progress_on_advice_dismissed(callback, delay)
	if not is_function(callback) then
		script_error("ERROR: progress_on_advice_dismissed() called but supplied callback [" .. tostring(callback) .. "] is not a function");
		return false;
	end;
	
	if not is_number(delay) or delay < 0 then
		delay = 0;
	end;
	
	__event_handler:add_listener(
		"progress_on_advice_dismissed",
		"AdviceDismissed",
		true,
		function() 
			if delay > 0 then
				add_callback(function() callback() end, delay);
			else
				callback();
			end;
		end,
		false
	);
end;


function cancel_progress_on_advice_dismissed()
	__event_handler:add_listener("progress_on_advice_dismissed");
end;


function current_advice()
	return __current_advice;
end;


function initialise_advice(scripting, eh)
	__advice_scripting = scripting;
	__event_handler = eh;
end;


function progress_on_advice_finished(callback, delay, playtime)
	if not is_function(callback) then
		script_error("ERROR: progress_on_advice_finished() called but supplied callback [" .. tostring(callback) .. "] is not a function");
		return false;
	end;
	
	-- debug output
	output("conditions.is_advice_audio_playing() is " .. tostring(conditions.is_advice_audio_playing()));
	
	if conditions.is_advice_audio_playing() then
	
		__event_handler:add_listener(
			"progress_on_advice_finished",
			"AdviceFinishedTrigger",
			true,
			function()
				cancel_progress_on_advice_finished();
				
				output("progress_on_advice_finished is progressing as AdviceFinishedTrigger event has occured");
				
				-- do the given callback
				if is_number(delay) then
					add_callback(function() callback() end, delay);
				else
					callback();
				end;
			end,
			false
		);
	
	end;
	
	playtime = playtime or 5;
	
	-- for if sound is disabled
	add_callback(function() progress_on_advice_finished_poll(callback, delay, playtime, 0) end, playtime, "progress_on_advice_finished");
end;


progress_on_advice_finished_repoll_time = 0.2;

function progress_on_advice_finished_poll(callback, delay, playtime, count)
	count = count or 0;
	
	if not conditions.is_advice_audio_playing() then
		cancel_progress_on_advice_finished();
				
		output("progress_on_advice_finished is progressing as no advice sound is playing after playtime of " .. playtime + (count * progress_on_advice_finished_repoll_time) .. "s");
		
		-- do the given callback
		if is_number(delay) then
			add_callback(function() callback() end, delay);
		else
			callback();
		end;
		return;
	end;
	
	count = count + 1;
	
	-- sound is still playing, check again in a bit
	add_callback(function() progress_on_advice_finished_poll(callback, delay, playtime, count) end, progress_on_advice_finished_repoll_time, "progress_on_advice_finished");
end;


function cancel_progress_on_advice_finished()
	__event_handler:remove_listener("progress_on_advice_finished");
	remove_callback("progress_on_advice_finished");
end;


-------------------------------------------------------
-------------------------------------------------------
--	ADVICE NAVIGATION
-------------------------------------------------------
-------------------------------------------------------

-- cancels infotext if advice is navigated
function start_advice_navigation_listener(eh)
	eh:add_listener(
		"advice_navigation_listener",
		"ComponentLClickUp",
		function(context) return context.string == "button_previous" or context.string == "button_next" end,
		function(context) cancel_add_infotext() end,
		true
	);
end;


function stop_advice_navigation_listener(eh)
	eh:remove_listener("advice_navigation_listener");
end;



-------------------------------------------------------
-------------------------------------------------------
--	LOADING SCREEN DISMISSED
-------------------------------------------------------
-------------------------------------------------------

function progress_on_loading_screen_dismissed(ui_root, eh, callback)
	local prologue = ui_root:Find("prologue", false);
	if prologue and UIComponent(prologue):Visible() then
		output("Waiting for loading screen to be dismissed ...");
			
		eh:add_listener(
			"loading_screen_dismissed",
			"LoadingScreenDismissed",
			true,
			function()
				output("Loading screen has been dismissed");
				callback();
			end,
			false
		);
	else
		output("No loading screen to wait for, proceeding immediately");
		callback();
	end;
end;


function stop_progress_on_loading_screen_dismissed(eh)
	eh:remove_listener("loading_screen_dismissed");
end;


-------------------------------------------------------
-------------------------------------------------------
--	MISSION ACCEPT
-------------------------------------------------------
-------------------------------------------------------

function progress_on_mission_accepted(callback, delay)
	if not is_function(callback) then
		script_error("ERROR: progress_on_mission_accepted() called but supplied callback [" .. tostring(callback) .. "] is not a function");
		return false;
	end;

	__event_handler:add_listener(
		"progress_on_mission_accepted",
		"ComponentLClickUp", 
		function(context) return context.string == "button_accept" end,
		function()
			__event_handler:remove_listener("progress_on_mission_accepted");
			if is_number(delay) then
				add_callback(function() callback() end, delay);
			else
				callback();
			end;
		end,
		false
	);
end;


-------------------------------------------------------
-------------------------------------------------------
--	SAVING / LOADING
-------------------------------------------------------
-------------------------------------------------------

save_load_callbacks = {
	eh = nil,
	save_callbacks = {},
	load_callbacks = {}
}


function setup_save_load_callbacks(eh)
	save_load_callbacks.eh = eh;
		
	eh:add_listener(
		"save_callbacks",
		"SavingGame",
		true,
		function(context) game_is_saving(context) end,
		true
	);
	
	eh:add_listener(
		"load_callbacks",
		"LoadingGame",
		true,
		function(context) game_is_loading(context) end,
		true
	);
end;


function add_savegame_callback(eh, callback)
	if not save_load_callbacks.eh then
		setup_save_load_callbacks(eh)
	end;
	
	if not is_function(callback) then
		script_error("ERROR: add_savegame_callback() called but supplied callback [" .. tostring(callback) .. "] is not a function");
		return;
	end;
	
	table.insert(save_load_callbacks.save_callbacks, callback);
end;


function add_loadgame_callback(eh, callback)
	if not save_load_callbacks.eh then
		setup_save_load_callbacks(eh)
	end;
	
	if not is_function(callback) then
		script_error("ERROR: add_loadgame_callback() called but supplied callback [" .. tostring(callback) .. "] is not a function");
		return;
	end;
	
	table.insert(save_load_callbacks.load_callbacks, callback);
end;


function game_is_saving(context)
	output("game_is_saving() called");
	
	local save_callbacks = save_load_callbacks.save_callbacks;

	for i = 1, #save_callbacks do
		save_callbacks[i](context);
	end;
end;


function game_is_loading(context)
	output("game_is_loading() called");
	
	local load_callbacks = save_load_callbacks.load_callbacks;

	for i = 1, #load_callbacks do
		load_callbacks[i](context);
	end;
end;



-------------------------------------------------------
-------------------------------------------------------
--	SHOWING/HIDING UI
-------------------------------------------------------
-------------------------------------------------------


function Enable_Radar_Rollout_Buttons(value)
	local state = ""
	if value then
		state = "active"
	else
		state = "inactive"
	end;
	
	UIComponent(scripting.m_root:Find("tab_units")):SetState(state);
	UIComponent(scripting.m_root:Find("tab_regions")):SetState(state);
	UIComponent(scripting.m_root:Find("tab_factions")):SetState(state);
	UIComponent(scripting.m_root:Find("tab_events")):SetState(state);
end;


function Enable_Campaign_Menu_Buttons(value)
	local state = ""
	if value then
		state = "active"
	else
		state = "inactive"
	end;
	
	UIComponent(scripting.m_root:Find("button_missions")):SetState(state);
	UIComponent(scripting.m_root:Find("button_finance")):SetState(state);
	UIComponent(scripting.m_root:Find("button_technology")):SetState(state);
	UIComponent(scripting.m_root:Find("button_diplomacy")):SetState(state);
end;


function Enable_Radar_Values(value)
	UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("treasury")):SetVisible(value);
	UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("income")):SetVisible(value);
	UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("food")):SetVisible(value);
	UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("end_turn_date")):SetVisible(value);
end;


function Enable_Campaign_Settlement_Buttons(value)
	local state = ""
	if value then
		state = "active"
	else
		state = "inactive"
	end;
	
	UIComponent(UIComponent(scripting.m_root:Find("button_group_settlement")):Find("button_province_details")):SetState(state);
end;



-------------------------------------------------------
-------------------------------------------------------
--	MOVING UNITS IN END TURN
-------------------------------------------------------
-------------------------------------------------------

function Move_NPC_Army(eh, faction, forename, surname, to_real, to_log, callback, dont_disable_movement)
	inc_tab();
			
	local char_str = "faction:" .. faction .. ",forename:" .. forename .. ",surname:" .. surname;
			
	output("Move_NPC_Army() moving character (" .. char_str .. ") to [" .. to_log[1] .. ", " .. to_log[2] .. "]");
	
	scripting.game_interface:enable_movement_for_character(char_str);
	scripting.game_interface:move_to(char_str, to_log[1], to_log[2], true);
	
	local trigger_name = "Move_NPC_Army" .. char_str;
	
	-- detection trigger
	scripting.game_interface:add_circle_area_trigger(to_real[1], to_real[2], 1.5, trigger_name, "faction:" .. faction, true, false, true);
	
	eh:add_listener(
		trigger_name,
		"AreaEntered", 
		function(context) return conditions.IsMessageType(trigger_name, context) end,
		function(context) NPC_Army_Arrived(faction, to_real, callback, dont_disable_movement) end, 
		false
	);
	
	dec_tab();
end;


function NPC_Army_Arrived(faction, to_real, callback, dont_disable_movement)
	inc_tab();

	local char_str = "faction:" .. faction .. ",x:" .. to_real[1] .. ",y:" .. to_real[2] .. ",r:2";
	
	output("Character (" .. char_str .. ") has arrived");
	
	if not dont_disable_movement then
		scripting.game_interface:disable_movement_for_character(char_str);
	end;
	
	if is_function(callback) then
		callback();
	end;
	
	dec_tab();
end;



-------------------------------------------------------
-------------------------------------------------------
--	ADVISOR PROGRESSION BUTTON
-------------------------------------------------------
-------------------------------------------------------



function Hide_Advisor_Progress_Button()
	UIComponent(scripting.m_root:Find("button_newest")):SetVisible(false);
end;


function Show_Advisor_Progress_Button()
	UIComponent(scripting.m_root:Find("button_newest")):SetVisible(true);
end;




-------------------------------------------------------
-------------------------------------------------------
--	EVENTS PANEL SUPPRESSION
-------------------------------------------------------
-------------------------------------------------------

function suppress_events_on_startup(scripting, eh)
	eh:add_listener(
		"suppress_events_on_startup",
		"UICreated",
		true,
		function()
			--scripting.game_interface:override_ui("disable_campaign_dropdowns", true);
			--scripting.game_interface:override_ui("disable_event_panel_auto_open", true);
			ui_state.events_panel:lock();
			ui_state.events_rollout:lock();
		end,
		false
	);
end;





-------------------------------------------------------
-------------------------------------------------------
--	CAMERA ZOOM EXTENTS
-------------------------------------------------------
-------------------------------------------------------


function set_cinematic_zoom_extents(scripting)
	scripting.game_interface:set_zoom_limit(1.15, 0.15);
end;


function set_gameplay_zoom_extents(scripting)
	scripting.game_interface:set_zoom_limit(1, 0.7);
end;






-------------------------------------------------------
-------------------------------------------------------
--	FINDING OBJECTS
-------------------------------------------------------
-------------------------------------------------------


function get_faction(scripting, key)
	local current_faction_list = scripting.game_interface:model():world():faction_list();
	
	-- find the supplied faction in the current faction list
	for i = 0, current_faction_list:num_items() - 1 do
		if current_faction_list:item_at(i):name() == key then
			return current_faction_list:item_at(i);
		end;
	end;
	
	return false;
end;


-- faction object, string character forename and surname
function get_character_from_faction(faction, forename, surname)
	
	if not faction or faction:character_list():is_empty() then
		return false;
	end;
	
	for i = 0, faction:character_list():num_items() - 1 do
		local char = faction:character_list():item_at(i);
		
		if char:get_forename() == forename and char:get_surname() == surname then
			return char;
		end;
	end;
		
	return false;
end;


-- scripting object, faction name string, forename, surname
function get_character_from_faction_name(scripting, faction_name, forename, surname)
		
	local faction = get_faction(scripting, faction_name);
	
	if faction then
		return get_character_from_faction(faction, forename, surname);	
	end;
	
	return false;
end;