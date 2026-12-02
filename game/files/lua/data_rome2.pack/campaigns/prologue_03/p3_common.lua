


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	MODAL QUEUE
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------


modal_queue = {};
BOOL_Modal_Section_Active = false;

-- actually add the modal section
function add_modal_section_to_queue(insert_at_front, callback, params, lock_ui)
	if not is_function(callback) then
		script_error("ERROR: add_modal_section called but supplied callback is not a function");
		return;
	end;
	
	if not is_table(params) then
		params = {};
	end;
	
	if lock_ui ~= false then
		lock_ui = true;
	end;
	
	local new_entry = {
		["callback"] = callback,
		["params"] = params,
		["lock_ui"] = lock_ui
	};
	
	table.insert(modal_queue, new_entry);
	
	if not BOOL_Modal_Section_Active then
		BOOL_Modal_Section_Active = true;
		next_modal_section();
	end;
end;


function insert_modal_section(callback, params, lock_ui)
	add_modal_section_to_queue(true, callback, params, lock_ui);
end;


function add_modal_section(callback, params, lock_ui)
	add_modal_section_to_queue(false, callback, params, lock_ui);
end;


function next_modal_section()
	output("next_modal_section() called");
	
	if #modal_queue == 0 then
		output("\t#modal_queue == 0, returning");
		modal_sections_end();
		return;
	end;
	
	local entry = modal_queue[1];
	table.remove(modal_queue, 1);
	
	output("\tentry.lock_ui is " .. tostring(entry.lock_ui));
	
	if entry.lock_ui then
		output("\t\tnext_modal_section() is locking the ui");
		Lock_UI();
	else
		Unlock_UI();
		output("\t\tnext_modal_section() is unlocking the ui");
	end;
	
	entry.callback(entry.params);
end;


function modal_sections_end()
	BOOL_Modal_Section_Active = false;
	Unlock_UI();
end;













-------------------------------------------------------
-------------------------------------------------------
--	FACTION CACHE
-------------------------------------------------------
-------------------------------------------------------

--
-- no longer used, keeping around for reference
--

faction_cache = {};

-- update our cache of who has what
function Update_Faction_Cache()
	faction_cache = {};
	local faction_list = scripting.game_interface:model():world():faction_list();
	
	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		
		local faction_table = {};
		
		faction_table.name = current_faction:name();
		
		faction_table.characters = {};
		
		for j = 0, current_faction:character_list():num_items() - 1 do
			local current_char = current_faction:character_list():item_at(j);
			
			local char_table = {};
			
			--char_table.character = current_char;
			char_table.forename = current_char:get_forename();
			char_table.surname = current_char:get_surname();
			char_table.x = current_char:display_position_x();
			char_table.y = current_char:display_position_y();
			char_table.is_general = current_char:character_type("general");
			
			table.insert(faction_table.characters, char_table);
		end;
		
		faction_table.regions = {};
		
		for j = 0, current_faction:region_list():num_items() - 1 do
			local current_region = current_faction:region_list():item_at(j);
			
			local region_table = {};
			
			region_table.name = current_region:name();
			
			table.insert(faction_table.regions, region_table);
		end;
		
		table.insert(faction_cache, faction_table);		
	end;
end;


