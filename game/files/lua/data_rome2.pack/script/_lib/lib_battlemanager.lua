
----------------------------------------------------------------------------------------------------------
-- **************************************************************************************************** --
----------------------------------------------------------------------------------------------------------
--[[

****************
*** Synopsis ***
****************

The battle manager wrapper for the battle object. Using the battle manager where you would otherwise use the nude api gives several advantages:-

- Battle manager won't wet the bed when you try and unregister a timer that you've already unregistered
- It provides a much more powerful callback interface
- Console output is prepended with timestamps
- Battle manager can watch a boolean condition and trigger a callback when it's met
- Battle manager now contains the rout manager
- Other goodies

As a rule of thumb, you should avoid using the battle object except to create the battle manager object.


*************
*** Usage ***
*************

CREATION

To create a battle manager::

bm = battle_manager:new(
	battle					-- link to a/the battle object
);



CALLBACKS

Use callbacks to call function blocks in the future::

bm:callback(
	function() Charge_Roman_Cavalry() end,					-- function block to call
	15000,													-- time in ms to wait before calling it
	"Roman_Cav"												-- optional string name for the callback. Doesn't need to be unique. Used to cancel the callback
);

Alternatively use the following to repeatedly call the same callback::

bm:repeat_callback(
	function() Warn_Of_Artillery_Strike() end,				-- function block to call (repeatedly)
	120000,													-- time in ms between calls
	"Artillery_Warning"										-- optional string name, doesn't need to be unique. Used to cancel the callback
);




WATCHES

You can use a watch to monitor any boolean condition, and then call a function when that condition becomes true.
This is more elegant than a whole load of separate functions to poll stuff constantly.

To create a watch::

bm:watch(
	function() return Enemy_Units_Routing() > 5 end,		-- a function block that returns the boolean condition to test
	3000,													-- delay in milliseconds to wait before calling the target function after the boolean condition is met
	function() Advise_of_Enemy_Routing() end,				-- the target function to call when the condition is met
	"Enemy_Unit_Rout_Watch"									-- an optional string name for the watch. Doesn't need to be unique. Used to cancel the watch
);




CANCELLING CALLBACKS & WATCHES

You can cancel callbacks and/or watches of a given name by using the following command. Note that all callbacks and watches
with a matching name will be cancelled.

bm:remove_process("Enemy_Unit_Rout_Watch");					-- removes any callbacks/watches with a matching key



]]
----------------------------------------------------------------------------------------------------------


my_battle_manager = nil;

battle_manager = {
	watch_list = {},
	phase_change_callback_list = {},
	esc_key_callback_list = {},
	advisor_list = {},
	battle = nil,
	tm = nil,
	should_close_queue_advice = true,
	advice_is_playing = false,
	advisor_force_playing = false,
	advisor_stopping = false,
	advice_dont_play = false,
	battle_phase_change_handler_registered = false,
	player_victory_callback = nil,
	player_defeat_callback = nil,
	debug_angles = false,
	load_balancing = true,
	watch_timer_running = false,
	rout_threshold = 1
};

-- allow battle_manager to properly inherit from battle
function battle_manager:__index(key)
 	local field = rawget(getmetatable(self), key);
	local retval = nil;
	
	if type(field) == "nil" then
		-- key doesn't exist in self, look for it in the prototype object
		local proto = rawget(self, "battle");
		field = proto and proto[key];
				
		if type(field) == "function" then
			-- key exists as a function on the prototype object
			retval = function(obj, ...)
				return field(proto, ...);
			end;
		else
			-- return whatever this key refers to on the prototype object
			retval = field;
		end;
	else
		-- key exists in self
		if type(field) == "function" then
			-- key exists as a function on the self object
			retval = function(obj, ...)
				return field(self, ...);
			end;
		else
			-- return whatever this key refers to on the self object
			retval = field;
		end;
	end;
	
	return retval;
end;


function battle_manager:__tostring()
	return TYPE_BATTLE_MANAGER;
end;


function battle_manager:__type()
	return TYPE_BATTLE_MANAGER;
end;




-----------------------------------------------------------------------------
-- Creation
-----------------------------------------------------------------------------


