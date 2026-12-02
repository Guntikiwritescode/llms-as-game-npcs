



-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	PRE-BATTLE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------





generic_battle_script = "campaigns/prologue_03/P3_battle.lua";
naval_battle_script = "campaigns/prologue_03/P3_naval.lua";
buxentum_battle_script = "campaigns/prologue_03/P3_buxentum.lua";
bovianum_battle_script = "campaigns/prologue_03/P3_bovianum.lua";

set_malventum = {
	name = "malventum",
	region = "pro_samnium_irpinia",
	x = 128.3,
	y = 149.5,
	must_be_beach_landing = false,
	loading_screen = "prologue_33",
	script = generic_battle_script
};

set_buxentum_naval = {
	name = "buxentum_naval",
	region = "pro_magna_grecia_lucania",
	x = 132.5,
	y = 118.3,
	must_be_beach_landing = true,
	loading_screen = "prologue_39",
	script = buxentum_battle_script
};

set_lucera = {
	name = "lucera",
	region = "pro_samnium_apulia",
	x = 123.5,
	y = 170.3,
	must_be_beach_landing = false,
	loading_screen = "prologue_45",
	script = generic_battle_script
};

set_aternum = {
	name = "aternum",
	region = "pro_samnium_umbria",
	x = 92.8,
	y = 200.2,
	must_be_beach_landing = false,
	loading_screen = "prologue_50",
	script = generic_battle_script
};

set_bovianum = {
	name = "bovianum",
	region = "pro_samnium_pentria",
	x = 98.8,
	y = 170.7,
	must_be_beach_landing = false,
	loading_screen = "prologue_51",
	script = bovianum_battle_script
};

settlement_records = {
	set_malventum,
	set_buxentum_naval,
	set_lucera,
	set_aternum,
	set_bovianum
};


BOOL_Settlement_Records_Initialised = false;

function Init_Settlement_Records()
	if BOOL_Settlement_Records_Initialised then
		return;
	end;
	
	BOOL_Settlement_Records_Initialised = true;
	
	output("Initialising settlement records");

	if not BOOL_Malventum_Visited then
		table.insert(settlement_records, set_malventum);
	end;
	
	if not BOOL_Buxentum_Visited then
		table.insert(settlement_records, set_buxentum);
	end;
	
	if not BOOL_Lucera_Visited then
		table.insert(settlement_records, set_lucera);
	end;
	
	if not BOOL_Aternum_Visited then
		table.insert(settlement_records, set_aternum);
	end;
	
	scripting.game_interface:remove_custom_battlefield("malventum");
	scripting.game_interface:remove_custom_battlefield("buxentum_naval");
	scripting.game_interface:remove_custom_battlefield("lucera");
	scripting.game_interface:remove_custom_battlefield("aternum");
	scripting.game_interface:remove_custom_battlefield("bovianum");
	
	table.insert(settlement_records, set_bovianum);
end;


function Update_Settlement_Record(set_record, index)
	-- remove the loading screen
	set_record.loading_screen = "";

	if set_record.name == "malventum" then
		BOOL_Malventum_Visited = true;
	elseif set_record.name == "buxentum_naval" then
		BOOL_Buxentum_Visited = true;
	elseif set_record.name == "lucera" then
		BOOL_Lucera_Visited = true;
	elseif set_record.name == "aternum" then
		BOOL_Aternum_Visited = true;
	end;	
end;



eh:add_listener(
	"pending_battle_listener",
	"PendingBattle", 
	true,
	function(context) Pending_Battle(context) end,
	true
);

Player_Is_Fighting_Rebels = false;