function Print_Faction_Cache()

	local separator = "*************************";

	inc_tab();
	
	output("");
	output(separator);
	output("Printing Faction Cache");
	output(separator);
	
	for i = 1, #faction_cache do
		local current_faction = faction_cache[i];
	
		output("Faction " .. i .. " of " .. #faction_cache .. " :: " .. current_faction.name);
			
		inc_tab();
		local char_list = current_faction.characters;
		output(tostring(#char_list) .. " characters:");
		inc_tab();
		
		for j = 1, #char_list do
			local current_char = char_list[j];
			
			output("forename: " .. current_char.forename .. ", surname: " .. current_char.surname .. ", x: " .. current_char.x .. ", y: " .. current_char.y .. ", general: " .. tostring(current_char.is_general));
		end;
		
		dec_tab();
		local region_list = current_faction.regions;
		output(tostring(#region_list) .. " regions:");
		inc_tab();
		
		for j = 1, #region_list do
			local current_region = region_list[j];
			
			output("name: " .. current_region.name);
		end;
		
		dec_tab();
		dec_tab();
	end;
	
	output(separator);	
	dec_tab();
end;
















-------------------------------------------------------
-------------------------------------------------------
--	DEFEAT CONDITIONS
-------------------------------------------------------
-------------------------------------------------------	

-- check to see if the player has lost if something has happened to Silanus on the player's turn
eh:add_listener(
	"silanus_assassination_watch",
	"CharacterCharacterTargetAction",
	function(context)
		return BOOL_Is_Players_Turn and is_same_char(context:target_character(), get_character_from_faction_name(scripting, "pro_rome", names_prepend_str .. KEY_GAIUS, names_prepend_str .. KEY_SILANUS))
	end,
	function() Has_Player_Lost() end,
	true
);


function Has_Player_Lost()
	-- work out if the player should lose at this time
	local has_player_lost = false;
	
	if not Is_Silanus_Alive() then
		Silanus_Is_Dead();
		has_player_lost = true;
	elseif not Does_Faction_Hold_Settlement("pro_rome", "pro_latium_latium") then
		Player_Has_Lost_Rome();
		has_player_lost = true;
	elseif not Does_Faction_Hold_Settlement("pro_rome", "pro_campania_campania") then
		Player_Has_Lost_Capua();
		has_player_lost = true;
	end;
	
	if has_player_lost then
		scripting.game_interface:steal_user_input(true);
	end;
	
	return has_player_lost;
end;


function Does_Faction_Hold_Settlement(faction_name, settlement_name)
	local region_list = scripting.game_interface:model():world():region_manager():region_list();
	
	-- output("Does_Faction_Hold_Settlement(" .. faction_name .. "," .. settlement_name .. ") called");
	
	for i = 0, region_list:num_items() - 1 do
		if region_list:item_at(i):name() == settlement_name then
			if region_list:item_at(i):owning_faction():name() == faction_name then
				return true;
			else
				return false;
			end;
		end;
	end;
	
	return false;
end;


function Is_Silanus_Alive()
	local faction = get_faction(scripting, "pro_rome");
		
	if not faction then
		return false;
	end;
	
	local char_list = faction:character_list();
	
	-- could use a better cqi-based test
	for i = 0, char_list:num_items() - 1 do
		local char = char_list:item_at(i);
		if char:get_forename() == names_prepend_str .. KEY_GAIUS and char:get_surname() == names_prepend_str .. KEY_SILANUS and char:has_military_force() then
			return true;
		end;
	end;
	
	return false;
end;


function Player_Has_Lost_Rome()
	output("Player_Has_Lost_Rome() called");

	-- Rome is taken! Our great city is burned, and our people scattered to every corner of the land! The Senate has reconvened in Capua and its first order of business is to find a competent leader to replace you, Silanus! You are hereby exiled!
	show_advice("Rom.Pro.Camp2.AD.133", false, false, 15, function() Exit_To_Frontend() end);
	prevent_additional_advice();
end;


function Player_Has_Lost_Capua()
	output("Player_Has_Lost_Capua() called");

	-- Capua has fallen! Panic grips the streets of Rome, men stockpile their coins and rush to make weapons and shields out of anything that falls to hand. The senate have lost confidence in your leadership, Silanus, and have moved to replace you. Your command is rescinded!
	show_advice("Rom.Pro.Camp2.AD.117", false, false, 15, function() Exit_To_Frontend() end);
	prevent_additional_advice();
end;


function Silanus_Is_Dead()
	output("Silanus_Is_Dead() called");

	-- Silanus is lost! All of Rome is in mourning! We cannot continue without his leadership. Take down the marching camps and signal the retreat!
	show_advice("Rom.Pro.Camp2.AD.146", true, false, 12, function() modify_advice(true, true) end)
	progress_on_advice_dismissed(function() Exit_To_Frontend() end, 1);
	prevent_additional_advice();
end;


function Exit_To_Frontend()
	output("Exit_To_Frontend() called");
	
	dismiss_advice();

	add_callback(
		function()
			scripting.game_interface:steal_user_input(true);
			scripting.m_root:InterfaceFunction("QuitForScript");
		end,
		1
	);
end;



-------------------------------------------------------
-------------------------------------------------------
--	COMMON SCRIPT
-------------------------------------------------------
-------------------------------------------------------	





function camera_pan_to_location(scripting, x, y, duration, cinematic_bars)
	scripting.game_interface:steal_user_input(true);
	if cinematic_bars then
		CampaignUI.ToggleCinematicBorders(true);
	end;

	-- camera movement
	local cur_x, cur_y, cur_z = CampaignUI.GetCameraPosition();
		
	scroll_camera(duration, {cur_x, cur_y, cur_z}, {x, y, cur_z});
	
	add_callback(
		function()  
			scripting.game_interface:steal_user_input(false);
			if cinematic_bars then
				CampaignUI.ToggleCinematicBorders(false);
			end;
		end, 
		duration
	);
end;




function char_to_str(char)
	local faction = char:faction():name();
	local x = char:display_position_x();
	local y = char:display_position_y();
	
	return "faction:" .. faction .. ",x:" .. tostring(x) .. ",y:" .. tostring(y);
end;







function is_same_char(a, b)
	return a:cqi() == b:cqi();
end;





function get_char_by_cqi(scripting, cqi)
	local model = scripting.game_interface:model();
	local faction_list = model:world():faction_list();
	
	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		
		local char_list = faction:character_list();
		
		for j = 0, char_list:num_items() - 1 do
			local char = char_list:item_at(j);
			
			if char:cqi() == cqi then
				return char;
			end;
		end;
	end;
	
	return false;
end;



function add_faction_settlements_to_whitelist(faction_name)
	local faction = get_faction(scripting, faction_name);
	
	if not faction then
		script_error("ERROR: add_faction_settlements_to_whitelist() called but couldn't find a faction with the supplied faction name [" .. faction_name .. "]");
		return;
	end;
	
	output("Adding " .. tostring(faction_name) .. " settlements to whitelist");
	
	local region_list = faction:region_list();

	for i = 0, region_list:num_items() - 1 do
		add_settlement_selection_whitelist(region_list:item_at(i):name());		
	end;
end;






SPIRAL_DIR_UP = 0;
SPIRAL_DIR_RIGHT = 1;
SPIRAL_DIR_DOWN = 2;
SPIRAL_DIR_LEFT = 3;

function position_satisfies_condition(x, y, condition, last_dir, last_mag)
	if condition(x, y) then
		return x, y;
	end;
	
	output("position_satisfies_condition() called, x is " .. tostring(x) .. ", y is " .. tostring(y) .. ", last_dir is " .. tostring(last_dir) .. " and last_mag is " .. tostring(last_mag));
	
	-- condition not satisfied, keep searching
	last_dir = last_dir or SPIRAL_DIR_LEFT;
	last_mag = last_mag or 0;
		
	if last_dir == SPIRAL_DIR_LEFT then
		last_dir = SPIRAL_DIR_UP;
		last_mag = last_mag + 1;
		return position_satisfies_condition(x, y + last_mag, condition, last_dir, last_mag);
	elseif last_dir == SPIRAL_DIR_UP then
		last_dir = SPIRAL_DIR_RIGHT;
		return position_satisfies_condition(x + last_mag, y, condition, last_dir, last_mag);
	elseif last_dir == SPIRAL_DIR_RIGHT then
		last_dir = SPIRAL_DIR_DOWN;
		last_mag = last_mag + 1;
		return position_satisfies_condition(x, y - last_mag, condition, last_dir, last_mag);
	elseif last_dir == SPIRAL_DIR_DOWN then
		last_dir = SPIRAL_DIR_LEFT;
		return position_satisfies_condition(x - last_mag, y, condition, last_dir, last_mag);
	end;
end;



function region_exists(scripting, region_name)
	if not is_string(region_name) then
		script_error("ERROR: region_exists() called but region supplied [" .. tostring(region_name) .. "] is not a string");
		return false;
	end;

	local region_list = scripting.game_interface:model():world():region_manager():region_list();
	
	for i = 0, region_list:num_items() do
		if region_list:item_at(i):name() == region_name then
			return true;
		end;
	end;
	
	return false;
end;





function faction_owns_region(faction, region_key)
	local region_list = faction:region_list();

	for i = 0, region_list:num_items() - 1 do
		if region_list:item_at(i):name() == region_key then
			return true;
		end;
	end;
	
	return false;
end;


-- returns true if the supplied faction owns any of the settlements in the list
function faction_owns_region_list(faction, region_list)
	for i = 1, #region_list do
		if faction_owns_region(faction, region_list[i]) then
			return true;
		end;
	end;
	
	return false;
end;