
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	SCRIPT FOR CAMPAIGN POINT DEFENSE
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

-- saving/loading the state of this system
__campaign_defense_loadstring = "";
__CAMPAIGN_DEFENSE_INACTIVE = "0";
__CAMPAIGN_DEFENSE_ACTIVE = "1";


-- generates a string which encapsulates the vital state of this system to get packed into the savegame
function generate_campaign_defense_loadstring()
	local retval = "";
	
	for i = 1, #__campaign_defenses do
		local curr_defense = __campaign_defenses[i];
		
		retval = retval .. curr_defense:generate_campaign_defense_loadstring();
	end;
	
	return retval;
end;


-- searches the defense loadstring and returns whether that defense should still be running
function query_loadstring_campaign_defense_is_active(name)
	local str_start, str_end = string.find(__campaign_defense_loadstring, name);
	
	if not str_end then
		-- didn't find the campaign defense record in the loadstring, so returning true (so the campaign defense is active)
		return true;
	end;
	
	-- loadstring is encoded in the format:
	-- region_name:0:123;
	-- first numeric is whether the campaign defense object is active, second is the army char cqi. Terminated by semicolon
	local retval_str_pos = str_end + 2;
	local retval_str = string.sub(__campaign_defense_loadstring, retval_str_pos, retval_str_pos);
	
	if retval_str == __CAMPAIGN_DEFENSE_ACTIVE then
		return true;
	end;
	
	return false;
end;


-- searches the defense loadstring and returns the cqi of the subject army
function query_loadstring_campaign_defense_cqi(name)
	local str_start, str_end = string.find(__campaign_defense_loadstring, name);
	
	if not str_end then
		-- didn't find the campaign defense record in the loadstring, so returning nil
		return nil;
	end;
	
	-- loadstring is encoded in the format:
	-- region_name:0:123;
	-- first numeric is whether the campaign defense object is active, second is the army char cqi. Terminated by semicolon
	local retval_str_start = str_end + 4;
	local retval_str_end = string.find(__campaign_defense_loadstring, ";", retval_str_start);
	
	if not retval_str_end then
		script_error("ERROR: query_loadstring_campaign_defense_army(" .. name .. ") called, found defense setup but no army identifier in loadstring [" .. __campaign_defense_loadstring .. "]");
		return nil;
	end;
	
	local retval_str = string.sub(__campaign_defense_loadstring, retval_str_start, retval_str_end - 1);
	
	return retval_str;
end;





__campaign_defenses = {};

campaign_defense = {
	cm = nil,
	name = "",
	faction = "",
	cqi = "",
	should_award_upkeep = true,
	condition = nil,
	callback = nil,
	active = false,
	movement_enabled = true
};

function campaign_defense:new(name, faction, cqi, condition, callback)
	if not is_string(name) then
		script_error("ERROR: tried to create campaign defense but supplied name [" .. tostring(name) .. "] is not a string");
		return false;
	end;
	
	if not is_string(faction) then
		script_error("ERROR: tried to create campaign defense but supplied faction [" .. tostring(faction) .. "] is not a string");
		return false;
	end;
	
	if is_number(cqi) then
		cqi = tostring(cqi);
	end;
		
	if not is_string(cqi) and not is_nil(cqi) then
		script_error("ERROR: tried to create campaign defense but supplied cqi [" .. tostring(cqi) .. "] is not a string or nil");
		return false;
	end;
			
	if not is_function(condition) then
		script_error(name .. " ERROR: tried to create campaign defense but supplied condition [" .. tostring(condition) .. "] is not a function");
		return false;
	end;
	
	if not is_function(callback) and not is_nil(callback) then
		script_error(name .. " ERROR: tried to create campaign defense but supplied callback [" .. tostring(callback) .. "] is not a function");
		return false;
	end;
	
	local cm = get_cm();
	
	local cd = {};
		
	setmetatable(cd, self);
	self.__index = self;
	self.__tostring = function() return TYPE_CAMPAIGN_DEFENSE end;
	
	cd.cm = cm;
	cd.name = "Campaign_Defense_" .. name;
	cd.faction = faction;
	cd.cqi = cqi;
	cd.garrison = garrison;
	cd.condition = condition;
	cd.callback = callback;
		
	-- load these values from a previous savegame
	cd.active = query_loadstring_campaign_defense_is_active(name);
	
	-- if there is a valid cqi string in the loadstring, then use that, otherwise use what we were given
	local cqi_from_loadstring = query_loadstring_campaign_defense_cqi(name);
	
	if cqi_from_loadstring then
		cd.cqi = cqi_from_loadstring;
	end;
	
	if not cd.cqi or cd.cqi == "" then
		script_error(cd.name .. " ERROR: couldn't find an army cqi, presuming that the army was never spawned. Deactivating this campaign_defense object.");
		cd.active = false;
	else
		cm:add_listener(
			cd.name,
			"FactionTurnStart",
			function(context) return context:faction():name() == cd.faction end,
			function() cd:turn_start() end,
			true
		);
	
		-- add this campaign defense to the global list
		table.insert(__campaign_defenses, cd);
	end;
			
	return cd;
