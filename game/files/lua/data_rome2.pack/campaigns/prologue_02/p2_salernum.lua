


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	SALERNUM BATTLE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

----------------------------------------------
--
--  Startup
--
----------------------------------------------



-- clear out loaded files
system.ClearRequiredFiles();

-- load in battle script library
require "lua_scripts.Battle_Script_Header";

-- declare battlemanager object
bm = battle_manager:new(empire_battle:new());
eh = event_handler:new(AddEventCallBack);

battle_name = "Salernum";

bm:out("==============");
bm:out("==============");
bm:out("==============");
bm:out("Script started: Battle of " .. battle_name);
bm:out("==============");

-- register functions to be called on phase changes
bm:register_phase_change_callback("Deployment", function() Deployment_Phase() end);			-- optional deployment phase callback
bm:register_phase_change_callback("Deployed", function() Start_Battle() end);
bm:suspend_contextual_advice(true);

eh = event_handler:new(AddEventCallBack);
start_advice_tickbox_listener(eh);


----------------------------------------------
--
--  Declarations
--
----------------------------------------------

Alliances = bm:alliances();

Alliance_Rom = Alliances:item(1);
Army_Rom_01 = Alliance_Rom:armies():item(1);

Alliance_Sam = Alliances:item(2); 
Army_Sam_01 = Alliance_Sam:armies():item(1);

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);

UC_Sam_01_All = unitcontroller_from_army(Army_Sam_01);






----------------------------------------------
--
--  Main 
--
----------------------------------------------


function Deployment_Phase()
	bm:callback(
		function() 
			-- We gave battle, so we must show aggression. Defeat the enemy army or capture their baggage train to claim victory!
			bm:queue_advisor("Rom.Pro.Camp2.AD.005", 10000);
		end,
		2000
	);
end;



function Start_Battle()
	-- don't close advisor window by default
	bm:dont_close_queue_advice();
	
	-- start rout manager
	bm:start_rout_manager(1);

	bm:callback(
		function() 
			-- Come, soldiers! Draw your weapons, raise a clamour and let the townsfolk know that Salernum gains its freedom this day! Now, advance!
			bm:queue_advisor("Rom.Pro.Camp2.SI.002", 15000);
			
			set_objective("Rom.Pro.Camp2.Objective_05");		-- Defeat the Samnites.
			set_objective("Rom.Pro.Vesuvius.Objective_03");		-- Silanus must survive.
		end,
		2000
	);
	
	-- grouping advice
	bm:callback(function() Issue_Grouping_Advice() end, 30000);
		
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	-- watch player's general
	bm:watch(function() return not Army_Rom_01:is_commander_alive() end, 0, function() Battle_Is_Ending() end, "Roman_General_Watch");	
end;


function Issue_Grouping_Advice()
	-- You do not have to order each unit individually, commander! Group the army in a structured formation if it pleases you, or assign a portion of it a sub-ordinate.
	bm:queue_advisor("Rom.Pro.Camp2.AD.007", 45000);
	add_infotext(2, "Rom.Pro.Camp2.Info.350", "Rom.Pro.Camp2.Info.351", "Rom.Pro.Camp2.Info.352", "Rom.Pro.Camp2.Info.353", "Rom.Pro.Camp2.Info.354");
	
	-- highlight grouping buttons
	Highlight_Grouping_Buttons();
	
	-- unhighlight them if the player mouseovers them, or if a minute passes
	eh:add_listener(
		"mouseover_grouping_buttons",
		"ComponentMouseOn",
		function(context)
			return context.string == "button_toggle_group_options" or context.string == "button_toggle_formations" 
		end,
		function() Unhighlight_Grouping_Buttons() end,
		false
	);
	
	bm:callback(function() Unhighlight_Grouping_Buttons() end, 60000);
end;


BOOL_Grouping_Buttons_Highlighted = false;

function Highlight_Grouping_Buttons()
	if not BOOL_Grouping_Buttons_Highlighted then
		BOOL_Grouping_Buttons_Highlighted = true;
		bm:highlight_component("root", "button_toggle_group_options", true, false);
		bm:highlight_component("root", "button_toggle_formations", true, false);
	end;
end;


function Unhighlight_Grouping_Buttons()
	if BOOL_Grouping_Buttons_Highlighted then
		BOOL_Grouping_Buttons_Highlighted = false;
		
		eh:remove_listener("mouseover_grouping_buttons");
		
		bm:highlight_component("root", "button_toggle_group_options", false, false);
		bm:highlight_component("root", "button_toggle_formations", false, false);
	end;
end;




BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
		
		bm:remove_process("Roman_General_Watch");
					
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
			
			-- The enemy have won the day, Silanus! We must fall back and regroup!
			bm:queue_advisor("Rom.Pro.Camp2.AD.202", 10000);
			
			fail_objective("Rom.Pro.Camp2.Objective_05");

			bm:callback(function() bm:end_battle() end, 10000);
			
		elseif not Army_Rom_01:is_commander_alive() then
			bm:out("Player has lost, general is dead");
			
			-- Silanus has fallen, a black day! Men, retreat!
			bm:queue_advisor("Rom.Pro.Ves.AD.007", 10000);
			
			fail_objective("Rom.Pro.Vesuvius.Objective_03");
			
			bm:callback(function() UC_Rom_01_All:morale_behavior_rout(); bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
			
			complete_objective("Rom.Pro.Camp2.Objective_05");
			complete_objective("Rom.Pro.Vesuvius.Objective_03");
			
			-- Let them go, my soldiers! Let them run back to their mountain hideaways and prepare their barricades! They have felt the strength of Rome, and will feel it again when we come for Rutilus! Rejoice, for we are victorious!
			bm:queue_advisor("Rom.Pro.Camp2.SI.003", 20000);
			
			bm:callback(function() bm:end_battle() end, 20000);
		end;
	end;
end;

