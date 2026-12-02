



__generated_battle = nil;

__GENERATED_ARMY_IS_PLAYER = 0;
__GENERATED_ARMY_IS_ALLY_OF_PLAYER = 1;
__GENERATED_ARMY_IS_ENEMY_OF_PLAYER = 2;


generated_battle = {
	bm = nil,
	sm = nil,
	generated_armies = {},
	is_debug = false,
	prevent_deployment = false,
	battle_has_started = false
};



function generated_battle:new(prevent_deployment, is_debug)
	local gb = {};
	
	setmetatable(gb, self);
	self.__index = self;
	self.__tostring = function() return TYPE_GENERATED_BATTLE end;
	
	local bm = get_bm(true);
	local sm = get_messager();
	
	gb.bm = bm;
	gb.sm = sm;
	gb.is_debug = is_debug;
	gb.prevent_deployment = prevent_deployment;
	
	bm:out("==============================");
	bm:out("==============================");
	bm:out("== generated_battle created ==");
	bm:out("==============================");
	bm:out("==============================");

	-- build all our generated_army objects
	gb:build_armies();
	
	-- deployment message
	bm:register_phase_change_callback(
		"Deployment", 
		function() 
			gb:start_deployment();
		end
	);
	
	-- ending deployment
	if prevent_deployment then
		bm:setup_battle(function() gb:start_battle() end);
	else
		bm:register_phase_change_callback("Deployed", function() gb:start_battle() end);
	end;

	return gb;
end;


-- build the collection of generated armies for this battle
function generated_battle:build_armies()
	self.generated_armies = {};

	local alliances = self.bm:alliances();
				
	for i = 1, alliances:count() do
		local armies = alliances:item(i):armies();
		
		self.generated_armies[i] = {};
		
		if self.is_debug then
			self.bm:out("\tadding alliance " .. tostring(i) .. ":");
		end;
				
		for j = 1, armies:count() do
			local current_army = armies:item(j);
			
			local ga = generated_army:new(i, j, current_army, self, self.is_debug);
			
			table.insert(self.generated_armies[i], ga);
			
			if self.is_debug then
				self.bm:out("\t\tadding army " .. tostring(j) .. " containing " .. tostring(ga.total_units) .. " units");
			end;
		end;	
	end;
	
	self.bm:out(" ");
end;



-- called internally when deployment starts
function generated_battle:start_deployment()
	self.bm:out("Starting deployment");
	self.sm:trigger_message("deployment_started");
			
	if not self.prevent_deployment then
		self.bm:enable_cinematic_ui(false, true, false);
	end;
	
	-- unhide the ui if it hasn't already been unhidden
	if self.prevent_deployment then
		self.bm:enable_cinematic_ui(false, true, false);
	end;
end;



-- called internally when the playable battle starts
function generated_battle:start_battle()
	self.battle_has_started = true;

	self.bm:out("Starting generated battle");
	self.sm:trigger_message("battle_started");
	
	-- unhide the ui if it hasn't already been unhidden
	if self.prevent_deployment then
		self.bm:enable_cinematic_ui(false, true, false);
	end;
end;



-- called internally when the playable battle starts
function generated_battle:has_battle_started()
	return self.battle_has_started;
end;





--	Returns the generated_army corresponding to a supplied alliance and army number. Used by battle scripts to get a handle to 
--	generated_army objects to be able to give them further orders.
function generated_battle:get_army(alliance_number, army_number)
	if not is_number(alliance_number) then
		script_error(self.name .. " ERROR: get_army() called but supplied alliance number [" .. tostring(alliance_number) .. "] is not a number");
		return false;
	end;
	
	local armies = self.generated_armies[alliance_number];
	
	if not is_table(armies) then
		script_error(self.name .. " ERROR: get_army() called but couldn't find any records matching supplied alliance number [" .. tostring(alliance_number) .. "]");
		return false;
	end;
	
	if not is_number(army_number) then
		script_error(self.name .. " ERROR: get_army() called but supplied army number [" .. tostring(army_number) .. "] is not a number");
		return false;
	end;
	
	local generated_army = armies[army_number];
	
	if not is_generatedarmy(generated_army) then
		script_error(self.name .. " ERROR: get_army() called but couldn't find a generated_army matching supplied army number [" .. tostring(army_number) .. "], though the alliance was valid");
		return false;
	end;
	
	return generated_army;
