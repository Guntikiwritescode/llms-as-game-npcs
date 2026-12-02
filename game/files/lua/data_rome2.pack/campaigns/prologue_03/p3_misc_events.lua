

-- List of regions and their positions

region_positions = {
	{name = "pro_campania_campania", x = 90, y = 155},
	{name = "pro_campania_cilento", x = 108.5, y = 139},
	{name = "pro_latium_latium", x = 45, y = 186},
	{name = "pro_latium_volsci", x = 60, y = 174},
	{name = "pro_magna_grecia_calabria", x = 176, y = 133.5},
	{name = "pro_magna_grecia_italia", x = 170.5, y = 83},
	{name = "pro_magna_grecia_lucania", x = 133, y = 118},
	{name = "pro_samnium_apulia", x = 122.5, y = 169.5},
	{name = "pro_samnium_irpinia", x = 127, y = 149.5},
	{name = "pro_samnium_pentria", x = 98.5, y = 170.5},
	{name = "pro_samnium_umbria", x = 94, y = 200}
};




-------------------------------------------------------
-------------------------------------------------------
--	CAMPAIGN END
-------------------------------------------------------
-------------------------------------------------------

Campaign_End_Advice_Showing = 0;

Final_Turn = 20;

function Check_Campaign_End_Advice()

	if BOOL_UI_Locked then
		return;
	end;
	
	if Current_Turn + 1 == Final_Turn then
		Show_Campaign_End_Advice(1);
	elseif Current_Turn + 2 == Final_Turn then
		Show_Campaign_End_Advice(2);
	elseif Current_Turn + 3 == Final_Turn then
		Show_Campaign_End_Advice(3);
	elseif Current_Turn + 5 == Final_Turn then
		Show_Campaign_End_Advice(5);
	elseif Current_Turn + 10 == Final_Turn then
		Show_Campaign_End_Advice(10);
	elseif Current_Turn + 15 == Final_Turn then
		Show_Campaign_End_Advice(15);
	elseif Current_Turn + 20 == Final_Turn then
		Show_Campaign_End_Advice(20);
	end;
end;


function Show_Campaign_End_Advice(count)
	Campaign_End_Advice_Showing = count;
	local obj = "Rom.Pro.Camp2.Objective_Turns_" .. tostring(count);
	
	output("Show_Campaign_End_Advice() called, showing objective " .. obj);
	
	set_objective(obj);
	
	add_callback(function() Remove_Campaign_End_Advice() end, 5, "Campaign_End_Advice");
end;


function Remove_Campaign_End_Advice()
	remove_callback("Campaign_End_Advice");

	if Campaign_End_Advice_Showing > 0 then
		local obj = "Rom.Pro.Camp2.Objective_Turns_" .. tostring(Campaign_End_Advice_Showing);
		
		output("Remove_Campaign_End_Advice() called, removing objective " .. obj);
	
		remove_objective(obj);
		Campaign_End_Advice_Showing = 0;
	end;
end;


function Prepare_To_End_Campaign_On_Timeout()
	insert_modal_section(function() End_Campaign_On_Timeout() end);
end;


function End_Campaign_On_Timeout()
	output("End_Campaign_On_Timeout() called");

	add_callback(
		function() 
			show_advice(
				"Rom.Pro.Camp2.AD.500",
				false,
				false,
				7,
				function()
					Deliver_Final_Campaign_Timeout_Advice()
				end,
				1
			) 
		end, 
		1
	);
end;


function Deliver_Final_Campaign_Timeout_Advice()
	output("Deliver_Final_Campaign_Timeout_Advice() called");
	
	show_advice(
		"Rom.Pro.Camp2.SI.500",
		false,
		false,
		12,
		function()
			scripting.m_root:InterfaceFunction("QuitForScript");
		end,
		1
	);
end;




-------------------------------------------------------
-------------------------------------------------------
--	RECRUITMENT ADVICE
-------------------------------------------------------
-------------------------------------------------------


function Listen_For_Player_Recruitment()
	if BOOL_Recruitment_Advice_Delivered then
		return;
	end;

	output("Listen_For_Player_Recruitment() called");
	
	eh:add_listener(
		"Player_Recruitment",
		"RecruitmentItemIssuedByPlayer", 
		true,
		function(context) Player_Has_Recruited_Unit() end, 
		false
	);
end;


function Player_Has_Recruited_Unit()
	output("Player_Has_Recruited_Unit() called");
	
	add_modal_section(function() Issue_Recruitment_Advice() end, nil, false);
end;


