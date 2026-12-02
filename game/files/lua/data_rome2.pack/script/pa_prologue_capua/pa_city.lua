
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CITY ATTACK SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------





POS_Siege_Position_Dump = v(830, 800);

function Clean_Up_Skipped_Siege_Position_Attack()
	for i = 1, #Samnite_Siege_Position_Sunits do
		local current_sunit = Samnite_Siege_Position_Sunits[i];
		current_sunit.uc:teleport_to_location(POS_Siege_Position_Dump, 0, current_sunit.start_width);
		Disappear_Units(current_sunit);
	end;
	
	for i = 1, #Samnite_Siege_Position_Engines do
		local current_sunit = Samnite_Siege_Position_Engines[i];
		current_sunit.uc:morale_behavior_rout();
	end;
end;




function Init_City_Attack()
	Clean_Up_Skipped_Village_Attack();
	Clean_Up_Skipped_Siege_Position_Attack();
	
	-- Remove Samnite village attackers
	Remove_Village_Samnites();
	
	-- teleport Samnite army into position near bridges
	Teleport_Samnite_Army_City_Attack_Position();
	
	-- teleport Roman army into similar
	bm:callback(function() Teleport_Roman_Army_City_Attack_Position() end, 200);
		
	-- rout Roman units that are supposed to be routing
	SUnit_Rom_T_02.uc:morale_behavior_rout();
	SUnit_Rom_T_16.uc:morale_behavior_rout();
	SUnit_Rom_T_05.uc:morale_behavior_rout();
	
	-- kick off all battle movements
	Battle_Moves_Into_Town();
	
	Setup_Cutscene_Pre_City_Attack();
end;


function Setup_Cutscene_Pre_City_Attack()
	Teleport_Rom_Army_City_Attack_Pre_Start();
		
	Play_Cutscene_City_Attack();
end;


function Start_City_Attack()
	Set_Max_Casualties(Player_Sunits, 0.5, true);
	
	Show_Advisor_Dismiss_Button(true);
	
	-- set fatigue down
	for i = 1, #Player_Sunits do
		local current_sunit = Player_Sunits[i];
		current_sunit.uc:change_fatigue_amount(0.2);
		current_sunit.unit:set_current_ammo_unary(1);
		current_sunit.uc:release_control();
	end;
	
	-- hide control tabs (prevent player from accessing siege equipment)
	UIComponent(UIComponent(bm:ui_component("battle_orders")):Find("cf_land")):SetVisible(false);
	UIComponent(UIComponent(bm:ui_component("battle_orders")):Find("cf_buildings")):SetVisible(false);
	
	-- objectives
	objectives:InterfaceFunction("remove_objective", "Rom.Pro.Capua.Objective_06");
	objectives:InterfaceFunction("set_objective", "Rom.Pro.Capua.Objective_07");
	
	-- leave out for preview
	-- bm:callback(function() Issue_Map_Advice() end, 10000);
	
	-- watch for player's army approaching ford
	bm:watch(function() return Area_Ford_Approach:standing_is_in_area(Player_Sunits) end, 10000, function() Play_Cutscene_Ford() end, "Ford_Approach_Watch");
	
	-- watch for player's army crossing ford
	bm:watch(function() return Area_River_Crossed:standing_is_in_area(Player_Sunits) end, 0, function() Player_Crosses_River() end);
	
	-- warning #1 that the player should act
	bm:callback(
		function() 
			bm:stop_advisor_queue();
			-- The Consul and his men will be overpowered, we must come to their aid!
			bm:queue_advisor("Rom.Pro.Capua.AD.203", 6000);
		end, 
		210000, 
		"City_Attack_Watch"
	);
	
	
	-- warning #2 that the player should act
	bm:callback(
		function() 
			bm:stop_advisor_queue();
			-- Silanus! Capua needs our urgent assistance! Will you not act?
			bm:queue_advisor("Rom.Pro.Capua.AD.204", 6000);
		end, 
		300000, 
		"City_Attack_Watch"
	);
	
	-- player has not acted, force battle defeat
	bm:callback(
		function() 
			bm:stop_advisor_queue();
			-- Commander, grave news! The Consul has fallen and the town is being overrun! Let us make a retreat while we have our lives!
			bm:queue_advisor("Rom.Pro.Capua.AD.205", 12000);
			
			objectives:InterfaceFunction("fail_objective", "Rom.Pro.Capua.Objective_07");
			
			bm:callback(function() Lose_Battle() end, 12000);
		end, 
		420000, 
		"City_Attack_Watch"
	);
end;