end;



--
--	Takes an alliance and army number, and returns a table of all sunits that are allied to this army.
--	Used by generated_army objects to build a list of all their allies.
--
function generated_battle:get_allied_force(alliance_num, army_num)
	local retval = {};

	for i = 1, #self.generated_armies do
		if i == alliance_num then
			for j = 1, #self.generated_armies[i] do
				if j ~= army_num then
					-- add this force to the retval force
					local generated_army_sunits = self.generated_armies[i][j].sunits;
					
					for k = 1, #generated_army_sunits do
						table.insert(retval, generated_army_sunits[k]);
					end;
				end;
			end;
		end;
	end;
	
	return retval;
end;



--
--	Takes an alliance and army number, and returns a table of all sunits that are the enemy of this army.
--	Used by generated_army objects to build a list of all their enemies.
--
function generated_battle:get_enemy_force(alliance_num, army_num)
	local retval = {};

	for i = 1, #self.generated_armies do
		if i ~= alliance_num then
			for j = 1, #self.generated_armies[i] do
				-- add this force to the retval force
				local generated_army_sunits = self.generated_armies[i][j].sunits;
				
				for k = 1, #generated_army_sunits do
					table.insert(retval, generated_army_sunits[k]);
				end;
			end;
		end;
	end;
	
	return retval;
end;