function battle_manager:new(b)
	if my_battle_manager then		
		script_error("WARNING: Cannot create more than one battle manager!");
		
		return my_battle_manager;
	end;
	if not b then
		script_error("WARNING: No battle object supplied to battle_manager - creating one, but this should really be fixed.");
		
		b = empire_battle:new();
	end;
	
	local bm = {
		battle = b,
		watch_list = {},
		phase_change_callback_list = {},
		esc_key_callback_list = {},
		advisor_list = {}
	};
	
	setmetatable(bm, battle_manager);
	
	my_battle_manager = bm;
		
	bm.tm = timer_manager:new(bm);
		
	return bm;
end;






-----------------------------------------------------------------------------
-- get_bm() command, can be called by any bit of script to get 
-- a current battlemanager
-----------------------------------------------------------------------------

function get_bm(should_force)
	local retval = nil;

	if my_battle_manager then
		retval = my_battle_manager;
	else
		--battle manager hasn't been set up yet
		if should_force then
			-- create something to return
			local battle = empire_battle:new();
			local bm = battle_manager:new(battle, true);
		
			if bm then
				retval = bm;
			else
				-- print something to the console as we're not returning a battlemanager object, just a battle object
				battle:out("WARNING");
				battle:out("WARNING :: get_bm() couldn't return a battlemanager object, returning a battle object instead - script is likely to break further down the line");
				battle:out("WARNING");
				
				retval = battle;
			end;
		else
			-- throw a wobbly
			local battle = empire_battle:new();
		
			battle:out("ERROR");
			battle:out("ERROR :: get_bm() couldn't return a battlemanager object, returning nil");
			battle:out("ERROR");
		end;
	end;
	
	return retval;
end;









-----------------------------------------------------------------------------
-- Console output
-----------------------------------------------------------------------------

function battle_manager:out(msg)
	self.battle:out("<" .. tostring(timestamp_tick) .. "ms> " .. msg);
end;









-----------------------------------------------------------------------------
-- Prepacked "battle has started" callback
-----------------------------------------------------------------------------

function battle_manager:setup_battle(new_deployment_end_callback)
	
	self.battle:suspend_contextual_advice(true);
	self.battle:suppress_unit_voices(true);
	self.battle:suppress_unit_musicians(true);
	self.battle:steal_input_focus();
	
	self:register_phase_change_callback("Deployed", function() self:end_deployment() end);
	self:register_phase_change_callback("Deployed", new_deployment_end_callback);
	
	self:register_phase_change_callback("Complete", function() self:suspend_contextual_advice(false) end);
end;


function battle_manager:end_deployment()
	self.battle:release_input_focus();
	self.battle:suppress_unit_voices(false);
	self.battle:suppress_unit_musicians(false);
end;










-----------------------------------------------------------------------------
-- Allows the user to register a callback if the battle phase 
-- changes (mainly used to catched "deployed" phase starting 
-- i.e. the start of the battle)
-----------------------------------------------------------------------------

function battle_manager:register_phase_change_callback(new_event, new_callback)
	if not is_string(new_event) then
		script_error("ERROR: battle_manager:register_phase_change_callback() event " .. tostring(new_event) .. " given that is not a string!");
		
		return false;
	end;

	if not is_function(new_callback) then
		script_error("ERROR: battle_manager:register_phase_change_callback() callback " .. tostring(new_callback) .. " given that is not a function!");
		
		return false;
	end;
	
	local new_phase_change_callback = {
										event = new_event,
										callback = new_callback
									};
	
	table.insert(self.phase_change_callback_list, new_phase_change_callback);
		
	if not self.battle_phase_change_handler_registered then		
		self:register_battle_phase_handler("battle_manager_phase_change");
		self.battle_phase_change_handler_registered = true;
	end;
end;


function battle_manager_phase_change(event)
	my_battle_manager:out("\t\tEvent triggered :: " .. event:get_name());

	for i = 1, #my_battle_manager.phase_change_callback_list do	
		if my_battle_manager.phase_change_callback_list[i].event == event:get_name() then
			my_battle_manager.phase_change_callback_list[i].callback();
		end;
	end;