end;


function campaign_defense:set_callback(callback)
	if not is_function(callback) then
		script_error(self.name .. " ERROR: set_callback() called but supplied callback [" .. callback .. "] is not a function");
		return false;
	end;
	
	self.callback = callback;
end;


function campaign_defense:set_should_award_upkeep(value)
	if value == false then
		self.should_award_upkeep = false;
	else
		self.should_award_upkeep = true;
	end;
end;


function campaign_defense:dump()
	output(self.name .. ":");
	output("\tfaction is " .. tostring(self.faction));
	output("\tcqi is " .. tostring(self.cqi));
	output("\tcondition is " .. tostring(self.condition));
	output("\tcallback is " .. tostring(self.callback));
	output("\tactive is " .. tostring(self.active));
	output("\tmovement enabled is " .. tostring(self.movement_enabled));
end;






function campaign_defense:turn_start()

	-- award upkeep
	if self.should_award_upkeep then
		local char = self:get_army_char();
		
		if not char or not (char:has_military_force()) then
			-- we couldn't find this character or he doesn't have a military force, either that means that he's died or something has gone wrong
			
			self.cm:remove_listener(self.name);
			-- enable movement just in case
			self:enable_movement(true);
			return false;
		else
			local upkeep_to_add = char:military_force():upkeep();
			output(self.name .. " adding upkeep of " .. tostring(upkeep_to_add) .. " to faction " .. self.faction);
			self.cm:treasury_mod(self.faction, upkeep_to_add);
		end;
	end;
	
	if self.active then
		if self.condition() then
			-- condition is satisfied
			self:enable_movement(true);
			self.callback();
			self.active = false;
			return;
			
		else
			-- prevent movement from happening
			-- self.cm:zero_action_points("character_cqi:" .. self.cqi);
			self:enable_movement(false);
		end;
	end;
end;


function campaign_defense:enable_movement(value)
	if value then
		if not self.movement_enabled then
			self.movement_enabled = true;
			
			local char_str = "character_cqi:" .. self.cqi;
			self.cm:enable_movement_for_character(char_str);
			output(self.name .. " enabling movement for character " .. char_str);
		end;
	else
		if self.movement_enabled then
			self.movement_enabled = false;
					
			local char_str = "character_cqi:" .. self.cqi;
			self.cm:disable_movement_for_character(char_str);
			output(self.name .. " disabling movement for character " .. char_str);
		end;
	end;
end;



function campaign_defense:generate_campaign_defense_loadstring()
	local active_str = __CAMPAIGN_DEFENSE_ACTIVE;
	
	if not self.active then
		active_str = __CAMPAIGN_DEFENSE_INACTIVE;
	end;
		
	local retval = self.name .. "," .. active_str .. "," .. self.cqi .. ";";

	return retval;
end;


function campaign_defense:get_army_char()
	local faction = get_faction(self.cm.scripting, self.faction);
	
	if not faction then
		script_error(self.name .. " ERROR: get_army_char() called but couldn't find the subject faction [" .. tostring(self.faction) .. "]");
		return false;
	end;
	
	local character_list = faction:character_list();
	
	for i = 0, character_list:num_items() - 1 do
		local char = character_list:item_at(i);
		
		if (tostring(char:cqi()) == tostring(self.cqi)) then
			return char;
		end;
	end;
		
	return false;
end;