function Issue_Recruitment_Advice()
	output("Issue_Recruitment_Advice() called");
	
	-- It is of obvious benefit to build forces rapidly in times of war. Our barracks are large enough to train multiple units at once.
	show_advice("Rom.Pro.Camp2.AD.134", true, false);

	add_infotext(2, "Rom.Pro.Camp2.Info.400", "Rom.Pro.Camp2.Info.401", "Rom.Pro.Camp2.Info.402", "Rom.Pro.Camp2.Info.403");
	
	BOOL_Recruitment_Advice_Delivered = true;
	
	next_modal_section();
end;










-------------------------------------------------------
-------------------------------------------------------
--	FACTION FAME
-------------------------------------------------------
-------------------------------------------------------


function Listen_For_Faction_Fame_Level_Up()
	if BOOL_Faction_Fame_Level_Up_Occurred then
		return;
	end;

	eh:add_listener(
		"faction_fame_level_up",
		"FactionFameLevelUp",
		function(context) return context:faction():name() == "pro_rome" end,
		function() Rome_Fame_Has_Levelled_Up() end,
		false
	);
end;


-- BOOL_Faction_Fame_Level_Up_Advice_Given = false;


function Rome_Fame_Has_Levelled_Up()
	output("Rome_Fame_Has_Levelled_Up() called");
	
	BOOL_Faction_Fame_Level_Up_Occurred = true;
	
	if BOOL_Is_Players_Turn then
		Prepare_To_Deliver_Fame_Up_Advice();
	end;
end;



function Prepare_To_Deliver_Fame_Up_Advice()
	output("Prepare_To_Deliver_Fame_Up_Advice() called");
	
	add_modal_section(function() Deliver_Fame_Up_Advice() end);
end;


BOOL_Fame_Up_Advice_Dismissed = false;
BOOL_Fame_Up_Faction_Panel_Dismissed = false;

function Deliver_Fame_Up_Advice()	
	if BOOL_Faction_Fame_Level_Up_Advice_Given then
		next_modal_section();
		return;
	end;
	
	output("Deliver_Fame_Up_Advice() called");
	
	BOOL_Faction_Fame_Level_Up_Advice_Given = true;
	
	-- Rome's influence and power grow, Silanus. Word of our deeds spreads amongst people far from our shores.
	show_advice("Rom.Pro.Camp2.AD.136");
	add_infotext(2, "Rom.Pro.Camp2.Info.420", "Rom.Pro.Camp2.Info.421", "Rom.Pro.Camp2.Info.422", "Rom.Pro.Camp2.Info.423");
	set_objective("Rom.Pro.Camp2.Objective_09");
	
	-- allow faction button
	--[[
	BOOL_Allow_Faction_Button = true;
	scripting.game_interface:override_ui("disable_clan_button", false);
	UIComponent(UIComponent(scripting.m_root:Find("hud_center")):Find("button_clan")):SetState("active");
	]]
	
	ui_state.faction_button:set_allowed(true);

	-- highlight faction button
	scripting.HighlightComponent("button_clan", true, false, "hud_center");
	
	-- listen for faction button click
	eh:add_listener(
		"fame_up_advice_faction_panel_opened",
		"PanelOpenedCampaign",
		function(context) return context.string == "clan" end,
		function(context) Faction_Panel_Opened_Fame_Up_Advice() end,
		false
	);
end;


function Faction_Panel_Opened_Fame_Up_Advice()
	output("Faction_Panel_Opened_Fame_Up_Advice() called");
	
	-- complete objective
	complete_objective("Rom.Pro.Camp2.Objective_09");
	
	-- unhighlight faction button
	scripting.HighlightComponent("button_clan", false, false, "hud_center");
	
	add_infotext("Rom.Pro.Camp2.Info.424");
	
	modify_advice(true, true);
	progress_on_advice_dismissed(
		function()
			-- unhighlight faction button
			scripting.HighlightComponent("button_clan", false, false, "hud_center");
			eh:remove_listener("fame_up_advice_faction_panel_opened");
			BOOL_Fame_Up_Advice_Dismissed = true;
			Attempt_To_Deliver_Edicts_Advice();
			
			-- highlight the Faction panel close button if the panel is still on screen
			if not BOOL_Fame_Up_Faction_Panel_Dismissed then
				scripting.HighlightComponent("button_ok", true, false, "clan");
			end;
		end, 
		1.5
	);	
	
	eh:add_listener(
		"fame_up_advice_close_faction_panel",
		"ComponentLClickUp",
		function(context) return context.string == "button_ok" end,
		function()
			BOOL_Fame_Up_Faction_Panel_Dismissed = true;
			scripting.HighlightComponent("button_ok", false, false, "clan");
			cancel_progress_on_advice_dismissed();
			Attempt_To_Deliver_Edicts_Advice();
		end,
		false
	);
end;