end;



-----------------------------------------------------------------------------
-- Allows the user to register a callback for if the ESC key is pressed
-----------------------------------------------------------------------------

function battle_manager:register_esc_key_callback(new_label, new_callback)
	if not is_string(new_label) then
		script_error("ERROR:: register_esc_key_callback() called but supplied label " .. tostring(new_label) .. " is not a string!");
		
		return false;
	end;

	if not is_function(new_callback) then
		script_error("ERROR:: register_esc_key_callback() called but supplied callback " .. tostring(new_callback) .. " is not a function!");
		
		return false;
	end;
	
	-- search for label in the current list, if we don't find it it can go in
	for i = 1, #self.esc_key_callback_list do
		if new_label == self.esc_key_callback_list[i].label then
			script_error("ERROR: register_esc_key_callback() called but supplied label " .. new_label .. " is already registered, aborting");
			
			return false;
		end;	
	end;

	--self:out("Adding object to esc_key_callback_list! Label is " .. new_label .. " and object is " .. tostring(new_callback));
	
	local callback_entry = {
		label = new_label,
		callback = new_callback
	};
	
	table.insert(self.esc_key_callback_list, callback_entry);
	
	-- if we didn't have a callback but do now, start to listen for the esc key
	if #self.esc_key_callback_list == 1 then
		--self:out("Starting to listen for ESC key!");
		self:steal_escape_key();
	end;
	
	--self:out("\tObject in table is " .. tostring(self.esc_key_callback_list[#self.esc_key_callback_list].callback) .. " with label " .. self.esc_key_callback_list[#self.esc_key_callback_list].label);
end;


function battle_manager:unregister_esc_key_callback(label_to_remove)
	if not is_string(label_to_remove) then
		script_error("ERROR:: unregister_esc_key_callback() called but supplied label " .. tostring(label_to_remove) .. " is not a string!");
		
		return false;
	end;
	
	--bm:out("unregister_esc_key_callback() called with label " .. tostring(label_to_remove));
	
	-- go through the callback list and remove any matching entries
	for i = 1, #self.esc_key_callback_list do
		--bm:out("Checking callback list item " .. tostring(i) .. " of " .. tostring(#self.esc_key_callback_list) .. ", self.esc_key_callback_list[" .. tostring(i) .. "].label is " .. tostring(self.esc_key_callback_list[i].label) .. " and label to remove is " .. label_to_remove);
	
		if label_to_remove == self.esc_key_callback_list[i].label then
			--bm:out("\tThey're the same! Removing entry and breaking");
			table.remove(self.esc_key_callback_list, i);
			break;
		else
			--bm:out("\tThey're not the same.");
		end;
	end;
	
	--bm:out("#self.esc_key_callback_list is now " .. tostring(#self.esc_key_callback_list));
	
	if #self.esc_key_callback_list == 0 then
		--bm:out("Releasing ESC key");
		self:release_escape_key();
	end;
end;


function Esc_Key_Pressed()
	local callback_list = get_bm().esc_key_callback_list;
	
	for i = 1, #callback_list do
		callback_list[i].callback();
	end;
end;


function battle_manager:steal_escape_key()
	if #self.esc_key_callback_list == 1 then
		self.battle:steal_escape_key();
	end;
end;
	

function battle_manager:release_escape_key()
	if #self.esc_key_callback_list == 0 then
		self.battle:release_escape_key();
	end;
end;






-----------------------------------------------------------------------------
-- Victory callback registration (someone has won)
--
-- Supplied callback is called when the game wants to go into the 
-- victory countdown. It's left to the calling battle script
-- to determine who has actually won, what action to take, and to 
-- call battle_manager:end_battle() to actually let the battle end.
-----------------------------------------------------------------------------

function battle_manager:setup_victory_callback(callback)
	self:register_victory_countdown_callback(callback);
	self:change_victory_countdown_limit(-1);
end;


function battle_manager:register_victory_countdown_callback(callback)
	self:register_phase_change_callback("VictoryCountdown", callback);
end;


function battle_manager:end_battle()
	bm:change_victory_countdown_limit(0);
end;









-----------------------------------------------------------------------------
-- Old battle-ending handlers. These can still be used but won't 
-- get called until the battle results screen.
-----------------------------------------------------------------------------

function battle_manager:register_results_callbacks(player_victory_callback, player_defeat_callback)
	self.battle:register_command_handler("Battle_Manager_Battle_Results");
	
	self.player_victory_callback = player_victory_callback;
	self.player_defeat_callback = player_defeat_callback;
end;


function Battle_Manager_Battle_Results(event)
	if event:get_name() == "Battle Results" then
		my_battle_manager:process_results(event:get_bool1());
	end;
end;


function battle_manager:process_results(result)
	if result then
		self:out("The Player has won the battle!");
		if self.player_victory_callback then
			self.player_victory_callback();
		else
			script_error("No victory callback was present? If you're not seeing outro advice and you expected to then something broke.");
		end;
	else
		self:out("The Player has lost the battle!");
		if self.player_defeat_callback then
			self.player_defeat_callback();
		else
			script_error("No defeat callback was present? If you're not seeing outro advice and you expected to then something broke.");
		end;
	end;
end;














-----------------------------------------------------------------------------
-- Achievements :: needs filling in for each game :<
-----------------------------------------------------------------------------

function battle_manager:unlock_achievement(key)
	if not is_string(key) then
		script_error("ERROR: unlock_achievement() called but invalid achievement " .. key .. " was given!");
		
		return false;
	end;

	if key == "ACHIEVEMENT_HISTORICAL_BATTLE_2" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_2 :: Alesia achievement :: Alesia achievement description."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_2");
	elseif key == "ACHIEVEMENT_HISTORICAL_BATTLE_3" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_3 :: Pincer Movement :: Win the Battle of Cannae on normal difficulty or higher."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_3");
	elseif key == "ACHIEVEMENT_HISTORICAL_BATTLE_5" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_5 :: Phalanx But No Thanks :: Win the Battle of Pydna on normal difficulty or higher."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_5");
	elseif key == "ACHIEVEMENT_HISTORICAL_BATTLE_6" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_6 :: Carthage Must Be Destroyed :: Win the Siege of Carthage on normal difficulty or higher."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_6");
	elseif key == "ACHIEVEMENT_HISTORICAL_BATTLE_7" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_7 :: The Alexandrine War :: Win the Battle of the Nile on normal difficulty or higher."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_7");
	elseif key == "ACHIEVEMENT_HISTORICAL_BATTLE_9" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_9 :: Reclaiming the Desert :: Win the Battle of Raphia on normal difficulty or higher."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_9");
	elseif key == "ACHIEVEMENT_HISTORICAL_BATTLE_11" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_11 :: Disaster Averted :: Recover at least one legionary eagle from Teutoburg Forest on normal difficulty or higher."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_11");
	elseif key == "ACHIEVEMENT_HISTORICAL_BATTLE_12" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_12 :: Pincer Movement :: Win the Battle of Zama on normal difficulty or higher."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_12");
	elseif key == "ACHIEVEMENT_HISTORICAL_BATTLE_14" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_14 :: This Army Will Fight On :: Recover at least two legionary eagles from Teutoburg Forest on normal difficulty or higher."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_14");
	elseif key == "ACHIEVEMENT_HISTORICAL_BATTLE_15" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_HISTORICAL_BATTLE_15 :: Masters of Germania :: Recover all three legionary eagles from Teutoburg Forest on normal difficulty or higher."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_HISTORICAL_BATTLE_15");
	elseif key == "ACHIEVEMENT_COMPLETE_PROLOGUE_CAMPAIGN" then
		self:out("\tUNLOCKING ACHIEVEMENT :: ACHIEVEMENT_COMPLETE_PROLOGUE_CAMPAIGN :: Queastor :: Complete the Prologue campaign."); 
		return self.battle:unlock_achievement("ACHIEVEMENT_COMPLETE_PROLOGUE_CAMPAIGN");
	else
		self:out("unlock_achievement() called but supplied key is not a recognised achievement!");
	end;