function campaign_defense:stop()
	output(self.name .. " stopping");
	self.cm:remove_listener(self.name);
	self.active = false;
	self:enable_movement(true);
end;









--
-- some functions to further automate specific defense behaviours
--

function create_force_in_garrison(faction_name, army_string, region_name, name)
	local cm = get_cm();

	local region = get_region(cm.scripting, region_name);
	
	if not region then
		script_error("create_force_in_garrison() ERROR: couldn't find region " .. region_name);
		return false;
	end;
	
	local faction = get_faction(cm.scripting, faction_name);
	
	if not faction then
		script_error("create_force_in_garrison() ERROR: couldn't find faction " .. faction_name);
		return false;
	end;
	
	local settlement = region:settlement();
		
	cm:create_force(faction_name, army_string, region_name, settlement:logical_position_x(), settlement:logical_position_y(), name, false);		-- not multiplayer safe !
	
	-- attempt to find the character cqi now that it's been created
	local character_list = faction:character_list();
	
	for i = 0, character_list:num_items() - 1 do
		local char = character_list:item_at(i);
		
		if char:has_garrison_residence() and char:has_region() then
			if char:region():name() == region_name then
				if char == char:region():garrison_residence():army():general_character() then
					return char:cqi();
				end;
			end;
		end;
	end;
	
	script_error("create_force_in_garrison() ERROR: created force but couldn't find it afterwards, how can this be?");
	return false;
end;



function start_defense(name, faction_name, cqi, target_regions, trigger_regions, message)
	local should_override_message = false;

	local cd = campaign_defense:new(
		name,
		faction_name,
		cqi,
		function()
			if check_defense(name, target_regions) then
				return true;
			end;
			
			if check_defense_trigger_regions(name, trigger_regions) then
				should_override_message = true;
				return true;
			end;
			
			return false;
		end
	);
	
	cd:set_callback(
		function()
			if message and not should_override_message then
				local army_char = cd:get_army_char();
				if army_char then
					release_defense(name, local_faction, faction_name, cd:get_army_char():cqi(), message);
				end;
			else
				release_defense(name);
			end;
		end
	);
	
	return cd;
end;


-- check if the local faction holds more than target_regions number of regions, or if they hold any of
-- the trigger regions specified in the trigger_regions table of strings
function check_defense(name, target_regions)
	local cm = get_cm();
	local regions_held = regions_held_by_faction(cm.scripting, local_faction);
	
	output("Checking " .. name .. " Defense Condition, number of regions currently held is " .. tostring(regions_held) .. ", target is " .. tostring(target_regions));
	return regions_held >= target_regions;
end;	
	
	
function check_defense_trigger_regions(name, trigger_regions)
	if not trigger_regions then
		return false;
	end;
	
	local region_manager = cm:model():world():region_manager();
	
	for i = 1, #trigger_regions do
		local current_trigger_region_name = trigger_regions[i];
		
		local current_trigger_region = region_manager:region_by_key(current_trigger_region_name);
		
		if current_trigger_region then
			local owning_faction_name = current_trigger_region:owning_faction():name();
			
			if owning_faction_name == local_faction then
				output("\tcheck_defense has determined that region " .. current_trigger_region_name .. " is owned by the player's faction " .. local_faction .. " which will trigger the immediate release of a defense force nearby");
				return true;
			end;
		else
			script_error("check_defense() couldn't find region with key [" .. current_trigger_region_name .. "], check start_defense setup for campaign defense [" .. name .."]");
			return false;
		end;
	end;
	
	return false;
end;


function release_defense(name, home_faction_name, target_faction_name, cqi, message)
	output(name .. " Defense is released!");
	
	local cm = get_cm();
		
	if is_string(message) then
		local char = get_character_from_faction_by_cqi(get_faction(cm.scripting, target_faction_name), cqi);
		
		if not char then
			script_error("ERROR: release_defense couldn't find character with cqi [" .. tostring(cqi) .. "] in target faction [" .. target_faction_name .. "]");
			return false;
		end;
	
		local char_x = char:display_position_x();
		local char_y = char:display_position_y();
	
		cm:add_listener(
			"Release_Defense" .. name,
			"FactionTurnStart",
			function(context) return context.string == home_faction_name end,
			function()
				cm:show_message_event(message, char_x, char_y);
			end,
			false
		);
	end;
end;




