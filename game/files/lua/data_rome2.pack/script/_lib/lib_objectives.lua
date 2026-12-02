
-------------------------------------------------------
--
--	OBJECTIVE WRAPPER
--
-------------------------------------------------------

__objectives_list = {};

function create_objectives_panel()
	if __game_mode == __lib_type_battle then
		return UIComponent(get_bm():ui_component("scripted_objectives_panel"));
	else
		-- unsafe
		return UIComponent(scripting.m_root:Find("scripted_objectives_panel"));
	end;
end;


-- sets an objective, but if it has already been marked as complete then immediately complete it
function set_objective(new_obj_name)
	if not objectives then
		objectives = create_objectives_panel();
	end;
	
	objectives:InterfaceFunction("set_objective", new_obj_name);
	
	local should_add_obj = true;
	
	for i = 1, #__objectives_list do
		local current_obj = __objectives_list[i];
		
		if current_obj.name == new_obj_name then
			if current_obj.completed then
				objectives:InterfaceFunction("complete_objective", new_obj_name);
				should_add_obj = false;
			else
				-- this objective already exists and is not completed!
				script_error("WARNING: Tried to add objective " .. new_obj_name .. " but it's already present, discarding");
				return;
			end;		
		end;
	end;
	
	if should_add_obj then
		local new_obj = {name = new_obj_name, completed = false};
	
		table.insert(__objectives_list, new_obj);
	end;
end;


-- if this objective is already registered then complete it immediately, otherwise just store it as completed
function complete_objective(obj_name)
	if not objectives then
		objectives = create_objectives_panel();
	end;

	for i = 1, #__objectives_list do
		local current_obj = __objectives_list[i];
		
		if current_obj.name == obj_name then
			objectives:InterfaceFunction("complete_objective", obj_name);
			return;
		end;
	end;
	
	-- objective not found in our list, so add it
	local new_obj = {name = obj_name, completed = true};
	table.insert(__objectives_list, new_obj);
end;


-- remove this objective
function fail_objective(obj_name)
	if not objectives then
		objectives = create_objectives_panel();
	end;

	objectives:InterfaceFunction("fail_objective", obj_name);
end;


-- remove this objective
function remove_objective(obj_name)
	if not objectives then
		objectives = create_objectives_panel();
	end;

	objectives:InterfaceFunction("remove_objective", obj_name);
	
	-- remove from the objectives list, if it's there
	for i = 1, #__objectives_list do
		local current_obj = __objectives_list[i];
	
		if current_obj.name == obj_name then
			table.remove(__objectives_list, i);
			return;
		end;
	end;	
end;




-------------------------------------------------------
--
--	INFOTEXT WRAPPER
--
-------------------------------------------------------


function create_infotext_panel()
	if __game_mode == __lib_type_battle then
		return UIComponent(get_bm():ui_component("advice_interface"));
	else
		-- unsafe
		return UIComponent(scripting.m_root:Find("advice_interface"));
	end;
end;



function add_infotext_line(key)
	if not infotext then
		infotext = create_infotext_panel();
	end;
	
	infotext:InterfaceFunction("add_info_text_entry", key);
end;


function remove_infotext(key)
	if not infotext then
		infotext = create_infotext_panel();
	end;
	
	infotext:InterfaceFunction("remove_info_text_entry", key);
end;


function clear_infotext()
	if not infotext then
		infotext = create_infotext_panel();
	end;
	
	if __game_mode == __lib_type_battle then
		bm:out("\tClearing infotext");
	else
		output("\tClearing infotext");
	end;
	
	infotext:InterfaceFunction("clear_all_info_text");
	
	cancel_add_infotext();
end;




function cancel_add_infotext()	
	if __game_mode == __lib_type_battle then
		bm:out("\tCancelling additional infotext");
	else
		output("\tCancelling additional infotext");
	end;

	if __game_mode == __lib_type_battle then
		get_bm():remove_process("add_infotext");
	else
		remove_callback("add_infotext");
	end;
	
	__bool_infotext_currently_being_added = false;
	__infotext_to_add = {};
end;



__infotext_initial_delay = 1;		-- must be > 0.1
__infotext_line_delay = 0.75;
__bool_infotext_currently_being_added = false;
__infotext_to_add = {};


function add_infotext(param1, ...)
	local infotext_record = {};
	infotext_record.delay = 0;
	
	if is_string(param1) then
		-- first parameter was a string i.e. no delay was specified
		table.insert(infotext_record, param1);
	else
		infotext_record.delay = param1;
	end;
	
	-- make a table of the inputs
	for i = 1, arg.n do
		table.insert(infotext_record, arg[i]);
	end;
		
	if not infotext then
		infotext = create_infotext_panel();
	end;
	
	if __bool_infotext_currently_being_added then
		table.insert(__infotext_to_add, infotext_record);
	else
		show_infotext(infotext_record);
	end;
end;


function show_infotext(infotext_record)
	local delay = infotext_record.delay;
	local add_count = 0;
	local time_multiplier = 1;
	local time_unit = "s";
	local callback = nil;
	local out_func = nil;
	local last_update = 0;
	
	__bool_infotext_currently_being_added = true;
	
	-- set up some vars depending on whether we're in campaign or battle
	if __game_mode == __lib_type_battle then
		local bm = get_bm();
		time_multiplier = 1000;
		time_unit = "ms";
		callback = function(func, t, id) bm:callback(func, t, id) end;
		out_func = function(str) bm:out(str) end;
	else
		callback = function(func, t, id) add_callback(func, t, id) end;
		out_func = function(str) output(str) end;
	end;

	for i = 1, #infotext_record do
		-- find any infotext lines that we have to remove, they must have a "-" character prepended to the string
		if string.sub(infotext_record[i], 1, 1) == "-" then
			local key = string.sub(infotext_record[i], 2);
			
			remove_infotext(key);
			out_func("\tRemoving infotext key " .. key);
		else
			-- otherwise add them
			local key = infotext_record[i];
			
			-- increase the size of the infotext box
			callback(
				function()
					out_func("\tAdding infotext key " .. key .. " to panel");
					infotext:InterfaceFunction("add_info_text_entry", key, true) 
				end, 
				(delay + ((i - 1) * 0.1)) * time_multiplier, 
				"add_infotext"
			);
			
			local t = (delay + __infotext_initial_delay + (add_count * __infotext_line_delay)) * time_multiplier;

			-- actually show the infotext entry
			callback(
				function()
					out_func("\tShowing infotext key " .. key .. " in panel");
					infotext:InterfaceFunction("show_text_entry", key) 
				end, 
				t, 
				"add_infotext"
			);
			
			add_count = add_count + 1;
			last_update = t;
		end;
	end;
	
	-- see if any more infotext records have been queued up after we've finished
	callback(
		function()
			if #__infotext_to_add > 0 then
				local new_infotext_record = __infotext_to_add[1];
				table.remove(__infotext_to_add, 1);
				show_infotext(new_infotext_record);
			else
				__bool_infotext_currently_being_added = false;
			end;
		end,
		last_update + time_multiplier, 
		"add_infotext"
	);
end;


function clear_and_add_infotext(param1, ...)
	-- stop any previous infotext that might still be going
	clear_infotext();
	
	add_infotext(param1, ...);
end;



















