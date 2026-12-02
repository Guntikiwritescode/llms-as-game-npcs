


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	SETTLEMENT CAPTURE
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

--
--	Player captures first settlement 
--


function Player_Captures_First_Settlement()
	output("Player_Captures_First_Settlement() called");
	
	BOOL_First_Settlement_Captured_Advice_Given = true;
	
	add_callback(
		function() 
			add_modal_section(function() Prepare_To_Start_Agent_Recruitment_Advice() end);
		end,
		1.5
	);
end;


function Prepare_To_Start_Agent_Recruitment_Advice()
	add_callback(function() Start_Agent_Recruitment_Advice() end, 1);
end


function Start_Agent_Recruitment_Advice()
	output("Start_Agent_Recruitment_Advice() called");
		
	BOOL_Gauls_Should_Declare_War = true;
	
	clear_character_selection_whitelist();
	enable_character_selection_whitelist(eh);	
	add_faction_settlements_to_whitelist("pro_rome");
	
	enable_settlement_selection_whitelist(eh);

	-- re-enable agents
	ui_state.enlist_agent:set_allowed(true);
		
	-- As our armies push further into the hills and mountains of Samnium, we would do well to reconnoitre the terrain ahead. One man can reach places far ahead of any army. Consider recruiting a spy to gather information in enemy territory.
	show_advice("Rom.Pro.Camp2.AD.127");
	add_infotext(2, "Rom.Pro.Camp2.Info.290", "Rom.Pro.Camp2.Info.291", "Rom.Pro.Camp2.Info.292", "Rom.Pro.Camp2.Info.293", "Rom.Pro.Camp2.Info.294", "Rom.Pro.Camp2.Info.295");
	set_objective("Rom.Pro.Camp2.Objective_06");
	
	-- ensure no settlements are selected
	CampaignUI.ClearSelection();
			
	Listen_For_Settlement_Selection_Agent_Advice();
end;



function Highlight_All_Settlements(faction_key, value)
	local faction = get_faction(scripting, faction_key);
		
	for i = 0, faction:region_list():num_items() - 1 do
		local curr_region = faction:region_list():item_at(i);
		
		if value then
			highlight_settlement(scripting, curr_region:name());
		else
			unhighlight_settlement(scripting, curr_region:name());
		end;
	end;
end;




function Listen_For_Settlement_Selection_Agent_Advice()
	-- highlight all settlements
	Highlight_All_Settlements("pro_rome", true);

	-- set up settlement listener
	eh:add_listener(
		"player_selects_settlement_agent_advice",
		"SettlementSelected",
		function(context) return context:garrison_residence():faction():name() == "pro_rome" end,
		function()
			add_infotext("-Rom.Pro.Camp2.Info.295", "Rom.Pro.Camp2.Info.296");
			Player_Has_Selected_Home_Settlement_Agent_Advice() 
		end,
		false
	);
end;


function Player_Has_Selected_Home_Settlement_Agent_Advice()
	output("Player_Has_Selected_Home_Settlement_Agent_Advice() called");
	
	-- deselect listener
	eh:add_listener(
		"agent_advice_deselect",
		"SettlementDeselected",
		true,
		function()
			-- go back to previous infotext
			add_infotext("-Rom.Pro.Camp2.Info.296", "Rom.Pro.Camp2.Info.295");
			
			-- unhighlight agents button
			scripting.HighlightComponent("button_agents", false, false, "button_group_settlement");
			
			-- stop agents button listener
			eh:remove_listener("agent_advice_agents_button_selected");
			Listen_For_Settlement_Selection_Agent_Advice() 
		end,
		false
	);
	
	-- unhighlight all settlements
	Highlight_All_Settlements("pro_rome", false);
	
	-- highlight agents button
	scripting.HighlightComponent("button_agents", true, false, "button_group_settlement");
	
	-- listen for agents button
	eh:add_listener(
		"agent_advice_agents_button_selected",
		"ComponentLClickUp",
		function(context) return context.string == "button_agents" end,
		function() Player_Has_Selected_Agents_Button_Agent_Advice() end,
		false
	);
