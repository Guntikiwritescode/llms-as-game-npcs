

---------------------------------------------------------------
--
-- Timestamp maintenance
--
---------------------------------------------------------------

timestamp_tick = 0;

function tick_increment_counter()
	timestamp_tick = timestamp_tick + time_increment_ms;
end;



---------------------------------------------------------------
--
-- Timer manager
--
---------------------------------------------------------------


__timer_manager = nil;

timer_manager = {
	timer_obj = nil,
	callback_list = {},
	timer_list = {},
	singleshot_timer = nil,
	repeat_timer = nil,
	unregister_timer = nil,
	callback_leeway = 50
};


function timer_manager:new(obj)
	if __timer_manager then
		script_error("WARNING: tried to create a timer manager but one already exists, returning it instead");
		return __timer_manager;
	end;

	tm = {};
	
	setmetatable(tm, self);
	self.__tostring = function() return TYPE_TIMER_MANAGER end;
	self.__index = self;
	
	tm.callback_list = {};
	tm.timer_list = {};

	if __game_mode == __lib_type_battle then
		if not is_battlemanager(obj) then
			script_error("ERROR: tried to create a timer_manager but supplied timer object is not a battlemanager");
			return false;
		end;
		
		tm.singleshot_timer = function(name, t) obj.battle:register_singleshot_timer(name, t) end;
		tm.repeat_timer = function(name, t) obj.battle:register_repeating_timer(name, t) end;
		tm.cancel_timer = function(name) obj.battle:unregister_timer(name) end;
	
	elseif __game_mode == __lib_type_frontend then
		if not obj then
			script_error("ERROR: tried to create a timer_manager but supplied timer object is nil");
			return false;
		end;
		
		-- don't know why this is %#!&ing different
		tm.callback_leeway = 250;
		
		tm.singleshot_timer = function(name, t) obj.register_singleshot(name, t) end;
		tm.repeat_timer = function(name, t) obj.register_repeating(name, t) end;
		tm.cancel_timer = function(name) obj.unregister(name) end;
	
	else
		script_error("ERROR: timer_manager created in campaign, we don't support this!");
		return;
	end;
	
	tm:register_repeating_timer("tick_increment_counter", 100);

	__timer_manager = tm;
		
	return tm;
end;


function timer_manager:print_timer_list()
	local output_func = nil;

	if __game_mode == __lib_type_battle then
		output_func = function(str) get_bm():out(str) end;
	elseif __game_mode == __lib_type_frontend then
		output_func = function(str) out.ting(str) end;
	end;
	
	local ast_line = "*****************************";
	
	output_func("");
	output_func(ast_line);
	output_func("Printing timer list:");
		
	for k, v in pairs(self.timer_list) do
		output_func("\t" .. k);
	end;
	
	output_func(ast_line);
	output_func("");
end;


function timer_manager:register_singleshot_timer(name, t)
	--out.ting("[" .. timestamp_tick .. "] " .. name .. " :: attempting to register_singleshot_timer, t is " .. t);
	if not self.timer_list[name] then
		--out.ting("\tgoing to do it");
		self.singleshot_timer(name, t);
		self.timer_list[name] = true;
		self:callback(function() self:remove_timer(name) end, t, "remove_timer");
	end;
end;


function timer_manager:register_repeating_timer(name, t)
	--out.ting("[" .. timestamp_tick .. "] " .. name .. " :: attempting to register_repeating_timer, t is " .. t);
	if not self.timer_list[name] then
		--out.ting("\tgoing to do it");
		self.repeat_timer(name, t);
		self.timer_list[name] = true;
	end;
end;


function timer_manager:unregister_timer(name)
	--out.ting("[" .. timestamp_tick .. "] " .. name .. " :: attempting to unregister_timer");
	local failsafe = false;
	
	if __game_mode == __lib_type_frontend then
		failsafe = true;	-- not sure why, but this system basically doesn't behave itself in the frontend and needs to be treated with kid gloves
	end;
	
	if self.timer_list[name] then
		--out.ting("\tgoing to do it");
		if failsafe then
			if not pcall(function() self.cancel_timer(name) end) then
				script_error("Just failed to remove timer " .. name .. ", look out for strangeness");
			end;
		else
			self.cancel_timer(name);
		end;
		self:remove_timer(name);
	end;
end;

function timer_manager:remove_timer(name)
	self.timer_list[name] = false;
end;





