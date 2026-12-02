


-------------------------------------------------------
-------------------------------------------------------
--	BATTLE VICTORY
-------------------------------------------------------
-------------------------------------------------------


-- post-battle popup
eh:add_listener(
	"panel_opened_output",
	"PanelOpenedCampaign",
	function(context) return context.string == "popup_battle_results" end,
	function(context) 
		if BOOL_Modal_Section_Active then
			Popup_Battle_Results_Panel_Opened(context) 
		else
			insert_modal_section(function() Popup_Battle_Results_Panel_Opened(context) end, nil, false)
		end;
	end,
	true
);


function Popup_Battle_Results_Panel_Opened(context)
	BOOL_Unit_Strength_Advice_Should_Be_Delivered = true;
	
	output("Popup_Battle_Results_Panel_Opened() called");
	
	if Has_Player_Lost() then
		next_modal_section();
		return;
	end;
	
	if UIComponent(scripting.m_root:Find("button_set_win")):Visible() then
		-- this was a field battle
		Player_Has_Won_Field_Battle()
			
	elseif UIComponent(scripting.m_root:Find("button_set_settlement_captured")):Visible() then
		
		-- this was a settlement battle
		Player_Has_Won_Settlement_Battle()

	else
		-- the player lost the battle?
		output("The popup_battle_results panel has been opened but neither button_set_win or button_set_settlement_captured seem to be visible, assuming the player lost a battle");
		
		-- if Bovianum is not under siege then reset the Bovianum attack turn counter
		if not Is_Bovianum_Under_Siege() then
			output("Resetting Bovianum_Attack_Turn counter");
			Bovianum_Attack_Turn = 0;
			BOOL_Should_Attack_Bovianum = false;
		end;
		
		eh:add_listener(
			"Player_Dismisses_Battle_Results",
			"ComponentLClickUp",
			function(context) 
				return context.string == "button_release" or 
					context.string == "button_enslave" or 
					context.string == "button_kill" or
					context.string == "button_occupy" or 
					context.string == "button_loot" or 
					context.string == "button_make_vassal" or 
					context.string == "button_sack" or 
					context.string == "button_raze" or 
					context.string == "button_liberate" or
					context.string == "button_dismiss"
			end,
			function(context)
				output("Player has dismissed battle results after losing battle");
				Player_Dismisses_Post_Battle_Screen();
			end,
			false
		);
	end;
end;



function Is_Bovianum_Under_Siege()
	return Find_Players_Army_Sieging_Bovianum();
end;




function Player_Has_Won_Field_Battle()
	output("Player_Has_Won_Field_Battle() called");
				
	if not BOOL_Field_Battle_Victory_Advice_Delivered then
		output("\tShowing victory advice");
			
		-- Victory is ours, commander! What you do with the captured men is up to you. As slaves, they will fetch a handsome price, but a message sent by either clemency or brutality can be worth more.
		show_advice("Rom.Pro.Camp2.AD.123", true);
		
		-- highlight post-battle options			
		-- scripting.HighlightComponent("button_release", true, false);
		-- scripting.HighlightComponent("button_enslave", true, false);
		-- scripting.HighlightComponent("button_kill", true, false);
	end;
	
	eh:add_listener(
		"post_battle_screen_buttons",
		"ComponentLClickUp", 
		function(context) return context.string == "button_release" or context.string == "button_enslave" or context.string == "button_kill" end,
		function(context) 
			-- unhighlight post-battle options
			if not BOOL_Field_Battle_Victory_Advice_Delivered then
				-- scripting.HighlightComponent("button_release", false, false);
				-- scripting.HighlightComponent("button_enslave", false, false);
				-- scripting.HighlightComponent("button_kill", false, false);
				
				BOOL_Field_Battle_Victory_Advice_Delivered = true;
			end;
			
			Player_Has_Selected_Option_Post_Field_Battle(context.string)
		end, 
		false
	);
end;