function Pending_Battle(context)
	Init_Settlement_Records();
		
	local pb = context:pending_battle();
		
	if not pb:has_attacker() then
		output("Pending battle event has happened, but there is no attacking character (should this ever happen?)");
		return;
	end;
	
	if not pb:has_defender() then
		output("Pending battle event has happened, but there is no attacking defender (should this ever happen?)");
		return;
	end;
		
	local attacker = pb:attacker();
	local defender = pb:defender();
		
	output("Pending battle event has happened");
	inc_tab();
	output("attacker is faction " .. attacker:faction():name() .. ", forename " .. attacker:get_forename() .. ", surname " .. attacker:get_surname());
	output("defender is faction " .. defender:faction():name() .. ", forename " .. defender:get_forename() .. ", surname " .. defender:get_surname());
	
	if attacker:faction():name() ~= "pro_rome" and defender:faction():name() ~= "pro_rome" then
		output("Not a fight involving Rome");
		
		-- if this is a battle at Bovianum, make sure the not-Samnites lose
		if pb:has_contested_garrison() and pb:contested_garrison():region():name() == "pro_samnium_pentria" then
			output("\tThis fight is at Bovianum, allowing the Samnites to win the battle");
			scripting.game_interface:win_next_autoresolve_battle("pro_rome");		
		end;
		
		dec_tab();
		return;
	end;
	
	if not attacker:has_region() and not defender:has_region() then
		output("Adding generic naval battle script, neither attacker or defender seem to have a valid region");
		add_custom_battlefield("generic", 0, 0, 5000, "", naval_battle_script);
	else
		output("Adding generic land battle script");
		add_custom_battlefield("generic", 0, 0, 5000, "", generic_battle_script);
	end;
		
	local is_settlement_battle = pb:has_contested_garrison() and not (pb:battle_type() == "settlement_relief");
	
	local is_bovianum = false;
	
	inc_tab();
	if is_settlement_battle then
	
		-- this is a settlement battle
		local garrison = pb:contested_garrison();
		local region_name = garrison:region():name();
		
		output("this is a settlement battle at " .. region_name);
	
		-- see if we have a settlement record for it
		for i = 1, #settlement_records do
			local current_rec = settlement_records[i];
			if current_rec.region == region_name then
				output("found a settlement record for this settlement " .. current_rec.name);
				
				local can_use_settlement = false;
				
				-- we have a settlement record, work out if we should use it				
				if current_rec.must_be_beach_landing then
					-- needs to be a beach landing, check if it is
					-- (( probably need a better check here ))
					if attacker:is_blockading() then
						output("\twe need to be blockading and we are");
						can_use_settlement = true;
					else
						output("\twe need to be blockading and we aren't. Not using this record");
						can_use_settlement = false;
					end;
				else
					-- doesn't need to be a beach landing, we're okay
					can_use_settlement = true;
				end
					
				-- use the settlement record if we should
				if can_use_settlement then
					scripting.game_interface:remove_custom_battlefield("generic");
					scripting.game_interface:remove_custom_battlefield(current_rec.name);
					add_custom_battlefield(current_rec.name, current_rec.x, current_rec.y, 10, current_rec.loading_screen, current_rec.script);
													
					if current_rec.name == "bovianum" then
						is_bovianum = true;
					end;
										
					-- remove the loading screen from the settlement record now that we're going to use it
					Update_Settlement_Record(current_rec, i);
					break;
				end;
			end;
		end;
	end;
	
	local Actual_Turn = scripting.game_interface:model():turn_number();
	
	
	-- special stuff for Bovianum
	if is_bovianum then
		output("This is an attack on Bovianum, Bovianum_Attack_Turn is " .. tostring(Bovianum_Attack_Turn) .. " and Actual_Turn is " .. tostring(Actual_Turn));
	
		-- an attack on Bovianum is pending -
		if BOOL_Should_Attack_Bovianum then
			if Bovianum_Attack_Turn == Actual_Turn and BOOL_Is_Players_Turn then
				-- we are still on the same turn as our first attack
				-- disable attack and autoresolve			
				ui_state.autoresolve:set_allowed(false);
				-- ui_state.prebattle_attack:set_allowed(false);
				
				-- if the retreat button is clicked, reset everything
				eh:add_listener(
					"bovianum_action",
					"ComponentLClickUp",
					function(context) return context.string == "button_retreat" end,
					function()
						eh:remove_listener("bovianum_action");
						Bovianum_Attack_Turn = 0;
						BOOL_Should_Attack_Bovianum = false;
						ui_state.autoresolve:set_allowed(true);
					end,
					false
				);
				
				-- if the attack button is clicked, reset the turn counters
				eh:add_listener(
					"bovianum_action",
					"ComponentLClickUp",
					function(context) return context.string == "button_attack" end,
					function()
						Bovianum_Attack_Turn = 0;
						BOOL_Should_Attack_Bovianum = false;					
						eh:remove_listener("bovianum_action");
					end,
					false
				);
				
				-- if the attack or continue siege button is clicked, cancel the above listener
				eh:add_listener(
					"bovianum_action",
					"ComponentLClickUp",
					function(context) return context.string == "button_continue_siege" end,
					function()
						eh:remove_listener("bovianum_action");
					end,
					false
				);
				
			elseif Bovianum_Attack_Turn + 3 == Actual_Turn then
				-- we are three turns after the attack on Bovianum was initiated, force the attack to happen now
				Launch_Into_Bovianum_Attack(false);
			elseif Bovianum_Attack_Turn < Actual_Turn or (Bovianum_Attack_Turn == Actual_Turn and not BOOL_Is_Players_Turn) then
				-- we are less than three turns after the attack on Bovianum was initiated (or during end-turn), force the attack (but allow maintain siege)
				Launch_Into_Bovianum_Attack(true);
			else
				script_error("Bovianum_Attack_Turn is " .. tostring(Bovianum_Attack_Turn) .. " and Actual_Turn is " .. tostring(Actual_Turn) .. ", how'd this happen?");
				-- disable attack and autoresolve			
				ui_state.autoresolve:set_allowed(false);
				ui_state.prebattle_attack:set_allowed(false);
				ui_state.retreat:set_allowed(false);
				
				-- attempted failsafe
				Bovianum_Attack_Turn = Actual_Turn;
			end;
		else
			-- we are launching our first attack on Bovianum
			Start_Bovianum_Siege_Equipment_Advice();
		end;	

	elseif BOOL_Autoresolve_Advice_Delivered then
		-- allow all the stuff that might have been disabled by Bovianum
		ui_state.autoresolve:set_allowed(true);
		ui_state.prebattle_attack:set_allowed(true);
		ui_state.retreat:set_allowed(true);
		ui_state.maintain_siege:set_allowed(true);
	end;
	
	dec_tab();
	dec_tab();
		
	-- rebels check
	if (attacker:faction():name() == "pro_rome" and defender:faction():name() == "rebels") or
		(attacker:faction():name() == "rebels" and defender:faction():name() == "pro_rome") then
		
		output("Player is fighting rebels");
		Player_Is_Fighting_Rebels = true;		
	end;