function Teleport_Samnite_Army_City_Attack_Position()
	for i = 1, #Samnite_City_Sunits do
		local current_sunit = Samnite_City_Sunits[i];
		
		local wp = current_sunit.WP_City_Attack_Start;
		
		-- no custom waypoint was set for this teleport, so use the last river advance position
		if not wp then
			wp = current_sunit.River_Advance_Waypoints[#current_sunit.River_Advance_Waypoints];
		end;
		
		current_sunit.uc:teleport_to_location(wp.pos, wp.orient, wp.width);
	end;
end;


function Teleport_Roman_Army_City_Attack_Position()
	for i = 1, #Roman_City_Sunits do
		local current_sunit = Roman_City_Sunits[i];
		
		if current_sunit.WP_Defence_Bridge_01 then
			local wp = current_sunit.WP_Defence_Bridge_01;
			current_sunit.uc:teleport_to_location(wp.pos, wp.orient, wp.width);
		end;
	end;
end;



function Issue_Map_Advice()
	bm:out("Issue_Map_Advice() advice");
	
	bm:stop_advisor_queue();
	-- We can keep track of the Samnite advance with the help of our maps.
	bm:queue_advisor("Rom.Pro.Capua.AD.200", 20000);
end;


BOOL_Ford_Infotext_Added = false;

function Add_Ford_Infotext()
	if BOOL_Ford_Infotext_Added then
		return;
	end;
	
	BOOL_Ford_Infotext_Added = true;
	
	add_infotext("Rom.Pro.Capua.Info.217", "Rom.Pro.Capua.Info.218", "Rom.Pro.Capua.Info.200");
end;




function Cutscene_Ford_Finished()
	-- infotext
	Add_Ford_Infotext();
	
	Show_Advisor_Dismiss_Button(true);
	
	-- hide control tabs (prevent player from accessing siege equipment)
	UIComponent(UIComponent(bm:ui_component("battle_orders")):Find("cf_land")):SetVisible(false);
	UIComponent(UIComponent(bm:ui_component("battle_orders")):Find("cf_buildings")):SetVisible(false);
	
	-- player comes under attack as they cross the ford
	bm:callback(function() SAI_Sam_City_02:move_to_position_of_sunit(SUnit_Rom_01) end, 20000);
	
	-- more enemy start pouring into the settlement
	SAI_Sam_City_03:patrol({POS_N_Victory_Point, POS_NW_Victory_Point, POS_M_Victory_Point, POS_N_Victory_Point}, All_Roman_City_SUnits);
	-- bm:callback(function() SAI_Sam_City_03:patrol({POS_N_Victory_Point, POS_NW_Victory_Point, POS_M_Victory_Point, POS_N_Victory_Point}, All_Roman_City_SUnits) end, 15000);
end;


function Player_Crosses_River()
	bm:out("Player_Crosses_River() called");
	
	bm:remove_process("Ford_Approach_Watch");
	
	bm:stop_advisor_queue();
	-- The Samnites push towards the city centre. If they capture the city, all will be lost!
	bm:queue_advisor("Rom.Pro.Capua.AD.201", 30000);
	
	-- victory point infotext
	add_infotext(2, "Rom.Pro.Capua.Info.201", "Rom.Pro.Capua.Info.202", "Rom.Pro.Capua.Info.203", "Rom.Pro.Capua.Info.204", "Rom.Pro.Capua.Info.205");
	
	SAI_Sam_City_05:patrol({POS_M_Victory_Point, POS_NW_Victory_Point, POS_N_Victory_Point}, All_Roman_City_SUnits);
	-- bm:callback(function() SAI_Sam_City_05:patrol({POS_M_Victory_Point, POS_NW_Victory_Point, POS_N_Victory_Point}, All_Roman_City_SUnits) end, 30000);

	bm:watch(function() return distance_between_forces(Player_Sunits, Samnite_City_Sunits, true) < 100 end, 0, function() Player_Approaches_Samnites_In_City() end);
end;



function Player_Approaches_Samnites_In_City()
	bm:out("Player_Approaches_Samnites_In_City() called");
	
	bm:remove_process("City_Attack_Watch");
	
	-- Attack, men, your consul watches over you!
	bm:stop_advisor_queue();
	bm:queue_advisor("Rom.Pro.Capua.SI.202", 30000);
	
	-- weapon types infotext
	add_infotext(2, "Rom.Pro.Capua.Info.214", "Rom.Pro.Capua.Info.206", "Rom.Pro.Capua.Info.215", "Rom.Pro.Capua.Info.216", "Rom.Pro.Capua.Info.207");
	
	bm:callback(function() Issue_Defences_Advice() end, 45000, "City_Attack_Phase");
	
	Update_City_Attack_Info(true);
	bm:repeat_callback(function() Update_City_Attack_Info() end, 500, "Update_City_Atack_Info");
	
	Start_To_Rout_Damaged_Samnites_Near_Player();
end;



BOOL_Routing_Damaged_Samnites_Near_Player = false;

-- rout enemies damaged below a certain threshold if they are close to the player's units
function Start_To_Rout_Damaged_Samnites_Near_Player()
	if BOOL_Routing_Damaged_Samnites_Near_Player then
		return;
	end;
	BOOL_Routing_Damaged_Samnites_Near_Player = true;
	Rout_Damaged_Samnites_Near_Player();
end;


function Rout_Damaged_Samnites_Near_Player()
	for i = 1, #Samnite_City_Sunits do
		local sunit = Samnite_City_Sunits[i];
		
		if unit_proportion_alive(sunit.unit) < 0.55 and standing_is_close_to_position(All_Roman_City_SUnits, sunit.unit:position(), 50) then
			sunit.uc:morale_behavior_rout();
		end;
	end;
	
	bm:callback(function() Rout_Damaged_Samnites_Near_Player() end, 5000, "Rout_Damaged_Samnites_Near_Player");
end;




Cached_City_Allied_Units_Routing = -1;
Cached_City_Samnite_Units_Routing = -1;
Total_City_Allied_Units = #Roman_City_Sunits;
Total_City_Samnite_Units = #Samnite_City_Sunits;


function Update_City_Romans_Objective(force_update)
	local current_city_allied_units_routing = num_units_routing(Roman_City_Sunits);
		
	if force_update or current_city_allied_units_routing ~= Cached_City_Allied_Units_Routing then
		bm:out("Updating Allied unit count to " .. current_city_allied_units_routing .. " / " .. Total_City_Allied_Units);
		
		objectives:InterfaceFunction("set_info_objective", "Rom.Pro.Capua.Objective_09", Total_City_Allied_Units - current_city_allied_units_routing, Total_City_Allied_Units);
		
		Cached_City_Allied_Units_Routing = current_city_allied_units_routing;
	end;
end;


function Update_City_Samnites_Objective(force_update)
	local current_city_samnite_units_routing = num_units_routing(Samnite_City_Sunits);
	
	if force_update or current_city_samnite_units_routing ~= Cached_City_Samnite_Units_Routing then
		bm:out("Updating Samnite unit count to " .. current_city_samnite_units_routing .. " / " .. Total_City_Samnite_Units);
		
		objectives:InterfaceFunction("set_info_objective", "Rom.Pro.Capua.Objective_10", Total_City_Samnite_Units - current_city_samnite_units_routing, Total_City_Samnite_Units);
		
		Cached_City_Samnite_Units_Routing = current_city_samnite_units_routing;
	end;
end;


function Update_City_Attack_Info(force_update)
	Update_City_Romans_Objective(force_update);
	Update_City_Samnites_Objective(force_update);
end



function Issue_Defences_Advice()
	bm:out("Issue_Defences_Advice() advice");
	
	infotext:InterfaceFunction("clear_all_info_text");
	
	Set_Max_Casualties(Player_Sunits, 0.4, true);
	
	-- The Samnites press further into Capua, they threaten the city centre!
	bm:stop_advisor_queue();
	bm:queue_advisor("Rom.Pro.Capua.AD.202", 7000);
		
	bm:callback(function() cam:fade(true, 0.5) end, 7500, "City_Attack_Phase");
	bm:callback(function() Play_Cutscene_Wall_Art() end, 8000, "City_Attack_Phase");
end;


function Cutscene_Wall_Art_Finished()	
	objectives:InterfaceFunction("set_objective", "Rom.Pro.Capua.Objective_11");
	
	Show_Advisor_Dismiss_Button(true);
	
	-- show control tabs
	UIComponent(UIComponent(bm:ui_component("battle_orders")):Find("cf_land")):SetVisible(true);
	UIComponent(UIComponent(bm:ui_component("battle_orders")):Find("cf_buildings")):SetVisible(true);
	
	-- infotext
	add_infotext("Rom.Pro.Capua.Info.208", "Rom.Pro.Capua.Info.209", "Rom.Pro.Capua.Info.210", "Rom.Pro.Capua.Info.211", "Rom.Pro.Capua.Info.212");
	
	-- start testing for reinforcements after 30s
	bm:callback(function() Start_Reinforcements_Watch() end, 30000, "City_Attack_Phase")
end;


function Start_Reinforcements_Watch()
	bm:out("Start_Reinforcements_Watch() called");
	
	Set_Max_Casualties(Player_Sunits, 0.3, true);
		
	bm:watch(
		function()
			return Cached_City_Allied_Units_Routing + Cached_City_Samnite_Units_Routing >= 21
		end,
		0,
		function()
			Prepare_For_Reinforcements()
		end,
		"City_Attack_Phase"
	);
end;


function Prepare_For_Reinforcements()
	bm:out("Prepare_For_Reinforcements() called");
	
	-- Our allies begin to crumble, hope is fading
	bm:stop_advisor_queue();
	bm:queue_advisor("Rom.Pro.Capua.AD.206", 6000);
	
	-- Silanus retort
	bm:callback(function() bm:queue_advisor("Rom.Pro.Capua.SI.204", 6000) end, 7000, "City_Attack_Phase");

	bm:callback(function() cam:fade(true, 1) end, 18500);
	
	bm:callback(function() Summon_Reinforcements() end, 19500);
end;



function Summon_Reinforcements()
	bm:out("Summon_Reinforcements() called");
	
	-- for objective
	Total_City_Allied_Units = Total_City_Allied_Units + #Roman_Reinforcement_Sunits;
	
	-- show reinforcements
	Show_Units(UC_Rom_04_All);
	Show_Units(UC_Rom_05_All);

	-- teleport them into place and start them moving
	for i = 1, #Roman_Reinforcement_Sunits do
		local current_sunit = Roman_Reinforcement_Sunits[i];
		
		current_sunit.uc:teleport_to_location(current_sunit.Pos_Reinforcement_Start, current_sunit.Orient_Reinforcement_Start, current_sunit.Width_Reinforcement_Start);
		
		current_sunit.uc:goto_location_angle_width(current_sunit.Pos_Reinforcement_Walkon, current_sunit.Orient_Reinforcement_Walkon, current_sunit.Width_Reinforcement_Walkon);
	end;
	
	bm:callback(function() Play_Cutscene_Reinforcements_Appear() end, 1000);
end;


BOOL_Reinforcements_Charging_Towards_Town = false;

function Charge_Reinforcements_Towards_Town()
	if BOOL_Reinforcements_Charging_Towards_Town then
		return;
	end;
	
	BOOL_Reinforcements_Charging_Towards_Town = true;
	
	Update_City_Attack_Info(true);

	for i = 1, #Roman_Reinforcement_Sunits do
		local current_sunit = Roman_Reinforcement_Sunits[i];
		
		current_sunit.uc:morale_behavior_fearless();
		unit_max_casualties(current_sunit, 0.5);
		
		current_sunit.PM_Charge_Town = patrol_manager:new(current_sunit.name .. "_Charge", current_sunit, Alliance_Sam:armies(), 200);
		current_sunit.PM_Charge_Town:set_intercept_time(60000);
		current_sunit.PM_Charge_Town:set_completion_callback(
			function() 
				bm:repeat_callback(
					function() 
						current_sunit.uc:attack_unit(get_closest_standing_unit(Army_Sam_03, current_sunit.unit:position())) 
					end
				);
			end
		);
		current_sunit.PM_Charge_Town:add_waypoint(current_sunit.Pos_Charge, true);
		current_sunit.PM_Charge_Town:add_waypoint(POS_NE_Gate, true);
		
		current_sunit.PM_Charge_Town:start();
	end;
end



function Reinforcements_Have_Appeared()
	bm:out("Reinforcements_Have_Appeared() called");
	
	Show_Advisor_Dismiss_Button(true);
	
	-- get the Roman defenders to come out and attack a bit more
	AI_Roman_Town_Defence_N_Victory_Point:defend_position(v(-140, -400), 150);
	
	-- suicide Laenas
	SUnit_Rom_T_01.uc:attack_unit(get_closest_unit(Samnite_City_Sunits, SUnit_Rom_T_01.unit:position(), true), true, true);	
	
	-- victory watch
	bm:watch(function() return num_units_routing(Samnite_City_Sunits) >= #Samnite_City_Sunits - 3 end, 0, function() Prepare_For_Player_Wins_Battle() end)
end;


function Prepare_For_Player_Wins_Battle()
	bm:out("Prepare_For_Player_Wins_Battle() called");
	
	bm:change_victory_countdown_limit(-1);

	UC_Rom_01_All:morale_behavior_fearless();
	UC_Rom_01_All:release_control();
		
	-- The Samnites make their retreat! The day is ours!
	bm:stop_advisor_queue();
	bm:queue_advisor("Rom.Pro.Capua.SI.206", 12000);
	
	--objectives
	objectives:InterfaceFunction("complete_objective", "Rom.Pro.Capua.Objective_07");
	objectives:InterfaceFunction("complete_objective", "Rom.Pro.Capua.Objective_11");
	
	bm:callback(
		function()
			bm:stop_advisor_queue();
			bm:queue_advisor("Rom.Pro.Capua.AD.208", 8000);
		end,
		13000
	);
	
	bm:callback(function() Player_Wins_Battle() end, 23000);
end;


function Player_Wins_Battle()
	bm:out("Player_Wins_Battle() called");
	UC_Sam_M_All:morale_behavior_rout();
	bm:change_victory_countdown_limit(0);
end;