function Faction_Panel_Closed_Fame_Up_Advice()
	output("Faction_Panel_Closed_Fame_Up_Advice() called");
end;









function Attempt_To_Deliver_Edicts_Advice()
	if BOOL_Fame_Up_Advice_Dismissed and BOOL_Fame_Up_Faction_Panel_Dismissed then
		Deliver_Edicts_Advice();
	end;
end;




function Deliver_Edicts_Advice()
	output("Deliver_Edicts_Advice() called");
	
	remove_objective("Rom.Pro.Camp2.Objective_09");
	add_callback(function() set_objective("Rom.Pro.Camp2.Objective_10") end, 1);
	
	camera_pan_to_location(scripting, 45, 185, 2, false);
		
	-- Roman power grows not just abroad, but in controlled territory as well. Edicts can be issued in major cities to promote the war effort at home.
	show_advice("Rom.Pro.Camp2.AD.137", true);
	add_infotext(2, "Rom.Pro.Camp2.Info.430", "Rom.Pro.Camp2.Info.431", "Rom.Pro.Camp2.Info.432", "Rom.Pro.Camp2.Info.433", "Rom.Pro.Camp2.Info.434");
	
	-- Allow edicts
	ui_state.incentives:set_allowed(true);
	
	-- Only Rome may be selected
	clear_settlement_selection_whitelist();
	add_settlement_selection_whitelist("pro_latium_latium");
	enable_settlement_selection_whitelist(eh);
	
	-- progress on advice dismissal
	progress_on_advice_dismissed(function() Player_Has_Dismissed_Edicts_Advice() end);
	
	if not is_settlement_selected("pro_latium_latium") then
		Listen_For_Capua_Selected_Edicts_Advice();
	else
		Capua_Selected_Edicts_Advice();
	end;
end;


function Listen_For_Capua_Selected_Edicts_Advice()
	-- highlight Capua
	highlight_settlement(scripting, "pro_latium_latium");
	
	eh:add_listener(
		"edicts_advice_select",
		"SettlementSelected",
		function(context) return context:garrison_residence():region():name() == "pro_latium_latium" end,
		function() 
			unhighlight_settlement(scripting, "pro_latium_latium");
			Capua_Selected_Edicts_Advice() ;
		end,
		false
	);
end;


function Capua_Selected_Edicts_Advice()
	output("Capua_Selected_Edicts_Advice() called");
	
	eh:add_listener(
		"edicts_advice_deselect",
		"SettlementDeselected",
		true,
		function()
			-- unhighlight edicts button
			scripting.HighlightComponent("button_default", false, false, "button_group_settlement");
			eh:remove_listener("edicts_advice_select");
			Listen_For_Capua_Selected_Edicts_Advice()
		end,
		false
	);
	
	-- highlight edicts stance stack
	scripting.HighlightComponent("button_default", true, false, "stack_incentives");
	
	-- listen for mouseover on edicts button
	eh:add_listener(
		"edicts_advice_select",
		"ComponentMouseOn",
		function(context) return context.string == "button_default" end,
		function()
			-- unhighlight edicts button
			scripting.HighlightComponent("button_default", false, false, "stack_incentives");
			eh:remove_listener("edicts_advice_deselect");
			modify_advice(true, true);
			complete_objective("Rom.Pro.Camp2.Objective_10");
		end,
		false
	);
end;


function Player_Has_Dismissed_Edicts_Advice()
	-- unhighlight edicts button
	scripting.HighlightComponent("button_default", false, false, "stack_incentives");
	eh:remove_listener("edicts_advice_select");
	eh:remove_listener("edicts_advice_deselect");
	remove_objective("Rom.Pro.Camp2.Objective_10");
	unhighlight_settlement(scripting, "pro_latium_latium");
	
	add_callback(function() next_modal_section() end, 1);
end;








-------------------------------------------------------
-------------------------------------------------------
--	DEVELOPMENT POINTS
-------------------------------------------------------
-------------------------------------------------------


function Listen_For_Development_Points()
	if BOOL_Development_Point_Advice_Delivered then
	 	return;
	end;

	eh:add_listener(
		"development_points_listener",
		"RegionGainedDevlopmentPoint",
		function(context) return context:region():owning_faction():name() == "pro_rome" end,
		function(context) Region_Has_Gained_Development_Point(context) end,
		false
	)
end;


Region_Gained_Development_Point = nil;

function Region_Has_Gained_Development_Point(context)
	local region = context:region():name();
	
	output("Region_Has_Gained_Development_Point() called, region is " .. region);

	Region_Gained_Development_Point = region;
end;