end;

BOOL_Launching_Bovianum_Attack = false;






-------------------------------------------------------
-------------------------------------------------------
--	BOVIANUM SIEGE
-------------------------------------------------------
-------------------------------------------------------



Possible_Siege_Equipment = {
	"battering_ram_heavy",
	"battering_ram_light",
	"battering_ram_medium",
	"gallery_heavy",
	"gallery_light",
	"gallery_medium",
	"sambuca",
	"siege_ladder_15m",
	"siege_ladder_8m",
	"siege_tower_15m_heavy",
	"siege_tower_15m_light",
	"siege_tower_15m_medium",
	"siege_tower_8m_heavy",
	"siege_tower_8m_light",
	"siege_tower_8m_medium",
	"tortoise"
};


Count_Bovianum_Siege_Equipment_Constructed = 0;
Max_Bovianum_Siege_Equipment_Slots = 1;

function Start_Bovianum_Siege_Equipment_Advice()
	output("Start_Bovianum_Siege_Equipment_Advice() called");
	
	-- Engineers to the fore! We need siege equipment to breach those walls! See to it, on the double!
	show_advice("Rom.Pro.Camp2.SI.112", true);
	-- infotext
	add_infotext(2, "Rom.Pro.Camp2.Info.450", "Rom.Pro.Camp2.Info.451", "Rom.Pro.Camp2.Info.452");
	
	-- objective
	set_objective("Rom.Pro.Camp2.Objective_11");
	
	-- prevent the player from cancelling siege weapons during this section
	ui_state.cancel_siege_weapons:set_allowed(false);
	
	-- prevent autoresolving or exiting from this screen
	ui_state.saving:set_allowed(false);
	ui_state.autoresolve:set_allowed(false);
	ui_state.prebattle_attack:set_allowed(false);
	-- ui_state.retreat:set_allowed(false);
	ui_state.maintain_siege:set_allowed(false);
		
	-- highlight all the siege equipment buttons when the panel appears
	eh:add_listener(
		"bovianum_siege_equipment_pre_battle_panel",
		"PanelOpenedCampaign",
		function(context) return context.string == "popup_pre_battle" end,
		function() Highlight_Siege_Equipment_Buttons(true) end,
		false
	);
	
	Count_Bovianum_Siege_Equipment_Constructed = 0;
	
	-- listen for siege equipment being constructed
	eh:add_listener(
		"bovianum_siege_equipment",
		"ComponentLClickUp",
		function(context)
			for i = 1, #Possible_Siege_Equipment do
				if context.string == Possible_Siege_Equipment[i] then
					return true;
				end;
			end;
			return false;
		end,
		function()
			Count_Bovianum_Siege_Equipment_Constructed = Count_Bovianum_Siege_Equipment_Constructed + 1;
			if Count_Bovianum_Siege_Equipment_Constructed >= Max_Bovianum_Siege_Equipment_Slots then
				eh:remove_listener("bovianum_siege_equipment");
				eh:remove_listener("bovianum_retreat");
				Player_Starts_Construction_Siege_Equipment_Advice();
			end;
		end,
		true
	);
	
	-- listen for retreat button
	eh:add_listener(
		"bovianum_retreat",
		"ComponentLClickUp",
		function(context) return context.string == "button_retreat" end,
		function() 
			Highlight_Siege_Equipment_Buttons(false);
			remove_objective("Rom.Pro.Camp2.Objective_11");
			dismiss_advice();
			Count_Bovianum_Siege_Equipment_Constructed = 0;
			eh:remove_listener("bovianum_siege_equipment");
			ui_state.saving:set_allowed(true);
			ui_state.autoresolve:set_allowed(true);
			ui_state.prebattle_attack:set_allowed(true);
			ui_state.maintain_siege:set_allowed(true);
			ui_state.cancel_siege_weapons:set_allowed(true);
		end,
		false
	);
