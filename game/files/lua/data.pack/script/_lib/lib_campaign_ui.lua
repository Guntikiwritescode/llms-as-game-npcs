

-------------------------------------------------------
-------------------------------------------------------
--	STATE MANAGEMENT
-------------------------------------------------------
-------------------------------------------------------

-- some unpleasant script to work out whether we should enable/disable
-- the keyboard shortcuts 2, 3, 4 which have multiple meanings

bool_army_details_enabled = true;
bool_province_details_enabled = true;
bool_army_recruit_units_enabled = true;
bool_province_raise_forces_enabled = true;
bool_army_recruit_agent_enabled = true;
bool_province_hire_mercenaries_enabled = true;


bool_campaign_ui_initialised = false;

ui_override = {
	scripting = nil,
	name = "",
	current_state = true,
	is_allowed = false,
	lock_func = nil,
	unlock_func = nil
};


function ui_override:new(name, lock_func, unlock_func, is_allowed)
	if not is_string(name) then
		script_error("ERROR: trying to create ui_override but name [" .. tostring(k_func) .. "] is not a function");
		return;
	end;

	if not is_function(lock_func) then
		script_error(name .. " ERROR: trying to create ui_override but supplied lock function [" .. tostring(lock_func) .. "] is not a function");
		return;
	end;
	if not is_function(unlock_func) then
		script_error(name .. " ERROR: trying to create ui_override but supplied unlock function [" .. tostring(unlock_func) .. "] is not a function");
		return;
	end;
	
	if is_allowed ~= false then
		is_allowed = true;
	end
	
	local ui = {};

	setmetatable(ui, self);
	self.__index = self;
	self.__tostring = function() return TYPE_UI_OVERRIDE end;
	
	ui.name = name;
	ui.lock_func = lock_func;
	ui.unlock_func = unlock_func;
	ui.is_allowed = is_allowed;

	return ui;
end;


function ui_override:set_allowed(value, do_not_process)
	self.is_allowed = value;
	
	if value then
		output("\t++ Allowing UI override: " .. self.name);
		if bool_campaign_ui_initialised and not do_not_process then
			self:unlock(true);
		end;
	else
		output("\t++ Disallowing UI override: " .. self.name);
		if bool_campaign_ui_initialised and not do_not_process then
			self:lock();
		end;
	end;
end;


function ui_override:get_allowed()
	return self.is_allowed;
end;


function ui_override:lock(force)
	if not force then
		if self.current_state then
			return;
		end;
	end;
	
	self.current_state = true;
	
	output("\t++ Locking UI override: " .. self.name);
	
	self.lock_func();
end;


function ui_override:unlock(force)
	if not force then
		if not self.current_state or not self.is_allowed then
			return;
		end;
	end;
	
	self.current_state = false;
	
	output("\t++ Unlocking UI override: " .. self.name);
	
	self.unlock_func();
end;