end;












-----------------------------------------------------------------------------
-- Wrappers for the base battle timer functionality
-- (now moved to timer manager)
-----------------------------------------------------------------------------
	
function battle_manager:register_singleshot_timer(name, t)
	--out.ting("[unregister] bm.tm is " .. tostring(bm.tm));

	return self.tm:register_singleshot_timer(name, t);
end;

function battle_manager:register_repeating_timer(name, t)
	--out.ting("[unregister] bm.tm is " .. tostring(bm.tm));

	return self.tm:register_repeating_timer(name, t);
end;

function battle_manager:unregister_timer(name)
	--out.ting("[unregister] bm.tm is " .. tostring(bm.tm));

	return self.tm:unregister_timer(name);
end;
















-----------------------------------------------------------------------------
-- Watch functionality
-----------------------------------------------------------------------------

-- Sets the watch processing script into load balancing mode
function battle_manager:set_load_balancing(value)
	if not is_boolean(value) then 
		value = true;
	end;

	self.load_balancing = value;
end;


-- remove process returns the result of trying to remove the key from the watch list or the callback list
function battle_manager:remove_process(key)
	-- make sure it does both
	local retval = self:remove_process_from_watch_list(key);
	
	return self:remove_process_from_callback_list(key) or retval;
end;


-- purge any watches that match the key name from the watch list. Return true if any were found, false otherwise
function battle_manager:remove_process_from_watch_list(key)
	if #self.watch_list == 0 then
		return false;
	end;
	
	local i = 1;
	local j = #self.watch_list;
	local have_removed_entry = false;
	
	-- walk through the watch list looking for watches with the given key
	while i <= j do
		if self.watch_list[i].entryname == key then
			table.remove(self.watch_list, i);
			have_removed_entry = true;
			j = j - 1;
		else
			i = i + 1;
		end;
	end;
	
	return have_removed_entry;