--	advice_on_message
--	Takes a string message, a string advice key, and an optional time offset in ms. Instruct the generated_battle to play a piece of
--	advice on receipt of a message, with the optional time offset so that it doesn't happen robotically at the same moment as the message.
function generated_battle:advice_on_message(message, advice_key, wait_offset)
	if not is_string(advice_key) then
		script_error("generated_battle ERROR: advice_on_message() called but supplied advice key [" .. tostring(advice_key) .. "] is not a string");
		return false;
	end;

	if not is_string(message) then
		script_error("generated_battle ERROR: advice_on_message() called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;
	
	if is_nil(wait_offset) then
		wait_offset = 0;
	elseif not is_number(wait_offset) or wait_offset < 0 then
		script_error("generated_battle ERROR: advice_on_message() called but supplied wait_offset [" .. tostring(wait_offset) .. "] is not a positive number");
		return false;
	end;
	
	self.sm:add_listener(
		message,
		function()
			self.bm:callback(
				function()
					self.bm:out("generated_battle:advice_on_message() now queueing advice " .. advice_key);
					self.bm:queue_advisor(advice_key);
				end,
				wait_offset
			);
		end
	);
end;



--	message_on_time_offset
--	Takes a string message and a wait time in ms. Waits for the specified interval and then triggers the message. If the battle
--	has not yet started then it waits for the battle to start before commencing waiting.
function generated_battle:message_on_time_offset(message, wait_time)
	if not is_string(message) then
		script_error("generated_battle ERROR: message_on_time_offset() called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;

	if not is_number(wait_time) then
		script_error("generated_battle ERROR: message_on_time_offset() called but supplied wait_time [" .. tostring(wait_time) .. "] is not a number, it needs to be a time in ms");
		return false;
	end;
	
	-- if the battle has not started then offset this 
	if not self.battle_has_started then
		self.sm:add_listener("battle_started", function() self:message_on_time_offset(message, wait_time) end);
		return;
	end;
	
	self.bm:callback(function() self.sm:trigger_message(message) end, wait_time);
end;














































generated_army = {
	bm = nil,
	sm = nil,
	name = "",
	army = nil,
	alliance_number = 0,
	army_number = 0,
	sunits = {},
	script_ai_planner = nil,
	total_units = 0,
	generated_battle = nil,
	is_allied_to_player = false,
	enemy_force = {},
	allied_force = {},
	enemies_and_allies_known = false,
	is_debug = false
};


function generated_army:new(alliance_number, army_number, army, generated_battle, is_debug)
	if not is_number(alliance_number) then
		script_error("ERROR: tried to created generated_army but supplied alliance number [" .. tostring(alliance_number) .. "] is not a number");
		return false;
	end;
	
	if not is_number(army_number) then
		script_error("ERROR: tried to created generated_army but supplied army number [" .. tostring(army_number) .. "] is not a number");
		return false;
	end;

	if not is_army(army) then
		script_error("ERROR: tried to created generated_army but supplied army [" .. tostring(army) .. "] is not an army");
		return false;
	end;
	
	if not is_generatedbattle(generated_battle) then
		script_error("ERROR: tried to created generated_army but supplied generated battle [" .. tostring(generated_battle) .. "] is not a generated_battle");
		return false;
	end;

	local ga = {};
	
	setmetatable(ga, self);
	self.__index = self;
	self.__tostring = function() return TYPE_GENERATED_ARMY end;
	
	local bm = get_bm();
	local sm = get_messager();
	
	ga.bm = bm;
	ga.sm = sm;
	ga.name = "generated_army_" .. tostring(alliance_number) .. ":" .. army_number;
	ga.alliance_number = alliance_number;
	ga.army_number = army_number;
	
	ga.enemy_force = {};
	ga.allied_force = {};
		
	ga.army = army;
	
	ga.sunits = {};
	ga:build_sunits();
	ga.total_units = #ga.sunits;
	
	-- take control if this is not a local army
	if not (alliance_number == bm:local_alliance() and army_number == bm:local_army()) then
		ga.script_ai_planner = script_ai_planner:new(ga.name, ga.sunits, is_debug);
	end;
			
	ga.generated_battle = generated_battle;
	ga.is_debug = is_debug;

	return ga;
end;


function generated_army:build_sunits()
	if #self.sunits > 0 then
		return;
	end;
	
	local units = self.army:units();
	local r_units = self.army:get_reinforcement_units();
	
	local num_units = units:count();
	
	if is_units(r_units) then
		num_units = num_units + r_units:count();
	end;
	
	for i = 1, num_units do
		local new_sunit = script_unit:new(self.army, i);
		if is_scriptunit(new_sunit) then
			table.insert(self.sunits, new_sunit);
		end;
	end;
end;




--	Builds the enemy_force and allied_force lists, which are tables of scriptunits of all enemies and allies.
--	These are sourced from the generated_battle parent object
function generated_army:get_allied_and_enemy_forces()
	if self.enemies_and_allies_known then
		return;
	end;
	
	self.enemies_and_allies_known = true;
	
	self.enemy_force = self.generated_battle:get_enemy_force(self.alliance_number, self.army_number);
	self.allied_force = self.generated_battle:get_allied_force(self.alliance_number, self.army_number);
end;



--	Assigns all sunits in this generated_army into the script_ai_planner
function generated_army:take_control_of_all_sunits()
	self.script_ai_planner:add_sunits(self.sunits);
end;



--	Releases all sunits in this generated_army from the script_ai_planner
function generated_army:release_control_of_all_sunits()
	self.script_ai_planner:remove_sunits(self.sunits);
	
	-- go through list of sunits and explicitly release them
	for i = 1, #self.sunits do
		local current_sunit = self.sunits[i];
		
		current_sunit.uc:release_control();
	end;
end;



--	attack_on_message
--	Takes a string message. When this message is received the generated_army is ordered to attack its enemy.
function generated_army:attack_on_message(message)
	if not is_string(message) then
		script_error(self.name .. " ERROR: attack_on_message() called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;
		
	-- set up a listener for this message
	self.sm:add_listener(
		message, 
		function() 
			self.bm:out(self.name .. " responding to message " .. message .. ", being told to attack");
			self:attack(true);
		end
	)
end;


function generated_army:attack(no_debug_output)
	-- ensure we have built our allied and enemy forces
	self:get_allied_and_enemy_forces();
		
	-- ensure we have control of all sunits
	self:take_control_of_all_sunits();
	
	if self.is_debug and not no_debug_output then
		self.bm:out(self.name .. ":attack() called");
	end;
	
	self.script_ai_planner:attack_force(self.enemy_force);
end;


--	defend_on_message
--	Takes a string message, an x and y co-ordinate and a radius. When this message is received the generated_army is ordered
--	to defend the specified position with the specified radius.
function generated_army:defend_on_message(message, x, y, radius)
	if not is_string(message) then
		script_error(self.name .. " ERROR: defend_on_message() called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;
	
	if not is_number(x) then
		script_error(self.name .. " ERROR: defend_on_message() called but supplied x co-ordinate [" .. tostring(x) .. "] is not a number");
		return false;
	end;
	
	if not is_number(y) then
		script_error(self.name .. " ERROR: defend_on_message() called but supplied y co-ordinate [" .. tostring(y) .. "] is not a number");
		return false;
	end;
	
	if not is_number(radius) then
		script_error(self.name .. " ERROR: defend_on_message() called but supplied radius [" .. tostring(radius) .. "] is not a number");
		return false;
	end;
	
	-- set up a listener for this message
	self.sm:add_listener(
		message, 
		function() 
			self.bm:out(self.name .. " responding to message message " .. message .. ", being told to defend [" .. tostring(x) .. ", " .. tostring(y) .. "] with radius " .. tostring(radius));
			self:defend(x, y, radius, true);
		end
	)
end;

function generated_army:defend(x, y, radius, no_debug_output)
	if self.is_debug and not no_debug_output then
		self.bm:out(self.name .. ":defend() called, defending position [" .. x .. ", " .. y .. "] with radius " .. radius .. "m");
	end;
	
	-- ensure we have control of all sunits
	self:take_control_of_all_sunits();
	
	self.script_ai_planner:defend_position(v(x, y), radius);
end;



--	release_on_message
--	Takes a string message message. Releases the units in this generated_army to the AI when this message is fired.
function generated_army:release_on_message(message)
	if not is_string(message) then
		script_error(self.name .. " ERROR: release_on_message() called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;
	
	-- set up a listener for this message
	self.sm:add_listener(
		message, 
		function() 
			self.bm:out(self.name .. " responding to message " .. message .. ", being released to AI");
			self:release(true);
		end
	)
end;


function generated_army:release(no_debug_output)
	if self.is_debug and not no_debug_output then
		self.bm:out(self.name .. ":release() called, releasing controlled units to the AI");
	end;

	-- release control of our sunits to the AI
	self:release_control_of_all_sunits();
end;




--	message_on_casualties
--	Takes a string message and unary threshold (between 0 and 1). Fires the message when the casualty rate of this
--	generated army equals or exceeds the stated threshold.
function generated_army:message_on_casualties(message, threshold)
	if not is_string(message) then
		script_error(self.name .. " ERROR: message_on_casualties() called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;
	
	if not is_number(threshold) then
		script_error(self.name .. " ERROR: message_on_casualties() called but supplied threshold [" .. tostring(threshold) .. "] is not a number");
		return false;
	end;
	
	-- if the battle hasn't started then put this off until it has
	if not self.generated_battle:has_battle_started() then
		self.sm:add_listener("battle_started", function() self:message_on_casualties(message, threshold) end);
		return;
	end;
	
	self.bm:watch(
		function()
			local current_casualty_rate = self:get_casualty_rate();
			-- self.bm:out(self.name .. " is checking casualty rate and found it to be " .. tostring(current_casualty_rate));
			return current_casualty_rate > threshold;
		end,
		0,
		function()
			self.bm:out(self.name .. " casualty rate has exceeded threshold of " .. threshold .. ", triggering script message " .. message);		
			self.sm:trigger_message(message)
		end,
		self.name
	);
end;


function generated_army:get_casualty_rate()
	return 1 - proportion_alive(self.army);
end;



--	message_on_proximity_to_enemy
--	Takes a string message and distance in metres. Fires the message when this generated army finds itself
--	with the given distance of its enemy
function generated_army:message_on_proximity_to_enemy(message, distance)
	if not is_string(message) then
		script_error(self.name .. " ERROR: message_on_proximity_to_enemy() called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;
	
	if not is_number(distance) then
		script_error(self.name .. " ERROR: message_on_proximity_to_enemy() called but supplied distance [" .. tostring(distance) .. "] is not a number");
		return false;
	end;
	
	-- if the battle hasn't started then put this off until it has
	if not self.generated_battle:has_battle_started() then
		self.sm:add_listener("battle_started", function() self:message_on_proximity_to_enemy(message, distance) end);
		return;
	end;
	
	-- ensure we have built our allied and enemy forces
	self:get_allied_and_enemy_forces();
	
	self.bm:watch(
		function()
			local current_distance = distance_between_forces(self.army, self.enemy_force, true);
			-- self.bm:out(self.name .. " is checking current distance to enemy and found it to be " .. tostring(current_distance) .. "m");
			return current_distance < distance;
		end,
		0,
		function()
			self.bm:out(self.name .. " enemy have moved within " .. distance .. "m, triggering script message " .. message);		
			self.sm:trigger_message(message);
		end,
		self.name
	);
end;




--	message_on_rout_proportion
--	Takes a string message message and unary threshold (between 0 and 1). Fires the message when the unary proportion of
--	routing units in this generated army equals or exceeds the given threshold.
function generated_army:message_on_rout_proportion(message, threshold)
	if not is_string(message) then
		script_error(self.name .. " ERROR: message_on_rout_proportion() called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;
	
	if not is_number(threshold) then
		script_error(self.name .. " ERROR: message_on_rout_proportion() called but supplied threshold [" .. tostring(threshold) .. "] is not a number");
		return false;
	end;
	
	-- if the battle hasn't started then put this off until it has
	if not self.generated_battle:has_battle_started() then
		self.sm:add_listener("battle_started", function() self:message_on_rout_proportion(message, threshold) end);
		return;
	end;
	
	self.bm:watch(
		function()
			local current_rout_proportion = self:get_rout_proportion();
			-- self.bm:out(self.name .. " is checking rout proportion and found it to be " .. tostring(current_rout_proportion));		
			return current_rout_proportion >= threshold;
		end,
		0,
		function()
			self.bm:out(self.name .. " rout proportion has exceeded threshold of " .. threshold .. ", triggering script message " .. message);
			self.sm:trigger_message(message)
		end,
		self.name
	);
end;


function generated_army:get_rout_proportion()
	local units_routing = num_units_routing(self.army);
	
	return units_routing / self.total_units;	
end;







--	message_on_seen_by_enemy
--	Takes a string message. Triggers the message when this unit becomes visible to the enemy.
function generated_army:message_on_seen_by_enemy(message)
	if not is_string(message) then
		script_error(self.name .. " ERROR: message_on_seen_by_enemy() called but supplied message [" .. tostring(message) .. "] is not a string");
		return false;
	end;
	
	
	-- if the battle hasn't started then put this off until it has
	if not self.generated_battle:has_battle_started() then
		self.sm:add_listener("battle_started", function() self:message_on_seen_by_enemy(message) end);
		return;
	end;
	
	-- get a handle to the enemy alliance (bit inelegant, this)
	local enemy_alliance = nil;
	if self.alliance_number == 1 then
		enemy_alliance = self.bm:alliances():item(2);
	else
		enemy_alliance = self.bm:alliances():item(1);
	end;
	
		
	self.bm:watch(
		function()
			return is_visible(self.sunits, enemy_alliance);
		end,
		0,
		function()
			self.bm:out(self.name .. " is visible to its enemy, triggering script message " .. message);
			self.sm:trigger_message(message)
		end,
		self.name
	);
end;