end;


function Player_Has_Selected_Agents_Button_Agent_Advice()
	output("Player_Has_Selected_Agents_Button_Agent_Advice() called");
	
	-- unhighlight agents button
	scripting.HighlightComponent("button_agents", false, false, "button_group_settlement");

	-- stop deselect listener
	eh:remove_listener("agent_advice_deselect");
	
	-- complete objective
	complete_objective("Rom.Pro.Camp2.Objective_06");
	
	modify_advice(true, true);
	
	progress_on_advice_dismissed(function() Player_Has_Dismissed_Agent_Advice() end);
end;


function Player_Has_Dismissed_Agent_Advice()
	output("Player_Has_Dismissed_Agent_Advice() called");
	
	-- stop deselect listener
	eh:remove_listener("agent_advice_deselect");
		
	modify_advice(true, true);
	
	add_callback(
		function()
			remove_objective("Rom.Pro.Camp2.Objective_06");
			next_modal_section() 
		end, 
		1
	);
end;















--
--	Player captures Buxentum
--


function Player_Captures_Second_Settlement()
	output("Player_Captures_Second_Settlement() called");
	
	BOOL_Second_Settlement_Captured_Advice_Given = true;
	
	--add_modal_section(function() Start_Agent_Recruitment_Advice() end, 1);
end;














--
--	Siege advice (Bovianum approach)
--

function Prepare_To_Issue_Siege_Advice()
	output("Prepare_To_Issue_Siege_Advice() called");
	
	if BOOL_Siege_Advice_Issued then
		return;
	end;
	
	add_modal_section(function() Issue_Siege_Advice() end)
end;


function Issue_Siege_Advice()
	output("Issue_Siege_Advice() called");
	
	BOOL_Siege_Advice_Issued = true;
	
	-- steal control
	scripting.game_interface:steal_user_input(true);
	
	-- pan to Bovianum start
	add_callback(
		function()
			-- move camera
			local x, y, z, h = CampaignUI.GetCameraPosition();
			scroll_camera_with_direction(4, {x, y, z, h}, {100.47, 168.48, 0.94, 0});
			
			CampaignUI.ToggleCinematicBorders(true);
			
			-- The road to Bovianum is clear, Proconsul. Their capital will be fortified; we’ll need siege engines if we are to capture it. Weapons such as rams and ladders are constructed when the city is under siege.
			show_advice("Rom.Pro.Camp2.AD.118", true, false, 11, function() modify_advice(true, true) end);
			add_infotext(2, "Rom.Pro.Camp2.Info.310", "Rom.Pro.Camp2.Info.311", "Rom.Pro.Camp2.Info.313", "Rom.Pro.Camp2.Info.314", "Rom.Pro.Camp2.Info.315");
			progress_on_advice_dismissed(function() Siege_Advice_Silanus_Response() end, 1.5);
		end,
		2.5
	);
	
	-- pan to Bovianum end
	add_callback(
		function()
			scripting.game_interface:steal_user_input(false);
			CampaignUI.ToggleCinematicBorders(false);
		end,
		6.5
	);	
end;


function Siege_Advice_Silanus_Response()
	output("Siege_Advice_Silanus_Response() called");
	
	cancel_progress_on_advice_finished();

	-- The Samnite capital is in sight, finally! Siege engineers, muster your equipment. If Rutilus is alive we will find him soon!
	show_advice("Rom.Pro.Camp2.SI.110", true, false, 9, function() modify_advice(true, true) end);
	progress_on_advice_dismissed(function() Siege_Advice_Finished() end, 1.5);
end;


function Siege_Advice_Finished()
	output("Siege_Advice_Finished() called");
	
	clear_infotext();
	cancel_progress_on_advice_finished();
	
	next_modal_section();
end;