ui_state = {
	-- list of all ui_overrides:
		-- toggle_movement_speed
		-- saving
		-- radar_rollout_buttons
		-- incentives
		-- stances
		-- province_details
		-- character_details
		-- raise_army
		-- recruit_units
		-- enlist_agent
		-- recruit_mercenaries
		-- faction_button
		-- missions
		-- finance
		-- technology
		-- diplomacy
		-- tactical_map
		-- enlist_navy
		-- events_rollout
		-- events_panel
		-- end_turn
		-- tax_exemption
		-- autoresolve
		-- maintain_siege
		-- prebattle_attack
		-- cancel_siege_weapons
		-- retreat
		-- dismantle_building
		-- disband_unit
		-- repair_building
		-- cancel_construction
		-- cancel_recruitment
		-- construction_site
		-- cost_display
		-- disable_dismiss_advice_end_turn
		-- campaign_values
		-- toggle_move_speed
	
	-------------------------------
	-- toggle_movement_speed
	-------------------------------
	toggle_movement_speed = ui_override:new(
		"toggle_movement_speed",
		function()
			scripting.game_interface:disable_shortcut("root", "toggle_movement_speed", true);
		end,
		function()
			scripting.game_interface:disable_shortcut("root", "toggle_movement_speed", false);
		end
	),

	-------------------------------
	-- saving
	-------------------------------
	saving = ui_override:new(
		"saving",
		function()
			scripting.game_interface:disable_saving_game(true);
		end,
		function()
			scripting.game_interface:disable_saving_game(false);
		end
	),
	
	-------------------------------
	-- radar_rollout_buttons
	-------------------------------
	radar_rollout_buttons = ui_override:new(
		"radar_rollout_buttons",
		function()
			UIComponent(scripting.m_root:Find("tab_units")):SetState("inactive");
			UIComponent(scripting.m_root:Find("tab_regions")):SetState("inactive");
			UIComponent(scripting.m_root:Find("tab_factions")):SetState("inactive");
			UIComponent(scripting.m_root:Find("tab_events")):SetState("inactive");
		end,
		function()
			UIComponent(scripting.m_root:Find("tab_units")):SetState("active");
			UIComponent(scripting.m_root:Find("tab_regions")):SetState("active");
			UIComponent(scripting.m_root:Find("tab_factions")):SetState("active");
			UIComponent(scripting.m_root:Find("tab_events")):SetState("active");
		end
	),
	
	-------------------------------
	-- incentives
	-------------------------------
	incentives = ui_override:new(
		"incentives",
		function()
			scripting.game_interface:override_ui("disable_incentives_stack", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_incentives_stack", false);
		end
	),
	
	-------------------------------
	-- stances
	-------------------------------
	stances = ui_override:new(
		"stances",
		function()
			scripting.game_interface:override_ui("disable_stances_stack", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_stances_stack", false);
		end
	),
	
	-------------------------------
	-- province_details
	-------------------------------
	province_details = ui_override:new(
		"province_details",
		function()
			bool_province_details_enabled = false;
			scripting.game_interface:disable_shortcut("layout", "show_details", true);
			UIComponent(UIComponent(scripting.m_root:Find("button_group_settlement")):Find("button_province_details")):SetState("inactive");
		end,
		function()
			bool_province_details_enabled = true;
			UIComponent(UIComponent(scripting.m_root:Find("button_group_settlement")):Find("button_province_details")):SetState("active");
			if bool_army_details_enabled then
				scripting.game_interface:disable_shortcut("layout", "show_details", false);
			end;
		end
	),
	
	-------------------------------
	-- character_details
	-------------------------------
	character_details = ui_override:new(
		"stances",
		function()
			bool_army_details_enabled = false;
			scripting.game_interface:disable_shortcut("layout", "show_details", true);
			UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_character_details")):SetState("inactive");
			scripting.game_interface:override_ui("disable_character_details_panel", true);
		end,
		function()
			bool_army_details_enabled = true;
			UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_character_details")):SetState("active");
			scripting.game_interface:override_ui("disable_character_details_panel", false);
			if bool_province_details_enabled then
				scripting.game_interface:disable_shortcut("layout", "show_details", false);
			end;
		end
	),

	-------------------------------
	-- raise_army
	-------------------------------
	raise_army = ui_override:new(
		"raise_army",
		function()
			bool_province_raise_forces_enabled = false;
			scripting.game_interface:disable_shortcut("layout", "show_recruitment_units", true);
			scripting.game_interface:override_ui("disable_enlist_general", true);
			UIComponent(UIComponent(scripting.m_root:Find("button_group_settlement")):Find("button_create_army")):SetState("inactive");
		end,
		function()
			bool_province_raise_forces_enabled = true;
			UIComponent(UIComponent(scripting.m_root:Find("button_group_settlement")):Find("button_create_army")):SetState("active");
			scripting.game_interface:override_ui("disable_enlist_general", false);
			if bool_army_recruit_units_enabled then
				scripting.game_interface:disable_shortcut("layout", "show_recruitment_units", false);
			end;
		end
	),
	
	-------------------------------
	-- recruit_units
	-------------------------------
	recruit_units = ui_override:new(
		"recruit_units",
		function()
			bool_army_recruit_units_enabled = false;
			scripting.game_interface:disable_shortcut("layout", "show_recruitment_units", true);
			UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_recruitment")):SetState("inactive");
			scripting.game_interface:override_ui("disable_recruit_units", true);
		end,
		function()
			bool_army_recruit_units_enabled = true;
			UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_recruitment")):SetState("active");
			scripting.game_interface:override_ui("disable_recruit_units", false);
			if bool_province_raise_forces_enabled then
				scripting.game_interface:disable_shortcut("layout", "show_recruitment_units", false);
			end;
		end
	),
	
	-------------------------------
	-- enlist_agent
	-------------------------------
	enlist_agent = ui_override:new(
		"enlist_agent",
		function()
			bool_army_recruit_agent_enabled = false;
			scripting.game_interface:disable_shortcut("layout", "show_recruitment_agents", true);
			UIComponent(UIComponent(scripting.m_root:Find("button_group_settlement")):Find("button_agents")):SetState("inactive");
			scripting.game_interface:override_ui("disable_enlist_agent", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_enlist_agent", false);
			UIComponent(UIComponent(scripting.m_root:Find("button_group_settlement")):Find("button_agents")):SetState("active");
			bool_army_recruit_agent_enabled = true;
			if bool_province_hire_mercenaries_enabled then
				scripting.game_interface:disable_shortcut("layout", "show_recruitment_agents", false);
			end;
		end
	),
	
	-------------------------------
	-- recruit_mercenaries
	-------------------------------
	recruit_mercenaries = ui_override:new(
		"recruit_mercenaries",
		function()
			bool_province_hire_mercenaries_enabled = false;
			scripting.game_interface:disable_shortcut("layout", "show_recruitment_agents", true);
			UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_mercenaries")):SetState("inactive");
			scripting.game_interface:override_ui("disable_recruit_mercenaries", true);
		end,
		function()
			UIComponent(UIComponent(scripting.m_root:Find("button_group_army")):Find("button_mercenaries")):SetState("active");
			scripting.game_interface:override_ui("disable_recruit_mercenaries", false);
			bool_province_hire_mercenaries_enabled = true;
			if bool_army_recruit_agent_enabled then
				scripting.game_interface:disable_shortcut("layout", "show_recruitment_agents", false);
			end;
		end
	),
	
	-------------------------------
	-- faction_button
	-------------------------------
	faction_button = ui_override:new(
		"faction_button",
		function()
			scripting.game_interface:override_ui("disable_clan_button", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_clan_button", false);
		end
	),
	
	-------------------------------
	-- missions
	-------------------------------
	missions = ui_override:new(
		"missions",
		function()
			scripting.game_interface:disable_shortcut("button_missions", "show_objectives", true);
			UIComponent(scripting.m_root:Find("button_missions")):SetState("inactive");
			scripting.game_interface:override_ui("disable_missions_button", true);
		end,
		function()
			scripting.game_interface:disable_shortcut("button_missions", "show_objectives", false);
			UIComponent(scripting.m_root:Find("button_missions")):SetState("active");
			scripting.game_interface:override_ui("disable_missions_button", false);
		end
	),
	
	-------------------------------
	-- finance
	-------------------------------
	finance = ui_override:new(
		"finance",
		function()
			scripting.game_interface:disable_shortcut("button_finance", "show_finance", true);
			UIComponent(scripting.m_root:Find("button_finance")):SetState("inactive");
			scripting.game_interface:override_ui("disable_finance_button", true);
		end,
		function()
			scripting.game_interface:disable_shortcut("button_finance", "show_finance", false)
			UIComponent(scripting.m_root:Find("button_finance")):SetState("active");
			scripting.game_interface:override_ui("disable_finance_button", false);
		end
	),
	
	-------------------------------
	-- technology
	-------------------------------
	technology = ui_override:new(
		"technology",
		function()
			scripting.game_interface:disable_shortcut("button_technology", "show_technologies", true)
			UIComponent(scripting.m_root:Find("button_technology")):SetState("inactive");
			scripting.game_interface:override_ui("disable_tech_button", true);
		end,
		function()
			scripting.game_interface:disable_shortcut("button_technology", "show_technologies", false)
			UIComponent(scripting.m_root:Find("button_technology")):SetState("active");
			scripting.game_interface:override_ui("disable_tech_button", false);
		end
	),
	
	-------------------------------
	-- diplomacy
	-------------------------------
	diplomacy = ui_override:new(
		"diplomacy",
		function()
			scripting.game_interface:disable_shortcut("button_diplomacy", "show_diplomacy", true);
			UIComponent(scripting.m_root:Find("button_diplomacy")):SetState("inactive");
			scripting.game_interface:override_ui("disable_diplomacy", true);
		end,
		function()
			scripting.game_interface:disable_shortcut("button_diplomacy", "show_diplomacy", false);
			UIComponent(scripting.m_root:Find("button_diplomacy")):SetState("active");
			scripting.game_interface:override_ui("disable_diplomacy", false);
		end
	),
	
	-------------------------------
	-- tactical_map
	-------------------------------
	tactical_map = ui_override:new(
		"tactical_map",
		function()
			scripting.game_interface:disable_shortcut("camera", "show_tactical_map", true);
			UIComponent(UIComponent(scripting.m_root:Find("radar_parent")):Find("button_tactical_map")):SetState("inactive");
			scripting.game_interface:override_ui("disable_campaign_tactical_map", true);
		end,
		function()
			scripting.game_interface:disable_shortcut("camera", "show_tactical_map", false);
			UIComponent(UIComponent(scripting.m_root:Find("radar_parent")):Find("button_tactical_map")):SetState("active");
			scripting.game_interface:override_ui("disable_campaign_tactical_map", false);
		end
	),
	
	-------------------------------
	-- enlist_navy
	-------------------------------
	enlist_navy = ui_override:new(
		"enlist_navy",
		function()
			scripting.game_interface:override_ui("disable_enlist_navy", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_enlist_navy", false);
		end
	),
	
	-------------------------------
	-- events_rollout
	-------------------------------
	events_rollout = ui_override:new(
		"events_rollout",
		function()
			scripting.game_interface:override_ui("disable_campaign_dropdowns", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_campaign_dropdowns", false);
		end
	),
	
	-------------------------------
	-- events_panel
	-------------------------------
	events_panel = ui_override:new(
		"events_panel",
		function()
			scripting.game_interface:override_ui("disable_event_panel_auto_open", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_event_panel_auto_open", false);
		end
	),
	
	-------------------------------
	-- end_turn
	-------------------------------
	end_turn = ui_override:new(
		"end_turn",
		function()
			scripting.game_interface:override_ui("disable_end_turn", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_end_turn", false);
		end
	),
	
	-------------------------------
	-- tax_exemption
	-------------------------------
	tax_exemption = ui_override:new(
		"tax_exemption",
		function()
			scripting.game_interface:override_ui("disable_tax_exempt", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_tax_exempt", false);
		end
	),
	
	-------------------------------
	-- autoresolve
	-------------------------------
	autoresolve = ui_override:new(
		"autoresolve",
		function()
			scripting.game_interface:override_ui("disable_autoresolve", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_autoresolve", false);
		end
	),
	
	-------------------------------
	-- maintain_siege
	-------------------------------
	maintain_siege = ui_override:new(
		"maintain_siege",
		function()
			scripting.game_interface:override_ui("disable_prebattle_starve_out", true);
			UIComponent(UIComponent(scripting.m_root:Find("button_set_siege")):Find("button_continue_siege")):SetState("inactive");
			UIComponent(UIComponent(scripting.m_root:Find("button_set_attack")):Find("button_maintain_blockade")):SetState("inactive");
		end,
		function()
			scripting.game_interface:override_ui("disable_prebattle_starve_out", false);
			UIComponent(UIComponent(scripting.m_root:Find("button_set_siege")):Find("button_continue_siege")):SetState("active");
			UIComponent(UIComponent(scripting.m_root:Find("button_set_attack")):Find("button_maintain_blockade")):SetState("active");
		end
	),
	
	-------------------------------
	-- prebattle_attack
	-------------------------------
	prebattle_attack = ui_override:new(
		"prebattle_attack",
		function()
			scripting.game_interface:override_ui("disable_prebattle_attack", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_prebattle_attack", false);
		end
	),
	
	-------------------------------
	-- cancel_siege_weapons
	-------------------------------
	cancel_siege_weapons = ui_override:new(
		"cancel_siege_weapons",
		function()
			-- scripting.game_interface:override_ui("disable_prebattle_attack", true);
		end,
		function()
			-- scripting.game_interface:override_ui("disable_prebattle_attack", false);
		end
	),
	
	-------------------------------
	-- retreat
	-------------------------------
	retreat = ui_override:new(
		"retreat",
		function()
			scripting.game_interface:override_ui("disable_retreat", true);
			UIComponent(UIComponent(scripting.m_root:Find("button_set_attack")):Find("button_retreat")):SetState("inactive");
			scripting.game_interface:override_ui("disable_break_siege", true);
			UIComponent(UIComponent(scripting.m_root:Find("button_set_siege")):Find("button_retreat")):SetState("inactive");
		end,
		function()
			scripting.game_interface:override_ui("disable_retreat", false);
			UIComponent(UIComponent(scripting.m_root:Find("button_set_attack")):Find("button_retreat")):SetState("active");
			scripting.game_interface:override_ui("disable_break_siege", false);
			UIComponent(UIComponent(scripting.m_root:Find("button_set_siege")):Find("button_retreat")):SetState("active");
		end
	),
	
	-------------------------------
	-- dismantle_building
	-------------------------------
	dismantle_building = ui_override:new(
		"dismantle_building",
		function()
			scripting.game_interface:override_ui("disable_dismantle_building", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_dismantle_building", false);
		end
	), 
	
	-------------------------------
	-- disband_unit
	-------------------------------
	disband_unit = ui_override:new(
		"disband_unit",
		function()
			scripting.game_interface:override_ui("disable_disband_unit", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_disband_unit", false);
		end
	), 
	
	-------------------------------
	-- repair_building
	-------------------------------
	repair_building = ui_override:new(
		"repair_building",
		function()
			scripting.game_interface:override_ui("disable_disband_unit", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_disband_unit", false);
		end
	),
	
	-------------------------------
	-- cancel_construction
	-------------------------------
	cancel_construction = ui_override:new(
		"cancel_construction",
		function()
			scripting.game_interface:override_ui("disable_cancel_construction", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_cancel_construction", false);
		end
	),
	
	-------------------------------
	-- cancel_recruitment
	-------------------------------
	cancel_recruitment = ui_override:new(
		"cancel_recruitment",
		function()
			scripting.game_interface:override_ui("disable_cancel_construction", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_cancel_construction", false);
		end
	),
	
	-------------------------------
	-- construction_site
	-------------------------------
	construction_site = ui_override:new(
		"construction_site",
		function()
			scripting.game_interface:override_ui("disable_construction_site", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_construction_site", false);
		end
	),
	
	-------------------------------
	-- cost_display
	-------------------------------
	cost_display = ui_override:new(
		"cost_display",
		function()
			scripting.game_interface:override_ui("disable_cost_display", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_cost_display", false);
		end
	),
	
	-------------------------------
	-- disable_dismiss_advice_end_turn
	-------------------------------
	disable_dismiss_advice_end_turn = ui_override:new(
		"disable_dismiss_advice_end_turn",
		function()
			scripting.game_interface:override_ui("disable_dismiss_advice_end_turn", true);
		end,
		function()
			scripting.game_interface:override_ui("disable_dismiss_advice_end_turn", false);
		end
	),
	
	-------------------------------
	-- campaign_values
	-------------------------------
	campaign_values = ui_override:new(
		"campaign_values",
		function()
			UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("treasury")):SetVisible(false);
			UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("income")):SetVisible(false);
			UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("food")):SetVisible(false);
			UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("end_turn_date")):SetVisible(false);
		end,
		function()
			UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("treasury")):SetVisible(true);
			UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("income")):SetVisible(true);
			UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("food")):SetVisible(true);
			UIComponent(UIComponent(scripting.m_root:Find("radar_bottom")):Find("end_turn_date")):SetVisible(true);
		end
	),
	
	-------------------------------
	-- toggle_move_speed
	-------------------------------
	toggle_move_speed = ui_override:new(
		"toggle_move_speed",
		function()
			scripting.game_interface:disable_shortcut("root", "toggle_move_speed", true);
		end,
		function()
			scripting.game_interface:disable_shortcut("root", "toggle_move_speed", false);
		end
	)
};



function lock_campaign_ui()
	for k, v in pairs(ui_state) do
		v:lock();
	end;
end;


function unlock_campaign_ui()
	for k, v in pairs(ui_state) do
		v:unlock();
	end;
end;


function set_all_campaign_ui()
	for k, v in pairs(ui_state) do
		if v:get_allowed() then
			v:unlock(true);
		else
			v:lock(true);
		end;
	end;
end;


-- to be called on shutdown
function release_campaign_ui()
	for k, v in pairs(ui_state) do
		v:set_allowed();
	end;
end;


function save_campaign_ui_state(context)
	for k, v in pairs(ui_state) do
		scripting.game_interface:save_named_value(v.name, v:get_allowed(), context);
	end;
end;


function load_campaign_ui_state(context)
	output("load_campaign_ui_state() called");
	for k, v in pairs(ui_state) do
		local value = scripting.game_interface:load_named_value(v.name, true, context)
		v:set_allowed(value);
	end;
end;




function init_campaign_ui_state(eh)
	add_savegame_callback(eh, function(context) save_campaign_ui_state(context) end);
	add_loadgame_callback(eh, function(context) load_campaign_ui_state(context) end);
	add_campaign_cleanup_action(function() release_campaign_ui() end);
	
	-- listen for ui being created
	eh:add_listener(
		"init_campaign_ui_state_ui_created",
		"UICreated",
		true,
		function(context) campaign_ui_initialised(context) end,
		false
	);
end;



function campaign_ui_initialised(context)
	bool_campaign_ui_initialised = true;
	set_all_campaign_ui();
end;







-------------------------------------------------------
-------------------------------------------------------
--	CAMPAIGN SELECTION LISTENER
-------------------------------------------------------
-------------------------------------------------------

__campaign_panels_open = {};
__campaign_character_selected = "";
__campaign_settlement_selected = "";




function start_campaign_selection_listener(eh)
	
	-- panel opened
	eh:add_listener(
		"campaign_selection_listener",
		"PanelOpenedCampaign",
		true,
		function(context)
			local panel = context.string;
			
			output("Panel opened " .. panel);
			
			if not is_panel_open(panel) then
				table.insert(__campaign_panels_open, panel);
			end;
		end,
		true
	);
	
	-- panel closed
	eh:add_listener(
		"campaign_selection_listener",
		"PanelClosedCampaign",
		true,
		function(context)
			local panel = context.string;
			
			output("Panel closed " .. panel);
			
			local panel_entry = is_panel_open(panel);
			if panel_entry then
				table.remove(__campaign_panels_open, panel_entry);
			end;
		end,
		true
	);
	
	
	-- character selected
	eh:add_listener(
		"campaign_selection_listener",
		"CharacterSelected",
		true,
		function(context)
			local char = context:character();
		
			output("Character selected, forename " .. tostring(char:get_forename()) .. ", surname " .. tostring(char:get_surname()) .. ", faction " .. tostring(char:faction():name()));
			
			__campaign_character_selected = char_to_str_name(char);
			__campaign_settlement_selected = "";
		end,
		true
	);
	
	
	-- character deselected (only fired when no other character is selected)
	eh:add_listener(
		"campaign_selection_listener",
		"CharacterDeselected",
		true,
		function(context)
			__campaign_character_selected = "";
		end,
		true
	);
	
	
	-- settlement selected
	eh:add_listener(
		"campaign_selection_listener",
		"SettlementSelected",
		true,
		function(context) 
			local settlement = context:garrison_residence():region():name();
			
			output("Settlement selected " .. settlement);
			
			__campaign_settlement_selected = settlement;
			__campaign_character_selected = "";
		end,
		true
	);
	
	-- settlement deselected (only fired when no other settlement is selected)
	eh:add_listener(
		"campaign_selection_listener",
		"SettlementDeselected",
		true,
		function(context) 
			__campaign_settlement_selected = "";
		end,
		true
	);
end;




function is_panel_open(panel)
	for i = 1, #__campaign_panels_open do
		if __campaign_panels_open[i] == panel then
			return i;
		end;
	end;
	
	return false;
end;


-- char parameter, or scripting, faction name, forename, surname
function is_char_selected(param1, faction_name, forename, surname)

	-- param a presumed to be a char
	if not is_string(faction_name) then
		return __campaign_character_selected == char_to_str_name(param1);
	end;
	
	local scripting = param1;
	local char = get_character_from_faction_name(scripting, faction_name, forename, surname);
	
	if not char then
		return false;
	end;
		
	return __campaign_character_selected == char_to_str_name(char);
end;


function is_settlement_selected(settlement)
	return __campaign_settlement_selected == settlement;
end;




function char_to_str_name(char)
	return char:get_forename() .. "," .. char:get_surname() .. "," .. char:faction():name();
end;



-------------------------------------------------------
-------------------------------------------------------
--	PROLOGUE CAMPAIGN SETTLEMENT HIGHLIGHTER
-------------------------------------------------------
-------------------------------------------------------

-- not very nice

__prologue_campaign_settlement = {
	["pro_latium_latium"] = { x = 45.92, y = 185.10 },						-- Rome
	["pro_latium_volsci"] = { x = 59.54, y = 173.31 },						-- Velitrae
	["pro_campania_campania"] = { x = 90.26, y = 154.97 },					-- Capua
	["pro_campania_cilento"] = { x = 108.18, y = 140.46 },					-- Salernum
	["pro_magna_grecia_lucania"] = { x = 132.94, y = 118.49 },				-- Buxentum
	["pro_magna_grecia_calabria"] = { x = 176.32, y = 133.40 },				-- Tarentum
	["pro_magna_grecia_italia"] = { x = 169.67, y = 82.88 },				-- Croton
	["pro_samnium_apulia"] = { x = 123.48, y = 170.62 },					-- Lucera
	["pro_samnium_irpinia"] = { x = 128.05, y = 149.88 },					-- Malventum
	["pro_samnium_pentria"] = { x = 98.86, y = 170.4 },						-- Bovianum
	["pro_samnium_umbria"] = { x = 93.47, y = 200.56 }						-- Aternum
};



function highlight_settlement(scripting, settlement)
	unhighlight_settlement(scripting, settlement)

	for k, v in pairs(__prologue_campaign_settlement) do
		if k == settlement then
			scripting.game_interface:add_marker(settlement .. "_marker", "tutorial_marker", v.x, v.y, 2);
			return true;
		end;
	end;
	
	return false;
end;


function unhighlight_settlement(scripting, settlement)
	scripting.game_interface:remove_marker(settlement .. "_marker");
end;



function highlight_character(scripting, faction, forename, surname)
	local marker_name = tostring(faction) .. "_" .. tostring(forename) .. "_" .. tostring(surname) .. "_marker";
	
	output("highlight_character called, marker_name is " .. tostring(marker_name));
	
	local char = get_character_from_faction_name(scripting, faction, forename, surname);
	
	if char then
		output("\tadding highlight");
		scripting.game_interface:remove_marker(marker_name);
		scripting.game_interface:add_marker(marker_name, "tutorial_marker", char:display_position_x(), char:display_position_y(), 2);
	end;
end;


function unhighlight_character(scripting, faction, forename, surname)
	local marker_name = tostring(faction) .. "_" .. tostring(forename) .. "_" .. tostring(surname) .. "_marker";
	output("unhighlight_character called, marker_name is " .. tostring(marker_name));
	scripting.game_interface:remove_marker(marker_name);
end;










-------------------------------------------------------
-------------------------------------------------------
--	PREVENTING SETTLEMENT SELECTION
-------------------------------------------------------
-------------------------------------------------------


settlement_selection_whitelist = {};

function add_settlement_selection_whitelist(settlement)
	if not is_string(settlement) then
		script_error("ERROR: add_settlement_selection_whitelist() called but argument " .. i .. " [" .. tostring(settlement) .. "] is not a string");
		return false;
	end;
	
	-- check we don't already have it
	for i = 1, #settlement_selection_whitelist do
		if settlement_selection_whitelist[i] == settlement then
			return;
		end;
	end;
	
	output("Adding settlement to selection whitelist : " .. settlement);
	
	table.insert(settlement_selection_whitelist, settlement);
end;


function remove_settlement_selection_whitelist(settlement)
	if not is_string(settlement) then
		script_error("ERROR: remove_settlement_selection_whitelist() called but supplied settlement [" .. tostring(settlement) .. "] is not a string");
		return false;
	end;
	
	for i = 1, #settlement_selection_whitelist do
		if settlement_selection_whitelist[i] == settlement then
			output("Removing settlement selection whitelist :: " .. settlement);
			table.remove(settlement_selection_whitelist, i);
			return;
		end;
	end;
end;


function clear_settlement_selection_whitelist()
	output("Clearing settlement selection whitelist");
	
	settlement_selection_whitelist = {};
end;


function enable_settlement_selection_whitelist(eh)
	disable_settlement_selection_whitelist(eh);
	
	output("Enabling settlement selection whitelist");
	
	eh:add_listener(
		"settlement_selected_whitelist",
		"SettlementSelected",
		true,
		function(context)		
			local settlement_selected = context:garrison_residence():region():name();
			
			for i = 1, #settlement_selection_whitelist do
				if settlement_selection_whitelist[i] == settlement_selected then
					return;
				end;
			end;
			
			CampaignUI.ClearSelection();
		end,
		true
	);
end;


function disable_settlement_selection_whitelist(eh, no_output)
	if not no_output then
		output("Disabling settlement selection whitelist");
	end;

	eh:remove_listener("settlement_selected_whitelist");
end;




-------------------------------------------------------
-------------------------------------------------------
--	PREVENTING CHARACTER SELECTION
-------------------------------------------------------
-------------------------------------------------------

character_selection_whitelist = {};

-- check parameters for add or remove functions
function validate_character_selection_whitelist(forename, surname, faction)
	if not is_string(forename) then
		script_error("ERROR: modify_character_selection_whitelist() called, but supplied forename [" .. tostring(forename) .. "] is not a string");
		return false;
	end;

	if not is_string(surname) then
		script_error("ERROR: modify_character_selection_whitelist() called, but supplied surname [" .. tostring(surname) .. "] is not a string");
		return false;
	end;
	
	if not is_string(faction) then
		script_error("ERROR: modify_character_selection_whitelist() called, but supplied faction [" .. tostring(faction) .. "] is not a string");
		return false;
	end;
	
	return true;
end;


function find_character_selection_whitelist(forename, surname, faction)
	for i = 1, #character_selection_whitelist do
		local current_char = character_selection_whitelist[i];
		if current_char.forename == forename and current_char.surname == surname and current_char.faction == faction then
			return i;
		end;
	end;
	
	return false;
end;


function add_character_selection_whitelist(forename, surname, faction)
	-- check parameters
	if not validate_character_selection_whitelist(forename, surname, faction) then
		return false;
	end;
	
	-- return if this character already exists in our list
	if find_character_selection_whitelist(forename, surname, faction) then
		return false;
	end;
	
	local new_entry = {
		forename = forename,
		surname = surname,
		faction = faction
	};
	
	output("Adding character to selection whitelist :: Forename : " .. forename .. ", Surname : " .. surname .. ", Faction : " .. faction);
	
	table.insert(character_selection_whitelist, new_entry);
end;


function remove_character_selection_whitelist(forename, surname, faction)
	-- check parameters
	if not validate_character_selection_whitelist(forename, surname, faction) then
		return false;
	end;
	
	local entry_to_remove = find_character_selection_whitelist(forename, surname, faction);
	
	if not entry_to_remove then
		return;
	end;
	
	output("Removing character from selection whitelist :: Forename : " .. forename .. ", Surname : " .. surname .. ", Faction : " .. faction);
	
	table.remove(character_selection_whitelist, entry_to_remove);
end;


function clear_character_selection_whitelist()
	output("Clearing character selection whitelist");
	character_selection_whitelist = {};
end;


function enable_character_selection_whitelist(eh)
	disable_character_selection_whitelist(eh, true);
	
	output("Enabling character selection whitelist");
	
	eh:add_listener(
		"character_selected_whitelist",
		"CharacterSelected",
		true,
		function(context)		
			local character_selected = context:character();
			
			if not find_character_selection_whitelist(character_selected:get_forename(), character_selected:get_surname(), character_selected:faction():name()) then
				CampaignUI.ClearSelection();
			end;
		end,
		true
	);
end;


function disable_character_selection_whitelist(eh, no_output)
	if not no_output then
		output("Disabling character selection whitelist");
	end;

	eh:remove_listener("character_selected_whitelist");
end;