end;


function Player_Starts_Construction_Siege_Equipment_Advice()
	output("Player_Starts_Construction_Siege_Equipment_Advice() called");
	
	-- objective
	complete_objective("Rom.Pro.Camp2.Objective_11");

	-- allow continue siege
	ui_state.maintain_siege:set_allowed(true);
	
	-- unhighlight siege equipment
	Highlight_Siege_Equipment_Buttons(false);
	
	-- set that we are in the process of attacking Bovianum
	BOOL_Should_Attack_Bovianum = true;
		
	-- record what turn this is
	Bovianum_Attack_Turn = scripting.game_interface:model():turn_number();
	
	-- highlight maintain siege button
	scripting.HighlightComponent("button_continue_siege", true, false, "button_set_siege");
	
	-- listen for continue siege button
	eh:add_listener(
		"bovianum_action",
		"ComponentLClickUp",
		function(context) return context.string == "button_continue_siege" end,
		function() 
			eh:remove_listener("bovianum_action");
			Player_Maintains_Siege_Siege_Equipment_Advice() end,
		false
	);
	
	-- listen for retreat button
	eh:add_listener(
		"bovianum_action",
		"ComponentLClickUp",
		function(context) return context.string == "button_retreat" end,
		function() 
			remove_objective("Rom.Pro.Camp2.Objective_11");
			dismiss_advice();
			Count_Bovianum_Siege_Equipment_Constructed = 0;
			Bovianum_Attack_Turn = 0;
			BOOL_Should_Attack_Bovianum = false;
			scripting.HighlightComponent("button_continue_siege", false, false, "button_set_siege");
			eh:remove_listener("bovianum_action");
			ui_state.saving:set_allowed(true);
			ui_state.autoresolve:set_allowed(true);
			ui_state.prebattle_attack:set_allowed(true);
			ui_state.maintain_siege:set_allowed(true);
			ui_state.cancel_siege_weapons:set_allowed(true);
		end,
		false
	);