end;



-- In load-balancing mode this is the maximum interval between checks of a given watch (although it may well check 
-- MORE often in load-balancing mode). In non-load-balancing mode all watches are checked at this interval.
CONST_WATCH_INTERVAL = 2000;


function battle_manager:watch(new_condition, new_time_offset, new_callback, new_entryname)
	if not is_function(new_condition) then
		script_error("ERROR: battle_manager:watch() called but supplied condition " .. tostring(new_condition) .. " is not a function!");
		
		return false;
	end;
	
	if not is_number(new_time_offset) or new_time_offset < 0 then
		script_error("ERROR: battle_manager:watch() called but supplied time offset " .. tostring(new_time_offset) .. " is not a positive number!");
		
		return false;
	end;
	
	if not is_function(new_callback) then
		script_error("ERROR: battle_manager:watch() called but supplied callback " .. tostring(new_callback) .. " is not a function!");
		
		return false;
	end;


	local new_entryname = new_entryname or "";
	
	local new_watch_entry = {
		condition = new_condition, 
		time_offset = new_time_offset, 
		callback = new_callback, 
		entryname = new_entryname, 
		last_check = 0
	};
		
	table.insert(self.watch_list, new_watch_entry);
	
	if #self.watch_list == 1 then
		self:register_repeating_timer("battle_manager_tick_watch_counter", CONST_WATCH_INTERVAL);
		self.watch_timer_running = true;
	end;
end;


function battle_manager_tick_watch_counter()
	my_battle_manager:tick_watch_counter();
end;