function timer_manager:callback(new_callback, new_time_offset, new_entryname)
	if not is_function(new_callback) then
		script_error("ERROR: timer_manager:callback() called but supplied callback " .. tostring(new_callback) .. " is not a function");
		
		return false;
	end;
	
	if not is_number(new_time_offset) or new_time_offset < 0 then
		script_error("ERROR: timer_manager:callback() called but offset " .. tostring(new_time_offset) .. " is not a positive number");
	
		return false;
	end;
	
	local new_entryname = new_entryname or "";
	local new_calltime = new_time_offset + timestamp_tick;
		
	local new_callback_entry = {
		callback = new_callback, 
		calltime = new_calltime, 
		entryname = new_entryname
	};
	
	-- determine where to insert this callback in the list
	if #self.callback_list == 0 then
		-- callback list is empty, insert this new one at the start of the list and kick the mechanism off
		table.insert(self.callback_list, 1, new_callback_entry);
		
		self:unregister_timer("timer_manager_tick_callback");
		self:register_singleshot_timer("timer_manager_tick_callback", new_time_offset);
		
		return true;
	else
		-- go through the callback list in order and see where to put this new callback
		-- callback list is arranged in chronological order
		for i = 1, #self.callback_list do
			if self.callback_list[i].calltime > new_calltime then			
				table.insert(self.callback_list, i, new_callback_entry);
				
				-- if this new callback is the first in the list (i.e. the one that's going to happen next),
				-- then "repoint" the callback mechanism at it
				if i == 1 then
					self:unregister_timer("timer_manager_tick_callback");
					self:register_singleshot_timer("timer_manager_tick_callback", new_time_offset, true);
				end;
				
				return true;
			end;	
		end;
		
		-- we didn't find anywhere in the table to insert this callback, it must
		-- be later than all the others in the list. It shall go on the end
		table.insert(self.callback_list, #self.callback_list + 1, new_callback_entry);
		
		return true;
	end;
end;



-- Global function to process the next callback (raw timers can't cope with calls to functions in tables)
function timer_manager_tick_callback()
	__timer_manager:tick_callback();
end;


-- Process the next callback(s)
function timer_manager:tick_callback()
	local my_callback = false;
		
	local failsafe = true;
		
	while true do
		-- if the size of our list is zero for whatever reason then stop
		if #self.callback_list == 0 then
			break;
		end;
		
		-- if the next callback in our list is due to happen in the next 50ms (or 150ms in frontend)
		-- then process it and remove it, otherwise stop
		if self.callback_list[1].calltime < timestamp_tick + self.callback_leeway then
			my_callback = self.callback_list[1].callback;
			table.remove(self.callback_list, 1);
			my_callback();
		else
			-- if the timer we've just failed to remove is "remove_timer" then this may go wrong, so go into failsafe mode
			if __game_mode == __lib_type_frontend and self.callback_list[1].entryname == "remove_timer" then
				failsafe = true;
			end;
		
			break;
		end;
	end;

	-- repoint the callback timer at whenever the next callback in the list is going to occur
	self:unregister_timer("timer_manager_tick_callback", failsafe);
	if #self.callback_list > 0 then
		self:register_repeating_timer("timer_manager_tick_callback", self.callback_list[1].calltime - timestamp_tick, true);
	end;
end;


-- Repeat callback, same as callback but will repeatedly call itself over the given interval
function timer_manager:repeat_callback(new_callback, new_time_offset, new_entryname)
	self:callback(function() self:repeat_callback(new_callback, new_time_offset, new_entryname) end, new_time_offset, new_entryname);
	self:callback(new_callback, new_time_offset, new_entryname);
end;



-- Debug command to print the callback list out at any time
function timer_manager:print_callback_list()
	local output_func = nil;

	if __game_mode == __lib_type_battle then
		output_func = function(str) get_bm():out(str) end;
	elseif __game_mode == __lib_type_frontend then
		output_func = function(str) out.ting(str) end;
	end;
	
	local ast_line = "*****************************";
	
	output_func("");
	output_func(ast_line);
	output_func("Printing callback list:");
	
	if #self.callback_list == 0 then
		output_func("\tcallback list is empty!");
		output_func(ast_line);
		output_func("");
		return;
	end;
		
	for i = 1, #self.callback_list do
		output_func("\t" .. i .. ":  " .. tostring(self.callback_list[i].entryname) .. " will be called at " .. self.callback_list[i].calltime .. "ms");
	end;
	
	output_func(ast_line);
	output_func("");
end;


function timer_manager:clear_callback_list()
	-- if we have callbacks in our current list then we'll need to stop the timer
	if #self.callback_list > 0 then
		self:unregister_timer("timer_manager_tick_callback");
	end;

	self.callback_list = {};
end;


-- purge any callbacks that match the key name from the callback list. Return true if any were found, false otherwise
function timer_manager:remove_process(key)
	if #self.callback_list == 0 then
		return false;
	end;

	local have_removed_entry = false;
	local i = 1;
	local j = #self.callback_list;
			
	while i <= j do			
		if self.callback_list[i].entryname == key then			
			table.remove(self.callback_list, i);
			have_removed_entry = true;
			j = j - 1;
		else
			i = i + 1;
		end;
	end;
				
	return have_removed_entry;
end;