end;


function Player_Maintains_Siege_Siege_Equipment_Advice()
	output("Player_Maintains_Siege_Siege_Equipment_Advice() called");
	
	-- unhighlight maintain siege button
	scripting.HighlightComponent("button_continue_siege", false, false, "button_set_siege");
	
	-- remove objective
	remove_objective("Rom.Pro.Camp2.Objective_11");
	
	-- allow autoresovling/other battle options
	ui_state.autoresolve:set_allowed(true);
	ui_state.prebattle_attack:set_allowed(true);
	ui_state.retreat:set_allowed(true);
	ui_state.saving:set_allowed(true);
	ui_state.cancel_siege_weapons:set_allowed(true);
end;






function Highlight_Siege_Equipment_Buttons(value)
	local uic = UIComponent(scripting.m_root:Find("siege_information_panel"));
	if not uic then
		output("Highlight_Siege_Equipment_Buttons() did not find siege_information_panel");
		return;
	end;

	for i = 1, #Possible_Siege_Equipment do	
		if uic:Find(Possible_Siege_Equipment[i]) then
			scripting.HighlightComponent(Possible_Siege_Equipment[i], value, true, "siege_information_panel");		
		end;
	end;
end;







function Launch_Into_Bovianum_Attack(can_maintain_siege)
	output("Launch_Into_Bovianum_Attack() called");
	
	can_maintain_siege = can_maintain_siege or false;
	
	-- Ready yourselves, my soldiers, for we go to meet the enemy once more! The first man over the walls will lead the Triumph in Rome! To battle!
	add_callback(function() show_advice("Rom.Pro.Camp2.SI.113") end, 1);
	
	-- stop player autoresolving this attack
	ui_state.autoresolve:set_allowed(false);
	ui_state.prebattle_attack:set_allowed(true);
	ui_state.retreat:set_allowed(true);
	ui_state.maintain_siege:set_allowed(can_maintain_siege);
	
	-- highlight attack button
	scripting.HighlightComponent("button_attack", true, false);
		
	-- if the player clicks retreat, reset the Bovianum attack counters
	eh:add_listener(
		"bovianum_action",
		"ComponentLClickUp",
		function(context) return context.string == "button_retreat" end,
		function()
			dismiss_advice();
			Bovianum_Attack_Turn = 0;
			BOOL_Should_Attack_Bovianum = false;
			scripting.HighlightComponent("button_attack", false, false);
			add_callback(function() next_modal_section() end, 1);
		end,
		false
	);
	
	-- if the attack button is clicked, reset the turn counters (for in case the player loses)
	eh:add_listener(
		"bovianum_action",
		"ComponentLClickUp",
		function(context) return context.string == "button_attack" end,
		function()
			Bovianum_Attack_Turn = 0;
			BOOL_Should_Attack_Bovianum = false;					
			eh:remove_listener("bovianum_action");
		end,
		false
	);
	
	-- dismiss advice if maintain siege is clicked
	eh:add_listener(
		"bovianum_action",
		"ComponentLClickUp",
		function(context) return context.string == "button_continue_siege" end,
		function()
			dismiss_advice();
			eh:remove_listener("bovianum_action");
		end,
		false
	);
end;