function Player_Has_Won_Settlement_Battle()
	output("Player_Has_Won_Settlement_Battle() called");
	
	if not BOOL_Settlement_Battle_Victory_Advice_Delivered then
		BOOL_Settlement_Battle_Victory_Advice_Delivered = true;
		
		-- The Senate extend their congratulations for your victory, Silanus. It only remains for you to decide what to do with the settlement. Looting will upset the townsfolk, but will swell Rome's treasury. 
		show_advice("Rom.Pro.Camp2.AD.126", true);
	end;
	
	local pb = scripting.game_interface:model():pending_battle();
	
	
	if pb:has_contested_garrison() and pb:contested_garrison():region():name() == "pro_magna_grecia_lucania" then
		BOOL_Buxentum_Captured = true;
		-- allow player to raise more fleets
		ui_state.enlist_navy:set_allowed(true);
	end;
	
	eh:add_listener(
		"post_battle_screen_buttons",
		"ComponentLClickUp", 
		function(context) return context.string == "button_occupy" or context.string == "button_loot" or context.string == "button_make_vassal" or context.string == "button_sack" or context.string == "button_raze" or context.string == "button_liberate" end,
		function(context) Player_Has_Selected_Option_Post_Settlement_Battle(context.string) end, 
		false
	);
end;




function Player_Has_Selected_Option_Post_Field_Battle(button)
	output("Player_Has_Selected_Option_Post_Field_Battle(" .. button .. ") called");
	
	eh:remove_listener("post_battle_screen_buttons");
		
	-- have we just defeated rebels
	if Player_Is_Fighting_Rebels then
		Player_Is_Fighting_Rebels = false;
	
		if BOOL_Is_Players_Turn and not BOOL_Rebellion_Defeated_Advice_Issued then
			Prepare_For_Rebellion_Defeated();
		else
			BOOL_Rebellion_Defeated = true;
		end;
	end;
	
	Player_Dismisses_Post_Battle_Screen();
end;


function Player_Has_Selected_Option_Post_Settlement_Battle(button)
	output("Player_Has_Selected_Option_Post_Settlement_Battle(" .. button .. ") called");
	
	local pb = scripting.game_interface:model():pending_battle();
	
	if not pb:has_contested_garrison() then
		script_error("\tPlayer_Has_Selected_Option_Post_Settlement_Battle() could not find contested garrison, how can this be?");
		return;
	end;
	
	local garrison = pb:contested_garrison();
	local garrison_name = garrison:region():name();

	output("\tsettlement just captured: " .. garrison_name);
	
	-- what to do about malventum and buxentum garrisons?
	-- allow garrisons in Malventum and Buxentum to move now
	-- BOOL_Should_Zero_Buxentum_Defenders_AP = false;
	-- BOOL_Should_Zero_Malventum_Defenders_AP = false;
	
	Player_Dismisses_Post_Battle_Screen();	
	
	-- issue siege advice if either of Lucera or Aternum has just been taken
	if garrison_name == "pro_samnium_umbria" or garrison_name == "pro_samnium_apulia" then
		Prepare_To_Issue_Siege_Advice();
	end;
	
	if garrison_name == "pro_samnium_umbria" or garrison_name == "pro_magna_grecia_italia" or garrison_name == "pro_magna_grecia_calabria" then
			BOOL_Should_Issue_Culture_Advice = true;
		end;
	
	if not BOOL_First_Settlement_Captured then
		BOOL_First_Settlement_Captured = true;
		
		if BOOL_Is_Players_Turn then
			Player_Captures_First_Settlement();
			return;
		end;
	end;
	
	if Has_Player_Won() then
		return;
	end;
end;


function Player_Dismisses_Post_Battle_Screen()
	output("Player_Dismisses_Post_Battle_Screen() called");

	add_callback(
		function()
			output("Player_Dismisses_Post_Battle_Screen() about to call next_modal_section()");
			BOOL_Modal_Debug = true;
			next_modal_section();
		end, 
		1
	);
end;