function Has_Region_Gained_Development_Point()
	if BOOL_Development_Point_Advice_Delivered then
		return false;
	end;
	
	if Region_Gained_Development_Point then
		if not region_exists(scripting, Region_Gained_Development_Point) then
			script_error("WARNING: region " .. tostring(Region_Gained_Development_Point) .. " has gained a development point but isn't recognised, how can this be?");
		else
			add_modal_section(function() Deliver_Development_Point_Advice() end, nil, false);
			return true;
		end;
	end;
	
	return false;
end;



function Deliver_Development_Point_Advice(region_name)
	local region_name = Region_Gained_Development_Point;

	local region_x, region_y = 0;

	for i = 1, #region_positions do
		local curr_region = region_positions[i];
		
		if curr_region.name == region_name then
			region_x = curr_region.x;
			region_y = curr_region.y;
		end;
	end;
	
	local x, y, z, h = CampaignUI.GetCameraPosition();
	scroll_camera(3, {x, y, z}, {region_x, region_y, z});
	
	-- The population of this province is growing, Proconsul. Cities must expand and develop if they are to prosper. Well-managed urban centres are the engines of civilization.
	add_callback(
		function()
			show_advice("Rom.Pro.Camp2.AD.142", true, false, 12, function() modify_advice(true, true) end);
			add_infotext(2, "Rom.Pro.Camp2.Info.500", "Rom.Pro.Camp2.Info.501", "Rom.Pro.Camp2.Info.502", "Rom.Pro.Camp2.Info.503");
			progress_on_advice_dismissed(function() next_modal_section() end, 1);
		end,
		1
	);
	
	BOOL_Development_Point_Advice_Delivered = true;
	Region_Gained_Development_Point = "";
end;

















-------------------------------------------------------
-------------------------------------------------------
--	DEVELOPMENT POINTS
-------------------------------------------------------
-------------------------------------------------------


function Prepare_To_Issue_Culture_Advice()
	add_modal_section(function() Issue_Culture_Advice() end);
end;


function Issue_Culture_Advice()
	output("Issue_Culture_Advice() called");

	BOOL_Should_Issue_Culture_Advice = false;
	
	local hostile_region_owned = "";
	local faction = get_faction(scripting, "pro_rome");
	
	if faction_owns_region(faction, "pro_samnium_umbria") then
		hostile_region_owned = "pro_samnium_umbria";
	elseif faction_owns_region(faction, "pro_magna_grecia_italia") then
		hostile_region_owned = "pro_magna_grecia_italia";
	elseif faction_owns_region(faction, "pro_magna_grecia_calabria") then
		hostile_region_owned = "pro_magna_grecia_calabria";
	else
		script_error("Issue_Culture_Advice() called but the player doesn't seem to own any of the relevant regions! Have they lost the region during the end-turn?");
		next_modal_section();
		return;
	end;
	
	local region_x, region_y = 0;
	
	for i = 1, #region_positions do
		local curr_region = region_positions[i];
		
		if curr_region.name == hostile_region_owned then
			region_x = curr_region.x;
			region_y = curr_region.y;
		end;
	end;
	
	local x, y, z, h = CampaignUI.GetCameraPosition();
	scroll_camera(3, {x, y, z}, {region_x, region_y, z});
	
	-- The peoples of this region are hostile to our rule, Silanus, their animosity fed by their strange beliefs and backwards customs. Be sure to keep them in check.
	add_callback(
		function()
			show_advice("Rom.Pro.Camp2.AD.144", true, false, 12, function() modify_advice(true, true) end);
			add_infotext(2, "Rom.Pro.Camp2.Info.510", "Rom.Pro.Camp2.Info.511", "Rom.Pro.Camp2.Info.512", "Rom.Pro.Camp2.Info.513");
			progress_on_advice_dismissed(function() next_modal_section() end, 1);
			BOOL_Culture_Advice_Issued = true;
		end,
		1
	);
end;






-------------------------------------------------------
-------------------------------------------------------
--	VICTORY FAILSAFE
--	if the player hold Bovianum (somehow) then
--	ensure that they win
-------------------------------------------------------
-------------------------------------------------------

function Has_Player_Won()
	local faction = get_faction(scripting, "pro_rome");
	
	if not faction then
		script_error("Has_Player_Won() called but couldn't find pro_rome? How can this be?");
		return false;
	end;
	
	local bovianum_region = "pro_samnium_pentria";
	-- local bovianum_region = "pro_samnium_apulia";
	
	if faction_owns_region(faction, bovianum_region) then
		output("*** Player seems to own Bovianum somehow ***");
		Player_Has_Won();
		return true;
	end;

	return false;
end;



function Player_Has_Won()
	output("Player Has Won!!!");
	
	scripting.game_interface:register_movies("RomeII/prologue");
	scripting.game_interface:advance_to_next_campaign();
end;
