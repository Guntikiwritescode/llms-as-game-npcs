

--	Only one script_messager can be active at one time, this function returns it or creates a new one and returns that
function get_messager()
	if is_scriptmessager(__script_messager) then
		return __script_messager;
	else
		return script_messager:new();
	end;
end;



__script_messager = nil;

script_messager = {
	output = nil,
	listeners = {},
	is_debug = false
};


function script_messager:new()
	if is_scriptmessager(__script_messager) then
		return __script_messager;
	end;
	
	local sm = {};
	
	setmetatable(sm, self);
	self.__index = self;
	self.__tostring = function() return TYPE_SCRIPT_MESSAGER end;
	
	-- create an output function depending on what mode of game we're in
	if __game_mode == __lib_type_battle then
		sm.output = function(str) get_bm():out(str) end;
	elseif __game_mode == __lib_type_campaign then
		sm.output = function(str) output(str) end;
	else
		sm.output = function(str) out.ting(str) end;
	end;
	
	sm.listeners = {};
	
	__script_messager = sm;
	
	return sm;
end;


--	Adds a message listener. When the message is received, the supplied callback is called. If the third parameter is set to true
--	this listener will continue after it calls the callback and will listen indefinitely.
function script_messager:add_listener(new_message, new_callback, new_always_listen)
	if not is_string(new_message) then
		script_error("script_messager ERROR: add_listener called but supplied message [" .. tostring(new_message) .. "] is not a string");
		return false;
	end;
	
	if not is_function(new_callback) then
		script_error("script_messager ERROR: add_listener called but supplied callback [" .. tostring(new_callback) .. "] is not a function");
		return false;
	end;
	
	new_always_listen = not not new_always_listen;		-- force this value to be boolean

	local new_listener = {
		message = new_message,
		callback = new_callback,
		always_listen = new_always_listen
	};
		
	if self.is_debug then
		self.output("script_messager: adding listener for message " .. tostring(new_message) .. " to call callback " .. tostring(new_callback) .. ", always listen is " .. tostring(new_always_listen));
	end;
	
	table.insert(self.listeners, new_listener);
end;


--	Triggers a string message. Prompts the messager system to notify any listeners for the subject message by calling the registered callback.
function script_messager:trigger_message(message)
	if not is_string(message) then
		script_error("script_messager ERROR: add_listener called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;
	
	if self.is_debug then
		self.output("script_messager: message triggered: " .. tostring(message));
	end;
	
	local callbacks_to_call = {};
	local found_result = false;
	
	for i = 1, #self.listeners do
		local current_listener = self.listeners[i];
		
		if current_listener.message == message then
			found_result = true;
			
			-- we have found a callback to call, add it to our list of callbacks and mark this 
			-- listener to expire if it's only to trigger once
			table.insert(callbacks_to_call, current_listener.callback);
					
			if not current_listener.always_listen then
				self.listeners[i].to_remove = true;
			end;
			
			if self.is_debug then
				self.output("\tscript_messager: found match, will call: " .. tostring(current_listener.callback));
			end;
		end;
	end;
	
	-- we've examined all our listeners and built a list of callbacks to call, now clean our list up of entries we've marked to remove
	if found_result then
		for i = #self.listeners, 1, -1 do
			if self.listeners[i].to_remove then
				table.remove(self.listeners, i);
			end;
		end;
	end;
	
	for i = 1, #callbacks_to_call do
		callbacks_to_call[i]();
	end;
	
	return found_result;
end;


--	Dumps the script_messager internal data for debug purposes
function script_messager:dump()
	self.output("script_messager:: dumping listeners");
	self.output("========================");
	for i = 1, #self.listeners do
		local current_listener = self.listeners[i];
		self.output("\t" .. i .. ":\t\tmessage: " .. current_listener.message .. "\t\tcallback: " .. tostring(current_listener.callback) .. "\t\talways_listen: " .. tostring(current_listener.always_listen));
	end;
	self.output("========================");
end;


--	Sets the script_messager into debug mode for added output
function script_messager:set_debug(value)
	if value == false then
		self.is_debug = false;
	else
		self.is_debug = true;
	end;	
end;