function battle_manager:tick_watch_counter()
	if #self.watch_list == 0 then
		return false;
	end;
	
	if not self.load_balancing then
		-- old non-load-balancing script

		local i = 1;
		local j = #self.watch_list;
		local result = false;
		local should_rescan = false;
		
		while i <= j do
			-- process the next watch entry, get back the result and whether it was processed immediately
			result, should_rescan = self:check_watch_entry(i);

			if should_rescan then
				self:tick_watch_counter(); -- rescan the whole list
				
				return false;
			elseif result then
				j = j - 1;
			else
				i = i + 1;
			end;			
		end;
	else
		-- load-balancing script
		
		-- stop the regular watch timer if it's running
		if self.watch_timer_running then
			self.watch_timer_running = false;
			self:unregister_timer("battle_manager_tick_watch_counter");
		end;
		
		-- work out how many watch entries to scan this tick
		local watch_entries_per_tick = math.ceil(#self.watch_list / (CONST_WATCH_INTERVAL / 100));
				
		local next_watch = false;
		
		for i = 1, watch_entries_per_tick do
			-- find watch entry with lowest last_check value
			next_watch = self:get_next_watch_entry();
			
			if next_watch then
				-- check it
				local result, need_to_rescan = self:check_watch_entry(next_watch);				
				
				if need_to_rescan then
					self:tick_watch_counter(); -- rescan the whole list
				
					return false;
				end;
			end;			
		end;
		
		self:callback(function() self:tick_watch_counter() end, 100);
	end;
	
end;

-- go through all the watches and return the one that happened the longest time ago
function battle_manager:get_next_watch_entry()
	if #self.watch_list == 0 then
		return false;
	end;

	local lowest_check = timestamp_tick + 100;
	local next_watch = 0;
	local next_watch_last_check = 0;
	
	for i = 1, #self.watch_list do
		next_watch_last_check = self.watch_list[i].last_check;
	
		if next_watch_last_check < lowest_check then
			next_watch = i;
			lowest_check = next_watch_last_check;
		end;
	end;
	
	return next_watch;
end;


-- check the result of a particular watch, takes an entry number in the 
-- battle manager watch list as parameter
function battle_manager:check_watch_entry(entry_number)
	w = self.watch_list[entry_number];

	w.last_check = timestamp_tick;
		
	-- determine the result of the condition
	local result = w.condition();
	
	-- if the callback happened immediately then we need to rescan the 
	-- whole list as it could have been mangled by whatever the callback did
	local need_to_rescan = false;
	
	-- if it succeeded then we need to call the callback, either now or in the future
	-- (depending on the offset) and also remove the current watch from the watch list
	if result then
		if w.time_offset == 0 then
			local callback = w.callback;
			table.remove(self.watch_list, entry_number);
			callback();
			need_to_rescan = true;
		else
			self:callback(w.callback, w.time_offset, w.entryname);
			table.remove(self.watch_list, entry_number);
		end;
	end;
	
	return result, need_to_rescan;
end;


-- debug command to print the watch list
function battle_manager:print_watch_list()
	if #self.watch_list == 0 then
		self:out("Watch list is empty");
		return;
	end;
	
	self:out("Watch list now looks like:");
	for i = 1, #self.watch_list do
		self:out(i .. ":  " .. tostring(self.watch_list[i].entryname));
	end;
end;


-- stops all watches and callbacks from running
function battle_manager:clear_watches_and_callbacks()
	self.cm:clear_callback_list();
	
	self.watch_list = {};
	
	-- stop the regular watch timer if it's running (load-balanced watch timer is already cancelled by blanking the callback list)
	if self.watch_timer_running then
		self.watch_timer_running = false;
		self:unregister_timer("battle_manager_tick_watch_counter");
	end;
end;











-----------------------------------------------------------------------------
-- Callbacks
--
-- Call battle_manager:callback to register a new callback. Callbacks are stored in a table in chronological
-- order, with a singleshot battle timer pointed at the first callback in the list (always the next one due to
-- go off). The callback function sets this timer up if it's not already active
-----------------------------------------------------------------------------

function battle_manager:callback(new_callback, new_time_offset, new_entryname)
	return self.tm:callback(new_callback, new_time_offset, new_entryname);
end;


-- purge any callbacks that match the key name from the callback list. Return true if any were found, false otherwise
function battle_manager:remove_process_from_callback_list(key)
	return self.tm:remove_process(key);
end;


-- Repeat callback, same as callback but will repeatedly call itself over the given interval
function battle_manager:repeat_callback(new_callback, new_time_offset, new_entryname)
	return self.tm:repeat_callback(new_callback, new_time_offset, new_entryname);
end;


-- Debug command to print the callback list out at any time
function battle_manager:print_callback_list()
	return self.tm:print_callback_list();
end;








-----------------------------------------------------------------------------
-- Advisor queue
--
-- Allows the user to queue advisor messages so they don't clumsily collide
-- with each other.
-----------------------------------------------------------------------------

__BATTLE_MANAGER_ADVISOR_REOPEN_WAIT = 500;

function battle_manager:dont_close_queue_advice()
	self.should_close_queue_advice = false;
end;


function battle_manager:queue_advisor(new_advisor_string, new_duration, new_is_debug, new_callback, new_callback_offset)

	if self.advice_dont_play then
		return;
	end;
	
	if not is_string(new_advisor_string) then
		script_error("ERROR :: queue_advisor called with non-string parameter (" .. tostring(new_advisor_string) .. "), cannot queue this!");
		return false;
	end;
	
	-- if the advisor system was manually stopped in the last 500ms (usually this same tick), wait for a little bit to allow the system to clear
	if self.advisor_stopping then
		self:callback(function() self:queue_advisor(new_advisor_string, new_duration, new_is_debug, new_callback) end, __BATTLE_MANAGER_ADVISOR_REOPEN_WAIT);
		return false;
	end
	
	
	if not is_number(new_duration) then
		new_duration = 0;
	end;
	
	if not is_function(new_callback) then
		new_callback = nil;
	end;
	
	if not is_number(new_callback_offset) then
		new_callback_offset = 0;
	elseif new_callback_offset < 0 then
		script_error("WARNING: battle_manager:queue_advisor called but a negative callback offset [" .. tostring(new_callback_offset) .. "] was specified, setting to 0");
		new_callback_offset = 0;
	end;
	
	local new_is_debug = new_is_debug or false;

	local advisor_entry = {
		advisor_string = new_advisor_string, 
		duration = new_duration, 
		is_debug = new_is_debug,
		callback = new_callback,
		callback_offset = new_callback_offset
	};

	table.insert(self.advisor_list, advisor_entry);

	if not self.advice_is_playing then
		self:play_next_advice();
	end;
end;



__BATTLE_MANAGER_FORCE_BATTLE_SCRIPT_STRINGS = false;

-- plays the next queued advice
function battle_manager:play_next_advice()

	if self.advice_dont_play then
		return;
	end;

	-- the game reckons it's still playing some advice, so try again later
	if not self:advice_finished() then	
		self:remove_process("battle_manager_advisor_queue");
		self:callback(function() self:watch_advice_queue() end, 500, "battle_manager_advisor_queue");
		
		return false;
	end;
	
	-- if we have no more advice to play, stop
	if #self.advisor_list == 0 then
		if self.should_close_queue_advice then
			self:close_advisor();
		end;
		
		self.advice_is_playing = false;
		return false;
	end;
	
	self.advice_is_playing = true;
	
	local current_advice = self.advisor_list[1];
	
	-- play first bit of advice in the list
	if current_advice.is_debug then
		if __BATTLE_MANAGER_FORCE_BATTLE_SCRIPT_STRINGS then
			self:show_advisor_message("", current_advice.advisor_string);	-- deprecated
		else
			effect.advice(current_advice.advisor_string);
		end;
	else
		if __BATTLE_MANAGER_FORCE_BATTLE_SCRIPT_STRINGS then
			self:show_advisor_message(current_advice.advisor_string, "");	-- deprecated
		else
			effect.advance_scripted_advice_thread(current_advice.advisor_string, 1);
		end;
	end;
	
	self:remove_process("battle_manager_advisor_queue");
	
	-- prevent the advisor from closing or progressing until after the allotted duration is over
	-- note that if the player closes the advisor dialog this isn't picked up on 
	if current_advice.duration > 0 then
		self.advisor_force_playing = true;		
		self:callback(function() self.advisor_force_playing = false end, current_advice.duration, "battle_manager_advisor_queue");
	end;
	
	-- call callback if there is one
	if is_function(current_advice.callback) then
		if current_advice.callback_offset == 0 then
			current_advice.callback();
		else
			-- offset the call by the supplied offset if there is one
			self:callback(function() current_advice.callback() end, current_advice.callback_offset, "battle_manager_advisor_queue");
		end;
	end;
	
	-- remove first element in the table now that it's being played
	table.remove(self.advisor_list, 1);
	
	self:callback(function() self:watch_advice_queue() end, 500, "battle_manager_advisor_queue");
end;


function battle_manager:watch_advice_queue()
	-- if the current bit of advice has finished playing then wait a bit and try to play the next, else re-check in 500ms
	if self:advice_finished() and not self.advisor_force_playing then
		self:callback(function() self:play_next_advice() end, 2000, "battle_manager_advisor_queue");
	else
		self:callback(function() self:watch_advice_queue() end, 500, "battle_manager_advisor_queue");
	end;
end;


-- cancels any running or subsequent advice that may be queued
function battle_manager:stop_advisor_queue()
	self:close_advisor();
	self:remove_process("battle_manager_advisor_queue");
	self.advisor_queue = {};
	self.advice_is_playing = false;
	self.advisor_force_playing = false;
	
	-- take a note that the advisor is stopping, and delay and queueing for a bit if so - the game doesn't
	-- seem to like stopping and then immediately re-queueing
	self.advisor_stopping = true;
	self:callback(function() self.advisor_stopping = false end, __BATTLE_MANAGER_ADVISOR_REOPEN_WAIT);
end;



-- stops the advisor queue and prevents any more advice from being queued
function battle_manager:advice_cease()
	self:out("Ceasing all advice");
	self:stop_advisor_queue();
	self.advice_dont_play = true;
end;


-- allows advice to resume after advice_cease() called
function battle_manager:advice_resume()
	self.advice_dont_play = false;
end;



function battle_manager:stop_advice_on_battle_end(eh)
	eh:add_listener(
		"bm_stop_advice_on_battle_end",
		"PanelOpenedBattle",
		function(context) return context.string == "in_battle_results_popup" end,
		function() self:advice_cease() end,
		false
	);
end;












-----------------------------------------------------------------------------
-- Rout Manager
--
-- Watches the size of the enemy army relative to the player's army and
-- routs the remainder of the enemy army if it gets too small, to ward off
-- a scenario where the player is chasing down a tiny amount of enemy
-- troops. This scenario is reached when the player's army has 2.5x more
-- non-routing units and the number of enemy units active falls below a
-- supplied threshold. The rout manager also prevents enemy units that have
-- routed from rallying.
-----------------------------------------------------------------------------


-- start the rout manager
function battle_manager:start_rout_manager(new_threshold)
	if is_number(new_threshold) and new_threshold > 0 then
		self.rout_threshold = new_threshold;
	end;

	self:watch(function() self:check_rout_manager() end, 0, function() self:rout_threshold_reached() end, "Rout_Manager");
	
	-- prevent enemy units that have routed from rallying
	local enemy_armies = self:alliances():item(2):armies();

	for i = 1, enemy_armies:count() do
		local enemy_army = enemy_armies:item(i);
		local enemy_units = enemy_armies:item(i):units();
	
		for j = 1, enemy_units:count() do
			local enemy_unit = enemy_units:item(j);
			local enemy_uc = create_unitcontroller(enemy_army, enemy_unit);
			
			self:watch(
				function() 
					return is_routing_or_dead(enemy_unit) 
				end, 
				0, 
				function()
					enemy_uc:morale_behavior_rout()
				end,
				"Rout_Manager"
			);			
		end;
	end;
end;




-- rout manager performs its internal check
function battle_manager:check_rout_manager()
	local alliances = self:alliances();

	local non_routing_enemy_units = num_units_routing(alliances:item(2));
	local non_routing_allied_units = num_units_routing(alliances:item(1));
	
	if non_routing_enemy_units < self.rout_threshold and non_routing_allied_units > non_routing_enemy_units * 2.5 then
		return true;
	end;

	return false;
end;


-- the rout manager threshold has been reached, routed the remainder of the enemy
function battle_manager:rout_threshold_reached()
	self:out("Rout threshold reached !");
	
	self:stop_rout_manager();
	
	rout_all_units(self:alliance():item(2));
end;


-- stop the rout manager if necessary
function battle_manager:stop_rout_manager()
	self:remove_process("Rout_Manager");
end;