function add_custom_battlefield(name, x, y, r, loading_screen, script_override)
	output("add_custom_battlefield() called:");
	output("\tname:\t" .. name);
	output("\tx:\t" .. x);
	output("\ty:\t" .. y);
	output("\tr:\t" .. r);
	output("\tloading screen:\t" .. loading_screen);
	output("\tscript:\t" .. script_override);
	
	scripting.game_interface:add_custom_battlefield(
		name,												-- string identifier
		x, 													-- x co-ord
		y, 													-- y co-ord
		r,													-- radius around position
		false,												-- will campaign be dumped
		loading_screen,										-- loading override
		script_override,									-- script override
		"",													-- entire battle override
		0													-- human alliance when battle override
	);
end;













-------------------------------------------------------
-------------------------------------------------------
--	BOVIANUM ATTACK
-------------------------------------------------------
-------------------------------------------------------

function Distance_To_Bovianum(char)
	return ((char:display_position_x() - set_bovianum.x) ^ 2 + (char:display_position_y() - set_bovianum.y) ^ 2) ^ 0.5;
end

function Find_Players_Army_Sieging_Bovianum()
	local faction = get_faction(scripting, "pro_rome");
	
	if not faction then
		script_error("Find_Players_Army_Sieging_Bovianum() didn't get a faction, pourquoi?");
		return false;
	end;
	
	for i = 0, faction:character_list():num_items() - 1 do
		local char = faction:character_list():item_at(i);
		
		if char:character_type("general") and char:has_region() and char:region():name() == "pro_samnium_pentria" and char:is_besieging() then
			return char;
		end;
	end;
	
	return false;
end;


function Find_Army_Defending_Bovianum()
	local faction = get_faction(scripting, "pro_samnites");
	
	if not faction then
		script_error("Find_Army_Defending_Bovianum() didn't get a faction, pourquoi?");
		return false;
	end;
	
	output("Going through Samnite characters:");
	for i = 0, faction:character_list():num_items() - 1 do
		local char = faction:character_list():item_at(i);
				
		if char:has_region() and char:region():name() == "pro_samnium_pentria" and char:has_garrison_residence() then
			return char;
		end;
	end;
	
	script_error("ERROR: Find_Army_Defending_Bovianum() didn't find any army!");
	return false;
end;




function Prepare_To_Start_Attack_On_Bovianum()
	output("Prepare_To_Start_Attack_On_Bovianum() called");
	
	insert_modal_section(function() Start_Attack_On_Bovianum() end);
end;


function Start_Attack_On_Bovianum()
	output("Start_Attack_On_Bovianum() called");
	
	-- find the player's army closest to Bovianum
	local roman_army = Find_Players_Army_Sieging_Bovianum();
	
	if not roman_army then
		script_error("ERROR: Start_Attack_On_Bovianum() didn't get an army to attack with!");
		return false;
	end;
	
	local roman_army_str = char_to_str(roman_army);
	
	local samnite_army = Find_Army_Defending_Bovianum();
	
	if not samnite_army then
		script_error("ERROR: Find_Army_Defending_Bovianum() didn't get an army to attack with!");
		return false;
	end;
	
	local samnite_army_str = char_to_str(samnite_army);
	
	-- output("Sending army " .. roman_army_str .. " to attack army " .. samnite_army_str);
	-- scripting.game_interface:attack(roman_army_str, samnite_army_str, true);
	
	add_character_selection_whitelist(roman_army:get_forename(), roman_army:get_surname(), "pro_rome");
	
	add_callback(function() Start_Final_Pan_To_Bovianum() end, 1);
end;


function Start_Final_Pan_To_Bovianum()
	-- steal control
	scripting.game_interface:steal_user_input(true);

	-- move camera
	local x, y, z, h = CampaignUI.GetCameraPosition();
	scroll_camera_with_direction(2.5, {x, y, z, h}, {100.47, 168.48, 0.94, 0});
	
	-- Bovianum is there for the taking! Let us attack!
	show_advice("Rom.Pro.Camp2.SI.114");
	
	-- ojective
	set_objective("Rom.Pro.Camp2.Objective_12");
	
	add_callback(function() scripting.game_interface:steal_user_input(false) end, 3);
end;


